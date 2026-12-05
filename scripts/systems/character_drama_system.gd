extends RefCounted
class_name CharacterDramaSystem
## Resident memory logbook and low-frequency monthly micro-drama generator.

const MAX_MEMORIES: int = 8

static func add_memory(res: Dictionary, text: String, year: int, month: int) -> void:
	if text.is_empty():
		return
	var mem_v: Variant = res.get("memories", [])
	var mems: Array = (mem_v as Array).duplicate() if mem_v is Array else []
	mems.append("[%d年%d月] %s" % [year, month, text])
	while mems.size() > MAX_MEMORIES:
		mems.remove_at(0)
	res["memories"] = mems

static func _find_resident_idx(residents: Array, uid: int) -> int:
	for i in range(residents.size()):
		if int(residents[i].get("uid", -1)) == uid:
			return i
	return -1

static func _set_relation_tag(res_a: Dictionary, uid_b: int, tag: String) -> void:
	var rels_v: Variant = res_a.get("relationships", {})
	var rels: Dictionary = (rels_v as Dictionary).duplicate(true) if rels_v is Dictionary else {}
	rels[uid_b] = tag
	res_a["relationships"] = rels

static func _has_relation_tag(res_a: Dictionary, uid_b: int, tag: String) -> bool:
	var rels_v: Variant = res_a.get("relationships", {})
	if not (rels_v is Dictionary):
		return false
	var rels: Dictionary = rels_v
	if rels.has(uid_b) and rels[uid_b] is String and String(rels[uid_b]) == tag:
		return true
	var key_s: String = str(uid_b)
	if rels.has(key_s):
		var v: Variant = rels[key_s]
		if v is String and String(v) == tag:
			return true
	return false

static func tick_monthly_drama(gs: Node) -> Dictionary:
	if gs == null:
		return {}
	var rng_v: Variant = gs.get("rng")
	var rng: RandomNumberGenerator = rng_v if rng_v is RandomNumberGenerator else RandomNumberGenerator.new()
	if rng.randf() > 0.18:
		return {}

	var res_v: Variant = gs.get("residents")
	if not (res_v is Array):
		return {}
	var residents: Array = res_v
	var yr: int = int(gs.get("year"))
	var mo: int = int(gs.get("month"))

	var active_indices: Array[int] = []
	for i in range(residents.size()):
		var r: Dictionary = residents[i]
		if int(r.get("away_months", 0)) <= 0 and int(r.get("injury_months", 0)) <= 0:
			active_indices.append(i)
	if active_indices.is_empty():
		return {}

	var roll: float = rng.randf()
	if roll < 0.35 and active_indices.size() >= 2:
		return _try_sparring_drama(residents, active_indices, rng, yr, mo)
	elif roll < 0.62 and active_indices.size() >= 1:
		return _try_cave_loot_choice(gs, residents, active_indices, rng, yr, mo)
	elif roll < 0.84 and active_indices.size() >= 1:
		return _try_rival_poach_choice(gs, residents, active_indices, rng, yr, mo)
	elif active_indices.size() >= 2:
		return _try_cross_race_bond(residents, active_indices, rng, yr, mo)
	return {}

