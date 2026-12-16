extends RefCounted
class_name CharacterDramaSystem
## Resident memory logbook and low-frequency monthly micro-drama generator.

const RealmDataScript := preload("res://scripts/data/realm_data.gd")
const ProdigyDataScript := preload("res://scripts/data/prodigy_data.gd")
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
	if rng.randf() > 0.36:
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

	var mortal_only: bool = bool(gs.call("is_mortal_stage")) if gs.has_method("is_mortal_stage") else (int(gs.get("current_era")) == 0 and not bool(gs.get("qi_era_awakened")))
	var era_val: int = int(gs.get("current_era"))
	var qi_on: bool = bool(gs.get("qi_era_awakened"))
	var is_mortal_town: bool = String(gs.get("village_route")) == "mortal_town"

	var roll: float = rng.randf()
	if mortal_only:
		if roll < 0.72:
			var pick_m: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
			return trigger_personality_behavior_for(gs, pick_m)
		return _try_mortal_village_drama(gs, residents, active_indices, rng, yr, mo)

	if roll < 0.45:
		var pick_i: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
		var p_res: Dictionary = trigger_personality_behavior_for(gs, pick_i)
		if not p_res.is_empty():
			return p_res
	if roll < 0.60 and active_indices.size() >= 2:
		return _try_sparring_drama(residents, active_indices, rng, yr, mo)
	elif roll < 0.72 and era_val >= 1 and qi_on and active_indices.size() >= 1:
		return _try_cave_loot_choice(gs, residents, active_indices, rng, yr, mo)
	elif roll < 0.82 and era_val >= 1 and qi_on and not is_mortal_town and active_indices.size() >= 1:
		return _try_rival_poach_choice(gs, residents, active_indices, rng, yr, mo)
	elif roll < 0.90 and era_val >= 1 and active_indices.size() >= 2:
		return _try_dao_companion_bond(residents, active_indices, rng, yr, mo)
	elif roll < 0.95 and era_val >= 1 and qi_on and not is_mortal_town and active_indices.size() >= 1:
		return _try_rival_vendetta(gs, residents, active_indices, rng, yr, mo)
	elif era_val >= 1 and active_indices.size() >= 2:
		return _try_cross_race_bond(residents, active_indices, rng, yr, mo)
	return _try_mortal_village_drama(gs, residents, active_indices, rng, yr, mo)


