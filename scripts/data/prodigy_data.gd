extends RefCounted
## Static definitions for disciple realms (via RealmData), spirit roots,
## 11 innate physiques, 12 tiered manuals (basic to heaven-grade),
## 6 natal artifacts with craft costs, personalities, and illnesses.

const RealmData := preload("res://scripts/data/realm_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")

const REALMS := RealmData.REALMS
const REALM_ORDER := RealmData.REALM_ORDER

const SPIRIT_ROOTS: Dictionary = {
	"mortal_none": {"id": "mortal_none", "label": "凡庸无灵根", "desc": "无法感应天地灵气·须靠妖血淬体或大能灌顶开脉", "speed": 0.0, "bonus": -30, "weight": 60, "aptitude": "凡庸", "rarity": "平庸凡胎"},
	"hidden_wisp": {"id": "hidden_wisp", "label": "微末隐性灵韵", "desc": "偶有灵气亲和·需入宗门祠堂或外门引气方可开脉", "speed": 0.25, "bonus": -15, "weight": 15, "aptitude": "凡庸", "rarity": "十中择一"},
	"five": {"id": "five", "label": "五行伪灵根", "desc": "五灵混杂·吐纳缓慢·唯有《玄黄混沌归元经》可逆天改命", "speed": 0.45, "bonus": -12, "weight": 28, "aptitude": "良才", "rarity": "十中择一"},
	"dual": {"id": "dual", "label": "双真灵根", "desc": "五行相生·攻守均衡·稳步筑基结丹之才", "speed": 1.5, "bonus": 10, "weight": 22, "aptitude": "奇才", "rarity": "百里挑一"},
	"heaven": {"id": "heaven", "label": "单系天灵根", "desc": "极纯吸灵·筑基结丹瓶颈大减", "speed": 2.4, "bonus": 18, "weight": 8, "aptitude": "天才", "rarity": "千里挑一"},
	"mutant": {"id": "mutant", "label": "变异雷剑灵根", "desc": "杀伐第一·雷剑共鸣·千里挑一奇才", "speed": 2.6, "bonus": 22, "weight": 6, "aptitude": "天才", "rarity": "千里挑一"},
	"none_body": {"id": "none_body", "label": "无灵根·古神纯体脉", "desc": "不修灵气·专修肉身星点与妖血锻骨", "speed": 1.3, "bonus": 5, "weight": 10, "aptitude": "奇才", "rarity": "百里挑一"},
}

const PHYSIQUES: Dictionary = {
	"mortal_body": {"id": "mortal_body", "label": "寻常凡体", "desc": "无特殊加持·全凭后天机缘与丹药堆叠", "power": 1.0, "qi_mult": 1.0, "break_bonus": 0.0, "leap": false, "spell": "无先天异象", "weight": 50},
	"supreme_bone": {"id": "supreme_bone", "label": "至尊骨", "desc": "天生宝术·越阶逆伐神威", "power": 1.68, "qi_mult": 1.45, "break_bonus": 10.0, "leap": true, "spell": "上苍劫光（天生宝术）", "weight": 4},
	"double_pupil": {"id": "double_pupil", "label": "上古重瞳", "desc": "勘破虚妄·毁灭瞳术", "power": 1.65, "qi_mult": 1.40, "break_bonus": 10.0, "leap": true, "spell": "重瞳开天辟地（破妄真瞳）", "weight": 4},
	"dao_embryo": {"id": "dao_embryo", "label": "先天道胎", "desc": "万法亲和·悟性逆天", "power": 1.55, "qi_mult": 1.55, "break_bonus": 14.0, "leap": true, "spell": "万法亲和共鸣（无瓶颈悟道）", "weight": 5},
	"ancient_sacred": {"id": "ancient_sacred", "label": "荒古圣体", "desc": "金血不灭·近战无敌", "power": 1.62, "qi_mult": 1.30, "break_bonus": 8.0, "leap": true, "spell": "六道轮回拳 · 圣体金血", "weight": 5},
	"ten_fiend": {"id": "ten_fiend", "label": "十凶遗血（真龙/天凰）", "desc": "十凶宝术返祖", "power": 1.52, "qi_mult": 1.35, "break_bonus": 9.0, "leap": true, "spell": "十凶返祖天音", "weight": 7},
	"god_star": {"id": "god_star", "label": "古神星脉", "desc": "眉心凝星·百毒不侵", "power": 1.48, "qi_mult": 1.25, "break_bonus": 8.0, "leap": true, "spell": "古神指星破法", "weight": 8},
	"yin_curse": {"id": "yin_curse", "label": "太阴绝脉", "desc": "阴寒奇脉·极忌至阳刚猛法", "power": 1.25, "qi_mult": 1.20, "break_bonus": -4.0, "leap": false, "spell": "九幽玄冰寒域（极怕刚阳反噬）", "weight": 9},
	"tianni_luck": {"id": "tianni_luck", "label": "天逆古神气运体", "desc": "夺天地造化·顺为凡逆则仙·机缘气运暴涨", "power": 1.50, "qi_mult": 1.38, "break_bonus": 12.0, "leap": true, "spell": "逆天改命（破境逢凶化吉）", "weight": 5},
	"god_remnant_resist": {"id": "god_remnant_resist", "label": "净灭抗劫躯", "desc": "抗异质侵蚀与天劫雷罚·走火入魔大幅减免", "power": 1.45, "qi_mult": 1.28, "break_bonus": 15.0, "leap": true, "spell": "紫晶抗劫护体", "weight": 6},
	"flame_affinity": {"id": "flame_affinity", "label": "焚天火灵体", "desc": "天生亲和天地异火·炼丹吞噬异火火毒减半", "power": 1.46, "qi_mult": 1.36, "break_bonus": 10.0, "leap": true, "spell": "异火焚天诀", "weight": 6},
}

