extends RefCounted
class_name CaveWorldSystem
## Procedural cave world layout, treasure/monster spawning, outpost upgrades, and monthly aura yields.

const CaveWorldsData := preload("res://scripts/data/cave_worlds_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")

const MAP_SIZE: int = 40
const CAMP_POS: Vector2i = Vector2i(20, 20)


static func create_outpost(cave: Dictionary, team_uids: Array, rng: RandomNumberGenerator) -> Dictionary:
	var biome_cfg: Dictionary = CaveWorldsData.pick_biome_for_cave(cave, rng)
	var biome_id: String = String(biome_cfg.get("id", "moss_grotto"))
	var cave_uid: int = int(cave.get("uid", rng.randi_range(1000, 99999)))
	var aura_base: int = int(biome_cfg.get("aura_base", 30))
	var is_ancient: bool = bool(biome_cfg.get("is_ancient_cave", cave.get("is_ancient_cave", false)))
	var min_realm_order: int = int(biome_cfg.get("min_realm_order", biome_cfg.get("min_realm", 0)))
	var min_team_size: int = int(biome_cfg.get("min_team_size", 1))
	var ancient_sect: String = String(biome_cfg.get("ancient_sect_name", cave.get("ancient_sect_name", "")))
	var reward_pool: Array = biome_cfg.get("reward_manual_pool", cave.get("reward_manual_pool", [])).duplicate()
	var outpost: Dictionary = {
		"cave_uid": cave_uid,
		"world_id": "cave_world_%d" % cave_uid,
		"biome_id": biome_id,
		"name": "%s · %s" % [String(cave.get("name", "古修洞府")), String(biome_cfg.get("name", "秘窟"))],
		"seed": int(rng.randi()),
		"map_size": MAP_SIZE,
		"aura_base": aura_base,
		"aura_current": float(aura_base),
		"min_realm": int(biome_cfg.get("min_realm", 0)),
		"min_realm_order": min_realm_order,
		"min_team_size": min_team_size,
		"is_ancient_cave": is_ancient,
		"ancient_sect_name": ancient_sect,
		"reward_manual_pool": reward_pool,
		"ancient_cleared": false,
		"team_uids": team_uids.duplicate(),
		"buildings": {
			"spirit_array": 0,
			"gather_post": 0,
			"guard_tower": 0,
		},
		"cleared_nodes": [],
		"cleared_monsters": [],
		"total_nodes": 12,
		"total_monsters": 8,
		"explored_pct": 0.0,
		"hazards_triggered": 0,
	}
	return outpost


static func check_ancient_cave_entry(gs: Node, cave_or_biome: Variant, team_uids: Array) -> Dictionary:
	var cfg: Dictionary = {}
	if cave_or_biome is String:
		cfg = CaveWorldsData.get_biome(String(cave_or_biome))
	elif cave_or_biome is Dictionary:
		var d: Dictionary = cave_or_biome as Dictionary
		if d.has("biome_id"):
			cfg = CaveWorldsData.get_biome(String(d.get("biome_id", "")))
		else:
			cfg = d
	var is_ancient: bool = bool(cfg.get("is_ancient_cave", false))
	if not is_ancient:
		return {"ok": true, "reason": ""}

	var min_team: int = clampi(int(cfg.get("min_team_size", 2)), 2, 5)
	var min_order: int = int(cfg.get("min_realm_order", cfg.get("min_realm", 4)))
	var cname: String = String(cfg.get("name", cfg.get("ancient_sect_name", "远古宗门遗址")))

	if team_uids.size() < min_team:
		return {
			"ok": false,
			"reason": "【%s】禁制重重，至少需 %d 名修士结阵入内（当前 %d 人）。" % [cname, min_team, team_uids.size()],
			"min_team_size": min_team,
			"min_realm_order": min_order,
		}

	if gs != null and gs.has_method("get_resident"):
		for raw_uid in team_uids:
			var uid: int = int(raw_uid)
			var res: Dictionary = gs.call("get_resident", uid)
			if res.is_empty():
				return {
					"ok": false,
					"reason": "【%s】队伍中存在无效修士成员。" % cname,
					"min_team_size": min_team,
					"min_realm_order": min_order,
				}
			var r_id: String = String(res.get("realm", "mortal"))
			var r_order: int = int(RealmData.get_realm(r_id).get("order", 0))
			if r_order < min_order:
				var req_name: String = _realm_name_for_order(min_order)
				return {
					"ok": false,
					"reason": "【%s】威压凛冽，%s 境界不足（需达到 %s）。" % [cname, String(res.get("name", "弟子")), req_name],
					"min_team_size": min_team,
					"min_realm_order": min_order,
				}

	return {"ok": true, "reason": "", "min_team_size": min_team, "min_realm_order": min_order}