static func _try_sparring_drama(residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var idx_a: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
	var idx_b: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
	if idx_a == idx_b:
		return {}
	var ra: Dictionary = residents[idx_a]
	var rb: Dictionary = residents[idx_b]
	var uid_a: int = int(ra.get("uid", -1))
	var uid_b: int = int(rb.get("uid", -1))
	var name_a: String = String(ra.get("name", "弟子"))
	var name_b: String = String(rb.get("name", "同门"))

	if _has_relation_tag(ra, uid_b, "切磋宿敌"):
		if rng.randf() < 0.45:
			_set_relation_tag(ra, uid_b, "惺惺相惜")
			_set_relation_tag(rb, uid_a, "惺惺相惜")
			ra["dao_heart"] = minf(100.0, float(ra.get("dao_heart", 80.0)) + 4.0)
			rb["dao_heart"] = minf(100.0, float(rb.get("dao_heart", 80.0)) + 4.0)
			ra["mood"] = minf(100.0, float(ra.get("mood", 75.0)) + 10.0)
			rb["mood"] = minf(100.0, float(rb.get("mood", 75.0)) + 10.0)
			add_memory(ra, "与%s演武尽释前嫌，道心通透" % name_b, yr, mo)
			add_memory(rb, "与%s演武尽释前嫌，道心通透" % name_a, yr, mo)
			residents[idx_a] = ra
			residents[idx_b] = rb
			return {
				"kind": "sparring_reconcile",
				"title": "演武释怀",
				"message": "【同门和解】%s 与 %s 于演武场切磋百招后相视一笑，宿怨尽消、道心各增！" % [name_a, name_b],
				"tone": "jade",
				"actor_uid": uid_a,
				"target_uid": uid_b,
				"choices": [],
			}
		return {}

	var pers_a: String = String(ra.get("personality", "diligent"))
	var pers_b: String = String(rb.get("personality", "diligent"))
	if pers_a in ["unruly", "sword_hearted"] or pers_b in ["unruly", "sword_hearted"]:
		_set_relation_tag(ra, uid_b, "切磋宿敌")
		_set_relation_tag(rb, uid_a, "切磋宿敌")
		ra["mood"] = maxf(25.0, float(ra.get("mood", 75.0)) - 6.0)
		rb["mood"] = maxf(25.0, float(rb.get("mood", 75.0)) - 6.0)
		add_memory(ra, "与%s演武争锋，结下切磋宿敌之约" % name_b, yr, mo)
		add_memory(rb, "与%s演武争锋，结下切磋宿敌之约" % name_a, yr, mo)
		residents[idx_a] = ra
		residents[idx_b] = rb
		return {
			"kind": "sparring_rivalry",
			"title": "演武争锋",
			"message": "【同门较劲】%s 与 %s 切磋剑诀各不相让，互立「切磋宿敌」之誓，誓要压过对方一头！" % [name_a, name_b],
			"tone": "warn",
			"actor_uid": uid_a,
			"target_uid": uid_b,
			"choices": [],
		}
	return {}

static func _try_cave_loot_choice(gs: Node, residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var pending_v: Variant = gs.get("pending_encounter")
	if pending_v is Dictionary and not (pending_v as Dictionary).is_empty():
		return {}
	var idx: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
	var r: Dictionary = residents[idx]
	var uid: int = int(r.get("uid", -1))
	var rname: String = String(r.get("name", "弟子"))
	return {
		"id": "drama_cave_loot_%d_%d_%d" % [uid, yr, mo],
		"kind": "cave_loot_hoard",
		"actor_uid": uid,
		"title": "弟子私藏秘宝 · %s" % rname,
		"story": "%s 巡山归来时在古修遗迹暗格拾得一枚灵光内蕴的古玉简与十余块灵石，正犹豫是否如数上交宗门宝库。" % rname,
		"choices": [
			{"id": "turn_in", "label": "全数充公（宗门灵石 +18，赐予嘉奖稳固道心）"},
			{"id": "keep_private", "label": "准其私留参悟（%s 修为与心境大增）" % rname},
		],
	}

static func _try_rival_poach_choice(gs: Node, residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var pending_v: Variant = gs.get("pending_encounter")
	if pending_v is Dictionary and not (pending_v as Dictionary).is_empty():
		return {}
	var best_idx: int = -1
	var best_score: int = -1
	for i in active_indices:
		var r: Dictionary = residents[i]
		var root_id: String = String(r.get("root_id", r.get("root", "mortal_none")))
		var score: int = int(r.get("wuxing", 60)) + (25 if root_id in ["heaven", "mutant", "dual"] else 0)
		if score > best_score:
			best_score = score
			best_idx = i
	if best_idx < 0:
		return {}

	var target: Dictionary = residents[best_idx]
	var uid: int = int(target.get("uid", -1))
	var rname: String = String(target.get("name", "弟子"))
	var sect_name: String = "赤霄宗"
	var npc_v: Variant = gs.get("npc_settlements")
	if npc_v is Array and not (npc_v as Array).is_empty():
		var npcs: Array = npc_v
		var pick: Variant = npcs[rng.randi_range(0, npcs.size() - 1)]
		if pick is Dictionary:
			sect_name = String((pick as Dictionary).get("name", sect_name))

	return {
		"id": "drama_poach_%d_%d_%d" % [uid, yr, mo],
		"kind": "rival_poach",
		"actor_uid": uid,
		"sect_name": sect_name,
		"title": "邻宗挖角风波 · %s" % sect_name,
		"story": "%s 暗中遣使递来重金拜帖，许以真传丹药拉拢我宗良才【%s】，宗门上下议论纷纷。" % [sect_name, rname],
		"choices": [
			{"id": "counter_gift", "label": "厚赐灵石安抚（灵石 -15，%s 死心塌地）" % rname},
			{"id": "stern_refuse", "label": "严辞斥退使者（考验 %s 道心，若忠义则道心大涨）" % rname},
		],
	}

static func _try_cross_race_bond(residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	for attempt in range(4):
		var idx_a: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
		var idx_b: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
		if idx_a == idx_b:
			continue
		var ra: Dictionary = residents[idx_a]
		var rb: Dictionary = residents[idx_b]
		var race_a: String = String(ra.get("race", "human"))
		var race_b: String = String(rb.get("race", "human"))
		if race_a == race_b:
			continue
		var uid_a: int = int(ra.get("uid", -1))
		var uid_b: int = int(rb.get("uid", -1))
		if _has_relation_tag(ra, uid_b, "跨族知音"):
			continue
		_set_relation_tag(ra, uid_b, "跨族知音")
		_set_relation_tag(rb, uid_a, "跨族知音")
		ra["mood"] = minf(100.0, float(ra.get("mood", 75.0)) + 12.0)
		rb["mood"] = minf(100.0, float(rb.get("mood", 75.0)) + 12.0)
		var name_a: String = String(ra.get("name", "弟子"))
		var name_b: String = String(rb.get("name", "同门"))
		add_memory(ra, "与异族同门%s月下论道，结为跨族知音" % name_b, yr, mo)
		add_memory(rb, "与异族同门%s月下论道，结为跨族知音" % name_a, yr, mo)
		residents[idx_a] = ra
		residents[idx_b] = rb
		return {
			"kind": "cross_race_bond",
			"title": "跨族羁绊",
			"message": "【殊途同归】%s 与异族同门 %s 月下共赏灵脉霞光，抛却种族成见结为「跨族知音」！" % [name_a, name_b],
			"tone": "gold",
			"actor_uid": uid_a,
			"target_uid": uid_b,
			"choices": [],
		}
	return {}

static func resolve_choice(gs: Node, enc: Dictionary, choice_id: String) -> String:
	if gs == null:
		return "宗门事务已记录。"
	var res_v: Variant = gs.get("residents")
	if not (res_v is Array):
		return "未找到门人名录。"
	var residents: Array = res_v
	var uid: int = int(enc.get("actor_uid", -1))
	var idx: int = _find_resident_idx(residents, uid)
	var yr: int = int(gs.get("year"))
	var mo: int = int(gs.get("month"))
	var kind: String = String(enc.get("kind", ""))

	if kind == "cave_loot_hoard" and idx >= 0:
		var r: Dictionary = residents[idx]
		var rname: String = String(r.get("name", "弟子"))
		if choice_id == "turn_in":
			var resources_v: Variant = gs.get("resources")
			if resources_v is Dictionary:
				var resources: Dictionary = resources_v
				resources["spirit_stone"] = float(resources.get("spirit_stone", 0.0)) + 18.0
			r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 4.0)
			r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 6.0)
			add_memory(r, "将遗迹所得宝物悉数上交宗门，获长老嘉许", yr, mo)
			residents[idx] = r
			return "【公私分明】%s 上交遗迹灵石 +18，宗门嘉奖使其道心与心情同步提升！" % rname
		else:
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 45.0
			r["xinjing"] = mini(99, int(r.get("xinjing", 60)) + 3)
			r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 10.0)
			add_memory(r, "独得古修遗迹玉简，暗中参悟修为精进", yr, mo)
			residents[idx] = r
			return "【机缘独享】%s 暗自参悟古玉简，修为与心境大幅精进！" % rname

	if kind == "rival_poach" and idx >= 0:
		var r2: Dictionary = residents[idx]
		var rname2: String = String(r2.get("name", "弟子"))
		var sect_name: String = String(enc.get("sect_name", "邻宗"))
		if choice_id == "counter_gift":
			var resources_v2: Variant = gs.get("resources")
			if resources_v2 is Dictionary:
				var resources2: Dictionary = resources_v2
				resources2["spirit_stone"] = maxf(0.0, float(resources2.get("spirit_stone", 0.0)) - 15.0)
			r2["mood"] = minf(100.0, float(r2.get("mood", 75.0)) + 15.0)
			r2["dao_heart"] = minf(100.0, float(r2.get("dao_heart", 80.0)) + 6.0)
			add_memory(r2, "拒绝%s重金挖角，获宗门厚赐安抚" % sect_name, yr, mo)
			residents[idx] = r2
			return "【厚恩留才】宗门赐下 15 灵石厚赏，%s 感动不已，婉拒了 %s 使者！" % [rname2, sect_name]
		else:
			var pers: String = String(r2.get("personality", "diligent"))
			if pers == "unruly" and float(r2.get("mood", 75.0)) < 50.0:
				r2["mood"] = maxf(20.0, float(r2.get("mood", 75.0)) - 10.0)
				add_memory(r2, "因%s挖角风波心生波澜" % sect_name, yr, mo)
				residents[idx] = r2
				return "【人心浮动】虽斥退了 %s 使者，但 %s 心中仍有些许不甘。" % [sect_name, rname2]
			r2["dao_heart"] = minf(100.0, float(r2.get("dao_heart", 80.0)) + 8.0)
			add_memory(r2, "当众斥退%s挖角使者，忠义护宗" % sect_name, yr, mo)
			residents[idx] = r2
			return "【忠义护宗】%s 义正辞严斥退 %s 使者，道心愈发坚定（+8）！" % [rname2, sect_name]

	return "门中琐事已妥善处置。"
