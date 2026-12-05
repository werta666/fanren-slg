extends RefCounted
class_name CropData
## Seasonal multi-crop catalog for farm & herb buildings.

const FARM_BUILDING_IDS: Array[String] = ["farm", "waterwheel_farm", "city_granary"]
const HERB_BUILDING_IDS: Array[String] = ["herb_garden", "immortal_herb_terrace", "village_herb_shed"]

const CROPS: Dictionary = {
	"spirit_rice": {
		"id": "spirit_rice", "name": "灵谷", "group": "farm", "unlock_era": 0,
		"resource_key": "grain", "bonus_resource": {}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 1.35, "夏": 1.15, "秋": 1.30, "冬": 0.0},
		"winter_heated_mult": 0.65,
		"desc": "春播夏长秋收主力口粮；冬季无聚温灵阵则冰封停产。",
	},
	"winter_wheat": {
		"id": "winter_wheat", "name": "耐寒冬麦", "group": "farm", "unlock_era": 0,
		"resource_key": "grain", "bonus_resource": {}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 1.10, "夏": 0.85, "秋": 1.00, "冬": 0.45},
		"winter_heated_mult": 0.85,
		"desc": "耐霜抗冻的冬小麦，严冬仍可保底收获粮食。",
	},
	"frost_root": {
		"id": "frost_root", "name": "霜地薯芋", "group": "farm", "unlock_era": 0,
		"resource_key": "grain", "bonus_resource": {}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 1.20, "夏": 1.00, "秋": 1.25, "冬": 0.35},
		"winter_heated_mult": 0.75,
		"desc": "地下块茎抗寒稳产，秋收尤佳。",
	},
	"warm_hemp": {
		"id": "warm_hemp", "name": "桑麻暖棉", "group": "farm", "unlock_era": 0,
		"resource_key": "silver", "bonus_resource": {"grain": 0.25}, "cold_resist_bonus": 6.0,
		"season_mults": {"春": 1.30, "夏": 1.25, "秋": 1.10, "冬": 0.0},
		"winter_heated_mult": 0.50,
		"desc": "纺衣御寒经济作物：产银并降低全宗凡人抗寒阈值 6°C。",
	},
	"green_herb": {
		"id": "green_herb", "name": "青灵草", "group": "herb", "unlock_era": 0,
		"resource_key": "herb", "bonus_resource": {}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 1.30, "夏": 1.15, "秋": 1.05, "冬": 0.55},
		"winter_heated_mult": 1.00,
		"desc": "天然耐寒基础灵草，冬季仍维持过半药草产出。",
	},
	"frost_lotus": {
		"id": "frost_lotus", "name": "寒玉雪莲", "group": "herb", "unlock_era": 2,
		"resource_key": "herb", "bonus_resource": {"spirit_stone": 0.45}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 0.70, "夏": 0.40, "秋": 0.95, "冬": 1.65},
		"winter_heated_mult": 1.10,
		"desc": "极寒珍品灵药！越冷越旺，严冬暴产灵草与灵石。",
	},
	"flame_ginseng": {
		"id": "flame_ginseng", "name": "赤炎灵参", "group": "herb", "unlock_era": 2,
		"resource_key": "herb", "bonus_resource": {"pill": 0.20}, "cold_resist_bonus": 0.0,
		"season_mults": {"春": 1.00, "夏": 1.60, "秋": 1.10, "冬": 0.25},
		"winter_heated_mult": 1.20,
		"desc": "喜热阳属性灵参，盛夏或地火聚温阵下极速丰收。",
	},
}


static func is_crop_building(bid: String) -> bool:
	return (bid in FARM_BUILDING_IDS) or (bid in HERB_BUILDING_IDS)


static func get_building_crop_group(bid: String) -> String:
	if bid in HERB_BUILDING_IDS:
		return "herb"
	if bid in FARM_BUILDING_IDS:
		return "farm"
	return ""


static func get_default_crop_for_building(bid: String) -> String:
	if bid in HERB_BUILDING_IDS:
		return "green_herb"
	return "spirit_rice"


static func get_crop(crop_id: String) -> Dictionary:
	return CROPS.get(crop_id, CROPS["spirit_rice"])


static func get_crops_for_building(bid: String, era: int) -> Array[Dictionary]:
	var grp := get_building_crop_group(bid)
	var out: Array[Dictionary] = []
	if grp.is_empty():
		return out
	for cid in ["spirit_rice", "winter_wheat", "frost_root", "warm_hemp", "green_herb", "frost_lotus", "flame_ginseng"]:
		var c: Dictionary = CROPS[cid]
		if String(c.group) == grp and int(c.unlock_era) <= era:
			out.append(c)
	return out


static func get_effective_yield_mult(crop_id: String, season: String, frost_protected: bool, weather_id: String = "clear") -> float:
	var c := get_crop(crop_id)
	var mults: Dictionary = c.get("season_mults", {})
	var base := float(mults.get(season, 1.0))
	if season == "冬" and frost_protected:
		base = maxf(base, float(c.get("winter_heated_mult", base)))
	if base <= 0.0:
		return 0.0
	var w_bonus := 0.0
	if weather_id == "spring_rain" or weather_id == "spirit_rain":
		w_bonus = 0.15
	elif weather_id == "golden_wind":
		w_bonus = 0.10
	elif weather_id == "early_frost" and not frost_protected and crop_id != "frost_lotus":
		w_bonus = -0.10
	elif weather_id == "blizzard" and not frost_protected and crop_id != "frost_lotus":
		w_bonus = -0.15
	return maxf(0.0, snappedf(base + w_bonus, 0.01))