const MANUALS: Dictionary = {
	"basic_breath": {"id": "basic_breath", "name": "《凡品粗浅吐纳诀》", "tag": "凡品引气基础", "dao": "阵道", "grade": "凡品", "grade_rank": 0, "is_body_temper": false, "qi_mult": 0.75},
	"qingshi_qi": {"id": "qingshi_qi", "name": "《青石炼气诀》", "tag": "黄阶剑气吐纳", "dao": "剑道", "grade": "黄阶", "grade_rank": 1, "is_body_temper": false, "qi_mult": 0.95},
	"houtu_qi": {"id": "houtu_qi", "name": "《厚土引气功》", "tag": "黄阶中正稳固", "dao": "阵道", "grade": "黄阶", "grade_rank": 1, "is_body_temper": false, "qi_mult": 0.92},
	"bull_bone": {"id": "bull_bone", "name": "《蛮牛锻骨功》", "tag": "黄阶入门炼体", "dao": "炼体", "grade": "黄阶", "grade_rank": 1, "is_body_temper": true, "qi_mult": 0.90},
	"wood_elixir": {"id": "wood_elixir", "name": "《青木九转长生诀》", "tag": "玄阶丹道长生", "dao": "丹鼎", "grade": "玄阶", "grade_rank": 2, "is_body_temper": false, "qi_mult": 1.15},
	"hundred_beast_body": {"id": "hundred_beast_body", "name": "《百兽炼体诀》", "tag": "玄阶妖血淬骨", "dao": "炼体", "grade": "玄阶", "grade_rank": 2, "is_body_temper": true, "qi_mult": 1.15},
	"soul_banner": {"id": "soul_banner", "name": "《十亿尊魂真经》", "tag": "玄阶幽冥鬼道", "dao": "魂道", "grade": "玄阶", "grade_rank": 2, "is_body_temper": false, "qi_mult": 1.18},
	"chaos_five": {"id": "chaos_five", "name": "《玄黄混沌归元经》", "tag": "地阶专化五灵", "dao": "丹鼎", "grade": "地阶", "grade_rank": 3, "is_body_temper": false, "qi_mult": 1.32},
	"wan_shou_body": {"id": "wan_shou_body", "name": "《万兽化丹淬体经》", "tag": "地阶大妖锻体", "dao": "炼体", "grade": "地阶", "grade_rank": 3, "is_body_temper": true, "qi_mult": 1.30},
	"sword_void": {"id": "sword_void", "name": "《太虚斩仙剑经》", "tag": "天阶至刚剑道", "dao": "剑道", "grade": "天阶", "grade_rank": 4, "is_body_temper": false, "qi_mult": 1.50, "min_blood_tenths": 4, "bloodline_gated": true},
	"god_nine": {"id": "god_nine", "name": "《古神九星炼体诀》", "tag": "天阶帝经炼体", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "is_body_temper": true, "qi_mult": 1.50, "min_blood_tenths": 4, "bloodline_gated": true},
	"kunpeng": {"id": "kunpeng", "name": "《太古鲲鹏宝术》", "tag": "天阶十凶妖法", "dao": "驭兽", "grade": "天阶", "grade_rank": 4, "is_body_temper": false, "qi_mult": 1.48, "min_blood_tenths": 4, "bloodline_gated": true},
	"dragon_scale_art": {"id": "dragon_scale_art", "name": "《潜龙化鳞诀》", "tag": "玄阶真龙体脉·需2成血脉", "dao": "炼体", "grade": "玄阶", "grade_rank": 2, "is_body_temper": true, "qi_mult": 1.24, "min_blood_tenths": 2, "bloodline_gated": true, "bloodline_req": ["dragon", "yao"]},
	"dragon_king_sutra": {"id": "dragon_king_sutra", "name": "《太古真龙霸世经》", "tag": "天阶真龙攻防·需6成纯净血脉", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "is_body_temper": true, "qi_mult": 1.56, "min_blood_tenths": 6, "bloodline_gated": true, "bloodline_req": ["dragon", "yao"]},
	"ancestral_dragon_immortal": {"id": "ancestral_dragon_immortal", "name": "《祖龙叩仙帝经》", "tag": "帝阶真龙本源·需9成归宗血脉", "dao": "炼体", "grade": "帝阶", "grade_rank": 5, "is_body_temper": true, "qi_mult": 1.82, "min_blood_tenths": 9, "bloodline_gated": true, "bloodline_req": ["dragon"]},
	"human_celestial_dao": {"id": "human_celestial_dao", "name": "《太初人皇万法书》", "tag": "帝阶人族祖经·需7成王族血脉", "dao": "剑道", "grade": "帝阶", "grade_rank": 5, "is_body_temper": false, "qi_mult": 1.78, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["human"]},
	"yao_ten_fiend_canon": {"id": "yao_ten_fiend_canon", "name": "《十凶返祖天妖经》", "tag": "帝阶十凶祖法·需7成王族血脉", "dao": "驭兽", "grade": "帝阶", "grade_rank": 5, "is_body_temper": true, "qi_mult": 1.76, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["yao", "dragon", "phoenix"]},
	"demon_nine_star_edict": {"id": "demon_nine_star_edict", "name": "《九星古神开天典》", "tag": "帝阶古神极躯·需7成王族血脉", "dao": "炼体", "grade": "帝阶", "grade_rank": 5, "is_body_temper": true, "qi_mult": 1.80, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["demon"]},
	"ghost_six_paths_sutra": {"id": "ghost_six_paths_sutra", "name": "《六道轮回冥尊经》", "tag": "帝阶幽冥祖典·需7成王族血脉", "dao": "魂道", "grade": "帝阶", "grade_rank": 5, "is_body_temper": false, "qi_mult": 1.75, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["ghost"]},
	"phoenix_nirvana_script": {"id": "phoenix_nirvana_script", "name": "《太古真凰涅槃经》", "tag": "帝阶真凰祖经·需6成纯净血脉", "dao": "丹鼎", "grade": "帝阶", "grade_rank": 5, "is_body_temper": false, "qi_mult": 1.72, "min_blood_tenths": 6, "bloodline_gated": true, "bloodline_req": ["phoenix", "yao"]},
	"qingyun_sword_scroll": {"id": "qingyun_sword_scroll", "name": "《青云分光剑诀》", "tag": "玄阶通用剑道·无血脉限制", "dao": "剑道", "grade": "玄阶", "grade_rank": 2, "is_body_temper": false, "qi_mult": 1.18},
	"ziwei_array_canon": {"id": "ziwei_array_canon", "name": "《紫微周天阵典》", "tag": "玄阶通用阵道·无血脉限制", "dao": "阵道", "grade": "玄阶", "grade_rank": 2, "is_body_temper": false, "qi_mult": 1.16},
	"wanshou_taming_script": {"id": "wanshou_taming_script", "name": "《百灵驭兽通玄录》", "tag": "玄阶通用驭兽·无血脉限制", "dao": "驭兽", "grade": "玄阶", "grade_rank": 2, "is_body_temper": false, "qi_mult": 1.17},
	"qingming_sword_sutra": {"id": "qingming_sword_sutra", "name": "《青冥化虹剑经》", "tag": "地阶通用剑道·无血脉限制", "dao": "剑道", "grade": "地阶", "grade_rank": 3, "is_body_temper": false, "qi_mult": 1.35},
	"jiuzhuan_elixir_canon": {"id": "jiuzhuan_elixir_canon", "name": "《九转灵鼎丹经》", "tag": "地阶通用丹鼎·无血脉限制", "dao": "丹鼎", "grade": "地阶", "grade_rank": 3, "is_body_temper": false, "qi_mult": 1.34},
	"bagua_star_array": {"id": "bagua_star_array", "name": "《八卦星罗镇岳图》", "tag": "地阶通用阵道·无血脉限制", "dao": "阵道", "grade": "地阶", "grade_rank": 3, "is_body_temper": false, "qi_mult": 1.33},
	"xuanming_soul_sutra": {"id": "xuanming_soul_sutra", "name": "《玄冥养神凝魂诀》", "tag": "地阶通用魂道·无血脉限制", "dao": "魂道", "grade": "地阶", "grade_rank": 3, "is_body_temper": false, "qi_mult": 1.34},
	"taiji_dao_body": {"id": "taiji_dao_body", "name": "《太极混元锻圣诀》", "tag": "天阶通用炼体·无血脉限制", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "is_body_temper": true, "qi_mult": 1.48},
}

