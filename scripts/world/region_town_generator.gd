extends RefCounted
class_name RegionTownGenerator
## Generates full-scale 2.5D isometric Song/Ming town layouts (14-22 buildings, street grid, plaza, NPCs) for explored world regions.

const BuildingDataScript := preload("res://scripts/data/building_data.gd")
const PlacementValidatorScript := preload("res://scripts/world/placement_validator.gd")

const MAP_SIZE: int = 36


static func generate_town(region: Dictionary, region_state: Dictionary = {}) -> Dictionary:
	var region_id: String = str(region.get("id", "town_qingxi"))
	var kind: String = str(region.get("kind", "town"))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(region_id.hash())) + 104729

	# 0 = grass/ground, 1 = stone_road, 2 = brick_road, 3 = plaza, 4 = water_canal
	var tiles: Array = []
	for x in range(MAP_SIZE):
		var col: Array = []
		for y in range(MAP_SIZE):
			col.append(0)
		tiles.append(col)

	# Main cross avenues (2 tiles wide)
	for i in range(2, MAP_SIZE - 2):
		tiles[17][i] = 1
		tiles[18][i] = 1
		tiles[i][17] = 1
		tiles[i][18] = 1

	# Secondary loop avenues
	for i in range(6, MAP_SIZE - 6):
		tiles[8][i] = 2
		tiles[27][i] = 2
		tiles[i][8] = 2
		tiles[i][27] = 2

	# Central plaza around the teleport pillar
	for x in range(14, 22):
		for y in range(14, 22):
			tiles[x][y] = 3

	# Scenic canal on east-south side (crossed by avenues)
	for x in range(3, MAP_SIZE - 3):
		if x != 17 and x != 18 and x != 8 and x != 27:
			tiles[x][25] = 4

	var occupied: Dictionary = {}
	var buildings: Array[Dictionary] = []

	var try_place := func(bid: String, gx: int, gy: int, flip_h: bool = false) -> bool:
		var bdef: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		var bname: String = str(bdef.get("name", bid))
		var skey: String = str(bdef.get("sprite", "bldg_" + bid))
		var sz: int = 2 if PlacementValidatorScript.is_building_large(bid, skey) else 1
		if gx < 2 or gy < 2 or gx + sz > MAP_SIZE - 2 or gy + sz > MAP_SIZE - 2:
			return false
		for dx in range(sz):
			for dy in range(sz):
				var key := Vector2i(gx + dx, gy + dy)
				if occupied.has(key):
					return false
				var t: int = int(tiles[key.x][key.y])
				# Allow teleport_pillar on plaza (t == 3), block roads/water for others
				if bid != "teleport_pillar" and (t == 1 or t == 2 or t == 4):
					return false
		for dx in range(sz):
			for dy in range(sz):
				occupied[Vector2i(gx + dx, gy + dy)] = true
		buildings.append({
			"id": bid,
			"name": bname,
			"gx": gx,
			"gy": gy,
			"size": sz,
			"sprite": skey,
			"flip_h": flip_h,
		})
		return true

	# 1. Core Landmarks (always present)
	try_place.call("teleport_pillar", 16, 16, false)
	try_place.call("city_bell_tower", 19, 14, false)
	try_place.call("sect_embassy", 12, 19, false)
	try_place.call("river_pavilion", 21, 22, false)
	try_place.call("town_archway", 16, 12, false)
	try_place.call("town_archway", 12, 16, true)

	# 2. Gate & District Anchors
	if kind == "city" or kind == "sect_market":
		try_place.call("city_wall_gate", 16, 29, false)
		try_place.call("city_yamen", 13, 10, false)
	else:
		try_place.call("city_wall_gate", 16, 29, false)
		try_place.call("ancestral_hall", 13, 10, false)

	# 3. Commercial Street Blocks & Residences (structured candidate slots around avenues)
	var commercial_pool: Array[String] = [
		"street_shops", "street_shops", "town_inn", "market", "town_clinic",
		"town_winehouse", "village_teahouse", "town_theater", "city_guild_hall",
		"city_cultivator_inn", "city_tavern", "town_academy", "smithy",
	]
	if kind == "sect_market":
		commercial_pool = [
			"street_shops", "alchemy_pavilion", "herb_garden", "city_cultivator_inn",
			"sect_treasure_pavilion", "scripture_pavilion", "market", "city_hospital",
			"smithy", "talisman_hall", "street_shops", "town_winehouse",
		]
	elif kind == "outpost":
		commercial_pool = [
			"street_shops", "town_inn", "market", "town_clinic", "village_teahouse",
			"town_warehouse", "smithy", "village_watchtower", "brick_house", "town_wood_yard",
		]

	var slots: Array[Array] = [
		[14, 19, false], [19, 19, true], [14, 14, false],
		[10, 14, false], [10, 19, false], [21, 14, true], [21, 19, true],
		[10, 10, false], [21, 10, true], [10, 22, false], [14, 22, false],
		[19, 22, true], [10, 28, false], [21, 28, true], [6, 14, false],
		[6, 19, true], [29, 14, true], [29, 19, false], [13, 5, false], [20, 5, true],
	]

	var target_count: int = 18 if kind == "city" else (17 if kind == "sect_market" else 15)
	var pool_idx: int = 0
	for slot in slots:
		if buildings.size() >= target_count:
			break
		var bid: String = commercial_pool[pool_idx % commercial_pool.size()]
		pool_idx += 1
		try_place.call(bid, int(slot[0]), int(slot[1]), bool(slot[2]))

	# Fallback fill with residential brick houses / gentry manors if any slot failed due to 2x2 size
	var extra_pool: Array[String] = ["brick_house", "street_shops", "hut", "village_granary", "town_warehouse"]
	var guard: int = 0
	while buildings.size() < 14 and guard < 40:
		guard += 1
		var rx: int = rng.randi_range(5, MAP_SIZE - 6)
		var ry: int = rng.randi_range(5, MAP_SIZE - 6)
		var ebid: String = extra_pool[guard % extra_pool.size()]
		try_place.call(ebid, rx, ry, rng.randf() < 0.5)

	# 4. Bustling Town NPCs walking avenues & plaza
	var npc_roles: Array[String] = ["行商", "货郎", "散修", "茶客", "书生", "掌柜", "巡防卫士", "药师"]
	var npcs: Array[Dictionary] = []
	var npc_count: int = 16 if (kind == "city" or kind == "sect_market") else 12
	for i in range(npc_count):
		var on_ns: bool = (i % 2 == 0)
		var gx: float = float(17 + (i % 2)) if on_ns else float(rng.randi_range(6, MAP_SIZE - 7))
		var gy: float = float(rng.randi_range(6, MAP_SIZE - 7)) if on_ns else float(17 + (i % 2))
		npcs.append({
			"id": i,
			"role": npc_roles[i % npc_roles.size()],
			"gx": gx,
			"gy": gy,
			"axis": "y" if on_ns else "x",
			"dir": 1.0 if (i % 3 == 0) else -1.0,
			"speed": rng.randf_range(0.6, 1.35),
		})

	return {
		"region_id": region_id,
		"region_name": str(region.get("name", region_id)),
		"kind": kind,
		"map_size": MAP_SIZE,
		"tiles": tiles,
		"buildings": buildings,
		"npcs": npcs,
		"teleport_active": bool(region_state.get("teleport_active", false)),
		"entry_paid": bool(region_state.get("entry_paid", false)),
	}
