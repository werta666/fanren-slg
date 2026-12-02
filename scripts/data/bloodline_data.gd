extends RefCounted
## Bloodline purity (1~10 tenths: 血脉残留 -> 本源纯血), 6 racial bloodline talents,
## manual unlock gating, and mastery-cap enforcement shared by residents, beasts, and NPCs.

const TENTHS_TIERS: Array[Dictionary] = [
	{"tenths": 1, "name": "血脉残留", "bonus_pct": 1.0, "color_hex": "#8a929e"},
	{"tenths": 2, "name": "杂源血脉", "bonus_pct": 2.0, "color_hex": "#9ea6b2"},
	{"tenths": 3, "name": "杂源血脉", "bonus_pct": 3.0, "color_hex": "#a8b498"},
	{"tenths": 4, "name": "优质血脉", "bonus_pct": 6.0, "color_hex": "#6ec05f"},
	{"tenths": 5, "name": "纯净血脉", "bonus_pct": 12.0, "color_hex": "#3ea88e"},
	{"tenths": 6, "name": "纯净血脉", "bonus_pct": 22.0, "color_hex": "#5aa6e8"},
	{"tenths": 7, "name": "王族血脉", "bonus_pct": 38.0, "color_hex": "#9673e8"},
	{"tenths": 8, "name": "皇族血脉", "bonus_pct": 58.0, "color_hex": "#e06d3b"},
	{"tenths": 9, "name": "归宗血脉", "bonus_pct": 80.0, "color_hex": "#f0cc7a"},
	{"tenths": 10, "name": "本源纯血", "bonus_pct": 100.0, "color_hex": "#ffd866"},
]

const BLOODLINE_TYPES: Dictionary = {
	"dragon": {
		"id": "dragon",
		"name": "太古真龙脉",
		"short": "龙族",
		"talent": "太古龙化",
		"focus": "atk_def",
		"race_map": "yao",
		"color_hex": "#f0cc7a",
		"desc": "以攻击力与防御力为主：高纯度下龙鳞覆体、真龙破甲，10成本源纯血攻防 +100%！",
	},
	"human": {
		"id": "human",
		"name": "人皇道胎脉",
		"short": "人族",
		"talent": "万法通明",
		"focus": "qi_comprehension",
		"race_map": "human",
		"color_hex": "#5aa6e8",
		"desc": "以悟性与吐纳灵效为主：极擅研习顶级帝经与阵道突破，10成可达先天万法无暇！",
	},
	"yao": {
		"id": "yao",
		"name": "十凶太古脉",
		"short": "妖族",
		"talent": "十凶返祖",
		"focus": "burst_hp",
		"race_map": "yao",
		"color_hex": "#6ec05f",
		"desc": "以气血爆发与凶威为主：返祖十凶宝术，越阶杀伐与野性体魄大幅飙升！",
	},
	"demon": {
		"id": "demon",
		"name": "九星古神脉",
		"short": "古神",
		"talent": "古神星躯",
		"focus": "body_def",
		"race_map": "demon",
		"color_hex": "#e06d3b",
		"desc": "以肉身星躯与抗伤为主：无视灵气匮乏，肉身硬撼天劫与护山剑阵！",
	},
	"ghost": {
		"id": "ghost",
		"name": "九幽冥尊脉",
		"short": "魂族",
		"talent": "万魂冥域",
		"focus": "soul_curse",
		"race_map": "ghost",
		"color_hex": "#9673e8",
		"desc": "以神识抹杀与冥魂为主：展开幽冥魂域压制敌修心神，越战阴兵越盛！",
	},
	"phoenix": {
		"id": "phoenix",
		"name": "太古天凰脉",
		"short": "凰族",
		"talent": "真凰涅槃",
		"focus": "regen_flame",
		"race_map": "yao",
		"color_hex": "#ff7b61",
		"desc": "以真火涅槃与寿元为主：催动天凰神火炼丹破境，濒死蜕变延寿再战！",
	},
	"witch": {
		"id": "witch",
		"name": "十二祖巫脉",
		"short": "祖巫",
		"talent": "祖巫真身",
		"focus": "body_def",
		"race_map": "demon",
		"color_hex": "#c96f3b",
		"desc": "承袭盘古精血与十二祖巫神通：纯度越高越契合盘古炼体流，10成本源纯血肉身成圣、一力破万法！",
	},
}

const ORDERED_BLOODLINE_TYPES: Array[String] = [
	"dragon", "witch", "human", "yao", "demon", "ghost", "phoenix"
]

static func get_bloodline_tenths(purity: float) -> int:
	if purity >= 0.95:
		return 10
	return clampi(int(round(clampf(purity, 0.05, 1.0) * 10.0)), 1, 10)

static func get_tier_info(purity: float) -> Dictionary:
	var t := get_bloodline_tenths(purity)
	return TENTHS_TIERS[clampi(t - 1, 0, TENTHS_TIERS.size() - 1)]

static func resolve_bloodline_type(entity: Dictionary) -> String:
	var explicit := String(entity.get("bloodline_type", ""))
	if BLOODLINE_TYPES.has(explicit):
		return explicit
	var body := String(entity.get("physique", entity.get("body", "mortal_body")))
	match body:
		"ten_fiend":
			return "dragon"
		"flame_affinity":
			return "phoenix"
		"god_star", "ancient_sacred":
			return "demon"
		"yin_curse":
			return "ghost"
		"dao_embryo":
			return "human"
	var race := String(entity.get("race", "human"))
	if BLOODLINE_TYPES.has(race):
		return race
	return "human"

