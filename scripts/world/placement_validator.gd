extends RefCounted
class_name PlacementValidator
## Shared footprint and placement checks for the playable meadow.

const BuildingDataScript := preload("res://scripts/data/building_data.gd")
const CLEARANCE_RADIUS := 1

const LARGE_BUILDINGS: Array[String] = [
	"gentry_manor", "ancestral_hall",
	"city_wall_gate", "city_yamen", "immortal_abode", "spirit_vein_mine", "sect_main_hall",
	"alchemy_pavilion", "scripture_tower", "immortal_palace", "yao_tree", "demon_forge",
	"cave_storage_hall", "sect_qiankun_vault", "sect_treasure_pavilion",
	"city_imperial_college", "sect_spirit_spring", "sect_stargaze_tower",
	"sect_inheritance_hall", "sect_elder_peak", "sect_airship_dock",
	"cave_guard_formation", "sect_sword_terrace",
	"city_bell_tower", "river_pavilion", "sect_embassy",
	"mortal_escort_agency", "mortal_mechanism_hall", "mortal_river_dock", "mortal_customs_hall",
]

const LARGE_SPRITES: Array[String] = [
	"bldg_gentry_manor", "bldg_ancestral_hall", "bldg_alchemy_pavilion", "bldg_scripture_tower",
	"bldg_immortal_palace", "bldg_yao_tree", "bldg_demon_forge", "bldg_city_wall_gate",
	"bldg_city_yamen", "bldg_immortal_abode", "bldg_spirit_vein_mine", "bldg_sect_main_hall",
	"bldg_suzerain_camp", "bldg_cave_storage_hall", "bldg_sect_qiankun_vault",
	"bldg_sect_treasure_pavilion", "bldg_city_imperial_college", "bldg_sect_spirit_spring",
	"bldg_sect_stargaze_tower", "bldg_sect_inheritance_hall", "bldg_sect_elder_peak",
	"bldg_sect_airship_dock", "bldg_cave_spirit_tower", "bldg_sect_thunder_tower",
	"bldg_npc_village", "bldg_npc_town",
	"bldg_city_bell_tower", "bldg_river_pavilion", "bldg_sect_embassy",
]


static func is_building_large(bid: String, sprite_key: String = "") -> bool:
	if bid in LARGE_BUILDINGS:
		return true
	if not sprite_key.is_empty() and sprite_key in LARGE_SPRITES:
		return true
	return false


