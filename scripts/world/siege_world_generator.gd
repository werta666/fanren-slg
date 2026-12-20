extends RefCounted
class_name SiegeWorldGenerator
## Generates 44x44 multi-biome tactical isometric Siege & Sect-Assault maps linked to Neighbor Cities, Nine-Provinces Towns, and Rival Sects.

const WorldAtlasDataScript := preload("res://scripts/data/world_atlas_data.gd")
const BuildingDataScript := preload("res://scripts/data/building_data.gd")
const MortalMilitaryDataScript := preload("res://scripts/data/mortal_military_data.gd")
const SiegeCampaignSystemScript := preload("res://scripts/systems/siege_campaign_system.gd")
const SectRosterSystemScript := preload("res://scripts/systems/sect_roster_system.gd")

const MAP_SIZE: int = 44


static func generate_siege(gs: Node, target_kind: String, target_id: String, squad_uids: Array = []) -> Dictionary:
	var info: Dictionary = SiegeCampaignSystemScript.build_target_info(gs, target_kind, target_id)
	if info.is_empty():
		return {}

	var sq: Dictionary = SiegeCampaignSystemScript._compute_squad_power(gs, squad_uids)
	var region_type: String = ""
	if target_kind == "atlas_town":
		var reg: Dictionary = WorldAtlasDataScript.get_region(target_id)
		region_type = str(reg.get("type", "town"))

	var biome: String = "frontier_fort"
	if target_kind == "rival_sect" or region_type == "sect_market":
		biome = "immortal_sect_peak"
	elif target_kind == "atlas_town" and (region_type == "city" or region_type == "town"):
		biome = "grand_river_city"

	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs((target_kind + ":" + target_id).hash())) + 4099

	# Tiles: 0=grass, 1=bluestone road, 2=brick road, 3=plaza, 4=moat water, 5=stone bridge, 6=mountain rock, 8=spirit jade
	var tiles: Array = []
	for x in range(MAP_SIZE):
		var col: Array = []
		for y in range(MAP_SIZE):
			col.append(0)
		tiles.append(col)

	var mid: int = MAP_SIZE / 2 # 22

	if biome == "immortal_sect_peak":
		# Steep rocky mountain peak & spirit-jade terraces across the entire mountain approach
		for x in range(MAP_SIZE):
			for y in range(MAP_SIZE):
				if x <= 8 or x >= MAP_SIZE - 9 or y <= 4:
					tiles[x][y] = 6
				elif y <= 31 and (x <= 10 or x >= MAP_SIZE - 11):
					tiles[x][y] = 6
				elif (x + y) % 5 == 0 and y <= 29:
					tiles[x][y] = 6
		for x in range(12, 32):
			for y in range(6, 25):
				if int(tiles[x][y]) != 6:
					tiles[x][y] = 8
	else:
		for x in range(13, 31):
			for y in range(8, 22):
				tiles[x][y] = 3 if biome == "grand_river_city" else 2

	# Main Southern Assault Avenue & Bridge Fords
	for y in range(7, MAP_SIZE - 3):
		tiles[mid - 1][y] = 8 if biome == "immortal_sect_peak" else 1
		tiles[mid][y] = 8 if biome == "immortal_sect_peak" else 1
	for x in range(11, 33):
		if int(tiles[x][18]) != 6:
			tiles[x][18] = 8 if biome == "immortal_sect_peak" else 2

	# Defensive Moat (River Cities / Forts) OR Mountain Cliff Chasm with Jade Stair-Bridges (Immortal Sect Peak)
	for x in range(5, MAP_SIZE - 5):
		for dy in range(2):
			var my: int = 27 + dy
			var on_bridge: bool = (x >= mid - 1 and x <= mid) or (x >= 12 and x <= 13) or (x >= 30 and x <= 31)
			if biome == "immortal_sect_peak":
				tiles[x][my] = 8 if on_bridge else 6
			else:
				tiles[x][my] = 5 if on_bridge else 4
		if biome == "grand_river_city":
			if x < 11 or x > 32:
				tiles[x][22] = 4

	# Build Structures (Gates, Walls, Towers, Array Pillars, Core Citadel)
	var wall_hp_base: float = float(info.get("wall_hp", 180.0))
	var garrison_pow: float = float(info.get("garrison_power", 120.0))
	var form_pow: float = float(info.get("formation_power", 0.0))
	var structures: Array[Dictionary] = []
	var s_uid: int = 1

	var wall_id: String = "sect_wall" if biome == "immortal_sect_peak" else ("city_wall" if biome == "grand_river_city" else "town_wall")
	var gate_id: String = "cave_guard_formation" if biome == "immortal_sect_peak" else ("town_archway" if biome == "frontier_fort" else "city_wall_gate")
	var tower_id: String = "sword_stele" if biome == "immortal_sect_peak" else ("city_tower_wall" if biome == "grand_river_city" else "mortal_crossbow_tower")
	var core_id: String = "sect_main_hall" if biome == "immortal_sect_peak" else ("city_yamen" if biome == "grand_river_city" else "city_bell_tower")

	var add_struct := func(bid: String, role: String, gx: int, gy: int, hp: float, range_t: float = 0.0, dmg: float = 0.0, protects_core: bool = false) -> void:
		var bcfg: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		structures.append({
			"uid": s_uid,
			"id": bid,
			"name": String(bcfg.get("name", bid)),
			"sprite": String(bcfg.get("sprite", "bldg_" + bid)),
			"role": role,
			"gx": gx,
			"gy": gy,
			"hp": hp,
			"max_hp": hp,
			"range_tiles": range_t,
			"atk_dmg": dmg,
			"atk_cd": 0.0,
			"protects_core": protects_core,
		})
		s_uid += 1

	# Gatehouse blocking main southern bridge
	add_struct.call(gate_id, "gate", mid - 1, 24, maxf(140.0, wall_hp_base * 0.95), 0.0, 0.0, false)
	# Flanking Wall Segments at gy = 24
	for wx in range(10, 34, 2):
		if wx >= mid - 2 and wx <= mid + 1:
			continue
		add_struct.call(wall_id, "wall", wx, 24, maxf(95.0, wall_hp_base * 0.50), 0.0, 0.0, false)

	# 2 Arrow / Sword Defense Towers behind gate
	var tower_dmg: float = maxf(16.0, garrison_pow * 0.14)
	add_struct.call(tower_id, "tower", 15, 22, maxf(160.0, wall_hp_base * 0.75), 7.5, tower_dmg, false)
	add_struct.call(tower_id, "tower", 28, 22, maxf(160.0, wall_hp_base * 0.75), 7.5, tower_dmg, false)

	# Protective Array Pillars ONLY for Immortal Sect Peak (cities have bell-tower bastions instead)
	if biome == "immortal_sect_peak":
		var pillar_hp: float = maxf(180.0, form_pow * 0.9 + 120.0)
		add_struct.call("spirit_array", "array_pillar", 14, 14, pillar_hp, 6.5, tower_dmg * 0.85, true)
		add_struct.call("spirit_array", "array_pillar", 29, 14, pillar_hp, 6.5, tower_dmg * 0.85, true)
	elif biome == "grand_river_city":
		add_struct.call("city_bell_tower", "tower", 14, 15, maxf(190.0, wall_hp_base * 0.7), 6.5, tower_dmg * 0.85, false)
		add_struct.call("mortal_crossbow_tower", "tower", 29, 15, maxf(160.0, wall_hp_base * 0.6), 7.0, tower_dmg * 0.75, false)

	# Decorative / Secondary Inner Town Buildings (non-blocking flavor)
	add_struct.call("street_shops", "decor", 12, 19, 90.0, 0.0, 0.0, false)
	add_struct.call("town_inn" if biome != "immortal_sect_peak" else "alchemy_pavilion", "decor", 30, 19, 90.0, 0.0, 0.0, false)

	# Core Objective Command Hall
	var core_hp: float = maxf(260.0, wall_hp_base * 1.15 + garrison_pow * 0.85)
	add_struct.call(core_id, "core", mid - 1, 10, core_hp, 6.0, tower_dmg * 0.9, false)

	# Spawn Ally Units (real squad from GameState)
	var ally_units: Array[Dictionary] = []
	var uids: Array = sq.get("uids", [])
	for i in range(uids.size()):
		var uid_i: int = int(uids[i])
		var r: Dictionary = gs.get_resident(uid_i)
		if r.is_empty():
			continue
		var troop_id: String = String(r.get("mortal_troop", "none"))
		var tcfg: Dictionary = MortalMilitaryDataScript.get_troop(troop_id)
		var eval_pow: float = float(r.get("evaluation", {}).get("power", 48.0))
		var realm_s: String = String(r.get("realm", "mortal"))
		var is_cult: bool = realm_s != "mortal"
		var hp: float = maxf(160.0, eval_pow * 2.5 + float(tcfg.get("hp_bonus", 0.0)))
		var atk: float = maxf(22.0, eval_pow * 0.36)
		var range_t: float = float(tcfg.get("range_tiles", 3.6 if is_cult else 1.8))
		var is_aoe: bool = bool(tcfg.get("aoe", false)) or is_cult
		var wall_mult: float = float(tcfg.get("wall_mult", 1.1 if not is_cult else 1.25))
		var sheet := "cultivator" if is_cult else "militia"
		var gx: float = float(mid - 5 + (i % 4) * 3.0)
		var gy: float = float(32 + int(i / 4) * 3.0)
		var badge := ""
		if troop_id != "none":
			badge = "[" + String(tcfg.get("name", "")) + "]"
		ally_units.append({
			"uid": uid_i,
			"name": String(r.get("name", "门人")) + badge,
			"sheet": sheet,
			"gx": gx,
			"gy": gy,
			"hp": hp,
			"max_hp": hp,
			"atk": atk,
			"range_tiles": range_t,
			"aoe": is_aoe,
			"wall_mult": wall_mult,
			"speed": 3.4,
			"cd": 0.0,
		})

	# Fallback Militia Vanguard if squad somehow tiny
	if ally_units.is_empty():
		ally_units.append({
			"uid": 99001, "name": "护村先锋", "sheet": "militia",
			"gx": float(mid), "gy": 34.0, "hp": 220.0, "max_hp": 220.0,
			"atk": 28.0, "range_tiles": 2.0, "aoe": false, "wall_mult": 1.2, "speed": 3.4, "cd": 0.0,
		})

	# Spawn Enemy Garrison + Named Sect Elders/Prodigies + Commander Boss
	var enemies: Array[Dictionary] = []
	var sect_boss_name := "护山大长老" if biome == "immortal_sect_peak" else ("守城统领" if biome == "grand_river_city" else "寨主头领")
	var named_elites: Array[Dictionary] = []
	if target_kind == "rival_sect" and gs != null and gs.has_method("find_universe_sect"):
		var target_sect: Dictionary = gs.call("find_universe_sect", target_id)
		if not target_sect.is_empty():
			var s_master := SectRosterSystemScript.get_sect_master(target_sect)
			if not s_master.is_empty():
				sect_boss_name = "%s·%s(%s)" % [String(s_master.get("role_title", "宗主")), String(s_master.get("name", "")), String(s_master.get("realm_name", ""))]
			for eld in SectRosterSystemScript.get_sect_elders(target_sect):
				named_elites.append(eld)
			for prd in SectRosterSystemScript.get_sect_prodigies(target_sect):
				named_elites.append(prd)

	var guard_count: int = clampi(4 + int(garrison_pow / 120.0), 4, 10)
	var e_hp: float = maxf(95.0, garrison_pow * 0.65)
	var e_atk: float = maxf(12.0, garrison_pow * 0.09)
	for gi in range(guard_count):
		var egx: float = float(14 + (gi % 5) * 4)
		var egy: float = float(21 - int(gi / 5) * 5)
		var g_name := "护宗剑侍" if biome == "immortal_sect_peak" else ("重甲城卫" if biome == "grand_river_city" else "守寨兵卒")
		var g_sheet := "wandering_cultivator" if biome == "immortal_sect_peak" else "militia"
		var g_hp := e_hp
		var g_atk := e_atk
		if gi < named_elites.size():
			var enpc: Dictionary = named_elites[gi]
			g_name = "%s·%s(%s)" % [String(enpc.get("role_title", "长老")), String(enpc.get("name", "")), String(enpc.get("realm_name", ""))]
			g_sheet = "elder" if String(enpc.get("role", "")) in ["grand_elder", "elder"] else "cultivator"
			g_hp = roundf(e_hp * 1.18)
			g_atk = roundf(e_atk * 1.15)
		enemies.append({
			"uid": 5000 + gi,
			"name": g_name,
			"sheet": g_sheet,
			"is_boss": false,
			"gx": egx,
			"gy": egy,
			"hp": g_hp,
			"max_hp": g_hp,
			"atk": g_atk,
			"range_tiles": 2.8 if biome == "immortal_sect_peak" else 1.8,
			"speed": 2.5,
			"cd": 0.0,
		})

	enemies.append({
		"uid": 5999,
		"name": sect_boss_name,
		"sheet": "elder" if biome == "immortal_sect_peak" else "gentry",
		"is_boss": true,
		"gx": float(mid),
		"gy": 14.0,
		"hp": maxf(220.0, garrison_pow * 1.45),
		"max_hp": maxf(220.0, garrison_pow * 1.45),
		"atk": maxf(22.0, garrison_pow * 0.16),
		"range_tiles": 3.4 if biome == "immortal_sect_peak" else 2.0,
		"speed": 2.8,
		"cd": 0.0,
	})

	return {
		"target_kind": target_kind,
		"target_id": target_id,
		"key": String(info.get("key", target_kind + ":" + target_id)),
		"target_name": String(info.get("target_name", "敌方重镇")),
		"biome": biome,
		"map_size": MAP_SIZE,
		"tiles": tiles,
		"structures": structures,
		"ally_units": ally_units,
		"enemies": enemies,
		"loot_rewards": info.get("loot_rewards", {}),
		"tax_reward": info.get("tax_reward", {}),
		"sect_manual_reward": String(info.get("sect_manual_reward", "")),
	}