static func _realm_name_for_order(order: int) -> String:
	for rid in RealmData.REALM_ORDER:
		var r: Dictionary = RealmData.get_realm(rid)
		if int(r.get("order", 0)) == order:
			return String(r.get("name", rid))
	return "高阶境界"


static func compute_aura(outpost: Dictionary) -> float:
	var base: float = float(outpost.get("aura_base", 30))
	var bldgs: Dictionary = outpost.get("buildings", {})
	var arr_lv: int = int(bldgs.get("spirit_array", 0))
	return base + float(arr_lv) * 18.0


static func generate_layout(outpost: Dictionary) -> Dictionary:
	var biome_id: String = String(outpost.get("biome_id", "moss_grotto"))
	var biome_cfg: Dictionary = CaveWorldsData.get_biome(biome_id)
	var tiles_cfg: Dictionary = biome_cfg.get("tiles", {})
	var wall_density: float = float(tiles_cfg.get("wall_density", 0.22))
	var liquid_type: String = String(tiles_cfg.get("liquid_type", "none"))
	var map_size: int = int(outpost.get("map_size", MAP_SIZE))

	var lrng: RandomNumberGenerator = RandomNumberGenerator.new()
	lrng.seed = int(outpost.get("seed", 12345))

	# 0 = floor, 1 = wall, 2 = liquid, 3 = camp_pad
	var grid: Array = []
	for x in range(map_size):
		var col: Array[int] = []
		for y in range(map_size):
			var is_border: bool = (x <= 1 or y <= 1 or x >= map_size - 2 or y >= map_size - 2)
			var dist_camp: int = absi(x - CAMP_POS.x) + absi(y - CAMP_POS.y)
			if is_border:
				col.append(1)
			elif dist_camp <= 3:
				col.append(3 if dist_camp <= 2 else 0)
			elif lrng.randf() < wall_density:
				col.append(1)
			elif liquid_type != "none" and lrng.randf() < 0.08:
				col.append(2)
			else:
				col.append(0)
		grid.append(col)

	# Carve guaranteed walkable corridors from camp in 4 directions
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for d in dirs:
		var cur: Vector2i = CAMP_POS
		for _step in range(14):
			cur += d
			if cur.x <= 2 or cur.y <= 2 or cur.x >= map_size - 3 or cur.y >= map_size - 3:
				break
			grid[cur.x][cur.y] = 0
			if lrng.randf() < 0.35:
				var perp: Vector2i = Vector2i(d.y, d.x)
				var side: Vector2i = cur + perp
				if side.x > 2 and side.y > 2 and side.x < map_size - 3 and side.y < map_size - 3:
					grid[side.x][side.y] = 0

	var floor_cells: Array[Vector2i] = []
	for x in range(3, map_size - 3):
		for y in range(3, map_size - 3):
			if int(grid[x][y]) == 0 and (absi(x - CAMP_POS.x) + absi(y - CAMP_POS.y)) >= 5:
				floor_cells.append(Vector2i(x, y))

	var cleared_nodes: Array = outpost.get("cleared_nodes", [])
	var cleared_monsters: Array = outpost.get("cleared_monsters", [])
	var treasures: Array = biome_cfg.get("treasures", [])
	var nodes: Array[Dictionary] = []
	var used_pos: Dictionary = {}

	var node_count: int = mini(12, floor_cells.size())
	for idx in range(node_count):
		if floor_cells.is_empty():
			break
		var pick_i: int = int(lrng.randi_range(0, floor_cells.size() - 1))
		var pos: Vector2i = floor_cells[pick_i]
		floor_cells.remove_at(pick_i)
		if used_pos.has(pos):
			continue
		used_pos[pos] = true
		var tmpl: Dictionary = treasures[idx % treasures.size()] if not treasures.is_empty() else {"type": "chest", "name": "洞府宝箱", "rewards": {"spirit_stone": 30}}
		var n_uid: int = 100 + idx
		nodes.append({
			"uid": n_uid,
			"kind": String(tmpl.get("type", "chest")),
			"name": String(tmpl.get("name", "洞府宝物")),
			"grid_pos": pos,
			"rewards": tmpl.get("rewards", {"spirit_stone": 25}).duplicate(true),
			"collected": cleared_nodes.has(n_uid),
		})

	var monster_ids: Array = biome_cfg.get("monsters", ["cave_bat"])
	var monsters: Array[Dictionary] = []
	var aura_base: int = int(outpost.get("aura_base", 30))
	var mon_count: int = mini(8, floor_cells.size())
	for m_idx in range(mon_count):
		if floor_cells.is_empty():
			break
		var m_pick: int = int(lrng.randi_range(0, floor_cells.size() - 1))
		var m_pos: Vector2i = floor_cells[m_pick]
		floor_cells.remove_at(m_pick)
		var mid: String = String(monster_ids[m_idx % monster_ids.size()])
		var m_uid: int = 500 + m_idx
		var base_hp: float = 120.0 + float(aura_base) * 2.2
		var base_pw: int = 80 + int(round(float(aura_base) * 1.4))
		monsters.append({
			"uid": m_uid,
			"id": mid,
			"name": mid,
			"grid_pos": m_pos,
			"hp": base_hp,
			"max_hp": base_hp,
			"power": base_pw,
			"defeated": cleared_monsters.has(m_uid),
		})

	return {
		"map_size": map_size,
		"camp_pos": CAMP_POS,
		"grid": grid,
		"nodes": nodes,
		"monsters": monsters,
		"biome_cfg": biome_cfg,
	}