static func get_footprint(bid: String, origin: Vector2i, sprite_key: String = "") -> Array[Vector2i]:
	if is_building_large(bid, sprite_key):
		return [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
	return [origin]


static func get_npc_settlement_footprint(origin: Vector2i) -> Array[Vector2i]:
	return [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]


static func is_wall_building(bid: String) -> bool:
	return bool(BuildingDataScript.BUILDINGS.get(bid, {}).get("is_wall", false))


static func get_clearance_cells(bid: String, origin: Vector2i, sprite_key: String = "") -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if is_wall_building(bid):
		return cells
	var footprint := get_footprint(bid, origin, sprite_key)
	var seen: Dictionary = {}
	for fp in footprint:
		seen[fp] = true
	for fp in footprint:
		for oy in range(-CLEARANCE_RADIUS, CLEARANCE_RADIUS + 1):
			for ox in range(-CLEARANCE_RADIUS, CLEARANCE_RADIUS + 1):
				var g := fp + Vector2i(ox, oy)
				if not seen.has(g):
					seen[g] = true
					cells.append(g)
	return cells


static func _is_footprint_too_close(footprint: Array[Vector2i], candidate: Dictionary) -> bool:
	for fp in footprint:
		for oy in range(-CLEARANCE_RADIUS, CLEARANCE_RADIUS + 1):
			for ox in range(-CLEARANCE_RADIUS, CLEARANCE_RADIUS + 1):
				if candidate.has(fp + Vector2i(ox, oy)):
					return true
	return false


static func is_clearance_blocked(game_state: Node, bid: String, origin: Vector2i, sprite_key: String = "", ignore_uid: int = -1) -> bool:
	if game_state == null or is_wall_building(bid):
		return false
	var candidate: Dictionary = {}
	for fp in get_footprint(bid, origin, sprite_key):
		candidate[fp] = true
	for b in game_state.buildings:
		if int(b.get("uid", -1)) == ignore_uid:
			continue
		var bbid := String(b.get("id", ""))
		if is_wall_building(bbid):
			continue
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var bspr := String(BuildingDataScript.BUILDINGS.get(bbid, {}).get("sprite", ""))
		if _is_footprint_too_close(get_footprint(bbid, bpos, bspr), candidate):
			return true
	for s in game_state.npc_settlements:
		if not (s is Dictionary) or String(s.get("stance", "neutral")) == "annexed":
			continue
		var sg: Vector2i = s.get("grid_pos", Vector2i.ZERO)
		if _is_footprint_too_close(get_npc_settlement_footprint(sg), candidate):
			return true
		for sat in s.get("buildings", []):
			if not (sat is Dictionary):
				continue
			var sat_id := String(sat.get("id", "hut"))
			if is_wall_building(sat_id):
				continue
			var soff: Vector2i = sat.get("offset", Vector2i.ZERO)
			var sat_spr := String(BuildingDataScript.BUILDINGS.get(sat_id, {}).get("sprite", ""))
			if _is_footprint_too_close(get_footprint(sat_id, sg + soff, sat_spr), candidate):
				return true
	return false


static func collect_structure_occupied_cells(game_state: Node) -> Dictionary:
	var occ: Dictionary = {}
	if game_state == null:
		return occ
	for b in game_state.buildings:
		var bid := String(b.get("id", ""))
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var cfg: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		var spr := String(cfg.get("sprite", ""))
		for fp in get_footprint(bid, bpos, spr):
			occ[fp] = true
	for s in game_state.npc_settlements:
		if not (s is Dictionary) or String(s.get("stance", "neutral")) == "annexed":
			continue
		var sg: Vector2i = s.get("grid_pos", Vector2i.ZERO)
		for fp in get_npc_settlement_footprint(sg):
			occ[fp] = true
		for sat in s.get("buildings", []):
			if not (sat is Dictionary):
				continue
			var soff: Vector2i = sat.get("offset", Vector2i.ZERO)
			var sat_id := String(sat.get("id", "hut"))
			var sat_cfg: Dictionary = BuildingDataScript.BUILDINGS.get(sat_id, {})
			var sat_spr := String(sat_cfg.get("sprite", ""))
			for sfp in get_footprint(sat_id, sg + soff, sat_spr):
				occ[sfp] = true
	return occ


static func validate_building_placement(world_map: Node, game_state: Node, bid: String, origin: Vector2i) -> Dictionary:
	var cfg: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
	if cfg.is_empty():
		return {"ok": false, "reason": "未知建筑类型", "blocked_cells": [] as Array[Vector2i]}
	var spr := String(cfg.get("sprite", ""))
	var fp_list := get_footprint(bid, origin, spr)
	var blocked: Array[Vector2i] = []
	var reason := ""
	for fp in fp_list:
		var cell_reason: String = game_state.plot_block_reason(fp) if game_state != null else ""
		if cell_reason.is_empty() and world_map != null and world_map.is_point_blocked(fp):
			cell_reason = "该地块无法建造"
		if not cell_reason.is_empty():
			blocked.append(fp)
			if reason.is_empty():
				reason = cell_reason

	if not blocked.is_empty():
		return {"ok": false, "reason": reason, "blocked_cells": blocked}

	if game_state != null:
		var gs_check: Dictionary = game_state.can_place_building(bid, origin)
		if not bool(gs_check.get("ok", false)):
			return {"ok": false, "reason": String(gs_check.get("reason", "无法建造")), "blocked_cells": fp_list}
	return {"ok": true, "reason": "", "blocked_cells": [] as Array[Vector2i]}


static func find_clear_settlement_anchor(generator: Variant, preferred: Vector2i, map_size: int, search_radius: int, occupied: Dictionary, footprint_size: int = 2) -> Vector2i:
	if generator == null:
		return preferred
	var best := preferred
	var best_score := 999999.0
	for r in range(0, search_radius + 1):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r and r > 0:
					continue
				var cand := Vector2i(clampi(preferred.x + dx, 6, map_size - 8), clampi(preferred.y + dy, 6, map_size - 8))
				var valid := true
				var base_e := -999
				for oy in range(footprint_size):
					for ox in range(footprint_size):
						var g := cand + Vector2i(ox, oy)
						if occupied.has(g):
							valid = false
							break
						var cell: Dictionary = generator.sample_cell(g.x, g.y)
						if not bool(cell.get("walkable", false)):
							valid = false
							break
						var ev := int(cell.get("elev", 0))
						if base_e == -999:
							base_e = ev
						elif ev != base_e:
							valid = false
							break
					if not valid:
						break
				if valid:
					var dist_score := float(dx * dx + dy * dy)
					if dist_score < best_score:
						best_score = dist_score
						best = cand
						if r == 0:
							return best
		if best_score < 999999.0:
			return best
	return best
