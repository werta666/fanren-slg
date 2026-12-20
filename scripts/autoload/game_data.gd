extends Node
## Autoload: GameData
## Central read-only static configuration & pure evaluation facade (v4).

const EraData := preload("res://scripts/data/era_data.gd")
const BuildingData := preload("res://scripts/data/building_data.gd")
const CardData := preload("res://scripts/data/card_data.gd")
const DaoData := preload("res://scripts/data/dao_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const CataclysmData := preload("res://scripts/data/cataclysm_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const WorldEncountersData := preload("res://scripts/data/world_encounters_data.gd")
const BodyCultivationData := preload("res://scripts/data/body_cultivation_data.gd")
const RandomEventsData := preload("res://scripts/data/random_events_data.gd")
const MortalMilitaryData := preload("res://scripts/data/mortal_military_data.gd")

const SynergySystem := preload("res://scripts/systems/synergy_system.gd")
const ProdigySystem := preload("res://scripts/systems/prodigy_system.gd")
const DaoEvolutionSystem := preload("res://scripts/systems/dao_evolution_system.gd")
const FengshuiSystem := preload("res://scripts/systems/fengshui_system.gd")
const CultivationSystem := preload("res://scripts/systems/cultivation_system.gd")
const EncounterSystem := preload("res://scripts/systems/encounter_system.gd")
const ManualRegistry := preload("res://scripts/systems/manual_registry.gd")
const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const SectRosterData := preload("res://scripts/data/sect_roster_data.gd")
const SectRosterSystem := preload("res://scripts/systems/sect_roster_system.gd")
const SectGenerator := preload("res://scripts/systems/sect_generator.gd")
const ManualVfxData := preload("res://scripts/data/manual_vfx_data.gd")
const RealmStatsSystem := preload("res://scripts/systems/realm_stats_system.gd")
const CaveWorldsData := preload("res://scripts/data/cave_worlds_data.gd")
const SeasonClimateData := preload("res://scripts/data/season_climate_data.gd")
const CropData := preload("res://scripts/data/crop_data.gd")
const PlacementValidator := preload("res://scripts/world/placement_validator.gd")
const ClimateTemperatureSystem := preload("res://scripts/systems/climate_temperature_system.gd")
const MasterApprenticeSystem := preload("res://scripts/systems/master_apprentice_system.gd")
const SectPoliticsSystem := preload("res://scripts/systems/sect_politics_system.gd")
const InnerDemonSystem := preload("res://scripts/systems/inner_demon_system.gd")
const EconomySinkSystem := preload("res://scripts/systems/economy_sink_system.gd")
const WorldAtlasData := preload("res://scripts/data/world_atlas_data.gd")
const WorldTravelSystem := preload("res://scripts/systems/world_travel_system.gd")
const RegionTradeSystem := preload("res://scripts/systems/region_trade_system.gd")
const RegionTownGenerator := preload("res://scripts/world/region_town_generator.gd")
const RegionAuctionSystem := preload("res://scripts/systems/region_auction_system.gd")
const SectTournamentSystem := preload("res://scripts/systems/sect_tournament_system.gd")

const ERAS := EraData.ERAS
const ASCENSION_PATHS := EraData.ASCENSION_PATHS
var BUILDINGS: Dictionary = BuildingData.BUILDINGS
const ORDERED_BUILDING_IDS := BuildingData.ORDERED_IDS
const ROAD_TYPES := BuildingData.ROAD_TYPES
const ORDERED_ROAD_IDS := BuildingData.ORDERED_ROAD_IDS
const CARDS := CardData.CARDS
const DAO_BONUS_RULES := CardData.DAO_BONUS_RULES
const ELEMENT_SYNERGIES := CardData.ELEMENT_SYNERGIES
const RACES := DaoData.RACES
const PURE_DAO_MAP := DaoData.PURE_DAO_MAP
const HYBRID_DAO_MAP := DaoData.HYBRID_DAO_MAP
const REALMS := RealmData.REALMS
const REALM_ORDER := RealmData.REALM_ORDER
const SPIRIT_ROOTS := ProdigyData.SPIRIT_ROOTS
const PHYSIQUES := ProdigyData.PHYSIQUES
const MANUALS := ProdigyData.MANUALS
const ORDERED_MANUAL_IDS := ProdigyData.ORDERED_MANUAL_IDS
const ARTIFACTS := ProdigyData.ARTIFACTS
const ORDERED_ARTIFACT_IDS := ProdigyData.ORDERED_ARTIFACT_IDS
const PERSONALITIES := ProdigyData.PERSONALITIES
const ILLNESS_NAMES := ProdigyData.ILLNESS_NAMES
const BLOODLINE_TYPES := BloodlineData.BLOODLINE_TYPES
const BLOODLINE_TIERS := BloodlineData.TENTHS_TIERS

const RES_CN_NAMES: Dictionary = {
	"water": "清水",
	"grain": "灵谷", "wood": "灵木", "stone": "青石", "coal": "焦煤",
	"iron": "寒铁", "herb": "灵草", "silver": "银两",
	"spirit_stone": "灵石", "spirit_jade": "灵玉",
	"pill": "回元丹", "pill_juqi": "聚气丹", "pill_zhuji": "筑基丹",
	"pill_jiejin": "结金丹", "pill_huaying": "化婴丹", "pill_xisui": "淬体洗髓丹",
	"pill_dujie": "九转渡劫丹", "flame_pills": "丹纹极品丹",
	"talisman_guard": "护体符", "talisman_thunder": "引雷符",
	"talisman_swift": "神行甲马符", "talisman_spirit": "聚灵引气符",
	"talisman_breach": "破阵穿城符", "talisman_heal": "回春净秽符", "talisman_soul": "镇魂伏魔符",
	"beast_blood": "妖兽精血", "demon_core_1": "一阶妖丹",
	"demon_core_2": "二阶妖丹", "demon_core_3": "三阶妖丹",
	"pangu_bone": "盘古遗骨", "pangu_blood": "盘古精血", "pangu_marrow": "盘古髓玉",
	"morale": "民心", "aura": "灵气", "population": "人口",
}

const TALISMAN_RECIPES: Dictionary = {
	"talisman_guard": {"id": "talisman_guard", "name": "护体符", "min_era": 1, "qty": 2, "desc": "抵御秘境暗伤与战场冲杀，军阵开光护盾。", "cost": {"herb": 10, "silver": 12, "spirit_stone": 6}},
	"talisman_thunder": {"id": "talisman_thunder", "name": "引雷符", "min_era": 2, "qty": 2, "desc": "召引九霄掌心雷，攻城与实景战场可炸裂城墙敌阵。", "cost": {"herb": 12, "coal": 8, "spirit_stone": 14}},
	"talisman_swift": {"id": "talisman_swift", "name": "神行甲马符", "min_era": 1, "qty": 2, "desc": "大幅缩短九州行商/探索赶路耗时，战场机动提升。", "cost": {"wood": 12, "herb": 8, "silver": 15}},
	"talisman_spirit": {"id": "talisman_spirit", "name": "聚灵引气符", "min_era": 2, "qty": 1, "desc": "临时聚拢十方灵气灌体，提升全宗灵韵与弟子吐纳修为。", "cost": {"herb": 18, "spirit_stone": 18}},
	"talisman_breach": {"id": "talisman_breach", "name": "破阵穿城符", "min_era": 2, "qty": 1, "desc": "专克护山大阵与高大青石城门，攻城战役摧阵伤害倍增。", "cost": {"iron": 15, "coal": 10, "spirit_stone": 22}},
	"talisman_heal": {"id": "talisman_heal", "name": "回春净秽符", "min_era": 1, "qty": 2, "desc": "战场群体回春愈伤，亦可在村内驱除瘴疾疫伤。", "cost": {"herb": 16, "water": 10, "silver": 14}},
	"talisman_soul": {"id": "talisman_soul", "name": "镇魂伏魔符", "min_era": 2, "qty": 1, "desc": "震慑鬼物与高阶妖魔，压制敌方煞气并稳固我军道心。", "cost": {"herb": 15, "beast_blood": 1, "spirit_stone": 20}},
}

const ORDERED_TALISMAN_IDS: Array[String] = [
	"talisman_guard", "talisman_swift", "talisman_heal",
	"talisman_thunder", "talisman_spirit", "talisman_breach", "talisman_soul",
]

const TECH_CN_NAMES: Dictionary = {
	"tech_hydraulics": "水力机械要术",
	"tech_coking": "深井炼焦工艺",
	"tech_metallurgy": "百炼冶金秘录",
	"tech_spirit_array": "周天聚灵阵法",
	"tech_star_array": "周天星斗大阵",
	"tech_spatial_storage": "奇门须弥空间储藏",
	"tech_airship_dao": "仙舟星象通鉴",
	"tech_tribulation_seal": "九天渡劫护道印",
	"tech_bloodline_pool": "真龙洗血锻骨术",
	"tech_blood_totem": "万族返祖图腾阵",
	"tech_war_totem": "蛮荒战魂图腾术",
	"tech_origin_stele": "大帝辟经悟道碑",
	"tech_dragon_sanctuary": "祖龙归宗圣殿法",
	"tech_mortal_guild": "九州行会商律",
	"tech_heavy_armor": "百锻玄铁重甲术",
	"tech_blackpowder": "黑火药霹雳配方",
	"tech_siege_engines": "墨家攻城机关术",
	"tech_grand_charter": "天子特许市舶司",
}

func get_res_cn(key: String) -> String:
	return String(RES_CN_NAMES.get(key, key))

func get_tech_cn(key: String) -> String:
	return String(TECH_CN_NAMES.get(key, key))
const CATACLYSMS := CataclysmData.CATACLYSMS
const CATACLYSM_SEQUENCE := CataclysmData.CATACLYSM_SEQUENCE
const WILD_SITES := CataclysmData.WILD_SITES
const BEAST_TIERS := AlchemyFlameData.BEAST_TIERS
const ALCHEMY_RECIPES := AlchemyFlameData.ALCHEMY_RECIPES
const ORDERED_RECIPE_IDS := AlchemyFlameData.ORDERED_RECIPE_IDS
const HEAVENLY_FLAMES := AlchemyFlameData.HEAVENLY_FLAMES
const ORDERED_FLAME_IDS := AlchemyFlameData.ORDERED_FLAME_IDS
const CAVE_TEMPLATES := WorldEncountersData.CAVE_TEMPLATES
const SECT_TIERS := WorldEncountersData.SECT_TIERS
const SECT_CATALOG := WorldEncountersData.SECT_CATALOG
var SECT_UNIVERSE: Array[Dictionary] = SectUniverseData.get_all_fixed_sects()

func get_era(era_id: int) -> Dictionary:
	var idx := clampi(era_id, 0, ERAS.size() - 1)
	return ERAS[idx]

func get_ascension_path(path_id: String) -> Dictionary:
	return ASCENSION_PATHS.get(path_id, {})

func get_building(building_id: String) -> Dictionary:
	return BUILDINGS.get(building_id, {})

func get_road_type(road_id: String) -> Dictionary:
	return ROAD_TYPES.get(road_id, {})

func get_buildings_by_tier(tier: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var match_tiers: Array[String] = []
	match tier:
		"all":
			match_tiers = ["village", "town", "city", "cave_mansion", "sect"]
		"mortal":
			match_tiers = ["village", "town"]
		"outer":
			match_tiers = ["city", "cave_mansion"]
		"inner":
			match_tiers = ["sect"]
		_:
			match_tiers = [tier]
	for bid in ORDERED_BUILDING_IDS:
		var b: Dictionary = BUILDINGS.get(bid, {})
		if String(b.get("tier", "")) in match_tiers:
			result.append(b)
	return result

func get_buildings_by_tier_and_category(tier: String, category: String) -> Array[Dictionary]:
	var tier_list := get_buildings_by_tier(tier)
	if category == "all" or category.is_empty():
		return tier_list
	var result: Array[Dictionary] = []
	for b in tier_list:
		if String(b.get("category", "")) == category:
			result.append(b)
	return result

func get_card(card_id: String) -> Dictionary:
	for c in CARDS:
		if c.id == card_id:
			return c
	return {}

func get_cards_filtered(cost_filter: int = -1, camp_filter: String = "all") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for c in CARDS:
		if cost_filter > 0 and int(c.cost) != cost_filter:
			continue
		if camp_filter != "all" and c.camp != camp_filter:
			continue
		result.append(c)
	return result

func get_realm(realm_id: String) -> Dictionary:
	return RealmData.get_realm(realm_id)

func get_sub_stage_name(realm_id: String, sub_idx: int) -> String:
	return RealmData.get_sub_stage_name(realm_id, sub_idx)

func get_qi_requirement(realm_id: String, sub_idx: int) -> float:
	return RealmData.get_qi_requirement(realm_id, sub_idx)

func get_alchemy_recipe(recipe_id: String) -> Dictionary:
	return ALCHEMY_RECIPES.get(recipe_id, {})

func get_flame(flame_id: String) -> Dictionary:
	return HEAVENLY_FLAMES.get(flame_id, {})

func get_beast_tier(tier: int) -> Dictionary:
	return BEAST_TIERS.get(tier, {})

func get_wild_site(site_id: String) -> Dictionary:
	return WILD_SITES.get(site_id, {})

func get_cataclysm(cataclysm_id: String) -> Dictionary:
	return CATACLYSMS.get(cataclysm_id, {})

func evaluate_deck_synergies(deck_ids: Array) -> Dictionary:
	return SynergySystem.evaluate(deck_ids)

func evaluate_disciple(disciple: Dictionary, insight_bonus: float = 0.0) -> Dictionary:
	return ProdigySystem.evaluate(disciple, insight_bonus)

func evaluate_dao_evolution(race_weights: Dictionary) -> Dictionary:
	return DaoEvolutionSystem.evaluate(race_weights)

func evaluate_fengshui(buildings: Array, radius: int = 2, roads: Dictionary = {}) -> Dictionary:
	return FengshuiSystem.evaluate(buildings, radius, roads)

func preview_fengshui_at(building_id: String, grid_pos: Vector2i, buildings: Array, radius: int = 2) -> Array[Dictionary]:
	return FengshuiSystem.preview_at(building_id, grid_pos, buildings, radius)

func calculate_monthly_qi_gain(res: Dictionary, sect_aura: float, season: String, buildings: Array, equipped_cards: Array, has_sect_camp: bool = false, lecture_aura: bool = false) -> Dictionary:
	return CultivationSystem.calculate_monthly_qi_gain(res, sect_aura, season, buildings, equipped_cards, has_sect_camp, lecture_aura)

func calculate_breakthrough_breakdown(res: Dictionary, pill_id: String, sect_aura: float, use_flame_pill: bool = false, extra_card_bonus: float = 0.0) -> Dictionary:
	return CultivationSystem.calculate_breakthrough_breakdown(res, pill_id, sect_aura, use_flame_pill, extra_card_bonus)

func check_body_temper_eligibility(res: Dictionary, core_tier: int, buildings: Array) -> Dictionary:
	return CultivationSystem.check_body_temper_eligibility(res, core_tier, buildings)

func get_sect_vault_items(sect: Dictionary) -> Array[Dictionary]:
	return EncounterSystem.get_sect_vault_items(sect)

func get_manual_price(manual_id: String, seed_val: int = 0) -> Dictionary:
	if ProdigyData.MANUALS.has(manual_id):
		return ProdigyData.get_manual_price(manual_id)
	return ManualRegistry.get_manual_price(manual_id, seed_val)

func get_all_manuals_for_seed(seed_val: int = 0) -> Dictionary:
	return ManualRegistry.get_all_manuals(seed_val)

func get_manual_data(manual_id: String, seed_val: int = 0) -> Dictionary:
	if manual_id.is_empty():
		return {}
	return ManualRegistry.get_manual(manual_id, seed_val)

func generate_sect_universe(seed_val: int = 0) -> Array[Dictionary]:
	return SectGenerator.generate_universe(seed_val, ManualRegistry.get_all_manuals(seed_val))

func get_sect_roster_for_sect(sect: Dictionary, seed_val: int = 0) -> Array[Dictionary]:
	var existing: Variant = sect.get("roster", [])
	if typeof(existing) == TYPE_ARRAY and not (existing as Array).is_empty():
		var out: Array[Dictionary] = []
		for item in (existing as Array):
			if item is Dictionary:
				out.append(item)
		return out
	return SectRosterSystem.build_roster_for_sect(sect, seed_val, ManualRegistry.get_all_manuals(seed_val))

func resolve_manual_vfx(manual_dict: Dictionary) -> Dictionary:
	return ManualVfxData.resolve_vfx(manual_dict)

func compute_unit_stats(resident: Dictionary, manuals_catalog: Dictionary = {}) -> Dictionary:
	return RealmStatsSystem.compute_unit_stats(resident, manuals_catalog)

func get_cave_biome(biome_id: String) -> Dictionary:
	return CaveWorldsData.get_biome(biome_id)

func get_ancient_cave_biomes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for k in CaveWorldsData.CAVE_WORLDS.keys():
		var b: Variant = CaveWorldsData.CAVE_WORLDS[k]
		if b is Dictionary and bool((b as Dictionary).get("is_ancient_cave", false)):
			out.append((b as Dictionary))
	return out

func get_recipe_price(recipe_id: String) -> Dictionary:
	return ProdigyData.get_recipe_price(recipe_id)

func preview_manual_fit(resident: Dictionary, manual_id: String) -> Dictionary:
	return ProdigySystem.preview_manual_fit(resident, manual_id)

func get_random_events_pool() -> Array[Dictionary]:
	return RandomEventsData.EVENTS
