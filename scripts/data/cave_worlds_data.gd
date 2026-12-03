extends RefCounted
class_name CaveWorldsData
## Catalog of 13+ procedural cave world biomes, monsters, treasures, hazards, and outpost upgrades.

const CAVE_WORLDS: Dictionary = {
	"moss_grotto": {
		"id": "moss_grotto",
		"name": "青苔石窟",
		"biome": "moss_grotto",
		"min_realm": 0,
		"aura_base": 25,
		"bgm": "cave_calm",
		"ambient_vfx": "spirit_gather",
		"tiles": {
			"floor_color": Color(0.18, 0.24, 0.19, 1.0),
			"wall_color": Color(0.11, 0.14, 0.12, 1.0),
			"accent_color": Color(0.28, 0.45, 0.30, 1.0),
			"liquid_type": "water",
			"wall_density": 0.22,
		},
		"monsters": ["cave_bat", "cave_spider", "beast_wolf"],
		"treasures": [
			{"type": "herb", "name": "百年青苔芝", "rewards": {"herb": 18, "spirit_stone": 12}},
			{"type": "chest", "name": "散修遗匣", "rewards": {"spirit_stone": 28, "pill_juqi": 1}},
			{"type": "crystal", "name": "浅层灵石簇", "rewards": {"spirit_stone": 22}},
		],
		"hazard": {"id": "damp_miasma", "name": "潮湿瘴气", "desc": "石窟阴湿瘴气侵体，未设守卫塔时偶有弟子轻伤。", "damage_ratio": 0.08},
	},
	"ice_jade": {
		"id": "ice_jade",
		"name": "寒玉冰窟",
		"biome": "ice_jade",
		"min_realm": 1,
		"aura_base": 45,
		"bgm": "cave_ice",
		"ambient_vfx": "beast_ice_breath",
		"tiles": {
			"floor_color": Color(0.17, 0.26, 0.34, 1.0),
			"wall_color": Color(0.10, 0.17, 0.25, 1.0),
			"accent_color": Color(0.55, 0.85, 0.96, 1.0),
			"liquid_type": "ice",
			"wall_density": 0.24,
		},
		"monsters": ["ice_wraith", "cave_bat", "water_serpent"],
		"treasures": [
			{"type": "crystal", "name": "千年寒玉髓", "rewards": {"spirit_stone": 45, "iron": 18}},
			{"type": "herb", "name": "冰心雪莲", "rewards": {"herb": 28, "pill_zhuji": 1}},
			{"type": "stele", "name": "玄冰剑碑", "rewards": {"spirit_stone": 35, "morale": 3}},
		],
		"hazard": {"id": "frost_bite", "name": "玄冰寒潮", "desc": "刺骨寒流周期性爆发，淬体不足者气血受损。", "damage_ratio": 0.12},
	},
	"lava_flame": {
		"id": "lava_flame",
		"name": "地火熔窟",
		"biome": "lava_flame",
		"min_realm": 2,
		"aura_base": 70,
		"bgm": "cave_fire",
		"ambient_vfx": "beast_fire_breath",
		"tiles": {
			"floor_color": Color(0.24, 0.14, 0.12, 1.0),
			"wall_color": Color(0.14, 0.08, 0.08, 1.0),
			"accent_color": Color(0.95, 0.42, 0.16, 1.0),
			"liquid_type": "lava",
			"wall_density": 0.25,
		},
		"monsters": ["lava_salamander", "stone_golem", "blood_fiend"],
		"treasures": [
			{"type": "crystal", "name": "赤阳火精矿", "rewards": {"spirit_stone": 65, "iron": 30}},
			{"type": "altar", "name": "地火丹炉台", "rewards": {"pill_zhuji": 1, "herb": 25}},
			{"type": "chest", "name": "火修藏宝匣", "rewards": {"spirit_stone": 80, "silver": 60}},
		],
		"hazard": {"id": "magma_eruption", "name": "地火喷涌", "desc": "熔岩裂隙喷发火煞，炙烤营地。", "damage_ratio": 0.15},
	},
	"sword_tomb": {
		"id": "sword_tomb",
		"name": "万剑古冢",
		"biome": "sword_tomb",
		"min_realm": 2,
		"aura_base": 80,
		"bgm": "cave_sword",
		"ambient_vfx": "hit_slash",
		"tiles": {
			"floor_color": Color(0.18, 0.19, 0.23, 1.0),
			"wall_color": Color(0.10, 0.11, 0.15, 1.0),
			"accent_color": Color(0.75, 0.82, 0.92, 1.0),
			"liquid_type": "none",
			"wall_density": 0.20,
		},
		"monsters": ["sword_spirit", "stone_golem", "ghost_wisp"],
		"treasures": [
			{"type": "stele", "name": "断剑剑意碑", "rewards": {"spirit_stone": 70, "iron": 35}},
			{"type": "chest", "name": "剑修骨匣", "rewards": {"spirit_stone": 90, "pill_zhuji": 1}},
			{"type": "crystal", "name": "庚金剑晶", "rewards": {"iron": 45, "spirit_stone": 40}},
		],
		"hazard": {"id": "sword_qi_storm", "name": "残余剑气风暴", "desc": "古冢剑意暴走，斩伤巡逻弟子。", "damage_ratio": 0.16},
	},
	"spring_palace": {
		"id": "spring_palace",
		"name": "灵泉水府",
		"biome": "spring_palace",
		"min_realm": 1,
		"aura_base": 55,
		"bgm": "cave_calm",
		"ambient_vfx": "heal_glow",
		"tiles": {
			"floor_color": Color(0.14, 0.25, 0.27, 1.0),
			"wall_color": Color(0.09, 0.16, 0.19, 1.0),
			"accent_color": Color(0.32, 0.82, 0.78, 1.0),
			"liquid_type": "water",
			"wall_density": 0.18,
		},
		"monsters": ["water_serpent", "cave_spider", "ice_wraith"],
		"treasures": [
			{"type": "herb", "name": "碧水灵芝", "rewards": {"herb": 35, "spirit_stone": 30}},
			{"type": "altar", "name": "聚灵泉眼", "rewards": {"spirit_stone": 55, "pill_juqi": 2}},
			{"type": "chest", "name": "水府贝匣", "rewards": {"silver": 85, "spirit_stone": 40}},
		],
		"hazard": {"id": "whirlpool_surge", "name": "暗流涌动", "desc": "水府暗河涨潮，冲毁部分采集物资。", "damage_ratio": 0.08},
	},
	"beast_lair": {
		"id": "beast_lair",
		"name": "妖兽巢穴",
		"biome": "beast_lair",
		"min_realm": 1,
		"aura_base": 50,
		"bgm": "cave_danger",
		"ambient_vfx": "beast_roar",
		"tiles": {
			"floor_color": Color(0.22, 0.18, 0.13, 1.0),
			"wall_color": Color(0.13, 0.10, 0.08, 1.0),
			"accent_color": Color(0.76, 0.52, 0.24, 1.0),
			"liquid_type": "none",
			"wall_density": 0.23,
		},
		"monsters": ["beast_wolf", "beast_king", "cave_spider"],
		"treasures": [
			{"type": "chest", "name": "妖兽骨堆", "rewards": {"beast_blood": 4, "spirit_stone": 35}},
			{"type": "herb", "name": "血气灵参", "rewards": {"herb": 30, "beast_blood": 2}},
			{"type": "crystal", "name": "兽核结晶", "rewards": {"spirit_stone": 50, "iron": 15}},
		],
		"hazard": {"id": "beast_ambush", "name": "兽群夜袭", "desc": "巢穴深处妖兽反扑营地。", "damage_ratio": 0.14},
	},
	"blood_cave": {
		"id": "blood_cave",
		"name": "古魔血窟",
		"biome": "blood_cave",
		"min_realm": 3,
		"aura_base": 110,
		"bgm": "cave_danger",
		"ambient_vfx": "beast_poison",
		"tiles": {
			"floor_color": Color(0.24, 0.10, 0.12, 1.0),
			"wall_color": Color(0.13, 0.05, 0.07, 1.0),
			"accent_color": Color(0.84, 0.18, 0.24, 1.0),
			"liquid_type": "blood",
			"wall_density": 0.24,
		},
		"monsters": ["blood_fiend", "cave_bat", "beast_king"],
		"treasures": [
			{"type": "altar", "name": "古魔血池坛", "rewards": {"pangu_blood": 1, "spirit_stone": 120}},
			{"type": "chest", "name": "魔修暗匣", "rewards": {"spirit_stone": 140, "pill_jiejin": 1}},
			{"type": "crystal", "name": "血煞灵晶", "rewards": {"spirit_stone": 95, "beast_blood": 5}},
		],
		"hazard": {"id": "blood_curse", "name": "血煞侵蚀", "desc": "古魔怨煞动摇道心，损伤民心与气血。", "damage_ratio": 0.18},
	},
	"nether_mansion": {
		"id": "nether_mansion",
		"name": "阴冥鬼府",
		"biome": "nether_mansion",
		"min_realm": 2,
		"aura_base": 85,
		"bgm": "cave_ghost",
		"ambient_vfx": "ghost_domain",
		"tiles": {
			"floor_color": Color(0.14, 0.15, 0.22, 1.0),
			"wall_color": Color(0.07, 0.08, 0.13, 1.0),
			"accent_color": Color(0.48, 0.72, 0.88, 1.0),
			"liquid_type": "none",
			"wall_density": 0.22,
		},
		"monsters": ["ghost_wisp", "ice_wraith", "sword_spirit"],
		"treasures": [
			{"type": "stele", "name": "幽冥引魂碑", "rewards": {"spirit_stone": 85, "pill_xisui": 1}},
			{"type": "chest", "name": "冥府漆棺", "rewards": {"spirit_stone": 95, "silver": 90}},
			{"type": "herb", "name": "九幽还魂草", "rewards": {"herb": 40, "spirit_stone": 45}},
		],
		"hazard": {"id": "soul_chill", "name": "阴风蚀魂", "desc": "幽冥阴风吹拂，削弱修士神识。", "damage_ratio": 0.14},
	},
	"alchemy_ruin": {
		"id": "alchemy_ruin",
		"name": "上古丹府",
		"biome": "alchemy_ruin",
		"min_realm": 2,
		"aura_base": 95,
		"bgm": "cave_calm",
		"ambient_vfx": "heal_glow",
		"tiles": {
			"floor_color": Color(0.22, 0.19, 0.15, 1.0),
			"wall_color": Color(0.14, 0.11, 0.09, 1.0),
			"accent_color": Color(0.92, 0.76, 0.34, 1.0),
			"liquid_type": "none",
			"wall_density": 0.19,
		},
		"monsters": ["stone_golem", "lava_salamander", "cave_spider"],
		"treasures": [
			{"type": "altar", "name": "紫金药鼎", "rewards": {"pill_zhuji": 2, "herb": 45}},
			{"type": "herb", "name": "古药圃灵株", "rewards": {"herb": 55, "spirit_stone": 50}},
			{"type": "chest", "name": "丹方玉简匣", "rewards": {"spirit_stone": 110, "pill_jiejin": 1}},
		],
		"hazard": {"id": "pill_fume", "name": "残丹毒雾", "desc": "千年丹气混杂药毒泄露。", "damage_ratio": 0.11},
	},
	"star_realm": {
		"id": "star_realm",
		"name": "星辰秘境",
		"biome": "star_realm",
		"min_realm": 3,
		"aura_base": 140,
		"bgm": "cave_mystic",
		"ambient_vfx": "loot_sparkle",
		"tiles": {
			"floor_color": Color(0.12, 0.13, 0.24, 1.0),
			"wall_color": Color(0.07, 0.08, 0.16, 1.0),
			"accent_color": Color(0.66, 0.62, 0.98, 1.0),
			"liquid_type": "none",
			"wall_density": 0.18,
		},
		"monsters": ["thunder_hawk", "sword_spirit", "stone_golem"],
		"treasures": [
			{"type": "crystal", "name": "陨星灵髓", "rewards": {"spirit_stone": 160, "iron": 40}},
			{"type": "stele", "name": "周天星斗碑", "rewards": {"spirit_stone": 140, "morale": 6}},
			{"type": "chest", "name": "星宫宝匣", "rewards": {"pill_jiejin": 1, "spirit_stone": 120}},
		],
		"hazard": {"id": "star_fall", "name": "星辰坠落", "desc": "秘境星力紊乱，偶降陨星碎屑。", "damage_ratio": 0.16},
	},
	"thunder_pool": {
		"id": "thunder_pool",
		"name": "雷霆天池",
		"biome": "thunder_pool",
		"min_realm": 3,
		"aura_base": 135,
		"bgm": "cave_danger",
		"ambient_vfx": "beast_thunder",
		"tiles": {
			"floor_color": Color(0.15, 0.16, 0.25, 1.0),
			"wall_color": Color(0.09, 0.10, 0.16, 1.0),
			"accent_color": Color(0.95, 0.88, 0.35, 1.0),
			"liquid_type": "water",
			"wall_density": 0.20,
		},
		"monsters": ["thunder_hawk", "water_serpent", "stone_golem"],
		"treasures": [
			{"type": "crystal", "name": "九霄雷晶", "rewards": {"spirit_stone": 155, "iron": 35}},
			{"type": "altar", "name": "引雷淬体台", "rewards": {"spirit_stone": 130, "pill_xisui": 1}},
			{"type": "chest", "name": "雷修遗藏", "rewards": {"spirit_stone": 170, "morale": 4}},
		],
		"hazard": {"id": "heaven_lightning", "name": "天池落雷", "desc": "紫霄游雷劈落，极耗护阵灵力。", "damage_ratio": 0.18},
	},
	"spirit_forest": {
		"id": "spirit_forest",
		"name": "枯木灵林洞天",
		"biome": "spirit_forest",
		"min_realm": 1,
		"aura_base": 65,
		"bgm": "cave_calm",
		"ambient_vfx": "spirit_gather",
		"tiles": {
			"floor_color": Color(0.16, 0.22, 0.15, 1.0),
			"wall_color": Color(0.11, 0.14, 0.09, 1.0),
			"accent_color": Color(0.46, 0.78, 0.38, 1.0),
			"liquid_type": "water",
			"wall_density": 0.21,
		},
		"monsters": ["cave_spider", "beast_wolf", "ghost_wisp"],
		"treasures": [
			{"type": "herb", "name": "千年建木枝", "rewards": {"wood": 60, "herb": 40}},
			{"type": "crystal", "name": "木灵髓晶", "rewards": {"spirit_stone": 65, "grain": 50}},
			{"type": "chest", "name": "林间古囊", "rewards": {"spirit_stone": 55, "pill_juqi": 2}},
		],
		"hazard": {"id": "thorn_entangle", "name": "妖藤蔓生", "desc": "灵林古藤夜半缠绕营寨。", "damage_ratio": 0.10},
	},
	"immortal_remnant": {
		"id": "immortal_remnant",
		"name": "仙人遗府",
		"biome": "immortal_remnant",
		"min_realm": 4,
		"aura_base": 220,
		"bgm": "cave_mystic",
		"ambient_vfx": "breakthrough_glow",
		"tiles": {
			"floor_color": Color(0.22, 0.20, 0.26, 1.0),
			"wall_color": Color(0.12, 0.11, 0.17, 1.0),
			"accent_color": Color(0.98, 0.88, 0.54, 1.0),
			"liquid_type": "none",
			"wall_density": 0.17,
		},
		"monsters": ["sword_spirit", "thunder_hawk", "blood_fiend"],
		"treasures": [
			{"type": "stele", "name": "仙帝残碑", "rewards": {"spirit_stone": 260, "morale": 10}},
			{"type": "altar", "name": "造化仙池", "rewards": {"pill_huaying": 1, "spirit_stone": 220}},
			{"type": "chest", "name": "仙府玉阁匣", "rewards": {"spirit_stone": 300, "pangu_marrow": 1}},
		],
		"hazard": {"id": "immortal_pressure", "name": "仙威余压", "desc": "上古仙府威压震荡，低阶修士难以久留。", "damage_ratio": 0.20},
	},
	"ancient_tianjian_ruin": {
		"id": "ancient_tianjian_ruin",
		"name": "太古天剑宗遗址",
		"biome": "ancient_tianjian_ruin",
		"is_ancient_cave": true,
		"min_realm": 4,
		"min_realm_order": 4,
		"min_team_size": 2,
		"ancient_sect_name": "太古天剑宗",
		"reward_manual_pool": ["man_tianjian_nine_swords", "man_qingyun_jade_sword"],
		"aura_base": 240,
		"bgm": "cave_sword",
		"ambient_vfx": "hit_slash",
		"tiles": {
			"floor_color": Color(0.16, 0.19, 0.26, 1.0),
			"wall_color": Color(0.09, 0.11, 0.17, 1.0),
			"accent_color": Color(0.65, 0.86, 0.98, 1.0),
			"liquid_type": "none",
			"wall_density": 0.20,
		},
		"monsters": ["sword_spirit", "stone_golem", "thunder_hawk"],
		"treasures": [
			{"type": "stele", "name": "天剑九式残碑", "rewards": {"spirit_stone": 240, "iron": 60}},
			{"type": "chest", "name": "剑主封存玉匣", "rewards": {"spirit_stone": 280, "pill_jiejin": 2}},
			{"type": "crystal", "name": "太古剑晶簇", "rewards": {"iron": 85, "spirit_stone": 190}},
		],
		"hazard": {"id": "ancient_sword_array", "name": "残缺诛剑阵", "desc": "太古剑宗护山残阵自行激发，斩伤破阵修士。", "damage_ratio": 0.20},
	},
	"ancient_danxia_palace": {
		"id": "ancient_danxia_palace",
		"name": "太古丹霞古殿",
		"biome": "ancient_danxia_palace",
		"is_ancient_cave": true,
		"min_realm": 5,
		"min_realm_order": 5,
		"min_team_size": 3,
		"ancient_sect_name": "太古丹霞宗",
		"reward_manual_pool": ["man_danxia_sun", "man_yaochi_lotus"],
		"aura_base": 320,
		"bgm": "cave_fire",
		"ambient_vfx": "beast_fire_breath",
		"tiles": {
			"floor_color": Color(0.26, 0.16, 0.13, 1.0),
			"wall_color": Color(0.15, 0.08, 0.07, 1.0),
			"accent_color": Color(0.98, 0.64, 0.26, 1.0),
			"liquid_type": "lava",
			"wall_density": 0.21,
		},
		"monsters": ["lava_salamander", "stone_golem", "blood_fiend"],
		"treasures": [
			{"type": "altar", "name": "九转金丹鼎", "rewards": {"pill_huaying": 2, "herb": 90}},
			{"type": "chest", "name": "丹霞藏经玉匣", "rewards": {"spirit_stone": 340, "pill_jiejin": 2}},
			{"type": "herb", "name": "万年太阳灵芝", "rewards": {"herb": 120, "spirit_stone": 220}},
		],
		"hazard": {"id": "danxia_sunfire", "name": "大日真火余烬", "desc": "古殿丹炉地火反噬，灼伤未结阵修士。", "damage_ratio": 0.22},
	},
	"ancient_witch_tomb": {
		"id": "ancient_witch_tomb",
		"name": "十二祖巫遗冢",
		"biome": "ancient_witch_tomb",
		"is_ancient_cave": true,
		"min_realm": 6,
		"min_realm_order": 6,
		"min_team_size": 3,
		"ancient_sect_name": "上古巫族秘殿",
		"reward_manual_pool": ["man_witch_dijiang", "man_witch_zhurong", "man_witch_gonggong", "man_witch_houtu"],
		"aura_base": 420,
		"bgm": "cave_danger",
		"ambient_vfx": "beast_roar",
		"tiles": {
			"floor_color": Color(0.22, 0.12, 0.14, 1.0),
			"wall_color": Color(0.12, 0.06, 0.08, 1.0),
			"accent_color": Color(0.92, 0.28, 0.28, 1.0),
			"liquid_type": "blood",
			"wall_density": 0.22,
		},
		"monsters": ["blood_fiend", "beast_king", "stone_golem"],
		"treasures": [
			{"type": "altar", "name": "祖巫血祭台", "rewards": {"pangu_blood": 2, "beast_blood": 12}},
			{"type": "stele", "name": "太古巫纹石碑", "rewards": {"spirit_stone": 420, "morale": 12}},
			{"type": "chest", "name": "巫殿玄铁匣", "rewards": {"spirit_stone": 460, "iron": 90}},
		],
		"hazard": {"id": "witch_blood_pressure", "name": "祖巫煞气威压", "desc": "太古祖巫残威震荡，体魄不足者气血崩裂。", "damage_ratio": 0.24},
	},
	"ancient_taixu_domain": {
		"id": "ancient_taixu_domain",
		"name": "太虚古宗失落界",
		"biome": "ancient_taixu_domain",
		"is_ancient_cave": true,
		"min_realm": 8,
		"min_realm_order": 8,
		"min_team_size": 4,
		"ancient_sect_name": "太虚道宗",
		"reward_manual_pool": ["man_taixu_void", "man_zixiao_tribulation", "man_wanxiang_array"],
		"aura_base": 620,
		"bgm": "cave_mystic",
		"ambient_vfx": "loot_sparkle",
		"tiles": {
			"floor_color": Color(0.13, 0.14, 0.25, 1.0),
			"wall_color": Color(0.07, 0.08, 0.16, 1.0),
			"accent_color": Color(0.68, 0.62, 0.98, 1.0),
			"liquid_type": "none",
			"wall_density": 0.19,
		},
		"monsters": ["thunder_hawk", "sword_spirit", "ghost_wisp"],
		"treasures": [
			{"type": "stele", "name": "太虚道碑", "rewards": {"spirit_stone": 620, "morale": 15}},
			{"type": "crystal", "name": "虚空道晶", "rewards": {"spirit_stone": 580, "pill_huaying": 2}},
			{"type": "chest", "name": "太虚掌教遗藏", "rewards": {"spirit_stone": 700, "pangu_marrow": 1}},
		],
		"hazard": {"id": "void_storm", "name": "太虚裂隙风暴", "desc": "失落界域空间撕裂，吞噬灵力。", "damage_ratio": 0.25},
	},
	"ancient_pangu_sanctum": {
		"id": "ancient_pangu_sanctum",
		"name": "盘古开天秘境",
		"biome": "ancient_pangu_sanctum",
		"is_ancient_cave": true,
		"min_realm": 10,
		"min_realm_order": 10,
		"min_team_size": 5,
		"ancient_sect_name": "太初盘古殿",
		"reward_manual_pool": ["man_pangu_axe", "man_pangu_cosmos", "man_pangu_body", "man_pangu_creation"],
		"aura_base": 950,
		"bgm": "cave_mystic",
		"ambient_vfx": "breakthrough_glow",
		"tiles": {
			"floor_color": Color(0.20, 0.18, 0.26, 1.0),
			"wall_color": Color(0.11, 0.10, 0.16, 1.0),
			"accent_color": Color(0.98, 0.88, 0.45, 1.0),
			"liquid_type": "none",
			"wall_density": 0.17,
		},
		"monsters": ["beast_king", "thunder_hawk", "sword_spirit"],
		"treasures": [
			{"type": "altar", "name": "开天玄黄祭坛", "rewards": {"pangu_marrow": 2, "spirit_stone": 1200}},
			{"type": "stele", "name": "盘古开天斧痕碑", "rewards": {"spirit_stone": 1050, "morale": 20}},
			{"type": "chest", "name": "太初造化玉匣", "rewards": {"spirit_stone": 1400, "pangu_blood": 2}},
		],
		"hazard": {"id": "chaos_tribulation", "name": "混沌开天劫气", "desc": "太初混沌余波震荡，非大能结阵不可抵挡。", "damage_ratio": 0.28},
	},
}

