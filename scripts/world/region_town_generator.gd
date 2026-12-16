extends RefCounted
class_name RegionTownGenerator
## Generates grand multi-district 2.5D isometric Nine-Provinces towns, sect mountain markets, and fort outposts.
## Features canal moats, stone arch bridges, mountain cliff terraces, wall fortifications, parks, and 20-34 buildings.

const BuildingDataScript := preload("res://scripts/data/building_data.gd")
const PlacementValidatorScript := preload("res://scripts/world/placement_validator.gd")

const DEFAULT_MAP_SIZE: int = 46


static func generate_town(region: Dictionary, region_state: Dictionary = {}) -> Dictionary:
	var region_id: String = str(region.get("id", "town_qingxi"))
	var kind: String = str(region.get("type", region.get("kind", "town")))
	var map_sz: int = 52 if kind == "city" else (38 if kind == "outpost" else 46)
	var mid: int = map_sz / 2
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(region_id.hash())) + 104729

	# 0 = grass, 1 = bluestone avenue, 2 = brick lane, 3 = carved plaza,
	# 4 = river/moat water, 5 = stone arch bridge, 6 = mountain terrace rock,
	# 7 = timber dock pier, 8 = spirit jade courtyard
	var tiles: Array = []
	for x in range(map_sz):
		var col: Array = []
		for y in range(map_sz):
			col.append(0)
		tiles.append(col)

	# Background terrain biome sculpting per town archetype
	if kind == "sect_market":
		for x in range(map_sz):
			for y in range(map_sz):
				var edge_nw: int = mini(x, y)
				if edge_nw <= 4 or (edge_nw <= 7 and (x + y) % 3 == 0):
					tiles[x][y] = 6
		for x in range(mid - 7, mid + 7):
			for y in range(mid - 7, mid + 7):
				tiles[x][y] = 8
	elif kind == "city" or kind == "town":
		for x in range(mid - 5, mid + 5):
			for y in range(mid - 5, mid + 5):
				tiles[x][y] = 3

	# Main cross boulevards (2 tiles wide)
	for i in range(2, map_sz - 2):
		tiles[mid - 1][i] = 1
		tiles[mid][i] = 1
		tiles[i][mid - 1] = 1
		tiles[i][mid] = 1

	# Inner & outer ring roads creating distinct districts
	var inner_off: int = 9
	var outer_off: int = maxi(13, mid - 6)
	for i in range(mid - outer_off, mid + outer_off + 1):
		for off in [-inner_off, inner_off]:
			var ax: int = mid + off
			var ay: int = mid + off
			if ax > 2 and ax < map_sz - 2:
				tiles[ax][i] = 2 if int(tiles[ax][i]) == 0 else int(tiles[ax][i])
			if ay > 2 and ay < map_sz - 2:
				tiles[i][ay] = 2 if int(tiles[i][ay]) == 0 else int(tiles[i][ay])

	# Winding Grand Canal / Moat river + Stone Arch Bridges + Harbor Docks
	var river_y_base: int = mid + (11 if kind != "outpost" else 8)
	var canal_ys: Array[int] = []
	for x in range(1, map_sz - 1):
		var ry: int = river_y_base + int(round(sin(float(x) * 0.22) * 1.4))
		canal_ys.append(ry)
		for dy in range(2):
			var wy: int = clampi(ry + dy, 3, map_sz - 4)
			var is_road: bool = (x >= mid - 1 and x <= mid) or (x == mid - inner_off) or (x == mid + inner_off)
			tiles[x][wy] = 5 if is_road else 4
	if kind == "city" or kind == "town":
		for x in range(mid + 3, mid + 8):
			if x - 1 >= 0 and x - 1 < canal_ys.size():
				var pier_y: int = clampi(canal_ys[x - 1] - 3, 3, map_sz - 6)
				if int(tiles[x][pier_y]) == 0 and int(tiles[x][pier_y + 1]) != 4:
					tiles[x][pier_y] = 7

	# Western mountain stream for sect markets
	if kind == "sect_market":
		for y in range(2, map_sz - 2):
			var rx: int = 8 + int(round(cos(float(y) * 0.25) * 1.1))
			if int(tiles[rx][y]) == 1 or int(tiles[rx][y]) == 2 or y == mid or y == mid - 1:
				tiles[rx][y] = 5
			else:
				tiles[rx][y] = 4

	var occupied: Dictionary = {}
	var buildings: Array[Dictionary] = []

	var try_place := func(bid: String, gx: int, gy: int, flip_h: bool = false, allow_wall: bool = false) -> bool:
		var bdef: Dictionary = BuildingDataScript.BUILDINGS.get(bid, {})
		var bname: String = str(bdef.get("name", bid))
		var skey: String = str(bdef.get("sprite", "bldg_" + bid))
		var sz: int = 2 if PlacementValidatorScript.is_building_large(bid, skey) else 1
		if gx < 2 or gy < 2 or gx + sz > map_sz - 2 or gy + sz > map_sz - 2:
			return false
		for dx in range(sz):
			for dy in range(sz):
				var key := Vector2i(gx + dx, gy + dy)
				if occupied.has(key):
					return false
				var t: int = int(tiles[key.x][key.y])
				if t == 4 or t == 5:
					return false
				if bid != "teleport_pillar" and (t == 1 or t == 2):
					return false
				if not allow_wall and t == 6:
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

	# 1. Core Landmarks
	try_place.call("teleport_pillar", mid - 1, mid - 1, false)
	try_place.call("city_bell_tower", mid + 2, mid - 4, false)
	try_place.call("sect_embassy", mid - 5, mid + 2, false)
	try_place.call("river_pavilion", mid + 3, river_y_base - 3, false)
	try_place.call("town_archway", mid - 1, mid - 6, false)
	try_place.call("town_archway", mid - 6, mid - 1, true)

	# 2. Inner-City Fortified Gatehouses & Wall Perimeter
	var wall_r: int = maxi(12, mid - 8)
	var wall_id: String = "sect_wall" if kind == "sect_market" else ("city_wall" if kind == "city" else "town_wall")
	var gate_id: String = "city_wall_gate" if kind != "outpost" else "town_archway"
	try_place.call(gate_id, mid - 1, mid + wall_r - 2, false, true)
	try_place.call(gate_id, mid - 1, mid - wall_r, false, true)
	if kind == "city" or kind == "town" or kind == "sect_market":
		for wi in range(mid - wall_r + 2, mid + wall_r - 1, 2):
			if abs(wi - mid) > 2:
				try_place.call(wall_id, wi, mid - wall_r, false, true)
				try_place.call(wall_id, wi, mid + wall_r - 1, false, true)
				try_place.call(wall_id, mid - wall_r, wi, true, true)
				try_place.call(wall_id, mid + wall_r - 1, wi, true, true)
		var guard_bldg: String = "sword_stele" if kind == "sect_market" else ("city_tower_wall" if kind == "city" else "mortal_crossbow_tower")
		try_place.call(guard_bldg, mid - wall_r + 2, mid + wall_r - 3, false)
		try_place.call(guard_bldg, mid + wall_r - 3, mid + wall_r - 3, true)

	# 3. Administrative & Grand District Anchors
	if kind == "city":
		try_place.call("city_yamen", mid - 6, mid - 5, false)
		try_place.call("mortal_customs_hall", mid + 2, mid + 2, false)
		try_place.call("mortal_river_dock", mid + 5, river_y_base - 3, false)
		try_place.call("city_imperial_college", mid - 7, mid - 11, false)
	elif kind == "sect_market":
		try_place.call("sect_main_hall", mid - 5, mid - 6, false)
		try_place.call("scripture_pavilion", mid + 3, mid - 7, false)
		try_place.call("alchemy_pavilion", mid - 7, mid + 3, false)
	else:
		try_place.call("ancestral_hall", mid - 5, mid - 5, false)
		try_place.call("mortal_escort_agency", mid + 3, mid + 2, false)

	# 4. Rich Multi-District Building Pools
	var commercial_pool: Array[String] = [
		"street_shops", "street_shops", "town_inn", "market", "town_clinic",
		"town_winehouse", "village_teahouse", "town_theater", "city_guild_hall",
		"city_cultivator_inn", "city_tavern", "town_academy", "smithy",
		"city_bathhouse", "mortal_escort_agency", "mortal_armory", "mortal_martial_yard",
		"city_hospital", "city_mansion_block", "city_granary", "city_treasury",
	]
	if kind == "sect_market":
		commercial_pool = [
			"street_shops", "alchemy_pavilion", "herb_garden", "city_cultivator_inn",
			"sect_treasure_pavilion", "scripture_pavilion", "market", "city_hospital",
			"smithy", "talisman_hall", "street_shops", "town_winehouse",
			"cave_dao_pavilion", "sword_stele", "transmission_tower", "sect_guild",
		]
	elif kind == "outpost":
		commercial_pool = [
			"street_shops", "town_inn", "market", "town_clinic", "village_teahouse",
			"town_warehouse", "smithy", "village_watchtower", "brick_house", "town_wood_yard",
			"mortal_crossbow_tower", "mortal_martial_yard",
		]

	var slots: Array[Vector2i] = []
	for ox in range(-14, 15, 3):
		for oy in range(-14, 15, 3):
			if abs(ox) <= 2 and abs(oy) <= 2:
				continue
			slots.append(Vector2i(mid + ox, mid + oy))

	var target_total: int = int(region.get("town_size", 18)) + (12 if kind == "city" else 8)
	target_total = clampi(target_total, 22, 46)
	for i in range(slots.size()):
		if buildings.size() >= target_total:
			break
		var s: Vector2i = slots[(i * 7 + rng.randi_range(0, 3)) % slots.size()]
		var bid: String = commercial_pool[rng.randi() % commercial_pool.size()]
		try_place.call(bid, s.x, s.y, rng.randf() < 0.45)

	var extra_pool: Array[String] = ["brick_house", "street_shops", "hut", "village_granary", "town_warehouse", "town_winehouse", "city_silkworm_yard"]
	for _attempt in range(100):
		if buildings.size() >= target_total:
			break
		var gx: int = rng.randi_range(4, map_sz - 6)
		var gy: int = rng.randi_range(4, map_sz - 6)
		var bid: String = extra_pool[rng.randi() % extra_pool.size()]
		try_place.call(bid, gx, gy, rng.randf() < 0.5)

	# 5. Decorative Landscape Props (Ancient Pines, Bamboo Groves, Spirit Rocks)
	var props: Array[Dictionary] = []
	for _pi in range(44):
		var px: int = rng.randi_range(2, map_sz - 3)
		var py: int = rng.randi_range(2, map_sz - 3)
		var key := Vector2i(px, py)
		if occupied.has(key):
			continue
		var pt: int = int(tiles[px][py])
		if pt != 0 and pt != 6 and pt != 8:
			continue
		occupied[key] = true
		var pk: String = "bamboo" if (kind == "sect_market" and rng.randf() < 0.55) else ("rock" if (pt == 6 or rng.randf() < 0.22) else "pine")
		props.append({"gx": px, "gy": py, "kind": pk})

	# 6. Living Street Pedestrians & Patrol Guards
	var npcs: Array[Dictionary] = []
	var npc_count: int = 24 if kind == "city" else (20 if kind in ["town", "sect_market"] else 14)
	var roles: Array[String] = ["行商", "百姓", "游方修士", "镇卫护院", "采买伙计", "茶客", "押镖武师"]
	for i in range(npc_count):
		var on_ns: bool = (i % 2 == 0)
		var gx: float = float(mid - 1 + (i % 2)) + rng.randf_range(-0.2, 0.2) if on_ns else float(rng.randi_range(5, map_sz - 6))
		var gy: float = float(rng.randi_range(5, map_sz - 6)) if on_ns else float(mid - 1 + (i % 2)) + rng.randf_range(-0.2, 0.2)
		npcs.append({
			"id": i,
			"role": roles[i % roles.size()],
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
		"map_size": map_sz,
		"center_g": Vector2(float(mid), float(mid)),
		"tiles": tiles,
		"buildings": buildings,
		"props": props,
		"npcs": npcs,
		"teleport_active": bool(region_state.get("teleport_active", false)),
		"entry_paid": bool(region_state.get("entry_paid", false)),
	}
