extends RefCounted
## Pangu & 12 Ancestral Witches Body-Tempering System (炼体流):
## - High floor, slightly lower ceiling than supreme Dao Emperors, immune to Qi drought ("一力破万法").
## - T1~T3 advance purely by spending Silver & tempering progress.
## - T4~T5 require high tempering progress + Pangu body relics or Ancestral Witch bloodline/heritage.
## - Supports multi-school co-cultivation (共修/同修) across the 12 Ancestral Witches.

const PANGU_RELIC_KEYS: Array[String] = ["pangu_bone", "pangu_blood", "pangu_marrow"]

const BODY_TIERS: Array[Dictionary] = [
	{
		"tier": 0, "name": "凡俗肉身", "short": "T0 凡胎",
		"req_progress": 0.0, "silver_cost": 0, "spirit_cost": 0, "requires_relic": false, "requires_core": false,
		"flat_power": 0.0, "def_bonus": 0.0, "lifespan_bonus": 0,
		"desc": "未经盘古炼体法锤炼的凡胎肉身，须先寻得盘古/祖巫传承方可起步。",
	},
	{
		"tier": 1, "name": "锻皮淬骨", "short": "T1 锻骨",
		"req_progress": 40.0, "silver_cost": 80, "spirit_cost": 20, "requires_relic": false, "requires_core": false,
		"flat_power": 180.0, "def_bonus": 0.12, "lifespan_bonus": 15,
		"desc": "以银两灵石药浴锤炼皮膜筋骨，凡人亦可力扛猛虎、下限极稳。",
	},
	{
		"tier": 2, "name": "铜筋铁髓", "short": "T2 铁髓",
		"req_progress": 100.0, "silver_cost": 240, "spirit_cost": 60, "requires_relic": false, "requires_core": false,
		"flat_power": 620.0, "def_bonus": 0.25, "lifespan_bonus": 40,
		"desc": "银两灵石堆出铜筋铁髓，刀剑难伤，战力稳压寻常炼气筑基。",
	},
	{
		"tier": 3, "name": "洗血换髓", "short": "T3 洗髓",
		"req_progress": 180.0, "silver_cost": 650, "spirit_cost": 150, "requires_relic": false, "requires_core": false,
		"flat_power": 2200.0, "def_bonus": 0.42, "lifespan_bonus": 120,
		"desc": "气血如汞、百毒不侵；T1~T3 皆可消耗银两与灵石破境。",
	},
	{
		"tier": 4, "name": "祖巫真身", "short": "T4 祖巫",
		"req_progress": 320.0, "silver_cost": 1800, "spirit_cost": 400, "requires_relic": true, "requires_core": false,
		"flat_power": 11500.0, "def_bonus": 0.65, "lifespan_bonus": 450,
		"desc": "须寻得盘古遗留物或祖巫血脉/传承方可叩开！气血化形，硬撼元婴大能。",
	},
	{
		"tier": 5, "name": "血肉飞升 · 肉体成圣", "short": "T5 成圣",
		"req_progress": 600.0, "silver_cost": 4800, "spirit_cost": 1200, "requires_relic": true, "requires_core": true,
		"flat_power": 68000.0, "def_bonus": 1.00, "lifespan_bonus": 1800,
		"desc": "一力破万法！无视灵气枯竭与外道克制，肉身成圣镇压一方（略逊于绝巅天仙大帝）。",
	},
]

