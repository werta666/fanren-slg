extends Node
## Autoload: GameState (v4)
## Runtime simulation state for Wangu Xiantu: real 4s/month 4-season calendar,
## unified residents roster with family genetics, 16-realm cultivation & breakthroughs,
## stage-gated caves/sects/flames, alchemy/beast-core tempering, and real harvest delivery.

const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const ProdigySystem := preload("res://scripts/systems/prodigy_system.gd")
const CultivationSystem := preload("res://scripts/systems/cultivation_system.gd")
const GeneticsSystem := preload("res://scripts/systems/genetics_system.gd")
const EncounterSystem := preload("res://scripts/systems/encounter_system.gd")
const ChronicleSystem := preload("res://scripts/systems/chronicle_system.gd")
const WorldGeneratorScript := preload("res://scripts/world/world_generator.gd")
const SaveSystem := preload("res://scripts/systems/save_system.gd")
const EconomyMarketSystem := preload("res://scripts/systems/economy_market_system.gd")
const ThreatRaidSystem := preload("res://scripts/systems/threat_raid_system.gd")
const AuraFieldSystem := preload("res://scripts/systems/aura_field_system.gd")
const CharacterDramaSystem := preload("res://scripts/systems/character_drama_system.gd")
const MasterApprenticeSystem := preload("res://scripts/systems/master_apprentice_system.gd")
const SectPoliticsSystem := preload("res://scripts/systems/sect_politics_system.gd")
const InnerDemonSystem := preload("res://scripts/systems/inner_demon_system.gd")
const EconomySinkSystem := preload("res://scripts/systems/economy_sink_system.gd")
const EventChainEngine := preload("res://scripts/systems/event_chain_engine.gd")
const LivingWorldAI := preload("res://scripts/systems/living_world_ai.gd")
const CaveWorldSystem := preload("res://scripts/systems/cave_world_system.gd")
const ManualRegistry := preload("res://scripts/systems/manual_registry.gd")
const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const SectRosterData := preload("res://scripts/data/sect_roster_data.gd")
const SectRosterSystem := preload("res://scripts/systems/sect_roster_system.gd")
const SectGenerator := preload("res://scripts/systems/sect_generator.gd")
const RealmStatsSystem := preload("res://scripts/systems/realm_stats_system.gd")
const WorldAtlasData := preload("res://scripts/data/world_atlas_data.gd")
const WorldTravelSystem := preload("res://scripts/systems/world_travel_system.gd")
const RegionTradeSystem := preload("res://scripts/systems/region_trade_system.gd")
const RegionAuctionSystem := preload("res://scripts/systems/region_auction_system.gd")
const SectTournamentSystem := preload("res://scripts/systems/sect_tournament_system.gd")
const FogOfWarScript := preload("res://scripts/systems/fog_of_war_system.gd")
const WorldEncountersData := preload("res://scripts/data/world_encounters_data.gd")
const VillageOriginSystem := preload("res://scripts/systems/village_origin_system.gd")
const SiegeCampaignSystem := preload("res://scripts/systems/siege_campaign_system.gd")
const MortalMilitaryData := preload("res://scripts/data/mortal_military_data.gd")
const SiegeWorldGeneratorScript := preload("res://scripts/world/siege_world_generator.gd")

signal resources_changed(resources: Dictionary)
signal calendar_changed(year: int, month: int, season: String, month_progress: float)
signal day_changed(year: int, month: int, day: int, season: String)
signal skip_summary_ready(summary: Dictionary)
signal month_passed(year: int, month: int)
signal year_passed(year: int)
signal era_changed(new_era: int, era_info: Dictionary)
signal ascension_triggered(available_paths: Array[String])
signal ascension_chosen(path_id: String, path_data: Dictionary)
signal building_placed(building: Dictionary)
signal building_updated(building: Dictionary)
signal building_removed(uid: int, grid_pos: Vector2i)
signal building_selected(building: Dictionary)
signal build_blueprint_selected(building_id: String)
signal roads_changed()
signal road_progress_changed()
signal fengshui_overlay_toggled(enabled: bool)
signal fengshui_updated(fengshui_info: Dictionary)
signal deck_changed(owned_ids: Array[String], equipped_ids: Array[String], synergy_info: Dictionary)
signal card_drawn(card: Dictionary, is_new: bool)
signal inventory_changed()
signal residents_changed(residents: Array[Dictionary])
signal disciples_changed(disciples: Array[Dictionary])
signal family_event(event_type: String, text: String)
signal auto_settings_changed(settings: Dictionary)
signal display_settings_changed(settings: Dictionary)
signal visitors_changed(visitors: Array[Dictionary])
signal dao_evolution_changed(dao_info: Dictionary)
signal cataclysm_countdown_changed(progress: float, next_cataclysm_id: String, seconds_left: float)
signal cataclysm_triggered(cataclysm_id: String, cataclysm_data: Dictionary)
signal cataclysm_resolved(cataclysm_id: String, choice_id: String, outcome_text: String)
signal combat_requested(site_id: String, site_data: Dictionary)
signal combat_supply_tick(ok: bool, consumed: Dictionary)
signal combat_finished(site_id: String, victory: bool, rewards: Dictionary)
signal expeditions_changed(list: Array[Dictionary])
signal militia_mode_changed(mode: String)
signal story_state_changed()
signal siege_updated(siege: Dictionary)
signal expedition_finished(report: Dictionary)
signal random_event_triggered(event_data: Dictionary)
signal skill_cast(skill_id: String, skill_name: String, dao_name: String)
signal atmosphere_changed(blood_intensity: float, dearth_intensity: float)
signal chronicles_updated(entries: Array[Dictionary])
signal speed_changed(speed: int)
signal harvest_delivered(res_type: String, amount: float, grid_pos: Vector2i)
signal caves_changed(caves: Array[Dictionary])
signal encounter_prompted(enc: Dictionary)
signal cave_dispatch_requested(cave_uid: int, explorer_uid: int)
signal cave_return_requested(explorer_uid: int)
signal cave_world_entered(world: Dictionary)
signal cave_world_exited(world_id: String)
signal world_atlas_changed()
signal region_world_entered(region_data: Dictionary)
signal region_world_exited()
signal siege_world_entered(siege_ctx: Dictionary)
signal siege_world_exited()
signal affiliation_changed(sect: Dictionary)
signal affiliations_changed(sects: Array[Dictionary])
signal subordinate_sects_changed(sub_sects: Array[Dictionary])
signal sects_universe_changed()
signal suzerain_punitive_raid(sect: Dictionary)
signal beast_raid_triggered(raid_info: Dictionary)
signal npc_settlements_changed(settlements: Array[Dictionary])
signal fog_updated()
signal neighbor_discovered(settlement: Dictionary)
signal neighbor_contact_established(settlement: Dictionary)
signal neighbor_envoy_requested(neighbor_uid: int, resident_uid: int)
signal resident_order_changed(uid: int, order: String)
signal flames_changed(flames: Array[String])
signal immortal_realm_unlocked(ascender_name: String)
signal meadow_expanded(previous: Rect2i)
signal custom_vein_spawned(vein: Dictionary)
signal saved_bases_changed(bases: Array[Dictionary])
signal log_message(text: String, tone: String)
signal climate_changed(weather_id: String, ambient_temp: float)

const MAX_EQUIPPED_CARDS := 8
const MAX_AFFILIATED_SECTS := 2
const CULTIVATOR_ORDER_LABELS := {
	"idle": "待命",
	"meditate": "打坐吐纳",
	"seclude": "闭关冲关",
	"study": "参悟功法",
	"brew": "驻炉炼丹",
	"craft": "画符温器",
	"sword_patrol": "御剑巡山",
	"build": "协助营建",
	"explore_cave": "探洞寻宝",
	"heal_patients": "悬壶行医",
}
const VALID_CULTIVATOR_ORDERS := ["idle", "meditate", "seclude", "study", "brew", "craft", "sword_patrol", "explore_cave", "heal_patients"]
const SECONDS_PER_DAY := 1.0
const DAYS_PER_MONTH := 30
const SECONDS_PER_MONTH := 30.0
const MAX_SKIP_DAYS := 360
const DEFAULT_MAP_SIZE := 1024
const ALLOWED_MAP_SIZES := [512, 1024, 2048, 4096]
const BASE_STORAGE_CAPS: Dictionary = {
	"grain": 400.0,
	"wood": 350.0,
	"stone": 300.0,
	"coal": 250.0,
	"iron": 200.0,
	"herb": 200.0,
	"silver": 2000.0,
	"spirit_stone": 350.0,
	"spirit_jade": 80.0,
}
const STORAGE_CLAMP_KEYS: Array[String] = [
	"grain", "wood", "stone", "iron", "coal", "herb", "silver", "spirit_stone", "spirit_jade",
]
const RAW_GATHER_BUILDINGS := [
	"hut", "farm", "lumber", "coal_pit", "mine", "herb_garden", "ancient_tree", "brick_house",
	"lumber_mill", "waterwheel_farm", "city_granary", "deep_coal_mine", "iron_foundry_mine",
	"spirit_timber_yard", "immortal_herb_terrace", "spirit_vein_mine",
]
const INT_RESOURCE_KEYS := [
	"population", "pop_cap", "pill", "talisman_guard", "talisman_thunder",
	"talisman_swift", "talisman_spirit", "talisman_breach", "talisman_heal", "talisman_soul",
	"beast_blood", "demon_core_1", "demon_core_2", "demon_core_3",
	"pill_juqi", "pill_zhuji", "pill_jiejin", "pill_huaying", "pill_xisui", "pill_dujie", "flame_pills",
]

var map_size: int = DEFAULT_MAP_SIZE
var valley_center: Vector2i = Vector2i(512, 512)
var meadow: WorldGeneratorScript
var fog_of_war: FogOfWarScript = FogOfWarScript.new()
var modified_resources: Dictionary = {}
var world_seed: int = 20261127
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var game_started: bool = false
var sim_speed: int = 1
var elapsed_seconds: float = 0.0
var year: int = 1
var month: int = 3
var day: int = 1
var month_progress: float = 0.0
var current_weather: String = "clear"
var ambient_temp: float = 9.0
var heat_map: Dictionary = {}
var frost_map: Dictionary = {}
var winter_clothes_active: bool = false
var current_era: int = 0
var ascension_path: String = ""
var ascension_pending: bool = false
var immortal_unlocked: bool = false
var gm_full_map_unlocked: bool = false

var resources: Dictionary = {}
var storage_caps: Dictionary = {}
var buildings: Array[Dictionary] = []
var roads: Dictionary = {}
var fengshui_summary: Dictionary = {}
var owned_card_ids: Array[String] = []
var equipped_card_ids: Array[String] = []
var owned_manuals: Array[String] = []
var owned_pill_recipes: Array[String] = []
var owned_artifact_blueprints: Array[String] = []
var artifact_inventory: Dictionary = {}
var unlocked_techs: Dictionary = {}
var unlocked_body_schools: Array[String] = []
var auto_job_priority: String = "balanced"
var synergy_state: Dictionary = {}
var residents: Array[Dictionary] = []
var disciples: Array[Dictionary] = []
var auto_settings: Dictionary = {}
var pending_visitors: Array[Dictionary] = []
var npc_settlements: Array[Dictionary] = []
var race_weights: Dictionary = {}
var dao_evolution: Dictionary = {}

var active_caves: Array[Dictionary] = []
var active_cave_dispatches: Dictionary = {}
var cave_outposts: Dictionary = {}
var active_cave_world: Dictionary = {}
var affiliated_sects: Array[Dictionary] = []
var affiliated_sect: Dictionary = {}
var sects_universe: Array[Dictionary] = []
var subordinate_sects: Array[Dictionary] = []
var sect_ranks: Dictionary = {}
var sect_contrib: Dictionary = {}
var sect_npc_states: Dictionary = {}
var pending_encounter: Dictionary = {}
var aura_field: Dictionary = {}
var active_situations: Array[Dictionary] = []
var completed_chains: Array[String] = []
var neighbor_relations: Dictionary = {}
var discovered_flames: Array[String] = []
var militia_mode: String = "patrol"
var qi_era_awakened: bool = false
var starter_manual_found: bool = false
var sect_patronage: Dictionary = {}
var underground_tomb: Dictionary = {}
var village_route: String = "undecided"
var active_siege: Dictionary = {}
var active_siege_world: Dictionary = {}
var conquered_targets: Dictionary = {}
var empower_cooldown_months: int = 12
var sect_envoy_cooldown_months: int = 18
var _beast_raid_cooldown_months: int = 18
var _punitive_wars: Array[Dictionary] = []
var _labor_warn_months: Dictionary = {}

var cataclysm_index: int = 0
var cataclysm_timer: float = 0.0
var cataclysm_interval: float = 180.0
var active_cataclysm_id: String = ""
var blood_intensity: float = 0.0
var dearth_intensity: float = 0.0
var cleared_sites: Array[String] = []
var active_expeditions: Array[Dictionary] = []
var era_pace_mult: float = 1.0
var era_milestone_years: int = 0
var default_manual_templates: Dictionary = {"sword": "", "body": "", "alchemy": "", "general": ""}
var card_decree_cooldowns: Dictionary = {}
var recent_event_ids: Array[String] = []
var delayed_followups: Array[Dictionary] = []
var _random_event_cooldown_months: int = 5
var market_price_pressure: Dictionary = {}
var trade_stall_orders: Dictionary = {}
var chronicles: Array[Dictionary] = []
var stats_harvested: Dictionary = {}
var selected_building_uid: int = -1
var selected_build_id: String = ""
var fengshui_overlay_enabled: bool = false

var _month_accum: float = 0.0
var _day_accum: float = 0.0
# Only batch presentation signals. Balances and resident data change immediately.
var _settling_calendar: bool = false
var _calendar_roster_dirty: bool = false
var _next_uid: int = 1
var _next_cave_uid: int = 1
var _visitor_cooldown_days: int = 15
var _fast_forwarding: bool = false
var _skip_stop_flag: bool = false
var _skip_stop_reason: String = ""
var _skip_events: Array[String] = []
var _last_cap_warn_day: Dictionary = {}
var triggered_card_bonuses: Dictionary = {}
var custom_veins: Array[Dictionary] = []
var saved_bases: Array[Dictionary] = []
var military_squads: Array[Dictionary] = []
var active_squad_id: int = -1
var unlocked_regions: Dictionary = {}
var active_travels: Array[Dictionary] = []
var region_market_states: Dictionary = {}
var active_region_world: Dictionary = {}
var manual_fragments: Dictionary = {}
var last_tournament_total_months: int = -100

signal squads_changed(squads: Array)

var _npc_tick_task_id: int = -1
var _npc_tick_mutex: Mutex = Mutex.new()
var _npc_tick_result: Dictionary = {}
var _fps_layer: CanvasLayer = null
var _fps_label: Label = null
var _fps_accum: float = 0.0

func _ready() -> void:
	_init_fps_overlay()
	load_and_apply_display_settings()
	chronicles = ChronicleSystem.load_entries()
	if not game_started:
		_init_defaults(20261127)

func _exit_tree() -> void:
	_cancel_pending_npc_tick()

func _cancel_pending_npc_tick() -> void:
	if _npc_tick_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_npc_tick_task_id)
		_npc_tick_task_id = -1
	_npc_tick_mutex.lock()
	_npc_tick_result = {}
	_npc_tick_mutex.unlock()

func _init_fps_overlay() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_fps_layer = CanvasLayer.new()
	_fps_layer.layer = 120
	_fps_layer.name = "FpsOverlayLayer"
	_fps_label = Label.new()
	_fps_label.name = "LblFpsCounter"
	_fps_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_label.anchor_left = 1.0
	_fps_label.anchor_right = 1.0
	_fps_label.offset_left = -96.0
	_fps_label.offset_top = 71.0
	_fps_label.offset_right = -10.0
	_fps_label.offset_bottom = 91.0
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.add_theme_font_size_override("font_size", 12)
	_fps_label.add_theme_color_override("font_color", Color(0.55, 0.92, 0.65, 0.95))
	_fps_label.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08, 0.92))
	_fps_label.add_theme_constant_override("outline_size", 3)
	_fps_label.text = "FPS: --"
	_fps_layer.add_child(_fps_label)
	add_child(_fps_layer)

func _process(delta: float) -> void:
	if _fps_label and _fps_label.visible:
		_fps_accum += delta
		if _fps_accum >= 0.25:
			_fps_accum = 0.0
			var cur_fps := Engine.get_frames_per_second()
			_fps_label.text = "FPS: %d" % cur_fps
			var col := Color(0.55, 0.92, 0.65, 0.95) if cur_fps >= 50 else (Color(0.95, 0.80, 0.35, 0.95) if cur_fps >= 30 else Color(0.95, 0.40, 0.35, 0.95))
			_fps_label.add_theme_color_override("font_color", col)

	if _npc_tick_task_id >= 0 and WorkerThreadPool.is_task_completed(_npc_tick_task_id):
		WorkerThreadPool.wait_for_task_completion(_npc_tick_task_id)
		_npc_tick_task_id = -1
		_apply_async_npc_tick_result()

	if not game_started or sim_speed <= 0:
		return
	var dt := delta * float(sim_speed)
	elapsed_seconds += dt
	_day_accum += dt

	if current_era < 3:
		cataclysm_timer = 0.0
		cataclysm_countdown_changed.emit(0.0, "peaceful", -1.0)
	elif active_cataclysm_id.is_empty():
		cataclysm_timer += dt
		var next_id := _get_next_cataclysm_id()
		var pct := clampf(cataclysm_timer / cataclysm_interval, 0.0, 1.0)
		cataclysm_countdown_changed.emit(pct, next_id, maxf(0.0, cataclysm_interval - cataclysm_timer))
		if cataclysm_timer >= cataclysm_interval:
			cataclysm_timer = 0.0
			trigger_next_cataclysm()

	while _day_accum >= SECONDS_PER_DAY:
		_day_accum -= SECONDS_PER_DAY
		_advance_calendar_day()

	month_progress = clampf((float(day - 1) + _day_accum / SECONDS_PER_DAY) / float(DAYS_PER_MONTH), 0.0, 1.0)
	calendar_changed.emit(year, month, get_season(), month_progress)

func get_season() -> String:
	return GameData.SeasonClimateData.get_season_for_month(month)

func start_new_game(seed_val: int = -1, chosen_map_size: int = DEFAULT_MAP_SIZE, neighbor_count: int = 4) -> void:
	_cancel_pending_npc_tick()
	if seed_val < 0:
		seed_val = randi_range(100000, 999999)
	var valid_size := _sanitize_map_size(chosen_map_size)
	_init_defaults(seed_val, valid_size)
	active_siege_world = {}
	game_started = true

	place_building("hut", valley_center + Vector2i(-1, 0), true)
	place_building("farm", valley_center + Vector2i(2, 0), true)

	residents = GeneticsSystem.create_starter_mortals(_next_uid, rng)
	_next_uid += residents.size()
	_sync_disciples_projection()

	# Neighbors remain available through diplomacy until their land is unlocked.
	_spawn_npc_settlements(clampi(neighbor_count, 0, 5))
	_spawn_initial_wild_caves(3)

	_recompute_all()
	fog_updated.emit()
	era_changed.emit(current_era, GameData.get_era(current_era))
	calendar_changed.emit(year, month, get_season(), 0.0)
	day_changed.emit(year, month, day, get_season())
	resources_changed.emit(resources)
	roads_changed.emit()
	deck_changed.emit(owned_card_ids, equipped_card_ids, synergy_state)
	inventory_changed.emit()
	auto_settings_changed.emit(auto_settings)
	visitors_changed.emit(pending_visitors)
	npc_settlements_changed.emit(npc_settlements)
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	dao_evolution_changed.emit(dao_evolution)
	caves_changed.emit(active_caves)
	affiliation_changed.emit(affiliated_sect)
	affiliations_changed.emit(affiliated_sects)
	flames_changed.emit(discovered_flames)
	atmosphere_changed.emit(blood_intensity, dearth_intensity)
	log_message.emit("山河大世 %d×%d · 四周迷雾笼罩，请框选门人右键派遣探索周边，驱散迷雾后方可修路营建与寻访邻邦（种子 %d）。" % [map_size, map_size, world_seed], "gold")

func _sanitize_map_size(sz: int) -> int:
	if sz in ALLOWED_MAP_SIZES:
		return sz
	if sz <= 512:
		return 512
	if sz <= 1024:
		return 1024
	if sz <= 2048:
		return 2048
	return 4096

func _init_defaults(seed_val: int, chosen_size: int = DEFAULT_MAP_SIZE) -> void:
	map_size = _sanitize_map_size(chosen_size)
	valley_center = Vector2i(map_size / 2, map_size / 2)
	world_seed = seed_val
	rng = RandomNumberGenerator.new()
	rng.seed = world_seed
	sim_speed = 1
	elapsed_seconds = 0.0
	year = 1
	month = 3
	day = 1
	month_progress = 0.0
	current_weather = "clear"
	ambient_temp = 9.0
	heat_map = {}
	frost_map = {}
	winter_clothes_active = false
	current_era = 0
	meadow = WorldGeneratorScript.new(world_seed, map_size, current_era)
	fog_of_war = FogOfWarScript.new()
	fog_of_war.reset(map_size)
	fog_of_war.reveal_circle(valley_center, FogOfWarScript.INITIAL_VALLEY_RADIUS, true)
	modified_resources = {}
	ascension_path = ""
	ascension_pending = false
	immortal_unlocked = false
	gm_full_map_unlocked = false
	_month_accum = 0.0
	_day_accum = 0.0
	_next_uid = 1
	_next_cave_uid = 1
	_visitor_cooldown_days = 65
	_fast_forwarding = false
	_skip_stop_flag = false
	_skip_stop_reason = ""
	_skip_events = []
	_last_cap_warn_day = {}
	triggered_card_bonuses = {}
	custom_veins = []
	saved_bases = [{"name": "主山门", "grid_pos": valley_center}]
	active_squad_id = -1
	military_squads = [
		{"id": 0, "name": "第一战营·先锋", "member_uids": []},
		{"id": 1, "name": "第二战营·护法", "member_uids": []},
		{"id": 2, "name": "第三战营·炼体", "member_uids": []},
		{"id": 3, "name": "第四战营·机动", "member_uids": []},
	]

	resources = {
		"population": 5,
		"pop_cap": 8,
		"water": 40.0,
		"grain": 45.0,
		"wood": 30.0,
		"stone": 15.0,
		"silver": 25.0,
		"iron": 0.0,
		"coal": 10.0,
		"herb": 0.0,
		"spirit_stone": 0.0,
		"spirit_jade": 0.0,
		"pill": 0,
		"talisman_guard": 0,
		"talisman_thunder": 0,
		"talisman_swift": 0,
		"talisman_spirit": 0,
		"talisman_breach": 0,
		"talisman_heal": 0,
		"talisman_soul": 0,
		"beast_blood": 0,
		"demon_core_1": 0,
		"demon_core_2": 0,
		"demon_core_3": 0,
		"pill_juqi": 0,
		"pill_zhuji": 0,
		"pill_jiejin": 0,
		"pill_huaying": 0,
		"pill_xisui": 0,
		"pill_dujie": 0,
		"flame_pills": 0,
		"pangu_bone": 0,
		"pangu_blood": 0,
		"pangu_marrow": 0,
		"morale": 80.0,
		"aura": 0.0,
	}
	stats_harvested = {
		"wood": 0.0,
		"stone": 0.0,
		"iron": 0.0,
		"coal": 0.0,
		"grain": 0.0,
		"herb": 0.0,
		"spirit_stone": 0.0,
		"spirit_jade": 0.0,
	}
	storage_caps = BASE_STORAGE_CAPS.duplicate(true)
	buildings = []
	roads = {}
	owned_card_ids = ["c1", "c2"]
	equipped_card_ids = ["c1", "c2"]
	owned_manuals = []
	owned_pill_recipes = []
	owned_artifact_blueprints = []
	artifact_inventory = {}
	unlocked_techs = {}
	unlocked_body_schools = []
	auto_job_priority = "balanced"
	residents = []
	disciples = []
	auto_settings = {
		"auto_heal": false,
		"auto_rest": true,
		"auto_romance": true,
		"auto_induct": false,
		"auto_cultivator_ai": true,
		"auto_accept_visitors": false,
		"auto_sect_diplomacy": false,
		"auto_assign_manual": true,
		"spirit_stone_boost": true,
	}
	default_manual_templates = {"sword": "", "body": "", "alchemy": "", "general": ""}
	era_pace_mult = 1.0
	active_expeditions = []
	unlocked_regions = {}
	active_travels = []
	region_market_states = {}
	active_region_world = {}
	manual_fragments = {}
	last_tournament_total_months = -100
	card_decree_cooldowns = {}
	recent_event_ids = []
	delayed_followups = []
	_random_event_cooldown_months = rng.randi_range(4, 9)
	market_price_pressure = {}
	trade_stall_orders = _build_default_trade_stall_orders()
	pending_visitors = []
	npc_settlements = []
	race_weights = {"human": 0.0, "yao": 0.0, "demon": 0.0, "ghost": 0.0}
	active_caves = []
	active_cave_dispatches = {}
	cave_outposts = {}
	active_cave_world = {}
	affiliated_sects = []
	affiliated_sect = {}
	sects_universe = []
	subordinate_sects = []
	sect_ranks = {}
	sect_contrib = {}
	sect_npc_states = {}
	_ensure_sects_universe()
	pending_encounter = {}
	aura_field = {}
	active_situations = []
	completed_chains = []
	neighbor_relations = {}
	discovered_flames = []
	militia_mode = "patrol"
	qi_era_awakened = false
	starter_manual_found = false
	sect_patronage = VillageOriginSystem.default_sect_patronage()
	underground_tomb = VillageOriginSystem.default_underground_tomb(world_seed)
	village_route = "undecided"
	active_siege = {}
	conquered_targets = {}
	empower_cooldown_months = 12
	sect_envoy_cooldown_months = 18
	_beast_raid_cooldown_months = 10
	era_milestone_years = 0
	_punitive_wars = []
	_labor_warn_months = {}
	cataclysm_index = 0
	cataclysm_timer = 0.0
	active_cataclysm_id = ""
	blood_intensity = 0.0
	dearth_intensity = 0.0
	cleared_sites = []
	selected_building_uid = -1
	selected_build_id = ""
	fengshui_overlay_enabled = false
	_recompute_all()

func set_speed(speed: int) -> void:
	if speed <= 0:
		sim_speed = 0
	elif speed <= 1:
		sim_speed = 1
	elif speed <= 2:
		sim_speed = 2
	elif speed <= 4:
		sim_speed = 4
	else:
		sim_speed = 8
	speed_changed.emit(sim_speed)

func select_build_blueprint(building_id: String) -> void:
	selected_build_id = building_id
	build_blueprint_selected.emit(building_id)

func select_building(uid: int) -> void:
	selected_building_uid = uid
	var b := get_building_by_uid(uid)
	building_selected.emit(b)

func set_fengshui_overlay(enabled: bool) -> void:
	fengshui_overlay_enabled = enabled
	fengshui_overlay_toggled.emit(enabled)

func can_afford(cost: Dictionary) -> bool:
	for k in cost.keys():
		var need := float(cost[k])
		if float(resources.get(k, 0.0)) < need:
			return false
	return true

func spend_resources(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for k in cost.keys():
		var cur := float(resources.get(k, 0.0))
		var val := cur - float(cost[k])
		if k in INT_RESOURCE_KEYS:
			resources[k] = int(maxf(0.0, round(val)))
		else:
			resources[k] = maxf(0.0, val)
	if not _settling_calendar:
		resources_changed.emit(resources)
	return true

func _warn_storage_cap(res_key: String, cap: float) -> void:
	var cur_day := (year - 1) * 360 + (month - 1) * 30 + day
	var prev_day := int(_last_cap_warn_day.get(res_key, -999))
	if cur_day - prev_day >= 15:
		_last_cap_warn_day[res_key] = cur_day
		log_message.emit("【仓储满溢】%s 已达储量上限（%.0f），多余产出已损耗，请扩建库房！" % [GameData.get_res_cn(res_key), cap], "warn")

func add_resources(delta: Dictionary) -> void:
	for k in delta.keys():
		if not resources.has(k):
			continue
		var d_val := float(delta[k])
		var cur := float(resources.get(k, 0.0))
		var val := cur + d_val
		if k in INT_RESOURCE_KEYS:
			resources[k] = int(maxf(0.0, round(val)))
		elif k == "morale":
			resources[k] = clampf(val, 0.0, 100.0)
		elif d_val > 0.0 and k in STORAGE_CLAMP_KEYS:
			var cap := float(storage_caps.get(k, 999999.0))
			if val > cap:
				val = maxf(cur, cap)
				_warn_storage_cap(String(k), cap)
			resources[k] = maxf(0.0, val)
		else:
			resources[k] = maxf(0.0, val)
	if not _settling_calendar:
		resources_changed.emit(resources)

func is_cell_explored(g: Vector2i) -> bool:
	return fog_of_war != null and fog_of_war.is_explored(g)

func is_cell_visible(g: Vector2i) -> bool:
	return fog_of_war != null and fog_of_war.is_visible(g)

func get_cell_fog_state(g: Vector2i) -> int:
	return fog_of_war.get_state(g) if fog_of_war != null else FogOfWarScript.STATE_UNEXPLORED

func reveal_fog_around(center: Vector2i, radius: int, mark_visible: bool = true) -> Array[Vector2i]:
	if fog_of_war == null:
		return []
	var prev_ver := fog_of_war.version
	var newly := fog_of_war.reveal_circle(center, radius, mark_visible)
	if not newly.is_empty():
		_check_fog_discoveries(newly)
	if fog_of_war.version != prev_ver:
		fog_updated.emit()
	return newly

func update_fog_vision(unit_sources: Array[Dictionary] = []) -> void:
	if fog_of_war == null:
		return
	var prev_ver := fog_of_war.version
	var sources: Array[Dictionary] = [{"grid_pos": valley_center, "radius": 10}]
	for b in buildings:
		if not is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		var rad := FogOfWarScript.WATCH_BUILDING_RADIUS if (bid in ["city_bell_tower", "sect_stargaze_tower", "cave_guard_formation", "sect_thunder_tower", "sect_sword_terrace"]) else FogOfWarScript.BUILDING_RADIUS
		sources.append({"grid_pos": b.get("grid_pos", valley_center), "radius": rad})
	for us in unit_sources:
		sources.append(us)
	var newly := fog_of_war.rebuild_visible(sources)
	if not newly.is_empty():
		_check_fog_discoveries(newly)
	if fog_of_war.version != prev_ver:
		fog_updated.emit()

func has_resource_obstacle(g: Vector2i) -> bool:
	if modified_resources.has(g):
		return not bool(modified_resources[g].depleted)
	for vein in custom_veins:
		if vein.grid_pos == g:
			return not bool(vein.get("depleted", false))
	return not meadow.resource_kind_at(g).is_empty()

func plot_block_reason(g: Vector2i, ignore_uid: int = -1, allow_unexplored: bool = false) -> String:
	if g.x < 0 or g.x >= map_size or g.y < 0 or g.y >= map_size:
		return "超出天下疆界"
	if not allow_unexplored and not is_cell_explored(g):
		return "迷雾未散，请先派门人探索此地后再修路营建"
	if meadow != null:
		var cell := meadow.sample_cell(g.x, g.y)
		if not bool(cell.get("walkable", true)):
			return "此处为水域或险峰，无法建造"
	if has_resource_obstacle(g):
		return "选中村民，右键采尽石块或草木后再建造"
	var owner := get_building_at(g)
	if not owner.is_empty() and int(owner.uid) != ignore_uid:
		return "该地块已有建筑"
	for cave in active_caves:
		if cave.grid_pos == g:
			return "该地块有洞府入口"
	if g == meadow.hermit_pos or meadow.site_positions.find_key(g) != null:
		return "该地块有遗迹"
	for settlement in npc_settlements:
		var pos: Vector2i = settlement.grid_pos
		if settlement.stance == "annexed":
			continue
		if g in GameData.PlacementValidator.get_npc_settlement_footprint(pos):
			return "该地块已有聚落"
		for sat in settlement.buildings:
			if g in GameData.PlacementValidator.get_footprint(sat.id, pos + sat.offset):
				return "该地块已有聚落"
	return ""

func _footprint_block_reason(bid: String, origin: Vector2i, sprite: String, ignore_uid: int = -1, check_clearance: bool = true) -> String:
	for fp in GameData.PlacementValidator.get_footprint(bid, origin, sprite):
		var reason := plot_block_reason(fp, ignore_uid)
		if not reason.is_empty():
			return reason
	if check_clearance and GameData.PlacementValidator.is_clearance_blocked(self, bid, origin, sprite, ignore_uid):
		return "距相邻建筑过近，需留出一格空地间隙"
	return ""

func can_place_building(building_id: String, grid_pos: Vector2i) -> Dictionary:
	var cfg := GameData.get_building(building_id)
	if cfg.is_empty():
		return {"ok": false, "reason": "未知建筑类型"}
	if int(cfg.get("unlock_era", 0)) > current_era:
		return {"ok": false, "reason": "需先推进至纪元 %d 解锁" % int(cfg.unlock_era)}
	var tech_req := String(cfg.get("tech_req", ""))
	if not tech_req.is_empty() and not bool(unlocked_techs.get(tech_req, false)):
		return {"ok": false, "reason": "需先由天道卡牌或典籍解锁技艺【%s】" % GameData.get_tech_cn(tech_req)}
	var route_req := String(cfg.get("route_req", ""))
	if not route_req.is_empty() and village_route != route_req:
		return {"ok": false, "reason": "此乃【凡俗重镇】专属营造，须先择定凡俗重镇路线"}
	var reason := _footprint_block_reason(building_id, grid_pos, String(cfg.get("sprite", "")))
	if not reason.is_empty():
		return {"ok": false, "reason": reason}
	if not can_afford(cfg.get("cost", {})):
		return {"ok": false, "reason": "宗门资源不足"}
	return {"ok": true, "reason": ""}

func place_building(building_id: String, grid_pos: Vector2i, free: bool = false, flip_h: bool = false) -> Dictionary:
	var cfg := GameData.get_building(building_id)
	if cfg.is_empty():
		return {}
	if free:
		if not _footprint_block_reason(building_id, grid_pos, String(cfg.get("sprite", ""))).is_empty():
			return {}
	else:
		var check := can_place_building(building_id, grid_pos)
		if not bool(check.ok):
			log_message.emit(check.reason, "warn")
			return {}
		spend_resources(cfg.get("cost", {}))

	var removed_road := false
	for fp in GameData.PlacementValidator.get_footprint(building_id, grid_pos, String(cfg.get("sprite", ""))):
		if roads.erase(fp):
			removed_road = true
	if removed_road:
		roads_changed.emit()

	var uid := _next_uid
	_next_uid += 1
	var b_work: float = float(cfg.get("build_work", 15.0))
	var is_under: bool = not free
	var b := {
		"uid": uid,
		"id": building_id,
		"name": cfg.name,
		"tier": cfg.tier,
		"elem": cfg.elem,
		"race": cfg.race,
		"grid_pos": grid_pos,
		"level": 1,
		"fengshui_bonus": 0.0,
		"active_links": [],
		"under_construction": is_under,
		"build_progress": 0.0 if is_under else b_work,
		"build_total": b_work,
		"assigned_worker_uids": [] as Array[int],
		"crop_id": GameData.CropData.get_default_crop_for_building(building_id) if GameData.CropData.is_crop_building(building_id) else "",
		"heating_active": (int(cfg.get("heat_radius", 0)) > 0 and ambient_temp < 10.0),
		"force_heat": false,
		"flip_h": flip_h,
	}
	buildings.append(b)
	_rebuild_climate_fields()

	if not is_under:
		_apply_race_weight(cfg.race, 12.0)
	_recompute_all()
	building_placed.emit(b)
	if not free:
		AudioManager.play_sfx("ui_click")
		log_message.emit("已划定【%s】工地（施工量 %.0f），等待劳工前往兴建！" % [b.name, b_work], "info")
	else:
		advance_era_if_ready()
	return b

func get_cultivator_build_speed_mult(res: Dictionary) -> float:
	var ord: int = int(RealmData.get_realm(String(res.get("realm", "mortal"))).get("order", 0))
	if ord <= 0:
		return 1.0
	if ord == 1:
		return 1.4
	if ord == 2:
		return 1.8
	if ord == 3:
		return 2.5
	if ord == 4:
		return 3.5
	return 5.0

func advance_building_construction(uid: int, work_amount: float) -> bool:
	if work_amount <= 0.0:
		return false
	var idx := _find_building_idx(uid)
	if idx < 0:
		return false
	var b: Dictionary = buildings[idx]
	if not bool(b.get("under_construction", false)):
		return false
	var total := maxf(1.0, float(b.get("build_total", 15.0)))
	var prog := minf(total, float(b.get("build_progress", 0.0)) + work_amount)
	b["build_progress"] = prog
	if prog >= total:
		b["under_construction"] = false
		var is_upg := bool(b.get("upgrade_in_progress", false))
		var cfg := GameData.get_building(String(b.get("id", "")))
		if is_upg:
			b["level"] = int(b.get("upgrade_target_level", int(b.get("level", 1)) + 1))
			b["upgrade_in_progress"] = false
			b.erase("upgrade_target_level")
			b.erase("upgrade_cost")
		else:
			_apply_race_weight(String(b.get("race", "human")), 12.0)
			if String(b.get("id", "")) in ["sect_main_hall", "immortal_palace", "dragon_sanctuary", "city_yamen", "immortal_abode"]:
				add_saved_base(String(b.get("name", "分坛")), Vector2i(b.get("grid_pos", valley_center)))
			if String(b.get("id", "")) == "mine" and rng.randf() < 0.25:
				add_resources({"spirit_stone": 35.0})
				log_message.emit("矿工掘穿岩层，意外挖出下品灵石脉！灵石 +35", "jade")
		if int(cfg.get("worker_slots", 0)) <= 0:
			var prev_workers: Array = b.get("assigned_worker_uids", []).duplicate()
			b["assigned_worker_uids"] = [] as Array[int]
			for wuid_v in prev_workers:
				var ridx := _find_resident_idx(int(wuid_v))
				if ridx >= 0 and int(residents[ridx].get("assigned_building_uid", -1)) == uid:
					residents[ridx]["assigned_building_uid"] = -1
		buildings[idx] = b
		_recompute_all()
		building_updated.emit(b)
		residents_changed.emit(residents)
		AudioManager.play_sfx("build_place")
		if is_upg:
			log_message.emit("【%s】升星完工，晋至 %d 星！产能、库容与定员全面提升！" % [String(b.get("name", "建筑")), int(b.level)], "gold")
		else:
			log_message.emit("【%s】竣工落成！" % String(b.get("name", "建筑")), "gold")
		advance_era_if_ready()
	else:
		buildings[idx] = b
		building_updated.emit(b)
	return true

func demolish_building(uid: int, refund_ratio: float = 1.0) -> Dictionary:
	var idx := _find_building_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标建筑"}
	var b: Dictionary = buildings[idx]
	var bid := String(b.get("id", ""))
	var bname := String(b.get("name", "建筑"))
	var pos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
	var cfg := GameData.get_building(bid)
	var base_cost: Dictionary = cfg.get("cost", {})
	var invested: Dictionary = {}
	for ck in base_cost.keys():
		invested[ck] = float(base_cost[ck])
	if is_building_operational(b):
		var lvl := int(b.get("level", 1))
		for l in range(1, lvl):
			invested["wood"] = float(invested.get("wood", 0.0)) + 30.0 * float(l)
			invested["stone"] = float(invested.get("stone", 0.0)) + 30.0 * float(l)
			if current_era >= 2:
				invested["spirit_stone"] = float(invested.get("spirit_stone", 0.0)) + 35.0 * float(l)
	if bool(b.get("upgrade_in_progress", false)):
		var ucost: Dictionary = b.get("upgrade_cost", {})
		for uk in ucost.keys():
			invested[uk] = float(invested.get(uk, 0.0)) + float(ucost[uk])

	var ratio := clampf(refund_ratio, 0.0, 1.0)
	var refund: Dictionary = {}
	for k in invested.keys():
		var amt := snappedf(float(invested[k]) * ratio, 0.1)
		if amt > 0.0:
			refund[k] = amt

	# Unassign any workers bound to this building
	for ridx in range(residents.size()):
		if int(residents[ridx].get("assigned_building_uid", -1)) == uid:
			residents[ridx]["assigned_building_uid"] = -1

	buildings.remove_at(idx)
	if selected_building_uid == uid:
		selected_building_uid = -1

	if not refund.is_empty():
		add_resources(refund)
	_recompute_all()
	building_removed.emit(uid, pos)
	residents_changed.emit(residents)
	AudioManager.play_sfx("ui_click")
	var msg := "已拆除【%s】，按 %d%% 比例返还建材入库。" % [bname, int(round(ratio * 100.0))]
	log_message.emit(msg, "info")
	return {"ok": true, "uid": uid, "grid_pos": pos, "refund": refund, "message": msg}

# ==================== 5-TIER ROADS & WORKER SLOTS ====================

func place_road(road_type: String, grid_pos: Vector2i, free: bool = false) -> Dictionary:
	var rcfg: Dictionary = GameData.get_road_type(road_type)
	if rcfg.is_empty():
		return {"ok": false, "message": "未知道路类型"}
	if not free and current_era < int(rcfg.get("era", 0)):
		return {"ok": false, "message": "需推进至纪元 %d 解锁此阶道路" % int(rcfg.get("era", 0))}
	var reason := plot_block_reason(grid_pos)
	if not reason.is_empty():
		return {"ok": false, "message": reason}
	if roads.has(grid_pos) and String(roads[grid_pos].get("type", "")) == road_type:
		return {"ok": false, "message": "该处已是同阶道路"}
	if not free:
		var cost: Dictionary = rcfg.get("cost", {})
		if not spend_resources(cost):
			return {"ok": false, "message": "铺路建材不足"}

	var work := float(rcfg.get("work", 4.0))
	var rd := {
		"type": road_type,
		"under_construction": not free,
		"progress": work if free else 0.0,
		"total": work,
	}
	roads[grid_pos] = rd
	roads_changed.emit()
	if not free:
		AudioManager.play_sfx("ui_click")
		log_message.emit("规划【%s】待铺路基 (%d, %d)" % [String(rcfg.get("name", road_type)), grid_pos.x, grid_pos.y], "info")
	return {"ok": true, "road": rd, "grid_pos": grid_pos}

func advance_road_construction(grid_pos: Vector2i, work_amount: float) -> bool:
	if work_amount <= 0.0 or not roads.has(grid_pos):
		return false
	var rd: Dictionary = roads[grid_pos]
	if not bool(rd.get("under_construction", false)):
		return false
	var total := maxf(1.0, float(rd.get("total", 4.0)))
	var prog := minf(total, float(rd.get("progress", 0.0)) + work_amount)
	rd["progress"] = prog
	if prog >= total:
		rd["under_construction"] = false
		AudioManager.play_sfx("build_place")
	roads[grid_pos] = rd
	if prog >= total:
		roads_changed.emit()
	else:
		road_progress_changed.emit()
	return true

func demolish_road(grid_pos: Vector2i, refund_ratio: float = 1.0) -> bool:
	if not roads.has(grid_pos):
		return false
	var rd: Dictionary = roads[grid_pos]
	var rcfg: Dictionary = GameData.get_road_type(String(rd.get("type", "")))
	var cost: Dictionary = rcfg.get("cost", {})
	var ratio := clampf(refund_ratio, 0.0, 1.0)
	var refund: Dictionary = {}
	for k in cost.keys():
		var amt := snappedf(float(cost[k]) * ratio, 0.1)
		if amt > 0.0:
			refund[k] = amt
	roads.erase(grid_pos)
	if not refund.is_empty():
		add_resources(refund)
	roads_changed.emit()
	return true

func get_road_speed_mult(grid_pos: Vector2i) -> float:
	if not roads.has(grid_pos):
		return 1.0
	var rd: Dictionary = roads[grid_pos]
	if bool(rd.get("under_construction", false)):
		return 1.0
	var rcfg: Dictionary = GameData.get_road_type(String(rd.get("type", "")))
	return float(rcfg.get("speed_mult", 1.0))

func get_building_worker_capacity(b: Dictionary) -> int:
	var cfg := GameData.get_building(String(b.get("id", "")))
	var base_slots := int(cfg.get("worker_slots", 0))
	if base_slots <= 0:
		return 0
	return base_slots + (maxi(1, int(b.get("level", 1))) - 1)

func assign_worker_to_building(resident_uid: int, bldg_uid: int) -> bool:
	var ridx := _find_resident_idx(resident_uid)
	var bidx := _find_building_idx(bldg_uid)
	if ridx < 0 or bidx < 0:
		return false
	var r: Dictionary = residents[ridx]
	if int(r.get("away_months", 0)) > 0 or String(r.get("health_state", "healthy")) in ["sick", "elderly_frail"]:
		return false
	var b: Dictionary = buildings[bidx]
	var cap := get_building_worker_capacity(b)
	if bool(b.get("under_construction", false)):
		cap = maxi(2, cap)
	# Reject a full destination before releasing the previous job. Check both
	# sides of a repeated assignment so incomplete saves can still be repaired.
	var assigned: Array = b.get("assigned_worker_uids", [])
	var already_here := assigned.has(resident_uid)
	if cap <= 0 or (not already_here and assigned.size() >= cap):
		return false
	if already_here and int(r.get("assigned_building_uid", -1)) == bldg_uid:
		return true
	unassign_worker(resident_uid)
	bidx = _find_building_idx(bldg_uid)
	if bidx < 0:
		return false
	b = buildings[bidx]
	var workers: Array = b.get("assigned_worker_uids", []).duplicate()
	if not workers.has(resident_uid):
		if workers.size() >= cap:
			return false
		workers.append(resident_uid)
	b["assigned_worker_uids"] = workers
	buildings[bidx] = b
	residents[ridx]["assigned_building_uid"] = bldg_uid
	var bid := String(b.get("id", ""))
	if String(residents[ridx].get("realm", "mortal")) == "mortal":
		if bid in ["farm", "waterwheel_farm", "city_granary", "village_dock", "village_sheepfold"]:
			residents[ridx]["job"] = "farmer"
		elif bid in ["lumber", "lumber_mill", "spirit_timber_yard"]:
			residents[ridx]["job"] = "lumber"
		elif bid in ["mine", "coal_pit", "deep_coal_mine", "iron_foundry_mine", "spirit_vein_mine", "village_charcoal_camp"]:
			residents[ridx]["job"] = "miner"
	_sync_disciples_projection()
	building_updated.emit(b)
	residents_changed.emit(residents)
	return true

func unassign_worker(resident_uid: int) -> bool:
	var ridx := _find_resident_idx(resident_uid)
	var changed := false
	if ridx >= 0 and int(residents[ridx].get("assigned_building_uid", -1)) != -1:
		residents[ridx]["assigned_building_uid"] = -1
		changed = true
	for i in range(buildings.size()):
		var workers: Array = buildings[i].get("assigned_worker_uids", [])
		if workers.has(resident_uid):
			var nw := workers.duplicate()
			nw.erase(resident_uid)
			buildings[i]["assigned_worker_uids"] = nw
			building_updated.emit(buildings[i])
			changed = true
	if changed:
		_sync_disciples_projection()
		residents_changed.emit(residents)
	return changed

func find_available_farm(resident_uid: int, from_grid: Vector2i) -> Dictionary:
	var nearest := {}
	var distance := INF
	for b in buildings:
		if b.id not in ["farm", "waterwheel_farm", "city_granary"] or not is_building_operational(b):
			continue
		var workers: Array = b.get("assigned_worker_uids", [])
		if workers.has(resident_uid):
			return b
		if workers.size() >= get_building_worker_capacity(b):
			continue
		var d := from_grid.distance_squared_to(b.grid_pos)
		if d < distance:
			nearest = b
			distance = d
	return nearest

func get_next_auto_assignment(resident_uid: int) -> Dictionary:
	var ridx := _find_resident_idx(resident_uid)
	if ridx < 0:
		return {"type": "idle"}
	var r: Dictionary = residents[ridx]
	if int(r.get("away_months", 0)) > 0 or String(r.get("health_state", "healthy")) in ["sick", "elderly_frail"]:
		return {"type": "idle"}

	# 1. Incomplete building construction sites
	for b in buildings:
		if bool(b.get("under_construction", false)):
			var cap := maxi(2, get_building_worker_capacity(b))
			var workers: Array = b.get("assigned_worker_uids", [])
			if workers.has(resident_uid) or workers.size() < cap:
				return {
					"type": "build",
					"target_uid": int(b.uid),
					"grid_pos": b.get("grid_pos", valley_center),
					"name": String(b.get("name", "工地")),
				}

	# 2. Incomplete road tiles
	for pos_k in roads.keys():
		var rd: Dictionary = roads[pos_k]
		if bool(rd.get("under_construction", false)):
			return {
				"type": "road",
				"grid_pos": pos_k,
				"road_type": String(rd.get("type", "mud")),
			}

	if auto_job_priority != "balanced" and auto_job_priority != "build":
		if auto_job_priority == "grain":
			var farm := find_available_farm(resident_uid, valley_center)
			if not farm.is_empty():
				return {"type": "work", "target_uid": int(farm.uid), "grid_pos": farm.grid_pos, "name": String(farm.get("name", "灵田"))}
		else:
			return {"type": "gather", "res_type": auto_job_priority}

	# 3. Completed buildings needing workers (keep current valid assignment if already assigned)
	var cur_buid := int(r.get("assigned_building_uid", -1))
	if cur_buid >= 0:
		var cb := get_building_by_uid(cur_buid)
		if is_building_operational(cb) and get_building_worker_capacity(cb) > 0:
			return {
				"type": "work",
				"target_uid": cur_buid,
				"grid_pos": cb.get("grid_pos", valley_center),
				"name": String(cb.get("name", "工坊")),
			}

	for b in buildings:
		if not is_building_operational(b):
			continue
		var cap := get_building_worker_capacity(b)
		if cap <= 0:
			continue
		var workers: Array = b.get("assigned_worker_uids", [])
		if workers.size() < cap:
			return {
				"type": "work",
				"target_uid": int(b.uid),
				"grid_pos": b.get("grid_pos", valley_center),
				"name": String(b.get("name", "工坊")),
			}

	return {"type": "idle"}

func get_residents_activity_summary() -> Dictionary:
	var idle_count := 0
	var working_count := 0
	var items: Array[Dictionary] = []
	for r in residents:
		var uid := int(r.get("uid", -1))
		var r_name := String(r.get("name", "无名"))
		var realm_id := RealmData.normalize_realm_id(String(r.get("realm", "mortal")))
		var realm_name := String(RealmData.get_realm(realm_id).get("name", "凡人"))
		var state_tag := "idle"
		var act_text := "空闲待命"

		if int(r.get("away_months", 0)) > 0:
			state_tag = "away"
			act_text = "赴宗进修（余%d月）" % int(r.get("away_months", 0))
		elif String(r.get("health_state", "healthy")) == "sick":
			state_tag = "sick"
			act_text = "卧病休养（%s）" % String(r.get("illness_name", "疾厄"))
		elif String(r.get("health_state", "healthy")) == "elderly_frail":
			state_tag = "elder"
			act_text = "年迈颐养"
		elif int(r.get("assigned_building_uid", -1)) >= 0:
			var b := get_building_by_uid(int(r.get("assigned_building_uid", -1)))
			if not b.is_empty():
				state_tag = "working"
				working_count += 1
				if bool(b.get("under_construction", false)):
					act_text = "施工·%s" % String(b.get("name", "工地"))
				else:
					act_text = "驻守·%s" % String(b.get("name", "建筑"))
			else:
				idle_count += 1
		elif realm_id != "mortal" and String(r.get("cultivator_order", "idle")) != "idle":
			state_tag = "working"
			working_count += 1
			act_text = "仙修·%s" % CULTIVATOR_ORDER_LABELS.get(r.get("cultivator_order"), "修行")
		else:
			idle_count += 1

		items.append({
			"uid": uid,
			"name": r_name,
			"realm_name": realm_name,
			"activity_text": act_text,
			"state_tag": state_tag,
		})

	return {
		"idle_count": idle_count,
		"working_count": working_count,
		"items": items,
	}

func _get_storage_lvl_mult(lvl: int) -> float:
	if lvl <= 1:
		return 1.0
	if lvl == 2:
		return 2.2
	if lvl == 3:
		return 4.0
	return 6.0

func get_building_upgrade_preview(uid: int) -> Dictionary:
	var b := get_building_by_uid(uid)
	if b.is_empty():
		return {"ok": false}
	var lvl := int(b.get("level", 1))
	if lvl >= 3:
		return {"ok": false, "maxed": true, "current_level": lvl}
	var cfg := GameData.get_building(String(b.get("id", "")))
	var cost := {"wood": 30 * lvl, "stone": 30 * lvl, "spirit_stone": 35 * lvl if current_era >= 2 else 0}
	var work_need := snappedf(maxf(8.0, float(cfg.get("build_work", 15.0)) * (0.65 * float(lvl))), 1.0)
	var base_slots := int(cfg.get("worker_slots", 0))
	var cur_slots := (base_slots + (lvl - 1)) if base_slots > 0 else 0
	var next_slots := (base_slots + lvl) if base_slots > 0 else 0
	var def_base := float(cfg.get("defense_power", 0.0))
	return {
		"ok": true,
		"maxed": false,
		"uid": uid,
		"current_level": lvl,
		"next_level": lvl + 1,
		"cost": cost,
		"build_work": work_need,
		"prod_mult_cur": 1.0 + 0.25 * float(lvl - 1),
		"prod_mult_next": 1.0 + 0.25 * float(lvl),
		"worker_slots_cur": cur_slots,
		"worker_slots_next": next_slots,
		"storage_mult_cur": _get_storage_lvl_mult(lvl),
		"storage_mult_next": _get_storage_lvl_mult(lvl + 1),
		"defense_cur": snappedf(def_base * (1.0 + 0.35 * float(lvl - 1)), 0.1),
		"defense_next": snappedf(def_base * (1.0 + 0.35 * float(lvl)), 0.1),
	}

func upgrade_building(uid: int) -> bool:
	var idx := _find_building_idx(uid)
	if idx < 0:
		return false
	var b: Dictionary = buildings[idx]
	if bool(b.get("under_construction", false)) or bool(b.get("upgrade_in_progress", false)):
		log_message.emit("【%s】尚在施工中，竣工后方可升星！" % String(b.get("name", "建筑")), "warn")
		return false
	var lvl := int(b.level)
	if lvl >= 3:
		log_message.emit("【%s】已达三星圆满，无需再升。" % b.name, "warn")
		return false
	var cfg := GameData.get_building(String(b.get("id", "")))
	var cost := {"wood": 30 * lvl, "stone": 30 * lvl, "spirit_stone": 35 * lvl if current_era >= 2 else 0}
	if not spend_resources(cost):
		log_message.emit("升级资源不足！", "warn")
		return false
	var work_need := snappedf(maxf(8.0, float(cfg.get("build_work", 15.0)) * (0.65 * float(lvl))), 1.0)
	b["upgrade_in_progress"] = true
	b["upgrade_target_level"] = lvl + 1
	b["upgrade_cost"] = cost.duplicate()
	b["under_construction"] = true
	b["build_progress"] = 0.0
	b["build_total"] = work_need
	buildings[idx] = b
	_recompute_all()
	building_updated.emit(b)
	AudioManager.play_sfx("ui_click")
	log_message.emit("【%s】启动升至 %d 星改造工程（需施工 %.0f）！" % [b.name, lvl + 1, work_need], "gold")
	return true

func transmute_building(uid: int, target_id: String, free: bool = false) -> bool:
	var idx := _find_building_idx(uid)
	if idx < 0:
		return false
	var b: Dictionary = buildings[idx]
	if not free and (bool(b.get("under_construction", false)) or bool(b.get("upgrade_in_progress", false))):
		log_message.emit("【%s】尚在施工或升星中，竣工后方可原地点化！" % String(b.get("name", "建筑")), "warn")
		return false
	var src_cfg := GameData.get_building(b.id)
	var dst_cfg := GameData.get_building(target_id)
	if dst_cfg.is_empty():
		return false
	var dst_sprite := String(dst_cfg.get("sprite", ""))
	var src_footprint: Array[Vector2i] = GameData.PlacementValidator.get_footprint(
			String(b.get("id", "")), b.grid_pos, String(src_cfg.get("sprite", "")))
	var footprint_grew := false
	for fp in GameData.PlacementValidator.get_footprint(target_id, b.grid_pos, dst_sprite):
		if not src_footprint.has(fp):
			footprint_grew = true
			break
	var reason := _footprint_block_reason(target_id, b.grid_pos, dst_sprite, uid, footprint_grew)
	if not reason.is_empty():
		log_message.emit(reason, "warn")
		return false
	var allowed: Array = src_cfg.get("transmute_to", [])
	if not free and not allowed.has(target_id):
		log_message.emit("【%s】无法原地点化为【%s】。" % [b.name, dst_cfg.name], "warn")
		return false
	if not free:
		var t_cost := {"spirit_stone": 65, "iron": 20}
		if not spend_resources(t_cost):
			log_message.emit("原地点化需灵石 65 + 寒铁 20。", "warn")
			return false
	var old_name: String = b.name
	b["id"] = target_id
	b["name"] = dst_cfg.name
	b["tier"] = dst_cfg.tier
	b["elem"] = dst_cfg.elem
	b["race"] = dst_cfg.race
	buildings[idx] = b
	_apply_race_weight(dst_cfg.race, 22.0)
	_recompute_all()
	building_updated.emit(b)
	AudioManager.play_sfx("transmute")
	log_message.emit("原地点化成功！【%s】保留 %d 星底蕴蜕变为【%s】！" % [old_name, int(b.level), b.name], "gold")
	return true

func get_building_at(grid_pos: Vector2i) -> Dictionary:
	for b in buildings:
		var bid := String(b.get("id", ""))
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		if bpos == grid_pos:
			return b
		var cfg := GameData.get_building(bid)
		var spr := String(cfg.get("sprite", ""))
		if grid_pos in GameData.PlacementValidator.get_footprint(bid, bpos, spr):
			return b
	return {}

func get_building_by_uid(uid: int) -> Dictionary:
	for b in buildings:
		if int(b.uid) == uid:
			return b
	return {}

func _count_completed_buildings() -> int:
	var c := 0
	for b in buildings:
		if not bool(b.get("under_construction", false)):
			c += 1
	return c

func set_era_pace_mult(mult: float) -> void:
	era_pace_mult = clampf(mult, 0.25, 3.0)
	advance_era_if_ready()

func get_era_progress_report() -> Dictionary:
	if current_era >= 4:
		return {
			"current_era": current_era,
			"next_era": 4,
			"year": year,
			"eff_min_year": 0,
			"era_pace_mult": era_pace_mult,
			"tech_done": 1,
			"tech_total": 1,
			"tech_ratio": 1.0,
			"req_tech_ratio": 1.0,
			"pop": int(resources.get("population", 0)),
			"req_pop": 0,
			"buildings": _count_completed_buildings(),
			"req_buildings": 0,
			"spirit_stone": float(resources.get("spirit_stone", 0.0)),
			"req_spirit_stones": 0.0,
			"ready": false,
		}
	var next_era := current_era + 1
	var cur_cfg := GameData.get_era(current_era)
	var next_cfg := GameData.get_era(next_era)
	var core_list: Array = cur_cfg.get("core_buildings", [])
	var tech_total := core_list.size()
	var tech_done := 0
	for bid_v in core_list:
		if _has_building(String(bid_v)):
			tech_done += 1
	var tech_ratio := (float(tech_done) / float(tech_total)) if tech_total > 0 else 1.0
	var req_tech_ratio := float(next_cfg.get("req_tech_ratio", 0.0))
	var base_min_year := float(next_cfg.get("min_year", 0))
	var discount := 0.7 if tech_ratio >= 1.0 else 1.0
	var raw_eff_year := int(ceil(base_min_year * era_pace_mult * discount))
	var max_red := int(floor(float(raw_eff_year) * 0.40))
	var eff_min_year := maxi(0, raw_eff_year - mini(era_milestone_years, max_red))
	var pop := int(resources.get("population", 0))
	var req_pop := int(next_cfg.get("req_pop", 0))
	var bldgs_cnt := _count_completed_buildings()
	var req_bldgs := int(next_cfg.get("req_buildings", 0))
	var ss := float(resources.get("spirit_stone", 0.0))
	var req_ss := 0.0 if village_route == "mortal_town" else float(next_cfg.get("req_spirit_stones", 0.0))
	var ready := (
		year >= eff_min_year
		and tech_ratio >= req_tech_ratio
		and pop >= req_pop
		and bldgs_cnt >= req_bldgs
		and ss >= req_ss
	)
	return {
		"current_era": current_era,
		"next_era": next_era,
		"year": year,
		"eff_min_year": eff_min_year,
		"milestone_years": mini(era_milestone_years, max_red),
		"era_pace_mult": era_pace_mult,
		"tech_done": tech_done,
		"tech_total": tech_total,
		"tech_ratio": tech_ratio,
		"req_tech_ratio": req_tech_ratio,
		"pop": pop,
		"req_pop": req_pop,
		"buildings": bldgs_cnt,
		"req_buildings": req_bldgs,
		"spirit_stone": ss,
		"req_spirit_stones": req_ss,
		"ready": ready,
	}

func add_era_milestone_reduction(years_delta: int, reason: String = "") -> void:
	if current_era >= 4 or years_delta <= 0:
		return
	era_milestone_years += years_delta
	if not reason.is_empty():
		log_message.emit("【纪元破壁】%s，下一纪元演进提前 %d 年！" % [reason, years_delta], "gold")
	advance_era_if_ready()

func advance_era_if_ready() -> bool:
	if current_era >= 4:
		return false
	var rep := get_era_progress_report()
	if not bool(rep.get("ready", false)):
		return false
	return _set_era(current_era + 1)

func force_advance_era() -> bool:
	if current_era >= 4:
		return false
	return _set_era(current_era + 1)

func _set_era(new_era: int) -> bool:
	current_era = clampi(new_era, 0, 4)
	era_milestone_years = 0
	var era_info := GameData.get_era(current_era)
	AudioManager.play_sfx("era_gong")
	era_changed.emit(current_era, era_info)
	var msg := "步入【%s · %s】，宗门气象焕然一新！" % [era_info.badge, era_info.name]
	if current_era == 1 and active_caves.is_empty():
		trigger_cave_spawn(true)
	log_message.emit(msg, "gold")
	_note_skip_major("纪元更迭", msg)
	if current_era == 2 and ascension_path.is_empty() and not ascension_pending:
		ascension_pending = true
		ascension_triggered.emit(["vassal", "vein", "hermit", "abyss"])
		_note_skip_major("入仙奇遇抉择", "步入纪元2，触发四选一入仙道路抉择")
	return true

func choose_ascension_path(path_id: String) -> void:
	var p := GameData.get_ascension_path(path_id)
	if p.is_empty():
		return
	ascension_path = path_id
	ascension_pending = false
	add_resources(p.get("bonus_resources", {}))
	var rdelta: Dictionary = p.get("race_delta", {})
	for r in rdelta.keys():
		_apply_race_weight(r, float(rdelta[r]))

	var free_cid: String = p.get("free_card_id", "")
	if not free_cid.is_empty():
		_grant_card(free_cid)
	if disciples.is_empty():
		# Induct the highest aptitude resident or recruit a starter disciple
		var inducted := false
		for i in range(residents.size()):
			if residents[i].get("root_id", "mortal_none") != "mortal_none":
				residents[i] = GeneticsSystem.induct_cultivator(residents[i])
				inducted = true
				break
		if not inducted:
			recruit_disciple(true)
	_recompute_all()
	ascension_chosen.emit(path_id, p)
	AudioManager.play_sfx("era_gong")
	log_message.emit("天命既定：【%s】！正式叩开修仙界大门。" % p.name, "gold")

func is_mortal_stage() -> bool:
	return current_era == 0 and not qi_era_awakened and disciples.is_empty()

func is_cultivation_visible() -> bool:
	return qi_era_awakened or current_era >= 2 or not disciples.is_empty()

func get_leader_title() -> String:
	if is_mortal_stage():
		return "村长" if buildings.size() >= 4 else "族长"
	if current_era == 1:
		if village_route == "mortal_town":
			return "镇守"
		elif village_route == "bloodline_clan":
			return "族长"
		elif village_route == "immortal_sect":
			return "掌门"
		return "村长"
	if current_era == 2:
		return "城主" if village_route == "mortal_town" else "掌门"
	return "宗主"

func get_settlement_title() -> String:
	if is_mortal_stage():
		return "村落" if buildings.size() >= 4 else "部落"
	if current_era == 1:
		return "重镇" if village_route == "mortal_town" else "城镇"
	if current_era == 2:
		return "大城" if village_route == "mortal_town" else "城池"
	if current_era == 3:
		return "洞府"
	return "宗门"

func is_mortal_forge_unlocked() -> bool:
	return current_era >= 1 or _has_building("village_smithy") or _has_building("smithy") or _has_building("mortal_armory") or not owned_artifact_blueprints.is_empty()

func is_alchemy_unlocked() -> bool:
	return current_era >= 2 or (qi_era_awakened and _has_building("alchemy_pavilion"))

func is_talisman_unlocked() -> bool:
	return current_era >= 2 or _has_building("talisman_hall")

func is_flames_unlocked() -> bool:
	return current_era >= 3 or (current_era >= 2 and (_has_building("alchemy_pavilion") or _has_building("cave_flame_chamber")))

func is_evolution_unlocked() -> bool:
	return current_era >= 2 or qi_era_awakened

func is_combat_expedition_unlocked() -> bool:
	return current_era >= 1 or qi_era_awakened

func pray_draw_card(free: bool = false) -> Dictionary:
	if not free:
		if current_era >= 2:
			if village_route == "mortal_town" and float(resources.get("spirit_stone", 0.0)) < 40.0:
				if not spend_resources({"silver": 120}):
					log_message.emit("祈天抽卡需要 40 灵石或 120 银两。", "warn")
					return {}
			elif not spend_resources({"spirit_stone": 40}):
				log_message.emit("祈天抽卡需要 40 灵石。", "warn")
				return {}
		elif current_era == 1:
			if not spend_resources({"silver": 50}):
				log_message.emit("凡俗祈缘需要 50 银两。", "warn")
				return {}
		else:
			if not spend_resources({"silver": 30}):
				log_message.emit("部落祈天抽卡需要 30 银两。", "warn")
				return {}

	var candidates: Array[Dictionary] = GameData.CARDS.duplicate()
	var unowned: Array[Dictionary] = []
	for c in candidates:
		if not owned_card_ids.has(c.id):
			unowned.append(c)
	var pool := unowned if (not unowned.is_empty() and rng.randf() < 0.85) else candidates
	var picked: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var is_new := _grant_card(picked.id)
	AudioManager.play_sfx("card_draw")
	card_drawn.emit(picked, is_new)
	log_message.emit("祈天得卷：【%s】（%d费 · %s）" % [picked.name, int(picked.cost), picked.camp], "jade")
	return picked

func toggle_equip_card(card_id: String) -> bool:
	if not owned_card_ids.has(card_id):
		return false
	if equipped_card_ids.has(card_id):
		equipped_card_ids.erase(card_id)
	else:
		if equipped_card_ids.size() >= MAX_EQUIPPED_CARDS:
			log_message.emit("道统牌组已满 %d 张，请先卸下一张。" % MAX_EQUIPPED_CARDS, "warn")
			return false
		equipped_card_ids.append(card_id)
		_activate_card_special_effects(card_id)
	_recompute_all()
	AudioManager.play_sfx("ui_click")
	return true

func get_resident_mastery_cap(res: Dictionary) -> float:
	var mid := String(res.get("manual", ""))
	var mcfg: Dictionary = GameData.MANUALS.get(mid, {})
	var bonus := 10.0 if (equipped_card_ids.has("c41") or _has_building("dao_origin_stele")) else 0.0
	return BloodlineData.get_manual_mastery_cap(res, mcfg, bonus)

# Event rewards must land on vacant, unlocked ground without replacing a
# harvested resource, which already has a permanent record at its coordinates.
func _event_plot(preferred: Vector2i, for_vein: bool = false, allow_fog: bool = false) -> Vector2i:
	var area := meadow.bounds
	var anchor := preferred.clamp(area.position, area.end - Vector2i.ONE)
	var max_r := mini(28, area.size.x)
	for r in range(max_r):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var g := anchor + Vector2i(dx, dy)
				if not area.has_point(g) or roads.has(g) or not plot_block_reason(g, -1, allow_fog).is_empty():
					continue
				if for_vein and modified_resources.has(g):
					continue
				return g
	return Vector2i(-1, -1)

func _activate_card_special_effects(card_id: String) -> void:
	if triggered_card_bonuses.has(card_id):
		return
	var c := GameData.get_card(card_id)
	if c.is_empty():
		return
	triggered_card_bonuses[card_id] = true

	var gm2 := String(c.get("grant_manual_2", ""))
	if not gm2.is_empty():
		grant_manual(gm2)

	var inst_res: Dictionary = c.get("instant_resources", {})
	if not inst_res.is_empty():
		add_resources(inst_res)
		log_message.emit("【卡牌福缘·%s】天降福泽入库！" % String(c.get("name", card_id)), "gold")

	var conv_bt := String(c.get("convert_bloodline", ""))
	if not conv_bt.is_empty() and not residents.is_empty():
		var boost := float(c.get("purity_boost", 0.20))
		var touched := 0
		for i in range(residents.size()):
			var r: Dictionary = residents[i]
			if touched == 0 or (touched < 2 and rng.randf() < 0.75):
				r["bloodline_type"] = conv_bt
				r["bloodline_purity"] = clampf(float(r.get("bloodline_purity", 0.1)) + boost, 0.10, 1.00)
				r = GeneticsSystem.refresh_aptitude_labels(r)
				residents[i] = r
				touched += 1
		var bname := String(BloodlineData.BLOODLINE_TYPES.get(conv_bt, {}).get("name", conv_bt))
		log_message.emit("【血脉重塑】激活【%s】，%d 名门人觉醒%s并提纯血脉！" % [String(c.name), touched, bname], "gold")
		_sync_disciples_projection()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)

	var vein_res := String(c.get("spawn_rich_vein", ""))
	if not vein_res.is_empty():
		var voff := Vector2i(rng.randi_range(6, 11), rng.randi_range(-9, -4))
		var vpos := _event_plot(valley_center + voff, true)
		if vpos.x < 0:
			add_resources({vein_res: 600})
			log_message.emit("草地已满，矿脉资源直接入库。", "gold")
			return
		var vein := {
			"uid": 880000 + custom_veins.size() + 1,
			"res_type": vein_res,
			"name": "太古灵石矿母脉",
			"amount": 600,
			"max_amount": 600,
			"prop": "prop_spirit_vein",
			"grid_pos": vpos,
			"depleted": false,
		}
		custom_veins.append(vein)
		custom_vein_spawned.emit(vein)
		log_message.emit("【地脉寻龙·村镇暴富】村外 [%d,%d] 显化一座高储量【太古灵石矿母脉】！" % [vpos.x, vpos.y], "gold")

	if bool(c.get("spawn_relic_cave", false)):
		var rpos := Vector2i(clampi(valley_center.x + rng.randi_range(-18, 18), 8, map_size - 9), clampi(valley_center.y + rng.randi_range(-18, 18), 8, map_size - 9))
		if absi(rpos.x - valley_center.x) + absi(rpos.y - valley_center.y) < 10:
			rpos.x += 12
		rpos = _event_plot(rpos)
		if rpos.x < 0:
			log_message.emit("草地已满，暂无空地显化遗迹。", "warn")
			return
		var rcave := {
			"uid": _next_cave_uid,
			"template_id": "cave_dragon_palace",
			"name": "上古真龙密藏遗府",
			"tier_label": "卡片解锁·上古遗迹",
			"sprite": "site_hidden_sect",
			"grid_pos": rpos,
			"danger": 320,
			"rewards": {"spirit_stone": 240, "spirit_jade": 16, "beast_blood": 10, "demon_core_2": 2, "pill_zhuji": 2, "draw_card": true},
			"desc": "受《上古龙宫遗府金匙》感应而现世的隐藏真龙遗府，蕴藏丰厚龙血与顶级传承！",
			"explored": false,
		}
		_next_cave_uid += 1
		active_caves.append(rcave)
		caves_changed.emit(active_caves)
		log_message.emit("【遗迹解锁】大地图 [%d,%d] 现世专属隐藏遗迹【上古真龙密藏遗府】！" % [rpos.x, rpos.y], "gold")

	if bool(c.get("summon_loyal_guardian", false)):
		var g_uid := _next_uid
		_next_uid += 1
		var g_realm := "huashen" if current_era >= 3 else "yuanying"
		var g_rcfg := GameData.get_realm(g_realm)
		var guardian := GeneticsSystem.create_disciple_candidate(g_uid, rng, "human", maxi(3, current_era))
		guardian["name"] = "太上剑尊·墨苍"
		guardian["surname"] = "墨"
		guardian["realm"] = g_realm
		guardian["sub_stage"] = 2
		guardian["max_lifespan"] = int(g_rcfg.lifespan)
		guardian["shouyuan"] = int(g_rcfg.lifespan)
		guardian["qi_req"] = RealmData.get_qi_requirement(g_realm, 2)
		guardian["root_id"] = "heaven"
		guardian["physique"] = "dao_embryo"
		guardian["bloodline_type"] = "human"
		guardian["bloodline_purity"] = 0.90
		guardian["manual"] = "human_celestial_dao"
		guardian["manual_mastery"] = 92.0
		guardian["dao_heart"] = 100.0
		guardian["guardian_loyalty"] = 100
		guardian["loyalty_locked"] = true
		guardian["cultivator_order"] = "sword_patrol"
		guardian["origin"] = "金符护道·100%死忠太上长老"
		guardian = GeneticsSystem.refresh_aptitude_labels(guardian)
		grant_manual("human_celestial_dao")
		residents.append(guardian)
		resources["population"] = residents.size()
		if int(resources.get("pop_cap", 8)) < residents.size():
			resources["pop_cap"] = residents.size()
		_sync_disciples_projection()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		resources_changed.emit(resources)
		log_message.emit("【金符镇山】100%% 绝对死忠护道大能【%s】（%s · 9成归宗血脉）降临护守宗门！" % [guardian.name, String(g_rcfg.name)], "gold")

	var phys_art := String(c.get("grant_physical_artifact", ""))
	if not phys_art.is_empty() and GameData.ARTIFACTS.has(phys_art):
		artifact_inventory[phys_art] = int(artifact_inventory.get(phys_art, 0)) + 1
		inventory_changed.emit()
		log_message.emit("【天赐神兵】获赠实物【%s】×1 入库！" % String(GameData.ARTIFACTS[phys_art].get("name", phys_art)), "gold")

	if bool(c.get("heal_all_congenital", false)):
		var cured_n := 0
		for i in range(residents.size()):
			var rh: Dictionary = residents[i]
			var touched_h := false
			if String(rh.get("health_state", "healthy")) != "healthy":
				rh["health_state"] = "healthy"
				touched_h = true
			if GeneticsSystem.is_congenital_flaw(rh):
				rh["mortal_trait"] = "ordinary"
				rh["mortal_trait_label"] = "体健无恙"
				rh["max_lifespan"] = maxi(72, int(rh.get("max_lifespan", 72)) + 15)
				touched_h = true
			if touched_h:
				cured_n += 1
				residents[i] = rh
		if cured_n > 0:
			_recompute_all()
			_notify_roster_changed()
			log_message.emit("【百草回春】天降神方治愈 %d 名先天疾厄与伤病族人！" % cured_n, "jade")

	if bool(c.get("discover_underground_tomb", false)):
		var tomb_d: Dictionary = underground_tomb.duplicate(true)
		tomb_d["discovered"] = true
		tomb_d["depth_stage"] = maxi(1, int(tomb_d.get("depth_stage", 0)))
		tomb_d["essence_stock"] = int(tomb_d.get("essence_stock", 0)) + 2
		underground_tomb = tomb_d
		story_state_changed.emit()
		log_message.emit("【古墓寻龙】显化村下地下古墓并觅得太古兽血精粹×2！", "gold")

	var spawn_cn := int(c.get("spawn_wild_caves", 0))
	if spawn_cn > 0:
		for _ci in range(spawn_cn):
			var sp_c := trigger_cave_spawn(true)
			if not sp_c.is_empty():
				reveal_fog_around(sp_c.get("grid_pos", valley_center), 4, false)

	if bool(c.get("recruit_hero_mortal", false)):
		var h_uid := _next_uid
		_next_uid += 1
		var hero := GeneticsSystem.create_disciple_candidate(h_uid, rng, "human", 0)
		hero["mortal_trait"] = "strong"
		hero["mortal_trait_label"] = "天生神力"
		hero["job"] = "militia"
		hero["origin"] = "侠客投奔"
		hero["evaluation"] = GameData.evaluate_disciple(hero, _get_total_insight_bonus())
		residents.append(hero)
		resources["population"] = residents.size()
		if int(resources.get("pop_cap", 8)) < residents.size():
			resources["pop_cap"] = residents.size()
		_notify_roster_changed()
		log_message.emit("【豪侠归附】天生神力的义士【%s】慕名加入本村！" % String(hero.name), "gold")

func inject_resident_bloodline(uid: int, blood_type: String, boost: float = 0.15) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	if not BloodlineData.BLOODLINE_TYPES.has(blood_type):
		return {"ok": false, "message": "未知血脉体系"}
	var has_facility := _has_building("dragon_blood_pool") or _has_building("totem_ancestral_altar") or _has_building("dragon_sanctuary") or _has_building("demon_pool")
	var has_card := equipped_card_ids.has("c37") or equipped_card_ids.has("c38") or equipped_card_ids.has("c39") or equipped_card_ids.has("c42") or equipped_card_ids.has("c43") or equipped_card_ids.has("c47")
	if not has_facility and not has_card:
		return {"ok": false, "message": "需建造【真龙血脉洗礼池/图腾祖坛/锻骨炉】或装备血脉转化卡牌！"}
	var cost := {"beast_blood": 3, "silver": 45, "spirit_stone": 25}
	if not spend_resources(cost):
		return {"ok": false, "message": "换血洗礼需 兽血×3 + 银两45 + 灵石25"}
	var r: Dictionary = residents[idx]
	r["bloodline_type"] = blood_type
	var max_p := 1.00 if (_has_building("dragon_sanctuary") or equipped_card_ids.has("c47") or int(resources.get("demon_core_2", 0)) > 0) else 0.90
	r["bloodline_purity"] = clampf(maxf(float(r.get("bloodline_purity", 0.1)) + boost, 0.25), 0.10, max_p)
	r = GeneticsSystem.refresh_aptitude_labels(r)
	residents[idx] = r
	_recompute_all()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("transmute")
	var bs := BloodlineData.get_bloodline_stats(r)
	var msg := "【血脉重塑】%s 转化为 %s（%d成%s · 天赋【%s】+%.0f%%）！" % [String(r.name), String(bs.type_name), int(bs.tenths), String(bs.tier_name), String(bs.talent_name), float(bs.bonus_pct)]
	log_message.emit(msg, "gold")
	return {"ok": true, "bloodline": bs, "message": msg}

func purify_resident_bloodline(uid: int) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	var r: Dictionary = residents[idx]
	var cur_p := float(r.get("bloodline_purity", 0.1))
	if BloodlineData.get_bloodline_tenths(cur_p) >= 10:
		return {"ok": false, "message": "【%s】已达 10成·本源纯血极巅！" % String(r.name)}
	var paid := false
	if spend_resources({"demon_core_2": 1}):
		paid = true
	elif spend_resources({"beast_blood": 4, "spirit_stone": 20}):
		paid = true
	elif current_era < 2 and spend_resources({"beast_blood": 3, "silver": 35}):
		paid = true
	if not paid:
		return {"ok": false, "message": "血脉提纯需 二阶妖丹×1 或 兽血×4+灵石20（凡村期可用兽血×3+银35）"}
	r["bloodline_purity"] = clampf(cur_p + 0.10, 0.10, 1.00)
	r = GeneticsSystem.refresh_aptitude_labels(r)
	residents[idx] = r
	_recompute_all()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("pill_chime")
	var bs := BloodlineData.get_bloodline_stats(r)
	var msg := "【血脉提纯】%s 血脉晋升至 %d成·%s（【%s】增幅 +%.0f%%）！" % [String(r.name), int(bs.tenths), String(bs.tier_name), String(bs.talent_name), float(bs.bonus_pct)]
	log_message.emit(msg, "gold")
	return {"ok": true, "bloodline": bs, "message": msg}

# ==================== UNIFIED RESIDENTS & GENETICS ====================

func get_resident(uid: int) -> Dictionary:
	for r in residents:
		if int(r.uid) == uid:
			return r
	return {}

func get_cultivators() -> Array[Dictionary]:
	return disciples

func set_resident_job(uid: int, job: String) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	residents[idx]["job"] = job
	_sync_disciples_projection()
	residents_changed.emit(residents)
	return true

func set_resident_militia(uid: int, enabled: bool) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	if enabled:
		unassign_worker(uid)
		idx = _find_resident_idx(uid)
		if idx < 0:
			return false
	var r: Dictionary = residents[idx]
	r["job"] = "militia" if enabled else ("cultivator" if String(r.get("realm", "mortal")) != "mortal" else "farmer")
	residents[idx] = r
	_sync_disciples_projection()
	residents_changed.emit(residents)
	story_state_changed.emit()
	return true

func set_militia_mode(mode: String) -> void:
	var norm := "scout" if mode == "scout" else "patrol"
	if militia_mode == norm:
		return
	militia_mode = norm
	militia_mode_changed.emit(militia_mode)
	story_state_changed.emit()
	log_message.emit("【自卫队指令】自卫队转为：%s。" % ("自动探索迷雾" if norm == "scout" else "护村巡逻戒备"), "jade")

func get_militia_residents() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in residents:
		if String(r.get("job", "")) == "militia":
			out.append(r)
	return out

func fetch_water_delivery(_resident_uid: int, amount: float = 10.0) -> void:
	resources["water"] = clampf(float(resources.get("water", 40.0)) + amount, 0.0, 160.0)
	resources_changed.emit(resources)

func excavate_underground_tomb() -> Dictionary:
	return VillageOriginSystem.excavate_underground_tomb(self)

func fuse_beast_bloodline(resident_uid: int, bloodline_override: String = "") -> Dictionary:
	return VillageOriginSystem.fuse_beast_bloodline(self, resident_uid, bloodline_override)

func choose_village_route(route_id: String) -> Dictionary:
	return VillageOriginSystem.apply_village_route(self, route_id)

func launch_siege_campaign(target_kind: String, target_id: String, squad_uids: Array = []) -> Dictionary:
	return SiegeCampaignSystem.launch_campaign(self, target_kind, target_id, squad_uids)

func enter_siege_world(target_kind: String, target_id: String, squad_uids: Array = []) -> Dictionary:
	var ctx: Dictionary = SiegeWorldGeneratorScript.generate_siege(self, target_kind, target_id, squad_uids)
	if ctx.is_empty():
		log_message.emit("未能锁定攻城或伐宗目标。", "warn")
		return {"ok": false, "message": "未找到目标城池或宗门"}
	if conquered_targets.has(String(ctx.get("key", ""))):
		return {"ok": false, "message": "【%s】已归顺进贡" % String(ctx.get("target_name", ""))}
	active_siege_world = ctx
	if not active_region_world.is_empty():
		active_region_world = {}
		region_world_exited.emit()
	siege_world_entered.emit(ctx)
	return {"ok": true, "siege_ctx": ctx, "message": "大军已列阵于【%s】实景战场！" % String(ctx.get("target_name", ""))}

func exit_siege_world() -> void:
	if active_siege_world.is_empty():
		return
	active_siege_world = {}
	siege_world_exited.emit()

func banish_resident(uid: int, reason: String = "放逐离村") -> Dictionary:
	if residents.size() <= 1:
		return {"ok": false, "message": "村中至少需保留 1 名生灵"}
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标生灵"}
	var r: Dictionary = residents[idx]
	var rname := String(r.get("name", "门人"))
	unassign_worker(uid)
	remove_resident_from_squad(uid)
	idx = _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "目标已离开"}
	residents.remove_at(idx)
	for i in range(residents.size()):
		if int(residents[i].get("spouse_id", -1)) == uid:
			residents[i]["spouse_id"] = -1
	resources["population"] = residents.size()
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	resources_changed.emit(resources)
	story_state_changed.emit()
	var msg := "【%s】%s 已离开村落，腾出人口名额与岗位。" % [reason, rname]
	log_message.emit(msg, "info")
	return {"ok": true, "message": msg}


func heal_congenital_trait(uid: int, method: String = "auto") -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标生灵"}
	var r: Dictionary = residents[idx]
	if not GeneticsSystem.is_congenital_flaw(r):
		return {"ok": false, "message": "【%s】并无需要根治的先天顽疾" % String(r.get("name", "门人"))}

	var cur_tid := String(r.get("mortal_trait", "ordinary"))
	var target_trait := "eagle_eye" if cur_tid == "short_sighted" else "ordinary"
	var via_label := ""
	var has_healer := false
	var healer_order := 0
	var healer_name := ""
	for cand in residents:
		if int(cand.get("uid", -1)) == uid or int(cand.get("away_months", 0)) > 0:
			continue
		var ord := int(GameData.get_realm(String(cand.get("realm", "mortal"))).get("order", 0))
		if ord >= 1 and ord > healer_order:
			has_healer = true
			healer_order = ord
			healer_name = String(cand.get("name", "修士"))

	var ok_paid := false
	if (method == "auto" or method == "xisui") and spend_resources({"pill_xisui": 1}):
		ok_paid = true
		via_label = "服用淬体洗髓丹"
		if cur_tid != "short_sighted":
			target_trait = "iron_gut"
	elif (method == "auto" or method == "cultivator") and has_healer:
		if spend_resources({"spirit_stone": 10}) or spend_resources({"herb": 2}):
			ok_paid = true
			via_label = "由【%s】运功拔毒疗伤" % healer_name
			if healer_order >= 3 and cur_tid != "short_sighted":
				target_trait = "iron_gut"
	elif (method == "auto" or method == "medicine") and spend_resources({"pill": 2, "herb": 4}):
		ok_paid = true
		via_label = "服回元丹配灵草温养"

	if not ok_paid:
		var need_msg := "根治先天顽疾需 1 枚洗髓丹，或由修士耗 10 灵石/2 灵草施诊，或 2 回元丹 + 4 灵草。"
		log_message.emit(need_msg, "warn")
		return {"ok": false, "message": need_msg}

	var old_lbl := GeneticsSystem.heal_congenital_trait_in_place(r, target_trait)
	if via_label == "服用淬体洗髓丹":
		r["tempered_vessel"] = true
	residents[idx] = r
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("pill_chime")
	var msg := "【脱胎换骨·根治先天疾】%s %s，彻底治愈先天【%s】，转为【%s】！" % [
		String(r.get("name", "门人")), via_label, old_lbl, String(r.get("mortal_trait_label", "平实凡胎"))
	]
	log_message.emit(msg, "gold")
	return {"ok": true, "message": msg, "new_trait": String(r.get("mortal_trait", "ordinary"))}


func advance_siege_stage(tactic: String = "assault") -> Dictionary:
	return SiegeCampaignSystem.advance_stage(self, tactic)

func marry_residents(uid_a: int, uid_b: int) -> bool:
	var ia := _find_resident_idx(uid_a)
	var ib := _find_resident_idx(uid_b)
	if ia < 0 or ib < 0:
		return false
	var a: Dictionary = residents[ia]
	var b: Dictionary = residents[ib]
	if not GeneticsSystem.marry_residents(a, b):
		log_message.emit("结缘失败：需双方成年未婚且性别相异。", "warn")
		return false
	residents[ia] = a
	residents[ib] = b
	_sync_disciples_projection()
	residents_changed.emit(residents)
	AudioManager.play_sfx("pill_chime")
	var msg := "喜结良缘：【%s】与【%s】结为道侣/夫妻，家族枝叶将开！" % [a.name, b.name]
	family_event.emit("marriage", msg)
	log_message.emit(msg, "jade")
	return true

func induct_cultivator(uid: int) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {}
	var r: Dictionary = residents[idx]
	if r.get("realm", "mortal") != "mortal":
		return r
	r = GeneticsSystem.induct_cultivator(r)
	residents[idx] = r
	_apply_race_weight(r.get("race", "human"), 6.0)
	if bool(auto_settings.get("auto_assign_manual", true)):
		auto_assign_best_manual(uid)
		var idx2 := _find_resident_idx(uid)
		if idx2 >= 0:
			r = residents[idx2]
	_recompute_all()
	_notify_roster_changed()
	AudioManager.play_sfx("pill_chime")
	log_message.emit("【%s】正式入仙途，步入 %s！" % [r.name, GameData.get_realm(r.realm).name], "gold")
	return r

func heal_resident_injury(uid: int) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	if int(residents[idx].get("injury_months", 0)) <= 0:
		return false
	if not spend_resources({"pill": 1}):
		log_message.emit("疗伤需消耗 1 枚回元丹。", "warn")
		return false
	residents[idx]["injury_months"] = 0
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("pill_chime")
	log_message.emit("【%s】服下回元丹，道伤痊愈！" % residents[idx].name, "jade")
	return true

func recruit_disciple(free: bool = false) -> Dictionary:
	if not free:
		var cost := {"spirit_stone": 35} if current_era >= 2 else {"silver": 60}
		if not spend_resources(cost):
			log_message.emit("开坛收徒资源不足！", "warn")
			return {}
	var uid := _next_uid
	_next_uid += 1
	var preferred := ""
	if not dao_evolution.get("primary_race", "").is_empty() and rng.randf() < 0.45:
		preferred = dao_evolution.primary_race
	var d := GeneticsSystem.create_disciple_candidate(uid, rng, preferred, current_era)
	d = GeneticsSystem.refresh_aptitude_labels(d)
	d["evaluation"] = GameData.evaluate_disciple(d, _get_total_insight_bonus())
	residents.append(d)
	resources["population"] = residents.size()
	_apply_race_weight(d.race, 8.0)
	_recompute_all()
	AudioManager.play_sfx("pill_chime")
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	log_message.emit("收徒大典：收入【%s】· %s（%s · 契合度 %d%%）" % [d.name, d.aptitude_grade, d.rarity_label, int(d.evaluation.fit)], "gold")
	return d

func assign_disciple_gear(uid: int, manual_id: String, artifact_id: String) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {}
	var d: Dictionary = residents[idx]
	var cur_manual := String(d.get("manual", ""))
	if manual_id != cur_manual:
		var mdata := GameData.get_manual_data(manual_id, world_seed)
		if manual_id.is_empty() or manual_id == "basic_breath":
			d["manual"] = manual_id
		elif not mdata.is_empty() and owned_manuals.has(manual_id):
			var gate_m := BloodlineData.can_learn_manual(d, mdata)
			if not bool(gate_m.get("ok", true)):
				log_message.emit("【功法血脉锁限】%s 无法修习【%s】：%s" % [String(d.get("name", "修士")), String(mdata.get("name", manual_id)), String(gate_m.get("reason", ""))], "warn")
			else:
				d["manual"] = manual_id
				var mcap := get_resident_mastery_cap(d)
				if float(d.get("manual_mastery", 0.0)) > mcap:
					d["manual_mastery"] = mcap
		elif not mdata.is_empty():
			log_message.emit("尚未获得功法玉简【%s】，请从洞府探秘、上宗宝库或卡牌获取。" % String(mdata.get("name", manual_id)), "warn")

	var cur_art := String(d.get("artifact", ""))
	if artifact_id != cur_art:
		if artifact_id.is_empty():
			if not cur_art.is_empty() and GameData.ARTIFACTS.has(cur_art):
				artifact_inventory[cur_art] = int(artifact_inventory.get(cur_art, 0)) + 1
			d["artifact"] = ""
		elif GameData.ARTIFACTS.has(artifact_id) and int(artifact_inventory.get(artifact_id, 0)) > 0:
			artifact_inventory[artifact_id] = int(artifact_inventory[artifact_id]) - 1
			if int(artifact_inventory[artifact_id]) <= 0:
				artifact_inventory.erase(artifact_id)
			if not cur_art.is_empty() and GameData.ARTIFACTS.has(cur_art):
				artifact_inventory[cur_art] = int(artifact_inventory.get(cur_art, 0)) + 1
			d["artifact"] = artifact_id
		elif GameData.ARTIFACTS.has(artifact_id):
			log_message.emit("库房暂无【%s】实物，请先凭图谱炼制！" % String(GameData.ARTIFACTS[artifact_id].get("name", artifact_id)), "warn")

	d["evaluation"] = GameData.evaluate_disciple(d, _get_total_insight_bonus())
	residents[idx] = d
	_sync_disciples_projection()
	inventory_changed.emit()
	_notify_roster_changed()
	AudioManager.play_sfx("ui_click")
	return d

func attempt_resident_breakthrough(uid: int, pill_id: String = "", use_flame_pill: bool = false) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该居民/修士", "disciple": {}}
	var res: Dictionary = residents[idx]
	var realm_id := RealmData.normalize_realm_id(res.get("realm", "mortal"))
	if realm_id == "mortal":
		var inducted := induct_cultivator(uid)
		return {"ok": true, "outcome": "inducted", "message": "【%s】引气开脉，迈入引气境！" % inducted.name, "disciple": inducted}

	var break_pills := 0
	if not pill_id.is_empty():
		var rcfg := GameData.get_alchemy_recipe(pill_id)
		var out_key: String = rcfg.get("output_key", "")
		if not out_key.is_empty() and int(resources.get(out_key, 0)) > 0:
			spend_resources({out_key: 1})
			break_pills += 1
		else:
			pill_id = ""
	if use_flame_pill:
		if int(resources.get("flame_pills", 0)) > 0:
			spend_resources({"flame_pills": 1})
			break_pills += 1
		else:
			use_flame_pill = false

	var card_bonus := 18.0 if equipped_card_ids.has("c26") else 0.0
	var m_bonus_d := MasterApprenticeSystem.get_master_training_bonus(res, residents)
	var total_break_bonus := card_bonus + float(m_bonus_d.get("break_bonus", 0.0)) * 100.0
	var out := CultivationSystem.attempt_resident_breakthrough(res, pill_id, float(resources.get("aura", 10.0)), rng, use_flame_pill, total_break_bonus)
	if break_pills > 0:
		CultivationSystem.add_pill_toxicity(res, float(break_pills) * 3.5)
	res = GeneticsSystem.refresh_aptitude_labels(res)
	res["evaluation"] = GameData.evaluate_disciple(res, _get_total_insight_bonus())
	residents[idx] = res

	if bool(out.get("ascended", false)) and not immortal_unlocked:
		immortal_unlocked = true
		immortal_realm_unlocked.emit(res.name)
		record_chronicle("白日飞升 · 仙界之门洞开", "修士【%s】渡过九重天劫圆满飞升地仙，全宗迈入仙界六境时代！" % res.name, true)
		log_message.emit("【惊天喜讯】%s 渡劫圆满飞升！仙界之门开启，解锁地仙～道祖六境与仙界洞府！" % res.name, "gold")
		_note_skip_major("白日飞升", "%s 渡劫飞升地仙！" % res.name)
	elif bool(out.get("ok", false)):
		_note_skip_major("弟子破境", String(out.message))

	_sync_disciples_projection()
	if bool(out.get("ok", false)) and bool(auto_settings.get("auto_assign_manual", true)):
		auto_assign_best_manual(uid)
		var idx_m := _find_resident_idx(uid)
		if idx_m >= 0:
			res = residents[idx_m]
	_notify_roster_changed()
	AudioManager.play_sfx("era_gong" if bool(out.ok) else "cataclysm_horn")
	log_message.emit(String(out.message), "gold" if bool(out.ok) else "danger")
	out["disciple"] = res
	return out

func attempt_breakthrough(uid: int) -> Dictionary:
	return attempt_resident_breakthrough(uid)

func set_default_manual_template(role_key: String, manual_id: String) -> bool:
	if not default_manual_templates.has(role_key):
		return false
	if not manual_id.is_empty() and GameData.get_manual_data(manual_id, world_seed).is_empty():
		return false
	default_manual_templates[role_key] = manual_id
	return true

func _infer_resident_manual_role(r: Dictionary) -> String:
	var ord_cmd := String(r.get("cultivator_order", "idle"))
	if ord_cmd == "brew":
		return "alchemy"
	if ord_cmd == "sword_patrol":
		return "sword"
	var phys := String(r.get("physique", ""))
	var bt := String(r.get("bloodline_type", "human"))
	if phys in ["god_remnant_resist", "ancient_body"] or bt in ["demon", "dragon"]:
		return "body"
	var cur_m := String(r.get("manual", ""))
	if not cur_m.is_empty() and GameData.MANUALS.has(cur_m):
		var dao := String(GameData.MANUALS[cur_m].get("dao", ""))
		if dao == "剑道":
			return "sword"
		if dao == "炼体":
			return "body"
		if dao == "丹鼎":
			return "alchemy"
	return "general"

func auto_assign_best_manual(uid: int) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	var r: Dictionary = residents[idx]
	if String(r.get("realm", "mortal")) == "mortal":
		return false
	var cur_m := String(r.get("manual", ""))
	var role_key := _infer_resident_manual_role(r)
	var tpl_id := String(default_manual_templates.get(role_key, ""))
	if not tpl_id.is_empty() and owned_manuals.has(tpl_id):
		var tpl_fit := GameData.preview_manual_fit(r, tpl_id)
		if bool(tpl_fit.get("allowed", false)):
			if cur_m != tpl_id:
				assign_disciple_gear(uid, tpl_id, String(r.get("artifact", "")))
				return true
			return false

	var cur_fit := -1
	if not cur_m.is_empty() and cur_m != "basic_breath":
		var cf := GameData.preview_manual_fit(r, cur_m)
		if bool(cf.get("allowed", false)):
			cur_fit = int(cf.get("fit", 0))

	var best_mid := ""
	var best_fit := -1
	for mid_v in owned_manuals:
		var mid := String(mid_v)
		var fit_res := GameData.preview_manual_fit(r, mid)
		if not bool(fit_res.get("allowed", false)):
			continue
		var score := int(fit_res.get("fit", 0))
		if score > best_fit:
			best_fit = score
			best_mid = mid

	if best_mid.is_empty():
		return false
	if best_mid == cur_m:
		return false
	if cur_m.is_empty() or cur_m == "basic_breath" or best_fit > cur_fit:
		assign_disciple_gear(uid, best_mid, String(r.get("artifact", "")))
		return true
	return false

func auto_assign_all_manuals() -> int:
	var changed := 0
	for r in residents:
		if String(r.get("realm", "mortal")) == "mortal":
			continue
		if auto_assign_best_manual(int(r.get("uid", -1))):
			changed += 1
	return changed

func get_best_prodigy() -> Dictionary:
	var pool := disciples if not disciples.is_empty() else residents
	if pool.is_empty():
		return {}
	var best: Dictionary = pool[0]
	for d in pool:
		if int(d.get("evaluation", {}).get("power", 0)) > int(best.get("evaluation", {}).get("power", 0)):
			best = d
	return best

func get_highest_realm_order() -> int:
	var best := 0
	for r in residents:
		var order := int(RealmData.get_realm(r.get("realm", "mortal")).get("order", 0))
		if order > best:
			best = order
	return best

# ==================== ALCHEMY, DEMON-CORE TEMPERING & FLAMES ====================

func grant_manual(manual_id: String) -> bool:
	var mdata := GameData.get_manual_data(manual_id, world_seed)
	if mdata.is_empty():
		return false
	if owned_manuals.has(manual_id):
		return false
	owned_manuals.append(manual_id)
	inventory_changed.emit()
	log_message.emit("收录新功法玉简：【%s】！" % String(mdata.get("name", manual_id)), "gold")
	return true

func grant_pill_recipe(recipe_id: String) -> bool:
	if not GameData.ALCHEMY_RECIPES.has(recipe_id):
		return false
	if owned_pill_recipes.has(recipe_id):
		return false
	owned_pill_recipes.append(recipe_id)
	inventory_changed.emit()
	log_message.emit("习得新丹方：【%s】！" % String(GameData.ALCHEMY_RECIPES[recipe_id].get("name", recipe_id)), "gold")
	return true

func grant_artifact_blueprint(artifact_id: String) -> bool:
	if not GameData.ARTIFACTS.has(artifact_id):
		return false
	if owned_artifact_blueprints.has(artifact_id):
		return false
	owned_artifact_blueprints.append(artifact_id)
	inventory_changed.emit()
	log_message.emit("获得法宝炼器图谱：【%s】！" % String(GameData.ARTIFACTS[artifact_id].get("name", artifact_id)), "gold")
	return true

func grant_tech(tech_id: String) -> bool:
	if tech_id.is_empty() or bool(unlocked_techs.get(tech_id, false)):
		return false
	unlocked_techs[tech_id] = true
	inventory_changed.emit()
	log_message.emit("解锁天道建造技艺：【%s】！" % GameData.get_tech_cn(tech_id), "jade")
	return true

func research_mortal_tech(tech_id: String) -> Dictionary:
	var tcfg: Dictionary = MortalMilitaryData.MORTAL_TECHS.get(tech_id, {})
	if tcfg.is_empty():
		return {"ok": false, "message": "未知凡俗技艺"}
	if village_route != "mortal_town":
		return {"ok": false, "message": "须择定【凡俗重镇】路线方可研习此法"}
	if bool(unlocked_techs.get(tech_id, false)):
		return {"ok": false, "message": "已掌握【%s】" % String(tcfg.get("name", tech_id))}
	var min_era := int(tcfg.get("min_era", 0))
	if current_era < min_era:
		return {"ok": false, "message": "需推进至纪元 %d 方可研习" % min_era}
	var cost: Dictionary = tcfg.get("cost", {})
	if not spend_resources(cost):
		log_message.emit("研习【%s】银铁经费不足！" % String(tcfg.get("name", tech_id)), "warn")
		return {"ok": false, "message": "银两或工料不足"}
	unlocked_techs[tech_id] = true
	if tech_id == "tech_siege_engines":
		grant_artifact_blueprint("repeating_crossbow")
	elif tech_id == "tech_heavy_armor":
		grant_artifact_blueprint("pavilion_shield")
		grant_artifact_blueprint("heavy_halberd_mortal")
	_recompute_all()
	inventory_changed.emit()
	story_state_changed.emit()
	AudioManager.play_sfx("era_gong")
	var msg := "【凡俗重镇技艺大成】贯通《%s》！已解锁专属重装营房与兵种。" % String(tcfg.get("name", tech_id))
	log_message.emit(msg, "gold")
	return {"ok": true, "tech_id": tech_id, "message": msg}

func assign_mortal_troop_class(uid: int, troop_id: String) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该门人"}
	var tcfg: Dictionary = MortalMilitaryData.get_troop(troop_id)
	if tcfg.is_empty() or not MortalMilitaryData.MORTAL_TROOP_TYPES.has(troop_id):
		return {"ok": false, "message": "未知兵种编制"}
	if troop_id != "none" and village_route != "mortal_town":
		return {"ok": false, "message": "仅【凡俗重镇】路线可成建制列装凡俗重甲/火器兵种"}
	var req_tech := String(tcfg.get("req_tech", ""))
	if not req_tech.is_empty() and not bool(unlocked_techs.get(req_tech, false)):
		return {"ok": false, "message": "需先在建造面板研习技艺【%s】" % GameData.get_tech_cn(req_tech)}
	var r: Dictionary = residents[idx]
	if String(r.get("mortal_troop", "none")) == troop_id:
		return {"ok": true, "message": "已处于该兵种编制"}
	var cost: Dictionary = tcfg.get("cost", {})
	if not cost.is_empty() and not spend_resources(cost):
		return {"ok": false, "message": "换装军械（银两/煤铁）不足"}
	r["mortal_troop"] = troop_id
	if troop_id != "none":
		r["job"] = "militia"
	r["evaluation"] = GameData.evaluate_disciple(r, _get_total_insight_bonus())
	residents[idx] = r
	_recompute_all()
	residents_changed.emit(residents)
	AudioManager.play_sfx("build_place")
	var msg := "【整军换装】%s 列装为【%s】！" % [String(r.get("name", "门人")), String(tcfg.get("name", troop_id))]
	log_message.emit(msg, "gold")
	return {"ok": true, "troop_id": troop_id, "message": msg}

func add_saved_base(base_name: String, pos: Vector2i) -> Dictionary:
	for sb in saved_bases:
		var gp: Vector2i = sb.get("grid_pos", valley_center)
		if absi(gp.x - pos.x) + absi(gp.y - pos.y) <= 4:
			return sb
	var entry := {"name": base_name, "grid_pos": pos}
	saved_bases.append(entry)
	saved_bases_changed.emit(saved_bases)
	log_message.emit("【据点记位】已收录根基地坐标【%s】(%d, %d)，可在右下角小地图随时一键定位！" % [base_name, pos.x, pos.y], "info")
	return entry

func craft_artifact(artifact_id: String) -> Dictionary:
	var acfg: Dictionary = GameData.ARTIFACTS.get(artifact_id, {})
	if acfg.is_empty():
		return {"ok": false, "message": "未知法宝图谱"}
	if not owned_artifact_blueprints.has(artifact_id):
		var err_bp := "尚未掌握【%s】炼器图谱，无法开炉铸器！" % String(acfg.get("name", artifact_id))
		log_message.emit(err_bp, "warn")
		return {"ok": false, "message": err_bp}
	var cost: Dictionary = acfg.get("craft_cost", {})
	if not spend_resources(cost):
		log_message.emit("炼制【%s】材料不足！" % String(acfg.get("name", artifact_id)), "warn")
		return {"ok": false, "message": "炼器材料不足"}
	artifact_inventory[artifact_id] = int(artifact_inventory.get(artifact_id, 0)) + 1
	inventory_changed.emit()
	AudioManager.play_sfx("build_place")
	var msg := "器炉火熄，成功锻造实物法宝【%s】×1（库存 %d）！" % [String(acfg.get("name", artifact_id)), int(artifact_inventory[artifact_id])]
	log_message.emit(msg, "gold")
	return {"ok": true, "artifact_id": artifact_id, "count": int(artifact_inventory[artifact_id]), "message": msg}

func craft_talisman(talisman_id: String) -> Dictionary:
	var tcfg: Dictionary = GameData.TALISMAN_RECIPES.get(talisman_id, {})
	if tcfg.is_empty():
		return {"ok": false, "message": "未知符箓配方"}
	var min_era := int(tcfg.get("min_era", 1))
	if current_era < min_era:
		return {"ok": false, "message": "需晋升至纪元 %d 方可绘制此符" % min_era}
	var cost: Dictionary = tcfg.get("cost", {})
	if not spend_resources(cost):
		log_message.emit("绘制【%s】朱砂灵材不足！" % String(tcfg.get("name", talisman_id)), "warn")
		return {"ok": false, "message": "材料不足"}
	var qty := maxi(1, int(tcfg.get("qty", 1)))
	add_resources({talisman_id: qty})
	AudioManager.play_sfx("pill_chime")
	var msg := "朱砂成篆！绘成【%s】×%d（库存 %d）。" % [String(tcfg.get("name", talisman_id)), qty, int(resources.get(talisman_id, 0))]
	log_message.emit(msg, "jade")
	return {"ok": true, "talisman_id": talisman_id, "qty": qty, "count": int(resources.get(talisman_id, 0)), "message": msg}

func use_talisman_effect(talisman_id: String, target_uid: int = -1) -> Dictionary:
	if int(resources.get(talisman_id, 0)) < 1:
		return {"ok": false, "message": "库房中此符箓不足"}
	var tcfg: Dictionary = GameData.TALISMAN_RECIPES.get(talisman_id, {})
	var tname := String(tcfg.get("name", GameData.get_res_cn(talisman_id)))
	resources[talisman_id] = int(resources[talisman_id]) - 1
	var msg := "祭出【%s】！" % tname
	match talisman_id:
		"talisman_spirit":
			add_resources({"aura": 18.0})
			var r_idx := _find_resident_idx(target_uid)
			if r_idx >= 0:
				var res_d: Dictionary = residents[r_idx]
				res_d["qi_exp"] = float(res_d.get("qi_exp", 0.0)) + 45.0
				residents[r_idx] = res_d
			msg = "【聚灵引气符】灵光化雨！全宗灵气 +18"
		"talisman_heal":
			var healed := 0
			for i in range(residents.size()):
				var rd: Dictionary = residents[i]
				if String(rd.get("health_state", "healthy")) != "healthy":
					rd["health_state"] = "healthy"
					healed += 1
				rd["fatigue"] = maxf(0.0, float(rd.get("fatigue", 0.0)) - 25.0)
				rd["mood"] = minf(100.0, float(rd.get("mood", 75.0)) + 8.0)
				residents[i] = rd
			msg = "【回春净秽符】洒下甘霖！治愈 %d 名伤病门人并恢复体力士气" % healed
		"talisman_soul":
			add_resources({"morale": 12.0})
			for i in range(residents.size()):
				var rd2: Dictionary = residents[i]
				rd2["inner_demon"] = maxf(0.0, float(rd2.get("inner_demon", 0.0)) - 20.0)
				rd2["dao_heart"] = minf(100.0, float(rd2.get("dao_heart", 80.0)) + 5.0)
				residents[i] = rd2
			msg = "【镇魂伏魔符】净涤神魂！消除弟子心魔隐患并提振民心 +12"
		"talisman_swift":
			var boosted := 0
			for ti in range(active_travels.size()):
				var tr: Dictionary = active_travels[ti]
				tr["remaining_days"] = maxi(1, int(floor(float(tr.get("remaining_days", 2)) * 0.5)))
				active_travels[ti] = tr
				boosted += 1
			msg = "【神行甲马符】风行千里！%d 支在外商队/探索队路途减半" % boosted if boosted > 0 else "【神行甲马符】清风萦绕门人脚力！"
		_:
			add_resources({"morale": 5.0})
	_recompute_all()
	resources_changed.emit(resources)
	residents_changed.emit(residents)
	log_message.emit(msg, "gold")
	return {"ok": true, "message": msg}

func craft_alchemy_pill(recipe_id: String, brewer_uid: int = -1) -> Dictionary:
	var rcfg := GameData.get_alchemy_recipe(recipe_id)
	if rcfg.is_empty():
		return {"ok": false, "message": "未知丹方"}
	if not owned_pill_recipes.has(recipe_id):
		var err_rec := "尚未获得【%s】丹方，可从上宗宝库、洞府探秘或天道卡牌习得！" % String(rcfg.get("name", recipe_id))
		log_message.emit(err_rec, "warn")
		return {"ok": false, "message": err_rec}
	if current_era < int(rcfg.get("min_era", 1)):
		return {"ok": false, "message": "需推进至纪元 %d 方可开炉炼制此丹" % int(rcfg.min_era)}
	var cost: Dictionary = rcfg.get("cost", {})
	if not spend_resources(cost):
		log_message.emit("炼丹材料不足，无法开炉！", "warn")
		return {"ok": false, "message": "材料不足"}

	var out_key: String = rcfg.get("output_key", "pill")
	var qty: int = int(rcfg.get("output_qty", 1))
	var brewer := get_resident(brewer_uid) if brewer_uid >= 0 else get_best_prodigy()
	var flame_id := String(brewer.get("bound_flame_id", ""))
	var flame_chance := 0.0
	if not flame_id.is_empty():
		flame_chance = float(GameData.get_flame(flame_id).get("alchemy_bonus_pct", 0.0)) / 100.0
	elif not discovered_flames.is_empty():
		flame_chance = 0.15
	if equipped_card_ids.has("c22"):
		flame_chance += 0.20

	var is_flame_pill := rng.randf() < flame_chance
	add_resources({out_key: qty})
	if is_flame_pill:
		add_resources({"flame_pills": 1})
	AudioManager.play_sfx("pill_chime")
	var msg := "丹炉紫烟袅袅！炼成【%s】×%d" % [rcfg.name, qty] + ("（并凝出 1 枚丹纹极品丹！）" if is_flame_pill else "")
	log_message.emit(msg, "jade")
	return {"ok": true, "recipe_name": rcfg.name, "qty": qty, "is_flame_pill": is_flame_pill, "message": msg}

func use_xisui_pill(uid: int) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	if not spend_resources({"pill_xisui": 1}):
		log_message.emit("库中暂无【淬体洗髓丹】。", "warn")
		return {"ok": false, "message": "淬体洗髓丹不足"}
	var r: Dictionary = residents[idx]
	r["gengu"] = mini(99, int(r.get("gengu", 50)) + 4)
	r["max_lifespan"] = int(r.get("max_lifespan", 75)) + 5
	r["shouyuan"] = int(r.get("shouyuan", 75)) + 5
	r["tempered_vessel"] = true
	var healed_flaw := ""
	if GeneticsSystem.is_congenital_flaw(r):
		var cur_ft := String(r.get("mortal_trait", "ordinary"))
		healed_flaw = GeneticsSystem.heal_congenital_trait_in_place(r, "eagle_eye" if cur_ft == "short_sighted" else "iron_gut")
	else:
		r = GeneticsSystem.refresh_aptitude_labels(r)
	residents[idx] = r
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("pill_chime")
	var flaw_note := (" 并根治先天【%s】！" % healed_flaw) if not healed_flaw.is_empty() else "！"
	var msg := "服用【淬体洗髓丹】！%s 根骨 +4（%d）、寿元 +5，成功洗髓开启炼体灵胚%s" % [r.name, int(r.gengu), flaw_note]
	log_message.emit(msg, "gold")
	return {"ok": true, "gengu": int(r.gengu), "tempered_vessel": true, "message": msg}

func temper_body_with_demon(uid: int, core_tier: int = 1) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	var r: Dictionary = residents[idx]
	var gate := CultivationSystem.check_body_temper_eligibility(r, core_tier, buildings)
	if not bool(gate.get("ok", false)):
		var reasons: Array = gate.get("reasons", [])
		var gate_msg := "淬体门槛未达：" + "；".join(reasons)
		log_message.emit(gate_msg, "warn")
		return {"ok": false, "message": gate_msg, "eligibility": gate}

	var core_key := "demon_core_%d" % clampi(core_tier, 1, 3)
	var blood_need := 2 * clampi(core_tier, 1, 3)
	if int(resources.get(core_key, 0)) > 0:
		spend_resources({core_key: 1})
	elif int(resources.get("beast_blood", 0)) >= blood_need:
		spend_resources({"beast_blood": blood_need})
	else:
		log_message.emit("淬体需消耗 1 枚 %d 阶妖丹或 %d 份妖兽精血。" % [core_tier, blood_need], "warn")
		return {"ok": false, "message": "妖血/妖丹不足"}

	var card_mult := 1.35 if equipped_card_ids.has("c25") else 1.0
	var gain := int(round((2.0 + float(core_tier) * 1.5) * card_mult))
	r["gengu"] = mini(99, int(r.get("gengu", 50)) + gain)
	r["bloodline_purity"] = clampf(float(r.get("bloodline_purity", 0.1)) + 0.05 * float(core_tier), 0.05, 0.99)
	r["fatigue"] = minf(100.0, float(r.get("fatigue", 10.0)) + 20.0)
	var awakened := false
	if r.get("realm", "mortal") == "mortal":
		var enter_chance := (0.45 + float(core_tier) * 0.2) * card_mult
		if rng.randf() < enter_chance:
			r["root_id"] = "none_body" if r.get("root_id", "mortal_none") == "mortal_none" else r.root_id
			r = GeneticsSystem.induct_cultivator(r)
			awakened = true
	else:
		r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 40.0 * float(core_tier) * card_mult
		r = GeneticsSystem.refresh_aptitude_labels(r)

	residents[idx] = r
	_apply_race_weight("demon" if r.get("root_id", "") == "none_body" else "yao", 4.0)
	_recompute_all()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("transmute")
	var msg := "妖血淬体！【%s】根骨 +%d" % [r.name, gain] + ("，肉身破入引气境！" if awakened else "，体魄气血大涨！")
	log_message.emit(msg, "gold")
	return {"ok": true, "awakened": awakened, "gengu_gain": gain, "message": msg}

# ==================== PANGU BODY CULTIVATION & GM TOOLS ====================

func unlock_body_school(school_id: String = "") -> String:
	var pool: Array[String] = []
	for sid in GameData.BodyCultivationData.ORDERED_SCHOOL_IDS:
		if not unlocked_body_schools.has(sid):
			pool.append(sid)
	var pick := school_id
	if pick.is_empty():
		if pool.is_empty():
			return ""
		pick = pool[rng.randi_range(0, pool.size() - 1)]
	elif not GameData.BodyCultivationData.ANCESTRAL_WITCH_SCHOOLS.has(pick):
		return ""
	if not unlocked_body_schools.has(pick):
		unlocked_body_schools.append(pick)
		var scfg: Dictionary = GameData.BodyCultivationData.get_school_cfg(pick)
		log_message.emit("【上古炼体传承】参悟十二祖巫遗法：【%s】！" % String(scfg.get("name", pick)), "gold")
		residents_changed.emit(residents)
	return pick

func temper_pangu_body(uid: int, mode: String = "silver") -> Dictionary:
	if unlocked_body_schools.is_empty():
		return {"ok": false, "message": "尚未遇到盘古/十二祖巫传承，请先探索古迹洞府解锁！"}
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	var r: Dictionary = residents[idx]
	var cur_tier := clampi(int(r.get("body_tier", 0)), 0, 5)
	if cur_tier >= 5:
		return {"ok": false, "message": "已至【血肉飞升·肉体成圣】极境，一力破万法！"}

	if mode == "break":
		var chk := GameData.BodyCultivationData.check_next_tier_requirements(r, resources)
		if not bool(chk.get("ok", false)):
			var reason := "；".join(chk.get("reasons", []))
			log_message.emit("炼体破境受阻：%s" % reason, "warn")
			return {"ok": false, "message": reason}
		var cost_d := {
			"silver": int(chk.get("silver_cost", 80)),
			"spirit_stone": int(chk.get("spirit_cost", 20)),
		}
		var relic := String(chk.get("relic_used", ""))
		if not relic.is_empty():
			cost_d[relic] = 1
		if not spend_resources(cost_d):
			return {"ok": false, "message": "银两、灵石或盘古遗物不足"}
		var nxt_tier := int(chk.get("next_tier", cur_tier + 1))
		var nxt_cfg: Dictionary = chk.get("next_cfg", {})
		r["body_tier"] = nxt_tier
		r["body_progress"] = maxf(0.0, float(r.get("body_progress", 0.0)) - float(chk.get("req_progress", 40.0)))
		r["gengu"] = mini(99, int(r.get("gengu", 50)) + 4 + nxt_tier * 2)
		var lbonus := int(nxt_cfg.get("lifespan_bonus", 15))
		r["max_lifespan"] = int(r.get("max_lifespan", 75)) + lbonus
		r["shouyuan"] = int(r.get("shouyuan", 75)) + lbonus
		r["tempered_vessel"] = true
		r = GeneticsSystem.refresh_aptitude_labels(r)
		residents[idx] = r
		_recompute_all()
		AudioManager.play_sfx("era_gong")
		var bmsg := "【%s】炼体突破至 T%d·%s！根骨大增、肉身战力暴涨！" % [String(r.name), nxt_tier, String(nxt_cfg.get("name", ""))]
		log_message.emit(bmsg, "gold")
		return {"ok": true, "body_tier": nxt_tier, "message": bmsg}

	var silver_spend := 320 if mode == "heavy" else 80
	var spirit_spend := 60 if mode == "heavy" else 15
	var prog_gain := 110.0 if mode == "heavy" else 28.0
	if not spend_resources({"silver": silver_spend, "spirit_stone": spirit_spend}):
		return {"ok": false, "message": "资粮不足（需 %d 银 + %d 灵石）" % [silver_spend, spirit_spend]}
	r["body_progress"] = float(r.get("body_progress", 0.0)) + prog_gain
	r["gengu"] = mini(99, int(r.get("gengu", 50)) + (2 if mode == "heavy" else 1))
	r["tempered_vessel"] = true
	r = GeneticsSystem.refresh_aptitude_labels(r)
	residents[idx] = r
	_recompute_all()
	AudioManager.play_sfx("pill_chime")
	var tmsg := "【%s】耗银%d+灵石%d 进行盘古药浴淬体，进度 +%.0f（当前 %.0f）。" % [String(r.name), silver_spend, spirit_spend, prog_gain, float(r["body_progress"])]
	log_message.emit(tmsg, "jade")
	return {"ok": true, "body_progress": float(r["body_progress"]), "message": tmsg}

func set_resident_body_school(uid: int, school_id: String, toggle_co: bool = false) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0 or not unlocked_body_schools.has(school_id) or not GameData.BodyCultivationData.ANCESTRAL_WITCH_SCHOOLS.has(school_id):
		return false
	var r: Dictionary = residents[idx]
	if toggle_co:
		var co: Array = (r.get("body_co_schools", []) as Array).duplicate()
		if co.has(school_id):
			co.erase(school_id)
		else:
			if co.size() >= 5:
				co.remove_at(0)
			co.append(school_id)
		r["body_co_schools"] = co
	else:
		r["body_school"] = school_id
	r = GeneticsSystem.refresh_aptitude_labels(r)
	residents[idx] = r
	_recompute_all()
	return true

func gm_grant_resources(grants: Dictionary, bypass_cap: bool = true) -> void:
	for k in grants.keys():
		var amt := float(grants[k])
		if k == "pop_cap":
			resources["pop_cap"] = int(resources.get("pop_cap", 8)) + int(amt)
			continue
		if bypass_cap and storage_caps.has(k):
			var cur := float(resources.get(k, 0.0))
			if cur + amt > float(storage_caps[k]):
				storage_caps[k] = cur + amt + 500.0
		resources[k] = float(resources.get(k, 0.0)) + amt
	_recompute_all()
	resources_changed.emit(resources)
	AudioManager.play_sfx("pill_chime")

func gm_grant_all(amount: int = 500) -> void:
	var keys := [
		"grain", "wood", "stone", "silver", "iron", "coal", "herb",
		"spirit_stone", "spirit_jade", "pill", "talisman_guard", "talisman_thunder",
		"talisman_swift", "talisman_spirit", "talisman_breach", "talisman_heal", "talisman_soul",
		"beast_blood", "demon_core_1", "demon_core_2", "demon_core_3",
		"pill_juqi", "pill_zhuji", "pill_jiejin", "pill_huaying", "pill_xisui", "pill_dujie", "flame_pills",
		"pangu_bone", "pangu_blood", "pangu_marrow",
	]
	var g := {}
	for k in keys:
		g[k] = amount
	gm_grant_resources(g, true)
	log_message.emit("【GM修改器】已向宗门库藏全资源注入 +%d！" % amount, "gold")

func gm_expand_storage(delta: int = 5000) -> void:
	for k in storage_caps.keys():
		storage_caps[k] = float(storage_caps[k]) + float(delta)
	_recompute_all()
	log_message.emit("【GM修改器】全宗仓储上限临时扩容 +%d！" % delta, "jade")

func gm_restore_all_residents() -> void:
	for i in range(residents.size()):
		residents[i]["fatigue"] = 0.0
		residents[i]["mood"] = 100.0
		residents[i]["health_state"] = "healthy"
		residents[i]["illness_name"] = ""
		residents[i]["injury_months"] = 0
	_recompute_all()
	log_message.emit("【GM修改器】全宗门人精力、心情与伤病已全额恢复！", "jade")

func gm_unlock_full_map() -> Dictionary:
	gm_full_map_unlocked = true
	if fog_of_war != null:
		fog_of_war.reveal_all()
		fog_updated.emit()
	for i in range(npc_settlements.size()):
		var s: Dictionary = npc_settlements[i]
		s["discovered"] = true
		s["contact_stage"] = "established"
		npc_settlements[i] = s
	npc_settlements_changed.emit(npc_settlements)
	for rid in WorldAtlasData.ORDERED_REGION_IDS:
		unlocked_regions[rid] = {
			"reached": true,
			"entered": true,
			"entry_paid": true,
			"teleport_active": true,
			"gm_unlocked": true,
		}
	world_atlas_changed.emit()
	_recompute_all()
	AudioManager.play_sfx("pill_chime")
	log_message.emit("【GM修改器】已驱散全图战争迷雾、建交全部邻邦并解锁九州 9 城直达！", "gold")
	return {"ok": true}

# ==================== FAST BINARY SAVE / LOAD ====================

func list_save_slots() -> Array[Dictionary]:
	return SaveSystem.list_slots()

func delete_save_slot(slot_id: String) -> bool:
	return SaveSystem.delete_slot(slot_id)

func save_to_slot(slot_id: String = "slot_1", pause_during_save: bool = true) -> Dictionary:
	if pause_during_save and sim_speed > 0:
		set_speed(0)
	var pwr := get_world_combat_power()
	var meta := {
		"sect_name": String(dao_evolution.get("title", "万古仙门")),
		"era": current_era,
		"year": year,
		"month": month,
		"day": day,
		"population": residents.size(),
		"total_power": float(pwr.get("total_power", 0.0)),
		"saved_at": Time.get_datetime_string_from_system(false, true),
	}
	var payload := export_save_payload()
	var res := SaveSystem.save_slot(slot_id, meta, payload)
	if bool(res.get("ok", false)):
		var ms := float(res.get("elapsed_ms", 0.0))
		var msg := "存档成功【%s】（已暂停，耗时 %.1f ms）" % [String(SaveSystem.SLOT_LABELS.get(slot_id, slot_id)), ms]
		res["message"] = msg
		if pause_during_save:
			log_message.emit(msg, "gold")
	return res

func load_from_slot(slot_id: String) -> Dictionary:
	var res := SaveSystem.load_slot(slot_id)
	if not bool(res.get("ok", false)):
		return res
	var ok := import_save_payload(res.get("payload", {}))
	if not ok:
		return {"ok": false, "message": "存档版本或结构异常"}
	var ms := float(res.get("elapsed_ms", 0.0))
	var msg := "读取存档【%s】成功（耗时 %.1f ms）" % [String(SaveSystem.SLOT_LABELS.get(slot_id, slot_id)), ms]
	log_message.emit(msg, "jade")
	return {"ok": true, "elapsed_ms": ms, "message": msg}

func export_save_payload() -> Dictionary:
	return {
		"version": SaveSystem.VERSION,
		"modified_resources": modified_resources.duplicate(true),
		"map_size": map_size,
		"valley_center": valley_center,
		"world_seed": world_seed,
		"rng_state": rng.state,
		"year": year,
		"month": month,
		"day": day,
		"month_progress": month_progress,
		"current_weather": current_weather,
		"ambient_temp": ambient_temp,
		"winter_clothes_active": winter_clothes_active,
		"current_era": current_era,
		"ascension_path": ascension_path,
		"ascension_pending": ascension_pending,
		"immortal_unlocked": immortal_unlocked,
		"resources": resources.duplicate(true),
		"storage_caps": storage_caps.duplicate(true),
		"buildings": buildings.duplicate(true),
		"roads": roads.duplicate(true),
		"owned_card_ids": owned_card_ids.duplicate(),
		"equipped_card_ids": equipped_card_ids.duplicate(),
		"owned_manuals": owned_manuals.duplicate(),
		"owned_pill_recipes": owned_pill_recipes.duplicate(),
		"owned_artifact_blueprints": owned_artifact_blueprints.duplicate(),
		"artifact_inventory": artifact_inventory.duplicate(true),
		"unlocked_techs": unlocked_techs.duplicate(true),
		"unlocked_body_schools": unlocked_body_schools.duplicate(),
		"residents": residents.duplicate(true),
		"auto_settings": auto_settings.duplicate(true),
		"pending_visitors": pending_visitors.duplicate(true),
		"npc_settlements": npc_settlements.duplicate(true),
		"race_weights": race_weights.duplicate(true),
		"dao_evolution": dao_evolution.duplicate(true),
		"active_caves": active_caves.duplicate(true),
		"cave_outposts": cave_outposts.duplicate(true),
		"affiliated_sects": affiliated_sects.duplicate(true),
		"sects_universe": sects_universe.duplicate(true),
		"subordinate_sects": subordinate_sects.duplicate(true),
		"sect_ranks": sect_ranks.duplicate(true),
		"sect_contrib": sect_contrib.duplicate(true),
		"sect_npc_states": sect_npc_states.duplicate(true),
		"discovered_flames": discovered_flames.duplicate(),
		"militia_mode": militia_mode,
		"qi_era_awakened": qi_era_awakened,
		"starter_manual_found": starter_manual_found,
		"sect_patronage": sect_patronage.duplicate(true),
		"underground_tomb": underground_tomb.duplicate(true),
		"village_route": village_route,
		"active_siege": active_siege.duplicate(true),
		"conquered_targets": conquered_targets.duplicate(true),
		"empower_cooldown_months": empower_cooldown_months,
		"sect_envoy_cooldown_months": sect_envoy_cooldown_months,
		"beast_raid_cooldown_months": _beast_raid_cooldown_months,
		"punitive_wars": _punitive_wars.duplicate(true),
		"cataclysm_index": cataclysm_index,
		"cataclysm_timer": cataclysm_timer,
		"active_cataclysm_id": active_cataclysm_id,
		"blood_intensity": blood_intensity,
		"dearth_intensity": dearth_intensity,
		"cleared_sites": cleared_sites.duplicate(),
		"stats_harvested": stats_harvested.duplicate(true),
		"next_uid": _next_uid,
		"next_cave_uid": _next_cave_uid,
		"visitor_cooldown_days": _visitor_cooldown_days,
		"triggered_card_bonuses": triggered_card_bonuses.duplicate(true),
		"custom_veins": custom_veins.duplicate(true),
		"saved_bases": saved_bases.duplicate(true),
		"military_squads": military_squads.duplicate(true),
		"active_squad_id": active_squad_id,
		"active_expeditions": active_expeditions.duplicate(true),
		"era_pace_mult": era_pace_mult,
		"default_manual_templates": default_manual_templates.duplicate(true),
		"card_decree_cooldowns": card_decree_cooldowns.duplicate(true),
		"recent_event_ids": recent_event_ids.duplicate(),
		"delayed_followups": delayed_followups.duplicate(true),
		"random_event_cooldown_months": _random_event_cooldown_months,
		"market_price_pressure": market_price_pressure.duplicate(true),
		"trade_stall_orders": trade_stall_orders.duplicate(true),
		"aura_field": aura_field.duplicate(true),
		"active_situations": active_situations.duplicate(true),
		"completed_chains": completed_chains.duplicate(),
		"neighbor_relations": neighbor_relations.duplicate(true),
		"unlocked_regions": unlocked_regions.duplicate(true),
		"active_travels": active_travels.duplicate(true),
		"region_market_states": region_market_states.duplicate(true),
		"manual_fragments": manual_fragments.duplicate(true),
		"last_tournament_total_months": last_tournament_total_months,
		"gm_full_map_unlocked": gm_full_map_unlocked,
		"fog_of_war": fog_of_war.to_save_dict() if fog_of_war != null else {},
	}

func _assign_dict_array(dst: Array[Dictionary], src: Variant) -> void:
	dst.clear()
	if src is Array:
		for it in src:
			if it is Dictionary:
				dst.append((it as Dictionary).duplicate(true))

func _assign_str_array(dst: Array[String], src: Variant) -> void:
	dst.clear()
	if src is Array:
		for it in src:
			dst.append(String(it))

func to_dict() -> Dictionary:
	return export_save_payload()

func load_from_dict(data: Dictionary) -> bool:
	return import_save_payload(data)

func import_save_payload(data: Dictionary) -> bool:
	if int(data.get("version", 0)) != SaveSystem.VERSION or not data.has_all(["world_seed", "year", "residents", "resources", "modified_resources"]):
		return false
	_cancel_pending_npc_tick()
	map_size = clampi(int(data.get("map_size", DEFAULT_MAP_SIZE)), 64, 4096)
	var vc: Variant = data.get("valley_center", Vector2i(map_size / 2, map_size / 2))
	valley_center = vc if vc is Vector2i else Vector2i(map_size / 2, map_size / 2)
	world_seed = int(data.get("world_seed", 20261127))
	rng.seed = world_seed
	if data.has("rng_state"):
		rng.state = int(data.get("rng_state"))
	year = int(data.get("year", 1))
	month = int(data.get("month", 1))
	day = int(data.get("day", 1))
	month_progress = float(data.get("month_progress", 0.0))
	current_era = clampi(int(data.get("current_era", 0)), 0, 4)
	meadow = WorldGeneratorScript.new(world_seed, map_size, current_era)
	fog_of_war = FogOfWarScript.new()
	var fog_raw: Variant = data.get("fog_of_war", null)
	if not (fog_raw is Dictionary) or not fog_of_war.from_save_dict(fog_raw as Dictionary, map_size):
		fog_of_war.reset(map_size)
		fog_of_war.reveal_circle(valley_center, FogOfWarScript.INITIAL_VALLEY_RADIUS, true)
	modified_resources = data.modified_resources.duplicate(true)
	ascension_path = String(data.get("ascension_path", ""))
	ascension_pending = bool(data.get("ascension_pending", false))
	immortal_unlocked = bool(data.get("immortal_unlocked", false))
	gm_full_map_unlocked = bool(data.get("gm_full_map_unlocked", false))

	resources = (data.get("resources", {}) as Dictionary).duplicate(true)
	for tk in ["talisman_swift", "talisman_spirit", "talisman_breach", "talisman_heal", "talisman_soul"]:
		if not resources.has(tk):
			resources[tk] = 0
	storage_caps = (data.get("storage_caps", BASE_STORAGE_CAPS) as Dictionary).duplicate(true)
	_assign_dict_array(buildings, data.get("buildings", []))
	for bi in range(buildings.size()):
		var b_d: Dictionary = buildings[bi]
		var bid_d := String(b_d.get("id", ""))
		if GameData.CropData.is_crop_building(bid_d) and String(b_d.get("crop_id", "")).is_empty():
			b_d["crop_id"] = GameData.CropData.get_default_crop_for_building(bid_d)
			buildings[bi] = b_d
	current_weather = String(data.get("current_weather", "clear"))
	var minfo_ld: Dictionary = GameData.SeasonClimateData.get_month_info(month)
	ambient_temp = float(data.get("ambient_temp", float(minfo_ld.get("base_temp", 15.0))))
	winter_clothes_active = bool(data.get("winter_clothes_active", false))
	roads = (data.get("roads", {}) as Dictionary).duplicate(true)
	_assign_str_array(owned_card_ids, data.get("owned_card_ids", []))
	_assign_str_array(equipped_card_ids, data.get("equipped_card_ids", []))
	_assign_str_array(owned_manuals, data.get("owned_manuals", []))
	_assign_str_array(owned_pill_recipes, data.get("owned_pill_recipes", []))
	_assign_str_array(owned_artifact_blueprints, data.get("owned_artifact_blueprints", []))
	artifact_inventory = (data.get("artifact_inventory", {}) as Dictionary).duplicate(true)
	unlocked_techs = (data.get("unlocked_techs", {}) as Dictionary).duplicate(true)
	_assign_str_array(unlocked_body_schools, data.get("unlocked_body_schools", []))
	_assign_dict_array(residents, data.get("residents", []))
	for ri in range(residents.size()):
		var rr: Dictionary = residents[ri]
		if not rr.has("loyalty"):
			rr["loyalty"] = 75.0
		if not rr.has("inner_demon"):
			rr["inner_demon"] = 0.0
		if not rr.has("master_uid"):
			rr["master_uid"] = -1
		if not rr.has("apprentice_uids"):
			rr["apprentice_uids"] = []
		if not rr.has("lineage_gen"):
			rr["lineage_gen"] = 1
		residents[ri] = rr
	auto_settings = (data.get("auto_settings", {}) as Dictionary).duplicate(true)
	var default_auto := {
		"auto_heal": false,
		"auto_rest": true,
		"auto_romance": true,
		"auto_induct": false,
		"auto_cultivator_ai": true,
		"auto_accept_visitors": false,
		"auto_sect_diplomacy": false,
		"auto_assign_manual": true,
		"spirit_stone_boost": true,
	}
	for ak in default_auto.keys():
		if not auto_settings.has(ak):
			auto_settings[ak] = default_auto[ak]
	_assign_dict_array(pending_visitors, data.get("pending_visitors", []))
	_assign_dict_array(npc_settlements, data.get("npc_settlements", []))
	for ni in range(npc_settlements.size()):
		var ns: Dictionary = npc_settlements[ni]
		if not ns.has("contact_stage"):
			ns["contact_stage"] = "established" if (bool(ns.get("trade_active", false)) or String(ns.get("stance", "neutral")) != "neutral") else "undiscovered"
		ns["envoy_dispatched"] = false
		ns["envoy_resident_uid"] = -1
		npc_settlements[ni] = ns
	for b_load in buildings:
		fog_of_war.reveal_circle(b_load.get("grid_pos", valley_center), FogOfWarScript.BUILDING_RADIUS, true)
	race_weights = (data.get("race_weights", {}) as Dictionary).duplicate(true)
	dao_evolution = (data.get("dao_evolution", {}) as Dictionary).duplicate(true)
	_assign_dict_array(active_caves, data.get("active_caves", []))
	cave_outposts = {}
	var raw_co: Variant = data.get("cave_outposts", {})
	if raw_co is Dictionary:
		for co_k in (raw_co as Dictionary).keys():
			var co_v: Variant = (raw_co as Dictionary)[co_k]
			if co_v is Dictionary:
				cave_outposts[int(co_k)] = (co_v as Dictionary).duplicate(true)
	active_cave_world = {}
	_assign_dict_array(affiliated_sects, data.get("affiliated_sects", []))
	affiliated_sect = affiliated_sects[0] if not affiliated_sects.is_empty() else {}
	_assign_dict_array(sects_universe, data.get("sects_universe", []))
	_assign_dict_array(subordinate_sects, data.get("subordinate_sects", []))
	var raw_ranks: Variant = data.get("sect_ranks", {})
	sect_ranks = (raw_ranks as Dictionary).duplicate(true) if raw_ranks is Dictionary else {}
	var raw_contrib: Variant = data.get("sect_contrib", {})
	sect_contrib = (raw_contrib as Dictionary).duplicate(true) if raw_contrib is Dictionary else {}
	var raw_npc_st: Variant = data.get("sect_npc_states", {})
	sect_npc_states = (raw_npc_st as Dictionary).duplicate(true) if raw_npc_st is Dictionary else {}
	for aff in affiliated_sects:
		var asid := String(aff.get("id", ""))
		if not asid.is_empty() and not sect_contrib.has(asid):
			sect_contrib[asid] = int(aff.get("contribution", 0))
			sect_ranks[asid] = SectGenerator.get_rank_for_contrib(int(sect_contrib[asid]))
	_ensure_sects_universe()
	_assign_str_array(discovered_flames, data.get("discovered_flames", []))
	empower_cooldown_months = int(data.get("empower_cooldown_months", 12))
	sect_envoy_cooldown_months = int(data.get("sect_envoy_cooldown_months", 18))
	_beast_raid_cooldown_months = int(data.get("beast_raid_cooldown_months", 18))
	_assign_dict_array(_punitive_wars, data.get("punitive_wars", []))
	cataclysm_index = int(data.get("cataclysm_index", 0))
	cataclysm_timer = float(data.get("cataclysm_timer", 0.0))
	active_cataclysm_id = String(data.get("active_cataclysm_id", ""))
	blood_intensity = float(data.get("blood_intensity", 0.0))
	dearth_intensity = float(data.get("dearth_intensity", 0.0))
	_assign_str_array(cleared_sites, data.get("cleared_sites", []))
	stats_harvested = (data.get("stats_harvested", {}) as Dictionary).duplicate(true)
	_next_uid = int(data.get("next_uid", 1))
	_next_cave_uid = int(data.get("next_cave_uid", 1))
	_visitor_cooldown_days = int(data.get("visitor_cooldown_days", 65))
	triggered_card_bonuses = (data.get("triggered_card_bonuses", {}) as Dictionary).duplicate(true)
	_assign_dict_array(custom_veins, data.get("custom_veins", []))
	_assign_dict_array(saved_bases, data.get("saved_bases", []))
	if saved_bases.is_empty():
		saved_bases = [{"name": "主山门", "grid_pos": valley_center}]
	_assign_dict_array(military_squads, data.get("military_squads", []))
	if military_squads.is_empty():
		military_squads = [
			{"id": 0, "name": "第一战营·先锋", "member_uids": []},
			{"id": 1, "name": "第二战营·护法", "member_uids": []},
			{"id": 2, "name": "第三战营·炼体", "member_uids": []},
			{"id": 3, "name": "第四战营·机动", "member_uids": []},
		]
	active_squad_id = int(data.get("active_squad_id", -1))
	_assign_dict_array(active_expeditions, data.get("active_expeditions", []))
	era_pace_mult = clampf(float(data.get("era_pace_mult", 1.0)), 0.25, 3.0)
	var dmt: Variant = data.get("default_manual_templates", {})
	default_manual_templates = {"sword": "", "body": "", "alchemy": "", "general": ""}
	if dmt is Dictionary:
		for rk in default_manual_templates.keys():
			if (dmt as Dictionary).has(rk):
				default_manual_templates[rk] = String((dmt as Dictionary)[rk])
	card_decree_cooldowns = (data.get("card_decree_cooldowns", {}) as Dictionary).duplicate(true)
	_assign_str_array(recent_event_ids, data.get("recent_event_ids", []))
	_assign_dict_array(delayed_followups, data.get("delayed_followups", []))
	_random_event_cooldown_months = int(data.get("random_event_cooldown_months", 5))
	market_price_pressure = (data.get("market_price_pressure", {}) as Dictionary).duplicate(true)
	trade_stall_orders = _build_default_trade_stall_orders()
	var tso_raw: Variant = data.get("trade_stall_orders", {})
	if tso_raw is Dictionary:
		for rk in trade_stall_orders.keys():
			if (tso_raw as Dictionary).has(rk) and (tso_raw as Dictionary)[rk] is Dictionary:
				var it_d: Dictionary = (tso_raw as Dictionary)[rk]
				trade_stall_orders[rk] = {
					"enabled": bool(it_d.get("enabled", false)),
					"reserve": maxi(0, int(it_d.get("reserve", trade_stall_orders[rk].reserve))),
				}

	aura_field = (data.get("aura_field", {}) as Dictionary).duplicate(true)
	_assign_dict_array(active_situations, data.get("active_situations", []))
	_assign_str_array(completed_chains, data.get("completed_chains", []))
	neighbor_relations = (data.get("neighbor_relations", {}) as Dictionary).duplicate(true)
	unlocked_regions = (data.get("unlocked_regions", {}) as Dictionary).duplicate(true)
	_assign_dict_array(active_travels, data.get("active_travels", []))
	region_market_states = (data.get("region_market_states", {}) as Dictionary).duplicate(true)
	active_region_world = {}
	if not resources.has("water"):
		resources["water"] = 40.0
	militia_mode = String(data.get("militia_mode", "patrol"))
	qi_era_awakened = bool(data.get("qi_era_awakened", immortal_unlocked))
	starter_manual_found = bool(data.get("starter_manual_found", immortal_unlocked))
	var pat_raw: Variant = data.get("sect_patronage", {})
	sect_patronage = (pat_raw as Dictionary).duplicate(true) if (pat_raw is Dictionary and not (pat_raw as Dictionary).is_empty()) else VillageOriginSystem.default_sect_patronage()
	var tomb_raw: Variant = data.get("underground_tomb", {})
	underground_tomb = (tomb_raw as Dictionary).duplicate(true) if (tomb_raw is Dictionary and not (tomb_raw as Dictionary).is_empty()) else VillageOriginSystem.default_underground_tomb(world_seed)
	village_route = String(data.get("village_route", "undecided"))
	active_siege = (data.get("active_siege", {}) as Dictionary).duplicate(true) if data.get("active_siege") is Dictionary else {}
	conquered_targets = (data.get("conquered_targets", {}) as Dictionary).duplicate(true) if data.get("conquered_targets") is Dictionary else {}
	var mf_raw: Variant = data.get("manual_fragments", {})
	manual_fragments = (mf_raw as Dictionary).duplicate(true) if mf_raw is Dictionary else {}
	last_tournament_total_months = int(data.get("last_tournament_total_months", -100))

	pending_encounter = {}
	selected_building_uid = -1
	selected_build_id = ""
	game_started = true
	sim_speed = 1

	_recompute_all()
	fog_updated.emit()
	calendar_changed.emit(year, month, get_season(), month_progress)
	day_changed.emit(year, month, day, get_season())
	era_changed.emit(current_era, GameData.get_era(current_era))
	resources_changed.emit(resources)
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	squads_changed.emit(military_squads)
	npc_settlements_changed.emit(npc_settlements)
	caves_changed.emit(active_caves)
	affiliations_changed.emit(affiliated_sects)
	deck_changed.emit(owned_card_ids, equipped_card_ids, synergy_state)
	atmosphere_changed.emit(blood_intensity, dearth_intensity)
	expeditions_changed.emit(active_expeditions)
	auto_settings_changed.emit(auto_settings)
	return true

func attempt_devour_flame(uid: int, flame_id: String) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到修士"}
	var fcfg := GameData.get_flame(flame_id)
	if fcfg.is_empty():
		return {"ok": false, "message": "未知异火"}
	var r: Dictionary = residents[idx]
	var r_order := int(RealmData.get_realm(r.get("realm", "mortal")).get("order", 0))
	if current_era < int(fcfg.get("min_era", 1)) or r_order < int(fcfg.get("min_realm_order", 1)):
		var err_msg := "【%s】境界或宗门纪元不足，强吞【%s】必化飞灰！" % [r.name, fcfg.name]
		log_message.emit(err_msg, "warn")
		return {"ok": false, "message": err_msg}

	var risk := float(fcfg.get("fire_poison_risk", 0.25))
	if r.get("physique", "") in ["flame_affinity", "god_remnant_resist"]:
		risk *= 0.5
	if equipped_card_ids.has("c22"):
		risk *= 0.6
	risk -= clampf((float(r.get("gengu", 60)) - 60.0) * 0.004 + (float(r.get("xinjing", 60)) - 60.0) * 0.004, 0.0, 0.20)
	risk = clampf(risk, 0.05, 0.75)

	if not discovered_flames.has(flame_id):
		discovered_flames.append(flame_id)
		flames_changed.emit(discovered_flames)

	if rng.randf() > risk:
		r["bound_flame_id"] = flame_id
		r = GeneticsSystem.refresh_aptitude_labels(r)
		residents[idx] = r
		_sync_disciples_projection()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		AudioManager.play_sfx("era_gong")
		var ok_msg := "异火认主！【%s】成功吞噬炼化【%s】！" % [r.name, fcfg.name]
		log_message.emit(ok_msg, "gold")
		return {"ok": true, "message": ok_msg}
	else:
		r["injury_months"] = 4
		residents[idx] = r
		_sync_disciples_projection()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		AudioManager.play_sfx("cataclysm_horn")
		var fail_msg := "火毒反噬！【%s】吞噬【%s】失败，道伤 4 月！" % [r.name, fcfg.name]
		log_message.emit(fail_msg, "danger")
		return {"ok": false, "message": fail_msg}

func hunt_beast_drop(beast_tier: int) -> Dictionary:
	var bcfg := GameData.get_beast_tier(beast_tier)
	if bcfg.is_empty():
		return {}
	var drops: Dictionary = bcfg.get("drops", {}).duplicate(true)
	add_resources(drops)
	AudioManager.play_sfx("sword_slash")
	log_message.emit("斩杀【%s】，缴获妖丹与妖兽精血！" % bcfg.name, "jade")
	return drops

# ==================== CAVES, SECT ENVOYS & EMPOWERMENT ====================

func _find_cave_template(template_id: String) -> Dictionary:
	for tmpl in WorldEncountersData.CAVE_TEMPLATES:
		if String(tmpl.get("id", "")) == template_id:
			return tmpl
	return WorldEncountersData.CAVE_TEMPLATES[0] if not WorldEncountersData.CAVE_TEMPLATES.is_empty() else {}

func _spawn_initial_wild_caves(count: int = 3) -> void:
	var min_r := float(FogOfWarScript.INITIAL_VALLEY_RADIUS + 4)
	var max_world_r := float(mini(map_size / 3, 72))
	var alt_ids := ["cave_pangu_spine", "cave_herb_grotto", "cave_ancient_tomb"]
	var placed_positions: Array[Vector2i] = []

	for idx in range(count):
		var tpl_id := "cave_qi_hermit"
		var r_lo := min_r
		var r_hi := minf(44.0, max_world_r)
		if idx >= 2:
			tpl_id = alt_ids[rng.randi_range(0, alt_ids.size() - 1)]
			r_lo = minf(40.0, max_world_r * 0.65)
			r_hi = maxf(r_lo + 4.0, minf(68.0, max_world_r))
		var tmpl := _find_cave_template(tpl_id)
		if tmpl.is_empty():
			continue

		var chosen_pos := Vector2i(-1, -1)
		for _attempt in range(18):
			var ang := rng.randf_range(0.0, TAU)
			var dist := rng.randf_range(r_lo, r_hi)
			var cand := Vector2i(
				clampi(valley_center.x + int(round(cos(ang) * dist)), 8, map_size - 9),
				clampi(valley_center.y + int(round(sin(ang) * dist)), 8, map_size - 9)
			)
			var gp := _event_plot(cand, false, true)
			if gp.x < 0 or is_cell_explored(gp):
				continue
			var too_close := false
			for ns in npc_settlements:
				if Vector2(gp).distance_to(Vector2(ns.get("grid_pos", valley_center))) < 10.0:
					too_close = true
					break
			if too_close:
				continue
			for pp in placed_positions:
				if Vector2(gp).distance_to(Vector2(pp)) < 10.0:
					too_close = true
					break
			if not too_close:
				chosen_pos = gp
				break

		if chosen_pos.x < 0:
			continue
		placed_positions.append(chosen_pos)
		active_caves.append({
			"uid": _next_cave_uid,
			"template_id": String(tmpl.id),
			"name": String(tmpl.name),
			"tier_label": String(tmpl.tier_label),
			"sprite": String(tmpl.sprite),
			"grid_pos": chosen_pos,
			"danger": int(tmpl.danger),
			"rewards": (tmpl.rewards as Dictionary).duplicate(true),
			"desc": String(tmpl.desc),
			"explored": false,
			"discovered": false,
		})
		_next_cave_uid += 1

func trigger_cave_spawn(force: bool = false) -> Dictionary:
	if active_caves.size() >= 3 and not force:
		return {}
	var cave := EncounterSystem.spawn_cave(_next_cave_uid, current_era, get_highest_realm_order(), immortal_unlocked, equipped_card_ids, rng, valley_center, map_size)
	if cave.is_empty():
		return {}
	cave.grid_pos = _event_plot(cave.grid_pos, false, true)
	if cave.grid_pos.x < 0:
		return {}
	cave["discovered"] = is_cell_explored(cave.grid_pos)
	_next_cave_uid += 1
	active_caves.append(cave)
	caves_changed.emit(active_caves)
	if not force:
		log_message.emit("山野异象：发现【%s】（%s）！" % [cave.name, cave.tier_label], "jade")
	return cave

func explore_cave(cave_uid: int, explorer_uid: int = -1, immediate: bool = false) -> Dictionary:
	var cidx := -1
	for i in range(active_caves.size()):
		if int(active_caves[i].uid) == cave_uid:
			cidx = i
			break
	if cidx < 0:
		return {"ok": false, "message": "洞府已消散"}
	var cave: Dictionary = active_caves[cidx]
	var explorer := get_resident(explorer_uid) if explorer_uid >= 0 else get_best_prodigy()
	if immediate:
		return _execute_cave_exploration(cave_uid, int(explorer.get("uid", -1)))

	var exp_name := String(explorer.get("name", "探子"))
	var exp_pow := int(explorer.get("evaluation", {}).get("power", 45))
	if not pending_encounter.is_empty():
		log_message.emit("请先处理当前待决奇遇或上宗交涉，再行破禁入洞！", "warn")
		return {"ok": false, "message": "尚有待决奇遇未处理"}
	var enc := {
		"id": "cave_enc_%d" % cave_uid,
		"kind": "cave_explore",
		"cave_uid": cave_uid,
		"explorer_uid": int(explorer.get("uid", -1)),
		"title": "洞府探秘 · %s（%s）" % [cave.name, cave.tier_label],
		"story": "%s\n拟遣【%s】前去破禁探宝（个体战力 %d / 洞府凶险 %d）。" % [cave.desc, exp_name, exp_pow, int(cave.danger)],
		"choices": [
			{"id": "enter_cave", "label": "破禁入洞（遣【%s】探宝寻缘）" % exp_name},
			{"id": "enter_cave_world", "label": "开辟洞府世界·率队入内（进入独立洞天地图）"},
			{"id": "leave_cave", "label": "暂且退守，留待日后再探"},
		],
	}
	pending_encounter = enc
	encounter_prompted.emit(enc)
	return {"ok": true, "prompted": true, "encounter": enc}

func arrive_at_cave(cave_uid: int, explorer_uid: int = -1) -> Dictionary:
	var res := _execute_cave_exploration(cave_uid, explorer_uid)
	if bool(res.get("ok", false)) or not String(res.get("message", "")).is_empty():
		var cname := String(res.get("cave_name", "古修洞府"))
		var exp_uid := explorer_uid
		if exp_uid < 0:
			var exp := get_best_prodigy()
			exp_uid = int(exp.get("uid", -1))
		encounter_prompted.emit({
			"id": "cave_outcome_%d" % cave_uid,
			"kind": "cave_outcome",
			"cave_uid": cave_uid,
			"explorer_uid": exp_uid,
			"auto_outcome": true,
			"title": "洞府探秘 · %s" % cname,
			"story": String(res.get("message", "探洞结束")),
		})
	return res

func confirm_cave_return(explorer_uid: int) -> void:
	if explorer_uid >= 0:
		cave_return_requested.emit(explorer_uid)

func enter_cave_world(cave_uid: int, team_uids: Array = []) -> bool:
	var cave: Dictionary = {}
	for c in active_caves:
		if int(c.get("uid", -1)) == cave_uid:
			cave = c
			break
	if cave.is_empty() and not cave_outposts.has(cave_uid):
		return false
	var resolved_team: Array = team_uids.duplicate()
	if resolved_team.is_empty():
		var best := get_best_prodigy()
		if not best.is_empty():
			resolved_team.append(int(best.get("uid", -1)))
	var outpost: Dictionary = cave_outposts.get(cave_uid, {})
	if outpost.is_empty():
		outpost = CaveWorldSystem.create_outpost(cave, resolved_team, rng)
		var gate := CaveWorldSystem.check_ancient_cave_entry(self, outpost, resolved_team)
		if not bool(gate.get("ok", true)):
			log_message.emit(String(gate.get("reason", "古宗秘境禁制未解，无法入内。")), "warn")
			return false
		cave_outposts[cave_uid] = outpost
	else:
		var gate_existing := CaveWorldSystem.check_ancient_cave_entry(self, outpost, resolved_team)
		if not bool(gate_existing.get("ok", true)):
			log_message.emit(String(gate_existing.get("reason", "古宗秘境禁制未解，无法入内。")), "warn")
			return false
		if not resolved_team.is_empty():
			outpost["team_uids"] = resolved_team
			cave_outposts[cave_uid] = outpost
	active_cave_world = outpost
	cave_world_entered.emit(active_cave_world)
	return true

func exit_cave_world() -> void:
	if active_cave_world.is_empty():
		return
	var wid := String(active_cave_world.get("world_id", ""))
	active_cave_world = {}
	cave_world_exited.emit(wid)

func dispatch_world_travel(region_id: String, member_uids: Array, use_teleport: bool = false) -> Dictionary:
	var res: Dictionary = WorldTravelSystem.dispatch_expedition(self, region_id, member_uids, use_teleport)
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
		residents_changed.emit(residents)
	return res

func pay_region_entry(region_id: String) -> Dictionary:
	var res: Dictionary = WorldTravelSystem.pay_entry_and_unlock(self, region_id)
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
	return res

func activate_region_teleport(region_id: String) -> Dictionary:
	var res: Dictionary = WorldTravelSystem.activate_teleport_waypoint(self, region_id)
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
	return res

func recall_world_travel(travel_id: int) -> Dictionary:
	var res: Dictionary = WorldTravelSystem.recall_travel(self, travel_id)
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
	return res

func trade_with_region(region_id: String, item_id: String, mode: String, amount: int) -> Dictionary:
	var res: Dictionary = RegionTradeSystem.trade_with_region(self, region_id, item_id, amount, mode == "buy")
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
		resources_changed.emit(resources)
	return res

func bid_region_auction(region_id: String, lot_id: String) -> Dictionary:
	var res: Dictionary = RegionAuctionSystem.bid_auction_item(self, region_id, lot_id)
	if bool(res.get("ok", false)):
		world_atlas_changed.emit()
		resources_changed.emit(resources)
		inventory_changed.emit()
	return res

func hold_sect_tournament() -> Dictionary:
	return SectTournamentSystem.run_sect_tournament(self)

func synthesize_manual_fragment(tier_key: String = "earth") -> Dictionary:
	if int(manual_fragments.get(tier_key, 0)) < 3:
		return {"ok": false, "message": "功法残页不足 3 枚"}
	var min_tier := 9
	var max_tier := 11
	match tier_key:
		"earth":
			min_tier = 9
			max_tier = 11
		"heaven":
			min_tier = 12
			max_tier = 14
		"emperor":
			min_tier = 15
			max_tier = 17
		_:
			return {"ok": false, "message": "未知残页品阶"}
	var all_manuals := ManualRegistry.get_all_manuals(world_seed)
	var candidates: Array[String] = []
	for mid_v in all_manuals.keys():
		var mid := String(mid_v)
		if owned_manuals.has(mid):
			continue
		var m: Dictionary = all_manuals[mid_v]
		var t := int(m.get("grade_tier", 0))
		if t >= min_tier and t <= max_tier:
			candidates.append(mid)
	if candidates.is_empty():
		return {"ok": false, "message": "该品阶功法已全部参悟"}
	if not spend_resources({"spirit_stone": 40}):
		return {"ok": false, "message": "灵石不足 40，无法参悟合成"}
	manual_fragments[tier_key] = int(manual_fragments.get(tier_key, 0)) - 3
	var chosen_id := candidates[rng.randi() % candidates.size()]
	owned_manuals.append(chosen_id)
	var mname := String(all_manuals.get(chosen_id, {}).get("name", chosen_id))
	var msg := "【残页合成】耗费 3 枚残页与 40 灵石，参悟完整功法【%s】！" % mname
	log_message.emit(msg, "gold")
	inventory_changed.emit()
	return {"ok": true, "manual_id": chosen_id, "message": msg}

func recruit_region_rogue(region_id: String, rogue_name: String, realm_id: String, cost: Dictionary) -> Dictionary:
	var rstate: Dictionary = unlocked_regions.get(region_id, {})
	if not bool(rstate.get("entered", false)):
		return {"ok": false, "message": "尚未获得入城通行资格"}
	if not spend_resources(cost):
		return {"ok": false, "message": "资源不足，无法招揽散修"}
	var uid := _next_uid
	_next_uid += 1
	var norm_realm := RealmData.normalize_realm_id(realm_id)
	var rcfg := RealmData.get_realm(norm_realm)
	var gender := "男" if rng.randf() < 0.5 else "女"
	var sname := rogue_name.left(1) if not rogue_name.is_empty() else "散"
	var r := GeneticsSystem._make_resident({
		"uid": uid,
		"name": rogue_name,
		"surname": sname,
		"gender": gender,
		"age": rng.randi_range(24, 58),
		"job": "cultivator",
		"race": "human",
		"realm": norm_realm,
		"root_id": "dual" if int(rcfg.get("order", 1)) >= 2 else "five",
		"physique": "mortal_body",
		"personality": String(GameData.PERSONALITIES[rng.randi_range(0, GameData.PERSONALITIES.size() - 1)].get("id", "diligent")),
		"wuxing": rng.randi_range(55, 78),
		"gengu": rng.randi_range(55, 78),
		"luck": rng.randi_range(48, 75),
		"shenshi": rng.randi_range(55, 75),
		"xinjing": rng.randi_range(58, 78),
		"origin": "坊市散修归附",
	})
	r["role"] = "cultivator"
	r["sub_stage"] = 0
	r["qi_req"] = RealmData.get_qi_requirement(norm_realm, 0)
	r["max_lifespan"] = int(rcfg.get("lifespan", 100))
	r["shouyuan"] = int(rcfg.get("lifespan", 100))
	r = GeneticsSystem.refresh_aptitude_labels(r)
	r["evaluation"] = GameData.evaluate_disciple(r, _get_total_insight_bonus())
	residents.append(r)
	resources["population"] = residents.size()
	_apply_race_weight(String(r.get("race", "human")), 5.0)
	if bool(auto_settings.get("auto_assign_manual", true)) and norm_realm != "mortal":
		auto_assign_best_manual(uid)
	_recompute_all()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	resources_changed.emit(resources)
	var msg := "【散修归附】成功招揽【%s】（%s）加入宗门！" % [rogue_name, String(rcfg.get("name", norm_realm))]
	log_message.emit(msg, "gold")
	return {"ok": true, "resident": r, "message": msg}

func enter_region_town(region_id: String) -> bool:
	if not WorldTravelSystem.is_world_unlocked(self):
		log_message.emit("阶段0山门封谷，需先晋升至阶段1（城镇）方可外出游历九州！", "warn")
		return false
	var st: Dictionary = unlocked_regions.get(region_id, {})
	if not bool(st.get("entered", false)) and not gm_full_map_unlocked:
		log_message.emit("尚未缴纳该城入城通行费，无法入城游历。", "warn")
		return false
	var reg: Dictionary = WorldAtlasData.get_region(region_id)
	if reg.is_empty():
		return false
	active_region_world = reg.duplicate(true)
	region_world_entered.emit(active_region_world)
	return true

func enter_neighbor_village(neighbor_uid: int) -> bool:
	var target: Dictionary = {}
	for s in npc_settlements:
		if int(s.get("uid", -1)) == neighbor_uid:
			target = s
			break
	if target.is_empty():
		return false
	var gp: Vector2i = Vector2i(target.get("grid_pos", Vector2i.ZERO))
	var stage: String = String(target.get("contact_stage", "undiscovered"))
	if not gm_full_map_unlocked and stage == "undiscovered" and not is_cell_explored(gp):
		log_message.emit("尚未探明该邻邦所在，无法进入实景村落。", "warn")
		return false
	var pop: int = int(target.get("population", 12))
	var reg_data: Dictionary = {
		"id": "neighbor_%d" % neighbor_uid,
		"neighbor_uid": neighbor_uid,
		"name": String(target.get("name", "邻邦村落")),
		"type": "neighbor_village",
		"kind": "neighbor_village",
		"type_label": "邻邦村镇",
		"population": pop,
		"stance": String(target.get("stance", "neutral")),
		"town_size": clampi(12 + pop / 3, 12, 22),
	}
	active_region_world = reg_data.duplicate(true)
	region_world_entered.emit(active_region_world)
	return true

func exit_region_town() -> void:
	if active_region_world.is_empty():
		return
	active_region_world = {}
	region_world_exited.emit()

func inquire_world_rumors() -> Dictionary:
	var cost := {"spirit_stone": 15} if current_era >= 2 else {"silver": 20}
	if not spend_resources(cost):
		log_message.emit("打探修真界动向经费不足！", "warn")
		return {"ok": false, "message": "经费不足"}
	if active_caves.size() < 3 and rng.randf() < 0.60:
		var cave := trigger_cave_spawn(true)
		if not cave.is_empty():
			return {"ok": true, "kind": "cave", "message": "打探到一处【%s】坐标，已标于大地图！" % cave.name}
	if pending_encounter.is_empty():
		var enc := EncounterSystem.build_sect_encounter(current_era, affiliated_sects, equipped_card_ids, rng, empower_cooldown_months)
		if not enc.is_empty():
			pending_encounter = enc
			encounter_prompted.emit(pending_encounter)
			return {"ok": true, "kind": "sect", "message": "引来【%s】！" % pending_encounter.title}
		return {"ok": true, "kind": "none", "message": "周边暂无更强上宗使者，可专心发展自身道统。"}
	return {"ok": true, "kind": "none", "message": "暂无新传闻，可先处理当前奇遇或探洞。"}

func _execute_cave_exploration(cave_uid: int, explorer_uid: int = -1) -> Dictionary:
	var cidx := -1
	for i in range(active_caves.size()):
		if int(active_caves[i].uid) == cave_uid:
			cidx = i
			break
	if cidx < 0:
		return {"ok": false, "message": "洞府已消散"}
	var cave: Dictionary = active_caves[cidx]
	var explorer := get_resident(explorer_uid) if explorer_uid >= 0 else get_best_prodigy()
	var res := EncounterSystem.resolve_cave_exploration(cave, explorer, equipped_card_ids, rng, owned_manuals, owned_pill_recipes, owned_artifact_blueprints)
	active_cave_dispatches.erase(cave_uid)
	active_caves.remove_at(cidx)
	caves_changed.emit(active_caves)

	var exp_name := String(explorer.get("name", "探秘弟子")) if not explorer.is_empty() else "宗门探子"
	var cult_note := "无明显修为波动"
	if bool(res.ok):
		var rewards: Dictionary = res.rewards
		var gain := {}
		var loot_list: Array[String] = []
		for rl in res.get("loot_lines", []):
			loot_list.append(String(rl))
		for k in rewards.keys():
			if resources.has(k):
				gain[k] = rewards[k]
				loot_list.append("%s +%d" % [GameData.get_res_cn(String(k)), int(rewards[k])])
		add_resources(gain)
		if bool(rewards.get("draw_card", false)):
			pray_draw_card(true)
			loot_list.append("天道卡牌 ×1")
		if bool(rewards.get("unlock_body_school", false)) or rng.randf() < 0.25:
			unlock_body_school()
			loot_list.append("祖巫炼体真诀线索")
		if rewards.has("flame_id"):
			var fid := String(rewards.flame_id)
			if not discovered_flames.has(fid):
				discovered_flames.append(fid)
				flames_changed.emit(discovered_flames)
				var fname := String(GameData.get_flame(fid).get("name", fid))
				loot_list.append("异火火种【%s】" % fname)
				log_message.emit("洞府深处发现异火火种：【%s】！" % fname, "gold")

		var m_drop := String(res.get("manual_id", ""))
		if not m_drop.is_empty():
			grant_manual(m_drop)
		var r_drop := String(res.get("recipe_id", ""))
		if not r_drop.is_empty():
			grant_pill_recipe(r_drop)
		var bp_drop := String(res.get("blueprint_id", ""))
		if not bp_drop.is_empty():
			grant_artifact_blueprint(bp_drop)
		var art_drop := String(res.get("artifact_id", ""))
		if not art_drop.is_empty() and GameData.ARTIFACTS.has(art_drop):
			artifact_inventory[art_drop] = int(artifact_inventory.get(art_drop, 0)) + 1
			inventory_changed.emit()
			log_message.emit("洞府拾获遗落实物法宝：【%s】！" % String(GameData.ARTIFACTS[art_drop].get("name", art_drop)), "gold")

		if not explorer.is_empty():
			var eidx_d := _find_resident_idx(int(explorer.get("uid", -1)))
			if eidx_d >= 0:
				var er: Dictionary = residents[eidx_d]
				var dup_notes: Array = res.get("duplicate_notes", [])
				var extra_w := 4 if not dup_notes.is_empty() else 0
				var extra_m := 18.0 if not dup_notes.is_empty() else 8.0
				if String(er.get("realm", "mortal")) != "mortal":
					var qi_gain := 25.0 + clampf(float(cave.get("danger", 30)) * 0.25, 10.0, 180.0)
					er["qi_exp"] = float(er.get("qi_exp", 0.0)) + qi_gain
					er["manual_mastery"] = minf(100.0, float(er.get("manual_mastery", 0.0)) + extra_m)
					if extra_w > 0:
						er["wuxing"] = mini(99, int(er.get("wuxing", 50)) + extra_w)
					cult_note = "%s 灵气修为 +%.0f、功法熟练度 +%.0f%%" % [exp_name, qi_gain, extra_m]
				else:
					er["wuxing"] = mini(99, int(er.get("wuxing", 50)) + 2 + extra_w)
					er["mood"] = minf(100.0, float(er.get("mood", 70.0)) + 12.0)
					cult_note = "%s 历练悟性 +%d、心境 +12" % [exp_name, 2 + extra_w]
				residents[eidx_d] = er
				_sync_disciples_projection()
				residents_changed.emit(residents)

		add_era_milestone_reduction(4, "破禁打通【%s】" % String(res.cave_name))
		VillageOriginSystem.on_wild_cave_cleared(self, cave, explorer)
		AudioManager.play_sfx("era_gong")
		var loot_txt := "、".join(loot_list) if not loot_list.is_empty() else "零星灵气"
		var report := "【探秘状况】%s 破开【%s】洞口残阵，避过机关暗箭，成功寻得洞天遗泽！\n【收获明细】%s\n【修为变化】%s" % [
			exp_name, String(res.cave_name), loot_txt, cult_note
		]
		res["message"] = report
		log_message.emit("【洞府凯旋】%s 探秘【%s】归来：%s | %s" % [exp_name, String(res.cave_name), loot_txt, cult_note], "gold")
	else:
		if not explorer.is_empty():
			var eidx := _find_resident_idx(int(explorer.get("uid", -1)))
			if eidx >= 0:
				residents[eidx]["injury_months"] = 2
				residents[eidx]["health_state"] = "sick"
				residents[eidx]["illness_name"] = "禁制震伤"
				_sync_disciples_projection()
				residents_changed.emit(residents)
				cult_note = "%s 遭禁制反噬受轻伤（静养 2 月），修为未损" % exp_name
		AudioManager.play_sfx("cataclysm_horn")
		var report_fail := "【探秘状况】%s 强行破禁触发【%s】残留杀阵，虽竭力护体仍受反噬，被迫撤回。\n【收获明细】空手而归\n【修为变化】%s" % [
			exp_name, String(res.cave_name), cult_note
		]
		res["message"] = report_fail
		log_message.emit("【洞府遇险】%s 探秘【%s】受挫撤回（%s）" % [exp_name, String(res.cave_name), cult_note], "warn")
	return res

func respond_encounter(encounter_id: String, choice_id: String) -> String:
	if pending_encounter.is_empty() or pending_encounter.get("id", "") != encounter_id:
		return ""
	var enc := pending_encounter
	pending_encounter = {}
	var msg := ""

	if enc.get("kind", "") == "cave_explore":
		if choice_id == "enter_cave":
			var cuid := int(enc.get("cave_uid", -1))
			var exp_uid := int(enc.get("explorer_uid", -1))
			if cave_dispatch_requested.get_connections().size() > 0:
				cave_dispatch_requested.emit(cuid, exp_uid)
				return "__DISPATCHED__"
			var cres := _execute_cave_exploration(cuid, exp_uid)
			return String(cres.get("message", "探洞结束"))
		elif choice_id == "enter_cave_world":
			var cuid2 := int(enc.get("cave_uid", -1))
			var exp_uid2 := int(enc.get("explorer_uid", -1))
			var team: Array = [exp_uid2] if exp_uid2 >= 0 else []
			if enter_cave_world(cuid2, team):
				return "__ENTERED_CAVE_WORLD__"
			return "洞府入口暂未开启。"
		else:
			msg = "暂且按兵不动，保留洞府坐标。"
			log_message.emit(msg, "info")
			return msg
	elif enc.get("kind", "") == "sect_envoy":
		var sect: Dictionary = enc.get("sect_data", {})
		match choice_id:
			"affiliate":
				if affiliated_sects.size() >= MAX_AFFILIATED_SECTS:
					msg = "本宗附属名额已满（上限 %d 宗），请先抉择改换门庭或脱离旧宗。" % MAX_AFFILIATED_SECTS
				else:
					_affiliate_with_sect(sect)
					add_resources({"spirit_stone": 30})
					msg = "正式成为【%s】（%s）附属！驻寨已立，年终纳贡可换取丹药灵石与护道庇护。" % [sect.name, sect.grade_label]
			"replace_weakest":
				var rep_id := String(enc.get("replace_sect_id", ""))
				if not rep_id.is_empty():
					_remove_affiliated_sect_by_id(rep_id)
				_affiliate_with_sect(sect)
				add_resources({"spirit_stone": 40})
				msg = "改换门庭！已脱离旧宗，正式改投更强上宗【%s】（%s）！" % [sect.name, sect.grade_label]
			"sect_empower", "empower":
				if spend_resources({"spirit_stone": 20 if current_era >= 2 else 0, "silver": 25 if current_era < 2 else 0}):
					msg = _apply_master_empowerment(int(sect.get("empower_max_order", 2)), String(sect.get("name", "上宗使者")))
				else:
					msg = "礼金不足，使者拂袖而去。"
			"consult_visit":
				_adjust_sect_favor(String(sect.get("id", "")), 10)
				msg = "以礼相待【%s】巡查使，上宗好感 +10！" % sect.name
			_:
				msg = "以礼相送，暂不改变当前附属格局。"
	elif enc.get("kind", "") == "roaming_master":
		if choice_id == "empower_best":
			msg = _apply_master_empowerment(int(enc.get("empower_max_order", 2)), "游方高人")
		else:
			add_resources({"spirit_stone": 35, "pill": 2, "pill_juqi": 1})
			msg = "高人留下一瓶聚气丹与 35 灵石，飘然远去。"
	elif enc.get("kind", "") == "random_event":
		var choices: Array = enc.get("raw_choices", [])
		var cidx := clampi(int(choice_id), 0, maxi(0, choices.size() - 1))
		if cidx < choices.size():
			var ch: Dictionary = choices[cidx]
			msg = _apply_random_event_choice(enc, ch)
		else:
			msg = "此事就此揭过。"
	elif String(enc.get("kind", "")) == "event_chain":
		msg = EventChainEngine.resolve_choice(self, String(enc.get("situation_id", "")), choice_id)
	elif String(enc.get("kind", "")) in ["character_drama", "cave_loot_hoard", "rival_poach", "rival_vendetta", "personality_event"]:
		msg = CharacterDramaSystem.resolve_choice(self, enc, choice_id)
	elif String(enc.get("kind", "")) == "sect_politics_defect":
		msg = SectPoliticsSystem.resolve_politics_choice(self, enc, choice_id)
	elif String(enc.get("kind", "")) == "inner_demon_crisis":
		msg = InnerDemonSystem.resolve_demon_choice(self, enc, choice_id)
	elif String(enc.get("kind", "")) in ["cave_awakening", "sect_patronage_offer", "immortal_empowerment", "underground_tomb_discovery", "village_route_choice"]:
		msg = VillageOriginSystem.resolve_story_encounter(self, enc, choice_id)
	elif String(enc.get("kind", "")) == "siege_battle":
		var sg_res := SiegeCampaignSystem.advance_stage(self, choice_id)
		msg = String(sg_res.get("message", "攻城交锋结束"))

	AudioManager.play_sfx("era_gong")
	log_message.emit(msg, "gold")
	return msg


func open_situation(situation_id: String) -> void:
	if not pending_encounter.is_empty():
		return
	for sit in active_situations:
		if String(sit.get("id", "")) == situation_id and bool(sit.get("ready_prompt", false)):
			var prompt: Dictionary = EventChainEngine.build_prompt_for_situation(sit)
			if not prompt.is_empty():
				pending_encounter = prompt
				encounter_prompted.emit(pending_encounter)
			return

func _roll_sect_errand_req(grade: int, is_initial: bool = false) -> Dictionary:
	if is_initial:
		return {"grain": 10}
	var pool: Array[Dictionary] = [{"grain": 14}, {"wood": 15}, {"stone": 12}]
	if grade <= 7:
		pool = [{"herb": 10}, {"iron": 8}, {"grain": 16}]
	if grade <= 5:
		pool = [{"herb": 14}, {"iron": 12}, {"spirit_stone": 15}]
	if grade <= 3:
		pool = [{"spirit_stone": 25}, {"herb": 18}, {"iron": 16}]
	return pool[rng.randi_range(0, pool.size() - 1)]

func _format_sect_tribute_text(sect: Dictionary) -> String:
	var ts := int(sect.get("tribute_silver", 40))
	var tsp := int(sect.get("tribute_spirit", 0))
	var er: Dictionary = sect.get("errand_req", {"grain": 10})
	var er_parts: Array[String] = []
	for ek in er.keys():
		er_parts.append("%s×%d" % [GameData.get_res_cn(String(ek)), int(er[ek])])
	var sp_txt := (" + 灵石%d" % tsp) if tsp > 0 else ""
	return "年贡：银两%d%s · 差事需：%s" % [ts, sp_txt, " ".join(er_parts)]

func _affiliate_with_sect(sect_data: Dictionary) -> void:
	var sid := String(sect_data.get("id", sect_data.get("name", "sect")))
	for s in affiliated_sects:
		if String(s.get("id", "")) == sid:
			return
	var grade := int(sect_data.get("grade", 9))
	var rec := {
		"id": sid,
		"name": String(sect_data.get("name", "上宗")),
		"grade": grade,
		"grade_label": String(sect_data.get("grade_label", "九品外围宗门")),
		"tribute_silver": int(sect_data.get("tribute_silver", 40)),
		"tribute_spirit": int(sect_data.get("tribute_spirit", 0)),
		"yearly_gift": sect_data.get("yearly_gift", {}).duplicate(true),
		"joined_year": year,
		"favor": 30,
		"contribution": 0,
		"guard_bond": 0,
		"guard_retained": false,
		"errand_req": _roll_sect_errand_req(grade, true),
		"guard_realm_order": int(sect_data.get("guard_realm_order", 2)),
		"empower_max_order": int(sect_data.get("empower_max_order", 2)),
		"camp_grid": Vector2i(-1, -1),
		"missed_tributes": 0,
	}
	rec["tribute_status_text"] = _format_sect_tribute_text(rec)
	affiliated_sects.append(rec)
	_sync_affiliated_sect_mirror()

func _sync_affiliated_sect_mirror() -> void:
	affiliated_sect = affiliated_sects[0] if not affiliated_sects.is_empty() else {}
	affiliation_changed.emit(affiliated_sect)
	affiliations_changed.emit(affiliated_sects)

func _remove_affiliated_sect_by_id(sect_id: String) -> Dictionary:
	for i in range(affiliated_sects.size()):
		if String(affiliated_sects[i].get("id", "")) == sect_id or String(affiliated_sects[i].get("name", "")) == sect_id:
			var removed: Dictionary = affiliated_sects[i]
			affiliated_sects.remove_at(i)
			_sync_affiliated_sect_mirror()
			return removed
	return {}

func _adjust_sect_favor(sect_id: String, delta: int) -> void:
	for i in range(affiliated_sects.size()):
		if String(affiliated_sects[i].get("id", "")) == sect_id:
			affiliated_sects[i]["favor"] = clampi(int(affiliated_sects[i].get("favor", 30)) + delta, 0, 100)
			_sync_affiliated_sect_mirror()
			return

func set_sect_camp_grid(sect_id: String, grid_pos: Vector2i) -> void:
	for i in range(affiliated_sects.size()):
		if String(affiliated_sects[i].get("id", "")) == sect_id:
			affiliated_sects[i]["camp_grid"] = grid_pos
			_sync_affiliated_sect_mirror()
			return

func get_leave_sect_options(sect_id: String = "") -> Dictionary:
	var sect := _find_affiliated_sect(sect_id)
	if sect.is_empty():
		return {}
	var years_aff := year - int(sect.get("joined_year", year))
	var trib_s := int(sect.get("tribute_silver", 40)) * 4
	var trib_sp := maxi(40, int(sect.get("tribute_spirit", 0)) * 4)
	var redeem_cost := {"silver": trib_s, "spirit_stone": trib_sp}
	var can_redeem := years_aff >= 3 and can_afford(redeem_cost)
	var redeem_reason := ""
	if years_aff < 3:
		redeem_reason = "需附属满 3 年（当前 %d 年）" % years_aff
	elif not can_afford(redeem_cost):
		redeem_reason = "需银两 %d + 灵石 %d 赎身礼" % [trib_s, trib_sp]

	var guard_ord := int(sect.get("guard_realm_order", 2))
	var my_ord := get_highest_realm_order()
	var can_indep := my_ord >= guard_ord
	var indep_reason := "" if can_indep else "需门内最高修士达【%s】方能压服驻寨护法自立" % RealmData.get_realm(RealmData.REALM_ORDER[clampi(guard_ord, 0, RealmData.REALM_ORDER.size() - 1)]).name

	return {
		"sect": sect,
		"years_affiliated": years_aff,
		"redeem_cost": redeem_cost,
		"can_redeem": can_redeem,
		"redeem_reason": redeem_reason,
		"can_independent": can_indep,
		"independent_reason": indep_reason,
		"can_betray": true,
	}

func leave_affiliated_sect(sect_id: String = "", mode: String = "redeem") -> Dictionary:
	var sect := _find_affiliated_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "message": "未找到该附属宗门"}
	var sid := String(sect.id)
	var sname := String(sect.name)

	match mode:
		"redeem":
			var opts := get_leave_sect_options(sid)
			if int(opts.years_affiliated) < 3:
				return {"ok": false, "message": "附属未满 3 年，无法和平赎身！"}
			if not spend_resources(opts.redeem_cost):
				return {"ok": false, "message": opts.redeem_reason}
			_remove_affiliated_sect_by_id(sid)
			var msg_r := "备齐厚礼和平赎身，【%s】驻寨长老拱手辞行。" % sname
			log_message.emit(msg_r, "gold")
			return {"ok": true, "mode": "redeem", "message": msg_r}
		"independent":
			if get_highest_realm_order() < int(sect.get("guard_realm_order", 2)):
				return {"ok": false, "message": "宗门实力尚不足以压服驻寨护法！"}
			_remove_affiliated_sect_by_id(sid)
			add_resources({"morale": 10.0})
			var msg_i := "强者自立！门中大能威压惊退驻寨护法，体面脱离【%s】，全宗士气 +10！" % sname
			log_message.emit(msg_i, "gold")
			return {"ok": true, "mode": "independent", "message": msg_i}
		"betray":
			var removed := _remove_affiliated_sect_by_id(sid)
			add_resources({"morale": -15.0})
			_punitive_wars.append({"sect": removed, "months_left": rng.randi_range(3, 6)})
			var msg_b := "叛宗决裂！【%s】驻寨怒而撤营，全宗士气 -15，数月后恐遭上宗兴师问罪！" % sname
			AudioManager.play_sfx("cataclysm_horn")
			log_message.emit(msg_b, "danger")
			return {"ok": true, "mode": "betray", "message": msg_b}
		_:
			return {"ok": false, "message": "未知脱离方式"}

func consult_sect_elder(sect_id: String = "") -> Dictionary:
	var sect := _find_affiliated_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "message": "尚未附属该宗门"}
	var used_favor := false
	if int(sect.get("favor", 0)) >= 20:
		_adjust_sect_favor(String(sect.id), -20)
		used_favor = true
	elif not spend_resources({"spirit_stone": 20}):
		return {"ok": false, "message": "请教驻寨长老需好感 ≥ 20 或灵石 20"}

	var best := get_best_prodigy()
	if not best.is_empty():
		var idx := _find_resident_idx(int(best.uid))
		if idx >= 0:
			var r_c := residents[idx]
			r_c["manual_mastery"] = minf(get_resident_mastery_cap(r_c), float(r_c.get("manual_mastery", 0.0)) + 12.0)
			r_c["qi_exp"] = float(r_c.get("qi_exp", 0.0)) + 60.0
			residents[idx] = r_c
			_sync_disciples_projection()
			_notify_roster_changed()
	add_resources({"pill": 1})
	AudioManager.play_sfx("pill_chime")
	var elder_label := "驻寨长老"
	var u_sect := find_universe_sect(String(sect.get("id", "")))
	var elders := SectRosterSystem.get_sect_elders(u_sect)
	if not elders.is_empty():
		var e0: Dictionary = elders[0]
		elder_label = "%s【%s】" % [String(e0.get("role_title", "长老")), String(e0.get("name", "长老"))]
	var msg := "向【%s】%s请教道法（%s），门人功法熟练度 +12%%、灵气 +60 并获赐回元丹 ×1！" % [sect.name, elder_label, "耗好感20" if used_favor else "耗灵石20"]
	log_message.emit(msg, "jade")
	return {"ok": true, "message": msg}

func get_sect_vault_items(sect_id: String = "") -> Array[Dictionary]:
	var sect := _find_affiliated_sect(sect_id)
	if sect.is_empty():
		return []
	return GameData.get_sect_vault_items(sect)

func add_sect_contribution(sect_id: String, delta: int) -> void:
	if not sect_id.is_empty():
		var next_c := maxi(0, int(sect_contrib.get(sect_id, 0)) + delta)
		sect_contrib[sect_id] = next_c
		sect_ranks[sect_id] = SectGenerator.get_rank_for_contrib(next_c)
	for i in range(affiliated_sects.size()):
		if sect_id.is_empty() or String(affiliated_sects[i].get("id", "")) == sect_id:
			var sid := String(affiliated_sects[i].get("id", ""))
			var updated_c := maxi(0, int(affiliated_sects[i].get("contribution", 0)) + delta)
			affiliated_sects[i]["contribution"] = updated_c
			if not sid.is_empty():
				sect_contrib[sid] = updated_c
				sect_ranks[sid] = SectGenerator.get_rank_for_contrib(updated_c)
			_sync_affiliated_sect_mirror()
			if not sect_id.is_empty():
				return

func redeem_sect_vault_item(sect_id: String, item_id: String) -> Dictionary:
	var sidx := -1
	for i in range(affiliated_sects.size()):
		if sect_id.is_empty() or String(affiliated_sects[i].get("id", "")) == sect_id or String(affiliated_sects[i].get("name", "")) == sect_id:
			sidx = i
			break
	if sidx < 0:
		return {"ok": false, "message": "未找到该附属宗门"}
	var sect: Dictionary = affiliated_sects[sidx]
	var items := GameData.get_sect_vault_items(sect)
	var chosen: Dictionary = {}
	for it in items:
		if String(it.get("id", "")) == item_id or String(it.get("item_id", "")) == item_id:
			chosen = it
			break
	if chosen.is_empty():
		return {"ok": false, "message": "上宗宝库中无此兑换项"}
	if bool(chosen.get("locked", false)):
		return {"ok": false, "message": "宗门职阶未解锁（需【%s】，贡献 %d）" % [String(chosen.get("unlock_rank_label", "")), int(chosen.get("required_contrib", 0))]}
	var cost_c := int(chosen.get("cost_contrib", 30))
	var cur_c := int(sect.get("contribution", 0))
	if cur_c < cost_c:
		return {"ok": false, "message": "宗门贡献不足（需 %d，当前 %d）" % [cost_c, cur_c]}

	var kind := String(chosen.get("kind", "resource"))
	var target_id := String(chosen.get("item_id", ""))
	match kind:
		"manual":
			if owned_manuals.has(target_id):
				return {"ok": false, "message": "已收录该功法玉简，无需重复兑换"}
			grant_manual(target_id)
		"recipe":
			if owned_pill_recipes.has(target_id):
				return {"ok": false, "message": "已掌握该丹方，无需重复兑换"}
			grant_pill_recipe(target_id)
		"blueprint":
			if owned_artifact_blueprints.has(target_id):
				return {"ok": false, "message": "已掌握该法宝图谱，无需重复兑换"}
			grant_artifact_blueprint(target_id)
		"resource":
			var qty := int(chosen.get("qty", 10))
			add_resources({target_id: qty})
		_:
			return {"ok": false, "message": "未知宝库物品类别"}

	sect["contribution"] = cur_c - cost_c
	affiliated_sects[sidx] = sect
	_sync_affiliated_sect_mirror()
	AudioManager.play_sfx("pill_chime")
	var msg := "向【%s】宝库兑换【%s】（耗贡献 %d，余 %d）！" % [sect.name, String(chosen.get("name", target_id)), cost_c, int(sect.contribution)]
	log_message.emit(msg, "gold")
	return {"ok": true, "contribution_left": int(sect.contribution), "message": msg}

func do_sect_errand(sect_id: String = "") -> Dictionary:
	var sidx := -1
	for i in range(affiliated_sects.size()):
		if sect_id.is_empty() or String(affiliated_sects[i].get("id", "")) == sect_id or String(affiliated_sects[i].get("name", "")) == sect_id:
			sidx = i
			break
	if sidx < 0:
		return {"ok": false, "message": "尚未附属任何宗门"}
	var sect: Dictionary = affiliated_sects[sidx]
	var req: Dictionary = sect.get("errand_req", {"grain": 10})
	if not spend_resources(req):
		return {"ok": false, "message": "宗门差事物资不足（%s）" % String(sect.get("tribute_status_text", ""))}
	sect["contribution"] = int(sect.get("contribution", 0)) + 40
	sect["favor"] = mini(100, int(sect.get("favor", 30)) + 8)
	sect["errand_req"] = _roll_sect_errand_req(int(sect.get("grade", 9)), false)
	sect["tribute_status_text"] = _format_sect_tribute_text(sect)
	affiliated_sects[sidx] = sect
	add_resources({"spirit_stone": 12})
	_sync_affiliated_sect_mirror()
	AudioManager.play_sfx("ui_click")
	var msg := "圆满完成【%s】外门差事！宗门贡献 +40（总 %d）、好感 +8、赏灵石 +12！" % [sect.name, int(sect.contribution)]
	log_message.emit(msg, "jade")
	return {"ok": true, "contribution": int(sect.contribution), "favor": int(sect.favor), "message": msg}

func interact_suzerain_guard(sect_id: String = "", mode: String = "teach") -> Dictionary:
	var sidx := -1
	for i in range(affiliated_sects.size()):
		if sect_id.is_empty() or String(affiliated_sects[i].get("id", "")) == sect_id or String(affiliated_sects[i].get("name", "")) == sect_id:
			sidx = i
			break
	if sidx < 0:
		return {"ok": false, "message": "尚未附属该宗门"}
	var sect: Dictionary = affiliated_sects[sidx]
	if bool(sect.get("guard_retained", false)):
		return {"ok": false, "message": "【%s】护法长老已留任加入本宗！" % sect.name}
	var years_aff := year - int(sect.get("joined_year", year))
	var favor := int(sect.get("favor", 30))
	var bond := int(sect.get("guard_bond", 0))

	match mode:
		"teach":
			if years_aff < 2 or favor < 55:
				return {"ok": false, "message": "护法指点需附属满 2 年（当前 %d 年）且好感 ≥ 55（当前 %d）" % [years_aff, favor]}
			var best := get_best_prodigy()
			if not best.is_empty():
				var ridx := _find_resident_idx(int(best.uid))
				if ridx >= 0:
					var r_g := residents[ridx]
					r_g["manual_mastery"] = minf(get_resident_mastery_cap(r_g), float(r_g.get("manual_mastery", 0.0)) + 14.0)
					r_g["qi_exp"] = float(r_g.get("qi_exp", 0.0)) + 120.0
					residents[ridx] = r_g
			var taught_manual := ""
			for vit in GameData.get_sect_vault_items(sect):
				if String(vit.get("kind", "")) == "manual":
					var mid := String(vit.get("item_id", ""))
					if not owned_manuals.has(mid) and (bond >= 20 or rng.randf() < 0.45):
						grant_manual(mid)
						taught_manual = String(vit.get("name", mid))
						break
			sect["guard_bond"] = mini(100, bond + 25)
			affiliated_sects[sidx] = sect
			_sync_affiliated_sect_mirror()
			_sync_disciples_projection()
			residents_changed.emit(residents)
			disciples_changed.emit(disciples)
			AudioManager.play_sfx("pill_chime")
			var msg := "【护法传道】%s 驻寨护法倾囊指点，门人熟练度 +14%%、修为 +120（羁绊 %d）" % [sect.name, int(sect.guard_bond)]
			if not taught_manual.is_empty():
				msg += "，并私授【%s】！" % taught_manual
			log_message.emit(msg, "gold")
			return {"ok": true, "guard_bond": int(sect.guard_bond), "taught_manual": taught_manual, "message": msg}
		"retain":
			if years_aff < 3 or bond < 60 or favor < 80:
				return {"ok": false, "message": "留任护法需附属 ≥ 3 年（%d）、羁绊 ≥ 60（%d）且好感 ≥ 80（%d）" % [years_aff, bond, favor]}
			var elder_uid := _next_uid
			_next_uid += 1
			var target_realm := "jindan" if int(sect.get("guard_realm_order", 3)) >= 4 else "zhuji"
			var u_sect_ret := find_universe_sect(String(sect.get("id", "")))
			var chosen_elder_npc: Dictionary = {}
			for e_cand in SectRosterSystem.get_sect_elders(u_sect_ret):
				var est := get_sect_npc_state(String(e_cand.get("id", "")))
				if not bool(est.get("recruited", false)):
					chosen_elder_npc = e_cand
					break
			var elder: Dictionary = {}
			var rcfg: Dictionary = {}
			if not chosen_elder_npc.is_empty():
				elder = SectRosterSystem.convert_npc_to_resident(chosen_elder_npc, elder_uid, get_all_manuals())
				elder["origin"] = "%s留任护法" % sect.name
				rcfg = GameData.get_realm(String(elder.get("realm", target_realm)))
				var e_mid := String(elder.get("manual", ""))
				if not e_mid.is_empty():
					grant_manual(e_mid)
				var enid := String(chosen_elder_npc.get("id", ""))
				var nst := get_sect_npc_state(enid)
				nst["recruited"] = true
				nst["favor"] = 100
				sect_npc_states[enid] = nst
			else:
				elder = GeneticsSystem.create_disciple_candidate(elder_uid, rng, "human", maxi(3, current_era))
				elder["realm"] = target_realm
				elder["sub_stage"] = 1
				rcfg = GameData.get_realm(target_realm)
				elder["max_lifespan"] = int(rcfg.lifespan)
				elder["shouyuan"] = int(rcfg.lifespan)
				elder["qi_req"] = RealmData.get_qi_requirement(target_realm, 1)
				elder["age"] = rng.randi_range(48, 86)
				elder["origin"] = "%s留任护法" % sect.name
				elder["dao_heart"] = 92.0
				for vit in GameData.get_sect_vault_items(sect):
					if String(vit.get("kind", "")) == "manual":
						var mid := String(vit.get("item_id", ""))
						grant_manual(mid)
						elder["manual"] = mid
						break
			elder = GeneticsSystem.refresh_aptitude_labels(elder)
			residents.append(elder)
			sect["guard_retained"] = true
			affiliated_sects[sidx] = sect
			_sync_affiliated_sect_mirror()
			_recompute_all()
			residents_changed.emit(residents)
			disciples_changed.emit(disciples)
			resources_changed.emit(resources)
			AudioManager.play_sfx("era_gong")
			var msg_ret := "【大德归心】%s 护法长老【%s】（%s）感念宗门厚意，正式脱离上宗留任我宗长老！" % [sect.name, String(elder.get("name", "护法")), String(rcfg.name)]
			log_message.emit(msg_ret, "gold")
			return {"ok": true, "resident": elder, "message": msg_ret}
		_:
			return {"ok": false, "message": "未知护法互动模式"}

func promote_resident_to_sect(uid: int, sect_id: String = "") -> Dictionary:
	var ridx := _find_resident_idx(uid)
	if ridx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	var sidx := -1
	for i in range(affiliated_sects.size()):
		if sect_id.is_empty() or String(affiliated_sects[i].get("id", "")) == sect_id or String(affiliated_sects[i].get("name", "")) == sect_id:
			sidx = i
			break
	if sidx < 0:
		return {"ok": false, "message": "尚未附属该宗门，无法举荐进修"}
	var r: Dictionary = residents[ridx]
	if int(r.get("away_months", 0)) > 0:
		return {"ok": false, "message": "【%s】正在外宗进修途中（剩 %d 月）" % [r.name, int(r.away_months)]}
	if int(r.get("age", 18)) < 14:
		return {"ok": false, "message": "年岁尚幼（需 ≥ 14 岁）方可举荐上宗"}
	var sect: Dictionary = affiliated_sects[sidx]
	unassign_worker(uid)
	var months := rng.randi_range(6, 12)
	r["away_months"] = months
	r["away_sect_id"] = String(sect.id)
	r["cultivator_order"] = "idle"
	residents[ridx] = r
	sect["contribution"] = int(sect.get("contribution", 0)) + 25
	sect["favor"] = mini(100, int(sect.get("favor", 30)) + 10)
	affiliated_sects[sidx] = sect
	_sync_affiliated_sect_mirror()
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("era_gong")
	var msg := "举荐【%s】赴上宗【%s】进修 %d 月！立刻获得上宗贡献 +25、好感 +10。" % [r.name, sect.name, months]
	log_message.emit(msg, "gold")
	return {"ok": true, "away_months": months, "sect_id": String(sect.id), "message": msg}

func _find_affiliated_sect(sect_id: String = "") -> Dictionary:
	if affiliated_sects.is_empty():
		return {}
	if sect_id.is_empty():
		return affiliated_sects[0]
	for s in affiliated_sects:
		if String(s.get("id", "")) == sect_id or String(s.get("name", "")) == sect_id:
			return s
	return {}

func _ensure_sects_universe() -> void:
	var all_manuals := ManualRegistry.get_all_manuals(world_seed)
	if sects_universe.is_empty():
		sects_universe = SectGenerator.generate_universe(world_seed, all_manuals)
		return
	for i in range(sects_universe.size()):
		var s: Dictionary = sects_universe[i]
		var r_var: Variant = s.get("roster", [])
		if typeof(r_var) != TYPE_ARRAY or (r_var as Array).is_empty():
			SectRosterSystem.attach_roster_to_sect(s, world_seed, all_manuals)
			sects_universe[i] = s

func get_all_manuals() -> Dictionary:
	return ManualRegistry.get_all_manuals(world_seed)

func get_sects_universe() -> Array[Dictionary]:
	_ensure_sects_universe()
	return sects_universe

func find_universe_sect(sect_id: String) -> Dictionary:
	_ensure_sects_universe()
	for s in sects_universe:
		if String(s.get("id", "")) == sect_id or String(s.get("name", "")) == sect_id:
			return s
	return {}

func get_sect_roster(sect_id: String) -> Array[Dictionary]:
	var s := find_universe_sect(sect_id)
	if s.is_empty():
		return []
	var out: Array[Dictionary] = []
	var raw_r: Variant = s.get("roster", [])
	if typeof(raw_r) == TYPE_ARRAY:
		for item in (raw_r as Array):
			if item is Dictionary:
				out.append(item)
	return out

func get_sect_npc_state(npc_id: String) -> Dictionary:
	var st_v: Variant = sect_npc_states.get(npc_id, {})
	if st_v is Dictionary and not (st_v as Dictionary).is_empty():
		return (st_v as Dictionary).duplicate(true)
	return {"favor": 20, "recruited": false, "last_action_month": -99, "last_spar_month": -99, "spar_wins": 0}

func get_sect_npc_recruit_cost(sect: Dictionary, npc: Dictionary) -> Dictionary:
	var tier := String(sect.get("tier", "downstream"))
	var role := String(npc.get("role", "prodigy"))
	var cost: Dictionary = {}
	match tier:
		"supreme":
			cost = {"spirit_stone": 420, "spirit_jade": 6}
		"upstream":
			cost = {"spirit_stone": 240, "spirit_jade": 2}
		"midstream":
			cost = {"spirit_stone": 140, "silver": 200}
		_:
			cost = {"spirit_stone": 65, "silver": 120}
	if role in ["grand_elder", "sect_master"]:
		cost["spirit_stone"] = int(round(float(cost.get("spirit_stone", 80)) * 1.4))
	var sid := String(sect.get("id", ""))
	if conquered_targets.has("rival_sect:" + sid) or is_subordinate_sect(sid):
		for k in cost.keys():
			cost[k] = maxi(1, int(cost[k]) / 2)
	return cost

func can_recruit_sect_npc(sect_id: String, npc_id: String) -> Dictionary:
	var sect := find_universe_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "reason": "未找到目标宗门"}
	var npc := SectRosterSystem.find_npc_in_sect(sect, npc_id)
	if npc.is_empty():
		return {"ok": false, "reason": "未找到该宗门人物"}
	var st := get_sect_npc_state(npc_id)
	if bool(st.get("recruited", false)):
		return {"ok": false, "reason": "该人物已归入本宗门下"}
	var sid := String(sect.get("id", sect_id))
	var tier := String(sect.get("tier", "downstream"))
	var role := String(npc.get("role", "prodigy"))
	var is_conq := conquered_targets.has("rival_sect:" + sid)
	var is_sub := is_subordinate_sect(sid)
	var is_aff := not _find_affiliated_sect(sid).is_empty()
	var favor := int(st.get("favor", 20))
	var contrib := get_sect_contrib(sid)
	if role == "sect_master" and not is_conq and not is_sub:
		return {"ok": false, "reason": "宗主镇守山门不可私下挖角（须踏平该宗或收编为附属下宗）"}
	if not is_conq and not is_sub:
		var req_favor := 60 if tier in ["downstream", "minor"] else 70
		if favor < req_favor:
			return {"ok": false, "reason": "个人好感不足（需 %d，当前 %d；可通过拜访请益或论道切磋提升）" % [req_favor, favor]}
		if tier in ["supreme", "upstream"] and not is_aff and contrib < 120:
			return {"ok": false, "reason": "高阶宗门招揽需先附属该宗或宗门贡献达 120（当前 %d）" % contrib}
	var cost := get_sect_npc_recruit_cost(sect, npc)
	if not can_afford(cost):
		return {"ok": false, "reason": "礼聘资源不足（需灵石 %d%s）" % [
			int(cost.get("spirit_stone", 0)),
			(" / 灵玉 %d" % int(cost.get("spirit_jade", 0))) if cost.has("spirit_jade") else ((" / 银两 %d" % int(cost.get("silver", 0))) if cost.has("silver") else "")
		]}
	return {"ok": true, "cost": cost, "reason": ""}

func interact_sect_npc(sect_id: String, npc_id: String, mode: String = "visit") -> Dictionary:
	var sect := find_universe_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "message": "未找到该宗门"}
	var npc := SectRosterSystem.find_npc_in_sect(sect, npc_id)
	if npc.is_empty():
		return {"ok": false, "message": "未找到该宗门人物"}
	var sid := String(sect.get("id", sect_id))
	var sname := String(sect.get("name", sid))
	var nname := String(npc.get("name", "名宿"))
	var rtitle := String(npc.get("role_title", "长老"))
	var st := get_sect_npc_state(npc_id)
	var cur_total_m := year * 12 + month
	var npc_realm_ord := int(RealmData.get_realm(String(npc.get("realm", "zhuji"))).get("order", 3))
	var best := get_best_prodigy()
	if best.is_empty() and not residents.is_empty():
		best = residents[0]

	match mode:
		"visit":
			var tier := String(sect.get("tier", "downstream"))
			var gift_cost: Dictionary = {"silver": 35}
			match tier:
				"supreme": gift_cost = {"spirit_stone": 45}
				"upstream": gift_cost = {"spirit_stone": 28}
				"midstream": gift_cost = {"spirit_stone": 16}
			if not spend_resources(gift_cost):
				return {"ok": false, "message": "拜山薄礼不足（需%s）" % ("灵石 %d" % int(gift_cost.get("spirit_stone", 0)) if gift_cost.has("spirit_stone") else "银两 35")}
			var new_favor := mini(100, int(st.get("favor", 20)) + 12)
			st["favor"] = new_favor
			st["last_action_month"] = cur_total_m
			sect_npc_states[npc_id] = st
			add_universe_sect_contrib(sid, 15)
			var qi_add := float(80 + npc_realm_ord * 40)
			if not best.is_empty():
				var ridx := _find_resident_idx(int(best.uid))
				if ridx >= 0:
					var rb: Dictionary = residents[ridx]
					rb["manual_mastery"] = minf(get_resident_mastery_cap(rb), float(rb.get("manual_mastery", 0.0)) + 8.0)
					rb["qi_exp"] = float(rb.get("qi_exp", 0.0)) + qi_add
					residents[ridx] = rb
			var taught := ""
			var npc_mid := String(npc.get("manual", ""))
			if not npc_mid.is_empty() and not owned_manuals.has(npc_mid):
				if new_favor >= 85 or (new_favor >= 60 and rng.randf() < 0.35):
					grant_manual(npc_mid)
					taught = String(npc.get("manual_name", npc_mid))
			_sync_disciples_projection()
			_notify_roster_changed()
			AudioManager.play_sfx("pill_chime")
			var vmsg := "拜访【%s】%s %s：好感 +12（%d/100）、宗门贡献 +15、门人修为 +%.0f、熟练度 +8%%！" % [sname, rtitle, nname, new_favor, qi_add]
			if not taught.is_empty():
				vmsg += " 对方颇为赏识，倾囊相授本宗秘传 %s！" % taught
			log_message.emit(vmsg, "jade")
			return {"ok": true, "favor": new_favor, "taught_manual": taught, "message": vmsg}

		"spar":
			if int(st.get("last_spar_month", -99)) >= cur_total_m:
				return {"ok": false, "message": "本月已与 %s 论道切磋过，请下月再邀战。" % nname}
			if best.is_empty():
				return {"ok": false, "message": "宗门暂无可出战论道的门人"}
			var my_pow := float(best.get("evaluation", {}).get("power", 45))
			var npc_pow := float(npc.get("power", 120))
			var win := my_pow >= npc_pow * 0.85
			var f_gain := 18 if win else 8
			var new_favor_s := mini(100, int(st.get("favor", 20)) + f_gain)
			st["favor"] = new_favor_s
			st["last_spar_month"] = cur_total_m
			if win:
				st["spar_wins"] = int(st.get("spar_wins", 0)) + 1
			sect_npc_states[npc_id] = st
			add_universe_sect_contrib(sid, 25 if win else 10)
			var ridx_s := _find_resident_idx(int(best.uid))
			var qi_gain_s := float(120 + npc_realm_ord * 55) if win else float(65 + npc_realm_ord * 25)
			var mast_gain := 16.0 if win else 9.0
			if ridx_s >= 0:
				var rs: Dictionary = residents[ridx_s]
				rs["manual_mastery"] = minf(get_resident_mastery_cap(rs), float(rs.get("manual_mastery", 0.0)) + mast_gain)
				rs["qi_exp"] = float(rs.get("qi_exp", 0.0)) + qi_gain_s
				if win:
					rs["dao_heart"] = minf(100.0, float(rs.get("dao_heart", 80.0)) + 5.0)
				residents[ridx_s] = rs
			var learned := ""
			var smid := String(npc.get("manual", ""))
			if win and not smid.is_empty() and not owned_manuals.has(smid) and (new_favor_s >= 50 or rng.randf() < 0.45):
				grant_manual(smid)
				learned = String(npc.get("manual_name", smid))
			_sync_disciples_projection()
			_notify_roster_changed()
			AudioManager.play_sfx("era_gong" if win else "ui_click")
			var smsg := ""
			if win:
				smsg = "【论道大胜】%s 力压【%s】%s %s（战力 %.0f vs %.0f）！好感 +%d（%d）、贡献 +25、熟练度 +16%%、修为 +%.0f！" % [
					String(best.get("name", "门人")), sname, rtitle, nname, my_pow, npc_pow, f_gain, new_favor_s, qi_gain_s
				]
				if not learned.is_empty():
					smsg += " 阵前观法悟透 %s！" % learned
			else:
				smsg = "【论道切磋】%s 与【%s】%s %s 切磋落败（%.0f vs %.0f），仍获实战领悟：熟练度 +9%%、修为 +%.0f、好感 +%d！" % [
					String(best.get("name", "门人")), sname, rtitle, nname, my_pow, npc_pow, qi_gain_s, f_gain
				]
			log_message.emit(smsg, "gold" if win else "jade")
			return {"ok": true, "victory": win, "favor": new_favor_s, "learned_manual": learned, "message": smsg}

		"recruit":
			var chk := can_recruit_sect_npc(sid, npc_id)
			if not bool(chk.get("ok", false)):
				return {"ok": false, "message": String(chk.get("reason", "招揽条件未满足"))}
			var cost: Dictionary = chk.get("cost", {})
			if not spend_resources(cost):
				return {"ok": false, "message": "礼聘资源不足"}
			var new_uid := _next_uid
			_next_uid += 1
			var rec_res := SectRosterSystem.convert_npc_to_resident(npc, new_uid, get_all_manuals())
			rec_res = GeneticsSystem.refresh_aptitude_labels(rec_res)
			residents.append(rec_res)
			var r_mid := String(rec_res.get("manual", ""))
			if not r_mid.is_empty():
				grant_manual(r_mid)
			st["recruited"] = true
			st["favor"] = 100
			sect_npc_states[npc_id] = st
			_recompute_all()
			residents_changed.emit(residents)
			disciples_changed.emit(disciples)
			resources_changed.emit(resources)
			AudioManager.play_sfx("era_gong")
			var rmsg := "【名宿归心】成功礼聘【%s】%s %s（%s · 战力 %d）加入本宗，并携来传承 %s！" % [
				sname, rtitle, nname, String(npc.get("realm_name", "")), int(npc.get("power", 0)), String(npc.get("manual_name", ""))
			]
			log_message.emit(rmsg, "gold")
			return {"ok": true, "resident": rec_res, "message": rmsg}

		_:
			return {"ok": false, "message": "未知互动方式"}

func get_sect_contrib(sect_id: String) -> int:
	var aff := _find_affiliated_sect(sect_id)
	if not aff.is_empty():
		return maxi(int(sect_contrib.get(sect_id, 0)), int(aff.get("contribution", 0)))
	return int(sect_contrib.get(sect_id, 0))

func get_sect_rank(sect_id: String) -> String:
	var c := get_sect_contrib(sect_id)
	var r := SectGenerator.get_rank_for_contrib(c)
	sect_ranks[sect_id] = r
	return r

func add_universe_sect_contrib(sect_id: String, delta: int) -> int:
	var cur := get_sect_contrib(sect_id)
	var next_c := maxi(0, cur + delta)
	sect_contrib[sect_id] = next_c
	sect_ranks[sect_id] = SectGenerator.get_rank_for_contrib(next_c)
	for i in range(affiliated_sects.size()):
		if String(affiliated_sects[i].get("id", "")) == sect_id:
			affiliated_sects[i]["contribution"] = next_c
			_sync_affiliated_sect_mirror()
			break
	return next_c

func get_sect_vault_items_for_sect(sect: Dictionary) -> Array[Dictionary]:
	if sect.is_empty():
		return []
	var merged := sect.duplicate(true)
	var sid := String(merged.get("id", ""))
	if not merged.has("contribution"):
		merged["contribution"] = get_sect_contrib(sid)
	if not merged.has("world_seed"):
		merged["world_seed"] = world_seed
	return GameData.get_sect_vault_items(merged)

func redeem_universe_vault_manual(sect_id: String, manual_id: String) -> Dictionary:
	var sect := find_universe_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "message": "未找到该宗门"}
	var items := get_sect_vault_items_for_sect(sect)
	var chosen: Dictionary = {}
	for it in items:
		if String(it.get("kind", "")) == "manual" and (String(it.get("item_id", "")) == manual_id or String(it.get("id", "")) == manual_id):
			chosen = it
			break
	if chosen.is_empty():
		return {"ok": false, "message": "该宗门藏经阁中无此功法"}
	var cur_c := get_sect_contrib(sect_id)
	var req_c := int(chosen.get("required_contrib", 0))
	if cur_c < req_c:
		return {"ok": false, "message": "需达到【%s】（贡献 %d，当前 %d）方可兑换" % [String(chosen.get("unlock_rank_label", "")), req_c, cur_c]}
	var cost_c := int(chosen.get("cost_contrib", 25))
	if cur_c < cost_c:
		return {"ok": false, "message": "宗门贡献不足（需 %d，当前 %d）" % [cost_c, cur_c]}
	var target_id := String(chosen.get("item_id", ""))
	if owned_manuals.has(target_id):
		return {"ok": false, "message": "已收录该功法玉简，无需重复兑换"}
	if not grant_manual(target_id):
		return {"ok": false, "message": "未能收录功法玉简"}
	add_universe_sect_contrib(sect_id, -cost_c)
	AudioManager.play_sfx("pill_chime")
	var msg := "从【%s】藏经阁兑换【%s】（耗贡献 %d）！" % [String(sect.get("name", sect_id)), String(chosen.get("name", target_id)), cost_c]
	log_message.emit(msg, "gold")
	return {"ok": true, "message": msg, "manual_id": target_id}

func get_player_sect_grade() -> int:
	var best_order := 0
	for r in residents:
		var r_order := int(GameData.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if r_order > best_order:
			best_order = r_order
	return clampi(9 - maxi(current_era, best_order / 2), 1, 9)

func is_subordinate_sect(sect_id: String) -> bool:
	for s in subordinate_sects:
		if String(s.get("id", "")) == sect_id:
			return true
	return false

func recruit_minor_sect(sect_id: String) -> Dictionary:
	var sect := find_universe_sect(sect_id)
	if sect.is_empty():
		return {"ok": false, "message": "未找到目标小宗门"}
	var check := SectGenerator.can_recruit_minor_sect(sect, get_player_sect_grade(), subordinate_sects)
	if not bool(check.get("ok", false)):
		return {"ok": false, "message": String(check.get("reason", "无法收编"))}
	var rcost: Dictionary = SectGenerator.get_recruit_cost(sect)
	if not can_afford(rcost):
		return {"ok": false, "message": "拉拢条件不足：需灵石 %d、银两 %d、灵谷 %d" % [int(rcost.get("spirit_stone", 0)), int(rcost.get("silver", 0)), int(rcost.get("grain", 0))]}
	spend_resources(rcost)
	var sub := SectGenerator.recruit_minor_sect(sect, year)
	subordinate_sects.append(sub)
	subordinate_sects_changed.emit(subordinate_sects)
	AudioManager.play_sfx("era_gong")
	var upkeep: Dictionary = sub.get("monthly_upkeep", {})
	var msg := "【收服下宗】耗资灵石%d/银两%d/灵谷%d，【%s】归附本宗（月供灵石%d/银%d）！" % [
		int(rcost.get("spirit_stone", 0)), int(rcost.get("silver", 0)), int(rcost.get("grain", 0)),
		String(sub.get("name", sect_id)), int(upkeep.get("spirit_stone", 0)), int(upkeep.get("silver", 0))
	]
	log_message.emit(msg, "gold")
	return {"ok": true, "sub_sect": sub, "message": msg}

func dispatch_subordinate_errand(sect_id: String, errand_type: String = "gather") -> Dictionary:
	for i in range(subordinate_sects.size()):
		if String(subordinate_sects[i].get("id", "")) == sect_id:
			var res := SectGenerator.dispatch_subordinate_errand(subordinate_sects[i], errand_type, rng)
			if not bool(res.get("ok", false)):
				return res
			subordinate_sects[i] = res.get("sub_sect", subordinate_sects[i])
			var rewards: Dictionary = res.get("rewards", {})
			if not rewards.is_empty():
				add_resources(rewards)
			subordinate_sects_changed.emit(subordinate_sects)
			AudioManager.play_sfx("ui_click")
			log_message.emit(String(res.get("message", "下宗差事完成！")), "jade")
			return res
	return {"ok": false, "message": "未找到该附属下宗"}

func collect_subordinate_tribute(sect_id: String) -> Dictionary:
	for i in range(subordinate_sects.size()):
		if String(subordinate_sects[i].get("id", "")) == sect_id:
			var sub: Dictionary = subordinate_sects[i]
			if int(sub.get("tribute_collected_year", -1)) >= year:
				return {"ok": false, "message": "【%s】今年岁贡已收取" % String(sub.get("name", sect_id))}
			var res := SectGenerator.collect_subordinate_tribute(sub)
			if not bool(res.get("ok", false)):
				return res
			var updated: Dictionary = (res.get("sub_sect", sub) as Dictionary).duplicate(true)
			updated["tribute_collected_year"] = year
			subordinate_sects[i] = updated
			var rewards: Dictionary = res.get("rewards", {})
			if not rewards.is_empty():
				add_resources(rewards)
			subordinate_sects_changed.emit(subordinate_sects)
			AudioManager.play_sfx("pill_chime")
			log_message.emit(String(res.get("message", "收取岁贡！")), "gold")
			return res
	return {"ok": false, "message": "未找到该附属下宗"}

func get_unit_realm_stats(uid_or_resident: Variant) -> Dictionary:
	var res: Dictionary = {}
	if uid_or_resident is Dictionary:
		res = uid_or_resident as Dictionary
	else:
		res = get_resident(int(uid_or_resident))
	if res.is_empty():
		return {}
	return RealmStatsSystem.compute_unit_stats(res, get_all_manuals())

func check_ancient_cave_entry(cave_or_biome: Variant, team_uids: Array) -> Dictionary:
	return CaveWorldSystem.check_ancient_cave_entry(self, cave_or_biome, team_uids)

func _apply_master_empowerment(max_order: int, master_name: String) -> String:
	empower_cooldown_months = rng.randi_range(72, 96)
	if residents.is_empty():
		return "村中无人可受灌顶。"

	# Enforce lifetime once-per-resident limit!
	var target_idx := -1
	for i in range(residents.size()):
		if bool(residents[i].get("empowered", false)):
			continue
		if residents[i].get("realm", "mortal") == "mortal":
			target_idx = i
			if residents[i].get("root_id", "") != "mortal_none":
				break
	if target_idx < 0:
		for i in range(residents.size()):
			if bool(residents[i].get("empowered", false)):
				continue
			var ord := int(RealmData.get_realm(residents[i].get("realm", "mortal")).get("order", 0))
			if ord <= max_order:
				target_idx = i
				break

	if target_idx < 0:
		# All residents already empowered -> gift spirit stones & insight instead
		add_resources({"spirit_stone": 45})
		var r0: Dictionary = residents[0]
		r0["wuxing"] = mini(99, int(r0.get("wuxing", 50)) + 2)
		residents[0] = r0
		_sync_disciples_projection()
		residents_changed.emit(residents)
		return "【高人赠礼】门下众人皆已受过法力灌顶，%s遂留下 45 灵石与悟道真言而去。" % master_name

	var r: Dictionary = residents[target_idx]
	r["empowered"] = true
	if r.get("realm", "mortal") == "mortal":
		if r.get("root_id", "mortal_none") == "mortal_none":
			r["root_id"] = "hidden_wisp"
		r = GeneticsSystem.induct_cultivator(r)
		residents[target_idx] = r
		_recompute_all()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		return "【法力灌顶】%s轻点【%s】眉心为其开脉，初入引气境！（终生限一次）" % [master_name, r.name]
	else:
		# Never skip multiple major realms; advance 1 sub_stage or grant qi_exp
		var cur_ord := int(RealmData.get_realm(r.realm).get("order", 0))
		r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 150.0
		if cur_ord <= 2:
			var subs: Array = RealmData.get_realm(r.realm).get("sub_stages", ["初"])
			if int(r.get("sub_stage", 0)) + 1 < subs.size():
				r["sub_stage"] = int(r.get("sub_stage", 0)) + 1
		r["wuxing"] = mini(99, int(r.get("wuxing", 50)) + 3)
		r = GeneticsSystem.refresh_aptitude_labels(r)
		residents[target_idx] = r
		_recompute_all()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		return "【法力灌顶】%s灌注纯正法力，【%s】修为与悟性精进！" % [master_name, r.name]

# ==================== CULTIVATOR ORDERS & SEASONAL MARKET ====================

func set_resident_cultivator_order(uid: int, order: String) -> bool:
	if not (order in VALID_CULTIVATOR_ORDERS):
		return false
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	residents[idx]["cultivator_order"] = order
	_sync_disciples_projection()
	resident_order_changed.emit(uid, order)
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	return true

func set_resident_auto_assist(uid: int, enabled: bool) -> bool:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return false
	residents[idx]["auto_assist_build"] = enabled
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	return true


func _rebuild_climate_fields() -> void:
	var res: Dictionary = GameData.ClimateTemperatureSystem.rebuild_heat_field(buildings, ambient_temp)
	heat_map = res.get("heat_map", {})
	frost_map = res.get("frost_map", {})
	var hemp_on := false
	for b in buildings:
		if is_building_operational(b) and String(b.get("crop_id", "")) == "warm_hemp":
			hemp_on = true
			break
	winter_clothes_active = hemp_on


func get_tile_temperature(grid_pos: Vector2i) -> float:
	return GameData.ClimateTemperatureSystem.sample_temperature(grid_pos, ambient_temp, heat_map)


func is_tile_frost_protected(grid_pos: Vector2i) -> bool:
	return GameData.ClimateTemperatureSystem.is_frost_protected(grid_pos, frost_map)


func set_building_crop(uid: int, crop_id: String) -> bool:
	var idx := _find_building_idx(uid)
	if idx < 0:
		return false
	var b: Dictionary = buildings[idx]
	if not GameData.CropData.is_crop_building(String(b.get("id", ""))):
		return false
	b["crop_id"] = crop_id
	buildings[idx] = b
	_rebuild_climate_fields()
	building_updated.emit(b)
	return true


func toggle_building_force_heat(uid: int) -> bool:
	var idx := _find_building_idx(uid)
	if idx < 0:
		return false
	var b: Dictionary = buildings[idx]
	var next_val := not bool(b.get("force_heat", false))
	b["force_heat"] = next_val
	if next_val:
		b["heating_active"] = true
	elif ambient_temp >= 10.0:
		b["heating_active"] = false
	buildings[idx] = b
	_rebuild_climate_fields()
	building_updated.emit(b)
	return true


func cultivator_cure_resident(healer_uid: int, target_uid: int) -> bool:
	var h_idx := _find_resident_idx(healer_uid)
	var t_idx := _find_resident_idx(target_uid)
	if h_idx < 0 or t_idx < 0:
		return false
	var h: Dictionary = residents[h_idx]
	if int(GameData.get_realm(String(h.get("realm", "mortal"))).get("order", 0)) < 1:
		return false
	var t: Dictionary = residents[t_idx]
	var t_is_flaw := GeneticsSystem.is_congenital_flaw(t)
	if String(t.get("health_state", "healthy")) != "sick" and not t_is_flaw:
		return false
	if int(resources.get("herb", 0)) >= 1:
		spend_resources({"herb": 1})
	t["health_state"] = "healthy"
	t["illness_name"] = ""
	t["strike_reason"] = ""
	t["sick_days"] = 0
	t["warmth"] = maxf(float(t.get("warmth", 60.0)), 90.0)
	t["mood"] = minf(100.0, float(t.get("mood", 75.0)) + 12.0)
	var h_ord := int(GameData.get_realm(String(h.get("realm", "mortal"))).get("order", 0))
	if t_is_flaw and h_ord >= 2 and (h_ord >= 3 or rng.randf() < 0.45):
		var old_flaw := GeneticsSystem.heal_congenital_trait_in_place(t, "ordinary")
		log_message.emit("【医道通神】修士 %s 运功以灵力涤荡经脉，彻底根治了 %s 的先天【%s】！" % [String(h.get("name", "修士")), String(t.get("name", "凡人")), old_flaw], "gold")
	else:
		log_message.emit("【悬壶行医】修士 %s 运功施诊，治愈了 %s 的病症并平息罢工！" % [String(h.get("name", "修士")), String(t.get("name", "凡人"))], "jade")
	residents[t_idx] = t
	_sync_disciples_projection()
	residents_changed.emit(residents)
	return true


func bind_master_apprentice(master_uid: int, apprentice_uid: int) -> Dictionary:
	var res := MasterApprenticeSystem.bind_master_apprentice(residents, master_uid, apprentice_uid, year, month)
	if bool(res.get("ok", false)):
		_sync_disciples_projection()
		residents_changed.emit(residents)
		disciples_changed.emit(disciples)
		log_message.emit(String(res.get("message", "")), "gold")
	return res


func pacify_resident(uid: int, amount: int = 20) -> Dictionary:
	var res := SectPoliticsSystem.pacify_resident_with_stone(self, uid, amount)
	if bool(res.get("ok", false)):
		log_message.emit(String(res.get("message", "")), "jade")
	return res


func get_resident_politics_info(uid: int) -> Dictionary:
	var r := get_resident(uid)
	if r.is_empty():
		return {}
	var manuals := get_all_manuals()
	var m_bonus := MasterApprenticeSystem.get_master_training_bonus(r, residents)
	return {
		"loyalty": float(r.get("loyalty", 75.0)),
		"faction": SectPoliticsSystem.resolve_faction(r, manuals),
		"salary": SectPoliticsSystem.get_monthly_salary(r),
		"inner_demon": float(r.get("inner_demon", 0.0)),
		"master_uid": int(r.get("master_uid", -1)),
		"apprentice_uids": r.get("apprentice_uids", []),
		"lineage_gen": int(r.get("lineage_gen", 1)),
		"master_name": String(m_bonus.get("master_name", "")),
		"mastery_mult": float(m_bonus.get("mastery_mult", 1.0)),
	}

func finish_resident_rest(uid: int) -> void:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return
	var r: Dictionary = residents[idx]
	r["fatigue"] = snappedf(maxf(0.0, float(r.get("fatigue", 10.0)) - 42.0), 0.1)
	r["mood"] = snappedf(minf(100.0, float(r.get("mood", 75.0)) + 16.0), 0.1)
	residents[idx] = r
	_sync_disciples_projection()
	residents_changed.emit(residents)

func notify_cultivator_mortal_labor(uid: int) -> void:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return
	var r: Dictionary = residents[idx]
	var ord := int(RealmData.get_realm(r.get("realm", "mortal")).get("order", 0))
	if ord < 3:
		return
	r["dao_heart"] = maxf(0.0, float(r.get("dao_heart", 80.0)) - 3.0)
	residents[idx] = r
	var last_m := int(_labor_warn_months.get(uid, -99))
	var cur_m := year * 12 + month
	if cur_m - last_m >= 3:
		_labor_warn_months[uid] = cur_m
		log_message.emit("仙凡有别，高阶修士【%s】久做杂役有损道心！（当前道心 %.0f）" % [r.name, float(r.dao_heart)], "warn")
	_sync_disciples_projection()
	residents_changed.emit(residents)

func get_market_prices() -> Dictionary:
	return EconomyMarketSystem.get_market_prices(get_season(), active_cataclysm_id, market_price_pressure)

func _apply_market_pressure(res_key: String, delta_qty: int, is_sell: bool) -> void:
	EconomyMarketSystem.apply_market_pressure(market_price_pressure, res_key, delta_qty, is_sell)

func trade_market_resource(res_key: String, amount: int) -> Dictionary:
	return EconomyMarketSystem.trade_market_resource(self, res_key, amount)

# ==================== LIVING NPC ECOLOGY, AUTO SETTINGS & VISITORS ====================

func set_auto_setting(key: String, enabled: bool) -> void:
	if not auto_settings.has(key):
		return
	auto_settings[key] = enabled
	auto_settings_changed.emit(auto_settings)
	AudioManager.play_sfx("ui_click")

const DISPLAY_SETTINGS_PATH := "user://display_settings.cfg"
const ALLOWED_FPS_LIMITS: Array[int] = [60, 144, 240, 360, 0]
const DISPLAY_RESOLUTIONS: Array[Vector2i] = [
	Vector2i(0, 0),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
	Vector2i(3840, 2160),
]

var display_settings: Dictionary = {
	"display_mode": "borderless",
	"resolution_w": 0,
	"resolution_h": 0,
	"vsync": "enabled",
	"max_fps": 60,
	"show_fps": true,
}

func get_screen_info() -> Dictionary:
	if DisplayServer.get_name() == "headless":
		return {"size": Vector2i(1280, 720), "refresh_rate": 60.0}
	var scr := DisplayServer.window_get_current_screen()
	var sz := DisplayServer.screen_get_size(scr)
	var hz := DisplayServer.screen_get_refresh_rate(scr)
	if hz <= 0.0:
		hz = 60.0
	return {"size": sz, "refresh_rate": hz}

func load_and_apply_display_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(DISPLAY_SETTINGS_PATH) == OK:
		display_settings["display_mode"] = String(cfg.get_value("display", "display_mode", "borderless"))
		display_settings["resolution_w"] = int(cfg.get_value("display", "resolution_w", 0))
		display_settings["resolution_h"] = int(cfg.get_value("display", "resolution_h", 0))
		display_settings["vsync"] = String(cfg.get_value("display", "vsync", "enabled"))
		var fps := int(cfg.get_value("display", "max_fps", 60))
		display_settings["max_fps"] = fps if fps in ALLOWED_FPS_LIMITS else 60
		display_settings["show_fps"] = bool(cfg.get_value("display", "show_fps", true))
	apply_display_settings()

func set_display_settings(patch: Dictionary) -> void:
	for k in patch.keys():
		if display_settings.has(k):
			display_settings[k] = patch[k]
	var fps := int(display_settings.get("max_fps", 60))
	if not (fps in ALLOWED_FPS_LIMITS):
		display_settings["max_fps"] = 60
	apply_display_settings()
	_save_display_settings()
	display_settings_changed.emit(display_settings)
	AudioManager.play_sfx("ui_click")

func _save_display_settings() -> void:
	var cfg := ConfigFile.new()
	for k in display_settings.keys():
		cfg.set_value("display", String(k), display_settings[k])
	cfg.save(DISPLAY_SETTINGS_PATH)

func apply_display_settings() -> void:
	var fps := int(display_settings.get("max_fps", 60))
	Engine.max_fps = maxi(0, fps)
	if _fps_label:
		_fps_label.visible = bool(display_settings.get("show_fps", true))
	if DisplayServer.get_name() == "headless":
		return

	var vsync_key := String(display_settings.get("vsync", "enabled"))
	match vsync_key:
		"disabled":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		"adaptive":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ADAPTIVE)
		_:
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)

	var mode := String(display_settings.get("display_mode", "borderless"))
	var scr_idx := DisplayServer.window_get_current_screen()
	var scr_sz := DisplayServer.screen_get_size(scr_idx)
	var req_w := int(display_settings.get("resolution_w", 0))
	var req_h := int(display_settings.get("resolution_h", 0))

	match mode:
		"fullscreen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"windowed":
			if req_w <= 0 or req_h <= 0:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
				var target_sz := Vector2i(
					mini(req_w, maxi(1280, scr_sz.x)),
					mini(req_h, maxi(720, scr_sz.y))
				)
				DisplayServer.window_set_size(target_sz)
				var usable := DisplayServer.screen_get_usable_rect(scr_idx)
				var pos := usable.position + (usable.size - target_sz) / 2
				pos.x = maxi(usable.position.x, pos.x)
				pos.y = maxi(usable.position.y, pos.y)
				DisplayServer.window_set_position(pos)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func cure_resident_illness(uid: int) -> Dictionary:
	var idx := _find_resident_idx(uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标居民"}
	var r: Dictionary = residents[idx]
	if String(r.get("health_state", "healthy")) != "sick":
		return {"ok": false, "message": "【%s】目前并未染疾" % r.name}
	if not spend_resources({"pill": 1}):
		if not spend_resources({"herb": 2}):
			log_message.emit("治病需 1 枚回元丹或 2 份草药。", "warn")
			return {"ok": false, "message": "回元丹与草药皆不足"}
	var ill := String(r.get("illness_name", "疾厄"))
	r["health_state"] = "healthy"
	r["illness_name"] = ""
	r["mood"] = minf(100.0, float(r.get("mood", 75.0)) + 12.0)
	r["fatigue"] = maxf(0.0, float(r.get("fatigue", 10.0)) - 15.0)
	residents[idx] = r
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("pill_chime")
	var msg := "妙手回春！【%s】身上的【%s】已然痊愈！" % [r.name, ill]
	log_message.emit(msg, "jade")
	return {"ok": true, "message": msg}

func record_shared_survival(uid_a: int, uid_b: int, reason: String = "并肩抗敌") -> void:
	if uid_a == uid_b:
		return
	var ia := _find_resident_idx(uid_a)
	var ib := _find_resident_idx(uid_b)
	if ia < 0 or ib < 0:
		return
	var ra: Dictionary = residents[ia]
	var rb: Dictionary = residents[ib]
	var rel_a: Dictionary = ra.get("relationships", {}).duplicate(true)
	var rel_b: Dictionary = rb.get("relationships", {}).duplicate(true)
	rel_a[uid_b] = "生死之交"
	rel_b[uid_a] = "生死之交"
	ra["relationships"] = rel_a
	rb["relationships"] = rel_b
	ra["mood"] = minf(100.0, float(ra.get("mood", 75.0)) + 15.0)
	rb["mood"] = minf(100.0, float(rb.get("mood", 75.0)) + 15.0)
	residents[ia] = ra
	residents[ib] = rb
	_sync_disciples_projection()
	residents_changed.emit(residents)
	log_message.emit("【共患难】%s 与 %s 因%s结为生死之交！" % [ra.name, rb.name, reason], "gold")

func accept_visitor(v_uid: int) -> Dictionary:
	var vidx := -1
	for i in range(pending_visitors.size()):
		if int(pending_visitors[i].get("uid", -1)) == v_uid:
			vidx = i
			break
	if vidx < 0:
		return {"ok": false, "message": "来客已离去"}
	var pop_cap := int(resources.get("pop_cap", 8))
	if residents.size() >= pop_cap:
		log_message.emit("房舍已满（%d/%d），请先建民居/洞府再接纳来客！" % [residents.size(), pop_cap], "warn")
		return {"ok": false, "message": "人口上限已满"}
	var vis: Dictionary = pending_visitors[vidx]
	pending_visitors.remove_at(vidx)
	var new_uid := _next_uid
	_next_uid += 1
	vis["uid"] = new_uid
	vis.erase("ask_cost")
	vis = GeneticsSystem.refresh_aptitude_labels(vis)
	vis["evaluation"] = GameData.evaluate_disciple(vis, _get_total_insight_bonus())
	residents.append(vis)
	resources["population"] = residents.size()
	_apply_race_weight(String(vis.get("race", "human")), 5.0)
	if bool(auto_settings.get("auto_assign_manual", true)) and String(vis.get("realm", "mortal")) != "mortal":
		auto_assign_best_manual(new_uid)
	_recompute_all()
	visitors_changed.emit(pending_visitors)
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	resources_changed.emit(resources)
	AudioManager.play_sfx("pill_chime")
	var msg := "礼贤纳士：接纳【%s】（%s · %s）加入宗门！" % [String(vis.get("name", "无名")), String(vis.get("aptitude_grade", "凡庸")), String(vis.get("origin", "远方投奔"))]
	log_message.emit(msg, "gold")
	return {"ok": true, "resident": vis, "message": msg}

func decline_visitor(v_uid: int) -> bool:
	for i in range(pending_visitors.size()):
		if int(pending_visitors[i].get("uid", -1)) == v_uid:
			var name_str := String(pending_visitors[i].get("name", "来客"))
			pending_visitors.remove_at(i)
			visitors_changed.emit(pending_visitors)
			log_message.emit("谢绝了【%s】的投奔请求，赠盘缠令其离去。" % name_str, "info")
			return true
	return false

func _spawn_visitor_if_eligible() -> void:
	if pending_visitors.size() >= 3:
		return
	var v_uid := _next_uid + 90000 + rng.randi_range(1, 9999)
	var vis: Dictionary
	var cult_visitor_chance := 0.08 if current_era <= 1 else (0.42 if current_era == 2 else 0.68)
	if rng.randf() < cult_visitor_chance:
		vis = GeneticsSystem.create_disciple_candidate(v_uid, rng, "", current_era)
		vis = GeneticsSystem.refresh_aptitude_labels(vis)
		vis["origin"] = "慕名投奔散修"
	else:
		var pers_id := String(GameData.PERSONALITIES[rng.randi_range(0, GameData.PERSONALITIES.size() - 1)].get("id", "diligent"))
		var gender := "男" if rng.randf() < 0.52 else "女"
		var sname: String = ProdigyData.SURNAMES[rng.randi_range(0, ProdigyData.SURNAMES.size() - 1)]
		var gpool: Array[String] = ProdigyData.GIVEN_NAMES_M if gender == "男" else ProdigyData.GIVEN_NAMES_F
		var fname: String = sname + gpool[rng.randi_range(0, gpool.size() - 1)]
		var rroll := rng.randf()
		var root_id := "mortal_none"
		if current_era >= 2:
			if rroll < 0.14:
				root_id = "dual"
			elif rroll < 0.40:
				root_id = "five"
			elif rroll < 0.64:
				root_id = "hidden_wisp"
		else:
			if rroll < 0.04:
				root_id = "dual"
			elif rroll < 0.18:
				root_id = "five"
			elif rroll < 0.36:
				root_id = "hidden_wisp"
		vis = GeneticsSystem._make_resident({
			"uid": v_uid,
			"name": fname,
			"surname": sname,
			"gender": gender,
			"age": rng.randi_range(17, 32),
			"job": "farmer",
			"race": "human",
			"realm": "mortal",
			"root_id": root_id,
			"physique": "mortal_body",
			"personality": pers_id,
			"charm": rng.randi_range(35, 92),
			"mood": 74.0,
			"fatigue": 15.0,
			"origin": "流民寻仙投奔",
			"wuxing": rng.randi_range(42, 78),
			"gengu": rng.randi_range(42, 78),
			"luck": rng.randi_range(40, 84),
			"shenshi": rng.randi_range(40, 74),
			"xinjing": rng.randi_range(45, 78),
		})
	pending_visitors.append(vis)
	visitors_changed.emit(pending_visitors)
	log_message.emit("山门外有【%s】（%s · %s）慕名求见，可前往人物/山门面板接纳。" % [String(vis.get("name", "无名")), String(vis.get("aptitude_grade", "凡庸")), String(vis.get("origin", "远方来客"))], "jade")

# ==================== 3-LAYER CALENDAR TICKS (1s = 1 day, 30 days = 1 month) ====================

func _note_skip_major(reason: String, detail: String) -> void:
	if not _fast_forwarding:
		return
	_skip_events.append(detail)
	if _skip_stop_reason.is_empty():
		_skip_stop_reason = reason
	_skip_stop_flag = true

func fast_forward_days(days: int, stop_on_major: bool = true) -> Dictionary:
	var req_days := clampi(days, 1, MAX_SKIP_DAYS)
	var from_date := {"year": year, "month": month, "day": day}
	var before_pop := residents.size()
	var snap_keys := ["grain", "wood", "stone", "silver", "spirit_stone", "pill"]
	var before_res := {}
	for k in snap_keys:
		before_res[k] = float(resources.get(k, 0.0))

	_fast_forwarding = true
	_skip_stop_flag = false
	_skip_stop_reason = ""
	_skip_events = []

	var actual_days := 0
	for _i in range(req_days):
		elapsed_seconds += SECONDS_PER_DAY
		if current_era >= 3 and active_cataclysm_id.is_empty():
			cataclysm_timer += SECONDS_PER_DAY
			if cataclysm_timer >= cataclysm_interval:
				cataclysm_timer = 0.0
				trigger_next_cataclysm()
		_advance_calendar_day()
		actual_days += 1
		if stop_on_major and (_skip_stop_flag or not pending_encounter.is_empty()):
			if _skip_stop_reason.is_empty() and not pending_encounter.is_empty():
				_skip_stop_reason = String(pending_encounter.get("title", "重大奇遇"))
			break

	_fast_forwarding = false
	_day_accum = 0.0
	month_progress = clampf(float(day - 1) / float(DAYS_PER_MONTH), 0.0, 1.0)
	calendar_changed.emit(year, month, get_season(), month_progress)

	var res_delta := {}
	for k in snap_keys:
		res_delta[k] = snappedf(float(resources.get(k, 0.0)) - float(before_res.get(k, 0.0)), 0.1)

	var summary := {
		"days_skipped": actual_days,
		"requested_days": req_days,
		"stopped_early": actual_days < req_days,
		"stop_reason": _skip_stop_reason,
		"from_date": from_date,
		"to_date": {"year": year, "month": month, "day": day},
		"pop_delta": residents.size() - before_pop,
		"res_delta": res_delta,
		"events": _skip_events.duplicate(),
	}
	skip_summary_ready.emit(summary)
	return summary

func _advance_calendar_day() -> void:
	day += 1
	_on_day_tick()
	_tick_expeditions_day()
	if WorldTravelSystem.tick_daily_travels(self):
		world_atlas_changed.emit()
		residents_changed.emit(residents)
	if day > DAYS_PER_MONTH:
		day = 1
		_advance_calendar_month()
	day_changed.emit(year, month, day, get_season())

func _index_workers() -> Dictionary:
	# Local to one pass so recruitments, trips and deaths need no cache invalidation.
	var by_uid := {}
	for r in residents:
		by_uid[int(r.uid)] = r
	return by_uid

func _get_building_staff_stats(b: Dictionary, cfg: Dictionary, by_uid: Dictionary) -> Dictionary:
	if not bool(cfg.get("requires_workers", false)):
		return {"requires": false, "ratio": 1.0, "eff": 1.0, "count": 0, "cap": 0}
	var cap := get_building_worker_capacity(b)
	if cap <= 0:
		return {"requires": true, "ratio": 0.0, "eff": 1.0, "count": 0, "cap": 0}
	var workers: Array = b.get("assigned_worker_uids", [])
	var active_cnt := 0
	var eff_sum := 0.0
	for wuid_v in workers:
		var r: Dictionary = by_uid.get(int(wuid_v), {})
		if r.is_empty():
			continue
		if int(r.get("away_months", 0)) > 0:
			continue
		if String(r.get("health_state", "healthy")) in ["sick", "elderly_frail"]:
			continue
		active_cnt += 1
		var fat := float(r.get("fatigue", 10.0))
		var mood := float(r.get("mood", 75.0))
		var eff := clampf(1.0 - maxf(0.0, (fat - 60.0) * 0.008) + (mood - 65.0) * 0.003, 0.55, 1.25)
		eff_sum += eff
	if active_cnt <= 0:
		return {"requires": true, "ratio": 0.0, "eff": 0.0, "count": 0, "cap": cap}
	return {
		"requires": true,
		"ratio": clampf(float(active_cnt) / float(cap), 0.0, 1.0),
		"eff": eff_sum / float(active_cnt),
		"count": active_cnt,
		"cap": cap,
	}

func _on_day_tick() -> void:
	var mood_aura := 0.0
	var heal_aura := 0.0
	var by_uid := {}
	for b in buildings:
		if not is_building_operational(b):
			continue
		var cfg := GameData.get_building(b.id)
		if float(cfg.get("mood_bonus", 0.0)) == 0.0 and float(cfg.get("heal_power", 0.0)) == 0.0:
			continue
		if by_uid.is_empty() and bool(cfg.get("requires_workers", false)):
			by_uid = _index_workers()
		var lvl_m := 1.0 + 0.25 * float(int(b.get("level", 1)) - 1)
		var st := _get_building_staff_stats(b, cfg, by_uid)
		var staff_m := float(st.ratio) * float(st.eff) if bool(st.requires) else 1.0
		mood_aura += float(cfg.get("mood_bonus", 0.0)) * lvl_m * staff_m
		heal_aura += float(cfg.get("heal_power", 0.0)) * lvl_m * staff_m

	var pers_map := {}
	for p in GameData.PERSONALITIES:
		pers_map[String(p.id)] = p

	var dirty := false
	for i in range(residents.size()):
		var r: Dictionary = residents[i]
		if int(r.get("away_months", 0)) > 0:
			continue
		var pcfg: Dictionary = pers_map.get(String(r.get("personality", "diligent")), {})
		var fat_mult := float(pcfg.get("fatigue_mult", 1.0))
		var mood_drift := float(pcfg.get("mood_drift", 0.5)) * 0.2

		var realm_id := String(r.get("realm", "mortal"))
		var ord_cmd := String(r.get("cultivator_order", "idle"))
		var gengu_res := clampf(1.0 - (float(r.get("gengu", 50)) - 50.0) * 0.005, 0.72, 1.25)
		var fat_delta := -5.0
		if realm_id == "mortal":
			fat_delta = 1.15 * fat_mult * gengu_res
		elif ord_cmd in ["sword_patrol", "explore_cave", "brew", "craft"]:
			fat_delta = 0.85 * fat_mult * gengu_res
		elif ord_cmd in ["meditate", "seclude", "idle"]:
			fat_delta = -6.5

		var fat := clampf(float(r.get("fatigue", 10.0)) + fat_delta - heal_aura * 0.3, 0.0, 100.0)
		var mood := clampf(float(r.get("mood", 75.0)) + mood_drift + mood_aura * 0.15 - (1.0 if fat >= 85.0 else 0.0), 0.0, 100.0)

		if bool(auto_settings.get("auto_rest", true)) and fat >= 96.0:
			fat = maxf(20.0, fat - 18.0)
			mood = minf(100.0, mood + 6.0)

		r["fatigue"] = snappedf(fat, 0.1)
		r["mood"] = snappedf(mood, 0.1)

		var hstate := String(r.get("health_state", "healthy"))
		var is_mortal_unit := int(GameData.get_realm(realm_id).get("order", 0)) == 0
		var cold_thresh_d := -2.0 if winter_clothes_active else 4.0
		var r_tile_temp := ambient_temp
		if is_mortal_unit:
			var ab_uid := int(r.get("assigned_building_uid", -1))
			if ab_uid >= 0:
				var ab_d := get_building_by_uid(ab_uid)
				if not ab_d.is_empty():
					r_tile_temp = get_tile_temperature(ab_d.get("grid_pos", valley_center))
			else:
				r_tile_temp = get_tile_temperature(valley_center)

		if hstate == "healthy" and realm_id == "mortal" and int(r.get("age", 18)) >= int(float(r.get("max_lifespan", 75)) * 0.85):
			r["health_state"] = "elderly_frail"
			hstate = "elderly_frail"
			unassign_worker(int(r.get("uid", -1)))
		elif hstate == "healthy" and is_mortal_unit and r_tile_temp < cold_thresh_d and rng.randf() < 0.04:
			r["health_state"] = "sick"
			r["sick_days"] = 0
			r["illness_name"] = "风寒"
			r["strike_reason"] = "风寒罢工"
			hstate = "sick"
			unassign_worker(int(r.get("uid", -1)))
			log_message.emit("【严寒风寒】%s 受冻染上风寒并罢工！请建篝火/熔炉或指派修士行医诊治。" % String(r.get("name", "村民")), "warn")
		elif hstate == "healthy" and (fat >= 90.0 or float(resources.get("grain", 0.0)) < 3.0) and rng.randf() < 0.0015:
			r["health_state"] = "sick"
			r["sick_days"] = 0
			r["illness_name"] = GameData.ILLNESS_NAMES[rng.randi_range(0, GameData.ILLNESS_NAMES.size() - 1)]
			r["strike_reason"] = "染疾罢工"
			hstate = "sick"
			unassign_worker(int(r.get("uid", -1)))
		elif hstate == "sick":
			var sdays := int(r.get("sick_days", 0)) + 1
			r["sick_days"] = sdays
			var rec_chance := 0.08 + heal_aura * 0.14 + mood_aura * 0.03 + (0.06 if mood >= 60.0 else 0.0)
			var force_days := 5 if (heal_aura > 0.0 or mood_aura > 0.0) else 10
			if sdays >= force_days or rng.randf() < rec_chance:
				r["health_state"] = "healthy"
				r["illness_name"] = ""
				r["strike_reason"] = ""
				r["sick_days"] = 0
				hstate = "healthy"

		if bool(auto_settings.get("auto_heal", false)):
			if int(r.get("injury_months", 0)) > 0 and int(resources.get("pill", 0)) >= 1:
				spend_resources({"pill": 1})
				r["injury_months"] = 0
			if hstate == "sick":
				if spend_resources({"pill": 1}) or spend_resources({"herb": 2}):
					r["health_state"] = "healthy"
					r["illness_name"] = ""
					r["strike_reason"] = ""

		residents[i] = r
		dirty = true

	# Passive cultivator healers cure 1 sick resident per day per assigned doctor
	for hr in residents:
		if String(hr.get("cultivator_order", "idle")) == "heal_patients" and int(GameData.get_realm(String(hr.get("realm", "mortal"))).get("order", 0)) >= 1:
			for sr in residents:
				if String(sr.get("health_state", "healthy")) == "sick":
					cultivator_cure_resident(int(hr.get("uid", -1)), int(sr.get("uid", -1)))
					break

	if dirty:
		_sync_disciples_projection()

	_visitor_cooldown_days -= 1
	if _visitor_cooldown_days <= 0:
		var has_inn := _has_building("town_inn") or _has_building("city_cultivator_inn")
		if current_era <= 1:
			_visitor_cooldown_days = rng.randi_range(75, 120)
			if rng.randf() < (0.28 if has_inn else 0.20):
				_spawn_visitor_if_eligible()
		elif current_era == 2:
			_visitor_cooldown_days = rng.randi_range(45, 75)
			if rng.randf() < (0.48 if has_inn else 0.38):
				_spawn_visitor_if_eligible()
		else:
			_visitor_cooldown_days = rng.randi_range(28, 50)
			if rng.randf() < (0.65 if has_inn else 0.52):
				_spawn_visitor_if_eligible()

	if bool(auto_settings.get("auto_accept_visitors", false)) and not pending_visitors.is_empty():
		var pop_cap_v := int(resources.get("pop_cap", 8))
		while not pending_visitors.is_empty() and residents.size() < pop_cap_v:
			var acc_res := accept_visitor(int(pending_visitors[0].get("uid", -1)))
			if not bool(acc_res.get("ok", false)):
				break

func _notify_roster_changed() -> void:
	if _settling_calendar:
		_calendar_roster_dirty = true
		return
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)

func _finish_calendar_settlement() -> void:
	# Flush synchronously, including during time skips. Annual listeners and
	# autosaves must still see the state before the January production pass.
	_settling_calendar = false
	if _calendar_roster_dirty:
		_calendar_roster_dirty = false
		_sync_disciples_projection()
		_notify_roster_changed()
	resources_changed.emit(resources)

func _advance_calendar_month() -> void:
	month += 1
	if month > 12:
		month = 1
		year += 1
		_on_year_tick()
		year_passed.emit(year)
		save_to_slot("auto", false)
	_on_month_tick()
	month_passed.emit(year, month)

func _on_month_tick() -> void:
	_settling_calendar = true
	_settle_month()
	_finish_calendar_settlement()
	advance_era_if_ready()

func _settle_month() -> void:
	var season := get_season()
	var w_roll: Dictionary = GameData.SeasonClimateData.roll_weather(month, rng)
	current_weather = String(w_roll.get("id", "clear"))
	ambient_temp = float(w_roll.get("ambient_temp", 15.0))
	var heat_res: Dictionary = GameData.ClimateTemperatureSystem.tick_monthly_heating(self)
	_rebuild_climate_fields()
	climate_changed.emit(current_weather, ambient_temp)
	if int(heat_res.get("starved", 0)) > 0:
		log_message.emit("【供暖缺柴】本月有 %d 座取暖设施因木/煤/灵石不足而熄火！" % int(heat_res.get("starved", 0)), "warn")
	for mk in market_price_pressure.keys():
		market_price_pressure[mk] = snappedf(lerpf(float(market_price_pressure[mk]), 1.0, 0.18), 0.01)
	var aura_mult := 1.0
	if active_cataclysm_id == "dearth":
		aura_mult = 0.4
	elif active_cataclysm_id == "immortal_road":
		aura_mult = 1.5

	var prod_totals: Dictionary = {
		"grain": 0.0,
		"wood": 0.0,
		"stone": 0.0,
		"iron": 0.0,
		"silver": 0.0,
		"coal": 0.0,
		"herb": 0.0,
		"spirit_stone": 0.0,
		"spirit_jade": 0.0,
		"pill": 0.0,
		"talisman_guard": 0.0,
		"talisman_thunder": 0.0,
		"talisman_swift": 0.0,
		"talisman_spirit": 0.0,
		"talisman_breach": 0.0,
		"talisman_heal": 0.0,
		"talisman_soul": 0.0,
		"morale": 0.0,
	}

	var bonus_map: Dictionary = fengshui_summary.get("building_bonuses", {})
	var by_uid := _index_workers()
	var active_types := {}
	for b in buildings:
		if not is_building_operational(b):
			continue
		active_types[b.id] = true
		var cfg := GameData.get_building(b.id)
		var prod: Dictionary = cfg.get("produces", {})
		if prod.is_empty():
			continue
		var st := _get_building_staff_stats(b, cfg, by_uid)
		if bool(st.requires) and int(st.count) <= 0:
			continue
		var staff_mult := (float(st.ratio) * float(st.eff)) if bool(st.requires) else 1.0
		var fs_bonus := float(bonus_map.get(b.uid, 0.0))
		var lvl_mult := 1.0 + 0.25 * float(int(b.get("level", 1)) - 1)
		var total_mult := (1.0 + fs_bonus) * lvl_mult * staff_mult

		match b.id:
			"market", "town_inn":
				if float(resources.grain) >= 10.0 and int(resources.population) >= 5:
					prod_totals["grain"] = float(prod_totals.grain) - 0.4 * staff_mult
					prod_totals["silver"] = float(prod_totals.silver) + float(prod.get("silver", 3.0)) * 0.45 * total_mult
					if current_era >= 2:
						prod_totals["spirit_stone"] = float(prod_totals.spirit_stone) + float(prod.get("spirit_stone", 0.4)) * total_mult * aura_mult
			"gentry_manor", "city_yamen":
				if float(resources.grain) >= 12.0:
					prod_totals["silver"] = float(prod_totals.silver) + float(prod.get("silver", 2.5)) * 0.55 * total_mult
			"alchemy_pavilion", "cave_flame_chamber", "sect_pill_sanctuary":
				var need_herb := absf(float(prod.get("herb", -0.8))) * staff_mult
				if float(resources.herb) + float(prod_totals.herb) >= need_herb:
					prod_totals["herb"] = float(prod_totals.herb) - need_herb
					var coal_bonus := 1.0
					if float(resources.coal) + float(prod_totals.coal) >= 0.3 * staff_mult:
						prod_totals["coal"] = float(prod_totals.coal) - 0.3 * staff_mult
						coal_bonus = 1.15
					var season_alch := 1.2 if season == "夏" else 1.0
					prod_totals["pill"] = float(prod_totals.pill) + float(prod.get("pill", 1.0)) * total_mult * aura_mult * season_alch * coal_bonus
			"talisman_hall":
				if float(resources.herb) + float(prod_totals.herb) >= 0.4 * staff_mult and float(resources.spirit_stone) + float(prod_totals.spirit_stone) >= 0.5 * staff_mult:
					prod_totals["herb"] = float(prod_totals.herb) - 0.4 * staff_mult
					prod_totals["spirit_stone"] = float(prod_totals.spirit_stone) - 0.5 * staff_mult
					prod_totals["talisman_guard"] = float(prod_totals.talisman_guard) + float(prod.get("talisman_guard", 0.6)) * total_mult
					prod_totals["talisman_thunder"] = float(prod_totals.talisman_thunder) + float(prod.get("talisman_thunder", 0.4)) * total_mult
					prod_totals["talisman_swift"] = float(prod_totals.talisman_swift) + 0.35 * total_mult
					prod_totals["talisman_heal"] = float(prod_totals.talisman_heal) + 0.35 * total_mult
					if current_era >= 2:
						prod_totals["talisman_spirit"] = float(prod_totals.talisman_spirit) + 0.25 * total_mult
						prod_totals["talisman_breach"] = float(prod_totals.talisman_breach) + 0.20 * total_mult
						prod_totals["talisman_soul"] = float(prod_totals.talisman_soul) + 0.20 * total_mult
			"demon_pool":
				if float(resources.grain) >= 8.0:
					prod_totals["pill"] = float(prod_totals.pill) + float(prod.get("pill", 0.4)) * total_mult
			"spirit_array", "immortal_palace", "yao_tree", "sect_main_hall":
				if current_era >= 2 and prod.has("spirit_stone"):
					prod_totals["spirit_stone"] = float(prod_totals.spirit_stone) + float(prod.get("spirit_stone", 0.0)) * total_mult * aura_mult
			_:
				if bool(st.requires):
					if GameData.CropData.is_crop_building(String(b.id)):
						var cid := String(b.get("crop_id", ""))
						if cid.is_empty():
							cid = GameData.CropData.get_default_crop_for_building(String(b.id))
						var f_prot := is_tile_frost_protected(b.get("grid_pos", valley_center))
						var crop_mult: float = GameData.CropData.get_effective_yield_mult(cid, season, f_prot, current_weather)
						var ccfg: Dictionary = GameData.CropData.get_crop(cid)
						var main_res := String(ccfg.get("resource_key", "grain"))
						var base_out := float(prod.get("grain", prod.get("herb", 2.0)))
						prod_totals[main_res] = float(prod_totals.get(main_res, 0.0)) + base_out * total_mult * crop_mult
						var bonus_res: Dictionary = ccfg.get("bonus_resource", {})
						for bk in bonus_res.keys():
							prod_totals[bk] = float(prod_totals.get(bk, 0.0)) + float(bonus_res[bk]) * total_mult * crop_mult
					else:
						for pk in ["grain", "wood", "stone", "iron", "silver", "coal", "herb", "spirit_stone", "spirit_jade", "pill", "morale"]:
							if prod.has(pk):
								var p_amt := float(prod[pk]) * total_mult
								if pk in ["spirit_stone", "spirit_jade"]:
									p_amt *= aura_mult
								prod_totals[pk] = float(prod_totals.get(pk, 0.0)) + p_amt

	# Population grain consumption per resident based on realm
	var pop := residents.size()
	resources["population"] = pop
	var grain_eat := 0.0
	for r in residents:
		var r_ord := int(RealmData.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if r_ord <= 0:
			grain_eat += 2.2
		elif r_ord <= 4:
			grain_eat += 1.4
		else:
			grain_eat += 0.5
	prod_totals["grain"] = float(prod_totals.grain) - grain_eat
	if float(resources.get("grain", 0.0)) + float(prod_totals.grain) < 0.0:
		prod_totals["morale"] = float(prod_totals.get("morale", 0.0)) - 3.0
		log_message.emit("【粮仓告急】本月灵谷消耗 %.1f 不足，全宗士气 -3！" % grain_eat, "warn")

	for item_key in ["pill", "talisman_guard", "talisman_thunder", "talisman_swift", "talisman_spirit", "talisman_breach", "talisman_heal", "talisman_soul"]:
		var val := float(prod_totals[item_key])
		var whole := int(floor(val))
		var frac := val - float(whole)
		if rng.randf() < frac:
			whole += 1
		prod_totals[item_key] = whole

	if village_route == "mortal_town":
		var silver_mult := 1.55 if bool(unlocked_techs.get("tech_grand_charter", false)) else 1.35
		if float(prod_totals.get("silver", 0.0)) > 0.0:
			prod_totals["silver"] = float(prod_totals["silver"]) * silver_mult
		if float(prod_totals.get("grain", 0.0)) > 0.0:
			prod_totals["grain"] = float(prod_totals["grain"]) * 1.35

	add_resources(prod_totals)
	VillageOriginSystem.tick_monthly_water_and_traits(self)
	SiegeCampaignSystem.tick_monthly_conquered_tribute(self)

	if equipped_card_ids.has("c48"):
		add_resources({"silver": 35.0, "grain": 25.0, "spirit_stone": 12.0})
	if (equipped_card_ids.has("c38") or _has_building("totem_ancestral_altar") or _has_building("dragon_sanctuary")) and not residents.is_empty() and rng.randf() < 0.35:
		var pi := rng.randi_range(0, residents.size() - 1)
		var rp: Dictionary = residents[pi]
		if BloodlineData.get_bloodline_tenths(float(rp.get("bloodline_purity", 0.1))) < 10:
			rp["bloodline_purity"] = clampf(float(rp.get("bloodline_purity", 0.1)) + 0.10, 0.10, 1.00)
			rp = GeneticsSystem.refresh_aptitude_labels(rp)
			residents[pi] = rp
			var bsp := BloodlineData.get_bloodline_stats(rp)
			log_message.emit("【祖坛血脉返祖】%s 受图腾/圣殿温养，%s晋升至 %d成·%s！" % [String(rp.name), String(bsp.type_name), int(bsp.tenths), String(bsp.tier_name)], "jade")
			_sync_disciples_projection()
			_notify_roster_changed()

	empower_cooldown_months = maxi(0, empower_cooldown_months - 1)
	sect_envoy_cooldown_months = maxi(0, sect_envoy_cooldown_months - 1)
	if not subordinate_sects.is_empty():
		var sub_changed := false
		var kept_subs: Array[Dictionary] = []
		for si in range(subordinate_sects.size()):
			var sub_s: Dictionary = subordinate_sects[si]
			var cd := int(sub_s.get("errand_cooldown", 0))
			if cd > 0:
				sub_s["errand_cooldown"] = cd - 1
				sub_changed = true
			var upkeep: Dictionary = sub_s.get("monthly_upkeep", {})
			if upkeep.is_empty():
				upkeep = SectGenerator.get_subordinate_monthly_upkeep(sub_s)
				sub_s["monthly_upkeep"] = upkeep
			if not upkeep.is_empty():
				if can_afford(upkeep):
					spend_resources(upkeep)
					sub_s["loyalty"] = mini(100, int(sub_s.get("loyalty", 70)) + 1)
				else:
					var next_loy := int(sub_s.get("loyalty", 70)) - 18
					sub_s["loyalty"] = next_loy
					sub_changed = true
					if next_loy <= 0:
						log_message.emit("【下宗离叛】因长期拖欠供养资源，【%s】断绝附属关系自行离去！" % String(sub_s.get("name", "下宗")), "danger")
						continue
					else:
						log_message.emit("【供养告急】无力支付下宗【%s】本月供养（灵石%d/银%d），忠诚降至 %d！" % [String(sub_s.get("name", "下宗")), int(upkeep.get("spirit_stone", 0)), int(upkeep.get("silver", 0)), next_loy], "warn")
			kept_subs.append(sub_s)
		subordinate_sects = kept_subs
		if sub_changed:
			subordinate_sects_changed.emit(subordinate_sects)

	# Process delayed punitive wars from betrayed suzerains
	var remaining_wars: Array[Dictionary] = []
	for war in _punitive_wars:
		var m_left := int(war.get("months_left", 1)) - 1
		if m_left <= 0:
			var psect: Dictionary = war.get("sect", {})
			suzerain_punitive_raid.emit(psect)
			add_resources({"morale": -8.0})
			var pmsg := "【兴师问罪】曾遭背叛的上宗【%s】遣门下长老压境讨伐！全宗警惕迎战！" % psect.get("name", "上宗")
			log_message.emit(pmsg, "danger")
			_note_skip_major("上宗讨伐", pmsg)
		else:
			war["months_left"] = m_left
			remaining_wars.append(war)
	_punitive_wars = remaining_wars

	# Monthly cultivation Qi gain, cultivator orders, lecture aura & injury recovery
	var has_sect_camp := false
	for s in affiliated_sects:
		if Vector2i(s.get("camp_grid", Vector2i(-1, -1))).x >= 0:
			has_sect_camp = true
			break
	var lecture_aura := false
	for r in residents:
		var r_ord := int(RealmData.get_realm(r.get("realm", "mortal")).get("order", 0))
		if r_ord >= 3 and String(r.get("cultivator_order", "idle")) in ["meditate", "study"]:
			lecture_aura = true
			break

	var has_spring := active_types.has("sect_spirit_spring")
	var has_alchemy := active_types.has("alchemy_pavilion") or active_types.has("cave_flame_chamber") or active_types.has("sect_pill_sanctuary")
	var has_forge := active_types.has("talisman_hall") or active_types.has("smithy") or active_types.has("demon_forge") or active_types.has("yellow_spring_forge")
	var res_changed := false
	for i in range(residents.size()):
		var r: Dictionary = residents[i]
		# Check residents away studying at an affiliated upper sect (skip those on squad expeditions)
		if int(r.get("away_months", 0)) > 0:
			if int(r.get("expedition_id", 0)) > 0:
				continue
			r["away_months"] = maxi(0, int(r.get("away_months", 0)) - 1)
			if int(r.away_months) == 0:
				var from_sid := String(r.get("away_sect_id", ""))
				r["away_sect_id"] = ""
				if r.get("realm", "mortal") == "mortal":
					if r.get("root_id", "mortal_none") == "mortal_none":
						r["root_id"] = "hidden_wisp"
					r = GeneticsSystem.induct_cultivator(r)
				r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 180.0
				r["wuxing"] = mini(99, int(r.get("wuxing", 50)) + 4)
				r["gengu"] = mini(99, int(r.get("gengu", 50)) + 3)
				r["manual_mastery"] = minf(100.0, float(r.get("manual_mastery", 0.0)) + 15.0)
				var asect := _find_affiliated_sect(from_sid)
				var learned_txt := ""
				if not asect.is_empty():
					var v_items := GameData.get_sect_vault_items(asect)
					for vit in v_items:
						var vkind := String(vit.get("kind", ""))
						var vid := String(vit.get("item_id", ""))
						if vkind == "manual" and not owned_manuals.has(vid):
							grant_manual(vid)
							r["manual"] = vid
							learned_txt = "并带回【%s】" % String(vit.get("name", vid))
							break
						elif vkind == "recipe" and not owned_pill_recipes.has(vid):
							grant_pill_recipe(vid)
							learned_txt = "并携回【%s】" % String(vit.get("name", vid))
							break
				r = GeneticsSystem.refresh_aptitude_labels(r)
				log_message.emit("【学成归山】%s 从上宗进修归来！悟性 +4、修为暴涨%s！" % [r.name, learned_txt], "gold")
			residents[i] = r
			res_changed = true
			continue

		if int(r.get("injury_months", 0)) > 0:
			r["injury_months"] = maxi(0, int(r.injury_months) - 1)
			res_changed = true
		var tox_before := float(r.get("pill_toxicity", 0.0))
		if tox_before > 0.0:
			CultivationSystem.cleanse_pill_toxicity(r, 4.0 if has_spring else 1.5)
			if not is_equal_approx(tox_before, float(r.get("pill_toxicity", 0.0))):
				res_changed = true
		var max_life := RealmData.get_max_lifespan(String(r.get("realm", "mortal")))
		if int(r.get("age", 18)) >= max_life - 5 and not bool(r.get("lifespan_warned", false)):
			r["lifespan_warned"] = true
			res_changed = true
			log_message.emit("【寿元将尽】%s 寿元仅余数载，亟待破境延寿！" % String(r.get("name", "门人")), "warn")
		if r.get("realm", "mortal") != "mortal":
			var ord_cmd := String(r.get("cultivator_order", "idle"))
			if bool(auto_settings.get("auto_cultivator_ai", true)) and ord_cmd == "idle":
				if float(r.get("qi_exp", 0.0)) >= float(r.get("qi_req", 100.0)) * 0.9:
					ord_cmd = "seclude"
				else:
					ord_cmd = "meditate"
				r["cultivator_order"] = ord_cmd
			match ord_cmd:
				"meditate":
					r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 3.0)
				"seclude":
					r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 4.0)
				"study":
					var m_cap := get_resident_mastery_cap(r)
					var tr_b := MasterApprenticeSystem.get_master_training_bonus(r, residents)
					r["manual_mastery"] = minf(m_cap, float(r.get("manual_mastery", 0.0)) + 6.0 * float(tr_b.get("mastery_mult", 1.0)))
					r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 5.0)
				"brew":
					if has_alchemy and float(resources.get("herb", 0.0)) >= 1.0:
						spend_resources({"herb": 1.0})
						add_resources({"pill": 1})
						if not String(r.get("bound_flame_id", "")).is_empty() and rng.randf() < 0.25:
							add_resources({"flame_pills": 1})
				"craft":
					if has_forge and float(resources.get("spirit_stone", 0.0)) >= 1.0:
						spend_resources({"spirit_stone": 1.0})
						if rng.randf() < 0.6:
							add_resources({"talisman_guard": 1})
						else:
							add_resources({"talisman_thunder": 1})

			var qi_info := CultivationSystem.calculate_monthly_qi_gain(r, float(resources.aura), season, buildings, equipped_card_ids, has_sect_camp, lecture_aura)
			var gain := float(qi_info.total) * aura_mult
			if ord_cmd in ["meditate", "seclude"] and bool(auto_settings.get("spirit_stone_boost", true)):
				var realm_ord := int(RealmData.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
				var ss_cost := 2 if realm_ord <= 2 else (5 if realm_ord <= 4 else (15 if realm_ord <= 7 else 40))
				var ss_mult := 2.2 if realm_ord <= 2 else (2.45 if realm_ord <= 4 else (2.7 if realm_ord <= 7 else 3.0))
				if float(resources.get("spirit_stone", 0.0)) >= float(ss_cost) and spend_resources({"spirit_stone": ss_cost}):
					gain *= ss_mult
			if rng.randf() < float(qi_info.insight_chance):
				gain *= 2.5
				log_message.emit("【灵台顿悟】%s 在吐纳中忽有所悟，本月灵气吸纳暴涨！" % r.name, "jade")
			r["qi_exp"] = minf(float(r.get("qi_req", 100.0)) * 1.5, float(r.get("qi_exp", 0.0)) + gain)
			residents[i] = r
			res_changed = true

			# Critical-range auto-contemplation & breakthrough (NPC decides when ready)
			var cur_req := maxf(1.0, float(r.get("qi_req", 100.0)))
			if float(r["qi_exp"]) >= cur_req * 0.90:
				var card_b := 18.0 if equipped_card_ids.has("c26") else 0.0
				var bd := CultivationSystem.calculate_breakthrough_breakdown(r, "", float(resources.aura), false, card_b)
				if not String(bd.get("next_realm_id", "")).is_empty():
					if float(bd.get("chance_pct", 0.0)) >= 55.0 or float(r["qi_exp"]) >= cur_req * 1.12:
						var auto_pill := ""
						for pk in ["pill_dujie", "pill_huaying", "pill_jiejin", "pill_zhuji", "pill_juqi"]:
							if int(resources.get(pk, 0)) > 0:
								auto_pill = pk
								break
						attempt_resident_breakthrough(int(r.uid), auto_pill, false)

	# Monthly marriage & childbirth check (spring bonus!)
	_try_monthly_marriage_and_birth(season)

	# Low-probability stage-gated caves & roaming encounters (strictly cooldown-gated!)
	var cave_chance := 0.12 if not _has_building("town_inn") else 0.22
	if equipped_card_ids.has("c19"):
		cave_chance += 0.12
	if current_era >= 1 and active_caves.size() < 3 and rng.randf() < cave_chance:
		trigger_cave_spawn(false)

	VillageOriginSystem.tick_monthly_story(self)

	if pending_encounter.is_empty():
		var sect_chance := 0.0
		if sect_envoy_cooldown_months <= 0 and current_era >= 1:
			sect_chance = 0.04 + (0.03 if equipped_card_ids.has("c21") else 0.0)
		if sect_chance > 0.0 and rng.randf() < sect_chance:
			var enc := EncounterSystem.build_sect_encounter(current_era, affiliated_sects, equipped_card_ids, rng, empower_cooldown_months)
			if not enc.is_empty():
				pending_encounter = enc
				sect_envoy_cooldown_months = rng.randi_range(36, 48)
				encounter_prompted.emit(pending_encounter)
		elif empower_cooldown_months <= 0 and (qi_era_awakened or current_era >= 1):
			var master_chance := minf(0.02, 0.008 + (0.006 if _has_building("town_inn") else 0.0) + (0.006 if equipped_card_ids.has("c23") else 0.0))
			if rng.randf() < master_chance:
				pending_encounter = EncounterSystem.build_roaming_master_encounter(current_era, rng)
				empower_cooldown_months = rng.randi_range(72, 96)
				encounter_prompted.emit(pending_encounter)

	if bool(auto_settings.get("auto_induct", false)):
		for r_ind in residents:
			if String(r_ind.get("realm", "mortal")) == "mortal" and String(r_ind.get("root_id", "mortal_none")) != "mortal_none" and int(r_ind.get("age", 18)) >= 14:
				induct_cultivator(int(r_ind.uid))
				break

	if bool(auto_settings.get("auto_sect_diplomacy", false)) and not affiliated_sects.is_empty():
		var sid0 := String(affiliated_sects[0].get("id", ""))
		var er_res := do_sect_errand(sid0)
		if not bool(er_res.get("ok", false)) and int(affiliated_sects[0].get("favor", 0)) >= 40:
			consult_sect_elder(sid0)

	if current_era >= 1:
		_beast_raid_cooldown_months = maxi(0, _beast_raid_cooldown_months - 1)
		if _beast_raid_cooldown_months <= 0:
			var raid_prob := 0.35 if current_era == 1 else 0.40
			if rng.randf() < raid_prob:
				trigger_beast_raid()
				_beast_raid_cooldown_months = rng.randi_range(8, 14)
	else:
		_beast_raid_cooldown_months = 10

	_tick_npc_settlements_month()
	CaveWorldSystem.tick_month_outposts(self)
	EventChainEngine.tick_month(self)
	EconomySinkSystem.tick_monthly_building_upkeep(self)
	var pol_res: Dictionary = {}
	var dem_res: Dictionary = {}
	if not is_mortal_stage():
		pol_res = SectPoliticsSystem.tick_monthly_salaries_and_loyalty(self)
		if not disciples.is_empty():
			dem_res = InnerDemonSystem.tick_monthly_inner_demons(self, get_all_manuals())
	var drama_res: Dictionary = CharacterDramaSystem.tick_monthly_drama(self)
	var chosen_enc: Dictionary = {}
	if not (pol_res.get("encounter", {}) as Dictionary).is_empty():
		chosen_enc = pol_res.get("encounter", {})
	elif not (dem_res.get("encounter", {}) as Dictionary).is_empty():
		chosen_enc = dem_res.get("encounter", {})
	elif not drama_res.is_empty():
		var drama_choices: Array = drama_res.get("choices", [])
		if drama_choices.is_empty():
			var dmsg := String(drama_res.get("message", ""))
			if not dmsg.is_empty():
				log_message.emit(dmsg, String(drama_res.get("tone", "info")))
		else:
			chosen_enc = drama_res
	if not chosen_enc.is_empty() and pending_encounter.is_empty():
		pending_encounter = chosen_enc
		encounter_prompted.emit(pending_encounter)
	_tick_card_decrees_and_events_month()

	if res_changed:
		_notify_roster_changed()

func _on_year_tick() -> void:
	_settling_calendar = true
	_settle_year()
	_calendar_roster_dirty = true
	_finish_calendar_settlement()

func _settle_year() -> void:
	var survivors: Array[Dictionary] = []
	var died_list: Array[Dictionary] = []
	var died_names: Array[String] = []
	for r in residents:
		r["age"] = int(r.get("age", 18)) + 1
		if int(r.age) >= int(r.get("max_lifespan", 75)):
			died_names.append(r.name)
			died_list.append(r)
		else:
			survivors.append(r)

	if not died_names.is_empty():
		var dead_uid_set: Dictionary = {}
		var art_returned := false
		for dead_r in died_list:
			var duid := int(dead_r.get("uid", -1))
			dead_uid_set[duid] = true
			var dead_art := String(dead_r.get("artifact", ""))
			if not dead_art.is_empty() and GameData.ARTIFACTS.has(dead_art):
				artifact_inventory[dead_art] = int(artifact_inventory.get(dead_art, 0)) + 1
				art_returned = true
		for b in buildings:
			var workers: Array = b.get("assigned_worker_uids", [])
			for wi in range(workers.size() - 1, -1, -1):
				if dead_uid_set.has(int(workers[wi])):
					workers.remove_at(wi)
		for si in range(survivors.size()):
			var sp_uid := int(survivors[si].get("spouse_id", -1))
			if sp_uid >= 0 and dead_uid_set.has(sp_uid):
				survivors[si]["spouse_id"] = -1
		residents = survivors
		resources["population"] = residents.size()
		if art_returned:
			inventory_changed.emit()
		var msg := "寿元耗尽：%s 自然坐化/仙逝，族谱铭记其生平。" % "、".join(died_names)
		family_event.emit("death", msg)
		log_message.emit(msg, "warn")
		_note_skip_major("族人仙逝", msg)

		# Sitting-death legacy for cultivators (realm_order >= 1)
		for dead in died_list:
			MasterApprenticeSystem.handle_master_passing(residents, dead, "lifespan", year, month)
			var dead_ord := int(RealmData.get_realm(dead.get("realm", "mortal")).get("order", 0))
			if dead_ord >= 1:
				var ss_gain := dead_ord * 25
				var pill_gain := dead_ord
				add_resources({"spirit_stone": ss_gain, "pill": pill_gain})
				var inheritor_idx := _find_legacy_inheritor_idx(int(dead.uid))
				var inh_name := "后辈门人"
				if inheritor_idx >= 0:
					var inh: Dictionary = residents[inheritor_idx]
					inh["wuxing"] = mini(99, int(inh.get("wuxing", 50)) + 6)
					inh["qi_exp"] = float(inh.get("qi_exp", 0.0)) + 80.0
					inh["manual_mastery"] = minf(100.0, float(inh.get("manual_mastery", 0.0)) + 15.0)
					residents[inheritor_idx] = inh
					inh_name = String(inh.name)
				var leg_msg := "【坐化遗泽】%s（%s）留道果玉简于【%s】（悟性+6、修为+80、熟练+15%%），遗留灵石+%d、回元丹+%d！" % [dead.name, RealmData.get_realm(dead.realm).name, inh_name, ss_gain, pill_gain]
				log_message.emit(leg_msg, "gold")
				record_chronicle("坐化传道 · %s" % dead.name, leg_msg, false)

	# Ancestral hall annual root screening
	if _has_building("ancestral_hall"):
		for i in range(residents.size()):
			var r: Dictionary = residents[i]
			if r.get("realm", "mortal") == "mortal" and int(r.get("age", 0)) >= 6 and r.get("root_id", "") == "hidden_wisp":
				r["root_id"] = "five"
				r = GeneticsSystem.induct_cultivator(r)
				residents[i] = r
				log_message.emit("【祠堂测灵】宗族祠堂灵光大作，%s 隐性灵韵显化，正式踏入引气境！" % r.name, "gold")
				break

	# Multi-sect annual tribute & favor/ejection settlement
	if not affiliated_sects.is_empty():
		var kept_sects: Array[Dictionary] = []
		for s in affiliated_sects:
			var trib := {"silver": int(s.get("tribute_silver", 40)), "spirit_stone": int(s.get("tribute_spirit", 0))}
			if spend_resources(trib):
				s["favor"] = mini(100, int(s.get("favor", 30)) + 12)
				s["contribution"] = int(s.get("contribution", 0)) + 35
				s["missed_tributes"] = 0
				s["tribute_status_text"] = _format_sect_tribute_text(s)
				var gift: Dictionary = s.get("yearly_gift", {})
				add_resources(gift)
				kept_sects.append(s)
				log_message.emit("向【%s】呈送年贡，贡献 +35（%d）、好感 +12（%d），获赐护道灵石与丹药！" % [s.name, int(s.contribution), int(s.favor)], "jade")
			else:
				s["missed_tributes"] = int(s.get("missed_tributes", 0)) + 1
				s["favor"] = maxi(0, int(s.get("favor", 30)) - 15)
				if int(s.missed_tributes) >= 2:
					log_message.emit("连续欠贡！【%s】长老怒而撤寨绝交！" % s.name, "danger")
				else:
					kept_sects.append(s)
					log_message.emit("今年未能凑足【%s】年贡，好感下降至 %d。" % [s.name, int(s.favor)], "warn")
		affiliated_sects = kept_sects
		_sync_affiliated_sect_mirror()

func _find_legacy_inheritor_idx(dead_uid: int) -> int:
	if residents.is_empty():
		return -1
	for i in range(residents.size()):
		if int(residents[i].get("father_id", -1)) == dead_uid or int(residents[i].get("mother_id", -1)) == dead_uid:
			return i
	var best_idx := -1
	var min_age := 999999
	for i in range(residents.size()):
		if residents[i].get("realm", "mortal") != "mortal" and int(residents[i].get("age", 99)) < min_age:
			min_age = int(residents[i].get("age", 99))
			best_idx = i
	if best_idx >= 0:
		return best_idx
	return 0

func _are_kin(a: Dictionary, b: Dictionary) -> bool:
	var a_uid := int(a.get("uid", -1))
	var b_uid := int(b.get("uid", -1))
	if a_uid < 0 or b_uid < 0 or a_uid == b_uid:
		return true
	var a_p: Array = a.get("parents", [])
	var b_p: Array = b.get("parents", [])
	if a_p.has(b_uid) or b_p.has(a_uid):
		return true
	for p in a_p:
		if int(p) >= 0 and b_p.has(p):
			return true
	return false

func _personality_compat(p1: String, p2: String) -> float:
	if p1 == p2:
		return 1.25
	const GOOD_PAIRS := {
		"diligent|serene": 1.30, "serene|diligent": 1.30,
		"sword_hearted|serene": 1.25, "serene|sword_hearted": 1.25,
		"affectionate|diligent": 1.35, "diligent|affectionate": 1.35,
		"clever|affectionate": 1.25, "affectionate|clever": 1.25,
		"unruly|sword_hearted": 1.20, "sword_hearted|unruly": 1.20,
	}
	return float(GOOD_PAIRS.get("%s|%s" % [p1, p2], 0.95))

func _step_social_ecology() -> void:
	if not bool(auto_settings.get("auto_romance", true)):
		return
	var has_social_hub := _has_building("tea_house") or _has_building("town_inn") or _has_building("ancestral_hall") or _has_building("gentry_manor")
	var singles: Array[int] = []
	for i in range(residents.size()):
		var r: Dictionary = residents[i]
		if int(r.get("spouse_id", -1)) < 0 and int(r.get("age", 0)) >= 18 and int(r.get("away_months", 0)) <= 0 and String(r.get("health_state", "healthy")) == "healthy":
			singles.append(i)
	if singles.size() < 2:
		return

	# Keep the same pair and RNG order. Resolve realm data once per candidate.
	var realm_orders := PackedInt32Array()
	for idx in singles:
		var realm_id := String(residents[idx].get("realm", "mortal"))
		realm_orders.append(int(RealmData.get_realm(realm_id).get("order", 0)))
	var married_this_month := false
	for idx_a_pos in range(singles.size()):
		var ia := singles[idx_a_pos]
		var ra: Dictionary = residents[ia]
		if int(ra.get("spouse_id", -1)) >= 0:
			continue
		var rels_a: Dictionary = (ra.get("relationships", {}) as Dictionary).duplicate()
		for k_uid in rels_a.keys():
			if not (rels_a[k_uid] is Dictionary):
				continue
			var rec: Dictionary = rels_a[k_uid]
			if int(rec.get("cooldown", 0)) > 0:
				rec = rec.duplicate()
				rec["cooldown"] = int(rec.get("cooldown", 0)) - 1
				rels_a[k_uid] = rec

		for idx_b_pos in range(idx_a_pos + 1, singles.size()):
			var ib := singles[idx_b_pos]
			var rb: Dictionary = residents[ib]
			if int(rb.get("spouse_id", -1)) >= 0:
				continue
			if String(ra.get("gender", "男")) == String(rb.get("gender", "男")):
				continue
			if _are_kin(ra, rb):
				continue

			var age_diff := absi(int(ra.get("age", 20)) - int(rb.get("age", 20)))
			var is_cult_pair := String(ra.get("realm", "mortal")) != "mortal" or String(rb.get("realm", "mortal")) != "mortal"
			if not is_cult_pair and age_diff > 20:
				continue
			if is_cult_pair and absi(realm_orders[idx_a_pos] - realm_orders[idx_b_pos]) > 2:
				continue

			var same_bldg := int(ra.get("assigned_building_uid", -1)) >= 0 and int(ra.get("assigned_building_uid", -1)) == int(rb.get("assigned_building_uid", -1))
			var interact_chance := (0.48 if same_bldg else 0.16) + (0.14 if has_social_hub else 0.0)
			if rng.randf() > interact_chance:
				continue

			var kb := str(int(rb.get("uid", -1)))
			var rec_b: Dictionary = rels_a.get(kb, {"affinity": 0.0, "stage": "陌生", "shared_months": 0, "cooldown": 0}).duplicate(true)
			if int(rec_b.get("cooldown", 0)) > 0:
				continue

			var compat := _personality_compat(String(ra.get("personality", "diligent")), String(rb.get("personality", "diligent")))
			var age_mult := 0.55 if (not is_cult_pair and age_diff > 12) else 1.0
			var charm_mult := clampf((float(ra.get("charm", 50.0)) + float(rb.get("charm", 50.0))) / 110.0, 0.65, 1.50)
			var gain := rng.randf_range(3.0, 8.5) * compat * age_mult * charm_mult
			var aff := clampf(float(rec_b.get("affinity", 0.0)) + gain, 0.0, 100.0)
			var stage := "陌生"
			if aff >= 80.0:
				stage = "两情相悦"
			elif aff >= 60.0:
				stage = "倾心相交"
			elif aff >= 40.0:
				stage = "熟识同门"
			elif aff >= 20.0:
				stage = "点头之交"
			var prev_stage := String(rec_b.get("stage", "陌生"))
			rec_b["affinity"] = snappedf(aff, 0.1)
			rec_b["stage"] = stage
			rec_b["shared_months"] = int(rec_b.get("shared_months", 0)) + 1
			rels_a[kb] = rec_b

			if prev_stage != "倾心相交" and stage == "倾心相交":
				var deeds: Array[String] = ["同席品茗论道", "演武切磋互助", "月下共赏灵山", "互赠护身玉符"]
				log_message.emit("【门人情谊】%s 与 %s %s，渐生倾慕之心。" % [String(ra.get("name", "")), String(rb.get("name", "")), deeds[rng.randi_range(0, deeds.size() - 1)]], "jade")
			elif aff >= 80.0 and not married_this_month:
				if float(ra.get("mood", 70.0)) >= 55.0 and float(rb.get("mood", 70.0)) >= 55.0 and rng.randf() < 0.65:
					ra["relationships"] = rels_a
					residents[ia] = ra
					marry_residents(int(ra.get("uid", -1)), int(rb.get("uid", -1)))
					married_this_month = true
					break
				else:
					rec_b["cooldown"] = 6
					rec_b["affinity"] = 68.0
					rec_b["stage"] = "倾心相交"
					rels_a[kb] = rec_b
		ra["relationships"] = rels_a
		residents[ia] = ra

func _try_monthly_marriage_and_birth(season: String) -> void:
	var pop_cap := int(resources.get("pop_cap", 8))
	if float(resources.get("grain", 0.0)) < 18.0:
		return

	_step_social_ecology()

	# Childbirth for married couples when housing space exists
	if residents.size() >= pop_cap:
		return
	var birth_chance := 0.18 if season == "春" else 0.10
	if equipped_card_ids.has("c24"):
		birth_chance += 0.08
	if rng.randf() > birth_chance:
		return

	for r in residents:
		var sp_id := int(r.get("spouse_id", -1))
		if r.get("gender", "男") == "男" and sp_id >= 0:
			var mother := get_resident(sp_id)
			if mother.is_empty():
				continue
			var env_bonus := (0.20 if _has_building("ancestral_hall") else 0.0) + (0.15 if _has_building("gentry_manor") else 0.0)
			var card_bonus := (0.25 if equipped_card_ids.has("c20") else 0.0) + (0.15 if equipped_card_ids.has("c24") else 0.0)
			var gen := maxi(int(r.get("generation", 1)), int(mother.get("generation", 1))) + 1
			var child := GeneticsSystem.breed_child(_next_uid, r, mother, env_bonus, card_bonus, gen, rng)
			_next_uid += 1
			residents.append(child)
			resources["population"] = residents.size()
			var bmsg := "添丁进口：【%s】与【%s】诞下第 %d 代子嗣【%s】（%s · %s）！" % [r.name, mother.name, gen, child.name, child.aptitude_grade, child.rarity_label]
			family_event.emit("birth", bmsg)
			log_message.emit(bmsg, "gold" if child.aptitude_grade in ["天才", "绝世天骄", "完美妖孽"] else "jade")
			AudioManager.play_sfx("pill_chime")
			_sync_disciples_projection()
			_notify_roster_changed()
			return

# ==================== HARVEST, OBJECTIVES & COMBAT ====================

func get_best_gather_profile(res_type: String, near_pos: Vector2i = Vector2i(-1, -1)) -> Dictionary:
	var ref_pos := near_pos if near_pos.x >= 0 else valley_center
	var best_score := -999999.0
	var best_profile := {
		"speed_mult": 1.0,
		"yield_bonus": 0.0,
		"depot_uid": -1,
		"depot_pos": valley_center,
		"depot_name": "荒野营地",
	}
	var fallback_hut := {}
	var prefer_warehouse := float(resources.get(res_type, 0.0)) >= float(BASE_STORAGE_CAPS.get(res_type, 999999.0)) * 0.90
	for b in buildings:
		if not is_building_operational(b):
			continue
		var cfg := GameData.get_building(b.id)
		var bpos: Vector2i = b.get("grid_pos", valley_center)
		if b.id == "hut" and fallback_hut.is_empty():
			fallback_hut = {"uid": int(b.uid), "pos": bpos, "name": b.name}
		var depot_list: Array = cfg.get("depot_for", [])
		var sc: Dictionary = cfg.get("storage_cap", {})
		var is_wh := (String(cfg.get("category", "")) == "storage" or sc.has(res_type))
		if not depot_list.has(res_type) and not (prefer_warehouse and is_wh):
			continue
		var lvl := int(b.get("level", 1))
		var spd := float(cfg.get("gather_speed_mult", 1.0)) * (1.0 + 0.12 * float(lvl - 1))
		var yld := float(cfg.get("yield_bonus", 0.0)) + 0.10 * float(lvl - 1)
		var dist := float(absi(bpos.x - ref_pos.x) + absi(bpos.y - ref_pos.y))
		var score := spd * 100.0 - dist * 0.25 + (180.0 if (prefer_warehouse and is_wh) else 0.0)
		if score > best_score:
			best_score = score
			best_profile = {
				"speed_mult": snappedf(spd, 0.01),
				"yield_bonus": snappedf(yld, 0.01),
				"depot_uid": int(b.uid),
				"depot_pos": bpos,
				"depot_name": b.name,
			}

	if int(best_profile.depot_uid) < 0 and not fallback_hut.is_empty():
		best_profile["depot_uid"] = int(fallback_hut.uid)
		best_profile["depot_pos"] = fallback_hut.pos
		best_profile["depot_name"] = String(fallback_hut.name)
	return best_profile

func _is_completed_warehouse_for(depot: Dictionary, res_type: String) -> bool:
	if not is_building_operational(depot):
		return false
	var dcfg := GameData.get_building(String(depot.get("id", "")))
	if String(dcfg.get("category", "")) == "storage":
		return true
	if dcfg.get("storage_cap", {}).has(res_type):
		return true
	return false

func _warn_excess_warehouse(res_key: String, base_cap: float) -> void:
	var cur_day := (year - 1) * 360 + (month - 1) * 30 + day
	var warn_k := "excess_" + res_key
	var prev_day := int(_last_cap_warn_day.get(warn_k, -999))
	if cur_day - prev_day >= 15:
		_last_cap_warn_day[warn_k] = cur_day
		log_message.emit("【基础存量已满】%s 已达默认上限（%.0f），请建仓库并将采集资源运抵仓库入库！" % [GameData.get_res_cn(res_key), base_cap], "warn")

func deliver_harvest(res_type: String, base_amount: float, depot_uid: int = -1, worker_name: String = "", deliver_pos: Vector2i = Vector2i(-1, -1)) -> Dictionary:
	if base_amount <= 0.0 or not resources.has(res_type):
		return {}
	var actual_pos := deliver_pos if deliver_pos.x >= 0 else valley_center
	var mult := 1.0
	var depot := get_building_by_uid(depot_uid)
	if is_building_operational(depot):
		var dcfg := GameData.get_building(depot.id)
		var depot_list: Array = dcfg.get("depot_for", [])
		var y_bonus := float(dcfg.get("yield_bonus", 0.0)) if depot_list.has(res_type) else 0.0
		mult += float(depot.get("fengshui_bonus", 0.0)) + 0.15 * float(int(depot.get("level", 1)) - 1) + y_bonus

	var actual := snappedf(maxf(0.1, base_amount * mult), 0.1)
	var cur_res := float(resources.get(res_type, 0.0))
	var new_val := cur_res + actual
	if res_type in STORAGE_CLAMP_KEYS:
		var base_cap := float(BASE_STORAGE_CAPS.get(res_type, 999999.0))
		var total_cap := float(storage_caps.get(res_type, 999999.0))
		if new_val > base_cap:
			var valid_wh := _is_completed_warehouse_for(depot, res_type)
			if not valid_wh:
				# Also verify if an upgraded/built warehouse exists AND delivery is directed to a depot/warehouse
				new_val = maxf(cur_res, base_cap)
				_warn_excess_warehouse(res_type, base_cap)
			elif new_val > total_cap:
				new_val = maxf(cur_res, total_cap)
				_warn_storage_cap(res_type, total_cap)
	resources[res_type] = new_val
	var stored_gain := snappedf(maxf(0.0, new_val - cur_res), 0.1) if (res_type in STORAGE_CLAMP_KEYS) else actual
	if stats_harvested.has(res_type) and stored_gain > 0.0:
		stats_harvested[res_type] = float(stats_harvested[res_type]) + stored_gain

	var bonus_spirit := 0.0
	var bonus_jade := 0.0
	if not depot.is_empty() and depot.id in ["mine", "iron_foundry_mine", "spirit_vein_mine"] and res_type in ["stone", "iron", "coal"]:
		var ss_chance := 0.35 if depot.id == "spirit_vein_mine" else (0.20 if depot.id == "iron_foundry_mine" else 0.15)
		if rng.randf() < ss_chance:
			bonus_spirit = 3.0 if depot.id == "spirit_vein_mine" else 2.0
			var sp_cap := float(storage_caps.get("spirit_stone", 999999.0))
			resources["spirit_stone"] = minf(maxf(float(resources.spirit_stone), sp_cap), float(resources.spirit_stone) + bonus_spirit)
			stats_harvested["spirit_stone"] = float(stats_harvested.get("spirit_stone", 0.0)) + bonus_spirit
			harvest_delivered.emit("spirit_stone", bonus_spirit, actual_pos)
			log_message.emit("矿脉深掘透出灵气，额外掘出下品灵石 +%.0f！" % bonus_spirit, "jade")
		if depot.id in ["iron_foundry_mine", "spirit_vein_mine"] and rng.randf() < 0.12:
			bonus_jade = 1.0
			var sj_cap := float(storage_caps.get("spirit_jade", 999999.0))
			resources["spirit_jade"] = minf(maxf(float(resources.get("spirit_jade", 0.0)), sj_cap), float(resources.get("spirit_jade", 0.0)) + bonus_jade)
			stats_harvested["spirit_jade"] = float(stats_harvested.get("spirit_jade", 0.0)) + bonus_jade
			harvest_delivered.emit("spirit_jade", bonus_jade, actual_pos)
			log_message.emit("晶脉共鸣！额外采得温润灵玉 +1！", "gold")

	if stored_gain > 0.0:
		harvest_delivered.emit(res_type, stored_gain, actual_pos)
	resources_changed.emit(resources)
	advance_era_if_ready()
	return {
		"res_type": res_type,
		"amount": stored_gain,
		"bonus_spirit": bonus_spirit,
		"bonus_jade": bonus_jade,
		"worker": worker_name,
		"pos": actual_pos,
	}

func get_current_objectives() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	match current_era:
		0:
			var w := float(stats_harvested.get("wood", 0.0))
			var s := float(stats_harvested.get("stone", 0.0))
			list.append({"text": "选中村民，右键伐木 (%.0f/30)" % minf(w, 30.0), "done": w >= 30.0})
			list.append({"text": "选中村民，右键采石 (%.0f/20)" % minf(s, 20.0), "done": s >= 20.0})
			list.append({"text": "建林边伐木棚或暖冬篝火堆", "done": _has_building("lumber") or _has_building("village_bonfire"), "action": "build", "action_label": "去建造"})
			list.append({"text": "扩建村落（%d/4 栋 · %d/6 人）" % [buildings.size(), int(resources.population)], "done": buildings.size() >= 4 and int(resources.population) >= 6, "action": "build", "action_label": "去建造"})
		1:
			var ir := maxf(float(resources.get("iron", 0.0)), float(stats_harvested.get("iron", 0.0)))
			list.append({"text": "建造大户宅院/宗族祠堂/云来客栈等城镇建筑", "done": _has_building("gentry_manor") or _has_building("ancestral_hall") or _has_building("town_inn") or _has_building("market"), "action": "build", "action_label": "去建造"})
			list.append({"text": "采集矿脉积累寒铁 (%.0f/15)" % minf(ir, 15.0), "done": ir >= 15.0})
			list.append({"text": "安排婚配繁衍或探索周边引气洞府", "done": _has_married_couple() or active_caves.is_empty(), "action": "diplomacy", "action_label": "去探洞"})
			list.append({"text": "发展至 6 栋建筑与 10 人口叩开仙门 (%d/6栋 · %d/10人)" % [buildings.size(), int(resources.population)], "done": buildings.size() >= 6 and int(resources.population) >= 10, "action": "build", "action_label": "去建造"})
		2:
			list.append({"text": "完成四选一入仙奇遇抉择", "done": not ascension_path.is_empty()})
			list.append({"text": "建造城池与外门建筑（城门/粮仓/药园/演武坪）", "done": _count_tier("city") >= 1 or _count_tier("cave_mansion") >= 1, "action": "build", "action_label": "去建造"})
			list.append({"text": "积累 80 灵石并引导修士入仙途 (%.0f/80 · %d/1)" % [minf(float(resources.spirit_stone), 80.0), disciples.size()], "done": float(resources.spirit_stone) >= 80.0 and disciples.size() >= 1, "action": "disciples", "action_label": "看弟子"})
			list.append({"text": "扩建至 9 栋建筑与 16 人口开辟仙家洞府 (%d/9栋 · %d/16人)" % [buildings.size(), int(resources.population)], "done": buildings.size() >= 9 and int(resources.population) >= 16, "action": "build", "action_label": "去建造"})
		3:
			list.append({"text": "祈天抽卡构筑 6 张以上天道牌组 (%d/6)" % equipped_card_ids.size(), "done": equipped_card_ids.size() >= 6, "action": "cards", "action_label": "配卡组"})
			list.append({"text": "培养修士破境至筑基或确立宗门师徒传承", "done": get_highest_realm_order() >= 3 or _has_master_apprentice(), "action": "disciples", "action_label": "看弟子"})
			list.append({"text": "出征清剿至少 1 处野外秘境 (%d/1)" % cleared_sites.size(), "done": cleared_sites.size() >= 1, "action": "combat", "action_label": "去出征"})
			list.append({"text": "达 13 栋建筑、26 人口与 350 灵石晋升万古道统", "done": buildings.size() >= 13 and int(resources.population) >= 26 and float(resources.spirit_stone) >= 350.0, "action": "build", "action_label": "去建造"})
		_:
			list.append({"text": "定鼎纯血 T5 或双道合流 T3 宗门道统", "done": dao_evolution.get("mode", "") in ["pure_t5", "hybrid_t3"], "action": "evolution", "action_label": "看道统"})
			list.append({"text": "培养修士渡过渡劫境飞升仙界（解锁地仙～道祖）", "done": immortal_unlocked, "action": "disciples", "action_label": "看弟子"})
			list.append({"text": "踏碎九天成仙路终局秘境", "done": cleared_sites.has("immortal_road_gate"), "action": "combat", "action_label": "去出征"})
	return list


func _has_master_apprentice() -> bool:
	for r in residents:
		if int(r.get("master_uid", -1)) >= 0:
			return true
	return false

func get_active_sect_skills() -> Array[Dictionary]:
	var skills: Array[Dictionary] = []
	var raw: Array = synergy_state.get("active_skills", [])
	for s in raw:
		skills.append(s)
	return skills

func cast_sect_skill(skill_id: String) -> bool:
	for s in get_active_sect_skills():
		if s.skill_id == skill_id:
			if not spend_resources({"spirit_stone": 25}):
				log_message.emit("施展宗门绝学需消耗 25 灵石。", "warn")
				return false
			AudioManager.play_sfx("sword_slash")
			skill_cast.emit(skill_id, s.skill_name, s.dao)
			log_message.emit("宗门绝学发动：【%s】！" % s.skill_name, "gold")
			return true
	return false

func trigger_next_cataclysm(cataclysm_id: String = "") -> void:
	var cid := cataclysm_id
	if cid.is_empty():
		cid = _get_next_cataclysm_id()
	var cdata := GameData.get_cataclysm(cid)
	if cdata.is_empty():
		return
	active_cataclysm_id = cid
	var atmo: Dictionary = cdata.get("atmosphere", {})
	blood_intensity = float(atmo.get("blood_intensity", 0.0))
	dearth_intensity = float(atmo.get("dearth_intensity", 0.0))
	atmosphere_changed.emit(blood_intensity, dearth_intensity)
	AudioManager.play_sfx("cataclysm_horn")
	cataclysm_triggered.emit(cid, cdata)
	var cmsg := "天地大劫降临：【%s】！" % cdata.name
	log_message.emit(cmsg, "danger")
	_note_skip_major("天地大劫", cmsg)

func resolve_cataclysm_choice(cataclysm_id: String, choice_id: String) -> String:
	var cdata := GameData.get_cataclysm(cataclysm_id)
	if cdata.is_empty():
		return ""
	var chosen: Dictionary = {}
	for ch in cdata.get("choices", []):
		if ch.id == choice_id:
			chosen = ch
			break
	if chosen.is_empty():
		return ""

	var fx: Dictionary = chosen.get("effects", {})
	var res_delta: Dictionary = {}
	for k in ["morale", "spirit_stone", "pill", "silver", "iron", "grain", "talisman_guard", "talisman_thunder"]:
		if fx.has(k):
			res_delta[k] = fx[k]
	if not res_delta.is_empty():
		add_resources(res_delta)

	if fx.has("race"):
		var rdict: Dictionary = fx.race
		for r in rdict.keys():
			_apply_race_weight(r, float(rdict[r]))

	if fx.has("transmute"):
		var pair: Array = fx.transmute
		_try_transmute_first(String(pair[0]), String(pair[1]))

	if bool(fx.get("draw_free_card", false)):
		pray_draw_card(true)
	if bool(fx.get("recruit_free", false)):
		recruit_disciple(true)

	active_cataclysm_id = ""
	cataclysm_index = (cataclysm_index + 1) % GameData.CATACLYSM_SEQUENCE.size()
	cataclysm_timer = 0.0
	blood_intensity = 0.0
	dearth_intensity = 0.0
	atmosphere_changed.emit(0.0, 0.0)
	_recompute_all()

	var outcome: String = chosen.get("outcome", "")
	cataclysm_resolved.emit(cataclysm_id, choice_id, outcome)
	log_message.emit("法典定鼎：%s" % outcome, "gold")

	if bool(fx.get("trigger_immortal_road", false)):
		request_expedition("immortal_road_gate")
	return outcome

func assign_resident_to_squad(uid: int, squad_id: int) -> bool:
	if _find_resident_idx(uid) < 0:
		return false
	for i in range(military_squads.size()):
		var members: Array = (military_squads[i].get("member_uids", []) as Array).duplicate()
		if int(military_squads[i].id) == squad_id:
			if not members.has(uid):
				members.append(uid)
		else:
			members.erase(uid)
		military_squads[i]["member_uids"] = members
	squads_changed.emit(military_squads)
	return true

func remove_resident_from_squad(uid: int) -> void:
	for i in range(military_squads.size()):
		var members: Array = (military_squads[i].get("member_uids", []) as Array).duplicate()
		if members.has(uid):
			members.erase(uid)
			military_squads[i]["member_uids"] = members
	squads_changed.emit(military_squads)

func get_squad_summary(squad_id: int) -> Dictionary:
	for sq in military_squads:
		if int(sq.get("id", -1)) == squad_id:
			var valid_uids: Array[int] = []
			var total_pow := 0.0
			for u_v in sq.get("member_uids", []):
				var r := get_resident(int(u_v))
				if not r.is_empty() and int(r.get("away_months", 0)) <= 0:
					valid_uids.append(int(u_v))
					total_pow += float(r.get("evaluation", {}).get("power", 35.0))
			return {"id": squad_id, "name": String(sq.get("name", "战营")), "member_uids": valid_uids, "count": valid_uids.size(), "power": total_pow}
	return {"id": -1, "name": "全军出击", "member_uids": [], "count": residents.size(), "power": float(get_world_combat_power().get("total_power", 0.0))}

func request_expedition(site_id: String, squad_id: int = -1) -> bool:
	var site := GameData.get_wild_site(site_id)
	if site.is_empty():
		return false
	for ex in active_expeditions:
		if String(ex.get("site_id", "")) == site_id:
			log_message.emit("【%s】已有战营正在征讨途中，请勿重复派兵！" % String(site.get("name", site_id)), "warn")
			return false
	var use_sq := squad_id if squad_id >= 0 else active_squad_id
	var squad_name := "全军出击"
	var member_uids: Array[int] = []
	var squad_power := 0.0
	if use_sq >= 0:
		var sinfo := get_squad_summary(use_sq)
		squad_name = String(sinfo.get("name", "战营"))
		for u_v in sinfo.get("member_uids", []):
			var r := get_resident(int(u_v))
			if r.is_empty():
				continue
			if int(r.get("away_months", 0)) > 0 or int(r.get("expedition_id", 0)) > 0:
				continue
			member_uids.append(int(u_v))
			squad_power += float(r.get("combat_power", 40.0))
		if member_uids.is_empty():
			log_message.emit("【%s】暂无可用修士（可能正在外派或未编组）！" % squad_name, "warn")
			return false
		squad_power = maxf(squad_power, float(sinfo.get("power", 120.0)))
	else:
		for r in residents:
			if int(r.get("away_months", 0)) > 0 or int(r.get("expedition_id", 0)) > 0:
				continue
			if String(r.get("realm", "mortal")) != "mortal":
				member_uids.append(int(r.get("uid", -1)))
				squad_power += float(r.get("combat_power", 40.0))
		if member_uids.is_empty():
			for r in residents:
				if int(r.get("away_months", 0)) > 0 or int(r.get("expedition_id", 0)) > 0:
					continue
				if String(r.get("health_state", "healthy")) == "healthy":
					member_uids.append(int(r.get("uid", -1)))
					squad_power += float(r.get("combat_power", 20.0))
		if member_uids.is_empty():
			log_message.emit("宗门暂无可出征人手！", "warn")
			return false
		squad_power = maxf(squad_power, float(get_world_combat_power().get("total_power", 120.0)))

	var rec_power := float(site.get("recommended_power", 420.0))
	var total_days := 30
	if rec_power > 3500.0:
		total_days = 150
	elif rec_power > 2000.0:
		total_days = 120
	elif rec_power > 1200.0:
		total_days = 90
	elif rec_power > 500.0:
		total_days = 60

	var exp_id := _next_uid
	_next_uid += 1
	var away_m := maxi(1, int(ceil(float(total_days) / float(DAYS_PER_MONTH))))
	for i in range(residents.size()):
		if member_uids.has(int(residents[i].get("uid", -1))):
			residents[i]["expedition_id"] = exp_id
			residents[i]["away_months"] = away_m
			unassign_worker(int(residents[i].get("uid", -1)))

	var exp_rec := {
		"id": exp_id,
		"site_id": site_id,
		"site_name": String(site.get("name", site_id)),
		"squad_id": use_sq,
		"squad_name": squad_name,
		"member_uids": member_uids,
		"squad_power": squad_power,
		"recommended_power": rec_power,
		"total_days": total_days,
		"days_elapsed": 0,
		"days_left": total_days,
		"progress": 0.0,
		"event_35_done": false,
		"event_70_done": false,
		"events_log": [],
	}
	active_expeditions.append(exp_rec)
	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	expeditions_changed.emit(active_expeditions)
	AudioManager.play_sfx("sword_slash")
	log_message.emit("山门点将：【%s】（%d人 · 战力%.0f）拔营出征【%s】，预计耗时 %d 日！" % [squad_name, member_uids.size(), squad_power, String(site.get("name", site_id)), total_days], "gold")
	return true

func _tick_expeditions_day() -> void:
	if active_expeditions.is_empty():
		return
	var remaining: Array[Dictionary] = []
	var completed: Array[Dictionary] = []
	for ex in active_expeditions:
		var elapsed := int(ex.get("days_elapsed", 0)) + 1
		var total_d := maxi(1, int(ex.get("total_days", 30)))
		var prog := clampf(float(elapsed) / float(total_d), 0.0, 1.0)
		ex["days_elapsed"] = elapsed
		ex["days_left"] = maxi(0, total_d - elapsed)
		ex["progress"] = prog
		if prog >= 0.35 and not bool(ex.get("event_35_done", false)):
			ex["event_35_done"] = true
			_trigger_expedition_mid_event(ex, "前锋探路")
		if prog >= 0.70 and not bool(ex.get("event_70_done", false)):
			ex["event_70_done"] = true
			_trigger_expedition_mid_event(ex, "深入禁地")
		if elapsed >= total_d:
			completed.append(ex)
		else:
			remaining.append(ex)
	active_expeditions = remaining
	for done_ex in completed:
		_resolve_expedition(done_ex)
	expeditions_changed.emit(active_expeditions)

func _trigger_expedition_mid_event(ex: Dictionary, stage_label: String) -> void:
	var roll := rng.randf()
	var sname := String(ex.get("site_name", "秘境"))
	var elog: Array = ex.get("events_log", [])
	var note := ""
	if roll < 0.35:
		var ss := rng.randi_range(6, 18)
		add_resources({"spirit_stone": ss, "herb": rng.randi_range(4, 12)})
		note = "【%s·%s】途中发现灵草石脉，顺手采得灵石 +%d！" % [sname, stage_label, ss]
		log_message.emit(note, "jade")
	elif roll < 0.65:
		ex["squad_power"] = float(ex.get("squad_power", 100.0)) * 1.06
		note = "【%s·%s】全军破除古修残阵，士气大振（战力 +6%%）！" % [sname, stage_label]
		log_message.emit(note, "info")
	elif roll < 0.88:
		ex["squad_power"] = float(ex.get("squad_power", 100.0)) * 0.94
		note = "【%s·%s】遭遇巡山妖兽伏击，折损些许元气（战力 -6%%）。" % [sname, stage_label]
		log_message.emit(note, "warn")
	else:
		add_resources({"morale": 4.0})
		note = "【%s·%s】夜宿古道灵泉，门人休整顺畅（士气 +4）。" % [sname, stage_label]
		log_message.emit(note, "info")
	elog.append(note)
	ex["events_log"] = elog

func _resolve_expedition(ex: Dictionary) -> void:
	var site_id := String(ex.get("site_id", ""))
	var site := GameData.get_wild_site(site_id)
	var site_name := String(ex.get("site_name", site.get("name", site_id)))
	var sq_pow := float(ex.get("squad_power", 100.0))
	var rec_pow := maxf(1.0, float(ex.get("recommended_power", 400.0)))
	var ratio := sq_pow / rec_pow
	var win_chance := clampf(0.15 + (ratio - 0.65) * 0.95, 0.08, 0.96)
	var victory := rng.randf() < win_chance
	var member_uids: Array = ex.get("member_uids", [])
	var rewards: Dictionary = (site.get("rewards", {}) as Dictionary).duplicate(true)
	var casualties: Array[String] = []
	var injured: Array[String] = []

	if victory:
		if not cleared_sites.has(site_id):
			cleared_sites.append(site_id)
		var res_gain: Dictionary = {}
		for k in ["iron", "herb", "spirit_stone", "talisman_thunder"]:
			if rewards.has(k):
				res_gain[k] = rewards[k]
		var core_key := "demon_core_1" if rec_pow < 1000.0 else ("demon_core_2" if rec_pow < 2500.0 else "demon_core_3")
		var core_cnt := rng.randi_range(1, 3)
		res_gain[core_key] = core_cnt
		rewards[core_key] = core_cnt
		add_resources(res_gain)
		if site_id == "beast_pool":
			hunt_beast_drop(2)
		if rewards.has("race"):
			var rdict: Dictionary = rewards.race
			for r in rdict.keys():
				_apply_race_weight(r, float(rdict[r]))
		if bool(rewards.get("draw_card", false)):
			pray_draw_card(true)
		if rng.randf() < 0.35:
			var pool_m := ["qingyun_sword_scroll", "ziwei_array_canon", "wanshou_taming_script", "qingming_sword_sutra", "jiuzhuan_elixir_canon"]
			for pm in pool_m:
				if not owned_manuals.has(pm):
					grant_manual(pm)
					rewards["manual_id"] = pm
					break
		if not affiliated_sects.is_empty():
			add_sect_contribution("", 15)
		for i in range(residents.size()):
			if member_uids.has(int(residents[i].get("uid", -1))):
				residents[i]["expedition_id"] = 0
				residents[i]["away_months"] = 0
				residents[i]["qi_exp"] = float(residents[i].get("qi_exp", 0.0)) + 45.0
		if member_uids.size() >= 2:
			record_shared_survival(int(member_uids[0]), int(member_uids[1]), "联手征讨%s" % site_name)
		if bool(rewards.get("victory", false)):
			var best := get_best_prodigy()
			var pname: String = best.get("name", "无名剑仙")
			record_chronicle(
				"%s · 踏碎九天成仙路" % dao_evolution.get("title", "万古仙门"),
				"护宗天骄【%s】携宗门战阵破除散仙护道大阵，名垂万古仙门编年史！" % pname,
				true
			)
		AudioManager.play_sfx("era_gong")
	else:
		var power_gap := (rec_pow - sq_pow) / rec_pow
		var dead_uids: Array[int] = []
		for i in range(residents.size()):
			var ruid := int(residents[i].get("uid", -1))
			if not member_uids.has(ruid):
				continue
			if power_gap > 0.40 and rng.randf() < 0.25:
				dead_uids.append(ruid)
				casualties.append(String(residents[i].get("name", "无名修士")))
			else:
				residents[i]["expedition_id"] = 0
				residents[i]["away_months"] = 0
				residents[i]["health_state"] = "sick"
				residents[i]["sick_days"] = 0
				residents[i]["illness_name"] = "重伤垂危" if power_gap > 0.25 else "轻伤未愈"
				residents[i]["injury_months"] = 2 if power_gap > 0.25 else 1
				injured.append(String(residents[i].get("name", "无名修士")))
		if not dead_uids.is_empty():
			for duid in dead_uids:
				remove_resident_from_squad(duid)
				var didx := _find_resident_idx(duid)
				if didx >= 0:
					residents.remove_at(didx)
			resources["population"] = residents.size()
		add_resources({"morale": -12.0})
		AudioManager.play_sfx("cataclysm_horn")

	_sync_disciples_projection()
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	_recompute_all()
	var msg := ""
	if victory:
		msg = "远征凯旋！【%s】攻克【%s】，缴获灵石与妖丹秘藏！" % [String(ex.get("squad_name", "战营")), site_name]
		log_message.emit(msg, "gold")
	else:
		var loss_txt := (" 阵亡：%s。" % "、".join(casualties)) if not casualties.is_empty() else ""
		msg = "远征失利：【%s】撤离【%s】，%d人负伤。%s" % [String(ex.get("squad_name", "战营")), site_name, injured.size(), loss_txt]
		log_message.emit(msg, "danger")
	var report := {
		"site_id": site_id,
		"site_name": site_name,
		"squad_name": String(ex.get("squad_name", "")),
		"victory": victory,
		"rewards": rewards,
		"casualties": casualties,
		"injured": injured,
		"events_log": ex.get("events_log", []),
		"message": msg,
	}
	expedition_finished.emit(report)
	combat_finished.emit(site_id, victory, rewards)

func consume_combat_supplies(pill_need: int = 3, guard_need: int = 2, thunder_need: int = 1) -> Dictionary:
	var has_pills := int(resources.pill) >= pill_need
	var has_talismans := int(resources.talisman_guard) >= guard_need
	if has_pills:
		resources["pill"] = int(resources.pill) - pill_need
	else:
		resources["pill"] = 0
	if has_talismans:
		resources["talisman_guard"] = int(resources.talisman_guard) - guard_need
	else:
		resources["talisman_guard"] = 0
	if int(resources.talisman_thunder) >= thunder_need:
		resources["talisman_thunder"] = int(resources.talisman_thunder) - thunder_need
	resources_changed.emit(resources)
	var ok := has_pills
	var res := {
		"ok": ok,
		"has_pills": has_pills,
		"has_talismans": has_talismans,
		"consumed_pills": pill_need if has_pills else 0,
		"consumed_guard": guard_need if has_talismans else 0,
	}
	combat_supply_tick.emit(ok, res)
	return res

func complete_combat(site_id: String, victory: bool) -> void:
	var site := GameData.get_wild_site(site_id)
	var rewards: Dictionary = site.get("rewards", {})
	if victory:
		if not cleared_sites.has(site_id):
			cleared_sites.append(site_id)
		var res_gain: Dictionary = {}
		for k in ["iron", "herb", "spirit_stone", "talisman_thunder"]:
			if rewards.has(k):
				res_gain[k] = rewards[k]
		add_resources(res_gain)
		if site_id == "beast_pool":
			hunt_beast_drop(2)
		if rewards.has("race"):
			var rdict: Dictionary = rewards.race
			for r in rdict.keys():
				_apply_race_weight(r, float(rdict[r]))
		if bool(rewards.get("draw_card", false)):
			pray_draw_card(true)
		if not affiliated_sects.is_empty():
			add_sect_contribution("", 15)
		if disciples.size() >= 2:
			record_shared_survival(int(disciples[0].uid), int(disciples[1].uid), "联手征讨%s" % site.get("name", site_id))
		if bool(rewards.get("victory", false)):
			var best := get_best_prodigy()
			var pname: String = best.get("name", "无名剑仙")
			record_chronicle(
				"%s · 踏碎九天成仙路" % dao_evolution.get("title", "万古仙门"),
				"护宗天骄【%s】携宗门战阵破除散仙护道大阵，名垂万古仙门编年史！" % pname,
				true
			)
		AudioManager.play_sfx("era_gong")
		log_message.emit("凯旋大捷！攻克【%s】，缴获灵石秘藏！" % site.get("name", site_id), "gold")
	else:
		add_resources({"morale": -12.0})
		AudioManager.play_sfx("cataclysm_horn")
		log_message.emit("斗法失利：未能攻下【%s】，请先炼丹备符并提升天骄契合度！" % site.get("name", site_id), "danger")
	_recompute_all()
	combat_finished.emit(site_id, victory, rewards)

func get_world_combat_power() -> Dictionary:
	var squad_power := 120.0 + float(resources.population) * 6.0
	for b in buildings:
		if not is_building_operational(b):
			continue
		var cfg := GameData.get_building(b.id)
		var prod: Dictionary = cfg.get("produces", {})
		for k in ["array_power", "sword_power", "beast_power", "body_power", "soul_power"]:
			if prod.has(k):
				squad_power += float(prod[k]) * 10.0 * float(b.get("level", 1))
	squad_power += float(synergy_state.get("total_power_bonus", 0)) * 5.0

	var prodigy := get_best_prodigy()
	var p_eval: Dictionary = prodigy.get("evaluation", {}) if prodigy.get("evaluation") is Dictionary else {}
	var prodigy_power := float(p_eval.get("power", 120))
	var can_leap := bool(p_eval.get("can_leap", false))
	if can_leap:
		prodigy_power *= 1.35

	return {
		"squad_power": squad_power,
		"prodigy_power": prodigy_power,
		"total_power": squad_power + prodigy_power,
		"can_leap": can_leap,
	}

func record_chronicle(title: String, summary: String, victory: bool = false) -> void:
	var best := get_best_prodigy()
	var entry := {
		"seed": world_seed,
		"year": year,
		"era": current_era,
		"dao": dao_evolution.get("title", "凡俗小镇"),
		"prodigy": best.get("name", "无"),
		"title": title,
		"summary": summary,
		"victory": victory,
		"timestamp": Time.get_datetime_string_from_system(false, true),
	}
	chronicles = ChronicleSystem.append_entry(entry)
	chronicles_updated.emit(chronicles)

func load_chronicles() -> Array[Dictionary]:
	chronicles = ChronicleSystem.load_entries()
	return chronicles

# ==================== TIERED BEAST RAIDS & AI NEIGHBOR SETTLEMENTS ====================

func trigger_beast_raid(force_tier: int = 0) -> Dictionary:
	return ThreatRaidSystem.trigger_raid(self, force_tier)

func resolve_beast_raid(raid_info: Dictionary, victory: bool) -> Dictionary:
	return ThreatRaidSystem.resolve_raid(self, raid_info, victory)

func _spawn_npc_settlements(count: int) -> void:
	npc_settlements = []
	if count <= 0:
		return
	var presets: Array[Dictionary] = [
		{
			"name": "青溪村", "tier": "village", "sprite": "bldg_npc_village",
			"pop": 11, "power": 280, "silver": 240.0,
			"blood_type": "dragon", "blood_purity": 0.30,
			"manuals": ["qingshi_qi", "bull_bone", "dragon_scale_art", "qingyun_sword_scroll"], "recipes": ["pill_huiyuan"],
			"res": {"grain": 120, "wood": 90, "herb": 45, "iron": 25, "spirit_stone": 30},
			"offset": Vector2i(-24, -22),
		},
		{
			"name": "赤石镇", "tier": "town", "sprite": "bldg_npc_town",
			"pop": 18, "power": 520, "silver": 460.0,
			"blood_type": "demon", "blood_purity": 0.50,
			"manuals": ["houtu_qi", "hundred_beast_body", "ziwei_array_canon"], "recipes": ["pill_juqi", "pill_xisui"],
			"res": {"grain": 160, "stone": 140, "iron": 60, "coal": 80, "spirit_stone": 65},
			"offset": Vector2i(28, -18),
		},
		{
			"name": "云隐寨", "tier": "village", "sprite": "bldg_npc_village",
			"pop": 14, "power": 410, "silver": 320.0,
			"blood_type": "ghost", "blood_purity": 0.40,
			"manuals": ["wood_elixir", "soul_banner", "wanshou_taming_script"], "recipes": ["pill_zhuji"],
			"res": {"wood": 150, "herb": 90, "spirit_stone": 55, "iron": 35},
			"offset": Vector2i(24, 28),
		},
		{
			"name": "望江水埠", "tier": "town", "sprite": "bldg_npc_town",
			"pop": 22, "power": 640, "silver": 580.0,
			"blood_type": "human", "blood_purity": 0.20,
			"manuals": ["qingshi_qi", "qingfeng_step", "qingyun_sword_scroll"], "recipes": ["pill_huiyuan", "pill_juqi"],
			"res": {"grain": 220, "silver": 180, "wood": 120, "spirit_stone": 75},
			"offset": Vector2i(-32, 24),
		},
		{
			"name": "玄铁边城", "tier": "town", "sprite": "bldg_npc_town",
			"pop": 24, "power": 780, "silver": 620.0,
			"blood_type": "yao", "blood_purity": 0.55,
			"manuals": ["hundred_beast_body", "iron_skin", "ziwei_array_canon"], "recipes": ["pill_xisui", "pill_zhuji"],
			"res": {"iron": 110, "coal": 95, "stone": 160, "spirit_stone": 90},
			"offset": Vector2i(36, 4),
		},
	]
	var used_occ: Dictionary = GameData.PlacementValidator.collect_structure_occupied_cells(self)
	for i in range(mini(count, presets.size())):
		var pr: Dictionary = presets[i]
		var uid := _next_uid
		_next_uid += 1
		var off: Vector2i = pr.offset
		var raw_pos := Vector2i(
			clampi(valley_center.x + off.x + rng.randi_range(-3, 3), 12, map_size - 14),
			clampi(valley_center.y + off.y + rng.randi_range(-3, 3), 12, map_size - 14)
		)
		var anchor := GameData.PlacementValidator.find_clear_settlement_anchor(meadow, raw_pos, map_size, 14, used_occ, 2)
		if anchor.distance_to(Vector2(valley_center)) <= float(FogOfWarScript.INITIAL_VALLEY_RADIUS + 3):
			anchor = raw_pos
		for fp in GameData.PlacementValidator.get_npc_settlement_footprint(anchor):
			used_occ[fp] = true
		var gx := anchor.x
		var gy := anchor.y
		var tier_s := String(pr.tier)
		var has_blood := rng.randf() < 0.55
		var bt_pool := ["dragon", "yao", "demon", "ghost", "human"]
		var chosen_bt := String(bt_pool[rng.randi_range(0, bt_pool.size() - 1)]) if has_blood else "human"
		var chosen_bp := snappedf(rng.randf_range(0.15, 0.65), 0.05) if has_blood else 0.0
		var init_bldgs: Array[Dictionary] = [
			{"id": "hut", "offset": Vector2i(-3, 1)},
			{"id": "brick_house", "offset": Vector2i(-4, -1)},
			{"id": "farm", "offset": Vector2i(3, 1)},
			{"id": "lumber", "offset": Vector2i(0, -3)},
			{"id": "village_granary", "offset": Vector2i(2, -3)},
			{"id": "smithy", "offset": Vector2i(-2, -3)},
			{"id": "village_watchtower", "offset": Vector2i(-3, 4)},
			{"id": "village_wall", "offset": Vector2i(0, 4)},
			{"id": "town_archway", "offset": Vector2i(3, 4)},
		]
		if tier_s != "village":
			init_bldgs.append({"id": "market", "offset": Vector2i(-4, -3)})
			init_bldgs.append({"id": "town_inn", "offset": Vector2i(5, -1)})
			init_bldgs.append({"id": "city_bell_tower", "offset": Vector2i(4, -3)})
			init_bldgs.append({"id": "city_wall", "offset": Vector2i(4, 2)})
			init_bldgs.append({"id": "river_pavilion", "offset": Vector2i(-5, 2)})
		var init_manuals: Array[String] = []
		var low_pool: Array[String] = ["qingshi_qi", "bull_bone", "houtu_qi", "wood_elixir", "iron_skin"]
		var mid_pool: Array[String] = ["hundred_beast_body", "soul_banner", "flame_palm", "qingfeng_step"]
		var m_roll := rng.randf()
		if tier_s == "village":
			if m_roll >= 0.55:
				init_manuals.append(low_pool[rng.randi_range(0, low_pool.size() - 1)])
		else:
			if m_roll >= 0.30:
				init_manuals.append(low_pool[rng.randi_range(0, low_pool.size() - 1)])
			if m_roll >= 0.80:
				var m2 := mid_pool[rng.randi_range(0, mid_pool.size() - 1)]
				if not init_manuals.has(m2):
					init_manuals.append(m2)
		npc_settlements.append({
			"uid": uid,
			"name": String(pr.name),
			"grid_pos": Vector2i(gx, gy),
			"tier": tier_s,
			"sprite": String(pr.sprite),
			"population": int(pr.pop),
			"power": int(pr.power),
			"silver": float(pr.silver),
			"has_special_bloodline": has_blood,
			"bloodline_type": chosen_bt,
			"bloodline_purity": chosen_bp,
			"favor": rng.randi_range(5, 20),
			"stance": "neutral",
			"contact_stage": "undiscovered",
			"envoy_dispatched": false,
			"envoy_resident_uid": -1,
			"envoy_name": "",
			"envoy_dist_tiles": 0,
			"affiliated_sect_name": "",
			"trade_active": false,
			"trade_goods": ["grain", "wood", "iron", "herb"],
			"sale_manuals": init_manuals,
			"sale_recipes": (pr.recipes as Array).duplicate(),
			"sale_resources": (pr.res as Dictionary).duplicate(true),
			"buildings": init_bldgs,
			"ai_resources": {"grain": 90.0, "wood": 70.0, "stone": 50.0, "silver": float(pr.silver)},
			"ai_goal": "开荒囤粮" if tier_s == "village" else "扩建民居",
			"cultivator_count": 0 if tier_s == "village" else 2,
		})
	for ni in range(npc_settlements.size()):
		_refresh_neighbor_market(ni)

func _tick_npc_settlements_month() -> void:
	if npc_settlements.is_empty():
		return
	LivingWorldAI.tick_month(self)

func _apply_async_npc_tick_result() -> void:
	_npc_tick_mutex.lock()
	_npc_tick_result = {}
	_npc_tick_mutex.unlock()

func _check_fog_discoveries(newly_explored: Array[Vector2i]) -> void:
	if newly_explored.is_empty():
		return
	var settlements_dirty := false
	for ni in range(npc_settlements.size()):
		var n: Dictionary = npc_settlements[ni]
		if String(n.get("contact_stage", "undiscovered")) != "undiscovered":
			continue
		var ngp: Vector2i = n.get("grid_pos", Vector2i.ZERO)
		var found := false
		for fp in GameData.PlacementValidator.get_npc_settlement_footprint(ngp):
			if is_cell_explored(fp):
				found = true
				break
		if found:
			n["contact_stage"] = "discovered"
			npc_settlements[ni] = n
			settlements_dirty = true
			neighbor_discovered.emit(n)
			AudioManager.play_sfx("pill_chime")
			log_message.emit("【探索发现】门人在迷雾中发现了邻邦聚落【%s】[%d,%d]！请前往外交面板派遣使者建交以探明其血脉底细。" % [String(n.get("name", "邻村")), ngp.x, ngp.y], "gold")
	if settlements_dirty:
		npc_settlements_changed.emit(npc_settlements)

	var caves_dirty := false
	for ci in range(active_caves.size()):
		var c: Dictionary = active_caves[ci]
		if bool(c.get("discovered", false)):
			continue
		var cgp: Vector2i = c.get("grid_pos", Vector2i.ZERO)
		if is_cell_explored(cgp):
			c["discovered"] = true
			active_caves[ci] = c
			caves_dirty = true
			AudioManager.play_sfx("pill_chime")
			log_message.emit("【秘境初现】门人探查迷雾，发现野外洞府【%s】[%d,%d]！" % [String(c.get("name", "仙家洞府")), cgp.x, cgp.y], "jade")
	if caves_dirty:
		caves_changed.emit(active_caves)

func dispatch_neighbor_envoy(n_uid: int) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	var stage := String(n.get("contact_stage", "undiscovered"))
	if stage == "undiscovered":
		return {"ok": false, "message": "迷雾未散，请先派门人探索发现该聚落所在"}
	if stage == "established":
		return {"ok": false, "message": "已与该邻邦正式建交"}
	if bool(n.get("envoy_dispatched", false)):
		return {"ok": false, "message": "使者已在前往建交途中"}

	var chosen: Dictionary = {}
	for r in residents:
		if int(r.get("away_months", 0)) > 0 or bool(r.get("away_on_region", false)):
			continue
		if String(r.get("realm", "mortal")) != "mortal" and String(r.get("cultivator_order", "idle")) == "idle":
			chosen = r
			break
	if chosen.is_empty():
		for r in residents:
			if int(r.get("away_months", 0)) > 0 or bool(r.get("away_on_region", false)):
				continue
			if chosen.is_empty() or String(r.get("job", "farmer")) == "idle":
				chosen = r
				if String(r.get("job", "farmer")) == "idle":
					break
	if chosen.is_empty():
		return {"ok": false, "message": "暂无空闲门人可充当使者"}

	var ruid := int(chosen.get("uid", -1))
	var ename := String(chosen.get("name", "门人"))
	var dist_tiles := maxi(1, int(round(Vector2(valley_center).distance_to(Vector2(n.get("grid_pos", valley_center))))))
	n["envoy_dispatched"] = true
	n["envoy_resident_uid"] = ruid
	n["envoy_name"] = ename
	n["envoy_dist_tiles"] = dist_tiles
	npc_settlements[idx] = n
	neighbor_envoy_requested.emit(n_uid, ruid)
	npc_settlements_changed.emit(npc_settlements)
	AudioManager.play_sfx("ui_click")
	var msg := "【遣使建交】已派遣【%s】携拜帖前往【%s】正式建交！" % [ename, String(n.get("name", "邻村"))]
	log_message.emit(msg, "jade")
	return {"ok": true, "resident_uid": ruid, "message": msg}

func update_neighbor_envoy_distance(n_uid: int, dist_tiles: int) -> void:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return
	var n: Dictionary = npc_settlements[idx]
	n["envoy_dist_tiles"] = maxi(0, dist_tiles)
	npc_settlements[idx] = n

func complete_neighbor_first_contact(n_uid: int, _resident_uid: int = -1) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) == "established":
		return {"ok": true, "already": true, "message": "已正式建交"}
	n["contact_stage"] = "established"
	n["envoy_dispatched"] = false
	n["envoy_resident_uid"] = -1
	n["envoy_dist_tiles"] = 0
	npc_settlements[idx] = n
	reveal_fog_around(n.get("grid_pos", valley_center), 10, true)

	var n_bs := BloodlineData.get_bloodline_stats(n)
	var has_sp_blood := bool(n.get("has_special_bloodline", float(n.get("bloodline_purity", 0.0)) > 0.05 or String(n.get("bloodline_type", "human")) != "human"))
	var blood_txt := String(n_bs.badge_text) if has_sp_blood else "凡俗常脉"
	neighbor_contact_established.emit(n)
	npc_settlements_changed.emit(npc_settlements)
	AudioManager.play_sfx("era_gong")
	var msg := "【正式建交】使者抵达【%s】，双方互通名刺！已探明血脉传承：【%s】，现已开放外交与互市！" % [String(n.get("name", "邻村")), blood_txt]
	log_message.emit(msg, "gold")
	return {"ok": true, "bloodline": blood_txt, "message": msg}

func _find_neighbor_idx(n_uid: int) -> int:
	for i in range(npc_settlements.size()):
		if int(npc_settlements[i].get("uid", -1)) == n_uid:
			return i
	return -1

func diplomacy_gift_neighbor(n_uid: int) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	if String(n.get("stance", "")) == "annexed":
		return {"ok": false, "message": "该据点已并入本宗"}
	if not spend_resources({"silver": 25}):
		if not spend_resources({"grain": 20}):
			return {"ok": false, "message": "赠礼需银两 25 或粮食 20"}
	n["favor"] = clampi(int(n.get("favor", 0)) + 20, -100, 100)
	if int(n.favor) >= 20 and String(n.get("stance", "neutral")) in ["neutral", "hostile"]:
		n["stance"] = "friendly"
	npc_settlements[idx] = n
	npc_settlements_changed.emit(npc_settlements)
	AudioManager.play_sfx("ui_click")
	var msg := "向【%s】遣使赠礼，好感升至 %d（当前关系：%s）！" % [n.name, int(n.favor), String(n.stance)]
	log_message.emit(msg, "jade")
	return {"ok": true, "favor": int(n.favor), "stance": String(n.stance), "message": msg}

func diplomacy_trade_route(n_uid: int) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	if String(n.get("stance", "")) in ["hostile", "annexed"]:
		return {"ok": false, "message": "当前敌对或已吞并状态，无法开通商路"}
	if int(n.get("favor", 0)) < 25:
		return {"ok": false, "message": "需好感 ≥ 25 方可缔结商路（当前 %d）" % int(n.get("favor", 0))}
	if bool(n.get("trade_active", false)):
		return {"ok": false, "message": "已开通双边商路"}
	n["trade_active"] = true
	if String(n.get("stance", "neutral")) != "vassal":
		n["stance"] = "trade"
	npc_settlements[idx] = n
	npc_settlements_changed.emit(npc_settlements)
	AudioManager.play_sfx("pill_chime")
	var msg := "【互市通商】与【%s】正式开辟商道！每月双方稳步增收银两与灵石！" % n.name
	log_message.emit(msg, "gold")
	return {"ok": true, "message": msg}

func _get_neighbor_silver_reserve(n: Dictionary) -> float:
	return maxf(80.0, float(n.get("population", 10)) * 5.0)

func _refresh_neighbor_market(idx: int) -> void:
	if idx < 0 or idx >= npc_settlements.size():
		return
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("stance", "neutral")) == "annexed":
		return
	var pop := int(n.get("population", 10))
	var cult_cnt := int(n.get("cultivator_count", 0))
	var goal := String(n.get("ai_goal", "开荒囤粮"))
	var ai_res: Dictionary = n.get("ai_resources", {}).duplicate(true)
	var cur_sil := float(ai_res.get("silver", n.get("silver", 200.0)))
	var sil_reserve := _get_neighbor_silver_reserve(n)
	n["silver_reserve"] = sil_reserve
	n["silver"] = cur_sil

	var floors := {
		"grain": float(pop) * 3.0,
		"wood": 35.0,
		"stone": 30.0,
		"coal": 20.0,
		"iron": 15.0,
		"herb": 15.0,
		"spirit_stone": 15.0,
	}
	var sres: Dictionary = n.get("sale_resources", {}).duplicate(true)
	# Sync surplus above floor from ai_resources (grain/wood/stone) while preserving specialized stock above floor
	for rk in ["grain", "wood", "stone"]:
		var fl := float(floors.get(rk, 25.0))
		var stock_v := float(ai_res.get(rk, sres.get(rk, 0.0)))
		var surplus := int(floor(maxf(0.0, stock_v - fl)))
		if surplus > 0:
			sres[rk] = surplus
		else:
			sres.erase(rk)
	for rk_other in sres.keys():
		if not (rk_other in ["grain", "wood", "stone"]):
			var fl_o := float(floors.get(rk_other, 15.0))
			if int(sres[rk_other]) <= 0:
				sres.erase(rk_other)
			elif float(sres[rk_other]) <= fl_o and float(ai_res.get(rk_other, sres[rk_other])) <= fl_o:
				sres.erase(rk_other)
	n["sale_resources"] = sres

	# Dynamic demands based on NPC shortages and current expansion goal
	var demands: Dictionary = {}
	var grain_cur := float(ai_res.get("grain", 60.0))
	var grain_need := int(ceil(maxf(0.0, float(pop) * 5.0 - grain_cur)))
	if grain_need >= 8:
		demands["grain"] = {"qty": mini(grain_need, 60), "price": 1.6}
	if goal in ["扩建民居", "兴建坊市", "兴建医馆", "修筑箭楼"] or float(ai_res.get("wood", 60.0)) < 75.0:
		var w_need := int(ceil(maxf(0.0, 95.0 - float(ai_res.get("wood", 60.0)))))
		if w_need >= 5:
			demands["wood"] = {"qty": mini(w_need, 50), "price": 2.0}
	if goal in ["扩建民居", "兴建坊市", "修筑箭楼", "铸器锻兵"] or float(ai_res.get("stone", 50.0)) < 65.0:
		var s_need := int(ceil(maxf(0.0, 80.0 - float(ai_res.get("stone", 50.0)))))
		if s_need >= 5:
			demands["stone"] = {"qty": mini(s_need, 45), "price": 2.2}
	if goal == "兴建医馆" or cult_cnt > 0:
		var h_cur := float(ai_res.get("herb", 0.0))
		if h_cur < 25.0:
			demands["herb"] = {"qty": 20, "price": 4.0}
	if cult_cnt > 0 and float(ai_res.get("spirit_stone", 0.0)) < 25.0:
		demands["spirit_stone"] = {"qty": 12, "price": 13.5}
	if goal == "铸器锻兵" and float(ai_res.get("iron", 0.0)) < 25.0:
		demands["iron"] = {"qty": 20, "price": 3.8}
	n["demand_resources"] = demands

	# Mix universal high-tier manuals into neighbor markets as eras progress
	var sm_list: Array = n.get("sale_manuals", [])
	if sm_list.size() < 4:
		var univ_pool: Array[String] = ["qingyun_sword_scroll", "ziwei_array_canon", "wanshou_taming_script"]
		if current_era >= 2 or String(n.get("tier", "village")) == "city":
			univ_pool.append_array(["qingming_sword_sutra", "jiuzhuan_elixir_canon", "bagua_star_array", "xuanming_soul_sutra"])
		if current_era >= 3:
			univ_pool.append("taiji_dao_body")
		for um in univ_pool:
			if not sm_list.has(um) and not owned_manuals.has(um) and rng.randf() < 0.25:
				sm_list.append(um)
				break
		n["sale_manuals"] = sm_list

	npc_settlements[idx] = n

func diplomacy_buy_neighbor_item(n_uid: int, item_kind: String, item_id: String) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	var st := String(n.get("stance", "neutral"))
	if st in ["hostile", "annexed"] or int(n.get("favor", 0)) < 15:
		return {"ok": false, "message": "需建立友好/通商往来（好感 ≥ 15）方可购置其秘藏"}

	match item_kind:
		"manual":
			var manuals: Array = n.get("sale_manuals", [])
			if not manuals.has(item_id):
				return {"ok": false, "message": "对方未出售该功法"}
			if owned_manuals.has(item_id):
				return {"ok": false, "message": "本宗已藏有此功法"}
			var m_price: Dictionary = GameData.get_manual_price(item_id)
			if m_price.is_empty():
				m_price = {"silver": 80}
			if not spend_resources(m_price):
				var need_parts: Array[String] = []
				for pk in m_price.keys():
					need_parts.append("%s %d" % [GameData.get_res_cn(String(pk)), int(m_price[pk])])
				return {"ok": false, "message": "购买功法玉简需 %s" % " + ".join(need_parts)}
			manuals.erase(item_id)
			n["sale_manuals"] = manuals
			n["silver"] = float(n.get("silver", 0.0)) + float(m_price.get("silver", 0.0))
			if n.has("ai_resources"):
				for pk in m_price.keys():
					n["ai_resources"][pk] = float(n["ai_resources"].get(pk, 0.0)) + float(m_price[pk])
			grant_manual(item_id)
			npc_settlements[idx] = n
			npc_settlements_changed.emit(npc_settlements)
			var mname := String(GameData.MANUALS.get(item_id, {}).get("name", item_id))
			return {"ok": true, "message": "从【%s】购得功法玉简【%s】！" % [n.name, mname]}
		"recipe":
			var recipes: Array = n.get("sale_recipes", [])
			if not recipes.has(item_id):
				return {"ok": false, "message": "对方未出售该丹方"}
			if owned_pill_recipes.has(item_id):
				return {"ok": false, "message": "本宗已掌握该丹方"}
			var r_price: Dictionary = GameData.get_recipe_price(item_id)
			if r_price.is_empty():
				r_price = {"silver": 70}
			if not spend_resources(r_price):
				var need_parts_r: Array[String] = []
				for pk in r_price.keys():
					need_parts_r.append("%s %d" % [GameData.get_res_cn(String(pk)), int(r_price[pk])])
				return {"ok": false, "message": "购买丹方需 %s" % " + ".join(need_parts_r)}
			recipes.erase(item_id)
			n["sale_recipes"] = recipes
			n["silver"] = float(n.get("silver", 0.0)) + float(r_price.get("silver", 0.0))
			if n.has("ai_resources"):
				for pk in r_price.keys():
					n["ai_resources"][pk] = float(n["ai_resources"].get(pk, 0.0)) + float(r_price[pk])
			grant_pill_recipe(item_id)
			npc_settlements[idx] = n
			npc_settlements_changed.emit(npc_settlements)
			var rname := String(GameData.get_alchemy_recipe(item_id).get("name", item_id))
			return {"ok": true, "message": "从【%s】购得丹方【%s】！" % [n.name, rname]}
		"resource":
			var sres: Dictionary = n.get("sale_resources", {})
			var avail := int(sres.get(item_id, 0))
			if avail <= 0:
				return {"ok": false, "message": "【%s】仅留保底【%s】自用，暂拒出售。" % [n.name, GameData.get_res_cn(item_id)]}
			var batch := mini(avail, 20)
			var price := batch * (2 if item_id in ["iron", "herb", "spirit_stone"] else 1)
			if not spend_resources({"silver": price}):
				return {"ok": false, "message": "购货需银两 %d" % price}
			sres[item_id] = avail - batch
			if int(sres[item_id]) <= 0:
				sres.erase(item_id)
			n["sale_resources"] = sres
			n["silver"] = float(n.get("silver", 0.0)) + float(price)
			if n.has("ai_resources"):
				n["ai_resources"]["silver"] = float(n["ai_resources"].get("silver", 0.0)) + float(price)
				if n["ai_resources"].has(item_id):
					n["ai_resources"][item_id] = maxf(0.0, float(n["ai_resources"][item_id]) - float(batch))
			add_resources({item_id: batch})
			npc_settlements[idx] = n
			npc_settlements_changed.emit(npc_settlements)
			return {"ok": true, "message": "向【%s】购入 %s ×%d（耗银 %d）" % [n.name, GameData.get_res_cn(item_id), batch, price]}
		_:
			return {"ok": false, "message": "未知交易类别"}

func diplomacy_sell_to_neighbor(n_uid: int, res_key: String, qty_req: int = 10) -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	var st := String(n.get("stance", "neutral"))
	if st in ["hostile", "annexed"]:
		return {"ok": false, "message": "敌对或已吞并势力不与我方交易"}
	if int(n.get("favor", 0)) < 10 and not bool(n.get("trade_active", false)):
		return {"ok": false, "message": "需好感 ≥ 10 或开通商路方可向邻邦供货"}
	var demands: Dictionary = n.get("demand_resources", {})
	var rname := GameData.get_res_cn(res_key)
	if not demands.has(res_key):
		return {"ok": false, "message": "【%s】当前并不急需【%s】，暂拒收购。" % [n.name, rname]}
	var dinfo: Dictionary = demands[res_key]
	var want_qty := int(dinfo.get("qty", 0))
	var pressure := clampf(float(market_price_pressure.get(res_key, 1.0)), 0.35, 1.80)
	var unit_price := snappedf(float(dinfo.get("price", 1.5)) * pressure, 0.1)
	if want_qty <= 0:
		return {"ok": false, "message": "【%s】对【%s】需求已满足，暂拒收购。" % [n.name, rname]}

	var sil_reserve := _get_neighbor_silver_reserve(n)
	var ai_sil := float(n.get("silver", 0.0))
	var spendable := maxf(0.0, ai_sil - sil_reserve)
	var max_afford := int(floor(spendable / maxf(0.1, unit_price)))
	if max_afford <= 0:
		return {"ok": false, "message": "【%s】仅余保底银两（%.0f），暂拒收购以免资金枯竭！" % [n.name, sil_reserve]}

	var owned := int(floor(float(resources.get(res_key, 0.0))))
	if owned <= 0:
		return {"ok": false, "message": "我方库存暂无【%s】可售" % rname}
	var actual_qty := mini(qty_req, mini(want_qty, mini(max_afford, owned)))
	if actual_qty <= 0:
		return {"ok": false, "message": "无法成交"}
	var pay_sil := snappedf(float(actual_qty) * unit_price, 0.1)
	if not spend_resources({res_key: actual_qty}):
		return {"ok": false, "message": "扣除物资失败"}
	add_resources({"silver": pay_sil})
	_apply_market_pressure(res_key, actual_qty, true)

	n["silver"] = maxf(sil_reserve, ai_sil - pay_sil)
	var ai_res: Dictionary = n.get("ai_resources", {}).duplicate(true)
	ai_res["silver"] = float(n["silver"])
	ai_res[res_key] = float(ai_res.get(res_key, 0.0)) + float(actual_qty)
	n["ai_resources"] = ai_res
	var rem_need := want_qty - actual_qty
	if rem_need <= 0:
		demands.erase(res_key)
	else:
		dinfo["qty"] = rem_need
		demands[res_key] = dinfo
	n["demand_resources"] = demands
	n["favor"] = mini(100, int(n.get("favor", 15)) + 2)
	npc_settlements[idx] = n
	npc_settlements_changed.emit(npc_settlements)
	AudioManager.play_sfx("ui_click")
	var msg := "向【%s】售出 %s ×%d，入账银两 +%.1f（对方余银 %.0f / 保底 %.0f）" % [n.name, rname, actual_qty, pay_sil, float(n["silver"]), sil_reserve]
	log_message.emit(msg, "jade")
	return {"ok": true, "qty": actual_qty, "silver_gain": pay_sil, "message": msg}

func _absorb_neighbor_settlement(idx: int) -> Dictionary:
	var n: Dictionary = npc_settlements[idx]
	n["stance"] = "annexed"
	n["trade_active"] = false
	var sres: Dictionary = n.get("sale_resources", {}).duplicate(true)
	sres["silver"] = float(sres.get("silver", 0.0)) + float(n.get("silver", 0.0))
	add_resources(sres)
	for mid in n.get("sale_manuals", []):
		grant_manual(String(mid))
	for rid in n.get("sale_recipes", []):
		grant_pill_recipe(String(rid))
	var gained_pop := 0
	var want_pop := maxi(2, int(round(float(n.get("population", 8)) * 0.35)))
	var pop_cap_n := int(resources.get("pop_cap", 8))
	for _k in range(want_pop):
		if residents.size() >= pop_cap_n:
			break
		var new_r := GeneticsSystem.create_disciple_candidate(_next_uid, rng, "human", mini(1, current_era))
		_next_uid += 1
		new_r["realm"] = "mortal"
		new_r["job"] = "farmer"
		new_r["bloodline_type"] = String(n.get("bloodline_type", "human"))
		new_r["bloodline_purity"] = maxf(0.15, float(n.get("bloodline_purity", 0.25)) * 0.85)
		new_r["origin"] = "%s归附" % n.name
		new_r = GeneticsSystem.refresh_aptitude_labels(new_r)
		residents.append(new_r)
		gained_pop += 1
	resources["population"] = residents.size()
	add_saved_base("分坛·%s" % String(n.name), n.grid_pos)
	npc_settlements[idx] = n
	_recompute_all()
	npc_settlements_changed.emit(npc_settlements)
	residents_changed.emit(residents)
	disciples_changed.emit(disciples)
	resources_changed.emit(resources)
	return {"gained_pop": gained_pop, "resources": sres}

func diplomacy_subjugate_neighbor(n_uid: int, mode: String = "vassal") -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	if String(n.get("stance", "")) == "annexed":
		return {"ok": false, "message": "该据点已被兼并"}
	var my_pow := float(get_world_combat_power().get("total_power", 120.0))
	var req_pow := float(n.get("power", 300)) * 1.4
	if my_pow < req_pow:
		return {"ok": false, "message": "我方战力不足以威压招降（需 ≥ %.0f，当前 %.0f）" % [req_pow, my_pow]}

	if mode == "annex":
		var abs_res := _absorb_neighbor_settlement(idx)
		AudioManager.play_sfx("era_gong")
		var amsg := "【兼并合宗】%s 望风归附！并入人口 +%d 与全部库藏功法！" % [n.name, int(abs_res.gained_pop)]
		log_message.emit(amsg, "gold")
		return {"ok": true, "mode": "annex", "gained_pop": int(abs_res.gained_pop), "message": amsg}
	else:
		n["stance"] = "vassal"
		n["trade_active"] = true
		npc_settlements[idx] = n
		add_resources({"silver": 40.0, "grain": 25.0})
		npc_settlements_changed.emit(npc_settlements)
		AudioManager.play_sfx("era_gong")
		var vmsg := "【收为附庸】%s 俯首称臣，每月初进贡银粮并与我方通商！" % n.name
		log_message.emit(vmsg, "gold")
		return {"ok": true, "mode": "vassal", "message": vmsg}

func diplomacy_attack_neighbor(n_uid: int, raid_mode: String = "plunder") -> Dictionary:
	var idx := _find_neighbor_idx(n_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到该邻近村落"}
	var n: Dictionary = npc_settlements[idx]
	if String(n.get("contact_stage", "undiscovered")) != "established":
		return {"ok": false, "message": "请先探索该邻邦并派遣使者正式建交"}
	if String(n.get("stance", "")) == "annexed":
		return {"ok": false, "message": "该据点已被攻占"}
	var my_pow := float(get_world_combat_power().get("total_power", 120.0))
	var enemy_pow := float(n.get("power", 300))
	var win_ratio := my_pow / maxf(1.0, enemy_pow)
	var victory := (win_ratio >= 1.15) or (win_ratio >= 0.85 and rng.randf() < 0.65)

	if victory:
		if raid_mode == "conquer":
			var abs_res := _absorb_neighbor_settlement(idx)
			AudioManager.play_sfx("era_gong")
			var cmsg := "【破寨拔城】攻占【%s】！接管全城物资秘籍，收编人口 +%d！" % [n.name, int(abs_res.gained_pop)]
			log_message.emit(cmsg, "gold")
			return {"ok": true, "victory": true, "mode": "conquer", "message": cmsg}
		else:
			n["stance"] = "hostile"
			n["favor"] = -60
			n["trade_active"] = false
			var loot := {"silver": snappedf(float(n.get("silver", 100.0)) * 0.5, 1.0)}
			n["silver"] = float(n.get("silver", 100.0)) * 0.5
			var sres: Dictionary = n.get("sale_resources", {})
			for rk in sres.keys():
				var half := int(floor(float(sres[rk]) * 0.5))
				if half > 0:
					loot[rk] = half
					sres[rk] = int(sres[rk]) - half
			n["sale_resources"] = sres
			var manuals: Array = n.get("sale_manuals", [])
			if not manuals.is_empty():
				var m_loot := String(manuals[0])
				manuals.remove_at(0)
				n["sale_manuals"] = manuals
				grant_manual(m_loot)
			add_resources(loot)
			n["power"] = maxi(100, int(float(n.get("power", 300)) * 0.7))
			npc_settlements[idx] = n
			npc_settlements_changed.emit(npc_settlements)
			AudioManager.play_sfx("sword_slash")
			var pmsg := "【掠夺凯旋】击溃【%s】守军，缴获半数仓廪与秘藏！" % n.name
			log_message.emit(pmsg, "gold")
			return {"ok": true, "victory": true, "mode": "plunder", "loot": loot, "message": pmsg}
	else:
		n["stance"] = "hostile"
		n["favor"] = -80
		n["trade_active"] = false
		npc_settlements[idx] = n
		add_resources({"morale": -12.0})
		npc_settlements_changed.emit(npc_settlements)
		AudioManager.play_sfx("cataclysm_horn")
		var lmsg := "【攻伐失利】未能攻破【%s】防线（我方战力 %.0f vs 对方 %.0f），士气 -12！" % [n.name, my_pow, enemy_pow]
		log_message.emit(lmsg, "danger")
		return {"ok": true, "victory": false, "message": lmsg}

func _recompute_all() -> void:
	fengshui_summary = GameData.evaluate_fengshui(buildings, 2, roads)
	aura_field = AuraFieldSystem.rebuild_field(buildings, Callable(), roads)
	var bmap: Dictionary = fengshui_summary.get("building_bonuses", {})
	var links: Array = fengshui_summary.get("links", [])
	for i in range(buildings.size()):
		var b: Dictionary = buildings[i]
		b["fengshui_bonus"] = float(bmap.get(b.uid, 0.0))
		var my_links: Array[Dictionary] = []
		for l in links:
			if int(l.from_uid) == int(b.uid) or int(l.to_uid) == int(b.uid):
				my_links.append(l)
		b["active_links"] = my_links
		buildings[i] = b

	var base_aura: float = 0.0 if is_mortal_stage() else 10.0
	resources["aura"] = base_aura + float(fengshui_summary.get("total_aura", 0.0))
	var cap_total := 4
	var new_caps: Dictionary = BASE_STORAGE_CAPS.duplicate(true)
	for b in buildings:
		if not is_building_operational(b):
			continue
		var cfg := GameData.get_building(b.id)
		var lvl := int(b.get("level", 1))
		cap_total += int(cfg.get("produces", {}).get("pop_cap", 0)) * lvl
		var sc: Dictionary = cfg.get("storage_cap", {})
		var era_m := 1.0 + 0.8 * float(int(cfg.get("min_era", 0)))
		var lvl_m := _get_storage_lvl_mult(lvl)
		for sk in sc.keys():
			new_caps[sk] = float(new_caps.get(sk, 0.0)) + float(sc[sk]) * 4.5 * era_m * lvl_m
	storage_caps = new_caps
	resources["pop_cap"] = cap_total
	if not residents.is_empty():
		resources["population"] = residents.size()

	synergy_state = GameData.evaluate_deck_synergies(equipped_card_ids)
	dao_evolution = GameData.evaluate_dao_evolution(race_weights)

	var insight := _get_total_insight_bonus()
	var r_count := residents.size()
	if r_count >= 16:
		var eval_results: Array = []
		eval_results.resize(r_count)
		var eval_mutex := Mutex.new()
		var res_snap: Array = []
		for i in range(r_count):
			res_snap.append(residents[i].duplicate(true))
		var gid := WorkerThreadPool.add_group_task(func(idx: int) -> void:
			var ev := GameData.evaluate_disciple(res_snap[idx], insight)
			eval_mutex.lock()
			eval_results[idx] = ev
			eval_mutex.unlock()
		, r_count, -1, true)
		WorkerThreadPool.wait_for_group_task_completion(gid)
		for i in range(r_count):
			residents[i]["evaluation"] = eval_results[i]
	else:
		for i in range(r_count):
			residents[i]["evaluation"] = GameData.evaluate_disciple(residents[i], insight)
	_sync_disciples_projection()

	fengshui_updated.emit(fengshui_summary)
	deck_changed.emit(owned_card_ids, equipped_card_ids, synergy_state)
	dao_evolution_changed.emit(dao_evolution)

func _sync_disciples_projection() -> void:
	disciples = []
	for r in residents:
		if r.get("realm", "mortal") != "mortal":
			disciples.append(r)

func _find_resident_idx(uid: int) -> int:
	for i in range(residents.size()):
		if int(residents[i].uid) == uid:
			return i
	return -1

func _grant_card(card_id: String) -> bool:
	var is_new := not owned_card_ids.has(card_id)
	if is_new:
		owned_card_ids.append(card_id)
	if not equipped_card_ids.has(card_id) and equipped_card_ids.size() < MAX_EQUIPPED_CARDS:
		equipped_card_ids.append(card_id)
	var c := GameData.get_card(card_id)
	if not c.is_empty():
		_apply_race_weight(c.get("race", "mortal"), 6.0)
		var ut := String(c.get("unlock_tech", ""))
		if not ut.is_empty():
			grant_tech(ut)
		var gm := String(c.get("grant_manual", ""))
		if not gm.is_empty():
			grant_manual(gm)
		var gm2 := String(c.get("grant_manual_2", ""))
		if not gm2.is_empty():
			grant_manual(gm2)
		var gr := String(c.get("grant_recipe", ""))
		if not gr.is_empty():
			grant_pill_recipe(gr)
		var gb := String(c.get("grant_blueprint", ""))
		if not gb.is_empty():
			grant_artifact_blueprint(gb)
		var gb2 := String(c.get("grant_blueprint_2", ""))
		if not gb2.is_empty():
			grant_artifact_blueprint(gb2)
		if equipped_card_ids.has(card_id):
			_activate_card_special_effects(card_id)
	_recompute_all()
	return is_new

func _apply_race_weight(race: String, delta: float) -> void:
	if race_weights.has(race):
		race_weights[race] = maxf(0.0, float(race_weights[race]) + delta)

func _find_building_idx(uid: int) -> int:
	for i in range(buildings.size()):
		if int(buildings[i].uid) == uid:
			return i
	return -1

func _try_transmute_first(src_id: String, dst_id: String) -> void:
	for b in buildings:
		if b.id == src_id:
			transmute_building(int(b.uid), dst_id, true)
			return

func _get_next_cataclysm_id() -> String:
	return GameData.CATACLYSM_SEQUENCE[cataclysm_index % GameData.CATACLYSM_SEQUENCE.size()]

func is_building_operational(b: Dictionary) -> bool:
	if b.is_empty():
		return false
	return (not bool(b.get("under_construction", false))) or bool(b.get("upgrade_in_progress", false))

func _get_total_insight_bonus() -> float:
	var total := 0.0
	for b in buildings:
		if not is_building_operational(b):
			continue
		var cfg := GameData.get_building(b.id)
		total += float(cfg.get("produces", {}).get("insight_bonus", 0.0))
	return total

func _has_building(bid: String) -> bool:
	for b in buildings:
		if is_building_operational(b) and b.id == bid:
			return true
	return false

func _count_tier(tier_name: String) -> int:
	var c := 0
	for b in buildings:
		if is_building_operational(b) and b.tier == tier_name:
			c += 1
	return c

func _has_married_couple() -> bool:
	for r in residents:
		if int(r.get("spouse_id", -1)) >= 0:
			return true
	return false

# ==================== SPECIAL BUILDING ACTIONS, CARAVAN & CARD DECREES ====================

func trigger_building_action(building_uid: int, action_id: String) -> Dictionary:
	var bidx := _find_building_idx(building_uid)
	if bidx < 0:
		return {"ok": false, "message": "未找到该建筑"}
	var b: Dictionary = buildings[bidx]
	if not is_building_operational(b):
		return {"ok": false, "message": "建筑尚未完工，无法执行交互指令"}
	var bid := String(b.get("id", ""))
	var bname := String(b.get("name", bid))
	var abs_day := year * 360 + month * 30 + day
	var cd_map: Dictionary = b.get("action_cooldowns", {})
	if int(cd_map.get(action_id, 0)) > abs_day:
		var left_d := int(cd_map[action_id]) - abs_day
		return {"ok": false, "message": "【%s】该指令尚在调息冷却（剩余 %d 日）" % [bname, left_d]}

	var msg := ""
	match action_id:
		"body_temper":
			if not spend_resources({"herb": 8, "silver": 20}):
				return {"ok": false, "message": "药浴淬体需灵草 8 + 银两 20"}
			if not residents.is_empty():
				var ridx := rng.randi_range(0, residents.size() - 1)
				residents[ridx]["gengu"] = mini(99, int(residents[ridx].get("gengu", 50)) + 2)
				residents[ridx]["qi_exp"] = float(residents[ridx].get("qi_exp", 0.0)) + 25.0
				residents[ridx]["fatigue"] = maxf(0.0, float(residents[ridx].get("fatigue", 10.0)) - 15.0)
				msg = "【%s】药浴淬体完成，%s 根骨 +2、疲劳大幅缓解！" % [bname, String(residents[ridx].get("name", "门人"))]
				residents_changed.emit(residents)
		"refine_blood":
			if not spend_resources({"beast_blood": 1, "spirit_stone": 10}):
				return {"ok": false, "message": "妖血锻骨需妖兽精血 1 + 灵石 10"}
			if not residents.is_empty():
				var best_i := 0
				for i in range(residents.size()):
					if int(residents[i].get("gengu", 50)) > int(residents[best_i].get("gengu", 50)):
						best_i = i
				residents[best_i]["gengu"] = mini(99, int(residents[best_i].get("gengu", 50)) + 3)
				residents[best_i]["qi_exp"] = float(residents[best_i].get("qi_exp", 0.0)) + 45.0
				msg = "【%s】妖血锻骨大成，%s 根骨 +3、修为精进！" % [bname, String(residents[best_i].get("name", "体修"))]
				residents_changed.emit(residents)
		"ancestral_worship":
			if not spend_resources({"grain": 15, "silver": 25}):
				return {"ok": false, "message": "祭祖祈福需灵谷 15 + 银两 25"}
			add_resources({"morale": 12.0, "aura": 6.0})
			for i in range(residents.size()):
				residents[i]["mood"] = minf(100.0, float(residents[i].get("mood", 75.0)) + 10.0)
			residents_changed.emit(residents)
			msg = "【%s】祭祖大典礼成！全宗士气 +12、灵气底蕴 +6、族人心境大悦！" % bname
		"test_spirit_root":
			if not spend_resources({"silver": 15}):
				return {"ok": false, "message": "宗族测灵需银两 15"}
			var awakened := ""
			for i in range(residents.size()):
				if String(residents[i].get("root_id", "mortal_none")) == "mortal_none" and rng.randf() < 0.35:
					residents[i]["root_id"] = "hidden_wisp"
					residents[i] = GeneticsSystem.refresh_aptitude_labels(residents[i])
					awakened = String(residents[i].get("name", "族人"))
					break
			add_resources({"morale": 3.0})
			residents_changed.emit(residents)
			msg = ("测灵台显圣！【%s】测出隐性灵根！" % awakened) if not awakened.is_empty() else "测灵仪式结束，族中晚辈根基稳固（士气 +3）。"
		"gather_rumors":
			var rum := inquire_world_rumors()
			if not bool(rum.get("ok", false)):
				return rum
			msg = String(rum.get("message", "打探到修真界新传闻！"))
		"recruit_visitor":
			if not spend_resources({"silver": 30}):
				return {"ok": false, "message": "广发英雄帖需银两 30"}
			_spawn_visitor_if_eligible()
			msg = "【%s】广邀四方游侠散修，已有来客慕名登门！" % bname
		"dispatch_caravan":
			if npc_settlements.is_empty():
				return {"ok": false, "message": "周边暂无可通商的邻近聚落"}
			if not spend_resources({"silver": 40}):
				return {"ok": false, "message": "派遣商队需筹措本金银两 40"}
			var target_n := npc_settlements[rng.randi_range(0, npc_settlements.size() - 1)]
			var car_res := on_caravan_trip_completed(int(target_n.get("uid", -1)))
			msg = String(car_res.get("message", "商队满载而归！"))
		"seasonal_trade", "trade_route", "open_market":
			var ss_gain := rng.randi_range(6, 16)
			var sil_gain := rng.randi_range(35, 70)
			add_resources({"silver": sil_gain, "spirit_stone": ss_gain, "morale": 3.0})
			msg = "【%s】开市行商大吉，净赚银两 +%d、灵石 +%d！" % [bname, sil_gain, ss_gain]
		"spar_duel", "sect_tournament":
			add_resources({"morale": 6.0})
			for i in range(residents.size()):
				if String(residents[i].get("realm", "mortal")) != "mortal":
					residents[i]["qi_exp"] = float(residents[i].get("qi_exp", 0.0)) + 22.0
			residents_changed.emit(residents)
			msg = "【%s】弟子演武切磋，全宗士气 +6、修士实战修为精进！" % bname
		"teach_manual", "comprehend_dao", "impart_mastery", "breakthrough_assist":
			if not spend_resources({"spirit_stone": 12}):
				return {"ok": false, "message": "传道授业需灵石 12"}
			for i in range(residents.size()):
				if String(residents[i].get("realm", "mortal")) != "mortal":
					var m_cap := get_resident_mastery_cap(residents[i])
					residents[i]["manual_mastery"] = minf(m_cap, float(residents[i].get("manual_mastery", 0.0)) + 10.0)
			residents_changed.emit(residents)
			msg = "【%s】长老开坛传功，门下修士功法熟练度 +10%%！" % bname
		"tame_beast", "collect_blood":
			add_resources({"beast_blood": 2, "morale": 2.0})
			msg = "【%s】驯兽取血完毕，收获妖兽精血 +2！" % bname
		"comprehend_sword_intent", "refine_soul", "pacify_dao_heart":
			add_resources({"aura": 10.0, "morale": 5.0})
			for i in range(residents.size()):
				residents[i]["dao_heart"] = minf(100.0, float(residents[i].get("dao_heart", 80.0)) + 8.0)
			residents_changed.emit(residents)
			msg = "【%s】道韵共鸣，全宗道心 +8、灵气底蕴 +10！" % bname
		_:
			add_resources({"morale": 2.0})
			msg = "【%s】已完成日常巡检调度（士气 +2）。" % bname

	cd_map[action_id] = abs_day + 15
	b["action_cooldowns"] = cd_map
	buildings[bidx] = b
	_sync_disciples_projection()
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("ui_click")
	log_message.emit(msg, "jade")
	return {"ok": true, "message": msg}

func on_caravan_trip_completed(neighbor_uid: int) -> Dictionary:
	var idx := _find_neighbor_idx(neighbor_uid)
	var nname := "邻邦坊市"
	var mult := 1.0
	if idx >= 0:
		var n: Dictionary = npc_settlements[idx]
		nname = String(n.get("name", nname))
		var tier := String(n.get("tier", "village"))
		var favor := int(n.get("favor", 10))
		mult = (1.0 if tier == "village" else (1.35 if tier == "town" else 1.7)) + clampf(float(favor) * 0.005, 0.0, 0.35)
		n["favor"] = mini(100, favor + 2)
		npc_settlements[idx] = n
		npc_settlements_changed.emit(npc_settlements)
	if _has_building("sect_guild"):
		mult += 0.35
	elif _has_building("market"):
		mult += 0.15

	var sil := int(round(float(rng.randi_range(45, 85)) * mult))
	var ss := int(round(float(rng.randi_range(8, 20)) * mult))
	var scarce_pool: Array[String] = ["herb", "iron", "coal"]
	var scarce_k: String = scarce_pool[rng.randi_range(0, scarce_pool.size() - 1)]
	var scarce_v := int(round(float(rng.randi_range(6, 14)) * mult))
	var rew := {"silver": sil, "spirit_stone": ss, scarce_k: scarce_v}
	if current_era >= 3 and rng.randf() < 0.45:
		rew["spirit_jade"] = rng.randi_range(1, 2)
	add_resources(rew)
	var msg := "【商队凯旋】往返【%s】行商归来！获银两 +%d、灵石 +%d、%s +%d！" % [nname, sil, ss, GameData.get_res_cn(scarce_k), scarce_v]
	log_message.emit(msg, "gold")
	return {"ok": true, "rewards": rew, "message": msg}

const TRADE_STALL_KEYS: Array[String] = EconomyMarketSystem.TRADE_STALL_KEYS

func _build_default_trade_stall_orders() -> Dictionary:
	return EconomyMarketSystem.build_default_trade_stall_orders()

func get_trade_stall_orders() -> Dictionary:
	if trade_stall_orders.is_empty():
		trade_stall_orders = _build_default_trade_stall_orders()
	return trade_stall_orders

func set_trade_stall_order(res_key: String, enabled: bool, reserve: int) -> void:
	if not (res_key in TRADE_STALL_KEYS):
		return
	if trade_stall_orders.is_empty():
		trade_stall_orders = _build_default_trade_stall_orders()
	trade_stall_orders[res_key] = {"enabled": enabled, "reserve": maxi(0, reserve)}
	AudioManager.play_sfx("ui_click")

func get_trade_road_score(b_pos: Vector2i) -> float:
	return EconomyMarketSystem.get_trade_road_score(roads, b_pos)

func process_passing_merchant_purchase(building_uid: int) -> Dictionary:
	return EconomyMarketSystem.process_passing_merchant_purchase(self, building_uid)

func cast_card_decree(card_id: String) -> Dictionary:
	if not owned_card_ids.has(card_id):
		return {"ok": false, "message": "尚未拥有该天道卡牌"}
	var c := GameData.get_card(card_id)
	if c.is_empty() or not c.has("active_decree"):
		return {"ok": false, "message": "该卡牌无主动天道政令"}
	var cd_left := int(card_decree_cooldowns.get(card_id, 0))
	if cd_left > 0:
		return {"ok": false, "message": "政令冷却中（剩余 %d 个月）" % cd_left}
	var dec: Dictionary = c.get("active_decree", {})
	var dec_name := String(dec.get("name", "天道政令"))
	var eff_key := String(dec.get("effect_key", ""))
	var msg := "降下政令【%s】！" % dec_name

	match eff_key:
		"decree_heavenly_rain":
			for i in range(residents.size()):
				residents[i]["fatigue"] = 0.0
			add_resources({"grain": 45, "herb": 20, "morale": 8.0})
			residents_changed.emit(residents)
			msg = "【%s】灵雨润泽，全宗疲劳归零，灵谷 +45、灵草 +20！" % dec_name
		"decree_sword_wall":
			add_resources({"morale": 10.0, "talisman_guard": 3})
			msg = "【%s】剑幕护山，全宗士气 +10、护身灵符 +3！" % dec_name
		"decree_elixir_blessing":
			for i in range(residents.size()):
				residents[i]["health_state"] = "healthy"
				residents[i]["illness_name"] = ""
				residents[i]["injury_months"] = 0
			add_resources({"pill": 3})
			residents_changed.emit(residents)
			msg = "【%s】丹香普济，全宗伤病尽愈，并额外成丹回元丹 +3！" % dec_name
		"decree_aura_surge":
			add_resources({"aura": 25.0, "spirit_stone": 25})
			msg = "【%s】地脉喷涌，灵气 +25、灵石 +25！" % dec_name
		"decree_blood_frenzy":
			add_resources({"beast_blood": 3, "morale": 6.0})
			msg = "【%s】古魔战血沸腾，收获妖兽精血 +3！" % dec_name
		"decree_soul_summon":
			add_resources({"spirit_stone": 30, "talisman_thunder": 2})
			_apply_race_weight("ghost", 6.0)
			msg = "【%s】万魂归幡，灵石 +30、神雷符 +2！" % dec_name
		"decree_ten_thousand_swords":
			for i in range(residents.size()):
				if String(residents[i].get("realm", "mortal")) != "mortal":
					residents[i]["wuxing"] = mini(99, int(residents[i].get("wuxing", 50)) + 1)
					residents[i]["qi_exp"] = float(residents[i].get("qi_exp", 0.0)) + 40.0
			residents_changed.emit(residents)
			msg = "【%s】百剑巡山，全宗修士悟性 +1、修为 +40！" % dec_name
		"decree_star_shield", "decree_tribulation_seal":
			add_resources({"aura": 20.0, "morale": 12.0, "talisman_guard": 4})
			msg = "【%s】星辉护道，灵气 +20、士气 +12、护身符 +4！" % dec_name
		"decree_immortal_edict":
			add_resources({"spirit_stone": 80, "spirit_jade": 3})
			for i in range(residents.size()):
				if String(residents[i].get("realm", "mortal")) != "mortal":
					residents[i]["qi_exp"] = float(residents[i].get("qi_exp", 0.0)) + 65.0
			residents_changed.emit(residents)
			msg = "【%s】九霄剑诏降世，灵石 +80、灵玉 +3、全宗修士修为 +65！" % dec_name
		"decree_ancestral_blood":
			for i in range(residents.size()):
				if String(residents[i].get("bloodline_type", "human")) != "human":
					residents[i]["bloodline_purity"] = minf(1.0, float(residents[i].get("bloodline_purity", 0.2)) + 0.08)
			residents_changed.emit(residents)
			msg = "【%s】祖血共鸣，异血族人血脉纯度提升 8%%！" % dec_name
		"decree_vein_eruption":
			add_resources({"spirit_stone": 75, "spirit_jade": 4})
			msg = "【%s】地脉矿母涌晶，灵石 +75、灵玉 +4！" % dec_name
		"decree_guardian_patrol":
			add_resources({"morale": 18.0})
			msg = "【%s】太上巡山镇压宵小，全宗士气 +18！" % dec_name
		"decree_dragon_roar":
			add_resources({"morale": 10.0, "beast_blood": 2})
			for i in range(residents.size()):
				if String(residents[i].get("bloodline_type", "")) == "dragon":
					residents[i]["qi_exp"] = float(residents[i].get("qi_exp", 0.0)) + 75.0
			residents_changed.emit(residents)
			msg = "【%s】祖龙威压震慑四方，龙血族人修为暴涨 +75！" % dec_name
		"decree_merchant_boom":
			add_resources({"silver": 140, "spirit_stone": 30})
			msg = "【%s】万商云集聚宝生财，银两 +140、灵石 +30！" % dec_name
		"decree_tribal_feast":
			for i in range(residents.size()):
				residents[i]["fatigue"] = maxf(0.0, float(residents[i].get("fatigue", 0.0)) - 30.0)
				residents[i]["mood"] = minf(100.0, float(residents[i].get("mood", 75.0)) + 15.0)
			add_resources({"grain": 45, "silver": 55})
			residents_changed.emit(residents)
			msg = "【%s】全村篝火宴饮，全员体力心情大复并获灵谷 +45、银两 +55！" % dec_name
		"decree_war_drum":
			add_resources({"morale": 15.0, "iron": 35.0, "talisman_breach": 1})
			msg = "【%s】战鼓震天士气高昂，民心 +15、寒铁 +35、破阵穿城符 ×1！" % dec_name
		_:
			add_resources({"spirit_stone": 25, "morale": 5.0})

	card_decree_cooldowns[card_id] = int(dec.get("cooldown_months", 6))
	_sync_disciples_projection()
	disciples_changed.emit(disciples)
	AudioManager.play_sfx("era_gong")
	skill_cast.emit(eff_key, dec_name, String(c.get("name", card_id)))
	log_message.emit(msg, "gold")
	return {"ok": true, "message": msg}

# ==================== DYNAMIC RANDOM EVENTS & KARMA CHAIN ====================

func _tick_card_decrees_and_events_month() -> void:
	for cid in card_decree_cooldowns.keys():
		var left := int(card_decree_cooldowns[cid]) - 1
		if left <= 0:
			card_decree_cooldowns.erase(cid)
		else:
			card_decree_cooldowns[cid] = left

	var rem_followups: Array[Dictionary] = []
	for fu in delayed_followups:
		var ml := int(fu.get("months_left", 1)) - 1
		if ml <= 0:
			var f_title := String(fu.get("title", "宿命因果"))
			var f_text := String(fu.get("text", "昔日因果于今日悄然应验。"))
			var f_msg := "【因果回响·%s】%s" % [f_title, f_text]
			log_message.emit(f_msg, "jade")
			add_resources({"morale": 3.0, "spirit_stone": rng.randi_range(5, 15)})
		else:
			fu["months_left"] = ml
			rem_followups.append(fu)
	delayed_followups = rem_followups

	_random_event_cooldown_months -= 1
	if _random_event_cooldown_months <= 0:
		_random_event_cooldown_months = rng.randi_range(4, 9)
		_trigger_dynamic_random_event()

func _trigger_dynamic_random_event() -> void:
	var pool := GameData.get_random_events_pool()
	if pool.is_empty():
		return
	var eligible: Array[Dictionary] = []
	var fallback: Array[Dictionary] = []
	for ev in pool:
		var min_e := int(ev.get("min_era", 0))
		var max_e := int(ev.get("max_era", 4))
		if current_era < min_e or current_era > max_e:
			continue
		if bool(ev.get("req_qi", false)) and not qi_era_awakened:
			continue
		if is_mortal_stage() and String(ev.get("category", "")) == "宗门奇遇":
			continue
		var req_b := String(ev.get("req_building", ""))
		if not req_b.is_empty() and not _has_building(req_b):
			continue
		fallback.append(ev)
		if not recent_event_ids.has(String(ev.get("id", ""))):
			eligible.append(ev)
	var pick_pool := eligible if not eligible.is_empty() else fallback
	if pick_pool.is_empty():
		return

	var total_w := 0.0
	for ev in pick_pool:
		total_w += maxf(0.1, float(ev.get("weight", 1.0)))
	var roll := rng.randf() * total_w
	var chosen: Dictionary = pick_pool[0]
	var acc := 0.0
	for ev in pick_pool:
		acc += maxf(0.1, float(ev.get("weight", 1.0)))
		if roll <= acc:
			chosen = ev
			break

	var ev_id := String(chosen.get("id", ""))
	recent_event_ids.append(ev_id)
	while recent_event_ids.size() > 10:
		recent_event_ids.remove_at(0)

	var r1: Dictionary = residents[rng.randi_range(0, residents.size() - 1)] if not residents.is_empty() else {"uid": -1, "name": "值守弟子"}
	var r2: Dictionary = residents[rng.randi_range(0, residents.size() - 1)] if residents.size() > 1 else r1
	var nb_name := String(npc_settlements[rng.randi_range(0, npc_settlements.size() - 1)].get("name", "邻近村落")) if not npc_settlements.is_empty() else "周边散修坊市"

	var sub_fn := func(s: String) -> String:
		return s.replace("{resident}", String(r1.get("name", "门人"))).replace("{resident2}", String(r2.get("name", "同门"))).replace("{neighbor}", nb_name)

	var title := String(chosen.get("title", "修真界奇闻"))
	var story: String = String(sub_fn.call(String(chosen.get("desc_tpl", ""))))
	var raw_choices: Array = chosen.get("choices", [])
	var ui_choices: Array[Dictionary] = []
	var resolved_choices: Array[Dictionary] = []
	for ci in range(raw_choices.size()):
		var ch_copy := (raw_choices[ci] as Dictionary).duplicate(true)
		ch_copy["label"] = sub_fn.call(String(ch_copy.get("label", "应下此事")))
		ch_copy["karma_followup"] = sub_fn.call(String(ch_copy.get("karma_followup", "")))
		resolved_choices.append(ch_copy)
		ui_choices.append({"id": str(ci), "label": ch_copy["label"]})

	var enc := {
		"id": "rand_%s_%d" % [ev_id, year * 12 + month],
		"kind": "random_event",
		"event_id": ev_id,
		"category": String(chosen.get("category", "宗门奇遇")),
		"title": "%s · %s" % [String(chosen.get("category", "奇遇")), title],
		"story": story,
		"resident_uid": int(r1.get("uid", -1)),
		"resident2_uid": int(r2.get("uid", -1)),
		"choices": ui_choices,
		"raw_choices": resolved_choices,
	}

	if _fast_forwarding or not pending_encounter.is_empty():
		var auto_ch: Dictionary = resolved_choices[0] if not resolved_choices.is_empty() else {}
		for rc in resolved_choices:
			if can_afford(rc.get("cost", {})):
				auto_ch = rc
				break
		var res_msg := _apply_random_event_choice(enc, auto_ch)
		_note_skip_major(title, res_msg)
	else:
		pending_encounter = enc
		encounter_prompted.emit(pending_encounter)
		random_event_triggered.emit(enc)

func _apply_random_event_choice(enc: Dictionary, ch: Dictionary) -> String:
	var cost: Dictionary = ch.get("cost", {})
	if not cost.is_empty() and not spend_resources(cost):
		var fallback_msg := "【%s】资源不足以负担此项抉择，只得作罢。" % String(enc.get("title", "随机事件"))
		log_message.emit(fallback_msg, "warn")
		return fallback_msg
	var effects: Dictionary = ch.get("effects", {})
	_apply_random_event_effects(effects, int(enc.get("resident_uid", -1)), int(enc.get("resident2_uid", -1)))
	var kf := String(ch.get("karma_followup", ""))
	if not kf.is_empty():
		delayed_followups.append({
			"months_left": rng.randi_range(6, 36),
			"title": String(enc.get("title", "奇遇")),
			"text": kf,
		})
	var msg := "【%s】%s" % [String(enc.get("title", "奇遇")), kf if not kf.is_empty() else String(ch.get("label", "已处置"))]
	log_message.emit(msg, "gold")
	return msg

func _apply_random_event_effects(effects: Dictionary, r_uid: int, r2_uid: int) -> void:
	if effects.has("resources"):
		var rdict: Dictionary = effects["resources"]
		var pos_gain := {}
		for rk in rdict.keys():
			var val := float(rdict[rk])
			if val >= 0.0:
				pos_gain[rk] = val
			else:
				resources[rk] = maxf(0.0, float(resources.get(rk, 0.0)) + val)
		if not pos_gain.is_empty():
			add_resources(pos_gain)
	var direct_res := {}
	if effects.has("morale"):
		direct_res["morale"] = float(effects["morale"])
	if effects.has("aura"):
		direct_res["aura"] = float(effects["aura"])
	if not direct_res.is_empty():
		add_resources(direct_res)

	var r_dirty := false
	for uid_target in [r_uid, r2_uid]:
		if uid_target < 0:
			continue
		var idx := _find_resident_idx(uid_target)
		if idx < 0:
			continue
		if effects.has("resident_qi"):
			residents[idx]["qi_exp"] = float(residents[idx].get("qi_exp", 0.0)) + float(effects["resident_qi"])
			r_dirty = true
		if effects.has("resident_mood"):
			residents[idx]["mood"] = clampf(float(residents[idx].get("mood", 75.0)) + float(effects["resident_mood"]), 0.0, 100.0)
			r_dirty = true
		if effects.has("resident_wuxing"):
			residents[idx]["wuxing"] = clampi(int(residents[idx].get("wuxing", 50)) + int(effects["resident_wuxing"]), 1, 99)
			r_dirty = true
		if effects.has("resident_gengu"):
			residents[idx]["gengu"] = clampi(int(residents[idx].get("gengu", 50)) + int(effects["resident_gengu"]), 1, 99)
			r_dirty = true
		break
	if r_dirty:
		_sync_disciples_projection()
		_notify_roster_changed()
