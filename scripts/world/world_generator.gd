extends RefCounted
class_name WorldGenerator
## Deterministic, flat meadow. Only the current era's square contains map cells.

const CHUNK_SIZE := 16
const MEADOW_SIDES: Array[int] = [20, 32, 48, 64, 80]
const DEFAULT_MAP_SIZE := 1024
const TILE_GRASS := "grass"
const TILE_WATER := "water"
const RESOURCE_UID_BASE := 10000
const RESOURCE_UID_STRIDE := 4096
const STARTER_COUNTS := {"pine": 5, "bamboo": 3, "stone": 4, "coal": 2, "iron": 2, "herb": 3}

var world_seed: int
var map_size: int
var valley_center: Vector2i
var bounds: Rect2i
var hermit_pos: Vector2i
var site_positions: Dictionary = {}

var _starter_kinds: Dictionary = {}
var _starter_area: Rect2i


static func bounds_for(center: Vector2i, era: int) -> Rect2i:
	var side := MEADOW_SIDES[clampi(era, 0, MEADOW_SIDES.size() - 1)]
	var size := Vector2i(side, side)
	return Rect2i(center - size / 2, size)


func _init(p_seed: int = 104729, p_map_size: int = DEFAULT_MAP_SIZE, era: int = 0) -> void:
	world_seed = p_seed
	map_size = clampi(p_map_size, 64, 4096)
	valley_center = Vector2i(map_size / 2, map_size / 2)
	bounds = bounds_for(valley_center, era).intersection(Rect2i(0, 0, map_size, map_size))

	# These landmarks become accessible in later rings. Keep their locations
	# independent of the current era so expanding the meadow never moves them.
	hermit_pos = valley_center + Vector2i(-13, 2)
	site_positions = {
		"sword_tomb": valley_center + Vector2i(-19, -18),
		"beast_pool": valley_center + Vector2i(19, -17),
		"blood_ruin": valley_center + Vector2i(-26, 24),
		"ghost_field": valley_center + Vector2i(27, 25),
	}
	_build_starter_layout()


