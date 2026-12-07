extends RefCounted
class_name WorldAtlasData
## 9 regional nodes outside the player's home valley (unlocked at Era 1+):
## 3 full-scale towns/cities (14-22 buildings), 3 sect outposts, 3 courier/vein stations.

const REGIONS: Dictionary = {
	"town_qingxi": {
		"id": "town_qingxi",
		"name": "青溪集镇",
		"type": "town",
		"type_label": "繁华商镇",
		"unlock_era": 1,
		"distance_li": 120.0,
		"map_pos": Vector2(0.28, 0.42),
		"town_size": 14,
		"entry_cost": {"silver": 50},
		"teleport_cost": {"spirit_stone": 60, "silver": 150},
		"specialty": ["grain", "herb", "wood"],
		"demand": ["iron", "coal", "pill"],
		"desc": "近郊百里水乡集镇，灵谷桑麻与草药丰饶，是走出山谷的第一站。",
	},
	"town_chishi": {
		"id": "town_chishi",
		"name": "赤石重镇",
		"type": "town",
		"type_label": "矿冶重镇",
		"unlock_era": 1,
		"distance_li": 260.0,
		"map_pos": Vector2(0.68, 0.34),
		"town_size": 18,
		"entry_cost": {"silver": 120, "spirit_stone": 15},
		"teleport_cost": {"spirit_stone": 110, "silver": 260},
		"specialty": ["iron", "coal", "stone"],
		"demand": ["grain", "herb", "pill"],
		"desc": "群山铁脉交汇的矿冶大镇，炉火日夜不息，极缺粮草与疗伤丹药。",
	},
	"city_wangjiang": {
		"id": "city_wangjiang",
		"name": "望江州城",
		"type": "city",
		"type_label": "九州大城",
		"unlock_era": 2,
		"distance_li": 450.0,
		"map_pos": Vector2(0.76, 0.72),
		"town_size": 22,
		"entry_cost": {"silver": 200, "spirit_stone": 45},
		"teleport_cost": {"spirit_stone": 180, "spirit_jade": 2},
		"specialty": ["spirit_stone", "pill", "talisman_guard"],
		"demand": ["herb", "iron", "coal", "wood"],
		"desc": "大江畔九州商贸枢纽，坊市林立、散修云集，唯有雄厚财力方能入城通商。",
	},
	"sect_qingyun_market": {
		"id": "sect_qingyun_market",
		"name": "青云山麓剑市",
		"type": "sect_market",
		"type_label": "宗门外市",
		"unlock_era": 1,
		"distance_li": 310.0,
		"map_pos": Vector2(0.36, 0.76),
		"town_size": 14,
		"entry_cost": {"spirit_stone": 25, "silver": 80},
		"teleport_cost": {"spirit_stone": 120, "silver": 200},
		"specialty": ["talisman_thunder", "spirit_stone"],
		"demand": ["iron", "pill", "coal"],
		"desc": "青云剑宗山门外的散修剑市，剑修往来不绝，可购剑道符箓与灵石。",
	},
	"sect_baicao_valley": {
		"id": "sect_baicao_valley",
		"name": "百草药谷集",
		"type": "sect_market",
		"type_label": "药宗灵市",
		"unlock_era": 1,
		"distance_li": 220.0,
		"map_pos": Vector2(0.20, 0.68),
		"town_size": 14,
		"entry_cost": {"silver": 90, "spirit_stone": 10},
		"teleport_cost": {"spirit_stone": 90, "silver": 180},
		"specialty": ["herb", "pill"],
		"demand": ["coal", "spirit_stone", "grain"],
		"desc": "群芳绕谷的药市坊镇，丹师云集，专售年份灵草与成丹。",
	},
	"sect_taixu_fair": {
		"id": "sect_taixu_fair",
		"name": "太虚天机坊",
		"type": "sect_market",
		"type_label": "绝世仙坊",
		"unlock_era": 3,
		"distance_li": 620.0,
		"map_pos": Vector2(0.84, 0.22),
		"town_size": 18,
		"entry_cost": {"spirit_stone": 90, "spirit_jade": 1},
		"teleport_cost": {"spirit_stone": 240, "spirit_jade": 4},
		"specialty": ["spirit_jade", "talisman_guard", "talisman_thunder"],
		"demand": ["herb", "pill", "iron"],
		"desc": "太虚道宫辐射的跨界仙坊，奇珍异宝荟萃，非洞府以上宗门难以通行。",
	},
	"post_yunling": {
		"id": "post_yunling",
		"name": "云岭古道驿",
		"type": "outpost",
		"type_label": "古道驿站",
		"unlock_era": 1,
		"distance_li": 180.0,
		"map_pos": Vector2(0.50, 0.52),
		"town_size": 10,
		"entry_cost": {"silver": 35},
		"teleport_cost": {"spirit_stone": 70, "silver": 120},
		"specialty": ["wood", "stone"],
		"demand": ["grain", "coal"],
		"desc": "商道咽喉石驿，在此点亮传送阵后可大幅稳固周边行商安全。",
	},
	"post_hanjiang": {
		"id": "post_hanjiang",
		"name": "寒江渡口驿",
		"type": "outpost",
		"type_label": "水运渡口",
		"unlock_era": 2,
		"distance_li": 360.0,
		"map_pos": Vector2(0.56, 0.78),
		"town_size": 12,
		"entry_cost": {"silver": 100, "spirit_stone": 20},
		"teleport_cost": {"spirit_stone": 130, "silver": 220},
		"specialty": ["grain", "silver"],
		"demand": ["wood", "iron"],
		"desc": "南来北往的漕运大渡口，商船云集，适合批量贩运木材铁料。",
	},
	"post_jiuzhou_vein": {
		"id": "post_jiuzhou_vein",
		"name": "苍穹灵脉站",
		"type": "outpost",
		"type_label": "灵脉前哨",
		"unlock_era": 2,
		"distance_li": 500.0,
		"map_pos": Vector2(0.52, 0.20),
		"town_size": 12,
		"entry_cost": {"spirit_stone": 60},
		"teleport_cost": {"spirit_stone": 180, "spirit_jade": 2},
		"specialty": ["spirit_stone", "coal"],
		"demand": ["grain", "pill"],
		"desc": "古灵脉交汇的荒原石堡，可在此换取灵石与焦煤。",
	},
}

const ORDERED_REGION_IDS: Array[String] = [
	"town_qingxi", "post_yunling", "sect_baicao_valley", "town_chishi",
	"sect_qingyun_market", "post_hanjiang", "city_wangjiang", "post_jiuzhou_vein", "sect_taixu_fair"
]


static func get_region(region_id: String) -> Dictionary:
	return REGIONS.get(region_id, {})


static func get_all_regions() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rid in ORDERED_REGION_IDS:
		if REGIONS.has(rid):
			out.append(REGIONS[rid])
	return out
