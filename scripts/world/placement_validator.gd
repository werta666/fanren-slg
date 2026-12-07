extends RefCounted
class_name PlacementValidator
## Unified 1x1 and 2x2 footprint, elevation, resource, cave, and NPC settlement placement validator.

const BuildingDataScript := preload("res://scripts/data/building_data.gd")

const LARGE_BUILDINGS: Array[String] = [
	"gentry_manor", "ancestral_hall",
	"city_wall_gate", "city_yamen", "immortal_abode", "spirit_vein_mine", "sect_main_hall",
	"alchemy_pavilion", "scripture_tower", "immortal_palace", "yao_tree", "demon_forge",
	"cave_storage_hall", "sect_qiankun_vault", "sect_treasure_pavilion",
	"city_imperial_college", "sect_spirit_spring", "sect_stargaze_tower",
	"sect_inheritance_hall", "sect_elder_peak", "sect_airship_dock",
	"cave_guard_formation", "sect_sword_terrace",
	"city_bell_tower", "river_pavilion", "sect_embassy",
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
	var map_sz := int(game_state.map_size) if game_state != null else 512
	var base_elev := -999
	var elev_mismatch := false

	for fp in fp_list:
		if fp.x < 2 or fp.x > map_sz - 3 or fp.y < 2 or fp.y > map_sz - 3:
			blocked.append(fp)
			continue
		if world_map != null:
			if not bool(world_map.call("is_tile_walkable", fp)):
				blocked.append(fp)
				continue
			var ev := int(world_map.call("get_elevation_at", fp))
			if base_elev == -999:
				base_elev = ev
			elif ev != base_elev:
				elev_mismatch = true
				blocked.append(fp)
				continue
			if bool(world_map.call("is_point_blocked", fp)):
				blocked.append(fp)
				continue

	if elev_mismatch:
		return {"ok": false, "reason": "地势高低不平，大型建筑需建在平坦地块！", "blocked_cells": blocked}
	if not blocked.is_empty():
		return {"ok": false, "reason": "此地势险峻或有林木/建筑/聚落阻挡！", "blocked_cells": blocked}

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
