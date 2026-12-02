extends RefCounted
## Unified residents roster, realistic start-of-game mortals, and parent-child
## generational genetics & recessive physique atavism system.

const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const ProdigySystem := preload("res://scripts/systems/prodigy_system.gd")

const STARTER_NAMES: Array[Dictionary] = [
	{"surname": "石", "name": "石娃", "gender": "男", "job": "farmer"},
	{"surname": "王", "name": "二柱", "gender": "男", "job": "lumber"},
	{"surname": "陈", "name": "阿牛", "gender": "男", "job": "miner"},
	{"surname": "林", "name": "青莲", "gender": "女", "job": "farmer"},
	{"surname": "周", "name": "老周", "gender": "男", "job": "lumber"},
]

const RARE_PHYSIQUES: Array[String] = [
	"supreme_bone", "double_pupil", "dao_embryo", "ancient_sacred",
	"ten_fiend", "god_star", "tianni_luck", "god_remnant_resist", "flame_affinity",
]

static func create_starter_mortals(start_uid: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for i in range(STARTER_NAMES.size()):
		var tmpl: Dictionary = STARTER_NAMES[i]
		# Strictly 4 mortal_none + at most 1 hidden_wisp/five; zero turn-0 prodigies!
		var root_id := "mortal_none"
		if i == 3 and rng.randf() < 0.75:
			root_id = "hidden_wisp" if rng.randf() < 0.7 else "five"
		var rec: Array[String] = []
		if i == 3 and rng.randf() < 0.35:
			rec.append(RARE_PHYSIQUES[rng.randi_range(0, RARE_PHYSIQUES.size() - 1)])

		var pers_id := String(ProdigyData.PERSONALITIES[rng.randi_range(0, ProdigyData.PERSONALITIES.size() - 1)].get("id", "diligent"))
		var res := _make_resident({
			"uid": start_uid + i,
			"name": tmpl.name,
			"surname": tmpl.surname,
			"gender": tmpl.gender,
			"age": rng.randi_range(18, 42) if i != 4 else 48,
			"generation": 1,
			"job": tmpl.job,
			"race": "human",
			"realm": "mortal",
			"root_id": root_id,
			"physique": "mortal_body",
			"recessive_genes": rec,
			"bloodline_purity": 0.08 if root_id == "mortal_none" else 0.16,
			"personality": pers_id,
			"charm": rng.randi_range(35, 82),
			"mood": 78.0,
			"fatigue": 10.0,
			"origin": "开村先民",
			"wuxing": rng.randi_range(38, 66),
			"gengu": rng.randi_range(40, 68),
			"luck": rng.randi_range(35, 72),
			"shenshi": rng.randi_range(35, 62),
			"xinjing": rng.randi_range(45, 74),
		})
		list.append(res)
	return list

static func create_disciple_candidate(uid: int, rng: RandomNumberGenerator, preferred_race: String = "", era: int = 0) -> Dictionary:
	var d := ProdigySystem.generate_disciple(uid, rng, preferred_race, era)
	return refresh_aptitude_labels(d)

static func breed_child(uid: int, father: Dictionary, mother: Dictionary, env_bonus: float, card_bonus: float, generation: int, rng: RandomNumberGenerator) -> Dictionary:
	var f_order := int(RealmData.get_realm(father.get("realm", "mortal")).get("order", 0))
	var m_order := int(RealmData.get_realm(mother.get("realm", "mortal")).get("order", 0))
	var parent_realm_avg := float(f_order + m_order) * 0.5
	var f_purity := float(father.get("bloodline_purity", 0.1))
	var m_purity := float(mother.get("bloodline_purity", 0.1))

	var purity := clampf((f_purity + m_purity) * 0.45 + parent_realm_avg * 0.042 + env_bonus * 0.16 + card_bonus * 0.20 + rng.randf_range(-0.03, 0.08), 0.05, 1.00)
	var f_btype := BloodlineData.resolve_bloodline_type(father)
	var m_btype := BloodlineData.resolve_bloodline_type(mother)
	var child_btype := f_btype
	if f_btype != m_btype:
		if m_btype in ["dragon", "phoenix"] and not (f_btype in ["dragon", "phoenix"]):
			child_btype = m_btype if (m_purity >= f_purity * 0.8 or rng.randf() < 0.55) else f_btype
		elif m_purity > f_purity and rng.randf() < 0.60:
			child_btype = m_btype
	var luck_factor := purity * 0.75 + env_bonus * 0.25 + card_bonus * 0.25

	var root_score := luck_factor * 85.0 + parent_realm_avg * 4.0 + rng.randf_range(-16.0, 38.0)
	var root_id := "mortal_none"
	if root_score >= 92.0:
		root_id = "mutant" if rng.randf() < 0.40 else "heaven"
	elif root_score >= 66.0:
		root_id = "dual"
	elif root_score >= 42.0:
		root_id = "five"
	elif root_score >= 28.0:
		root_id = "hidden_wisp"

	var f_genes: Array = father.get("recessive_genes", [])
	var m_genes: Array = mother.get("recessive_genes", [])
	var combined_genes: Array[String] = []
	for g in f_genes:
		if not combined_genes.has(String(g)):
			combined_genes.append(String(g))
	for g in m_genes:
		if not combined_genes.has(String(g)):
			combined_genes.append(String(g))
	if father.get("physique", "mortal_body") != "mortal_body" and not combined_genes.has(String(father.physique)):
		combined_genes.append(String(father.physique))
	if mother.get("physique", "mortal_body") != "mortal_body" and not combined_genes.has(String(mother.physique)):
		combined_genes.append(String(mother.physique))

	var physique := "mortal_body"
	var atavism_chance := clampf(0.02 + purity * 0.24 + card_bonus * 0.30 + (0.14 if not combined_genes.is_empty() else 0.0), 0.01, 0.65)
	if rng.randf() < atavism_chance:
		if not combined_genes.is_empty() and rng.randf() < 0.78:
			physique = combined_genes[rng.randi_range(0, combined_genes.size() - 1)]
		else:
			physique = RARE_PHYSIQUES[rng.randi_range(0, RARE_PHYSIQUES.size() - 1)]
	elif combined_genes.size() > 2:
		combined_genes.resize(2)

	if combined_genes.is_empty() and rng.randf() < (0.10 + env_bonus * 0.25):
		combined_genes.append(RARE_PHYSIQUES[rng.randi_range(0, RARE_PHYSIQUES.size() - 1)])

	var surname := String(father.get("surname", "石"))
	var gender := "男" if rng.randf() < 0.52 else "女"
	var given_pool: Array[String] = ProdigyData.GIVEN_NAMES_M if gender == "男" else ProdigyData.GIVEN_NAMES_F
	var full_name := surname + given_pool[rng.randi_range(0, given_pool.size() - 1)]

	var stat_base := int(round(42.0 + parent_realm_avg * 3.5 + env_bonus * 16.0 + card_bonus * 12.0))
	var pers_id := String(ProdigyData.PERSONALITIES[rng.randi_range(0, ProdigyData.PERSONALITIES.size() - 1)].get("id", "diligent"))
	return _make_resident({
		"uid": uid,
		"name": full_name,
		"surname": surname,
		"gender": gender,
		"age": 1,
		"generation": generation,
		"father_id": int(father.get("uid", -1)),
		"mother_id": int(mother.get("uid", -1)),
		"job": "farmer",
		"race": father.get("race", "human"),
		"realm": "mortal",
		"root_id": root_id,
		"physique": physique,
		"recessive_genes": combined_genes,
		"bloodline_type": child_btype,
		"bloodline_purity": snappedf(purity, 0.01),
		"personality": pers_id,
		"charm": clampi(int((int(father.get("charm", 50)) + int(mother.get("charm", 50))) * 0.5) + rng.randi_range(-10, 14), 25, 96),
		"mood": 82.0,
		"fatigue": 5.0,
		"origin": "宗门新生",
		"wuxing": clampi(stat_base + rng.randi_range(-8, 18), 35, 99),
		"gengu": clampi(stat_base + rng.randi_range(-8, 18), 35, 99),
		"luck": clampi(stat_base + rng.randi_range(-10, 22), 30, 99),
		"shenshi": clampi(stat_base + rng.randi_range(-8, 16), 35, 99),
		"xinjing": clampi(stat_base + rng.randi_range(-6, 15), 40, 99),
	})

static func marry_residents(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return false
	if int(a.uid) == int(b.uid):
		return false
	if int(a.get("spouse_id", -1)) >= 0 or int(b.get("spouse_id", -1)) >= 0:
		return false
	if int(a.get("age", 18)) < 16 or int(b.get("age", 18)) < 16:
		return false
	if a.get("gender", "男") == b.get("gender", "男"):
		return false
	a["spouse_id"] = int(b.uid)
	b["spouse_id"] = int(a.uid)
	return true

static func induct_cultivator(res: Dictionary) -> Dictionary:
	if res.get("realm", "mortal") == "mortal":
		res["realm"] = "yinqi"
		res["sub_stage"] = 0
		res["job"] = "cultivator"
		res["qi_exp"] = 0.0
		res["qi_req"] = RealmData.get_qi_requirement("yinqi", 0)
		var cfg := RealmData.get_realm("yinqi")
		res["max_lifespan"] = int(cfg.lifespan)
		res["shouyuan"] = int(cfg.lifespan)
		if res.get("root_id", "mortal_none") == "mortal_none" and not bool(res.get("empowered", false)):
			res["root_id"] = "none_body"
			res["root"] = "none_body"
		if String(res.get("manual", "")).is_empty():
			res["manual"] = "basic_breath"
	return refresh_aptitude_labels(res)

static func refresh_aptitude_labels(res: Dictionary) -> Dictionary:
	var root_id: String = res.get("root_id", res.get("root", "mortal_none"))
	var body_id: String = res.get("physique", res.get("body", "mortal_body"))
	var rm: Dictionary = ProdigyData.SPIRIT_ROOTS.get(root_id, ProdigyData.SPIRIT_ROOTS["mortal_none"])
	var grade: String = rm.get("aptitude", "凡庸")
	var rarity: String = rm.get("rarity", "平庸凡胎")

	if body_id != "mortal_body":
		if body_id in ["supreme_bone", "double_pupil", "dao_embryo", "ancient_sacred"]:
			if root_id in ["heaven", "mutant"]:
				grade = "完美妖孽"
				rarity = "十万里无一"
			else:
				grade = "绝世天骄"
				rarity = "万里挑一"
		else:
			if grade in ["凡庸", "良才"]:
				grade = "奇才"
				rarity = "百里挑一"
			elif grade == "奇才":
				grade = "天才"
				rarity = "千里挑一"

	var bstats := BloodlineData.get_bloodline_stats(res)
	res["bloodline_type"] = String(bstats.get("bloodline_type", "human"))
	res["bloodline_tenths"] = int(bstats.get("tenths", 1))
	res["bloodline_tier_name"] = String(bstats.get("tier_name", "血脉残留"))
	if int(bstats.get("tenths", 1)) >= 9 and grade in ["凡庸", "良才", "奇才", "天才"]:
		grade = "绝世天骄"
		rarity = "万里挑一"
	res["aptitude_grade"] = grade
	res["rarity_label"] = rarity
	res["root"] = root_id
	res["root_id"] = root_id
	res["body"] = body_id
	res["physique"] = body_id
	res["evaluation"] = ProdigySystem.evaluate(res)
	return res

static func _make_resident(params: Dictionary) -> Dictionary:
	var realm_id := RealmData.normalize_realm_id(params.get("realm", "mortal"))
	var cfg := RealmData.get_realm(realm_id)
	var root_id: String = params.get("root_id", "mortal_none")
	var body_id: String = params.get("physique", "mortal_body")
	var luck_val := int(params.get("luck", 55))
	var res := {
		"uid": int(params.get("uid", 1)),
		"name": String(params.get("name", "无名")),
		"surname": String(params.get("surname", "石")),
		"gender": String(params.get("gender", "男")),
		"age": int(params.get("age", 18)),
		"max_lifespan": int(cfg.lifespan),
		"generation": int(params.get("generation", 1)),
		"father_id": int(params.get("father_id", -1)),
		"mother_id": int(params.get("mother_id", -1)),
		"spouse_id": int(params.get("spouse_id", -1)),
		"job": String(params.get("job", "farmer")),
		"race": String(params.get("race", "human")),
		"root_id": root_id,
		"root": root_id,
		"aptitude_grade": "凡庸",
		"rarity_label": "平庸凡胎",
		"physique": body_id,
		"body": body_id,
		"recessive_genes": params.get("recessive_genes", [] as Array[String]),
		"bloodline_type": String(params.get("bloodline_type", BloodlineData.resolve_bloodline_type(params))),
		"bloodline_purity": float(params.get("bloodline_purity", 0.1)),
		"wuxing": int(params.get("wuxing", 50)),
		"gengu": int(params.get("gengu", 50)),
		"luck": luck_val,
		"qiyun": luck_val,
		"shenshi": int(params.get("shenshi", 50)),
		"xinjing": int(params.get("xinjing", 55)),
		"shouyuan": int(cfg.lifespan),
		"realm": realm_id,
		"sub_stage": 0,
		"qi_exp": 0.0,
		"qi_req": RealmData.get_qi_requirement(realm_id, 0),
		"manual": String(params.get("manual", "")),
		"artifact": String(params.get("artifact", "")),
		"bound_flame_id": "",
		"injury_months": 0,
		"empowered": false,
		"cultivator_order": String(params.get("cultivator_order", "idle")),
		"manual_mastery": float(params.get("manual_mastery", 0.0)),
		"dao_heart": float(params.get("dao_heart", 80.0)),
		"personality": String(params.get("personality", "diligent")),
		"charm": int(params.get("charm", 50)),
		"mood": float(params.get("mood", 75.0)),
		"fatigue": float(params.get("fatigue", 10.0)),
		"health_state": String(params.get("health_state", "healthy")),
		"illness_name": String(params.get("illness_name", "")),
		"tempered_vessel": bool(params.get("tempered_vessel", false)),
		"body_tier": int(params.get("body_tier", 0)),
		"body_progress": float(params.get("body_progress", 0.0)),
		"body_school": String(params.get("body_school", "houtu")),
		"body_co_schools": params.get("body_co_schools", [] as Array[String]),
		"auto_assist_build": bool(params.get("auto_assist_build", false)),
		"away_months": int(params.get("away_months", 0)),
		"away_sect_id": String(params.get("away_sect_id", "")),
		"assigned_building_uid": int(params.get("assigned_building_uid", -1)),
		"relationships": params.get("relationships", {}).duplicate(true),
		"origin": String(params.get("origin", "本土")),
		"exp": 0.0,
	}
	return refresh_aptitude_labels(res)