const ORDERED_MANUAL_IDS: Array[String] = [
	"basic_breath", "qingshi_qi", "houtu_qi", "bull_bone",
	"wood_elixir", "hundred_beast_body", "dragon_scale_art", "soul_banner",
	"qingyun_sword_scroll", "ziwei_array_canon", "wanshou_taming_script",
	"chaos_five", "wan_shou_body", "qingming_sword_sutra", "jiuzhuan_elixir_canon", "bagua_star_array", "xuanming_soul_sutra",
	"sword_void", "god_nine", "kunpeng", "dragon_king_sutra", "taiji_dao_body",
	"phoenix_nirvana_script", "human_celestial_dao", "yao_ten_fiend_canon", "demon_nine_star_edict", "ghost_six_paths_sutra", "ancestral_dragon_immortal",
]

static func get_manual_price(manual_id: String) -> Dictionary:
	var cfg: Dictionary = MANUALS.get(manual_id, {})
	if cfg.is_empty():
		return {}
	match int(cfg.get("grade_rank", 0)):
		0:
			return {"silver": 180}
		1:
			return {"spirit_stone": 150}
		2:
			return {"spirit_stone": 380}
		3:
			return {"spirit_stone": 900}
		4:
			return {"spirit_stone": 2200, "spirit_jade": 8}
		5:
			return {"spirit_stone": 5000, "spirit_jade": 25}
		_:
			return {"spirit_stone": 150}

