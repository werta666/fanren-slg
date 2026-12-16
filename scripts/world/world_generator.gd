extends RefCounted
class_name WorldGenerator
## O(1) Deterministic Open-World Multi-Biome Generator supporting 512 / 1024 / 2048 / 4096 maps.
## Entire world is navigable up to Fog of War boundaries; water and mountain peaks block movement.

const CHUNK_SIZE := 16
const DEFAULT_MAP_SIZE := 1024

const TILE_GRASS := "grass"
const TILE_FERTILE := "fertile"
const TILE_ROCK := "rock"
const TILE_VEIN := "vein"
const TILE_WATER := "water"
const TILE_BLOOD := "blood"
const TILE_GHOST := "ghost"
const TILE_PEAK := "peak"
const TILE_FOREST := "forest"
const TILE_PATH := "path"

const RESOURCE_UID_BASE := 10000
const RESOURCE_UID_STRIDE := 4096

var world_seed: int = 104729
var map_size: int = DEFAULT_MAP_SIZE
var valley_center: Vector2i = Vector2i(512, 512)
var bounds: Rect2i = Rect2i(0, 0, DEFAULT_MAP_SIZE, DEFAULT_MAP_SIZE)
var hermit_pos: Vector2i = Vector2i(498, 514)
var site_positions: Dictionary = {}

var _elev_noise := FastNoiseLite.new()
var _moist_noise := FastNoiseLite.new()
var _forest_noise := FastNoiseLite.new()
var _ore_noise := FastNoiseLite.new()
var _spirit_noise := FastNoiseLite.new()

var _starter_nodes_by_coord: Dictionary = {}
var _starter_reserved: Dictionary = {}


static func bounds_for(_center: Vector2i, _era: int, p_map_size: int = DEFAULT_MAP_SIZE) -> Rect2i:
	var sz := clampi(p_map_size, 64, 4096)
	return Rect2i(0, 0, sz, sz)


func _init(p_seed: int = 104729, p_map_size: int = DEFAULT_MAP_SIZE, _era: int = 0) -> void:
	world_seed = p_seed
	map_size = clampi(p_map_size, 64, 4096)
	valley_center = Vector2i(map_size / 2, map_size / 2)
	bounds = Rect2i(0, 0, map_size, map_size)

	var master := RandomNumberGenerator.new()
	master.seed = world_seed

	_elev_noise.seed = int(master.randi()) ^ 0x9E3779B9
	_elev_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_elev_noise.frequency = 0.017
	_elev_noise.fractal_octaves = 4

	_moist_noise.seed = int(master.randi()) ^ 0xBF58476D
	_moist_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_moist_noise.frequency = 0.024
	_moist_noise.fractal_octaves = 3

	_forest_noise.seed = int(master.randi()) ^ 0x94D049BB
	_forest_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_forest_noise.frequency = 0.052
	_forest_noise.fractal_octaves = 2

	_ore_noise.seed = int(master.randi()) ^ 0x517CC1B7
	_ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_ore_noise.frequency = 0.068
	_ore_noise.fractal_octaves = 2

	_spirit_noise.seed = int(master.randi()) ^ 0x369DEA0F
	_spirit_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_spirit_noise.frequency = 0.044
	_spirit_noise.fractal_octaves = 3

	var l_rng := RandomNumberGenerator.new()
	l_rng.seed = world_seed ^ 0x27D4EB2F
	hermit_pos = valley_center + Vector2i(-14 + l_rng.randi_range(-3, 2), 2 + l_rng.randi_range(-2, 3))

	var site_dist := clampi(map_size / 14, 30, 120)
	site_positions = {
		"sword_tomb": valley_center + Vector2i(-site_dist + l_rng.randi_range(-4, 4), -site_dist + l_rng.randi_range(-4, 4)),
		"beast_pool": valley_center + Vector2i(site_dist + l_rng.randi_range(-4, 4), -int(float(site_dist) * 0.78) + l_rng.randi_range(-4, 4)),
		"blood_ruin": valley_center + Vector2i(-site_dist + l_rng.randi_range(-4, 4), int(float(site_dist) * 0.84) + l_rng.randi_range(-4, 4)),
		"ghost_field": valley_center + Vector2i(site_dist + l_rng.randi_range(-4, 4), int(float(site_dist) * 0.84) + l_rng.randi_range(-4, 4)),
	}
	for sid in site_positions.keys():
		var sp: Vector2i = site_positions[sid]
		site_positions[sid] = Vector2i(clampi(sp.x, 8, map_size - 9), clampi(sp.y, 8, map_size - 9))

	_build_starter_layout()