static func trigger_personality_behavior_for(gs: Node, actor_idx: int) -> Dictionary:
	if gs == null:
		return {}
	var res_v: Variant = gs.get("residents")
	if not (res_v is Array):
		return {}
	var residents: Array = res_v
	if actor_idx < 0 or actor_idx >= residents.size():
		return {}
	var r: Dictionary = residents[actor_idx]
	var pers: String = String(r.get("personality", "diligent"))
	var uid: int = int(r.get("uid", -1))
	var rname: String = String(r.get("name", "门人"))
	var yr: int = int(gs.get("year"))
	var mo: int = int(gs.get("month"))
	var rng_v: Variant = gs.get("rng")
	var rng: RandomNumberGenerator = rng_v if rng_v is RandomNumberGenerator else RandomNumberGenerator.new()
	var pending_v: Variant = gs.get("pending_encounter")
	var has_pending := pending_v is Dictionary and not (pending_v as Dictionary).is_empty()

	var other_idx := -1
	if residents.size() >= 2:
		for _t in range(4):
			var cand := rng.randi_range(0, residents.size() - 1)
			if cand != actor_idx:
				other_idx = cand
				break

	var mortal_only: bool = bool(gs.call("is_mortal_stage")) if gs.has_method("is_mortal_stage") else (int(gs.get("current_era")) == 0 and not bool(gs.get("qi_era_awakened")))
	if mortal_only:
		return _trigger_mortal_personality_behavior(gs, residents, actor_idx, other_idx, pers, uid, rname, yr, mo, has_pending, rng)

	match pers:
		"greedy":
			if not has_pending:
				return {
					"id": "pers_greedy_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "greedy_skim",
					"actor_uid": uid,
					"title": "私扣坊市差价 · %s" % rname,
					"story": "性格【贪财重利】的 %s 在代办采买时暗自倒卖余粮与药材差价，腰包鼓了不少，此事被账房察觉。" % rname,
					"choices": [
						{"id": "confiscate", "label": "充公补库（银两 +28，%s 心情微降但守规矩）" % rname},
						{"id": "share_profit", "label": "三七分账留用（银两 +16，%s 忠诚与心情大涨）" % rname},
					],
				}
			if gs.has_method("add_resources"):
				gs.add_resources({"silver": 18.0})
			add_memory(r, "精打细算倒卖余货，为村中赚回银两", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_greedy", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【贪财生财】%s 逢低买入杂货转手倒卖，村库银两 +18！" % rname}

		"vengeful":
			if other_idx >= 0 and not has_pending:
				var rb: Dictionary = residents[other_idx]
				var bname: String = String(rb.get("name", "同门"))
				return {
					"id": "pers_vengeful_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "vengeful_duel",
					"actor_uid": uid,
					"target_uid": int(rb.get("uid", -1)),
					"title": "睚眦必报 · %s" % rname,
					"story": "%s 翻出旧账，指 %s 昔日言辞轻慢，在校场拔剑相向，誓要讨个高下。" % [rname, bname],
					"choices": [
						{"id": "allow_duel", "label": "准其比试分高下（两人实战修为大增，结下宿敌）"},
						{"id": "pacify", "label": "赐酒调停劝和（银两 -12，化解戾气稳固道心）"},
					],
				}
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 30.0
			add_memory(r, "铭记外敌耻辱，昼夜苦练杀伐招式", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_vengeful", "actor_uid": uid, "tone": "warn", "choices": [], "message": "【雪耻苦修】%s 心中戾气化为苦修动力，战意与修为大增！" % rname}

		"wanderlust":
			if gs.has_method("trigger_cave_spawn") and rng.randf() < 0.55:
				var cave: Dictionary = gs.trigger_cave_spawn(true)
				var cname := String(cave.get("name", "荒野古洞"))
				add_memory(r, "只身远眺山外迷雾，觅得%s踪迹" % cname, yr, mo)
				residents[actor_idx] = r
				return {"kind": "pers_wanderlust", "actor_uid": uid, "tone": "azure", "choices": [], "message": "【云游探秘】%s 不安于守拙，趁夜踏出迷雾边缘探得【%s】坐标！" % [rname, cname]}
			if gs.has_method("add_resources"):
				gs.add_resources({"herb": 10.0, "spirit_stone": 12.0})
			r["wuxing"] = mini(99, int(r.get("wuxing", 60)) + 2)
			add_memory(r, "四方行脚见闻广博，携奇草灵石归来", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_wanderlust", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【见闻历练】%s 远游采风归来，悟性 +2 并带回灵草 10、灵石 12！" % rname}

		"craft_obsessed":
			var unowned: Array[String] = []
			var bp_owned: Variant = gs.get("owned_artifact_blueprints")
			if bp_owned is Array:
				for aid in ProdigyDataScript.ORDERED_ARTIFACT_IDS:
					if not (bp_owned as Array).has(aid):
						unowned.append(aid)
			if not unowned.is_empty() and gs.has_method("grant_artifact_blueprint"):
				var pick_bp: String = unowned[rng.randi_range(0, unowned.size() - 1)]
				gs.grant_artifact_blueprint(pick_bp)
				add_memory(r, "终日枯坐打铁绘阵，豁然悟出百工器谱", yr, mo)
				residents[actor_idx] = r
				return {"kind": "pers_craft", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【匠魂顿悟】%s 痴迷百工彻夜推演，竟自创出全新法宝图谱！" % rname}
			if gs.has_method("add_resources"):
				gs.add_resources({"iron": 10.0})
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 22.0
			add_memory(r, "精研百炼火候，锻造手艺愈发精湛", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_craft", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【百工精进】%s 整修炉鼎工具，寒铁结余 +10！" % rname}

		"generous":
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 8.0})
			if other_idx >= 0:
				var rb2: Dictionary = residents[other_idx]
				rb2["mood"] = minf(100.0, float(rb2.get("mood", 75.0)) + 15.0)
				_set_relation_tag(r, int(rb2.get("uid", -1)), "生死之交")
				_set_relation_tag(rb2, uid, "生死之交")
				residents[other_idx] = rb2
			add_memory(r, "倾囊接济困苦邻里，赢尽全村敬重", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_generous", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【侠义散财】%s 慷慨解囊照拂同门伤患，全村民心 +8！" % rname}

		"reclusive":
			r["xinjing"] = mini(99, int(r.get("xinjing", 60)) + 4)
			r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 6.0)
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 36.0
			add_memory(r, "独居林下静参天道，不问俗务而修为暗涨", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_reclusive", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【清静独修】%s 闭关静坐数日，心境 +4、道心 +6、修为大幅精进！" % rname}

		"loyal_fool":
			r["loyalty"] = minf(100.0, float(r.get("loyalty", 75.0)) + 10.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 5.0})
			add_memory(r, "寒夜孤身巡查山门哨卡，寸步不离", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_loyal", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【赤诚护寨】%s 彻夜自发巡防村界，惊走窥伺宵小，民心 +5！" % rname}

		"cautious":
			if gs.has_method("add_resources"):
				gs.add_resources({"grain": 14.0, "talisman_guard": 1})
			add_memory(r, "提前排查粮仓受潮与门禁疏漏，防患未然", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_cautious", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【未雨绸缪】%s 细致核验库房封印与守夜排班，挽回灵谷 14 并添置护体符 1！" % rname}

		"diligent":
			if gs.has_method("add_resources"):
				gs.add_resources({"grain": 16.0, "wood": 12.0})
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 14.0
			add_memory(r, "披星戴月抢收灵谷砍柴，劳苦功高", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_diligent", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【勤能补拙】%s 黎明即起超额劳作，灵谷 +16、灵木 +12！" % rname}

		"sword_hearted":
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 42.0
			r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 5.0)
			add_memory(r, "月下听松风悟剑，剑鸣铿锵透彻灵台", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_sword", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【剑心通明】%s 望瀑布水势顿悟剑意，修为 +42、道心 +5！" % rname}

		"unruly":
			if not has_pending:
				return {
					"id": "pers_unruly_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "unruly_challenge",
					"actor_uid": uid,
					"title": "擅闯荒野立威 · %s" % rname,
					"story": "桀骜不驯的 %s 嫌门规束缚太严，私自出哨斩杀了一头林间妖狼，扛着兽皮兽血啸聚众人请功。" % rname,
					"choices": [
						{"id": "reward_brave", "label": "赏勇收心（得妖血+2、灵石+10，战意倍增）"},
						{"id": "punish_rule", "label": "依规申饬（%s 略微怨怼但不再擅离职守）" % rname},
					],
				}
			if gs.has_method("add_resources"):
				gs.add_resources({"beast_blood": 1})
			residents[actor_idx] = r
			return {"kind": "pers_unruly", "actor_uid": uid, "tone": "warn", "choices": [], "message": "【桀骜猎兽】%s 私自伏击妖兽得精血 +1！" % rname}

		"affectionate":
			var cured := false
			for i in range(residents.size()):
				var rt: Dictionary = residents[i]
				if String(rt.get("health_state", "healthy")) != "healthy" or float(rt.get("fatigue", 0.0)) >= 55.0:
					rt["fatigue"] = maxf(0.0, float(rt.get("fatigue", 0.0)) - 25.0)
					rt["mood"] = minf(100.0, float(rt.get("mood", 75.0)) + 14.0)
					if String(rt.get("health_state", "healthy")) != "healthy" and rng.randf() < 0.5:
						rt["health_state"] = "healthy"
					residents[i] = rt
					cured = true
					break
			add_memory(r, "熬煮热汤照料病倦同门，门庭和睦", yr, mo)
			residents[actor_idx] = r
			var aff_msg := "【春风化雨】%s 悉心照料体弱伤病同门，全村情谊渐笃！" % rname if cured else "【柔情睦邻】%s 温言劝和邻里，人心安定！" % rname
			return {"kind": "pers_affectionate", "actor_uid": uid, "tone": "jade", "choices": [], "message": aff_msg}

		"clever":
			if gs.has_method("add_resources"):
				gs.add_resources({"silver": 15.0, "spirit_stone": 8.0})
			r["wuxing"] = mini(99, int(r.get("wuxing", 60)) + 2)
			add_memory(r, "优化记账与田亩轮作之法，省出不少用度", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_clever", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【奇谋增效】%s 巧改账目采买法子，村库银两 +15、灵石 +8！" % rname}

		"serene":
			r["inner_demon"] = maxf(0.0, float(r.get("inner_demon", 0.0)) - 25.0)
			r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 10.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"aura": 6.0})
			add_memory(r, "静坐调息吐纳天地清气，尘埃不染灵台", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_serene", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【止水澄心】%s 静悟天地韵律，消弭心魔并引动村中灵气 +6！" % rname}

		"humorous":
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 7.0})
			for i in range(mini(4, residents.size())):
				var rh: Dictionary = residents[i]
				rh["mood"] = minf(100.0, float(rh.get("mood", 75.0)) + 8.0)
				residents[i] = rh
			add_memory(r, "篝火旁说书笑谈九州轶事，引得满堂欢笑", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_humorous", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【笑语解愁】%s 于篝火旁说书逗乐众人，大伙心情大好、民心 +7！" % rname}

		"ascetic":
			var b_exp: int = int(r.get("body_exp", 0))
			r["body_exp"] = b_exp + 25
			r["fatigue"] = maxf(0.0, float(r.get("fatigue", 0.0)) - 15.0)
			r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 5.0)
			add_memory(r, "负重登峰风雪炼体，筋骨愈加铜浇铁铸", yr, mo)
			residents[actor_idx] = r
			return {"kind": "pers_ascetic", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【苦行砺骨】%s 于寒潭负石砺身，炼体经验 +25、道心 +5！" % rname}

	return {}


static func _trigger_mortal_personality_behavior(gs: Node, residents: Array, actor_idx: int, other_idx: int, pers: String, uid: int, rname: String, yr: int, mo: int, has_pending: bool, rng: RandomNumberGenerator) -> Dictionary:
	var r: Dictionary = residents[actor_idx]
	match pers:
		"greedy":
			if not has_pending:
				return {
					"id": "mortal_greedy_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "mortal_greedy_skim",
					"actor_uid": uid,
					"title": "私藏公粮换银 · %s" % rname,
					"story": "精打细算的 %s 趁村里晾晒谷物时私留了一袋余粮去换铜钱银两，被巡夜乡亲碰个正着。" % rname,
					"choices": [
						{"id": "confiscate", "label": "收回公粮入仓（粮食 +22，严明村规）"},
						{"id": "share_profit", "label": "留两成作脚力费（银两 +14、粮食 +10，其心情大佳）"},
					],
				}
			if gs.has_method("add_resources"):
				gs.add_resources({"silver": 12.0})
			add_memory(r, "替乡邻匀出余粮换取铜钱补贴家用", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_greedy", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【精于生计】%s 与山外挑夫讨价还价，替村里攒回银两 +12！" % rname}
		"vengeful":
			if other_idx >= 0 and not has_pending:
				var rb: Dictionary = residents[other_idx]
				var bname: String = String(rb.get("name", "乡亲"))
				return {
					"id": "mortal_vengeful_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "mortal_vengeful_brawl",
					"actor_uid": uid,
					"target_uid": int(rb.get("uid", -1)),
					"title": "乡邻记恨争执 · %s" % rname,
					"story": "性子记仇的 %s 翻起前些日砍柴抢道的旧账，揪住 %s 衣领要在晒谷场摔跤分个高下。" % [rname, bname],
					"choices": [
						{"id": "allow_brawl", "label": "空场摔跤点到为止（双方筋骨强健，互相较劲）"},
						{"id": "pacify", "label": "煮一锅热汤劝和（粮食 -10，化解邻里怨气）"},
					],
				}
			r["fatigue"] = maxf(0.0, float(r.get("fatigue", 0.0)) - 10.0)
			add_memory(r, "不服乡邻轻看，起早摸黑挥锄苦练力气", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_vengeful", "actor_uid": uid, "tone": "warn", "choices": [], "message": "【暗暗较劲】%s 憋着一口气反复打熬气力，干活愈发卖力！" % rname}
		"wanderlust":
			if gs.has_method("add_resources"):
				gs.add_resources({"herb": 10.0, "wood": 12.0})
			r["wuxing"] = mini(99, int(r.get("wuxing", 60)) + 1)
			add_memory(r, "沿着溪谷林线外缘探路，采回不少山货草药", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_wanderlust", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【巡山探路】%s 沿着雾霭边缘探察林路归来，带回草药 +10、木材 +12！" % rname}
		"craft_obsessed":
			if gs.has_method("add_resources"):
				gs.add_resources({"wood": 14.0, "stone": 10.0})
			add_memory(r, "熬夜打磨石斧木楔，修好了全村不少农具", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_craft", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【巧手修具】%s 彻夜削木磨石改良农具，省下木材 +14、青石 +10！" % rname}
		"generous":
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 8.0})
			if other_idx >= 0:
				var rb2: Dictionary = residents[other_idx]
				rb2["mood"] = minf(100.0, float(rb2.get("mood", 75.0)) + 15.0)
				_set_relation_tag(r, int(rb2.get("uid", -1)), "生死之交")
				_set_relation_tag(rb2, uid, "生死之交")
				residents[other_idx] = rb2
			add_memory(r, "把自家口粮分给年老体弱的乡亲，赢得满村敬重", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_generous", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【仗义分粮】%s 慷慨接济伤倦乡邻，全村民心 +8！" % rname}
		"reclusive":
			r["xinjing"] = mini(99, int(r.get("xinjing", 60)) + 3)
			r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 10.0)
			add_memory(r, "独自在竹林溪畔守夜打鱼，心思愈发沉静", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_reclusive", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【林下静思】%s 独坐后山溪石垂钓半日，心绪平稳舒泰！" % rname}
		"loyal_fool":
			r["loyalty"] = minf(100.0, float(r.get("loyalty", 75.0)) + 10.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 6.0})
			add_memory(r, "寒夜持木棒独自巡防栅栏与水井，寸步不离", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_loyal", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【忠厚守寨】%s 彻夜守在村口巡防野兽，惊退夜间群狼，民心 +6！" % rname}
		"cautious":
			if gs.has_method("add_resources"):
				gs.add_resources({"grain": 14.0, "water": 12.0})
			add_memory(r, "加固地窖防水盖板并备好储备清水，防患未然", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_cautious", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【细心防患】%s 检查粮堆防潮并多蓄了清水 +12、粮食结余 +14！" % rname}
		"diligent":
			if gs.has_method("add_resources"):
				gs.add_resources({"grain": 18.0, "wood": 12.0})
			add_memory(r, "天未亮就下田翻土伐木，一个人干出两人份活计", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_diligent", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【勤劳持家】%s 披星戴月抢收砍柴，村库粮食 +18、木材 +12！" % rname}
		"sword_hearted":
			r["fatigue"] = maxf(0.0, float(r.get("fatigue", 0.0)) - 12.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 5.0})
			add_memory(r, "以硬木削棒练习劈刺步法，教乡勇防身招式", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_sword", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【侠风练武】%s 清晨削木为兵苦练劈刺，乡勇防身之法大有长进！" % rname}
		"unruly":
			if not has_pending:
				return {
					"id": "mortal_unruly_%d_%d_%d" % [uid, yr, mo],
					"kind": "personality_event",
					"subtype": "mortal_unruly_hunt",
					"actor_uid": uid,
					"title": "擅自进林捕猎 · %s" % rname,
					"story": "野性难驯的 %s 嫌守村太闷，提着木矛独自钻进密林设陷阱，拖回一头山猪请大家加餐。" % rname,
					"choices": [
						{"id": "reward_brave", "label": "夸赞勇武烤肉分食（粮食 +24、民心 +6）"},
						{"id": "punish_rule", "label": "叮嘱不可孤身犯险（守规矩安稳度日）"},
					],
				}
			if gs.has_method("add_resources"):
				gs.add_resources({"grain": 16.0})
			residents[actor_idx] = r
			return {"kind": "mortal_pers_unruly", "actor_uid": uid, "tone": "warn", "choices": [], "message": "【密林打野】%s 私自设套猎得野兔山鸡，粮仓 +16！" % rname}
		"affectionate":
			var cured := false
			for i in range(residents.size()):
				var rt: Dictionary = residents[i]
				if String(rt.get("health_state", "healthy")) != "healthy" or float(rt.get("fatigue", 0.0)) >= 50.0:
					rt["fatigue"] = maxf(0.0, float(rt.get("fatigue", 0.0)) - 25.0)
					rt["mood"] = minf(100.0, float(rt.get("mood", 75.0)) + 15.0)
					if String(rt.get("health_state", "healthy")) != "healthy" and rng.randf() < 0.5:
						rt["health_state"] = "healthy"
					residents[i] = rt
					cured = true
					break
			add_memory(r, "熬煮草药姜汤照顾伤倦乡亲，满村和睦温暖", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_affectionate", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【温情照拂】%s 熬汤煮药照料疲病乡邻，大家心情舒畅！" % rname if cured else "【睦邻和气】%s 笑着调解乡亲拌嘴，村里氛围融洽！" % rname}
		"clever":
			if gs.has_method("add_resources"):
				gs.add_resources({"silver": 14.0, "grain": 10.0})
			r["wuxing"] = mini(99, int(r.get("wuxing", 60)) + 1)
			add_memory(r, "巧改水渠引流与晒谷架，省出一大笔人力", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_clever", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【巧思省工】%s 改进引水竹槽与晒场木架，粮食 +10、银两 +14！" % rname}
		"serene":
			r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 12.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"water": 10.0})
			add_memory(r, "伴着清风溪声编织草席，神色恬淡从容", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_serene", "actor_uid": uid, "tone": "jade", "choices": [], "message": "【淡泊自安】%s 溪边挑水编篾，带动乡亲心态平和，清水 +10！" % rname}
		"humorous":
			if gs.has_method("add_resources"):
				gs.add_resources({"morale": 8.0})
			for i in range(mini(4, residents.size())):
				var rh: Dictionary = residents[i]
				rh["mood"] = minf(100.0, float(rh.get("mood", 75.0)) + 9.0)
				residents[i] = rh
			add_memory(r, "晚上围在火堆旁讲趣闻笑话，逗得老少哈哈大笑", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_humorous", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【火堆笑谈】%s 夜晚围炉说笑逗乐众人，大伙一扫疲惫、民心 +8！" % rname}
		"ascetic":
			r["fatigue"] = maxf(0.0, float(r.get("fatigue", 0.0)) - 15.0)
			if gs.has_method("add_resources"):
				gs.add_resources({"stone": 12.0})
			add_memory(r, "顶着风霜独自搬石垫路，筋骨练得越发结实", yr, mo)
			residents[actor_idx] = r
			return {"kind": "mortal_pers_ascetic", "actor_uid": uid, "tone": "gold", "choices": [], "message": "【苦行砺身】%s 独自背石修整村道并操练筋骨，青石 +12！" % rname}
	return {}


static func _try_mortal_village_drama(gs: Node, residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var pending_v: Variant = gs.get("pending_encounter")
	if pending_v is Dictionary and not (pending_v as Dictionary).is_empty():
		return {}
	var idx: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
	var r: Dictionary = residents[idx]
	var uid: int = int(r.get("uid", -1))
	var rname: String = String(r.get("name", "乡亲"))
	if rng.randf() < 0.5 and active_indices.size() >= 2:
		return {
			"id": "mortal_grain_share_%d_%d_%d" % [uid, yr, mo],
			"kind": "personality_event",
			"subtype": "mortal_grain_share",
			"actor_uid": uid,
			"title": "晒谷场分粮小议 · %s" % rname,
			"story": "%s 与邻户因新收谷物的分放份数起了争执：一方主张按户均分以保老弱，一方主张按出工多少分配。" % rname,
			"choices": [
				{"id": "even_share", "label": "老弱均沾（全村心情舒畅、民心 +6）"},
				{"id": "work_share", "label": "按劳多得（激励耕作、粮食结余 +18）"},
			],
		}
	return {
		"id": "mortal_wild_herbs_%d_%d_%d" % [uid, yr, mo],
		"kind": "personality_event",
		"subtype": "mortal_wild_herbs",
		"actor_uid": uid,
		"title": "溪畔采获野药山果 · %s" % rname,
		"story": "%s 趁着晴天在溪涧石缝发现一片野生草药与酸甜野果，已用背篓背回大半。" % rname,
		"choices": [
			{"id": "store_herbs", "label": "晒干草药入药仓（草药 +18、粮食 +10）"},
			{"id": "share_fruit", "label": "现摘野果分给孩童乡亲（全员疲劳减少、民心 +5）"},
		],
	}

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

static func _has_any_relation_tag(res: Dictionary, tag: String) -> bool:
	var rels_v: Variant = res.get("relationships", {})
	if not (rels_v is Dictionary):
		return false
	for v in (rels_v as Dictionary).values():
		if v is String and String(v) == tag:
			return true
	return false

static func _try_dao_companion_bond(residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var eligible: Array[int] = []
	for i in active_indices:
		var r: Dictionary = residents[i]
		var ord: int = int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if ord >= 2 and not _has_any_relation_tag(r, "道侣"):
			eligible.append(i)
	if eligible.size() < 2:
		return {}
	for _attempt in range(5):
		var idx_a: int = eligible[rng.randi_range(0, eligible.size() - 1)]
		var idx_b: int = eligible[rng.randi_range(0, eligible.size() - 1)]
		if idx_a == idx_b:
			continue
		var ra: Dictionary = residents[idx_a]
		var rb: Dictionary = residents[idx_b]
		var uid_a: int = int(ra.get("uid", -1))
		var uid_b: int = int(rb.get("uid", -1))
		if _has_relation_tag(ra, uid_b, "切磋宿敌"):
			continue
		_set_relation_tag(ra, uid_b, "道侣")
		_set_relation_tag(rb, uid_a, "道侣")
		ra["loyalty"] = minf(100.0, float(ra.get("loyalty", 75.0)) + 12.0)
		rb["loyalty"] = minf(100.0, float(rb.get("loyalty", 75.0)) + 12.0)
		ra["mood"] = minf(100.0, float(ra.get("mood", 75.0)) + 12.0)
		rb["mood"] = minf(100.0, float(rb.get("mood", 75.0)) + 12.0)
		var name_a: String = String(ra.get("name", "弟子"))
		var name_b: String = String(rb.get("name", "同门"))
		add_memory(ra, "与%s情投意合，结为修道伴侣" % name_b, yr, mo)
		add_memory(rb, "与%s情投意合，结为修道伴侣" % name_a, yr, mo)
		residents[idx_a] = ra
		residents[idx_b] = rb
		return {
			"kind": "dao_companion_bond",
			"title": "仙途道侣",
			"message": "【并蒂双修】%s 与 %s 于灵脉静室共参大道，情投意合结为「道侣」，忠诚与心境大增！" % [name_a, name_b],
			"tone": "gold",
			"actor_uid": uid_a,
			"target_uid": uid_b,
			"choices": [],
		}
	return {}

static func _try_rival_vendetta(gs: Node, residents: Array, active_indices: Array[int], rng: RandomNumberGenerator, yr: int, mo: int) -> Dictionary:
	var pending_v: Variant = gs.get("pending_encounter")
	if pending_v is Dictionary and not (pending_v as Dictionary).is_empty():
		return {}
	var idx: int = active_indices[rng.randi_range(0, active_indices.size() - 1)]
	var r: Dictionary = residents[idx]
	var uid: int = int(r.get("uid", -1))
	var rname: String = String(r.get("name", "弟子"))
	return {
		"id": "drama_vendetta_%d_%d_%d" % [uid, yr, mo],
		"kind": "rival_vendetta",
		"actor_uid": uid,
		"title": "外道因果寻仇 · %s" % rname,
		"story": "%s 昔日外游结下的散修仇家找上山门外围，扬言要讨个公道，门中长老请示如何处置这段外道因果。" % rname,
		"choices": [
			{"id": "mediate", "label": "出面斡旋了结因果（银两 -20，稳固道心）"},
			{"id": "back_up", "label": "护短力挺门人（%s 忠诚与战意大涨）" % rname},
		],
	}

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

	if kind == "rival_vendetta" and idx >= 0:
		var r3: Dictionary = residents[idx]
		var rname3: String = String(r3.get("name", "弟子"))
		if choice_id == "mediate":
			var resources_v3: Variant = gs.get("resources")
			if resources_v3 is Dictionary:
				var resources3: Dictionary = resources_v3
				resources3["silver"] = maxf(0.0, float(resources3.get("silver", 0.0)) - 20.0)
			r3["dao_heart"] = minf(100.0, float(r3.get("dao_heart", 80.0)) + 6.0)
			r3["mood"] = minf(100.0, float(r3.get("mood", 75.0)) + 6.0)
			add_memory(r3, "宗门出面斡旋外道旧怨，因果了结", yr, mo)
			residents[idx] = r3
			return "【善了因果】宗门破费 20 银两平息旧怨，%s 心境清明、道心稳固！" % rname3
		else:
			r3["loyalty"] = minf(100.0, float(r3.get("loyalty", 75.0)) + 10.0)
			r3["mood"] = minf(100.0, float(r3.get("mood", 75.0)) + 12.0)
			r3["qi_exp"] = float(r3.get("qi_exp", 0.0)) + 35.0
			add_memory(r3, "宗门力挺护短退敌，誓死效忠山门", yr, mo)
			residents[idx] = r3
			return "【护短扬威】宗门力挺 %s 击退寻仇散修，弟子归心大增（忠诚 +10）！" % rname3

	if kind == "personality_event" and idx >= 0:
		var rp: Dictionary = residents[idx]
		var pname: String = String(rp.get("name", "弟子"))
		var sub: String = String(enc.get("subtype", ""))
		var resources_vp: Variant = gs.get("resources")
		if sub == "greedy_skim":
			if choice_id == "confiscate":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["silver"] = float((resources_vp as Dictionary).get("silver", 0.0)) + 28.0
				rp["mood"] = maxf(25.0, float(rp.get("mood", 75.0)) - 8.0)
				rp["dao_heart"] = minf(100.0, float(rp.get("dao_heart", 80.0)) + 3.0)
				add_memory(rp, "私扣坊市差价被查出充公，银两 +28", yr, mo)
				residents[idx] = rp
				return "【明正典刑】悉数追缴 %s 私扣差价（银两 +28），账房风气一清！" % pname
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["silver"] = float((resources_vp as Dictionary).get("silver", 0.0)) + 16.0
				rp["loyalty"] = minf(100.0, float(rp.get("loyalty", 75.0)) + 10.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 14.0)
				add_memory(rp, "与宗门三七分账商路利钱，感恩卖命跑商", yr, mo)
				residents[idx] = rp
				return "【驭下有术】允 %s 分润三成跑商油水（村库 +16 银），其愈发卖力经营！" % pname
		elif sub == "vengeful_duel":
			var tgt_idx := _find_resident_idx(residents, int(enc.get("target_uid", -1)))
			if choice_id == "allow_duel":
				rp["qi_exp"] = float(rp.get("qi_exp", 0.0)) + 40.0
				add_memory(rp, "校场公开决斗印证，战意激增", yr, mo)
				if tgt_idx >= 0:
					var r_t: Dictionary = residents[tgt_idx]
					_set_relation_tag(rp, int(r_t.get("uid", -1)), "切磋宿敌")
					_set_relation_tag(r_t, uid, "切磋宿敌")
					r_t["qi_exp"] = float(r_t.get("qi_exp", 0.0)) + 35.0
					residents[tgt_idx] = r_t
				residents[idx] = rp
				return "【校场分锋】准许 %s 公开决斗切磋，双方实战修为大进！" % pname
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["silver"] = maxf(0.0, float((resources_vp as Dictionary).get("silver", 0.0)) - 12.0)
				rp["dao_heart"] = minf(100.0, float(rp.get("dao_heart", 80.0)) + 6.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 8.0)
				add_memory(rp, "喝了长老劝和酒，暂且放下往日口角", yr, mo)
				residents[idx] = rp
				return "【赐酒息争】摆酒斡旋息了 %s 怨气，门内和气生财！" % pname
		elif sub == "unruly_challenge":
			if choice_id == "reward_brave":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["beast_blood"] = int((resources_vp as Dictionary).get("beast_blood", 0)) + 2
					(resources_vp as Dictionary)["spirit_stone"] = float((resources_vp as Dictionary).get("spirit_stone", 0.0)) + 10.0
				rp["loyalty"] = minf(100.0, float(rp.get("loyalty", 75.0)) + 10.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 15.0)
				add_memory(rp, "出哨猎杀妖狼立功受赏，豪气干云", yr, mo)
				residents[idx] = rp
				return "【赏功激士】重赏 %s 猎妖之功（妖血 +2、灵石 +10），全军胆气大振！" % pname
			else:
				rp["mood"] = maxf(30.0, float(rp.get("mood", 75.0)) - 8.0)
				rp["dao_heart"] = minf(100.0, float(rp.get("dao_heart", 80.0)) + 4.0)
				add_memory(rp, "虽有战功却因擅离职守被依规申饬", yr, mo)
				residents[idx] = rp
				return "【严明军纪】依门规申饬 %s 不可妄自离岗，营伍号令愈严！" % pname
		elif sub == "mortal_greedy_skim":
			if choice_id == "confiscate":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["grain"] = float((resources_vp as Dictionary).get("grain", 0.0)) + 22.0
				rp["mood"] = maxf(30.0, float(rp.get("mood", 75.0)) - 6.0)
				add_memory(rp, "私留余粮换银被追回入仓，此后守规办事", yr, mo)
				residents[idx] = rp
				return "【村规严明】追回 %s 私留谷物充实公仓（粮食 +22），邻里再无闲话。" % pname
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["silver"] = float((resources_vp as Dictionary).get("silver", 0.0)) + 14.0
					(resources_vp as Dictionary)["grain"] = float((resources_vp as Dictionary).get("grain", 0.0)) + 10.0
				rp["loyalty"] = minf(100.0, float(rp.get("loyalty", 75.0)) + 8.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 12.0)
				add_memory(rp, "跑腿换银分得脚力钱，越发肯出力办事", yr, mo)
				residents[idx] = rp
				return "【通情达理】分予 %s 两成脚力钱，村里得银两 +14、粮食 +10！" % pname
		elif sub == "mortal_vengeful_brawl":
			var tgt_m := _find_resident_idx(residents, int(enc.get("target_uid", -1)))
			if choice_id == "allow_brawl":
				rp["fatigue"] = minf(90.0, float(rp.get("fatigue", 0.0)) + 8.0)
				add_memory(rp, "在晒谷场痛快摔了一场跤，气势不输旁人", yr, mo)
				if tgt_m >= 0:
					var rt_m: Dictionary = residents[tgt_m]
					_set_relation_tag(rp, int(rt_m.get("uid", -1)), "切磋宿敌")
					_set_relation_tag(rt_m, uid, "切磋宿敌")
					residents[tgt_m] = rt_m
				residents[idx] = rp
				return "【晒场较技】%s 与乡邻空手摔跤印证气力，虽不肯认输却涨了身手！" % pname
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["grain"] = maxf(0.0, float((resources_vp as Dictionary).get("grain", 0.0)) - 10.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 10.0)
				add_memory(rp, "同吃一锅热汤后放下了昔日拌嘴的怨气", yr, mo)
				residents[idx] = rp
				return "【热汤劝和】一锅热粥下肚，%s 与乡亲握手言和。" % pname
		elif sub == "mortal_unruly_hunt":
			if choice_id == "reward_brave":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["grain"] = float((resources_vp as Dictionary).get("grain", 0.0)) + 24.0
					(resources_vp as Dictionary)["morale"] = minf(100.0, float((resources_vp as Dictionary).get("morale", 80.0)) + 6.0)
				rp["mood"] = minf(100.0, float(rp.get("mood", 75.0)) + 14.0)
				add_memory(rp, "拖回大野猪请全村开荤，大伙拍手叫好", yr, mo)
				residents[idx] = rp
				return "【篝火分肉】全村美餐一顿，粮食储备 +24、民心 +6！"
			else:
				rp["mood"] = maxf(35.0, float(rp.get("mood", 75.0)) - 5.0)
				add_memory(rp, "被族中长辈叮嘱莫要擅自进深林冒险", yr, mo)
				residents[idx] = rp
				return "【稳妥持重】嘱咐 %s 以后结伴上山，安全第一。" % pname
		elif sub == "mortal_grain_share":
			if choice_id == "even_share":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["morale"] = minf(100.0, float((resources_vp as Dictionary).get("morale", 80.0)) + 6.0)
				for ri in range(mini(5, residents.size())):
					residents[ri]["mood"] = minf(100.0, float(residents[ri].get("mood", 75.0)) + 6.0)
				return "【均分护弱】优先照看老弱妇孺，村内人心安定（民心 +6）！"
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["grain"] = float((resources_vp as Dictionary).get("grain", 0.0)) + 18.0
				return "【按劳奖勤】多劳多得激发干劲，仓中谷物多存 +18！"
		elif sub == "mortal_wild_herbs":
			if choice_id == "store_herbs":
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["herb"] = float((resources_vp as Dictionary).get("herb", 0.0)) + 18.0
					(resources_vp as Dictionary)["grain"] = float((resources_vp as Dictionary).get("grain", 0.0)) + 10.0
				return "【晒药备荒】草药 +18、野果口粮 +10 妥善入库！"
			else:
				if resources_vp is Dictionary:
					(resources_vp as Dictionary)["morale"] = minf(100.0, float((resources_vp as Dictionary).get("morale", 80.0)) + 5.0)
				for ri in range(residents.size()):
					residents[ri]["fatigue"] = maxf(0.0, float(residents[ri].get("fatigue", 0.0)) - 15.0)
				return "【鲜果解乏】全村分食山果消除劳累，民心 +5！"

	return "门中琐事已妥善处置。"
