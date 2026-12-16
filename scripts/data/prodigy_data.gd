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
	"basic_breath": {
		"id": "basic_breath", "name": "《凡品粗浅吐纳诀》", "tag": "凡品引气基础", "dao": "阵道", "grade": "凡品", "grade_rank": 0, "grade_tier": 0,
		"school": "arcane", "desc": "凡俗散修入门吐纳法，吐纳微弱灵气。", "is_body_temper": false,
		"qi_mult": 0.75, "hp_mult": 1.00, "mp_mult": 1.01, "atk_mult": 1.00,
		"price": {"silver": 180, "spirit_stone": 60}, "vfx_id": "tpl_qi_pulse", "vfx_tint": "#cbd5e1", "vfx_scale": 0.9,
		"source_type": "sect", "sect_id": "", "unlock_rank": "initiate", "witch_id": "",
	},
	"qingshi_qi": {
		"id": "qingshi_qi", "name": "《青石炼气诀》", "tag": "黄阶剑气吐纳", "dao": "剑道", "grade": "黄阶", "grade_rank": 1, "grade_tier": 3,
		"school": "sword", "desc": "青石剑宗传世引气诀，兼修一丝锐利剑气。", "is_body_temper": false,
		"qi_mult": 0.95, "hp_mult": 1.08, "mp_mult": 1.10, "atk_mult": 1.09,
		"price": {"spirit_stone": 150}, "vfx_id": "tpl_sword_slash", "vfx_tint": "#93c5fd", "vfx_scale": 1.0,
		"source_type": "sect", "sect_id": "sect_qingshi", "unlock_rank": "initiate", "witch_id": "",
	},
	"houtu_qi": {
		"id": "houtu_qi", "name": "《厚土引气功》", "tag": "黄阶中正稳固", "dao": "阵道", "grade": "黄阶", "grade_rank": 1, "grade_tier": 3,
		"school": "array", "desc": "稳固丹田根基，灵气绵长厚重。", "is_body_temper": false,
		"qi_mult": 0.92, "hp_mult": 1.11, "mp_mult": 1.12, "atk_mult": 1.07,
		"price": {"spirit_stone": 195}, "vfx_id": "tpl_array_seal", "vfx_tint": "#d97706", "vfx_scale": 1.0,
		"source_type": "sect", "sect_id": "", "unlock_rank": "initiate", "witch_id": "",
	},
	"bull_bone": {
		"id": "bull_bone", "name": "《蛮牛锻骨功》", "tag": "黄阶入门炼体", "dao": "炼体", "grade": "黄阶", "grade_rank": 1, "grade_tier": 4,
		"school": "body", "desc": "效法太古蛮牛踏地之力，锤炼筋骨气血。", "is_body_temper": true,
		"qi_mult": 0.90, "hp_mult": 1.14, "mp_mult": 1.05, "atk_mult": 1.12,
		"price": {"spirit_stone": 260}, "vfx_id": "tpl_body_quake", "vfx_tint": "#f59e0b", "vfx_scale": 1.0,
		"source_type": "sect", "sect_id": "", "unlock_rank": "advanced", "witch_id": "",
	},
	"wood_elixir": {
		"id": "wood_elixir", "name": "《青木九转长生诀》", "tag": "玄阶丹道长生", "dao": "丹鼎", "grade": "玄阶", "grade_rank": 2, "grade_tier": 6,
		"school": "alchemy", "desc": "引青木生机入鼎，生机绵延不绝。", "is_body_temper": false,
		"qi_mult": 1.15, "hp_mult": 1.22, "mp_mult": 1.25, "atk_mult": 1.16,
		"price": {"spirit_stone": 520}, "vfx_id": "tpl_pill_aura", "vfx_tint": "#4ade80", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "sect_baicao", "unlock_rank": "outer", "witch_id": "",
	},
	"hundred_beast_body": {
		"id": "hundred_beast_body", "name": "《百兽炼体诀》", "tag": "玄阶妖血淬骨", "dao": "炼体", "grade": "玄阶", "grade_rank": 2, "grade_tier": 6,
		"school": "body", "desc": "采百兽精血淬炼肉身，拳风刚猛。", "is_body_temper": true,
		"qi_mult": 1.15, "hp_mult": 1.21, "mp_mult": 1.22, "atk_mult": 1.19,
		"price": {"spirit_stone": 540}, "vfx_id": "tpl_fist_shock", "vfx_tint": "#fb923c", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "", "unlock_rank": "outer", "witch_id": "",
	},
	"soul_banner": {
		"id": "soul_banner", "name": "《十亿尊魂真经》", "tag": "玄阶幽冥鬼道", "dao": "魂道", "grade": "玄阶", "grade_rank": 2, "grade_tier": 7,
		"school": "shadow", "desc": "祭炼幽冥魂幡，摄魂夺魄。", "is_body_temper": false,
		"qi_mult": 1.18, "hp_mult": 1.22, "mp_mult": 1.30, "atk_mult": 1.21,
		"price": {"spirit_stone": 720}, "vfx_id": "tpl_soul_wisp", "vfx_tint": "#a855f7", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "sect_heishui", "unlock_rank": "inner", "witch_id": "",
	},
	"chaos_five": {
		"id": "chaos_five", "name": "《玄黄混沌归元经》", "tag": "地阶专化五灵", "dao": "丹鼎", "grade": "地阶", "grade_rank": 3, "grade_tier": 10,
		"school": "alchemy", "desc": "熔炼五行杂灵根归于混沌一元。", "is_body_temper": false,
		"qi_mult": 1.32, "hp_mult": 1.36, "mp_mult": 1.46, "atk_mult": 1.32,
		"price": {"spirit_stone": 1650}, "vfx_id": "man_hunyuan_chaos", "vfx_tint": "#facc15", "vfx_scale": 1.1,
		"source_type": "sect", "sect_id": "sect_hunyuan", "unlock_rank": "inner", "witch_id": "",
	},
	"wan_shou_body": {
		"id": "wan_shou_body", "name": "《万兽化丹淬体经》", "tag": "地阶大妖锻体", "dao": "炼体", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "body", "desc": "吞噬大妖内丹化入血肉，肉身如妖皇。", "is_body_temper": true,
		"qi_mult": 1.30, "hp_mult": 1.34, "mp_mult": 1.38, "atk_mult": 1.30,
		"price": {"spirit_stone": 1350}, "vfx_id": "man_zhenwu_tortoise", "vfx_tint": "#f97316", "vfx_scale": 1.1,
		"source_type": "sect", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"sword_void": {
		"id": "sword_void", "name": "《太虚斩仙剑经》", "tag": "天阶至刚剑道", "dao": "剑道", "grade": "天阶", "grade_rank": 4, "grade_tier": 13,
		"school": "sword", "desc": "太虚剑宗无上剑典，一剑斩破虚空。", "is_body_temper": false,
		"qi_mult": 1.50, "hp_mult": 1.46, "mp_mult": 1.62, "atk_mult": 1.45, "min_blood_tenths": 4, "bloodline_gated": true,
		"price": {"spirit_stone": 3800}, "vfx_id": "man_taixu_void", "vfx_tint": "#38bdf8", "vfx_scale": 1.2,
		"source_type": "sect", "sect_id": "sect_taixu", "unlock_rank": "core", "witch_id": "",
	},
	"god_nine": {
		"id": "god_nine", "name": "《古神九星炼体诀》", "tag": "天阶帝经炼体", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "grade_tier": 13,
		"school": "body", "desc": "眉心凝九星古神纹，力撼星辰。", "is_body_temper": true,
		"qi_mult": 1.50, "hp_mult": 1.50, "mp_mult": 1.60, "atk_mult": 1.44, "min_blood_tenths": 4, "bloodline_gated": true,
		"price": {"spirit_stone": 3900}, "vfx_id": "man_taiyi_star", "vfx_tint": "#f59e0b", "vfx_scale": 1.2,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "core", "witch_id": "",
	},
	"kunpeng": {
		"id": "kunpeng", "name": "《太古鲲鹏宝术》", "tag": "天阶十凶妖法", "dao": "驭兽", "grade": "天阶", "grade_rank": 4, "grade_tier": 12,
		"school": "arcane", "desc": "十凶鲲鹏极速阴阳宝术，扶摇九万里。", "is_body_temper": false,
		"qi_mult": 1.48, "hp_mult": 1.44, "mp_mult": 1.58, "atk_mult": 1.42, "min_blood_tenths": 4, "bloodline_gated": true,
		"price": {"spirit_stone": 3100}, "vfx_id": "man_qingming_wind", "vfx_tint": "#22d3ee", "vfx_scale": 1.15,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "core", "witch_id": "",
	},
	"dragon_scale_art": {
		"id": "dragon_scale_art", "name": "《潜龙化鳞诀》", "tag": "玄阶真龙体脉·需2成血脉", "dao": "炼体", "grade": "玄阶", "grade_rank": 2, "grade_tier": 8,
		"school": "body", "desc": "引真龙血脉凝结龙鳞护体。", "is_body_temper": true,
		"qi_mult": 1.24, "hp_mult": 1.29, "mp_mult": 1.32, "atk_mult": 1.25, "min_blood_tenths": 2, "bloodline_gated": true, "bloodline_req": ["dragon", "yao"],
		"price": {"spirit_stone": 980}, "vfx_id": "tpl_body_quake", "vfx_tint": "#eab308", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"dragon_king_sutra": {
		"id": "dragon_king_sutra", "name": "《太古真龙霸世经》", "tag": "天阶真龙攻防·需6成纯净血脉", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "grade_tier": 14,
		"school": "body", "desc": "真龙霸世拳印，崩山裂海。", "is_body_temper": true,
		"qi_mult": 1.56, "hp_mult": 1.54, "mp_mult": 1.66, "atk_mult": 1.48, "min_blood_tenths": 6, "bloodline_gated": true, "bloodline_req": ["dragon", "yao"],
		"price": {"spirit_stone": 4900}, "vfx_id": "man_longmen_tide", "vfx_tint": "#fbbf24", "vfx_scale": 1.25,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"ancestral_dragon_immortal": {
		"id": "ancestral_dragon_immortal", "name": "《祖龙叩仙帝经》", "tag": "帝阶真龙本源·需9成归宗血脉", "dao": "炼体", "grade": "帝阶", "grade_rank": 5, "grade_tier": 17,
		"school": "body", "desc": "祖龙本源帝经，一念万龙朝宗。", "is_body_temper": true,
		"qi_mult": 1.82, "hp_mult": 1.65, "mp_mult": 1.78, "atk_mult": 1.55, "min_blood_tenths": 9, "bloodline_gated": true, "bloodline_req": ["dragon"],
		"price": {"spirit_stone": 12000}, "vfx_id": "man_tiandao_seal", "vfx_tint": "#fcd34d", "vfx_scale": 1.35,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"human_celestial_dao": {
		"id": "human_celestial_dao", "name": "《太初人皇万法书》", "tag": "帝阶人族祖经·需7成王族血脉", "dao": "剑道", "grade": "帝阶", "grade_rank": 5, "grade_tier": 16,
		"school": "holy", "desc": "人皇统御万法，人道剑气镇压九州。", "is_body_temper": false,
		"qi_mult": 1.78, "hp_mult": 1.60, "mp_mult": 1.76, "atk_mult": 1.53, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["human"],
		"price": {"spirit_stone": 8800}, "vfx_id": "man_xuanhuang_bell", "vfx_tint": "#fde047", "vfx_scale": 1.3,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"yao_ten_fiend_canon": {
		"id": "yao_ten_fiend_canon", "name": "《十凶返祖天妖经》", "tag": "帝阶十凶祖法·需7成王族血脉", "dao": "驭兽", "grade": "帝阶", "grade_rank": 5, "grade_tier": 16,
		"school": "body", "desc": "演化十凶法相，妖气冲霄。", "is_body_temper": true,
		"qi_mult": 1.76, "hp_mult": 1.62, "mp_mult": 1.74, "atk_mult": 1.52, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["yao", "dragon", "phoenix"],
		"price": {"spirit_stone": 8500}, "vfx_id": "man_tianmo_blood", "vfx_tint": "#ef4444", "vfx_scale": 1.3,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"demon_nine_star_edict": {
		"id": "demon_nine_star_edict", "name": "《九星古神开天典》", "tag": "帝阶古神极躯·需7成王族血脉", "dao": "炼体", "grade": "帝阶", "grade_rank": 5, "grade_tier": 17,
		"school": "body", "desc": "九星古神肉身极境，一拳开天。", "is_body_temper": true,
		"qi_mult": 1.80, "hp_mult": 1.64, "mp_mult": 1.77, "atk_mult": 1.54, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["demon"],
		"price": {"spirit_stone": 11200}, "vfx_id": "man_taiyi_star", "vfx_tint": "#f97316", "vfx_scale": 1.35,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"ghost_six_paths_sutra": {
		"id": "ghost_six_paths_sutra", "name": "《六道轮回冥尊经》", "tag": "帝阶幽冥祖典·需7成王族血脉", "dao": "魂道", "grade": "帝阶", "grade_rank": 5, "grade_tier": 16,
		"school": "shadow", "desc": "执掌六道轮回幽冥法则。", "is_body_temper": false,
		"qi_mult": 1.75, "hp_mult": 1.58, "mp_mult": 1.77, "atk_mult": 1.51, "min_blood_tenths": 7, "bloodline_gated": true, "bloodline_req": ["ghost"],
		"price": {"spirit_stone": 8400}, "vfx_id": "man_jiuyou_abyss", "vfx_tint": "#9333ea", "vfx_scale": 1.3,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"phoenix_nirvana_script": {
		"id": "phoenix_nirvana_script", "name": "《太古真凰涅槃经》", "tag": "帝阶真凰祖经·需6成纯净血脉", "dao": "丹鼎", "grade": "帝阶", "grade_rank": 5, "grade_tier": 15,
		"school": "fire", "desc": "真凰不死神焰，浴火涅槃重生。", "is_body_temper": false,
		"qi_mult": 1.72, "hp_mult": 1.57, "mp_mult": 1.73, "atk_mult": 1.50, "min_blood_tenths": 6, "bloodline_gated": true, "bloodline_req": ["phoenix", "yao"],
		"price": {"spirit_stone": 6800}, "vfx_id": "man_danxia_sun", "vfx_tint": "#f43f5e", "vfx_scale": 1.25,
		"source_type": "ancient_cave", "sect_id": "", "unlock_rank": "grand", "witch_id": "",
	},
	"qingyun_sword_scroll": {
		"id": "qingyun_sword_scroll", "name": "《青云分光剑诀》", "tag": "玄阶通用剑道·无血脉限制", "dao": "剑道", "grade": "玄阶", "grade_rank": 2, "grade_tier": 7,
		"school": "sword", "desc": "青云剑宗真传剑诀，剑光分化万千。", "is_body_temper": false,
		"qi_mult": 1.18, "hp_mult": 1.23, "mp_mult": 1.29, "atk_mult": 1.22,
		"price": {"spirit_stone": 760}, "vfx_id": "tpl_sword_rain", "vfx_tint": "#60a5fa", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "sect_qingyun", "unlock_rank": "outer", "witch_id": "",
	},
	"ziwei_array_canon": {
		"id": "ziwei_array_canon", "name": "《紫微周天阵典》", "tag": "玄阶通用阵道·无血脉限制", "dao": "阵道", "grade": "玄阶", "grade_rank": 2, "grade_tier": 7,
		"school": "array", "desc": "引紫微星力布阵，攻防一体。", "is_body_temper": false,
		"qi_mult": 1.16, "hp_mult": 1.24, "mp_mult": 1.31, "atk_mult": 1.20,
		"price": {"spirit_stone": 740}, "vfx_id": "tpl_star_bolt", "vfx_tint": "#818cf8", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "sect_zixiao", "unlock_rank": "outer", "witch_id": "",
	},
	"wanshou_taming_script": {
		"id": "wanshou_taming_script", "name": "《百灵驭兽通玄录》", "tag": "玄阶通用驭兽·无血脉限制", "dao": "驭兽", "grade": "玄阶", "grade_rank": 2, "grade_tier": 7,
		"school": "wood", "desc": "沟通万灵兽魂，御兽协战。", "is_body_temper": false,
		"qi_mult": 1.17, "hp_mult": 1.25, "mp_mult": 1.28, "atk_mult": 1.21,
		"price": {"spirit_stone": 750}, "vfx_id": "tpl_wood_vine", "vfx_tint": "#34d399", "vfx_scale": 1.05,
		"source_type": "sect", "sect_id": "sect_feiyan", "unlock_rank": "outer", "witch_id": "",
	},
	"qingming_sword_sutra": {
		"id": "qingming_sword_sutra", "name": "《青冥化虹剑经》", "tag": "地阶通用剑道·无血脉限制", "dao": "剑道", "grade": "地阶", "grade_rank": 3, "grade_tier": 10,
		"school": "sword", "desc": "剑气化作青冥长虹，千里取首。", "is_body_temper": false,
		"qi_mult": 1.35, "hp_mult": 1.35, "mp_mult": 1.45, "atk_mult": 1.34,
		"price": {"spirit_stone": 1780}, "vfx_id": "man_qingyun_jade_sword", "vfx_tint": "#2dd4bf", "vfx_scale": 1.15,
		"source_type": "sect", "sect_id": "sect_tianjian", "unlock_rank": "inner", "witch_id": "",
	},
	"jiuzhuan_elixir_canon": {
		"id": "jiuzhuan_elixir_canon", "name": "《九转灵鼎丹经》", "tag": "地阶通用丹鼎·无血脉限制", "dao": "丹鼎", "grade": "地阶", "grade_rank": 3, "grade_tier": 10,
		"school": "alchemy", "desc": "以天地为鼎炉，炼化九转灵元。", "is_body_temper": false,
		"qi_mult": 1.34, "hp_mult": 1.36, "mp_mult": 1.47, "atk_mult": 1.31,
		"price": {"spirit_stone": 1720}, "vfx_id": "man_yaochi_lotus", "vfx_tint": "#10b981", "vfx_scale": 1.15,
		"source_type": "sect", "sect_id": "sect_baicao", "unlock_rank": "inner", "witch_id": "",
	},
	"bagua_star_array": {
		"id": "bagua_star_array", "name": "《八卦星罗镇岳图》", "tag": "地阶通用阵道·无血脉限制", "dao": "阵道", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "array", "desc": "八卦星罗密布，镇压一方山岳。", "is_body_temper": false,
		"qi_mult": 1.33, "hp_mult": 1.34, "mp_mult": 1.42, "atk_mult": 1.30,
		"price": {"spirit_stone": 1450}, "vfx_id": "man_wanxiang_array", "vfx_tint": "#6366f1", "vfx_scale": 1.15,
		"source_type": "sect", "sect_id": "sect_butian", "unlock_rank": "inner", "witch_id": "",
	},
	"xuanming_soul_sutra": {
		"id": "xuanming_soul_sutra", "name": "《玄冥养神凝魂诀》", "tag": "地阶通用魂道·无血脉限制", "dao": "魂道", "grade": "地阶", "grade_rank": 3, "grade_tier": 10,
		"school": "ice", "desc": "玄冥寒气凝练元神，神魂坚如玄冰。", "is_body_temper": false,
		"qi_mult": 1.34, "hp_mult": 1.35, "mp_mult": 1.48, "atk_mult": 1.32,
		"price": {"spirit_stone": 1740}, "vfx_id": "man_kunlun_frost", "vfx_tint": "#38bdf8", "vfx_scale": 1.15,
		"source_type": "sect", "sect_id": "sect_heishui", "unlock_rank": "inner", "witch_id": "",
	},
	"taiji_dao_body": {
		"id": "taiji_dao_body", "name": "《太极混元锻圣诀》", "tag": "天阶通用炼体·无血脉限制", "dao": "炼体", "grade": "天阶", "grade_rank": 4, "grade_tier": 12,
		"school": "body", "desc": "阴阳太极流转周身，刚柔并济。", "is_body_temper": true,
		"qi_mult": 1.48, "hp_mult": 1.46, "mp_mult": 1.56, "atk_mult": 1.41,
		"price": {"spirit_stone": 3200}, "vfx_id": "man_wuliang_buddha", "vfx_tint": "#fef08a", "vfx_scale": 1.2,
		"source_type": "sect", "sect_id": "sect_hunyuan", "unlock_rank": "core", "witch_id": "",
	},
	"art_dragon_scale": {
		"id": "art_dragon_scale", "name": "《烛龙焚血秘法》", "tag": "地阶异兽血脉秘法·需3成龙脉", "dao": "炼体", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "fire", "desc": "激发远古烛龙血脉，肉身覆龙鳞烈焰，破甲灼魂。", "is_body_temper": false,
		"qi_mult": 1.42, "hp_mult": 1.45, "mp_mult": 1.40, "atk_mult": 1.46, "min_blood_tenths": 3, "bloodline_gated": true, "bloodline_req": ["dragon"],
		"price": {"spirit_stone": 1200}, "vfx_id": "tpl_dragon_breath", "vfx_tint": "#f59e0b", "vfx_scale": 1.15,
		"source_type": "underground_tomb", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"art_kunpeng_devour": {
		"id": "art_kunpeng_devour", "name": "《鲲鹏吞天秘术》", "tag": "地阶异兽血脉秘法·需3成妖脉", "dao": "驭兽", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "water", "desc": "古墓真灵鲲鹏所留秘术，御风吞灵，极速克敌。", "is_body_temper": false,
		"qi_mult": 1.44, "hp_mult": 1.38, "mp_mult": 1.46, "atk_mult": 1.44, "min_blood_tenths": 3, "bloodline_gated": true, "bloodline_req": ["yao"],
		"price": {"spirit_stone": 1200}, "vfx_id": "tpl_star_bolt", "vfx_tint": "#38bdf8", "vfx_scale": 1.15,
		"source_type": "underground_tomb", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"art_ancient_god_body": {
		"id": "art_ancient_god_body", "name": "《古神镇狱血诀》", "tag": "地阶古神血脉秘法·需3成古神脉", "dao": "炼体", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "body", "desc": "古神星印镇狱秘传，不靠灵气亦能肉身抗鼎摧城。", "is_body_temper": true,
		"qi_mult": 1.38, "hp_mult": 1.54, "mp_mult": 1.32, "atk_mult": 1.48, "min_blood_tenths": 3, "bloodline_gated": true, "bloodline_req": ["demon"],
		"price": {"spirit_stone": 1200}, "vfx_id": "man_wuliang_buddha", "vfx_tint": "#ea580c", "vfx_scale": 1.15,
		"source_type": "underground_tomb", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"art_phoenix_rebirth": {
		"id": "art_phoenix_rebirth", "name": "《天凰浴火秘法》", "tag": "地阶天凰血脉秘法·需3成凰脉", "dao": "丹鼎", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "fire", "desc": "燃血聚凰焰，濒死浴火自愈且增幅炼丹神效。", "is_body_temper": false,
		"qi_mult": 1.45, "hp_mult": 1.42, "mp_mult": 1.48, "atk_mult": 1.40, "min_blood_tenths": 3, "bloodline_gated": true, "bloodline_req": ["phoenix"],
		"price": {"spirit_stone": 1200}, "vfx_id": "man_danxia_sun", "vfx_tint": "#fb7185", "vfx_scale": 1.15,
		"source_type": "underground_tomb", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
	"art_witch_totem": {
		"id": "art_witch_totem", "name": "《祖巫血图腾秘法》", "tag": "地阶祖巫血脉秘法·需3成祖巫脉", "dao": "炼体", "grade": "地阶", "grade_rank": 3, "grade_tier": 9,
		"school": "body", "desc": "祭炼十二祖巫血脉图腾，巫煞护体撼动山岳。", "is_body_temper": true,
		"qi_mult": 1.40, "hp_mult": 1.52, "mp_mult": 1.36, "atk_mult": 1.47, "min_blood_tenths": 3, "bloodline_gated": true, "bloodline_req": ["witch"],
		"price": {"spirit_stone": 1200}, "vfx_id": "tpl_wood_vine", "vfx_tint": "#d97706", "vfx_scale": 1.15,
		"source_type": "underground_tomb", "sect_id": "", "unlock_rank": "inner", "witch_id": "",
	},
}

const ORDERED_MANUAL_IDS: Array[String] = [
	"basic_breath", "qingshi_qi", "houtu_qi", "bull_bone",
	"wood_elixir", "hundred_beast_body", "dragon_scale_art", "soul_banner",
	"qingyun_sword_scroll", "ziwei_array_canon", "wanshou_taming_script",
	"chaos_five", "wan_shou_body", "qingming_sword_sutra", "jiuzhuan_elixir_canon", "bagua_star_array", "xuanming_soul_sutra",
	"art_dragon_scale", "art_kunpeng_devour", "art_ancient_god_body", "art_phoenix_rebirth", "art_witch_totem",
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
	# T1 凡阶 / 凡武神兵 (Mortal / Martial Forging)
	"iron_gear": {"id": "iron_gear", "name": "制式玄铁法器", "tag": "外门批量炼制·均衡", "grade": "凡阶", "tier": 1, "dao": "", "bonus_power": 1.05, "qi_bonus": 0.0, "break_save": 1.0, "craft_cost": {"iron": 25, "coal": 10}},
	"heavy_halberd_mortal": {"id": "heavy_halberd_mortal", "name": "精钢破甲长戟", "tag": "凡武重兵·破盾摧坚", "grade": "凡阶", "tier": 1, "dao": "炼体", "bonus_power": 1.10, "qi_bonus": 0.0, "break_save": 2.0, "craft_cost": {"iron": 35, "wood": 15, "coal": 12}},
	"repeating_crossbow": {"id": "repeating_crossbow", "name": "神臂连发硬弩", "tag": "机巧远射·连矢破阵", "grade": "凡阶", "tier": 1, "dao": "阵道", "bonus_power": 1.09, "qi_bonus": 0.02, "break_save": 2.0, "craft_cost": {"wood": 30, "iron": 28, "silver": 25}},
	"pavilion_shield": {"id": "pavilion_shield", "name": "龟甲玄铁重盾", "tag": "重甲御敌·固本守关", "grade": "凡阶", "tier": 1, "dao": "炼体", "bonus_power": 1.08, "qi_bonus": 0.02, "break_save": 4.0, "craft_cost": {"iron": 40, "stone": 20, "coal": 10}},
	# T2 灵阶 (Spirit Tier)
	"flying_sword": {"id": "flying_sword", "name": "青云本命飞剑", "tag": "极品灵器·剑意增幅", "grade": "灵阶", "tier": 2, "dao": "剑道", "bonus_power": 1.16, "qi_bonus": 0.12, "break_save": 6.0, "craft_cost": {"iron": 45, "coal": 15, "spirit_stone": 60}},
	"azure_bamboo_flute": {"id": "azure_bamboo_flute", "name": "青竹唤灵笛", "tag": "木灵音波·御兽亲和", "grade": "灵阶", "tier": 2, "dao": "驭兽", "bonus_power": 1.13, "qi_bonus": 0.14, "break_save": 6.0, "craft_cost": {"wood": 45, "herb": 25, "spirit_stone": 55}},
	"crimson_fire_fan": {"id": "crimson_fire_fan", "name": "离火赤羽扇", "tag": "火灵术法·焚阵灼邪", "grade": "灵阶", "tier": 2, "dao": "丹鼎", "bonus_power": 1.17, "qi_bonus": 0.10, "break_save": 5.0, "craft_cost": {"iron": 30, "coal": 30, "spirit_stone": 65}},
	"jade_spirit_pendant": {"id": "jade_spirit_pendant", "name": "碧玉温脉佩", "tag": "清心宁神·护脉养元", "grade": "灵阶", "tier": 2, "dao": "丹鼎", "bonus_power": 1.10, "qi_bonus": 0.20, "break_save": 10.0, "craft_cost": {"stone": 30, "herb": 35, "spirit_stone": 60}},
	"lightning_seal": {"id": "lightning_seal", "name": "引霄镇雷印", "tag": "天雷威压·破魔镇煞", "grade": "灵阶", "tier": 2, "dao": "阵道", "bonus_power": 1.18, "qi_bonus": 0.08, "break_save": 6.0, "craft_cost": {"iron": 50, "spirit_stone": 70}},
	"wind_boots": {"id": "wind_boots", "name": "御风逐影靴", "tag": "身法疾行·探险奇捷", "grade": "灵阶", "tier": 2, "dao": "剑道", "bonus_power": 1.14, "qi_bonus": 0.12, "break_save": 7.0, "craft_cost": {"herb": 25, "wood": 30, "spirit_stone": 55}},
	# T3 宝阶 (Treasure Tier)
	"star_halberd": {"id": "star_halberd", "name": "碎星古神戟", "tag": "重宝·破甲震山", "grade": "宝阶", "tier": 3, "dao": "炼体", "bonus_power": 1.24, "qi_bonus": 0.08, "break_save": 7.0, "craft_cost": {"iron": 60, "coal": 20, "spirit_stone": 85}},
	"demon_tower": {"id": "demon_tower", "name": "十凶镇妖塔", "tag": "镇压气运·驭兽神威", "grade": "宝阶", "tier": 3, "dao": "驭兽", "bonus_power": 1.22, "qi_bonus": 0.12, "break_save": 11.0, "craft_cost": {"iron": 40, "demon_core_2": 1, "spirit_stone": 95}},
	"soul_flag": {"id": "soul_flag", "name": "十亿尊魂幡", "tag": "收魂化兵·阴煞领域", "grade": "宝阶", "tier": 3, "dao": "魂道", "bonus_power": 1.25, "qi_bonus": 0.12, "break_save": 9.0, "craft_cost": {"wood": 40, "spirit_stone": 100}},
	"thunder_drum": {"id": "thunder_drum", "name": "天雷夔牛鼓", "tag": "战阵擂威·全军振奋", "grade": "宝阶", "tier": 3, "dao": "阵道", "bonus_power": 1.23, "qi_bonus": 0.10, "break_save": 9.0, "craft_cost": {"wood": 50, "beast_blood": 4, "spirit_stone": 90}},
	"dragon_bone_spear": {"id": "dragon_bone_spear", "name": "真龙脊骨枪", "tag": "龙威破煞·锋锐绝伦", "grade": "宝阶", "tier": 3, "dao": "炼体", "bonus_power": 1.27, "qi_bonus": 0.09, "break_save": 8.0, "craft_cost": {"iron": 65, "beast_blood": 5, "spirit_stone": 110}},
	"mountain_river_scroll": {"id": "mountain_river_scroll", "name": "山河社稷图残卷", "tag": "阵图镇界·聚灵护宗", "grade": "宝阶", "tier": 3, "dao": "阵道", "bonus_power": 1.20, "qi_bonus": 0.22, "break_save": 13.0, "craft_cost": {"herb": 40, "spirit_jade": 3, "spirit_stone": 105}},
	# T4 道阶 (Dao Tier)
	"pill_cauldron": {"id": "pill_cauldron", "name": "九转紫金丹炉", "tag": "护脉回元·炼丹神品", "grade": "道阶", "tier": 4, "dao": "丹鼎", "bonus_power": 1.24, "qi_bonus": 0.24, "break_save": 15.0, "craft_cost": {"iron": 55, "coal": 25, "spirit_jade": 5, "spirit_stone": 140}},
	"kunlun_mirror": {"id": "kunlun_mirror", "name": "昆仑鉴心古镜", "tag": "洞察虚妄·破境护心", "grade": "道阶", "tier": 4, "dao": "阵道", "bonus_power": 1.28, "qi_bonus": 0.22, "break_save": 18.0, "craft_cost": {"iron": 45, "spirit_jade": 6, "spirit_stone": 150}},
	"seven_star_sword": {"id": "seven_star_sword", "name": "七星斩道青锋", "tag": "北斗剑阵·越阶斩尊", "grade": "道阶", "tier": 4, "dao": "剑道", "bonus_power": 1.36, "qi_bonus": 0.16, "break_save": 11.0, "craft_cost": {"iron": 80, "spirit_jade": 7, "spirit_stone": 165}},
	"nine_nether_bell": {"id": "nine_nether_bell", "name": "九幽摄魂钟", "tag": "黄泉音波·震碎神魂", "grade": "道阶", "tier": 4, "dao": "魂道", "bonus_power": 1.34, "qi_bonus": 0.18, "break_save": 12.0, "craft_cost": {"iron": 60, "demon_core_3": 1, "spirit_stone": 160}},
	"bagua_compass": {"id": "bagua_compass", "name": "先天八卦罗盘", "tag": "推演天机·阵道绝巅", "grade": "道阶", "tier": 4, "dao": "阵道", "bonus_power": 1.26, "qi_bonus": 0.28, "break_save": 16.0, "craft_cost": {"wood": 45, "spirit_jade": 8, "spirit_stone": 155}},
	# T5 仙阶 (Immortal Tier)
	"pangu_axe_shard": {"id": "pangu_axe_shard", "name": "开天残锋斧", "tag": "鸿蒙伟力·一斧破万法", "grade": "仙阶", "tier": 5, "dao": "炼体", "bonus_power": 1.50, "qi_bonus": 0.20, "break_save": 16.0, "craft_cost": {"iron": 120, "pangu_bone": 2, "spirit_jade": 12, "spirit_stone": 280}},
	"chaos_lotus_lamp": {"id": "chaos_lotus_lamp", "name": "混沌青莲宝灯", "tag": "造化青莲·护道长生", "grade": "仙阶", "tier": 5, "dao": "丹鼎", "bonus_power": 1.42, "qi_bonus": 0.38, "break_save": 24.0, "craft_cost": {"herb": 80, "spirit_jade": 14, "spirit_stone": 260}},
	"donghuang_bell": {"id": "donghuang_bell", "name": "东皇镇世钟", "tag": "帝兵余韵·万邪辟易", "grade": "仙阶", "tier": 5, "dao": "魂道", "bonus_power": 1.48, "qi_bonus": 0.30, "break_save": 22.0, "craft_cost": {"iron": 110, "demon_core_3": 2, "spirit_jade": 15, "spirit_stone": 300}},
}

const ORDERED_ARTIFACT_IDS: Array[String] = [
	"iron_gear", "heavy_halberd_mortal", "repeating_crossbow", "pavilion_shield",
	"flying_sword", "azure_bamboo_flute", "crimson_fire_fan", "jade_spirit_pendant", "lightning_seal", "wind_boots",
	"star_halberd", "demon_tower", "soul_flag", "thunder_drum", "dragon_bone_spear", "mountain_river_scroll",
	"pill_cauldron", "kunlun_mirror", "seven_star_sword", "nine_nether_bell", "bagua_compass",
	"pangu_axe_shard", "chaos_lotus_lamp", "donghuang_bell",
]


static func get_artifacts_by_tier(min_tier: int, max_tier: int) -> Array[String]:
	var out: Array[String] = []
	for aid in ORDERED_ARTIFACT_IDS:
		var t: int = int(ARTIFACTS[aid].get("tier", 1))
		if t >= min_tier and t <= max_tier:
			out.append(aid)
	return out

const PERSONALITIES: Array[Dictionary] = [
	{"id": "diligent", "label": "勤勉踏实", "fatigue_mult": 0.85, "mood_drift": 1.0, "romance_bias": 1.0, "desc": "劳作不易倦，心境稳固。"},
	{"id": "sword_hearted", "label": "剑心通明", "fatigue_mult": 1.0, "mood_drift": 0.5, "romance_bias": 0.75, "desc": "悟剑专精，少有杂念。"},
	{"id": "unruly", "label": "桀骜不驯", "fatigue_mult": 1.15, "mood_drift": -1.0, "romance_bias": 0.9, "desc": "不喜受拘，战意充沛。"},
	{"id": "affectionate", "label": "温柔重情", "fatigue_mult": 0.95, "mood_drift": 1.5, "romance_bias": 1.45, "desc": "极重家族情谊，易结道侣羁绊。"},
	{"id": "clever", "label": "机敏多智", "fatigue_mult": 0.9, "mood_drift": 0.8, "romance_bias": 1.15, "desc": "悟性灵巧，善学杂艺与商贸。"},
	{"id": "serene", "label": "淡泊清修", "fatigue_mult": 0.8, "mood_drift": 1.8, "romance_bias": 0.6, "desc": "道心澄澈，闭关打坐不易烦躁。"},
	{"id": "generous", "label": "豪爽义气", "fatigue_mult": 0.95, "mood_drift": 1.2, "romance_bias": 1.2, "desc": "急公好义，极易与同伴结为生死之交。"},
	{"id": "cautious", "label": "谨小慎微", "fatigue_mult": 0.9, "mood_drift": 0.4, "romance_bias": 0.85, "desc": "步步为营，探秘破境不易贪功冒进。"},
	{"id": "greedy", "label": "贪财重利", "fatigue_mult": 1.0, "mood_drift": -0.4, "romance_bias": 0.95, "desc": "见灵石银两则喜，极擅跑商计价。"},
	{"id": "reclusive", "label": "孤僻冷傲", "fatigue_mult": 0.85, "mood_drift": 0.2, "romance_bias": 0.45, "desc": "寡言少语、独来独往，擅独处静修。"},
	{"id": "humorous", "label": "诙谐豁达", "fatigue_mult": 0.9, "mood_drift": 2.0, "romance_bias": 1.25, "desc": "风趣开朗，身陷逆境亦少心魔缠身。"},
	{"id": "vengeful", "label": "睚眦必报", "fatigue_mult": 1.1, "mood_drift": -1.2, "romance_bias": 0.8, "desc": "记仇甚深，临阵杀伐戾气极重。"},
	{"id": "loyal_fool", "label": "忠厚赤诚", "fatigue_mult": 0.8, "mood_drift": 1.4, "romance_bias": 1.1, "desc": "认主死心塌地，绝少生叛离之心。"},
	{"id": "craft_obsessed", "label": "痴迷百工", "fatigue_mult": 0.82, "mood_drift": 0.9, "romance_bias": 0.7, "desc": "终日钻研丹器阵法，手艺纯熟。"},
	{"id": "wanderlust", "label": "志在四方", "fatigue_mult": 0.95, "mood_drift": 0.3, "romance_bias": 1.0, "desc": "向往九州游历与迷雾探荒，不惧远行。"},
	{"id": "ascetic", "label": "苦行自律", "fatigue_mult": 0.72, "mood_drift": 0.6, "romance_bias": 0.55, "desc": "能忍常人不能忍之苦，打熬筋骨事半功倍。"},
]

const ILLNESS_NAMES: Array[String] = [
	"风寒喘嗽", "瘴疠蚀气", "劳损内虚", "寒湿痹痛",
	"山岚毒瘴", "经脉逆滞", "寒毒入骨", "心火攻心",
	"湿热疟疾", "刀剑暗伤", "神识透支", "丹毒郁结",
]

const RANDOM_NAMES: Array[String] = [
	"石清玄", "林清源", "石昊然", "苏婉儿", "叶孤城", "墨九幽",
	"厉飞羽", "涂山青", "楚荒", "王腾霄", "顾长歌", "萧月寒",
]

const SURNAMES: Array[String] = [
	"石", "林", "苏", "叶", "陈", "陆", "顾", "萧", "楚", "许", "白", "韩",
	"沈", "裴", "慕", "谢", "温", "秦", "霍", "柳", "唐", "虞", "墨", "姜",
	"姬", "孟", "赵", "宋", "卫", "齐", "凌", "洛", "傅", "晏", "司徒", "独孤",
]
const GIVEN_NAMES_M: Array[String] = [
	"清玄", "柱", "安", "长歌", "子墨", "铁牛", "景行", "明远", "青阳", "承志", "修远", "苍",
	"尘", "无咎", "破军", "临渊", "云深", "扶摇", "惊蛰", "知白", "青山", "怀瑜", "逐风", "玄机",
]
const GIVEN_NAMES_F: Array[String] = [
	"清莲", "婉儿", "若水", "云舒", "月寒", "灵犀", "素心", "知微", "青筠", "芷兰", "烟萝", "曦",
	"晚晴", "惊鸿", "南枝", "听雪", "微凉", "凝霜", "浅月", "疏影", "青瓷", "初见", "落尘", "长宁",
]