const OUTPOST_UPGRADES: Dictionary = {
	"spirit_array": {
		"id": "spirit_array",
		"name": "聚灵阵",
		"desc": "提升洞府灵气浓度 +18/级，增加每月修为与灵石蕴养。",
		"max_level": 3,
		"base_cost": {"spirit_stone": 35, "stone": 25},
	},
	"gather_post": {
		"id": "gather_post",
		"name": "采集点",
		"desc": "派遣弟子定期采掘洞府灵矿与奇草，大幅提升月度产出。",
		"max_level": 3,
		"base_cost": {"silver": 60, "wood": 30},
	},
	"guard_tower": {
		"id": "guard_tower",
		"name": "守卫塔",
		"desc": "抵御洞府险地灾厄与妖兽袭扰，降低月度战损风险。",
		"max_level": 3,
		"base_cost": {"wood": 35, "iron": 15, "spirit_stone": 20},
	},
}


static func get_biome(biome_id: String) -> Dictionary:
	if CAVE_WORLDS.has(biome_id):
		return CAVE_WORLDS[biome_id]
	return CAVE_WORLDS["moss_grotto"]


static func get_ancient_caves() -> Dictionary:
	var out: Dictionary = {}
	for raw_id in CAVE_WORLDS.keys():
		var cfg: Dictionary = CAVE_WORLDS[raw_id]
		if bool(cfg.get("is_ancient_cave", false)):
			out[String(raw_id)] = cfg
	return out