func _build_starter_layout() -> void:
	_starter_nodes_by_coord.clear()
	_starter_reserved.clear()

	# Keep core valley clearing + hut (-1, 0) + farm (+2, 0) + path free of props
	for dy in range(-2, 3):
		for dx in range(-3, 4):
			_starter_reserved[valley_center + Vector2i(dx, dy)] = true
	_starter_reserved[hermit_pos] = true
	for sp_v in site_positions.values():
		var sp: Vector2i = sp_v
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				_starter_reserved[sp + Vector2i(dx, dy)] = true

	var starter_offsets := [
		{"off": Vector2i(-5, -3), "kind": "pine"},
		{"off": Vector2i(-6, -3), "kind": "pine"},
		{"off": Vector2i(-5, -2), "kind": "pine"},
		{"off": Vector2i(-6, -1), "kind": "bamboo"},
		{"off": Vector2i(-4, 3), "kind": "bamboo"},
		{"off": Vector2i(-5, 3), "kind": "pine"},
		{"off": Vector2i(5, -3), "kind": "pine"},
		{"off": Vector2i(6, -3), "kind": "pine"},
		{"off": Vector2i(6, -2), "kind": "bamboo"},
		{"off": Vector2i(7, -1), "kind": "bamboo"},
		{"off": Vector2i(-3, 5), "kind": "stone"},
		{"off": Vector2i(-1, -5), "kind": "stone"},
		{"off": Vector2i(4, 3), "kind": "stone"},
		{"off": Vector2i(6, 2), "kind": "iron"},
		{"off": Vector2i(-6, 4), "kind": "iron"},
		{"off": Vector2i(-3, -4), "kind": "coal"},
		{"off": Vector2i(5, 4), "kind": "coal"},
		{"off": Vector2i(2, -5), "kind": "herb"},
		{"off": Vector2i(-2, 5), "kind": "herb"},
		{"off": Vector2i(-4, -2), "kind": "berry"},
		{"off": Vector2i(4, -2), "kind": "berry"},
	]
	for item in starter_offsets:
		var gp: Vector2i = valley_center + item.off
		if gp.x >= 2 and gp.x < map_size - 2 and gp.y >= 2 and gp.y < map_size - 2:
			_starter_reserved[gp] = true
			_starter_nodes_by_coord[gp] = _make_resource_node(coord_uid(gp.x, gp.y), String(item.kind), gp)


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
	if gx < 0 or gx >= map_size or gy < 0 or gy >= map_size:
		return {"tile": TILE_WATER, "elev": 0, "tier": "mortal", "walkable": false}

	var dx := gx - valley_center.x
	var dy := gy - valley_center.y
	var dist_center := sqrt(float(dx * dx + dy * dy))

	# Starter meadow clearing & farm loam
	if dist_center <= 7.5:
		var tid := TILE_GRASS
		if dx >= 1 and dx <= 4 and absi(dy) <= 2 and Vector2(float(dx - 2), float(dy)).length() <= 2.2:
			tid = TILE_FERTILE
		if (dy == 0 and dx >= -1 and dx <= 2) or (dx == 0 and dy >= -1 and dy <= 2):
			tid = TILE_PATH
		return {"tile": tid, "elev": 0, "tier": "mortal", "walkable": true}

	# Winding mountain path climbing north from valley_center
	if gy <= valley_center.y and gy >= maxi(4, valley_center.y - 68):
		var px := valley_center.x + int(round(sin(float(gy) * 0.22) * 2.2))
		if gx == px:
			var p_elev_tier := 2 if (valley_center.y - gy) >= 42 else (1 if (valley_center.y - gy) >= 22 else 0)
			var p_tier := "inner" if p_elev_tier == 2 else ("outer" if p_elev_tier == 1 else "mortal")
			return {"tile": TILE_PATH, "elev": 0, "tier": p_tier, "walkable": true}

	# East-West Imperial Courier Road & stone river crossings connecting outer settlements
	if absi(gx - valley_center.x) >= 6 and absi(gx - valley_center.x) <= clampi(map_size / 4, 36, 96):
		var ew_y := valley_center.y + int(round(sin(float(gx) * 0.14 + float(world_seed % 11)) * 2.5))
		if gy == ew_y:
			var ew_tier := "outer" if absi(gx - valley_center.x) >= 24 else "mortal"
			return {"tile": TILE_PATH, "elev": 0, "tier": ew_tier, "walkable": true}

	# Winding mortal valley creek south of valley_center with central ford
	var creek_base := valley_center.y + 13
	var creek_y := creek_base + int(round(sin(float(gx) * 0.19 + float(world_seed % 17)) * 2.2))
	if (gy == creek_y or (gy == creek_y + 1 and posmod(gx, 3) != 0)) and absi(dx) <= 44:
		if absi(dx) <= 3:
			return {"tile": TILE_PATH, "elev": 0, "tier": "mortal", "walkable": true}
		return {"tile": TILE_WATER, "elev": 0, "tier": "mortal", "walkable": false}

	# Hermit broken temple patch
	if absi(gx - hermit_pos.x) + absi(gy - hermit_pos.y) <= 2:
		return {"tile": TILE_GRASS, "elev": 0, "tier": "mortal", "walkable": true}

	# 4 Wild guardian site biome patches
	for sid in site_positions.keys():
		var sp: Vector2i = site_positions[sid]
		if absi(gx - sp.x) + absi(gy - sp.y) <= 4:
			var s_tid := TILE_PEAK
			var s_tier := "inner"
			if sid == "beast_pool":
				s_tid = TILE_FOREST
				s_tier = "outer"
			elif sid == "blood_ruin":
				s_tid = TILE_BLOOD
				s_tier = "mortal"
			elif sid == "ghost_field":
				s_tid = TILE_GHOST
				s_tier = "mortal"
			return {"tile": s_tid, "elev": 0, "tier": s_tier, "walkable": true}

	# Continuous multi-octave noise terrain
	var n_elev := (_elev_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var n_moist := (_moist_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var n_forest := (_forest_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var n_spirit := (_spirit_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5

	var radial_slope := clampf((dist_center - 14.0) / 86.0, 0.0, 0.56)
	var north_slope := clampf(float(valley_center.y - gy) / 130.0, -0.14, 0.42)
	var h_score := radial_slope * 0.54 + north_slope * 0.16 + n_elev * 0.42
	if dist_center < 15.0:
		h_score = minf(h_score, 0.32)

	var tier := "mortal"
	var h_band := 0
	if h_score >= 0.72:
		tier = "inner"
		h_band = 2
	elif h_score >= 0.46:
		tier = "outer"
		h_band = 1

	# Natural river channels outside valley basin with regular stone bridges/fords
	if dist_center > 26.0 and absf(n_moist - 0.50) < 0.022 and h_band < 2:
		if posmod(gx, 28) <= 2 or posmod(gy, 28) <= 2:
			return {"tile": TILE_PATH, "elev": 0, "tier": tier, "walkable": true}
		return {"tile": TILE_WATER, "elev": 0, "tier": tier, "walkable": false}

	var tid := TILE_GRASS
	var is_walkable := true
	if tier == "inner":
		if n_spirit > 0.74:
			tid = TILE_VEIN
		elif n_elev > 0.76:
			tid = TILE_ROCK
		else:
			tid = TILE_PEAK
			if n_elev > 0.84 and dist_center > 34.0 and posmod(gx + gy, 7) != 0:
				is_walkable = false
	elif tier == "outer":
		if n_spirit > 0.77:
			tid = TILE_VEIN
		elif n_forest > 0.51 or n_moist > 0.62:
			tid = TILE_FOREST
		elif n_elev > 0.68:
			tid = TILE_ROCK
		else:
			tid = TILE_GRASS
	else:
		if n_forest > 0.53 or n_moist > 0.64:
			tid = TILE_FOREST
		elif n_moist > 0.50 and n_elev < 0.50 and dist_center < 32.0:
			tid = TILE_FERTILE
		elif n_elev > 0.76 and dist_center > 12.0:
			tid = TILE_ROCK
		else:
			tid = TILE_GRASS

	return {"tile": tid, "elev": 0, "tier": tier, "walkable": is_walkable}


## Returns the deterministic obstacle/resource type at g without allocating a chunk.
func resource_kind_at(g: Vector2i) -> String:
	if g.x < 2 or g.x >= map_size - 2 or g.y < 2 or g.y >= map_size - 2:
		return ""
	if _starter_nodes_by_coord.has(g):
		return String((_starter_nodes_by_coord[g] as Dictionary).get("kind", ""))
	if _starter_reserved.has(g):
		return ""
	var cell := sample_cell(g.x, g.y)
	if not bool(cell.get("walkable", false)):
		return ""
	var tid := String(cell.get("tile", ""))
	if tid == TILE_PATH or tid == TILE_BLOOD or tid == TILE_GHOST:
		return ""
	var h_band := 2 if String(cell.get("tier", "mortal")) == "inner" else (1 if String(cell.get("tier", "mortal")) == "outer" else 0)
	return _roll_resource_kind(g.x, g.y, tid, h_band)


func _roll_resource_kind(gx: int, gy: int, tid: String, h_band: int) -> String:
	var dist_center := Vector2(float(gx - valley_center.x), float(gy - valley_center.y)).length()
	if dist_center <= 7.5:
		return ""
	var n_forest := (_forest_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var n_ore := (_ore_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var n_spirit := (_spirit_noise.get_noise_2d(float(gx), float(gy)) + 1.0) * 0.5
	var roll := cell_randf(gx, gy, 101)

	if tid == TILE_VEIN or (n_spirit > 0.72 and dist_center > 16.0):
		if h_band >= 1 and n_spirit > 0.77 and roll < 0.34:
			return "spirit_jade"
		if roll < 0.30:
			return "spirit_vein"
		return ""
	if n_ore > 0.64:
		if roll < 0.17:
			return "coal"
		if roll < 0.31:
			return "iron"
		if roll < 0.40:
			return "stone"
		return ""
	if tid == TILE_FOREST or n_forest > 0.57:
		if roll < 0.44:
			return "bamboo" if cell_randf(gx, gy, 202) < 0.38 else "pine"
		if roll < 0.48:
			return "herb"
		if roll < 0.52:
			return "berry"
		return ""
	if tid == TILE_ROCK:
		if roll < 0.14:
			return "coal"
		if roll < 0.25:
			return "iron"
		if roll < 0.42:
			return "stone"
		return ""
	if tid == TILE_PEAK:
		if roll < 0.08:
			return "spirit_jade" if n_spirit > 0.62 else "spirit_vein"
		if roll < 0.17:
			return "stone"
		return ""
	if tid == TILE_FERTILE:
		if roll < 0.075:
			return "herb"
		if roll < 0.115:
			return "berry"
		return ""
	if tid == TILE_GRASS:
		if roll < 0.07:
			return "pine"
		if roll < 0.095:
			return "stone"
		if roll < 0.11:
			return "coal"
		if roll < 0.145:
			return "berry"
	return ""


func generate_chunk(
	cx: int,
	cy: int,
	modified_resources: Dictionary = {},
	slain_beasts: Dictionary = {}
) -> Dictionary:
	var start_x := cx * CHUNK_SIZE
	var start_y := cy * CHUNK_SIZE
	if not bounds.intersects(Rect2i(start_x, start_y, CHUNK_SIZE, CHUNK_SIZE)):
		return {}

	var tiles := PackedStringArray()
	var elevs := PackedByteArray()
	var walkables := PackedByteArray()
	tiles.resize(CHUNK_SIZE * CHUNK_SIZE)
	elevs.resize(CHUNK_SIZE * CHUNK_SIZE)
	walkables.resize(CHUNK_SIZE * CHUNK_SIZE)

	var chunk_resources: Array[Dictionary] = []
	var chunk_decals: Array[Dictionary] = []
	var chunk_beasts: Array[Dictionary] = []

	for ly in range(CHUNK_SIZE):
		var gy := start_y + ly
		for lx in range(CHUNK_SIZE):
			var gx := start_x + lx
			var idx := ly * CHUNK_SIZE + lx
			var cell := sample_cell(gx, gy)
			var tid := String(cell.tile)
			var is_walk := bool(cell.walkable)

			tiles[idx] = tid
			elevs[idx] = 0
			walkables[idx] = 1 if is_walk else 0

			if gx < 2 or gx >= map_size - 2 or gy < 2 or gy >= map_size - 2:
				continue

			var gp := Vector2i(gx, gy)
			if _starter_nodes_by_coord.has(gp):
				var rn_s: Dictionary = (_starter_nodes_by_coord[gp] as Dictionary).duplicate()
				_apply_res_mod(rn_s, gp, modified_resources)
				chunk_resources.append(rn_s)
				continue

			if _starter_reserved.has(gp) or not is_walk:
				continue
			if tid == TILE_PATH or tid == TILE_BLOOD or tid == TILE_GHOST:
				continue

			var h_band := 2 if String(cell.tier) == "inner" else (1 if String(cell.tier) == "outer" else 0)
			var kind := _roll_resource_kind(gx, gy, tid, h_band)
			if not kind.is_empty():
				var rn := _make_resource_node(coord_uid(gx, gy), kind, gp)
				_apply_res_mod(rn, gp, modified_resources)
				chunk_resources.append(rn)
				continue

			var dr := cell_randf(gx, gy, 303)
			var prop_name := ""
			if tid == TILE_GRASS:
				if dr < 0.06:
					prop_name = "decal_flowers_1"
				elif dr < 0.12:
					prop_name = "decal_flowers_2"
				elif dr < 0.44:
					prop_name = "decal_grass_tuft"
			elif tid == TILE_FOREST or tid == TILE_FERTILE:
				if dr < 0.34:
					prop_name = "decal_grass_tuft"
			if not prop_name.is_empty():
				chunk_decals.append({
					"prop": prop_name,
					"grid_pos": gp,
					"offset": Vector2(
						(cell_randf(gx, gy, 404) - 0.5) * 44.0,
						(cell_randf(gx, gy, 505) - 0.5) * 17.0
					),
					"scale": 0.95 + cell_randf(gx, gy, 606) * 0.65,
				})

	var buid := beast_chunk_uid(cx, cy)
	if not slain_beasts.has(buid):
		var mid_g := Vector2i(start_x + CHUNK_SIZE / 2, start_y + CHUNK_SIZE / 2)
		var cdist := Vector2(float(mid_g.x - valley_center.x), float(mid_g.y - valley_center.y)).length()
		if cdist >= 22.0 and mid_g.x >= 4 and mid_g.x < map_size - 4 and mid_g.y >= 4 and mid_g.y < map_size - 4:
			var b_roll := cell_randf(cx, cy, 777)
			if b_roll < 0.32:
				var bx := start_x + 3 + int(cell_hash(cx, cy, 801) % (CHUNK_SIZE - 6))
				var by := start_y + 3 + int(cell_hash(cx, cy, 802) % (CHUNK_SIZE - 6))
				var bg := Vector2i(bx, by)
				var bcell := sample_cell(bx, by)
				if bool(bcell.walkable) and String(bcell.tile) != TILE_PATH and not _starter_reserved.has(bg):
					var btier := 1
					if cdist >= 58.0:
						btier = 3 if b_roll < 0.16 else 2
					elif cdist >= 32.0:
						btier = 2 if b_roll < 0.22 else 1
					chunk_beasts.append({
						"uid": buid,
						"tier": btier,
						"grid_pos": bg,
					})

	return {
		"coord": Vector2i(cx, cy),
		"tiles": tiles,
		"elevs": elevs,
		"walkables": walkables,
		"resources": chunk_resources,
		"decals": chunk_decals,
		"beasts": chunk_beasts,
		"last_used_tick": 0,
	}


func _apply_res_mod(rn: Dictionary, gp: Vector2i, modified_resources: Dictionary) -> void:
	if modified_resources.has(gp):
		var m: Dictionary = modified_resources[gp]
		rn["amount"] = int(m.get("amount", rn.amount))
		rn["depleted"] = bool(m.get("depleted", false))
		if rn.depleted:
			rn["prop"] = ""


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
		"berry":
			return {"uid": uid, "kind": "berry", "res_type": "grain", "prop": "prop_herb_patch", "grid_pos": gp, "amount": 95, "max_amount": 95, "depleted": false, "label": "山林野果丛"}
		"spirit_jade":
			return {"uid": uid, "kind": "spirit_jade", "res_type": "spirit_jade", "prop": "prop_jade_vein", "grid_pos": gp, "amount": 110, "max_amount": 110, "depleted": false, "label": "灵玉矿簇"}
		_:
			return {"uid": uid, "kind": "spirit_vein", "res_type": "spirit_stone", "prop": "prop_spirit_vein", "grid_pos": gp, "amount": 100, "max_amount": 100, "depleted": false, "label": "下品灵石晶簇"}