static func get_bloodline_stats(entity: Dictionary) -> Dictionary:
	var btype := resolve_bloodline_type(entity)
	var bcfg: Dictionary = BLOODLINE_TYPES.get(btype, BLOODLINE_TYPES["human"])
	var purity := clampf(float(entity.get("bloodline_purity", 0.1)), 0.05, 1.0)
	var tier := get_tier_info(purity)
	var tenths := int(tier.get("tenths", 1))
	var bonus_pct := float(tier.get("bonus_pct", 1.0))

	var atk_mult := 1.0
	var def_mult := 1.0
	var qi_mult := 1.0
	var break_bonus := 0.0
	match String(bcfg.get("focus", "qi_comprehension")):
		"atk_def":
			atk_mult = 1.0 + bonus_pct / 100.0
			def_mult = 1.0 + bonus_pct / 100.0
			qi_mult = 1.0 + bonus_pct / 240.0
			break_bonus = bonus_pct * 0.06
		"qi_comprehension":
			atk_mult = 1.0 + bonus_pct / 160.0
			def_mult = 1.0 + bonus_pct / 180.0
			qi_mult = 1.0 + bonus_pct / 100.0
			break_bonus = bonus_pct * 0.12
		"burst_hp":
			atk_mult = 1.0 + bonus_pct / 100.0
			def_mult = 1.0 + bonus_pct / 145.0
			qi_mult = 1.0 + bonus_pct / 160.0
			break_bonus = bonus_pct * 0.07
		"body_def":
			atk_mult = 1.0 + bonus_pct / 115.0
			def_mult = 1.0 + bonus_pct / 100.0
			qi_mult = 1.0 + bonus_pct / 180.0
			break_bonus = bonus_pct * 0.08
		"soul_curse":
			atk_mult = 1.0 + bonus_pct / 105.0
			def_mult = 1.0 + bonus_pct / 150.0
			qi_mult = 1.0 + bonus_pct / 140.0
			break_bonus = bonus_pct * 0.08
		"regen_flame":
			atk_mult = 1.0 + bonus_pct / 120.0
			def_mult = 1.0 + bonus_pct / 125.0
			qi_mult = 1.0 + bonus_pct / 110.0
			break_bonus = bonus_pct * 0.10

	var max_grade := 1
	if tenths >= 9:
		max_grade = 5
	elif tenths >= 7:
		max_grade = 4
	elif tenths >= 5:
		max_grade = 3
	elif tenths >= 2:
		max_grade = 2

	return {
		"bloodline_type": btype,
		"type_name": String(bcfg.get("name", "玄门血脉")),
		"short": String(bcfg.get("short", "人族")),
		"talent_name": String(bcfg.get("talent", "万法通明")),
		"focus": String(bcfg.get("focus", "qi_comprehension")),
		"desc": String(bcfg.get("desc", "")),
		"purity": purity,
		"purity_pct": int(round(purity * 100.0)),
		"tenths": tenths,
		"tier_name": String(tier.get("name", "血脉残留")),
		"bonus_pct": bonus_pct,
		"atk_mult": snappedf(atk_mult, 0.01),
		"def_mult": snappedf(def_mult, 0.01),
		"qi_mult": snappedf(qi_mult, 0.01),
		"break_bonus": snappedf(break_bonus, 0.1),
		"max_grade_rank": max_grade,
		"color_hex": String(tier.get("color_hex", bcfg.get("color_hex", "#5aa6e8"))),
		"badge_text": "%s · %d成%s (+%.0f%%)" % [
			String(bcfg.get("short", "人族")), tenths, String(tier.get("name", "血脉残留")), bonus_pct
		],
	}

static func get_manual_mastery_cap(entity: Dictionary, manual_cfg: Dictionary, extra_cap_bonus: float = 0.0) -> float:
	if manual_cfg.is_empty():
		return 100.0
	var min_t := int(manual_cfg.get("min_blood_tenths", 0))
	var gated := bool(manual_cfg.get("bloodline_gated", min_t > 0))
	if not gated:
		return 100.0
	var bstats := get_bloodline_stats(entity)
	var tenths := int(bstats.get("tenths", 1))
	if tenths >= 10:
		return 100.0
	return clampf(40.0 + float(tenths) * 6.0 + extra_cap_bonus, 40.0, 100.0)

static func can_learn_manual(entity: Dictionary, manual_cfg: Dictionary) -> Dictionary:
	if manual_cfg.is_empty():
		return {"ok": true, "reason": ""}
	var bstats := get_bloodline_stats(entity)
	var tenths := int(bstats.get("tenths", 1))
	var btype := String(bstats.get("bloodline_type", "human"))
	var min_t := int(manual_cfg.get("min_blood_tenths", 0))
	var req_types: Array = manual_cfg.get("bloodline_req", [])
	if not req_types.is_empty():
		var race_s := String(entity.get("race", "human"))
		var matched := req_types.has(btype) or req_types.has(race_s)
		if not matched:
			var req_labels: Array[String] = []
			for rt in req_types:
				req_labels.append(String(BLOODLINE_TYPES.get(String(rt), {}).get("short", String(rt))))
			return {
				"ok": false,
				"reason": "需【%s】血脉（当前为【%s】），可用血脉转换卡/洗礼池重塑血脉" % [" / ".join(req_labels), String(bstats.type_name)],
			}
	if min_t > 0 and tenths < min_t:
		var req_tier := String(TENTHS_TIERS[clampi(min_t - 1, 0, TENTHS_TIERS.size() - 1)].name)
		return {
			"ok": false,
			"reason": "血脉浓度不足：需达 %d成【%s】以上（当前 %d成·%s）" % [min_t, req_tier, tenths, String(bstats.tier_name)],
		}
	return {"ok": true, "reason": ""}