static func get_recipe_price(recipe_id: String) -> Dictionary:
	var cfg: Dictionary = AlchemyFlameData.ALCHEMY_RECIPES.get(recipe_id, {})
	if cfg.is_empty():
		return {}
	match int(cfg.get("tier", 1)):
		1:
			return {"spirit_stone": 120}
		2:
			return {"spirit_stone": 280}
		3:
			return {"spirit_stone": 650}
		4:
			return {"spirit_stone": 1400, "spirit_jade": 4}
		5:
			return {"spirit_stone": 3000, "spirit_jade": 15}
		_:
			return {"spirit_stone": 120}

const ARTIFACTS: Dictionary = {
	"iron_gear": {"id": "iron_gear", "name": "制式玄铁法器", "tag": "外门批量炼制", "grade": "凡阶", "bonus_power": 1.0, "qi_bonus": 0.0, "break_save": 0.0, "craft_cost": {"iron": 25, "coal": 10}},
	"flying_sword": {"id": "flying_sword", "name": "青云本命飞剑", "tag": "极品灵器·剑意增幅", "grade": "灵阶", "bonus_power": 1.15, "qi_bonus": 0.12, "break_save": 6.0, "craft_cost": {"iron": 45, "coal": 15, "spirit_stone": 60}},
	"star_halberd": {"id": "star_halberd", "name": "碎星古神戟", "tag": "重宝·破甲震山", "grade": "宝阶", "bonus_power": 1.15, "qi_bonus": 0.08, "break_save": 5.0, "craft_cost": {"iron": 60, "coal": 20, "spirit_stone": 80}},
	"demon_tower": {"id": "demon_tower", "name": "十凶镇妖塔", "tag": "镇压气运·驭兽神威", "grade": "宝阶", "bonus_power": 1.12, "qi_bonus": 0.10, "break_save": 10.0, "craft_cost": {"iron": 40, "demon_core_2": 1, "spirit_stone": 90}},
	"soul_flag": {"id": "soul_flag", "name": "十亿尊魂幡", "tag": "收魂化兵·阴煞领域", "grade": "宝阶", "bonus_power": 1.14, "qi_bonus": 0.12, "break_save": 8.0, "craft_cost": {"wood": 40, "spirit_stone": 95}},
	"pill_cauldron": {"id": "pill_cauldron", "name": "九转紫金丹炉", "tag": "护脉回元·炼丹神品", "grade": "道阶", "bonus_power": 1.10, "qi_bonus": 0.18, "break_save": 12.0, "craft_cost": {"iron": 50, "coal": 25, "spirit_jade": 5, "spirit_stone": 120}},
}