const ANCESTRAL_WITCH_SCHOOLS: Dictionary = {
	"dijiang": {"id": "dijiang", "name": "帝江·空间极速脉", "short": "帝江", "power_mult": 1.10, "speed_bonus": 0.25, "desc": "四翼空间祖巫遗法，身法如电、先手突袭。"},
	"jumang": {"id": "jumang", "name": "句芒·枯荣生机脉", "short": "句芒", "power_mult": 1.06, "regen_bonus": 0.25, "desc": "东方木之祖巫遗法，气血绵长、愈伤极快。"},
	"zhurong": {"id": "zhurong", "name": "祝融·南明焚躯脉", "short": "祝融", "power_mult": 1.14, "atk_bonus": 0.18, "desc": "火之祖巫遗法，熔岩炼骨、爆发极烈。"},
	"gonggong": {"id": "gonggong", "name": "共工·玄冥重水脉", "short": "共工", "power_mult": 1.08, "def_bonus": 0.18, "desc": "水之祖巫遗法，重水护体、稳如磐石。"},
	"xuanming": {"id": "xuanming", "name": "玄冥·冰骨霜甲脉", "short": "玄冥", "power_mult": 1.09, "def_bonus": 0.20, "desc": "雨雪玄冥遗法，寒冰凝骨、抗暴极强。"},
	"qiangliang": {"id": "qiangliang", "name": "强良·九霄雷体脉", "short": "强良", "power_mult": 1.15, "atk_bonus": 0.20, "desc": "雷之祖巫遗法，以天雷淬体、破邪斩妖。"},
	"rushou": {"id": "rushou", "name": "蓐收·庚金煞躯脉", "short": "蓐收", "power_mult": 1.12, "atk_bonus": 0.16, "desc": "金之祖巫遗法，肉身化兵、无坚不摧。"},
	"shebishi": {"id": "shebishi", "name": "奢比尸·百毒不侵脉", "short": "奢比尸", "power_mult": 1.07, "resist_bonus": 0.30, "desc": "天气毒瘴祖巫遗法，百毒不侵、免疫反噬。"},
	"xizi": {"id": "xizi", "name": "翕兹·电芒战魂脉", "short": "翕兹", "power_mult": 1.11, "atk_bonus": 0.14, "desc": "电之祖巫遗法，气血狂飙、越战越勇。"},
	"tianwu": {"id": "tianwu", "name": "天吴·八风御空脉", "short": "天吴", "power_mult": 1.08, "speed_bonus": 0.20, "desc": "风之祖巫遗法，肉身御风、灵动无双。"},
	"zhujiuyin": {"id": "zhujiuyin", "name": "烛九阴·时序长生脉", "short": "烛九阴", "power_mult": 1.12, "lifespan_mult": 1.35, "desc": "时间祖巫遗法，延寿长生、吐纳淬炼双倍回气。"},
	"houtu": {"id": "houtu", "name": "后土·厚土不灭脉", "short": "后土", "power_mult": 1.16, "def_bonus": 0.28, "desc": "大地皇天后土遗法，脚踏大地则气血不竭、肉身不灭！"},
}

const ORDERED_SCHOOL_IDS: Array[String] = [
	"houtu", "qiangliang", "zhurong", "zhujiuyin", "gonggong", "dijiang",
	"jumang", "xuanming", "rushou", "shebishi", "xizi", "tianwu",
]

static func get_tier_cfg(tier: int) -> Dictionary:
	var idx := clampi(tier, 0, BODY_TIERS.size() - 1)
	return BODY_TIERS[idx]

static func get_school_cfg(school_id: String) -> Dictionary:
	return ANCESTRAL_WITCH_SCHOOLS.get(school_id, ANCESTRAL_WITCH_SCHOOLS["houtu"])

static func get_co_cultivate_mult(res: Dictionary) -> float:
	var main_s := String(res.get("body_school", "houtu"))
	var co_list: Array = res.get("body_co_schools", [])
	var unique_count := 1 if not main_s.is_empty() else 0
	for s in co_list:
		if String(s) != main_s:
			unique_count += 1
	# Co-cultivating multiple Ancestral Witch paths grants up to +44% resonance
	return 1.0 + minf(0.44, float(maxi(0, unique_count - 1)) * 0.08)