static func get_upgrade_cost(b_id: String, cur_level: int) -> Dictionary:
	if not CaveWorldsData.OUTPOST_UPGRADES.has(b_id):
		return {}
	var cfg: Dictionary = CaveWorldsData.OUTPOST_UPGRADES[b_id]
	var base: Dictionary = cfg.get("base_cost", {})
	var mult: float = 1.0 + float(cur_level) * 0.75
	var out: Dictionary = {}
	for k in base.keys():
		out[k] = int(round(float(base[k]) * mult))
	return out


static func upgrade_outpost_building(gs: Node, cave_uid: int, b_id: String) -> Dictionary:
	if gs == null or not gs.cave_outposts.has(cave_uid):
		return {"ok": false, "message": "未找到对应洞府营地"}
	if not CaveWorldsData.OUTPOST_UPGRADES.has(b_id):
		return {"ok": false, "message": "未知营地设施"}

	var outpost: Dictionary = gs.cave_outposts[cave_uid]
	var bldgs: Dictionary = outpost.get("buildings", {})
	var cur_lv: int = int(bldgs.get(b_id, 0))
	var cfg: Dictionary = CaveWorldsData.OUTPOST_UPGRADES[b_id]
	var max_lv: int = int(cfg.get("max_level", 3))
	if cur_lv >= max_lv:
		return {"ok": false, "message": "【%s】已达最高等级" % String(cfg.get("name", b_id))}

	var cost: Dictionary = get_upgrade_cost(b_id, cur_lv)
	if not gs.spend_resources(cost):
		return {"ok": false, "message": "资源不足，无法扩建【%s】" % String(cfg.get("name", b_id))}

	bldgs[b_id] = cur_lv + 1
	outpost["buildings"] = bldgs
	outpost["aura_current"] = compute_aura(outpost)
	gs.cave_outposts[cave_uid] = outpost
	var msg: String = "【洞府营地】%s 扩建【%s】至 Lv.%d（当前灵气 %.0f）！" % [
		String(outpost.get("name", "洞府")),
		String(cfg.get("name", b_id)),
		cur_lv + 1,
		float(outpost["aura_current"]),
	]
	gs.log_message.emit(msg, "jade")
	return {"ok": true, "message": msg, "level": cur_lv + 1}


static func collect_node(gs: Node, outpost: Dictionary, node_uid: int, rewards: Dictionary) -> Dictionary:
	var cleared: Array = outpost.get("cleared_nodes", [])
	if cleared.has(node_uid):
		return {"ok": false, "message": "该处宝物已被收取"}
	cleared.append(node_uid)
	outpost["cleared_nodes"] = cleared
	var total_n: int = maxi(1, int(outpost.get("total_nodes", 12)))
	outpost["explored_pct"] = clampf(float(cleared.size()) / float(total_n) * 100.0, 0.0, 100.0)
	if gs != null and not rewards.is_empty():
		gs.add_resources(rewards)
		var cave_uid: int = int(outpost.get("cave_uid", -1))
		if cave_uid >= 0 and gs.cave_outposts.has(cave_uid):
			gs.cave_outposts[cave_uid] = outpost
	return {"ok": true, "rewards": rewards, "message": "收获洞府奇珍！"}


static func record_monster_defeated(gs: Node, outpost: Dictionary, monster_uid: int, rewards: Dictionary = {}) -> void:
	var cleared_m: Array = outpost.get("cleared_monsters", [])
	if not cleared_m.has(monster_uid):
		cleared_m.append(monster_uid)
		outpost["cleared_monsters"] = cleared_m
	if gs != null:
		if not rewards.is_empty():
			gs.add_resources(rewards)
		var cave_uid: int = int(outpost.get("cave_uid", -1))
		if cave_uid >= 0 and gs.cave_outposts.has(cave_uid):
			gs.cave_outposts[cave_uid] = outpost


