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

const MORTAL_TRAITS: Dictionary = {
	"strong": {
		"id": "strong", "label": "天生力气大", "weight": 7,
		"desc": "天生神力：搬运/采集 +30%、近战战力 +35%、寿元 +4",
		"carry_mult": 1.45, "gather_mult": 1.30, "combat_mult": 1.35, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 4, "wuxing_delta": 0, "gengu_delta": 6,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"giant_build": {
		"id": "giant_build", "label": "虎背熊腰", "weight": 4,
		"desc": "身形魁梧如熊：战力 +45%、根骨 +10、搬运 +35%，移速 -8%",
		"carry_mult": 1.35, "gather_mult": 1.15, "combat_mult": 1.45, "move_mult": 0.92,
		"vision_delta": 0, "lifespan_delta": 2, "wuxing_delta": -3, "gengu_delta": 10,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"thick_skin": {
		"id": "thick_skin", "label": "皮糙肉厚", "weight": 5,
		"desc": "久经风霜磨砺：根骨 +8、战力 +18%、采矿采石 +15%",
		"carry_mult": 1.15, "gather_mult": 1.15, "combat_mult": 1.18, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 3, "wuxing_delta": 0, "gengu_delta": 8,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 4, "charm_delta": -4,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"iron_gut": {
		"id": "iron_gut", "label": "铁胃耐饥", "weight": 5,
		"desc": "粗茶淡饭亦足：耐饥扛寒、采集 +12%、寿元 +4",
		"carry_mult": 1.15, "gather_mult": 1.12, "combat_mult": 1.08, "move_mult": 1.04,
		"vision_delta": 0, "lifespan_delta": 4, "wuxing_delta": 0, "gengu_delta": 4,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 4, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"longevity": {
		"id": "longevity", "label": "龟鹤长寿相", "weight": 3,
		"desc": "先天胎息悠长：寿元 +16、心境 +10、不易染疾",
		"carry_mult": 1.0, "gather_mult": 1.0, "combat_mult": 0.95, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 16, "wuxing_delta": 2, "gengu_delta": 6,
		"luck_delta": 4, "shenshi_delta": 0, "xinjing_delta": 10, "charm_delta": 4,
		"awakening_bonus": 0.02, "illness_risk": 0.0, "default_illness": "",
	},
	"swift": {
		"id": "swift", "label": "山野矫健", "weight": 6,
		"desc": "脚程飞快如猿：移速 +25%、探荒视野 +2、寿元 +2",
		"carry_mult": 1.05, "gather_mult": 1.05, "combat_mult": 1.05, "move_mult": 1.25,
		"vision_delta": 2, "lifespan_delta": 2, "wuxing_delta": 0, "gengu_delta": 2,
		"luck_delta": 0, "shenshi_delta": 2, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"eagle_eye": {
		"id": "eagle_eye", "label": "目如鹰隼", "weight": 4,
		"desc": "双目通明可观数里：探荒视野 +4、神识 +10、战力 +12%",
		"carry_mult": 1.0, "gather_mult": 1.08, "combat_mult": 1.12, "move_mult": 1.06,
		"vision_delta": 4, "lifespan_delta": 0, "wuxing_delta": 2, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": 10, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"green_thumb": {
		"id": "green_thumb", "label": "识草辨药", "weight": 5,
		"desc": "天生通晓草木性味：采果采药耕作 +25%、神识 +4",
		"carry_mult": 1.05, "gather_mult": 1.25, "combat_mult": 0.96, "move_mult": 1.02,
		"vision_delta": 0, "lifespan_delta": 4, "wuxing_delta": 4, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": 4, "xinjing_delta": 4, "charm_delta": 0,
		"awakening_bonus": 0.02, "illness_risk": 0.0, "default_illness": "",
	},
	"crafty_hands": {
		"id": "crafty_hands", "label": "心灵手巧", "weight": 4,
		"desc": "十指灵巧善造器：营建采集效率 +22%、悟性 +6",
		"carry_mult": 1.10, "gather_mult": 1.22, "combat_mult": 0.98, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 0, "wuxing_delta": 6, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": 4, "xinjing_delta": 2, "charm_delta": 4,
		"awakening_bonus": 0.03, "illness_risk": 0.0, "default_illness": "",
	},
	"beast_whisper": {
		"id": "beast_whisper", "label": "山兽亲和", "weight": 3,
		"desc": "深谙兽踪山林之秘：探荒视野 +2、移速 +12%、战力 +15%",
		"carry_mult": 1.0, "gather_mult": 1.10, "combat_mult": 1.15, "move_mult": 1.12,
		"vision_delta": 2, "lifespan_delta": 0, "wuxing_delta": 0, "gengu_delta": 4,
		"luck_delta": 6, "shenshi_delta": 6, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"keen": {
		"id": "keen", "label": "灵耳慧心", "weight": 5,
		"desc": "善察机缘妙理：悟性 +8、更易参悟修仙入门功法 (+8%)",
		"carry_mult": 1.0, "gather_mult": 1.0, "combat_mult": 1.0, "move_mult": 1.05,
		"vision_delta": 1, "lifespan_delta": 0, "wuxing_delta": 8, "gengu_delta": 0,
		"luck_delta": 4, "shenshi_delta": 6, "xinjing_delta": 4, "charm_delta": 2,
		"awakening_bonus": 0.08, "illness_risk": 0.0, "default_illness": "",
	},
	"bookworm": {
		"id": "bookworm", "label": "过目不忘", "weight": 3,
		"desc": "天生痴迷典籍悟性卓绝：悟性 +14、觉醒入门概率 +10%，力气 -15%",
		"carry_mult": 0.85, "gather_mult": 0.90, "combat_mult": 0.85, "move_mult": 0.96,
		"vision_delta": 0, "lifespan_delta": 0, "wuxing_delta": 14, "gengu_delta": -4,
		"luck_delta": 2, "shenshi_delta": 8, "xinjing_delta": 6, "charm_delta": 0,
		"awakening_bonus": 0.10, "illness_risk": 0.0, "default_illness": "",
	},
	"lucky_star": {
		"id": "lucky_star", "label": "福星高照", "weight": 3,
		"desc": "逢凶化吉气运加身：气运 +18、魅力 +6、觉醒 +4%",
		"carry_mult": 1.0, "gather_mult": 1.08, "combat_mult": 1.08, "move_mult": 1.04,
		"vision_delta": 0, "lifespan_delta": 4, "wuxing_delta": 2, "gengu_delta": 0,
		"luck_delta": 18, "shenshi_delta": 0, "xinjing_delta": 6, "charm_delta": 6,
		"awakening_bonus": 0.04, "illness_risk": 0.0, "default_illness": "",
	},
	"calm_mind": {
		"id": "calm_mind", "label": "沉稳静气", "weight": 4,
		"desc": "泰山崩于前而色不变：心境 +14、神识 +6、觉醒 +5%",
		"carry_mult": 1.0, "gather_mult": 1.06, "combat_mult": 1.05, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 4, "wuxing_delta": 4, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": 6, "xinjing_delta": 14, "charm_delta": 2,
		"awakening_bonus": 0.05, "illness_risk": 0.0, "default_illness": "",
	},
	"silver_tongue": {
		"id": "silver_tongue", "label": "能言善辩", "weight": 4,
		"desc": "言语圆融极善结交：魅力 +16、心境 +6，劳动略散漫 (-5%)",
		"carry_mult": 0.95, "gather_mult": 0.95, "combat_mult": 0.95, "move_mult": 1.02,
		"vision_delta": 0, "lifespan_delta": 0, "wuxing_delta": 4, "gengu_delta": 0,
		"luck_delta": 4, "shenshi_delta": 0, "xinjing_delta": 6, "charm_delta": 16,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
	"sickly": {
		"id": "sickly", "label": "天生宿疾", "weight": 5,
		"desc": "先天体弱多病：采集 -20%、战力 -28%、寿元 -10，易发旧疾需草药调理",
		"carry_mult": 0.75, "gather_mult": 0.80, "combat_mult": 0.72, "move_mult": 0.90,
		"vision_delta": 0, "lifespan_delta": -10, "wuxing_delta": 2, "gengu_delta": -8,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.08, "default_illness": "先天旧疾复发",
	},
	"frail_lung": {
		"id": "frail_lung", "label": "先天肺痨", "weight": 3,
		"desc": "少时咳疾缠身：寿元 -14、移速 -12%、战力 -22%，静思反得悟性 +6",
		"carry_mult": 0.75, "gather_mult": 0.82, "combat_mult": 0.78, "move_mult": 0.88,
		"vision_delta": 0, "lifespan_delta": -14, "wuxing_delta": 6, "gengu_delta": -10,
		"luck_delta": 0, "shenshi_delta": 4, "xinjing_delta": 4, "charm_delta": 0,
		"awakening_bonus": 0.02, "illness_risk": 0.10, "default_illness": "先天肺痨复发",
	},
	"lame_leg": {
		"id": "lame_leg", "label": "天生跛足", "weight": 3,
		"desc": "幼年足疾致行走缓慢：移速 -25%、战力 -12%，久坐钻研悟性 +6",
		"carry_mult": 0.85, "gather_mult": 0.92, "combat_mult": 0.88, "move_mult": 0.75,
		"vision_delta": 0, "lifespan_delta": 0, "wuxing_delta": 6, "gengu_delta": -2,
		"luck_delta": 0, "shenshi_delta": 2, "xinjing_delta": 4, "charm_delta": -4,
		"awakening_bonus": 0.02, "illness_risk": 0.0, "default_illness": "",
	},
	"short_sighted": {
		"id": "short_sighted", "label": "天生近视", "weight": 3,
		"desc": "目不能及远：探荒视野 -2、战力 -10%，伏案凝神悟性 +5",
		"carry_mult": 1.0, "gather_mult": 0.96, "combat_mult": 0.90, "move_mult": 0.96,
		"vision_delta": -2, "lifespan_delta": 0, "wuxing_delta": 5, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": -4, "xinjing_delta": 2, "charm_delta": 0,
		"awakening_bonus": 0.01, "illness_risk": 0.0, "default_illness": "",
	},
	"ordinary": {
		"id": "ordinary", "label": "平实凡胎", "weight": 34,
		"desc": "寻常凡人之躯，勤勉质朴无功无过",
		"carry_mult": 1.0, "gather_mult": 1.0, "combat_mult": 1.0, "move_mult": 1.0,
		"vision_delta": 0, "lifespan_delta": 0, "wuxing_delta": 0, "gengu_delta": 0,
		"luck_delta": 0, "shenshi_delta": 0, "xinjing_delta": 0, "charm_delta": 0,
		"awakening_bonus": 0.0, "illness_risk": 0.0, "default_illness": "",
	},
}

const CONGENITAL_FLAW_TRAITS: Array[String] = ["sickly", "frail_lung", "lame_leg", "short_sighted"]

static func is_congenital_flaw(res: Dictionary) -> bool:
	return CONGENITAL_FLAW_TRAITS.has(String(res.get("mortal_trait", "ordinary")))

static func heal_congenital_trait_in_place(res: Dictionary, upgraded_trait: String = "ordinary") -> String:
	var old_tid := String(res.get("mortal_trait", "ordinary"))
	var old_cfg: Dictionary = MORTAL_TRAITS.get(old_tid, MORTAL_TRAITS["ordinary"])
	var old_lbl := String(old_cfg.get("label", old_tid))
	var old_life_d := int(old_cfg.get("lifespan_delta", 0))
	var next_tid := upgraded_trait if MORTAL_TRAITS.has(upgraded_trait) else "ordinary"
	var next_cfg: Dictionary = MORTAL_TRAITS.get(next_tid, MORTAL_TRAITS["ordinary"])
	var recover_life := maxi(0, -old_life_d) + maxi(0, int(next_cfg.get("lifespan_delta", 0)))
	res["mortal_trait"] = next_tid
	res["health_state"] = "healthy"
	res["illness_name"] = ""
	res["strike_reason"] = ""
	res["max_lifespan"] = int(res.get("max_lifespan", 75)) + recover_life
	res["shouyuan"] = int(res.get("shouyuan", 75)) + recover_life
	res["mood"] = 100.0
	res["fatigue"] = 0.0
	refresh_aptitude_labels(res)
	return old_lbl

static func roll_mortal_trait(rng: RandomNumberGenerator) -> String:
	var total := 0
	for k in MORTAL_TRAITS.keys():
		total += maxi(1, int((MORTAL_TRAITS[k] as Dictionary).get("weight", 1)))
	var pick := rng.randi_range(0, maxi(0, total - 1))
	var acc := 0
	for k in MORTAL_TRAITS.keys():
		acc += maxi(1, int((MORTAL_TRAITS[k] as Dictionary).get("weight", 1)))
		if pick < acc:
			return String(k)
	return "ordinary"

static func get_mortal_trait_info(res: Dictionary) -> Dictionary:
	var tid := String(res.get("mortal_trait", "ordinary"))
	return MORTAL_TRAITS.get(tid, MORTAL_TRAITS["ordinary"])

static func create_starter_mortals(start_uid: int, rng: RandomNumberGenerator) -> Array[Dictionary]:
	# Starters begin healthy & capable; congenital flaws only appear on later newcomers/newborns.
	var slot1_pool := ["swift", "eagle_eye", "beast_whisper"]
	var slot2_pool := ["ordinary", "iron_gut", "thick_skin", "crafty_hands", "green_thumb"]
	var slot3_pool := ["keen", "bookworm", "lucky_star", "calm_mind"]
	var slot4_pool := ["ordinary", "longevity", "iron_gut", "calm_mind"]
	var starter_traits := [
		"strong",
		slot1_pool[rng.randi_range(0, slot1_pool.size() - 1)],
		slot2_pool[rng.randi_range(0, slot2_pool.size() - 1)],
		slot3_pool[rng.randi_range(0, slot3_pool.size() - 1)],
		slot4_pool[rng.randi_range(0, slot4_pool.size() - 1)],
	]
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

		var trait_id: String = starter_traits[i] if i < starter_traits.size() else "ordinary"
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
			"mortal_trait": trait_id,
			"health_state": "healthy",
			"illness_name": "",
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
	if not d.has("mortal_trait"):
		d["mortal_trait"] = roll_mortal_trait(rng)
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
	var child_trait := roll_mortal_trait(rng)
	var parent_non_ord: Array[String] = []
	for pt in [String(father.get("mortal_trait", "ordinary")), String(mother.get("mortal_trait", "ordinary"))]:
		if pt != "ordinary" and MORTAL_TRAITS.has(pt):
			parent_non_ord.append(pt)
	if not parent_non_ord.is_empty() and rng.randf() < 0.25:
		child_trait = parent_non_ord[rng.randi_range(0, parent_non_ord.size() - 1)]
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
		"mortal_trait": child_trait,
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
	var trait_info := get_mortal_trait_info(res)
	res["mortal_trait"] = String(trait_info.get("id", "ordinary"))
	res["mortal_trait_label"] = String(trait_info.get("label", "平实凡胎"))
	var eval := ProdigySystem.evaluate(res)
	eval["power"] = maxi(1, int(round(float(eval.get("power", 40)) * float(trait_info.get("combat_mult", 1.0)))))
	res["evaluation"] = eval
	return res

static func _make_resident(params: Dictionary) -> Dictionary:
	var realm_id := RealmData.normalize_realm_id(params.get("realm", "mortal"))
	var cfg := RealmData.get_realm(realm_id)
	var root_id: String = params.get("root_id", "mortal_none")
	var body_id: String = params.get("physique", "mortal_body")
	var trait_id := String(params.get("mortal_trait", "ordinary"))
	var trait_cfg: Dictionary = MORTAL_TRAITS.get(trait_id, MORTAL_TRAITS["ordinary"])
	var base_lifespan := maxi(42, int(cfg.lifespan) + int(trait_cfg.get("lifespan_delta", 0)))
	var wuxing_val := clampi(int(params.get("wuxing", 50)) + int(trait_cfg.get("wuxing_delta", 0)), 15, 99)
	var gengu_val := clampi(int(params.get("gengu", 50)) + int(trait_cfg.get("gengu_delta", 0)), 15, 99)
	var luck_val := clampi(int(params.get("luck", 55)) + int(trait_cfg.get("luck_delta", 0)), 15, 99)
	var shenshi_val := clampi(int(params.get("shenshi", 50)) + int(trait_cfg.get("shenshi_delta", 0)), 15, 99)
	var xinjing_val := clampi(int(params.get("xinjing", 55)) + int(trait_cfg.get("xinjing_delta", 0)), 15, 99)
	var charm_val := clampi(int(params.get("charm", 50)) + int(trait_cfg.get("charm_delta", 0)), 15, 99)
	var res := {
		"uid": int(params.get("uid", 1)),
		"name": String(params.get("name", "无名")),
		"surname": String(params.get("surname", "石")),
		"gender": String(params.get("gender", "男")),
		"age": int(params.get("age", 18)),
		"max_lifespan": base_lifespan,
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
		"mortal_trait": trait_id,
		"mortal_trait_label": String(trait_cfg.get("label", "平实凡胎")),
		"wuxing": wuxing_val,
		"gengu": gengu_val,
		"luck": luck_val,
		"qiyun": luck_val,
		"shenshi": shenshi_val,
		"xinjing": xinjing_val,
		"shouyuan": base_lifespan,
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
		"charm": charm_val,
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
