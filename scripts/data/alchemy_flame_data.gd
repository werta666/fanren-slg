extends RefCounted
## Beast tiers, alchemy recipes (including Flame-Pattern supreme pills),
## demon-core body tempering, and Heavenly Flames ranking.

const BEAST_TIERS: Dictionary = {
	1: {
		"tier": 1, "id": "beast_wolf", "name": "一阶·血牙山狼", "sprite": "unit_beast_wolf",
		"power": 110, "min_era": 0,
		"drops": {"grain": 18, "beast_blood": 2, "demon_core_1": 1},
		"desc": "出没荒野林间的妖化山狼，蕴含微薄妖血与一阶妖丹。",
	},
	2: {
		"tier": 2, "id": "beast_ape", "name": "二阶·铁背妖猿", "sprite": "unit_yao_beast",
		"power": 420, "min_era": 2,
		"drops": {"grain": 30, "beast_blood": 4, "demon_core_2": 1},
		"desc": "盘踞灵脉的二阶妖兽，妖丹可用于筑基境炼丹与淬体。",
	},
	3: {
		"tier": 3, "id": "beast_king", "name": "三阶·赤角妖王", "sprite": "unit_beast_king",
		"power": 1350, "min_era": 3,
		"drops": {"grain": 55, "beast_blood": 8, "demon_core_3": 1, "spirit_stone": 45},
		"desc": "统御山外妖巢的妖王，三阶妖丹乃结金丹与高阶淬体至宝。",
	},
}

const ALCHEMY_RECIPES: Dictionary = {
	"pill_huiyuan": {
		"id": "pill_huiyuan", "name": "回元丹", "tier": 1, "min_era": 1,
		"target_realm": "", "output_key": "pill", "output_qty": 3,
		"break_bonus": 6.0,
		"cost": {"herb": 10, "spirit_stone": 8},
		"desc": "外门战阵疗伤与修补道基伤势的常备丹药。",
	},
	"pill_juqi": {
		"id": "pill_juqi", "name": "聚气丹", "tier": 1, "min_era": 1,
		"target_realm": "lianqi", "output_key": "pill_juqi", "output_qty": 2,
		"break_bonus": 14.0,
		"cost": {"herb": 12, "demon_core_1": 1, "spirit_stone": 12},
		"desc": "辅助引气/炼气期修士吐纳与冲击小阶瓶颈（突破 +14%）。",
	},
	"pill_zhuji": {
		"id": "pill_zhuji", "name": "筑基丹", "tier": 2, "min_era": 2,
		"target_realm": "zhuji", "output_key": "pill_zhuji", "output_qty": 1,
		"break_bonus": 22.0,
		"cost": {"herb": 25, "demon_core_1": 2, "spirit_stone": 45},
		"desc": "炼气九层突破筑基境的必需圣药（突破 +22%）。",
	},
	"pill_jiejin": {
		"id": "pill_jiejin", "name": "结金丹", "tier": 3, "min_era": 3,
		"target_realm": "jindan", "output_key": "pill_jiejin", "output_qty": 1,
		"break_bonus": 24.0,
		"cost": {"herb": 40, "demon_core_2": 2, "spirit_stone": 110},
		"desc": "辅助筑基圆满凝练金丹（突破 +24%）。",
	},
	"pill_huaying": {
		"id": "pill_huaying", "name": "化婴丹", "tier": 4, "min_era": 3,
		"target_realm": "yuanying", "output_key": "pill_huaying", "output_qty": 1,
		"break_bonus": 25.0,
		"cost": {"herb": 60, "demon_core_3": 1, "spirit_stone": 220},
		"desc": "辅助金丹碎丹成婴，护住元神不散（突破 +25%）。",
	},
	"pill_xisui": {
		"id": "pill_xisui", "name": "淬体洗髓丹", "tier": 2, "min_era": 2,
		"target_realm": "", "output_key": "pill_xisui", "output_qty": 1,
		"break_bonus": 10.0,
		"cost": {"herb": 20, "beast_blood": 3, "spirit_stone": 40},
		"desc": "以妖兽精血炼制，服用直接洗练根骨 +4、寿元微增。",
	},
	"pill_dujie": {
		"id": "pill_dujie", "name": "九转渡劫丹", "tier": 5, "min_era": 4,
		"target_realm": "dujie", "output_key": "pill_dujie", "output_qty": 1,
		"break_bonus": 28.0,
		"cost": {"herb": 100, "demon_core_3": 3, "spirit_stone": 500},
		"desc": "护佑大乘/渡劫大能抗过天劫，直叩仙界之门（突破 +28%）。",
	},
}