static func try_award_ancient_clear(gs: Node, outpost: Dictionary) -> Dictionary:
	if not bool(outpost.get("is_ancient_cave", false)):
		return {"ok": false, "reason": "not_ancient"}
	if bool(outpost.get("ancient_cleared", false)):
		return {"ok": false, "reason": "already_cleared"}
	var total_m: int = maxi(1, int(outpost.get("total_monsters", 8)))
	var cleared_m: Array = outpost.get("cleared_monsters", [])
	if cleared_m.size() < total_m:
		return {"ok": false, "reason": "monsters_remaining"}

	outpost["ancient_cleared"] = true
	var pool: Array[String] = []
	var raw_pool: Array = outpost.get("reward_manual_pool", [])
	for mid_v in raw_pool:
		var mid := String(mid_v)
		if GameData != null and GameData.MANUALS.has(mid):
			pool.append(mid)

	# Also include matching high-tier ancient_cave manuals from GameData.MANUALS
	if GameData != null:
		for raw_k in GameData.MANUALS.keys():
			var m_dict: Variant = GameData.MANUALS[raw_k]
			if m_dict is Dictionary and String(m_dict.get("source_type", "")) == "ancient_cave":
				if int(m_dict.get("grade_tier", 0)) >= 9 and not pool.has(String(raw_k)):
					pool.append(String(raw_k))

	var awarded_id := ""
	if gs != null and not pool.is_empty():
		var unowned: Array[String] = []
		for mid in pool:
			if not gs.owned_manuals.has(mid):
				unowned.append(mid)
		var pick_from: Array[String] = unowned if not unowned.is_empty() else pool
		var idx: int = int(gs.rng.randi_range(0, pick_from.size() - 1)) if gs.rng != null else 0
		awarded_id = pick_from[idx]
		if gs.has_method("grant_manual"):
			gs.call("grant_manual", awarded_id)
		elif not gs.owned_manuals.has(awarded_id):
			gs.owned_manuals.append(awarded_id)
		var m_name: String = String(GameData.MANUALS.get(awarded_id, {}).get("name", awarded_id))
		var sect_name: String = String(outpost.get("ancient_sect_name", outpost.get("name", "远古宗门")))
		gs.log_message.emit("【远古秘境破阵】攻克「%s」遗址，获上古传承玉简【%s】！" % [sect_name, m_name], "gold")

	if gs != null:
		var cave_uid: int = int(outpost.get("cave_uid", -1))
		if cave_uid >= 0 and gs.cave_outposts.has(cave_uid):
			gs.cave_outposts[cave_uid] = outpost

	return {
		"ok": true,
		"awarded_manual": awarded_id,
		"ancient_sect_name": String(outpost.get("ancient_sect_name", "")),
	}


static func tick_month_outposts(gs: Node) -> void:
	if gs == null:
		return
	var outposts: Dictionary = gs.cave_outposts
	if outposts.is_empty():
		return

	var rng: RandomNumberGenerator = gs.rng
	var total_stone: float = 0.0
	var total_herb: float = 0.0

	for raw_uid in outposts.keys():
		var cave_uid: int = int(raw_uid)
		var outpost: Dictionary = outposts[raw_uid]
		var aura: float = compute_aura(outpost)
		outpost["aura_current"] = aura
		var bldgs: Dictionary = outpost.get("buildings", {})
		var gather_lv: int = int(bldgs.get("gather_post", 0))
		var guard_lv: int = int(bldgs.get("guard_tower", 0))
		var array_lv: int = int(bldgs.get("spirit_array", 0))

		var stone_gain: float = maxf(4.0, aura * 0.14) + float(gather_lv) * 12.0 + float(array_lv) * 5.0
		var herb_gain: float = 2.0 + float(gather_lv) * 5.0
		total_stone += stone_gain
		total_herb += herb_gain

		var biome_cfg: Dictionary = CaveWorldsData.get_biome(String(outpost.get("biome_id", "moss_grotto")))
		var hazard: Dictionary = biome_cfg.get("hazard", {})
		var hazard_chance: float = maxf(0.02, 0.16 - float(guard_lv) * 0.045)
		if not hazard.is_empty() and rng.randf() < hazard_chance:
			outpost["hazards_triggered"] = int(outpost.get("hazards_triggered", 0)) + 1
			var loss_stone: float = round(stone_gain * float(hazard.get("damage_ratio", 0.10)))
			total_stone = maxf(0.0, total_stone - loss_stone)
			gs.log_message.emit("【洞府险地】%s 触发「%s」，幸得营地抵御（损耗灵石 %.0f）。" % [
				String(outpost.get("name", "洞府")),
				String(hazard.get("name", "地脉异动")),
				loss_stone,
			], "warn")

		outposts[cave_uid] = outpost

	if total_stone > 0.0 or total_herb > 0.0:
		gs.add_resources({"spirit_stone": total_stone, "herb": total_herb})
		gs.log_message.emit("【洞府月产】%d 处洞府营地共采得灵石 +%.0f、灵草 +%.0f。" % [outposts.size(), total_stone, total_herb], "jade")
