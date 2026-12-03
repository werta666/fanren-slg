extends RefCounted
## 盘古与十二祖巫秘传功法（42部，玄下~帝上 / grade_tier 6..17）

const GRADE_LABELS: Array[String] = [
	"凡下", "凡中", "凡上",
	"黄下", "黄中", "黄上",
	"玄下", "玄中", "玄上",
	"地下", "地中", "地上",
	"天下", "天中", "天上",
	"帝下", "帝中", "帝上",
]

const TIER_BOUNDS: Array[Dictionary] = [
	{"qi": [1.02, 1.05], "hp": [1.00, 1.02], "mp": [1.00, 1.03], "atk": [1.00, 1.02], "price": [60, 90]},
	{"qi": [1.06, 1.10], "hp": [1.02, 1.05], "mp": [1.03, 1.06], "atk": [1.02, 1.04], "price": [90, 130]},
	{"qi": [1.11, 1.15], "hp": [1.05, 1.08], "mp": [1.06, 1.10], "atk": [1.04, 1.07], "price": [130, 190]},
	{"qi": [1.16, 1.20], "hp": [1.08, 1.11], "mp": [1.10, 1.14], "atk": [1.07, 1.10], "price": [190, 260]},
	{"qi": [1.21, 1.26], "hp": [1.11, 1.14], "mp": [1.14, 1.18], "atk": [1.10, 1.13], "price": [260, 350]},
	{"qi": [1.27, 1.32], "hp": [1.14, 1.18], "mp": [1.18, 1.22], "atk": [1.13, 1.16], "price": [350, 480]},
	{"qi": [1.33, 1.38], "hp": [1.18, 1.22], "mp": [1.22, 1.27], "atk": [1.16, 1.19], "price": [480, 650]},
	{"qi": [1.39, 1.45], "hp": [1.22, 1.26], "mp": [1.27, 1.32], "atk": [1.19, 1.22], "price": [650, 880]},
	{"qi": [1.46, 1.52], "hp": [1.26, 1.30], "mp": [1.32, 1.37], "atk": [1.22, 1.26], "price": [880, 1150]},
	{"qi": [1.53, 1.59], "hp": [1.30, 1.34], "mp": [1.37, 1.42], "atk": [1.26, 1.30], "price": [1150, 1500]},
	{"qi": [1.60, 1.67], "hp": [1.34, 1.38], "mp": [1.42, 1.48], "atk": [1.30, 1.34], "price": [1500, 2000]},
	{"qi": [1.68, 1.75], "hp": [1.38, 1.42], "mp": [1.48, 1.54], "atk": [1.34, 1.38], "price": [2000, 2600]},
	{"qi": [1.76, 1.83], "hp": [1.42, 1.46], "mp": [1.54, 1.60], "atk": [1.38, 1.42], "price": [2600, 3400]},
	{"qi": [1.84, 1.90], "hp": [1.46, 1.50], "mp": [1.60, 1.65], "atk": [1.42, 1.45], "price": [3400, 4400]},
	{"qi": [1.91, 1.97], "hp": [1.50, 1.54], "mp": [1.65, 1.70], "atk": [1.45, 1.48], "price": [4400, 5800]},
	{"qi": [1.98, 2.04], "hp": [1.54, 1.58], "mp": [1.70, 1.74], "atk": [1.48, 1.51], "price": [5800, 7600]},
	{"qi": [2.05, 2.10], "hp": [1.58, 1.62], "mp": [1.74, 1.77], "atk": [1.51, 1.53], "price": [7600, 9800]},
	{"qi": [2.11, 2.15], "hp": [1.62, 1.65], "mp": [1.77, 1.80], "atk": [1.53, 1.55], "price": [9800, 13000]},
]