static func get_body_power_bonus(res: Dictionary) -> Dictionary:
	var tier := clampi(int(res.get("body_tier", 0)), 0, 5)
	if tier <= 0:
		return {"flat_power": 0, "def_bonus": 0.0, "co_mult": 1.0, "tier_name": "凡俗肉身"}
	var tcfg := get_tier_cfg(tier)
	var scfg := get_school_cfg(String(res.get("body_school", "houtu")))
	var co_mult := get_co_cultivate_mult(res)
	var gengu_m := 0.85 + float(res.get("gengu", 50)) / 200.0
	var flat_p := int(round(float(tcfg.get("flat_power", 0.0)) * float(scfg.get("power_mult", 1.0)) * co_mult * gengu_m))
	return {
		"flat_power": flat_p,
		"def_bonus": float(tcfg.get("def_bonus", 0.0)) + float(scfg.get("def_bonus", 0.0)),
		"co_mult": co_mult,
		"tier_name": String(tcfg.get("name", "")),
	}

static func check_next_tier_requirements(res: Dictionary, resources: Dictionary) -> Dictionary:
	var cur_tier := clampi(int(res.get("body_tier", 0)), 0, 5)
	if cur_tier >= 5:
		return {"ok": false, "maxed": true, "reasons": ["已达血肉飞升·肉体成圣极境"]}
	var nxt := get_tier_cfg(cur_tier + 1)
	var prog := float(res.get("body_progress", 0.0))
	var req_prog := float(nxt.get("req_progress", 40.0))
	var silver_need := int(nxt.get("silver_cost", 80))
	var spirit_need := int(nxt.get("spirit_cost", 20))
	var reasons: Array[String] = []
	if prog < req_prog:
		reasons.append("淬体进度需 %.0f/%.0f" % [prog, req_prog])
	if float(resources.get("silver", 0.0)) < float(silver_need):
		reasons.append("银两需 %d" % silver_need)
	if float(resources.get("spirit_stone", 0.0)) < float(spirit_need):
		reasons.append("灵石需 %d" % spirit_need)

	var relic_used := ""
	if bool(nxt.get("requires_relic", false)):
		var b_purity := float(res.get("bloodline_purity", 0.1))
		var b_type := String(res.get("bloodline_type", "human"))
		var manual := String(res.get("manual", ""))
		var has_witch_heritage := (b_type == "witch" and b_purity >= 0.4) or (b_type in ["demon", "yao", "dragon"] and b_purity >= 0.5) or (manual in ["wan_shou_body", "hundred_beast_body", "god_nine_star"]) or (res.get("body_co_schools", []) as Array).size() >= 2
		var has_core_relic := int(resources.get("pangu_marrow", 0)) > 0 or int(resources.get("pangu_blood", 0)) > 0
		var has_any_relic := has_core_relic or int(resources.get("pangu_bone", 0)) > 0
		if bool(nxt.get("requires_core", false)):
			if not has_core_relic:
				reasons.append("T5 需盘古精血或盘古髓玉 x1")
			if not has_witch_heritage and b_purity < 0.7:
				reasons.append("T5 需 7 成以上血脉或至少 2 门祖巫同修/高阶炼体传承")
		else:
			if not has_any_relic and not has_witch_heritage:
				reasons.append("T4 需盘古遗骨/精血/髓玉 x1，或 ≥5成祖巫/古神血脉与传承")
		if int(resources.get("pangu_bone", 0)) > 0 and not bool(nxt.get("requires_core", false)):
			relic_used = "pangu_bone"
		elif int(resources.get("pangu_blood", 0)) > 0:
			relic_used = "pangu_blood"
		elif int(resources.get("pangu_marrow", 0)) > 0:
			relic_used = "pangu_marrow"

	return {
		"ok": reasons.is_empty(),
		"maxed": false,
		"next_tier": cur_tier + 1,
		"next_cfg": nxt,
		"silver_cost": silver_need,
		"spirit_cost": spirit_need,
		"req_progress": req_prog,
		"relic_used": relic_used,
		"reasons": reasons,
	}
