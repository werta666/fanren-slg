extends RefCounted
class_name MortalMilitaryData
## Mortal Town exclusive technologies and heavy military troop progression (凡俗重镇专属科技与重装兵种).

const MORTAL_TECHS: Dictionary = {
	"tech_mortal_guild": {
		"id": "tech_mortal_guild",
		"name": "九州行会商律",
		"min_era": 0,
		"cost": {"silver": 60, "wood": 30},
		"desc": "建立凡俗商会规章，解锁九州总镖局与漕运大码头，大幅抬升商税银粮收益。",
		"unlock_buildings": ["mortal_escort_agency", "mortal_river_dock"],
	},
	"tech_heavy_armor": {
		"id": "tech_heavy_armor",
		"name": "百锻玄铁重甲术",
		"min_era": 1,
		"cost": {"silver": 120, "iron": 40, "coal": 20},
		"desc": "掌握叠锻重甲铸造法，解锁玄铁重甲坊与【刀盾重甲兵】全防战阵。",
		"unlock_buildings": ["mortal_armory"],
		"unlock_troop": "shield_guard",
	},
	"tech_blackpowder": {
		"id": "tech_blackpowder",
		"name": "黑火药霹雳配方",
		"min_era": 1,
		"cost": {"silver": 140, "coal": 45, "herb": 20},
		"desc": "硫硝炭配制轰天霹雳弹，解锁神机火药局与【霹雳火器手】群伤营。",
		"unlock_buildings": ["mortal_gunpowder_mill"],
		"unlock_troop": "thunder_grenadier",
	},
	"tech_siege_engines": {
		"id": "tech_siege_engines",
		"name": "墨家攻城机关术",
		"min_era": 2,
		"cost": {"silver": 220, "iron": 60, "wood": 70},
		"desc": "研制神臂连弩与墨家破城车，解锁鲁班机关营、【神臂强弩手】与【破城机关车】。",
		"unlock_buildings": ["mortal_mechanism_hall"],
		"unlock_troop": "siege_ram_crew",
	},
	"tech_grand_charter": {
		"id": "tech_grand_charter",
		"name": "天子特许市舶司",
		"min_era": 2,
		"cost": {"silver": 360, "stone": 90, "iron": 60},
		"desc": "敕建凡俗巨镇终极枢纽【天下市舶司】，凡俗重装军阵战力 +35%，商路暴涨！",
		"unlock_buildings": ["mortal_customs_hall"],
	},
}

const ORDERED_MORTAL_TECH_IDS: Array[String] = [
	"tech_mortal_guild", "tech_heavy_armor", "tech_blackpowder", "tech_siege_engines", "tech_grand_charter",
]

const MORTAL_TROOP_TYPES: Dictionary = {
	"none": {
		"id": "none",
		"name": "普通乡勇",
		"req_tech": "",
		"min_era": 0,
		"power_mult": 1.0,
		"wall_mult": 1.0,
		"hp_bonus": 0.0,
		"range_tiles": 1.4,
		"aoe": false,
		"cost": {},
		"desc": "未换装重甲火器的基础护村青壮。",
	},
	"shield_guard": {
		"id": "shield_guard",
		"name": "刀盾重甲兵",
		"req_tech": "tech_heavy_armor",
		"min_era": 1,
		"power_mult": 1.45,
		"wall_mult": 1.15,
		"hp_bonus": 160.0,
		"range_tiles": 1.6,
		"aoe": false,
		"cost": {"iron": 25, "silver": 35},
		"desc": "身披百炼玄铁扎甲与龟甲大盾，阵前扛伤血厚防高，不惧妖兽扑杀。",
	},
	"repeating_crossbowman": {
		"id": "repeating_crossbowman",
		"name": "神臂强弩手",
		"req_tech": "tech_mortal_guild",
		"min_era": 1,
		"power_mult": 1.50,
		"wall_mult": 1.25,
		"hp_bonus": 60.0,
		"range_tiles": 5.2,
		"aoe": false,
		"cost": {"wood": 25, "iron": 18, "silver": 30},
		"desc": "配发机巧神臂连弩，远程齐射穿透修士护体罡气。",
	},
	"thunder_grenadier": {
		"id": "thunder_grenadier",
		"name": "霹雳火器手",
		"req_tech": "tech_blackpowder",
		"min_era": 1,
		"power_mult": 1.70,
		"wall_mult": 1.75,
		"hp_bonus": 70.0,
		"range_tiles": 4.4,
		"aoe": true,
		"cost": {"coal": 25, "iron": 20, "silver": 55},
		"desc": "携黑火药霹雳弹与神机火铳，范围轰击敌军密集阵型与护山法阵。",
	},
	"siege_ram_crew": {
		"id": "siege_ram_crew",
		"name": "破城机关车",
		"req_tech": "tech_siege_engines",
		"min_era": 2,
		"power_mult": 1.95,
		"wall_mult": 2.60,
		"hp_bonus": 220.0,
		"range_tiles": 2.2,
		"aoe": true,
		"cost": {"wood": 45, "iron": 35, "silver": 90},
		"desc": "墨家机括巨轮冲车与连发重弩炮，对城门、箭塔、护山灵柱造成 2.6 倍摧毁重击！",
	},
}

const ORDERED_TROOP_IDS: Array[String] = [
	"none", "shield_guard", "repeating_crossbowman", "thunder_grenadier", "siege_ram_crew",
]


static func get_troop(troop_id: String) -> Dictionary:
	return MORTAL_TROOP_TYPES.get(troop_id, MORTAL_TROOP_TYPES["none"])