const ENTRIES: Array[Array] = [
	# Pangu (6 manuals, grade_tier 8..17)
	["man_pangu_kai_tian_axe", "《盘古开天斧诀》", 17, "pangu", "pangu", "man_pangu_axe", "#fde047", 1.35, "ancient_cave", "grand", true, "炼体", "开天辟地第一斧意，一击劈开混沌清浊。"],
	["man_pangu_hundun_cosmos", "《盘古混沌演界经》", 16, "pangu", "pangu", "man_pangu_cosmos", "#f59e0b", 1.30, "ancient_cave", "grand", false, "阵道", "演混沌地水火风，重开小千世界。"],
	["man_pangu_zhen_shen_body", "《盘古真身不灭诀》", 15, "pangu", "pangu", "man_pangu_body", "#fbbf24", 1.28, "ancient_cave", "grand", true, "炼体", "凝万丈盘古法相真身，万法不侵。"],
	["man_pangu_zao_hua_sutra", "《盘古造化清浊录》", 13, "pangu", "pangu", "man_pangu_creation", "#38bdf8", 1.22, "ancient_cave", "core", false, "丹鼎", "清气上升为天，浊气下沉为地，调和造化本源。"],
	["man_pangu_san_qing_qi", "《一气化三清真解》", 11, "pangu", "pangu", "man_pangu_creation", "#a7f3d0", 1.15, "ancient_cave", "core", false, "阵道", "盘古元神三分遗法，灵气生生不息。"],
	["man_pangu_xuanyuan_bone", "《盘古遗脉锻骨章》", 8, "pangu", "pangu", "man_pangu_body", "#fcd34d", 1.08, "ancient_cave", "outer", true, "炼体", "感应太古盘古遗血，重塑先天筋骨。"],

	# 1. Dijiang (帝江 - 空间速度)
	["man_witch_dijiang_space", "《帝江裂空神翼经》", 17, "witch", "dijiang", "man_witch_dijiang", "#c084fc", 1.30, "ancient_cave", "grand", true, "炼体", "空间祖巫帝江本源，瞬息万里裂空而行。"],
	["man_witch_dijiang_void", "《帝江浑敦无相诀》", 12, "witch", "dijiang", "man_witch_dijiang", "#a855f7", 1.18, "ancient_cave", "core", false, "阵道", "无面无相浑敦道韵，避开一切锁定。"],
	["man_witch_dijiang_step", "《帝江缩地寸步术》", 7, "witch", "dijiang", "man_witch_dijiang", "#d8b4fe", 1.05, "ancient_cave", "outer", false, "阵道", "借空间褶皱挪移身形，进退自如。"],

	# 2. Jumang (句芒 - 春木生机)
	["man_witch_jumang_spring", "《句芒万木回春经》", 16, "witch", "jumang", "man_witch_jumang", "#22c55e", 1.28, "ancient_cave", "grand", false, "丹鼎", "木之祖巫句芒神通，枯木逢春、断肢重生。"],
	["man_witch_jumang_vine", "《句芒青帝镇世藤》", 11, "witch", "jumang", "man_witch_jumang", "#4ade80", 1.15, "ancient_cave", "core", false, "驭兽", "催生太古神藤囚笼，镇压诸敌。"],
	["man_witch_jumang_sprout", "《句芒乙木长青诀》", 6, "witch", "jumang", "man_witch_jumang", "#86efac", 1.05, "ancient_cave", "outer", false, "丹鼎", "引乙木灵气滋养经脉，寿元绵长。"],

	# 3. Zhurong (祝融 - 南方真火)
	["man_witch_zhurong_sun", "《祝融焚天圣火经》", 17, "witch", "zhurong", "man_witch_zhurong", "#ef4444", 1.32, "ancient_cave", "grand", true, "丹鼎", "火之祖巫祝融无上真火，焚灭诸天万界。"],
	["man_witch_zhurong_ember", "《祝融南明离火诀》", 12, "witch", "zhurong", "man_witch_zhurong", "#f97316", 1.18, "ancient_cave", "core", false, "丹鼎", "凝南明离火炼魂淬器，火毒不侵。"],
	["man_witch_zhurong_spark", "《祝融赤焰锻体篇》", 7, "witch", "zhurong", "man_witch_zhurong", "#fb923c", 1.05, "ancient_cave", "outer", true, "炼体", "引地火淬炼肉身气血，拳带烈焰。"],

	# 4. Gonggong (共工 - 洪荒真水)
	["man_witch_gonggong_flood", "《共工怒触不周经》", 16, "witch", "gonggong", "man_witch_gonggong", "#0ea5e9", 1.28, "ancient_cave", "grand", true, "炼体", "水之祖巫共工撼山之怒，天河倾泻破万法。"],
	["man_witch_gonggong_tide", "《共工玄元重水诀》", 11, "witch", "gonggong", "man_witch_gonggong", "#38bdf8", 1.15, "ancient_cave", "core", false, "阵道", "一滴玄元重水重逾山岳，镇压灵脉。"],
	["man_witch_gonggong_wave", "《共工沧溟引潮功》", 6, "witch", "gonggong", "man_witch_gonggong", "#7dd3fc", 1.05, "ancient_cave", "outer", false, "阵道", "引四海潮汐吐纳，灵力连绵不绝。"],

	# 5. Xuanming (玄冥 - 极寒冰雪)
	["man_witch_xuanming_ice", "《玄冥太阴冰封典》", 15, "witch", "xuanming", "man_witch_xuanming", "#67e8f9", 1.25, "ancient_cave", "grand", false, "魂道", "雨雪祖巫玄冥极寒法则，万里冰封元神。"],
	["man_witch_xuanming_frost", "《玄冥九幽寒髓诀》", 10, "witch", "xuanming", "man_witch_xuanming", "#22d3ee", 1.12, "ancient_cave", "core", true, "炼体", "凝九幽寒冰入骨髓，百邪不侵。"],
	["man_witch_xuanming_mist", "《玄冥朔风凝霜功》", 6, "witch", "xuanming", "man_witch_xuanming", "#a5f3fc", 1.04, "ancient_cave", "outer", false, "魂道", "呼风唤雪，以寒雾护持道心。"],

	# 6. Qiangliang (强良 - 苍穹神雷)
	["man_witch_qiangliang_thunder", "《强良灭世紫霄经》", 16, "witch", "qiangliang", "man_witch_qiangliang", "#818cf8", 1.28, "ancient_cave", "grand", true, "炼体", "雷之祖巫强良口衔天雷，一吼万雷齐鸣。"],
	["man_witch_qiangliang_arc", "《强良九霄神雷诀》", 12, "witch", "qiangliang", "man_witch_qiangliang", "#a78bfa", 1.18, "ancient_cave", "core", false, "剑道", "化神雷为剑芒，破尽一切邪祟。"],
	["man_witch_qiangliang_spark", "《强良引雷淬脉篇》", 7, "witch", "qiangliang", "man_witch_qiangliang", "#c4b5fd", 1.05, "ancient_cave", "outer", true, "炼体", "引天雷洗练奇经八脉，出招迅若奔雷。"],

	# 7. Rushou (蓐收 - 西方庚金)
	["man_witch_rushou_metal", "《蓐收太白斩神典》", 15, "witch", "rushou", "man_witch_rushou", "#e2e8f0", 1.25, "ancient_cave", "grand", false, "剑道", "金之祖巫蓐收杀伐真意，庚金之气斩断因果。"],
	["man_witch_rushou_blade", "《蓐收白帝庚金诀》", 11, "witch", "rushou", "man_witch_rushou", "#cbd5e1", 1.15, "ancient_cave", "core", false, "剑道", "凝百炼庚金剑胎，无坚不摧。"],
	["man_witch_rushou_edge", "《蓐收锐金炼骨功》", 7, "witch", "rushou", "man_witch_rushou", "#94a3b8", 1.05, "ancient_cave", "outer", true, "炼体", "以金气锻骨，指掌可裂玄铁。"],

	# 8. Shebishi (奢比尸 - 毒瘟巫咒)
	["man_witch_shebishi_toxin", "《奢比尸万毒天经》", 14, "witch", "shebishi", "man_witch_shebishi", "#84cc16", 1.22, "ancient_cave", "core", false, "魂道", "天气祖巫奢比尸巫毒法则，一念瘟瘴蔽天。"],
	["man_witch_shebishi_curse", "《奢比尸玄蛊噬灵诀》", 10, "witch", "shebishi", "man_witch_shebishi", "#a3e635", 1.12, "ancient_cave", "core", false, "丹鼎", "炼化天地奇毒为灵元，百毒皆为补药。"],
	["man_witch_shebishi_venom", "《奢比尸碧瘴护身功》", 6, "witch", "shebishi", "man_witch_shebishi", "#bef264", 1.04, "ancient_cave", "outer", false, "丹鼎", "周身萦绕碧磷毒雾，近身者气血枯竭。"],

	# 9. Xizi (翕兹 - 掌电青蛇)
	["man_witch_xizi_lightning", "《翕兹双蛇噬电经》", 14, "witch", "xizi", "man_witch_xizi", "#2dd4bf", 1.22, "ancient_cave", "core", false, "驭兽", "电之祖巫翕兹双蛇驭电，电光交织封锁八方。"],
	["man_witch_xizi_coil", "《翕兹青雷缠星诀》", 10, "witch", "xizi", "man_witch_xizi", "#5eead4", 1.12, "ancient_cave", "core", false, "剑道", "电蛇化剑阵游走，攻防连绵不断。"],
	["man_witch_xizi_bolt", "《翕兹逐电身法》", 6, "witch", "xizi", "man_witch_xizi", "#99f6e4", 1.04, "ancient_cave", "outer", true, "炼体", "以电弧刺激肉身潜能，身形化电。"],

	# 10. Tianwu (天吴 - 八首飓风)
	["man_witch_tianwu_gale", "《天吴八风灭世经》", 15, "witch", "tianwu", "man_witch_tianwu", "#34d399", 1.25, "ancient_cave", "grand", false, "阵道", "风之祖巫天吴八首啸天，九天罡风撕裂乾坤。"],
	["man_witch_tianwu_cyclone", "《天吴青冥风涡诀》", 11, "witch", "tianwu", "man_witch_tianwu", "#6ee7b7", 1.15, "ancient_cave", "core", false, "剑道", "罡风聚刃，百丈之外割裂金石。"],
	["man_witch_tianwu_breeze", "《天吴御风逍遥篇》", 7, "witch", "tianwu", "man_witch_tianwu", "#a7f3d0", 1.05, "ancient_cave", "outer", false, "阵道", "乘八方来风，身轻如羽。"],

	# 11. Zhujiuyin (烛九阴 - 昼夜时空)
	["man_witch_zhujiuyin_time", "《烛九阴睁眼昼夜经》", 17, "witch", "zhujiuyin", "man_witch_zhujiuyin", "#f43f5e", 1.35, "ancient_cave", "grand", false, "魂道", "时间祖巫烛九阴睁眼为昼、闭眼为夜，逆转岁月长河。"],
	["man_witch_zhujiuyin_gaze", "《烛九阴赤龙定渊诀》", 13, "witch", "zhujiuyin", "man_witch_zhujiuyin", "#fb7185", 1.20, "ancient_cave", "core", false, "魂道", "龙瞳凝视冻结时空一瞬，克敌先机。"],
	["man_witch_zhujiuyin_breath", "《烛九阴岁星吐纳术》", 8, "witch", "zhujiuyin", "man_witch_zhujiuyin", "#fda4af", 1.08, "ancient_cave", "outer", false, "阵道", "一呼为冬一吸为夏，调息加速十倍。"],

	# 12. Houtu (后土 - 厚土轮回)
	["man_witch_houtu_reincarnate", "《后土六道承天经》", 17, "witch", "houtu", "man_witch_houtu", "#d97706", 1.35, "ancient_cave", "grand", true, "魂道", "土之祖巫后土化轮回大慈悲，承载万灵因果。"],
	["man_witch_houtu_earth", "《后土九幽镇狱诀》", 13, "witch", "houtu", "man_witch_houtu", "#f59e0b", 1.20, "ancient_cave", "core", true, "炼体", "引大地坤元重力镇压九幽，不动如山。"],
	["man_witch_houtu_jade", "《后土戊土生灵功》", 8, "witch", "houtu", "man_witch_houtu", "#fbbf24", 1.08, "ancient_cave", "outer", false, "丹鼎", "厚土载物生生不息，大幅增强体魄与灵源。"],
]