static func is_ancient_biome(biome_id: String) -> bool:
	if not CAVE_WORLDS.has(biome_id):
		return false
	return bool(CAVE_WORLDS[biome_id].get("is_ancient_cave", false))


static func pick_biome_for_cave(cave: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var explicit_biome: String = String(cave.get("biome_id", ""))
	if not explicit_biome.is_empty() and CAVE_WORLDS.has(explicit_biome):
		return CAVE_WORLDS[explicit_biome]
	if bool(cave.get("is_ancient_cave", false)):
		var ancient_pool: Array[String] = []
		var target_order: int = int(cave.get("min_realm_order", 4))
		for raw_id in CAVE_WORLDS.keys():
			var bid: String = String(raw_id)
			var cfg: Dictionary = CAVE_WORLDS[bid]
			if bool(cfg.get("is_ancient_cave", false)) and int(cfg.get("min_realm_order", 4)) <= target_order + 2:
				ancient_pool.append(bid)
		if not ancient_pool.is_empty():
			return CAVE_WORLDS[ancient_pool[int(rng.randi_range(0, ancient_pool.size() - 1))]]
		return CAVE_WORLDS["ancient_tianjian_ruin"]

	var tmpl_id: String = String(cave.get("template_id", ""))
	if tmpl_id == "cave_earth_flame":
		return CAVE_WORLDS["lava_flame"]
	elif tmpl_id == "cave_zhuji_sword":
		return CAVE_WORLDS["sword_tomb"]
	elif tmpl_id == "cave_herb_grotto":
		return CAVE_WORLDS["spirit_forest"]
	elif tmpl_id == "cave_jindan_forge":
		return CAVE_WORLDS["alchemy_ruin"]
	elif tmpl_id == "cave_yuanying_ruin":
		return CAVE_WORLDS["star_realm"]
	elif tmpl_id in ["cave_dixian_palace", "cave_tianxian_jade"]:
		return CAVE_WORLDS["immortal_remnant"]
	elif tmpl_id == "cave_witch_altar":
		return CAVE_WORLDS["blood_cave"]

	var danger: int = int(cave.get("danger", 30))
	var pool: Array[String] = []
	for raw_id in CAVE_WORLDS.keys():
		var bid: String = String(raw_id)
		var cfg: Dictionary = CAVE_WORLDS[bid]
		if bool(cfg.get("is_ancient_cave", false)):
			continue
		var mr: int = int(cfg.get("min_realm", 0))
		if danger < 100 and mr <= 1:
			pool.append(bid)
		elif danger >= 100 and danger < 600 and mr >= 1 and mr <= 2:
			pool.append(bid)
		elif danger >= 600 and mr >= 2:
			pool.append(bid)
	if pool.is_empty():
		return CAVE_WORLDS["moss_grotto"]
	var idx: int = int(rng.randi_range(0, pool.size() - 1))
	return CAVE_WORLDS[pool[idx]]