const ORDERED_ARTIFACT_IDS: Array[String] = [
	"iron_gear", "flying_sword", "star_halberd", "demon_tower", "soul_flag", "pill_cauldron",
]

const PERSONALITIES: Array[Dictionary] = [
	{"id": "diligent", "label": "勤勉踏实", "fatigue_mult": 0.85, "mood_drift": 1.0, "romance_bias": 1.0, "desc": "劳作不易倦，心境稳固。"},
	{"id": "sword_hearted", "label": "剑心通明", "fatigue_mult": 1.0, "mood_drift": 0.5, "romance_bias": 0.75, "desc": "悟剑专精，少有杂念。"},
	{"id": "unruly", "label": "桀骜不驯", "fatigue_mult": 1.15, "mood_drift": -1.0, "romance_bias": 0.9, "desc": "不喜受拘，战意充沛。"},
	{"id": "affectionate", "label": "温柔重情", "fatigue_mult": 0.95, "mood_drift": 1.5, "romance_bias": 1.45, "desc": "极重家族情谊，易结道侣羁绊。"},
	{"id": "clever", "label": "机敏多智", "fatigue_mult": 0.9, "mood_drift": 0.8, "romance_bias": 1.15, "desc": "悟性灵巧，善学杂艺与商贸。"},
	{"id": "serene", "label": "淡泊清修", "fatigue_mult": 0.8, "mood_drift": 1.8, "romance_bias": 0.6, "desc": "道心澄澈，闭关打坐不易烦躁。"},
]

const ILLNESS_NAMES: Array[String] = [
	"风寒喘嗽", "瘴疠蚀气", "劳损内虚", "寒湿痹痛",
]

const RANDOM_NAMES: Array[String] = [
	"石清玄", "林清源", "石昊然", "苏婉儿", "叶孤城", "墨九幽",
	"厉飞羽", "涂山青", "楚荒", "王腾霄", "顾长歌", "萧月寒",
]

const SURNAMES: Array[String] = ["石", "林", "苏", "叶", "陈", "陆", "顾", "萧", "楚", "许", "白", "韩", "沈", "裴", "慕"]
const GIVEN_NAMES_M: Array[String] = ["清玄", "柱", "安", "长歌", "子墨", "铁牛", "景行", "明远", "青阳", "承志", "修远", "苍"]
const GIVEN_NAMES_F: Array[String] = ["清莲", "婉儿", "若水", "云舒", "月寒", "灵犀", "素心", "知微", "青筠", "芷兰", "烟萝", "曦"]