static var _cached_manuals: Dictionary = {}

static func _clamp_val(val: float, lo: float, hi: float) -> float:
	return snappedf(clampf(val, lo, hi), 0.01)

static func _build_entry(row: Array, idx: int) -> Dictionary:
	var mid := String(row[0])
	var tier := clampi(int(row[2]), 0, 17)
	var b: Dictionary = TIER_BOUNDS[tier]
	var t_qi: Array = b["qi"]
	var t_hp: Array = b["hp"]
	var t_mp: Array = b["mp"]
	var t_atk: Array = b["atk"]
	var t_price: Array = b["price"]
	var frac := float((idx * 37 + tier * 13) % 100) / 99.0
	var qi_m := _clamp_val(lerpf(float(t_qi[0]), float(t_qi[1]), frac), 0.5, 2.15)
	var hp_m := _clamp_val(lerpf(float(t_hp[0]), float(t_hp[1]), frac), 1.0, 1.65)
	var mp_m := _clamp_val(lerpf(float(t_mp[0]), float(t_mp[1]), frac), 1.0, 1.80)
	var atk_m := _clamp_val(lerpf(float(t_atk[0]), float(t_atk[1]), frac), 1.0, 1.55)
	var price_ss := int(lerpf(float(t_price[0]), float(t_price[1]), frac))
	return {
		"id": mid,
		"name": String(row[1]),
		"grade": GRADE_LABELS[tier],
		"grade_tier": tier,
		"grade_rank": int(tier / 3),
		"school": String(row[3]),
		"witch_id": String(row[4]),
		"vfx_id": String(row[5]),
		"vfx_tint": String(row[6]),
		"vfx_scale": float(row[7]),
		"source_type": String(row[8]),
		"sect_id": "",
		"unlock_rank": String(row[9]),
		"is_body_temper": bool(row[10]),
		"dao": String(row[11]),
		"desc": String(row[12]),
		"qi_mult": qi_m,
		"hp_mult": hp_m,
		"mp_mult": mp_m,
		"atk_mult": atk_m,
		"price": {"spirit_stone": price_ss},
	}

static func get_manuals() -> Dictionary:
	if not _cached_manuals.is_empty():
		return _cached_manuals
	var out: Dictionary = {}
	for i in range(ENTRIES.size()):
		var d := _build_entry(ENTRIES[i], i)
		out[d["id"]] = d
	_cached_manuals = out
	return _cached_manuals