func _build_starter_layout() -> void:
	# Sample without replacement to guarantee nearby supplies for every seed.
	_starter_area = Rect2i(valley_center - Vector2i(6, 6), Vector2i(13, 13))
	var clearing := Rect2i(valley_center - Vector2i(3, 2), Vector2i(7, 5))
	var slots: Array[Vector2i] = []
	for y in range(_starter_area.position.y, _starter_area.end.y):
		for x in range(_starter_area.position.x, _starter_area.end.x):
			var g := Vector2i(x, y)
			if not clearing.has_point(g):
				slots.append(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed ^ 0x27D4EB2F
	for kind in STARTER_COUNTS:
		for i in STARTER_COUNTS[kind]:
			var idx := rng.randi_range(0, slots.size() - 1)
			_starter_kinds[slots.pop_at(idx)] = kind


func coord_uid(gx: int, gy: int) -> int:
	return RESOURCE_UID_BASE + gy * RESOURCE_UID_STRIDE + gx


func resource_grid(uid: int) -> Vector2i:
	var index := uid - RESOURCE_UID_BASE
	return Vector2i(index % RESOURCE_UID_STRIDE, index / RESOURCE_UID_STRIDE) if index >= 0 else Vector2i(-1, -1)


func beast_chunk_uid(cx: int, cy: int) -> int:
	return 20000000 + cy * 256 + cx


func cell_hash(gx: int, gy: int, salt: int = 0) -> int:
	var h: int = (gx * 374761393) ^ (gy * 668265263) ^ (world_seed * 1442695041) ^ (salt * 2654435761)
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return absi(h)


func cell_randf(gx: int, gy: int, salt: int = 0) -> float:
	return float(cell_hash(gx, gy, salt) % 100000) / 100000.0


func contains_chunk(cc: Vector2i) -> bool:
	return bounds.intersects(Rect2i(cc * CHUNK_SIZE, Vector2i(CHUNK_SIZE, CHUNK_SIZE)))


func sample_cell(gx: int, gy: int) -> Dictionary:
	var inside := bounds.has_point(Vector2i(gx, gy))
	return {"tile": TILE_GRASS if inside else "", "elev": 0, "tier": "mortal", "walkable": inside}


## Returns the original obstacle type, independent of depletion and chunk visibility.
func resource_kind_at(g: Vector2i) -> String:
	if not bounds.has_point(g):
		return ""
	if _starter_area.has_point(g):
		return _starter_kinds.get(g, "")
	if g == hermit_pos or site_positions.find_key(g) != null:
		return ""

	var roll := cell_randf(g.x, g.y, 101)
	if roll < 0.045:
		return "pine"
	if roll < 0.070:
		return "bamboo"
	if roll < 0.100:
		return "stone"
	if roll < 0.120:
		return "herb"
	if roll < 0.130:
		return "coal"
	if roll < 0.140:
		return "iron"
	# Place rarer ores only in new ground opened by eras 2 and 3.
	var delta := (g - valley_center).abs()
	var radius := maxi(delta.x, delta.y)
	if radius > 16 and roll < 0.150:
		return "spirit_vein"
	if radius > 24 and roll < 0.155:
		return "spirit_jade"
	return ""


func generate_chunk(
	cx: int,
	cy: int,
	modified_resources: Dictionary = {},
	_slain_beasts: Dictionary = {}
) -> Dictionary:
	var coord := Vector2i(cx, cy)
	var origin := coord * CHUNK_SIZE
	var area := bounds.intersection(Rect2i(origin, Vector2i(CHUNK_SIZE, CHUNK_SIZE)))
	if not area.has_area():
		return {}

	# Keep the renderer's row stride for partial chunks. Empty entries have no
	# terrain, decals, props or walkability outside the unlocked rectangle.
	var tiles := PackedStringArray()
	var elevs := PackedByteArray()
	var walkables := PackedByteArray()
	tiles.resize(CHUNK_SIZE * CHUNK_SIZE)
	elevs.resize(CHUNK_SIZE * CHUNK_SIZE)
	walkables.resize(CHUNK_SIZE * CHUNK_SIZE)
	var chunk_resources: Array[Dictionary] = []
	var chunk_decals: Array[Dictionary] = []
	for gy in range(area.position.y, area.end.y):
		for gx in range(area.position.x, area.end.x):
			var gp := Vector2i(gx, gy)
			var idx := (gy - origin.y) * CHUNK_SIZE + gx - origin.x
			tiles[idx] = TILE_GRASS
			walkables[idx] = 1
			var kind := resource_kind_at(gp)
			if not kind.is_empty():
				var rn := _make_resource_node(coord_uid(gx, gy), kind, gp)
				if modified_resources.has(gp):
					var saved: Dictionary = modified_resources[gp]
					rn.amount = int(saved.get("amount", rn.amount))
					rn.depleted = bool(saved.get("depleted", false)) or rn.amount <= 0
					if rn.depleted:
						rn.prop = ""
				chunk_resources.append(rn)
				continue

			# Decorative tufts and flowers are part of the terrain mesh.
			var roll := cell_randf(gx, gy, 303)
			if roll < 0.52:
				var detail := "decal_grass_tuft"
				if roll < 0.10:
					detail = "decal_flowers_1" if roll < 0.05 else "decal_flowers_2"
				chunk_decals.append({
					"prop": detail,
					"grid_pos": gp,
					"offset": Vector2(
						(cell_randf(gx, gy, 404) - 0.5) * 44.0,
						(cell_randf(gx, gy, 505) - 0.5) * 17.0
					),
					"scale": 0.95 + cell_randf(gx, gy, 606) * 0.65,
				})

	return {
		"coord": coord,
		"tiles": tiles,
		"elevs": elevs,
		"walkables": walkables,
		"resources": chunk_resources,
		"decals": chunk_decals,
		"beasts": [] as Array[Dictionary],
		"last_used_tick": 0,
	}


func _make_resource_node(uid: int, kind: String, gp: Vector2i) -> Dictionary:
	var pick := cell_hash(gp.x, gp.y, 909) % 2
	match kind:
		"pine":
			var p := "prop_pine_1" if pick == 0 else "prop_pine_2"
			return {"uid": uid, "kind": "pine", "res_type": "wood", "prop": p, "grid_pos": gp, "amount": 140, "max_amount": 140, "depleted": false, "label": "苍松林"}
		"bamboo":
			return {"uid": uid, "kind": "bamboo", "res_type": "wood", "prop": "prop_bamboo", "grid_pos": gp, "amount": 120, "max_amount": 120, "depleted": false, "label": "翠竹林"}
		"stone":
			var sp := "prop_stone_1" if pick == 0 else "prop_stone_2"
			return {"uid": uid, "kind": "stone", "res_type": "stone", "prop": sp, "grid_pos": gp, "amount": 160, "max_amount": 160, "depleted": false, "label": "山石堆"}
		"coal":
			return {"uid": uid, "kind": "coal", "res_type": "coal", "prop": "prop_coal_vein", "grid_pos": gp, "amount": 150, "max_amount": 150, "depleted": false, "label": "煤炭矿脉"}
		"iron":
			return {"uid": uid, "kind": "iron", "res_type": "iron", "prop": "prop_iron_ore", "grid_pos": gp, "amount": 120, "max_amount": 120, "depleted": false, "label": "寒铁矿脉"}
		"herb":
			return {"uid": uid, "kind": "herb", "res_type": "herb", "prop": "prop_herb_patch", "grid_pos": gp, "amount": 85, "max_amount": 85, "depleted": false, "label": "朱果灵草"}
		"spirit_jade":
			return {"uid": uid, "kind": "spirit_jade", "res_type": "spirit_jade", "prop": "prop_jade_vein", "grid_pos": gp, "amount": 110, "max_amount": 110, "depleted": false, "label": "灵玉矿簇"}
		_:
			return {"uid": uid, "kind": "spirit_vein", "res_type": "spirit_stone", "prop": "prop_spirit_vein", "grid_pos": gp, "amount": 100, "max_amount": 100, "depleted": false, "label": "下品灵石晶簇"}