const ORDERED_RECIPE_IDS: Array[String] = [
	"pill_huiyuan", "pill_juqi", "pill_zhuji", "pill_jiejin", "pill_huaying", "pill_xisui", "pill_dujie",
]

const HEAVENLY_FLAMES: Dictionary = {
	"flame_wolf_ember": {
		"id": "flame_wolf_ember", "name": "赤狼兽火", "tier": "beast", "tier_label": "兽火",
		"min_era": 1, "min_realm_order": 1,
		"qi_bonus_pct": 12.0, "alchemy_bonus_pct": 15.0, "breakthrough_bonus_pct": 4.0,
		"power_mult": 1.10, "fire_poison_risk": 0.10,
		"desc": "从赤狼体内提取的狂暴兽火，初涉炼丹与控火之道可用。",
	},
	"flame_crimson_python": {
		"id": "flame_crimson_python", "name": "炎蟒毒火", "tier": "beast", "tier_label": "兽火",
		"min_era": 2, "min_realm_order": 2,
		"qi_bonus_pct": 18.0, "alchemy_bonus_pct": 22.0, "breakthrough_bonus_pct": 6.0,
		"power_mult": 1.15, "fire_poison_risk": 0.18,
		"desc": "炙热霸道的二阶兽火，极大增强丹药成丹率与攻击附火。",
	},
	"flame_qinglian": {
		"id": "flame_qinglian", "name": "青莲地心火", "tier": "earth", "tier_label": "地阶异火",
		"min_era": 3, "min_realm_order": 3,
		"qi_bonus_pct": 32.0, "alchemy_bonus_pct": 40.0, "breakthrough_bonus_pct": 10.0,
		"power_mult": 1.32, "fire_poison_risk": 0.25,
		"desc": "生于大地深处晶脉之中，炼丹易出丹纹极品丹，吐纳速度大涨。",
	},
	"flame_yunluo": {
		"id": "flame_yunluo", "name": "陨落心炎", "tier": "earth", "tier_label": "地阶异火",
		"min_era": 3, "min_realm_order": 4,
		"qi_bonus_pct": 45.0, "alchemy_bonus_pct": 35.0, "breakthrough_bonus_pct": 12.0,
		"power_mult": 1.38, "fire_poison_risk": 0.30,
		"desc": "无形心火自动淬炼经脉斗气，号称修炼作弊器！",
	},
	"flame_jinglian": {
		"id": "flame_jinglian", "name": "净莲妖火", "tier": "heaven", "tier_label": "天阶异火",
		"min_era": 4, "min_realm_order": 5,
		"qi_bonus_pct": 65.0, "alchemy_bonus_pct": 55.0, "breakthrough_bonus_pct": 16.0,
		"power_mult": 1.55, "fire_poison_risk": 0.38,
		"desc": "净化万物的天地奇火，吞噬需极高心境与根骨护脉。",
	},
	"flame_xuwu": {
		"id": "flame_xuwu", "name": "虚无吞炎", "tier": "heaven", "tier_label": "天阶异火",
		"min_era": 4, "min_realm_order": 6,
		"qi_bonus_pct": 85.0, "alchemy_bonus_pct": 65.0, "breakthrough_bonus_pct": 20.0,
		"power_mult": 1.75, "fire_poison_risk": 0.45,
		"desc": "吞天噬地的太古至高异火，护道威力惊天动地。",
	},
}

const ORDERED_FLAME_IDS: Array[String] = [
	"flame_wolf_ember", "flame_crimson_python", "flame_qinglian", "flame_yunluo", "flame_jinglian", "flame_xuwu",
]
