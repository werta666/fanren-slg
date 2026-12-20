extends Node2D
class_name WorldMap
## Isometric meadow with a movable bamboo and mist boundary.
##   - Harvestable natural resource nodes (pines, bamboo, stone, iron, herbs, spirit veins)
##   - RTS left-click / drag box selection + right-click contextual orders
##   - Five-Element Fengshui overlay ([F] key or HUD toggle)
##   - Large-scale buildings (128x128 / 160x160) & minimap data/focus API

const WorldPathfinder := preload("res://scripts/world/world_pathfinder.gd")

signal building_selected(building_data: Dictionary)
signal building_deselected()
signal wild_site_clicked(site_id: String, site_data: Dictionary)
signal fengshui_toggled(enabled: bool)
signal build_mode_changed(building_id: String)
signal road_mode_changed(road_type: String)
signal selection_changed(units_info: Array[Dictionary])
signal minimap_updated()
signal visitor_clicked(visitor_data: Dictionary)
signal npc_settlement_clicked(n_uid: int)

const FogOfWarScript := preload("res://scripts/systems/fog_of_war_system.gd")
const WorldGeneratorScript := preload("res://scripts/world/world_generator.gd")
const WorldCameraScript := preload("res://scripts/world/world_camera.gd")
const WorldUnitScript := preload("res://scripts/world/world_unit.gd")
const CombatControllerScript := preload("res://scripts/world/combat_controller.gd")
const FloatingTextScript := preload("res://scripts/world/floating_text.gd")
const FengshuiOverlayRenderer := preload("res://scripts/world/fengshui_overlay_renderer.gd")
const BeastActorScript := preload("res://scripts/world/beast_actor.gd")
const PlacementValidatorScript := preload("res://scripts/world/placement_validator.gd")
const WallSpritesScript := preload("res://scripts/world/wall_sprites.gd")
const SunShadowSystemScript := preload("res://scripts/world/sun_shadow_system.gd")
const SeasonClimateDataScript := preload("res://scripts/data/season_climate_data.gd")

const CHUNK_SIZE := WorldGeneratorScript.CHUNK_SIZE
const MAX_CACHED_CHUNKS := 160
const MAX_CHUNK_RENDERS := 100
const CHUNK_BUILD_BUDGET := 1
const MINIMAP_RES := 96
const LOCAL_MINIMAP_SPAN := 72
const FOG_WIN_SIZE := 128
const TILE_W := 96
const TILE_H := 48

const LARGE_BUILDINGS := [
	"gentry_manor", "ancestral_hall",
	"city_wall_gate", "city_yamen", "immortal_abode", "spirit_vein_mine", "sect_main_hall",
	"alchemy_pavilion", "scripture_tower", "immortal_palace", "yao_tree", "demon_forge",
	"cave_storage_hall", "sect_qiankun_vault", "sect_treasure_pavilion",
	"city_imperial_college", "sect_spirit_spring", "sect_stargaze_tower",
	"sect_inheritance_hall", "sect_elder_peak", "sect_airship_dock",
	"cave_guard_formation", "sect_sword_terrace",
	"city_bell_tower", "river_pavilion", "sect_embassy"
]

const LARGE_SPRITES := [
	"bldg_gentry_manor", "bldg_ancestral_hall", "bldg_alchemy_pavilion", "bldg_scripture_tower",
	"bldg_immortal_palace", "bldg_yao_tree", "bldg_demon_forge", "bldg_city_wall_gate",
	"bldg_city_yamen", "bldg_immortal_abode", "bldg_spirit_vein_mine", "bldg_sect_main_hall",
	"bldg_suzerain_camp", "bldg_cave_storage_hall", "bldg_sect_qiankun_vault",
	"bldg_sect_treasure_pavilion", "bldg_city_imperial_college", "bldg_sect_spirit_spring",
	"bldg_sect_stargaze_tower", "bldg_sect_inheritance_hall", "bldg_sect_elder_peak",
	"bldg_sect_airship_dock", "bldg_cave_spirit_tower", "bldg_sect_thunder_tower",
	"bldg_npc_village", "bldg_npc_town",
	"bldg_city_bell_tower", "bldg_river_pavilion", "bldg_sect_embassy"
]

const WARM_GLOW_BUILDINGS := [
	"hut", "brick_house", "gentry_manor", "ancestral_hall", "town_inn",
	"market", "city_yamen", "city_granary", "deep_coal_mine", "iron_foundry_mine",
	"immortal_abode", "spirit_vein_mine", "sect_main_hall",
	"alchemy_pavilion", "scripture_tower", "immortal_palace", "yao_tree", "demon_forge",
	"village_teahouse", "village_shrine", "town_theater", "town_academy",
	"city_bathhouse", "city_tavern", "city_imperial_college", "city_cultivator_inn",
	"cave_dao_pavilion", "sect_spirit_spring", "sect_stargaze_tower", "sect_inheritance_hall",
	"village_bonfire", "hearth_furnace", "spirit_heat_array"
]

const ELEM_COLORS := {
	"木": Color("#6ec05f"),
	"火": Color("#e06d3b"),
	"土": Color("#d8ae58"),
	"金": Color("#f0cc7a"),
	"水": Color("#5aa6e8"),
	"阴煞": Color("#9673e8"),
}

@onready var ground_layer: Node2D = $GroundLayer
@onready var road_layer: Node2D = $RoadLayer
@onready var decal_layer: Node2D = $DecalLayer
@onready var fengshui_layer: Node2D = $FengshuiLayer
@onready var ysort_root: Node2D = $YSortRoot
@onready var ambient_motes: CPUParticles2D = $AmbientMotes
@onready var ghost_layer: Node2D = $GhostLayer
@onready var effects_layer: Node2D = $EffectsLayer
@onready var camera: WorldCameraScript = $WorldCamera
@onready var combat_controller: CombatControllerScript = $YSortRoot/CombatController
@onready var screen_overlay: Control = $ScreenOverlayLayer/ScreenOverlay

var map_size: int = 1024
var valley_center: Vector2i = Vector2i(512, 512)
var minimap_mode: String = "local"
var generator: WorldGeneratorScript = null
var fengshui_enabled: bool = false
var build_mode_id: String = ""
var build_mode_flip_h: bool = false
var road_mode_type: String = ""
var _road_painting: bool = false
var _last_painted_road_grid: Vector2i = Vector2i(-999, -999)
var _wall_dragging: bool = false
var _wall_drag_start: Vector2i = Vector2i(-999, -999)
var _wall_drag_cells: Array[Vector2i] = []
var _wall_preview_cells: Dictionary = {}
var selected_building_uid: int = -1
var hover_grid: Vector2i = Vector2i(-1, -1)
var hover_resource_uid: int = -1
var hover_building_uid: int = -1
var hover_cave_uid: int = -1
var hover_beast_uid: int = -1

var _chunk_cache: Dictionary = {}
var _chunk_tick: int = 0
var _active_chunk_coords: Array[Vector2i] = []
var _loaded_chunk_set: Dictionary = {}
var _chunk_render_nodes: Dictionary = {}
var _pending_chunk_queue: Array[Vector2i] = []
var _chunk_prop_uids: Dictionary = {}
var _res_by_uid: Dictionary = {}
var _res_by_grid: Dictionary = {}
var _cloud_noise_tex := NoiseTexture2D.new()
var _fog_cloud_tex: Texture2D = null
var _fog_layer: Node2D = null
var _fog_mat: ShaderMaterial = null
var _fog_img: Image = null
var _fog_tex: ImageTexture = null
var _fog_origin_grid: Vector2i = Vector2i(0, 0)
var _last_fog_version: int = -1
var _fog_vision_accum: float = 0.0
var _slain_beasts: Dictionary = {}
var _visible_grid_rect: Rect2i = Rect2i(0, 0, 1, 1)
var _visible_world_rect: Rect2 = Rect2()
var _last_chunk_window: Rect2i = Rect2i(-1, -1, 0, 0)
var _last_cam_draw_pos: Vector2 = Vector2(-999999.0, -999999.0)
var _last_cam_draw_zoom: float = -1.0

var _minimap_tiles_cache: PackedColorArray = PackedColorArray()
var _minimap_terrain_base: PackedColorArray = PackedColorArray()
var _minimap_cached_origin: Vector2i = Vector2i(-99999, -99999)
var _minimap_cached_span: int = -1
var _minimap_cached_fog_ver: int = -1
var _minimap_tiles_version: int = 1
var _last_vision_sig: int = -1

var _textures: Dictionary = {}
var _tex_base_offset_cache: Dictionary = {}
var _structure_occupied_cells: Dictionary = {}
var _pathfinder := WorldPathfinder.new()
var heat_overlay_enabled: bool = false
var _heat_overlay_layer: Node2D = null
var _warm_light_tex: Texture2D = null
var _world_atlas_tex: ImageTexture = null
var _grass_uvs: Array[Rect2] = []
var _tile_uvs: Dictionary = {}
var _atlas_decal_uvs: Dictionary = {}
var _chunk_render_script: GDScript = null
enum MeadowLayer { GROUND, BORDER, FOLIAGE, MINERAL }
var _meadow_materials: Array[ShaderMaterial] = []
var _footsteps := PackedVector2Array()
var _building_nodes: Dictionary = {}
var _sect_camp_nodes: Dictionary = {}
var _npc_settlement_nodes: Dictionary = {}
var _npc_satellite_nodes: Dictionary = {}
var _road_tex_cache: Dictionary = {}
var _tower_cooldowns: Dictionary = {}
var _active_bolts: Array[Dictionary] = []
var _active_raid_info: Dictionary = {}
var _active_raid_beast_uids: Array[int] = []
var _resource_prop_nodes: Dictionary = {}
var _site_nodes: Dictionary = {}
var _cave_nodes: Dictionary = {}
var _cave_grid_map: Dictionary = {}
var wild_beasts: Array[Dictionary] = []
var _beast_by_uid: Dictionary = {}
var _beast_attackers: Dictionary = {}
var _unit_nodes: Array[WorldUnitScript] = []
const MAX_UNIT_PATHS_PER_FRAME := 4
const PATH_BUDGET_USEC := 2000
const MAX_AUTO_HAULERS := 4
var _path_queue: Dictionary = {} # FIFO by unit id. A new order replaces the old destination.
var _path_frame := -1
var _path_count := 0
var _path_usec := 0
var _near_unit_rect := Rect2()
var _selected_unit_uids: Array[int] = []
var _next_unit_uid: int = 1
var _current_season: String = "春"
var _season_tween: Tween = null
var _world_rng := RandomNumberGenerator.new()

var _cn_font: SystemFont
var _anim_time: float = 0.0
var _last_link_count: int = 0
var _minimap_tick: float = 0.0

var _box_pressing: bool = false
var _box_active: bool = false
var _box_start_screen: Vector2 = Vector2.ZERO
var _box_cur_screen: Vector2 = Vector2.ZERO
var _last_unit_click_ms: int = 0
var _last_unit_click_uid: int = -1

var _fx_particles: Array[Dictionary] = []
var _fx_ripples: Array[Dictionary] = []
var _sep_accum: float = 0.0
var _star_visual_script: GDScript = null
var _ecology_camps: Array[Dictionary] = []
var _ecology_camp_nodes: Dictionary = {}
var _ecology_raid_cooldown_months: int = 4
var _raid_warning_flash: float = 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#132229"))
	_cn_font = SystemFont.new()
	_cn_font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans SC", "SimSun"])

	var cloud_noise := FastNoiseLite.new()
	cloud_noise.frequency = 0.035
	cloud_noise.fractal_octaves = 4
	_cloud_noise_tex.width = 256
	_cloud_noise_tex.height = 256
	_cloud_noise_tex.seamless = true
	_cloud_noise_tex.noise = cloud_noise

	_preload_chunk_render_assets()
	_preload_road_textures()
	_chunk_render_script = _create_chunk_render_script()
	_setup_meadow_materials()
	_setup_fog_layer()

	if ground_layer:
		ground_layer.z_index = -1000
	if road_layer:
		road_layer.z_index = -500
		road_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		road_layer.set_script(_create_road_drawer_script())
		road_layer.set("world_map", self)
	if decal_layer:
		decal_layer.visible = false
	if fengshui_layer:
		fengshui_layer.set_script(FengshuiOverlayRenderer)
		fengshui_layer.set("world_map", self)
		_heat_overlay_layer = Node2D.new()
		_heat_overlay_layer.name = "HeatOverlayLayer"
		_heat_overlay_layer.z_index = fengshui_layer.z_index + 1
		_heat_overlay_layer.visible = false
		_heat_overlay_layer.set_script(_create_heat_overlay_script())
		_heat_overlay_layer.set("world_map", self)
		add_child(_heat_overlay_layer)
	ghost_layer.set_script(_create_ghost_drawer_script())
	effects_layer.set_script(_create_effects_drawer_script())
	screen_overlay.set_script(_create_screen_overlay_script())

	ghost_layer.set("world_map", self)
	effects_layer.set("world_map", self)
	screen_overlay.set("world_map", self)
	combat_controller.bind_world(self, camera)

	_connect_gamestate()
	rebuild_world(GameState.world_seed)


func _connect_gamestate() -> void:
	GameState.building_placed.connect(_on_building_placed)
	GameState.building_updated.connect(_on_building_updated)
	if GameState.has_signal("building_removed"):
		GameState.building_removed.connect(_on_building_removed)
	if GameState.has_signal("roads_changed"):
		GameState.roads_changed.connect(_on_roads_changed)
		GameState.road_progress_changed.connect(road_layer.queue_redraw)
	GameState.fengshui_updated.connect(_on_fengshui_updated)
	GameState.disciples_changed.connect(_on_disciples_changed)
	GameState.era_changed.connect(_on_era_changed)
	if GameState.has_signal("fog_updated"):
		GameState.fog_updated.connect(_on_fog_updated)
	if GameState.has_signal("neighbor_discovered"):
		GameState.neighbor_discovered.connect(func(_s: Dictionary) -> void:
			_sync_npc_settlements()
		)
	if GameState.has_signal("neighbor_contact_established"):
		GameState.neighbor_contact_established.connect(func(s: Dictionary) -> void:
			_sync_npc_settlements()
			var gp: Vector2i = s.get("grid_pos", valley_center)
			FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(gp) + Vector2(0, -64), "正式建交【%s】" % String(s.get("name", "邻村")), Color("#f0cc7a"), 14, 1.8)
		)
	if GameState.has_signal("neighbor_envoy_requested"):
		GameState.neighbor_envoy_requested.connect(_on_neighbor_envoy_requested)
	GameState.climate_changed.connect(_on_meadow_weather)
	GameState.dao_evolution_changed.connect(_on_dao_changed)
	GameState.resources_changed.connect(_on_resources_changed)
	GameState.combat_finished.connect(_on_combat_finished)
	GameState.atmosphere_changed.connect(_on_atmosphere_changed)
	if GameState.has_signal("residents_changed"):
		GameState.residents_changed.connect(_on_residents_changed)
	if GameState.has_signal("caves_changed"):
		GameState.caves_changed.connect(_on_caves_changed)
	if GameState.has_signal("calendar_changed"):
		GameState.calendar_changed.connect(_on_calendar_changed)
	if GameState.has_signal("month_passed"):
		GameState.month_passed.connect(_on_month_passed)
	if GameState.has_signal("affiliations_changed"):
		GameState.affiliations_changed.connect(_on_affiliations_changed)
	if GameState.has_signal("suzerain_punitive_raid"):
		GameState.suzerain_punitive_raid.connect(_on_suzerain_punitive_raid)
	if GameState.has_signal("resident_order_changed"):
		GameState.resident_order_changed.connect(_on_resident_order_changed)
	if GameState.has_signal("cave_dispatch_requested"):
		GameState.cave_dispatch_requested.connect(_on_cave_dispatch_requested)
	if GameState.has_signal("cave_return_requested"):
		GameState.cave_return_requested.connect(_on_cave_return_requested)
	if GameState.has_signal("visitors_changed"):
		GameState.visitors_changed.connect(_on_visitors_changed)
	if GameState.has_signal("family_event"):
		GameState.family_event.connect(_on_family_event)
	if GameState.has_signal("auto_settings_changed"):
		GameState.auto_settings_changed.connect(_on_auto_settings_changed)
	if GameState.has_signal("beast_raid_triggered"):
		GameState.beast_raid_triggered.connect(_on_beast_raid_triggered)
	if GameState.has_signal("npc_settlements_changed"):
		GameState.npc_settlements_changed.connect(_on_npc_settlements_changed)
	if GameState.has_signal("build_blueprint_selected"):
		GameState.build_blueprint_selected.connect(_on_gamestate_blueprint_selected)
	if GameState.has_signal("fengshui_overlay_toggled"):
		GameState.fengshui_overlay_toggled.connect(_on_gamestate_fengshui_toggled)
	if GameState.has_signal("building_selected"):
		GameState.building_selected.connect(_on_gamestate_building_selected)
	if GameState.has_signal("custom_vein_spawned"):
		GameState.custom_vein_spawned.connect(_on_custom_vein_spawned)


func rebuild_world(seed_val: int, new_map_size: int = -1) -> void:
	_path_queue.clear()
	_eco_sync_pending = false
	_pathfinder = WorldPathfinder.new()
	_structure_occupied_cells.clear()
	_world_rng.seed = seed_val + 4242
	map_size = clampi(new_map_size, 64, 4096) if new_map_size > 0 else GameState.map_size
	valley_center = Vector2i(map_size / 2, map_size / 2)
	generator = GameState.meadow

	_chunk_cache.clear()
	_chunk_tick = 0
	_active_chunk_coords.clear()
	_loaded_chunk_set.clear()
	_pending_chunk_queue.clear()
	for cc in _chunk_render_nodes.keys():
		var cr: Variant = _chunk_render_nodes[cc]
		if cr is Node and is_instance_valid(cr):
			(cr as Node).queue_free()
	_chunk_render_nodes.clear()
	if ground_layer:
		for ch in ground_layer.get_children():
			ch.queue_free()

	_chunk_prop_uids.clear()
	_res_by_uid.clear()
	_res_by_grid.clear()
	_slain_beasts.clear()
	_last_chunk_window = Rect2i(-1, -1, 0, 0)
	_last_cam_draw_pos = Vector2(-999999.0, -999999.0)

	for ruid in _resource_prop_nodes.keys():
		var rn_node: Variant = _resource_prop_nodes[ruid]
		if rn_node is Node and is_instance_valid(rn_node):
			(rn_node as Node).queue_free()
	_resource_prop_nodes.clear()

	for sid in _sect_camp_nodes.keys():
		var sc: Variant = _sect_camp_nodes[sid]
		if sc is Node and is_instance_valid(sc):
			(sc as Node).queue_free()
	_sect_camp_nodes.clear()

	for nid in _npc_settlement_nodes.keys():
		var nn: Variant = _npc_settlement_nodes[nid]
		if nn is Node and is_instance_valid(nn):
			(nn as Node).queue_free()
	_npc_settlement_nodes.clear()

	for nid2 in _npc_satellite_nodes.keys():
		var arr_v: Variant = _npc_satellite_nodes[nid2]
		if arr_v is Array:
			for sn in (arr_v as Array):
				if sn is Node and is_instance_valid(sn):
					(sn as Node).queue_free()
	_npc_satellite_nodes.clear()

	for binfo in _active_bolts:
		var bsp: Variant = binfo.get("sprite", null)
		if bsp is Node and is_instance_valid(bsp):
			(bsp as Node).queue_free()
	_active_bolts.clear()
	_tower_cooldowns.clear()
	_active_raid_info.clear()
	_active_raid_beast_uids.clear()
	_ecology_camps.clear()
	for ec_id in _ecology_camp_nodes.keys():
		var ecn: Variant = _ecology_camp_nodes[ec_id]
		if ecn is Node and is_instance_valid(ecn):
			(ecn as Node).queue_free()
	_ecology_camp_nodes.clear()
	_ecology_raid_cooldown_months = 4
	_raid_warning_flash = 0.0

	_selected_unit_uids.clear()
	for u in _unit_nodes:
		if is_instance_valid(u):
			u.queue_free()
	_unit_nodes.clear()
	_next_unit_uid = 1

	for b in wild_beasts:
		var bn: Variant = b.get("node", null)
		if bn is Node and is_instance_valid(bn):
			(bn as Node).queue_free()
	wild_beasts.clear()
	_beast_by_uid.clear()
	_beast_attackers.clear()

	for cuid in _cave_nodes.keys():
		var cn: Variant = _cave_nodes[cuid]
		if cn is Node and is_instance_valid(cn):
			(cn as Node).queue_free()
	_cave_nodes.clear()
	_cave_grid_map.clear()

	_setup_meadow_bounds()
	_on_meadow_weather(GameState.current_weather, GameState.ambient_temp)
	_meadow_materials[MeadowLayer.GROUND].set_shader_parameter("foot_count", 0)
	camera.focus_on(grid_to_world(valley_center), true)
	camera.force_update_scroll()
	_update_visible_chunks(true)
	_rebuild_landmarks()
	_sync_all_buildings()
	_sync_custom_veins()
	_sync_affiliated_sect_camps()
	_sync_npc_settlements()
	_sync_eco_units()
	_sync_caravans()
	_sync_ecology_camps()
	_sync_visitors()
	_sync_caves(GameState.active_caves)
	_refresh_fog_vision_now()
	_refresh_fog_window(true)
	_update_entity_fog_visibility()
	_apply_season_atmosphere(GameState.get_season(), false)
	_rebuild_minimap_tiles_sync()
	_last_link_count = GameState.fengshui_summary.get("links", []).size()

	fengshui_layer.queue_redraw()
	ghost_layer.queue_redraw()
	if road_layer:
		road_layer.queue_redraw()
	minimap_updated.emit()
	_emit_selection_changed()


func _setup_meadow_bounds() -> void:
	var half_size := Vector2(TILE_W, TILE_H) * 0.5 * float(map_size)
	camera.set_meadow_bounds(grid_to_world(valley_center), half_size)


func grid_to_world(g: Vector2i) -> Vector2:
	return Vector2(
		float(g.x - g.y) * (float(TILE_W) * 0.5),
		float(g.x + g.y) * (float(TILE_H) * 0.5)
	)


func grid_to_world_elevated(g: Vector2i) -> Vector2:
	return grid_to_world(g)


func world_to_grid(world_pos: Vector2) -> Vector2i:
	# On flat ground the inverse is exact, including the last half tile at the edge.
	return Vector2i(world_to_grid_float(world_pos).round())


func world_to_grid_float(world_pos: Vector2) -> Vector2:
	var half_w := float(TILE_W) * 0.5
	var half_h := float(TILE_H) * 0.5
	return Vector2(
		(world_pos.x / half_w + world_pos.y / half_h) * 0.5,
		(world_pos.y / half_h - world_pos.x / half_w) * 0.5
	)


func is_in_bounds(g: Vector2i) -> bool:
	return g.x >= 0 and g.x < map_size and g.y >= 0 and g.y < map_size


func get_tile_at(g: Vector2i) -> String:
	if generator == null or not is_in_bounds(g):
		return ""
	return String(generator.sample_cell(g.x, g.y).get("tile", WorldGeneratorScript.TILE_GRASS))


func get_elevation_at(_g: Vector2i) -> int:
	return 0


func _tex_base_offset(tex: Texture2D, fallback_h: float = 128.0, ground_drop_px: float = 22.0) -> Vector2:
	if tex == null:
		return Vector2(0.0, -(fallback_h * 0.5) + ground_drop_px)
	var key: String = "%s|%d" % [tex.resource_path if not tex.resource_path.is_empty() else str(tex.get_instance_id()), int(round(ground_drop_px))]
	if _tex_base_offset_cache.has(key):
		return Vector2(0.0, float(_tex_base_offset_cache[key]))
	var h: int = tex.get_height()
	var w: int = tex.get_width()
	var off_y: float = -(float(h) * 0.5) + ground_drop_px
	var img: Image = tex.get_image()
	if img != null and not img.is_empty() and w > 0 and h > 0:
		var bottom_y: int = -1
		for y in range(h - 1, -1, -1):
			for x in range(0, w):
				if img.get_pixel(x, y).a > 0.08:
					bottom_y = y
					break
			if bottom_y >= 0:
				break
		if bottom_y >= 0:
			off_y = float(h) * 0.5 - float(bottom_y + 1) + ground_drop_px
	_tex_base_offset_cache[key] = off_y
	return Vector2(0.0, off_y)


func _building_base_offset(tex: Texture2D, fallback_h: float, is_large: bool) -> Vector2:
	var drop_px := (float(TILE_H) - 2.0) if is_large else (float(TILE_H) * 0.5 - 2.0)
	return _tex_base_offset(tex, fallback_h, drop_px)


func _rebuild_structure_occupied_cells() -> void:
	_show_wall_preview({})
	var previous := _structure_occupied_cells
	_structure_occupied_cells = PlacementValidatorScript.collect_structure_occupied_cells(GameState)
	# Only changed footprints affect navigation or hide/reveal resource props.
	for g: Vector2i in previous:
		if not _structure_occupied_cells.has(g):
			_on_occupancy_changed(g)
	for g: Vector2i in _structure_occupied_cells:
		if not previous.has(g):
			_on_occupancy_changed(g)


func _on_occupancy_changed(g: Vector2i) -> void:
	_pathfinder.invalidate_cell(g)
	if _res_by_grid.has(g):
		_update_resource_prop_visual(_res_by_grid[g])


func _get_warm_light_tex() -> Texture2D:
	if _warm_light_tex != null:
		return _warm_light_tex
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.88, 0.65, 1.0), Color(1.0, 0.72, 0.42, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.width = 64
	gt.height = 64
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	_warm_light_tex = gt
	return _warm_light_tex


func _is_building_large(bid: String) -> bool:
	if bid in LARGE_BUILDINGS:
		return true
	var cfg: Dictionary = GameData.get_building(bid)
	var sprite_key: String = String(cfg.get("sprite", ""))
	return sprite_key in LARGE_SPRITES


func get_building_footprint(bid: String, origin: Vector2i) -> Array[Vector2i]:
	if _is_building_large(bid):
		return [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
	return [origin]


func _is_wall_at(g: Vector2i) -> bool:
	if not _structure_occupied_cells.has(g):
		return false
	var b: Dictionary = GameState.get_building_at(g)
	if b.is_empty():
		return false
	var cfg: Dictionary = GameData.get_building(String(b.get("id", "")))
	# A wall segment can join a ranged defense structure at any occupied cell.
	# Large buildings are resolved by get_building_at for each of their four
	# footprint cells, so a gate or tower gets connections on every edge.
	return bool(cfg.get("is_wall", false)) or bool(cfg.get("wall_connector", false))


func get_wall_mask_at(g: Vector2i) -> int:
	return get_wall_mask_preview(g, {})


func get_wall_tex(sprite_key: String, mask: int) -> Texture2D:
	return WallSpritesScript.get_tex(sprite_key, mask)


func get_wall_sprite_offset(sprite_key: String) -> Vector2:
	return WallSpritesScript.get_sprite_offset(sprite_key)


func _sync_wall_joins(b: Dictionary, preview: Dictionary = {}) -> void:
	# Extend into the transparent margins of a tower, behind its artwork.
	# A 2x2 footprint has two lateral cells. Its other two cells already
	# meet the middle of the facade, including the arch of the gate.
	var root: Node2D = _building_nodes.get(b.uid)
	if not is_instance_valid(root):
		return
	var sprite: Sprite2D = root.get_node("Sprite")
	var large := _is_building_large(b.id)
	for dir: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
		var right := dir.x > dir.y
		var edge: Vector2i = b.grid_pos
		if large:
			edge += Vector2i.RIGHT if right else Vector2i.DOWN
		var planned := preview.has(edge + dir)
		var bid := build_mode_id if planned else String(GameState.get_building_at(edge + dir).get("id", ""))
		var cfg := GameData.get_building(bid)
		var link_name := "WallJoin_%d_%d" % [dir.x, dir.y]
		var link := sprite.get_node_or_null(link_name) as Sprite2D
		if not cfg.get("is_wall", false):
			if link:
				link.free()
			continue
		if not link:
			link = Sprite2D.new()
			link.name = link_name
			link.show_behind_parent = true
			link.centered = false
			sprite.add_child(link)
		link.texture = WallSpritesScript.get_tex(cfg.sprite, 3 if dir.x else 12)
		link.modulate.a = 0.78 if planned else 1.0
		link.position = grid_to_world_elevated(edge) - root.position - WallSpritesScript.ANCHOR
		# A small guard post only needs the outer portion of the adjoining
		# tile. Keep the opening between its supports clear.
		link.region_enabled = not large
		if not large:
			var width := WallSpritesScript.ANCHOR.x - 8.0
			var start := WallSpritesScript.CANVAS - width if right else 0.0
			link.region_rect = Rect2(start, 0, width, WallSpritesScript.CANVAS)
			link.position.x += start


func _refresh_walls_around(g: Vector2i) -> void:
	# A 2x2 gate or tower can have walls on all four sides.  The -1..2
	# neighbourhood covers the full footprint perimeter and also refreshes
	# existing wall neighbours whose masks changed when the anchor appeared or
	# was removed.
	var refreshed := {}
	for oy in range(-1, 3):
		for ox in range(-1, 3):
			var b: Dictionary = GameState.get_building_at(g + Vector2i(ox, oy))
			if b.is_empty() or refreshed.has(b.uid):
				continue
			refreshed[b.uid] = true
			var cfg: Dictionary = GameData.get_building(String(b.get("id", "")))
			if cfg.get("wall_connector", false):
				_sync_wall_joins(b)
			elif cfg.get("is_wall", false):
				_spawn_or_update_building_node(b, false)


func is_tile_walkable(g: Vector2i) -> bool:
	if not is_in_bounds(g):
		return false
	if generator == null:
		return true
	return bool(generator.sample_cell(g.x, g.y).get("walkable", true))


func is_point_blocked(g: Vector2i) -> bool:
	if not is_tile_walkable(g) or _structure_occupied_cells.has(g):
		return true
	# Off-screen resources must still block paths and construction.
	if _res_by_grid.has(g):
		return not bool(_res_by_grid[g].depleted)
	return GameState.has_resource_obstacle(g)


func get_path_blockers(cc: Vector2i) -> Array[Vector2i]:
	var blocked: Array[Vector2i] = []
	var start := cc * CHUNK_SIZE
	for y in range(start.y, mini(start.y + CHUNK_SIZE, map_size)):
		for x in range(start.x, mini(start.x + CHUNK_SIZE, map_size)):
			var gp := Vector2i(x, y)
			if is_point_blocked(gp):
				blocked.append(gp)
	return blocked


func get_site_grid(site_id: String) -> Vector2i:
	if generator and generator.site_positions.has(site_id) and is_in_bounds(generator.site_positions[site_id]):
		return generator.site_positions[site_id]
	return valley_center + Vector2i(4, 0)


func find_world_path(from_g: Vector2i, to_g: Vector2i) -> Array[Vector2]:
	return _pathfinder.find_world_path(self, from_g, to_g)


func find_adjacent_walkable(target_g: Vector2i, from_g: Vector2i) -> Vector2i:
	var area := generator.bounds
	return WorldPathfinder.find_adjacent_walkable(self, target_g.clamp(area.position, area.end - Vector2i.ONE), from_g)


func find_nearest_unexplored_frontier(from_g: Vector2i, max_radius: int = 56) -> Vector2i:
	if generator == null:
		return Vector2i(-1, -1)
	var area := generator.bounds
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for r in range(3, max_radius + 1, 2):
		for dy in range(-r, r + 1, 2):
			for dx in range(-r, r + 1, 2):
				if maxi(absi(dx), absi(dy)) < r - 1:
					continue
				var g := from_g + Vector2i(dx, dy)
				if not area.has_point(g) or GameState.is_cell_explored(g) or is_point_blocked(g):
					continue
				for d in dirs:
					var nb: Vector2i = g + d
					if area.has_point(nb) and GameState.is_cell_explored(nb) and not is_point_blocked(nb):
						return g
	return Vector2i(-1, -1)


func _has_path_budget() -> bool:
	var frame := Engine.get_process_frames()
	if _path_frame != frame:
		_path_frame = frame
		_path_count = 0
		_path_usec = 0
	return _path_count < MAX_UNIT_PATHS_PER_FRAME and _path_usec < PATH_BUDGET_USEC


func reserve_unit_path(unit: WorldUnitScript) -> bool:
	if _has_path_budget() and _path_queue.is_empty():
		return true
	_path_queue[unit.uid] = unit
	return false


func cancel_unit_path(unit: WorldUnitScript) -> void:
	_path_queue.erase(unit.uid)


func solve_unit_path(from_g: Vector2i, to_g: Vector2i, force_grid := false) -> Array[Vector2]:
	var start := Time.get_ticks_usec()
	var path := _pathfinder.find_world_path(self, from_g, to_g, force_grid)
	_path_usec += Time.get_ticks_usec() - start
	_path_count += 1
	return path


func _drain_unit_paths() -> void:
	if _path_queue.is_empty() or GameState.sim_speed <= 0:
		return
	for id in _path_queue.keys():
		if not _has_path_budget():
			break
		var unit = _path_queue.get(id)
		_path_queue.erase(id)
		if is_instance_valid(unit) and not unit.is_queued_for_deletion():
			unit.resolve_pending_path()


func unit_simulation_tier(pos: Vector2, grid: Vector2i) -> int:
	if visible and _visible_world_rect.has_point(pos):
		return 0
	if visible and _near_unit_rect.has_point(pos):
		return 1
	return 2 if _loaded_chunk_set.has(grid / CHUNK_SIZE) else 3


func can_haul(unit: WorldUnitScript) -> bool:
	# One representative per resource post, up to four in the whole valley.
	var runners := 0
	for u in _unit_nodes:
		if not is_instance_valid(u) or u == unit or not u.mobile_hauler or u.away_months > 0:
			continue
		if u.state not in [WorldUnitScript.State.MOVING_TO_NODE, WorldUnitScript.State.GATHERING, WorldUnitScript.State.CARRYING_TO_DEPOT]:
			continue
		if u.work_post_uid == unit.work_post_uid:
			return false
		runners += 1
		if runners >= MAX_AUTO_HAULERS:
			return false
	return true


func request_patrol_destination(current_g: Vector2i, rng: RandomNumberGenerator, unit_role: String = "", job_id: String = "") -> Vector2i:
	var preferred_ids: Array = [
		"training", "body_dojo", "city_wall_gate", "city_yamen", "immortal_abode",
		"sect_main_hall", "alchemy_pavilion", "smithy", "talisman_hall",
		"spirit_array", "scripture_tower", "yao_tree", "demon_forge", "soul_altar", "immortal_palace"
	]
	if unit_role == "merchant" or job_id == "merchant":
		preferred_ids = ["town_inn", "market", "gentry_manor", "brick_house", "city_granary", "hut"]
	elif unit_role == "gentry" or job_id == "gentry":
		preferred_ids = ["gentry_manor", "ancestral_hall", "city_yamen", "brick_house", "town_inn"]
	elif unit_role == "militia" or job_id == "guard":
		preferred_ids = ["city_wall_gate", "militia_camp", "brick_house", "hut", "farm"]

	var targets: Array[Vector2i] = []
	for b in GameState.buildings:
		var bid := String(b.get("id", ""))
		if bid in preferred_ids:
			targets.append(b.grid_pos)
	if not targets.is_empty() and rng.randf() < 0.72:
		var pick: Vector2i = targets[rng.randi_range(0, targets.size() - 1)]
		return find_adjacent_walkable(pick, current_g)
	var wander := current_g + Vector2i(rng.randi_range(-6, 6), rng.randi_range(-6, 6))
	wander = wander.clamp(generator.bounds.position, generator.bounds.end - Vector2i.ONE)
	if not is_point_blocked(wander):
		return wander
	return current_g


# ==================== RESOURCE NODES & DEPOTS ====================

func get_resource_node_by_uid(node_uid: int) -> Dictionary:
	if _res_by_uid.has(node_uid):
		return _res_by_uid[node_uid]
	# A camera pan can unmount the resource sprite during a harvest. Read the
	# deterministic chunk directly and leave the visible prop index untouched.
	if generator != null:
		var gp := generator.resource_grid(node_uid)
		if is_in_bounds(gp):
			var c := _ensure_chunk(gp.x / CHUNK_SIZE, gp.y / CHUNK_SIZE)
			for rn in c.get("resources", []):
				if rn.uid == node_uid:
					return rn
	return {}


func find_nearest_resource(res_type: String, from_g: Vector2i) -> Dictionary:
	var best: Dictionary = {}
	var best_dist := 999999
	for rn in _res_by_uid.values():
		if bool(rn.get("depleted", false)) or _structure_occupied_cells.has(rn.grid_pos):
			continue
		if not res_type.is_empty() and String(rn.get("res_type", "")) != res_type:
			continue
		var gp: Vector2i = rn.grid_pos
		var d := absi(gp.x - from_g.x) + absi(gp.y - from_g.y)
		if d < best_dist:
			best_dist = d
			best = rn

	if not best.is_empty() and (best_dist <= CHUNK_SIZE or _loaded_chunk_set.has(from_g / CHUNK_SIZE)):
		return best

	# Expand search across nearby chunks around from_g if not in active viewport
	if generator != null:
		var base_cx := from_g.x >> 4
		var base_cy := from_g.y >> 4
		var first := generator.bounds.position / CHUNK_SIZE
		var last := (generator.bounds.end - Vector2i.ONE) / CHUNK_SIZE
		for radius in range(maxi(last.x - first.x, last.y - first.y) + 1):
			for cy in range(maxi(first.y, base_cy - radius), mini(last.y, base_cy + radius) + 1):
				for cx in range(maxi(first.x, base_cx - radius), mini(last.x, base_cx + radius) + 1):
					if maxi(absi(cx - base_cx), absi(cy - base_cy)) != radius:
						continue
					var c := _ensure_chunk(cx, cy)
					for rn in c.get("resources", []):
						if bool(rn.get("depleted", false)) or _structure_occupied_cells.has(rn.grid_pos):
							continue
						if not res_type.is_empty() and String(rn.get("res_type", "")) != res_type:
							continue
						var gp: Vector2i = rn.grid_pos
						var d := absi(gp.x - from_g.x) + absi(gp.y - from_g.y)
						if d < best_dist:
							best_dist = d
							best = rn
			if not best.is_empty() and best_dist <= maxi(1, radius) * CHUNK_SIZE:
				return best
	return best


func find_best_depot(res_type: String, from_g: Vector2i, preferred_uid: int = -1) -> Dictionary:
	if preferred_uid > 0:
		var pref := GameState.get_building_by_uid(preferred_uid)
		if GameState.is_building_operational(pref):
			return pref
	var prof := GameState.get_best_gather_profile(res_type, from_g)
	var prof_uid := int(prof.get("depot_uid", -1))
	if prof_uid > 0:
		var b := GameState.get_building_by_uid(prof_uid)
		if GameState.is_building_operational(b):
			return b
	for b in GameState.buildings:
		if GameState.is_building_operational(b):
			return b
	return {}


func extract_from_resource_node(node_uid: int, max_take: float) -> Dictionary:
	var rn := get_resource_node_by_uid(node_uid)
	if rn.is_empty() or bool(rn.get("depleted", false)) or max_take <= 0.0:
		return {}
	var cur_amt := float(rn.get("amount", 0))
	var taken := minf(cur_amt, max_take)
	var rem := int(maxf(0.0, cur_amt - taken))
	rn["amount"] = rem
	var gp: Vector2i = rn.grid_pos
	rn["depleted"] = rem <= 0
	GameState.modified_resources[gp] = {"amount": rem, "depleted": rem <= 0}
	if node_uid == hover_resource_uid:
		screen_overlay.queue_redraw()
	if rem <= 0:
		_pathfinder.invalidate_cell(gp)
		rn["prop"] = ""
		_update_resource_prop_visual(rn)
		minimap_updated.emit()
	# Dictionaries are shared by the chunk and the two visible indices.
	return {"res_type": rn.res_type, "amount": taken, "remaining": rem}


func _find_resource_at(world_pos: Vector2, click_grid: Vector2i) -> Dictionary:
	if _res_by_grid.has(click_grid):
		var direct: Dictionary = _res_by_grid[click_grid]
		if not bool(direct.get("depleted", false)) and not _structure_occupied_cells.has(click_grid) and GameState.is_cell_explored(click_grid):
			return direct
	var best: Dictionary = {}
	var best_d := 40.0
	for rn in _res_by_uid.values():
		var rgp: Vector2i = rn.grid_pos
		if bool(rn.get("depleted", false)) or _structure_occupied_cells.has(rgp) or not GameState.is_cell_explored(rgp):
			continue
		var rp := grid_to_world_elevated(rgp) + Vector2(0.0, -18.0)
		var d := rp.distance_to(world_pos)
		if d < best_d:
			best_d = d
			best = rn
	return best


# ==================== PUBLIC HUD / MINIMAP / RTS CONTROLS ====================

func start_build_mode(building_id: String) -> void:
	if not road_mode_type.is_empty():
		cancel_road_mode()
	if build_mode_id == building_id:
		return
	build_mode_id = building_id
	build_mode_flip_h = false
	_reset_wall_drag()
	if GameState.selected_build_id != building_id:
		GameState.select_build_blueprint(building_id)
	AudioManager.play_sfx("ui_click")
	build_mode_changed.emit(build_mode_id)
	ghost_layer.queue_redraw()


func cancel_build_mode() -> void:
	if build_mode_id.is_empty():
		return
	build_mode_id = ""
	build_mode_flip_h = false
	_reset_wall_drag()
	if GameState.selected_build_id != "":
		GameState.select_build_blueprint("")
	build_mode_changed.emit("")
	ghost_layer.queue_redraw()


func start_road_mode(road_type: String) -> void:
	if not build_mode_id.is_empty():
		cancel_build_mode()
	if road_mode_type == road_type:
		return
	road_mode_type = road_type
	_road_painting = false
	_last_painted_road_grid = Vector2i(-999, -999)
	AudioManager.play_sfx("ui_click")
	road_mode_changed.emit(road_mode_type)
	ghost_layer.queue_redraw()


func cancel_road_mode() -> void:
	if road_mode_type.is_empty() and not _road_painting:
		return
	road_mode_type = ""
	_road_painting = false
	_last_painted_road_grid = Vector2i(-999, -999)
	road_mode_changed.emit("")
	ghost_layer.queue_redraw()


func is_building_mode() -> bool:
	return not build_mode_id.is_empty() or not road_mode_type.is_empty()


func toggle_fengshui() -> void:
	set_fengshui_enabled(not fengshui_enabled)


func set_fengshui_enabled(enabled: bool) -> void:
	if fengshui_enabled == enabled:
		return
	fengshui_enabled = enabled
	if GameState.fengshui_overlay_enabled != enabled:
		GameState.set_fengshui_overlay(enabled)
	AudioManager.play_sfx("ui_click")
	fengshui_layer.visible = fengshui_enabled
	fengshui_layer.queue_redraw()
	fengshui_toggled.emit(fengshui_enabled)


func toggle_heat_overlay() -> void:
	set_heat_overlay_enabled(not heat_overlay_enabled)


func set_heat_overlay_enabled(enabled: bool) -> void:
	heat_overlay_enabled = enabled
	if _heat_overlay_layer != null and is_instance_valid(_heat_overlay_layer):
		_heat_overlay_layer.visible = heat_overlay_enabled
		_heat_overlay_layer.queue_redraw()


func focus_grid(grid_pos: Vector2i) -> void:
	camera.focus_on(grid_to_world_elevated(grid_pos))


func select_building(uid: int) -> void:
	if selected_building_uid == uid and uid >= 0:
		return
	selected_building_uid = uid
	var b := GameState.get_building_by_uid(uid)
	if b.is_empty():
		selected_building_uid = -1
		if GameState.selected_building_uid != -1:
			GameState.select_building(-1)
		building_deselected.emit()
	else:
		if GameState.selected_building_uid != uid:
			GameState.select_building(uid)
		if _building_nodes.has(uid):
			_pop_node(_building_nodes[uid])
		building_selected.emit(b)
	_refresh_building_highlights()


func get_selected_units_info() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for u in _unit_nodes:
		if is_instance_valid(u) and _selected_unit_uids.has(u.uid):
			out.append(u.get_info_dict())
	return out


func get_idle_worker_count() -> int:
	var count := 0
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid >= 0 and u.unit_role == "mortal" and u.is_idle():
			count += 1
	return count


func select_idle_workers() -> void:
	var idle_uids: Array[int] = []
	var first_pos := Vector2.ZERO
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid >= 0 and u.unit_role == "mortal" and u.is_idle():
			idle_uids.append(u.uid)
			if idle_uids.size() == 1:
				first_pos = u.position
	if idle_uids.is_empty():
		GameState.log_message.emit("当前所有凡人均已派工劳作！", "jade")
		return
	_set_unit_selection(idle_uids)
	camera.focus_on(first_pos)
	AudioManager.play_sfx("order_ack")


func command_selected_units(order_type: String) -> void:
	var units := _get_selected_unit_nodes()
	if units.is_empty():
		return
	AudioManager.play_sfx("order_ack")
	match order_type:
		"stop":
			for u in units:
				u.stop_orders()
				if u.resident_uid >= 0 and u._is_cultivator and GameState.has_method("set_resident_cultivator_order"):
					GameState.set_resident_cultivator_order(u.resident_uid, "idle")
			FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -30), "原地待命", Color("#d8ae58"), 12, 1.0)
		"meditate", "seclude", "study", "brew", "craft", "sword_patrol":
			var order_names := {
				"meditate": "打坐吐纳", "seclude": "闭关冲关", "study": "参悟功法",
				"brew": "驻炉炼丹", "craft": "画符温器", "sword_patrol": "御剑巡山",
			}
			for u in units:
				u.command_cultivator_order(order_type, true)
			FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -34), "法旨·%s" % String(order_names.get(order_type, order_type)), Color("#3ea88e"), 13, 1.3)
		"farm":
			var farms := {}
			for u in units:
				var farm := GameState.find_available_farm(u.resident_uid, u.current_grid)
				if farm.is_empty():
					continue
				if u.resident_uid >= 0 and u.realm_order >= 3 and GameState.has_method("notify_cultivator_mortal_labor"):
					GameState.notify_cultivator_mortal_labor(u.resident_uid)
				u.command_work_building(int(farm.uid))
				farms[farm.uid] = farm.grid_pos
			for pos in farms.values():
				FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(pos) + Vector2(0, -34), "遵命·耕作", Color("#6ec05f"), 13, 1.2)
		"wood", "stone", "coal", "iron", "herb", "spirit_stone", "spirit_jade":
			for u in units:
				if u.resident_uid >= 0 and u.realm_order >= 3 and order_type in ["wood", "stone", "coal", "iron", "herb"] and GameState.has_method("notify_cultivator_mortal_labor"):
					GameState.notify_cultivator_mortal_labor(u.resident_uid)
				var rn := find_nearest_resource(order_type, u.current_grid)
				if rn.is_empty() and order_type == "spirit_stone":
					rn = find_nearest_resource("spirit_jade", u.current_grid)
				elif rn.is_empty() and order_type == "spirit_jade":
					rn = find_nearest_resource("spirit_stone", u.current_grid)
				if not rn.is_empty():
					u.command_gather_node(int(rn.uid))
			var txt := String({
				"wood": "遵命·伐木", "stone": "遵命·采石", "coal": "遵命·采煤",
				"iron": "遵命·采矿", "herb": "遵命·采药",
				"spirit_stone": "遵命·采灵石", "spirit_jade": "遵命·采灵玉"
			}.get(order_type, "遵命"))
			FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -32), txt, Color("#3ea88e"), 13, 1.2)
		"build":
			var has_cult := false
			for u in units:
				if u._is_cultivator and u.resident_uid >= 0:
					has_cult = true
					break
			if has_cult:
				var next_assist := not bool(units[0].auto_assist_build)
				for u in units:
					if u._is_cultivator and u.resident_uid >= 0:
						u.auto_assist_build = next_assist
						GameState.set_resident_auto_assist(u.resident_uid, next_assist)
						if next_assist:
							var near_b := find_nearest_construction_building(u.current_grid)
							if not near_b.is_empty() and u.current_grid.distance_to(Vector2(near_b.get("grid_pos", u.current_grid))) <= 28.0:
								u._snapshot_active_order()
								u.command_build_site(int(near_b.uid), false)
				var assist_msg := "已开启自动协助营建（附近28格新工地将自动前来）" if next_assist else "已关闭自动协助营建"
				FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -34), assist_msg, Color("#3ea88e") if next_assist else Color("#d8ae58"), 12, 1.3)
			else:
				var ref_g: Vector2i = units[0].current_grid
				var b_site: Dictionary = find_nearest_construction_building(ref_g)
				var r_site: Vector2i = find_nearest_incomplete_road(ref_g)
				var use_b := not b_site.is_empty()
				if use_b and r_site.x >= 0:
					var db: float = ref_g.distance_to(Vector2(b_site.get("grid_pos", ref_g)))
					var dr: float = ref_g.distance_to(Vector2(r_site))
					if dr < db:
						use_b = false
				if use_b:
					var buid := int(b_site.uid)
					for u in units:
						u.command_build_site(buid, true)
					FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(b_site.grid_pos) + Vector2(0, -40), "法旨·协助营建【%s】" % String(b_site.name), Color("#f0cc7a"), 13, 1.3)
				elif r_site.x >= 0:
					for u in units:
						u.command_build_road(r_site)
					FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(r_site) + Vector2(0, -34), "法旨·协助筑路", Color("#f0cc7a"), 13, 1.3)
				else:
					FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -34), "当前暂无待施工工地", Color("#d8ae58"), 12, 1.1)
	_emit_selection_changed()

func select_squad_units(squad_id: int) -> int:
	var sinfo := GameState.get_squad_summary(squad_id)
	var members: Array = sinfo.get("member_uids", [])
	var pick: Array[int] = []
	var first_pos := Vector2.ZERO
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid >= 0 and members.has(u.resident_uid):
			pick.append(u.uid)
			if pick.size() == 1:
				first_pos = u.position
	if not pick.is_empty():
		_set_unit_selection(pick)
		camera.focus_on(first_pos)
		AudioManager.play_sfx("order_ack")
	return pick.size()

func bind_selected_units_to_squad(squad_id: int) -> int:
	var units := _get_selected_unit_nodes()
	var cnt := 0
	for u in units:
		if u.resident_uid >= 0 and GameState.assign_resident_to_squad(u.resident_uid, squad_id):
			cnt += 1
	if cnt > 0 and not units.is_empty():
		var sinfo := GameState.get_squad_summary(squad_id)
		FloatingTextScript.spawn(ysort_root, units[0].position + Vector2(0, -34), "编入【%s】(%d人)" % [String(sinfo.get("name", "")), int(sinfo.get("count", 0))], Color("#f0cc7a"), 13, 1.3)
	return cnt

func select_onscreen_cultivators() -> int:
	var vp_rect := get_viewport_rect()
	var xform := get_global_transform_with_canvas()
	var picked: Array[int] = []
	for u in _unit_nodes:
		if not is_instance_valid(u) or not u.visible or not u._is_cultivator or u.resident_uid < 0 or u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			continue
		var sp := xform * (u.position + Vector2(0.0, -14.0))
		if vp_rect.has_point(sp):
			picked.append(u.uid)
	if not picked.is_empty():
		select_building(-1)
		_set_unit_selection(picked)
		AudioManager.play_sfx("order_ack")
	return picked.size()

func deselect_unit(unit_uid: int) -> void:
	if _selected_unit_uids.has(unit_uid):
		var next_u := _selected_unit_uids.duplicate()
		next_u.erase(unit_uid)
		_set_unit_selection(next_u)

func focus_unit_uid(unit_uid: int) -> void:
	for u in _unit_nodes:
		if is_instance_valid(u) and u.uid == unit_uid:
			camera.focus_on(u.position)
			return

func quick_dispatch_mortals(task_key: String) -> int:
	return dispatch_units_to_job(task_key, [])

func dispatch_units_to_job(task_key: String, resident_uids: Array = []) -> int:
	var has_filter := not resident_uids.is_empty()
	if not has_filter and task_key != "stop":
		GameState.auto_job_priority = task_key
	var allow_cult := has_filter and GameState.current_era >= 2
	var cnt := 0
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0 or u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			continue
		if has_filter:
			if not resident_uids.has(u.resident_uid):
				continue
			if u._is_cultivator and not allow_cult:
				continue
		elif u._is_cultivator:
			continue
		if u.health_state != "healthy" or u.away_months > 0:
			continue
		if u.state in [WorldUnitScript.State.RESTING, WorldUnitScript.State.SICK_REST]:
			continue
		if task_key == "stop":
			u.stop_orders()
			if u._is_cultivator and GameState.has_method("set_resident_cultivator_order"):
				GameState.set_resident_cultivator_order(u.resident_uid, "idle")
			cnt += 1
		elif task_key == "balanced":
			if has_filter or u.is_idle():
				u.try_auto_assign()
				cnt += 1
		elif task_key == "grain":
			var depot := GameState.find_available_farm(u.resident_uid, u.current_grid)
			if not depot.is_empty():
				u.command_work_building(int(depot.uid), true)
				cnt += 1
		else:
			var rn := find_nearest_resource(task_key, u.current_grid)
			if not rn.is_empty():
				u.command_gather_node(int(rn.uid), -1, -1 if has_filter else WorldUnitScript.AUTO_GATHER_POST)
				cnt += 1
	return cnt

func get_unit_live_activity_map() -> Dictionary:
	var out: Dictionary = {}
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0 or u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			continue
		out[u.resident_uid] = {
			"state_text": u._get_state_text(),
			"is_idle": u.is_idle(),
		}
	return out


func set_minimap_mode(mode: String) -> void:
	var next_m := "global" if mode == "global" else "local"
	if minimap_mode != next_m:
		minimap_mode = next_m
		_rebuild_minimap_tiles_sync()
		minimap_updated.emit()


func _get_minimap_window() -> Dictionary:
	var area := generator.bounds if generator != null else Rect2i(0, 0, map_size, map_size)
	if minimap_mode == "global" or area.size.x <= LOCAL_MINIMAP_SPAN:
		return {"origin": area.position, "span": area.size.x}
	var span := Vector2i.ONE * LOCAL_MINIMAP_SPAN
	var origin := (world_to_grid(camera.global_position) - span / 2).clamp(area.position, area.end - span)
	return {"origin": origin, "span": LOCAL_MINIMAP_SPAN}


func _rebuild_minimap_tiles_sync() -> void:
	var n_px: int = MINIMAP_RES * MINIMAP_RES
	if generator == null:
		_minimap_tiles_cache.resize(n_px)
		_minimap_tiles_cache.fill(Color("#11191f"))
		_minimap_tiles_version += 1
		return
	var win := _get_minimap_window()
	var origin: Vector2i = win.origin
	var span := maxi(1, int(win.span))
	var fog_ver: int = GameState.fog_of_war.version if GameState.fog_of_war != null else -1
	if origin == _minimap_cached_origin and span == _minimap_cached_span and fog_ver == _minimap_cached_fog_ver and _minimap_tiles_cache.size() == n_px:
		return
	const MINI_TERRAIN := {
		"grass": Color("#4a7c59"),
		"fertile": Color("#8b6e47"),
		"forest": Color("#2d5a43"),
		"rock": Color("#5c6873"),
		"vein": Color("#3b8a8c"),
		"water": Color("#2f6d94"),
		"blood": Color("#7a3235"),
		"ghost": Color("#4e3e6e"),
		"peak": Color("#6d828c"),
		"path": Color("#8b7355"),
	}
	if origin != _minimap_cached_origin or span != _minimap_cached_span or _minimap_terrain_base.size() != n_px:
		_minimap_terrain_base.resize(n_px)
		for py in range(MINIMAP_RES):
			var gy := clampi(origin.y + int(floor(float(py) * float(span) / float(MINIMAP_RES))), 0, map_size - 1)
			var row_off := py * MINIMAP_RES
			for px in range(MINIMAP_RES):
				var gx := clampi(origin.x + int(floor(float(px) * float(span) / float(MINIMAP_RES))), 0, map_size - 1)
				var tid := String(generator.sample_cell(gx, gy).get("tile", "grass"))
				_minimap_terrain_base[row_off + px] = MINI_TERRAIN.get(tid, Color("#4a7c59"))
	_minimap_cached_origin = origin
	_minimap_cached_span = span
	_minimap_cached_fog_ver = fog_ver

	var all_rev: bool = GameState.fog_of_war != null and GameState.fog_of_war.all_revealed
	if all_rev:
		_minimap_tiles_cache = _minimap_terrain_base.duplicate()
		_minimap_tiles_version += 1
		return

	_minimap_tiles_cache.resize(n_px)
	var fog_col := Color("#4d6963")
	for py in range(MINIMAP_RES):
		var gy := clampi(origin.y + int(floor(float(py) * float(span) / float(MINIMAP_RES))), 0, map_size - 1)
		var row_off := py * MINIMAP_RES
		for px in range(MINIMAP_RES):
			var gx := clampi(origin.x + int(floor(float(px) * float(span) / float(MINIMAP_RES))), 0, map_size - 1)
			var gp := Vector2i(gx, gy)
			if not GameState.is_cell_explored(gp):
				_minimap_tiles_cache[row_off + px] = fog_col
			else:
				var c: Color = _minimap_terrain_base[row_off + px]
				if not GameState.is_cell_visible(gp):
					c = c.darkened(0.28)
				_minimap_tiles_cache[row_off + px] = c
	_minimap_tiles_version += 1


func get_minimap_data() -> Dictionary:
	var win := _get_minimap_window()
	var origin: Vector2i = win.origin
	var span := maxi(1, int(win.span))
	var span_f := float(span)

	if _minimap_tiles_cache.size() != MINIMAP_RES * MINIMAP_RES:
		_rebuild_minimap_tiles_sync()

	var vp_rect := get_viewport_rect().size
	var inv := get_global_transform_with_canvas().affine_inverse()
	var c0 := world_to_grid_float(inv * Vector2.ZERO)
	var c1 := world_to_grid_float(inv * Vector2(vp_rect.x, 0.0))
	var c2 := world_to_grid_float(inv * vp_rect)
	var c3 := world_to_grid_float(inv * Vector2(0.0, vp_rect.y))
	var min_x := minf(minf(c0.x, c1.x), minf(c2.x, c3.x))
	var max_x := maxf(maxf(c0.x, c1.x), maxf(c2.x, c3.x))
	var min_y := minf(minf(c0.y, c1.y), minf(c2.y, c3.y))
	var max_y := maxf(maxf(c0.y, c1.y), maxf(c2.y, c3.y))
	var cam_rect := Rect2(
		Vector2((min_x + 0.5 - origin.x) / span_f, (min_y + 0.5 - origin.y) / span_f),
		Vector2((max_x - min_x) / span_f, (max_y - min_y) / span_f)
	)

	var u_list: Array[Dictionary] = []
	for u in _unit_nodes:
		if not is_instance_valid(u) or not u.visible:
			continue
		var np := (Vector2(u.current_grid - origin) + Vector2(0.5, 0.5)) / span_f
		if np.x >= -0.05 and np.x <= 1.05 and np.y >= -0.05 and np.y <= 1.05:
			u_list.append({"grid_pos": np * float(MINIMAP_RES), "norm_pos": np, "role": u.unit_role, "selected": u.is_selected})

	var b_list: Array[Dictionary] = []
	for b in GameState.buildings:
		var bp: Vector2i = b.grid_pos
		var np := (Vector2(bp - origin) + Vector2(0.5, 0.5)) / span_f
		if np.x >= -0.05 and np.x <= 1.05 and np.y >= -0.05 and np.y <= 1.05:
			b_list.append({"grid_pos": np * float(MINIMAP_RES), "norm_pos": np, "id": b.id, "race": b.race})

	var r_list: Array[Dictionary] = []
	for rn in _res_by_uid.values():
		var rp: Vector2i = rn.grid_pos
		if bool(rn.get("depleted", false)) or _structure_occupied_cells.has(rp) or not GameState.is_cell_explored(rp):
			continue
		var np := (Vector2(rp - origin) + Vector2(0.5, 0.5)) / span_f
		if np.x >= 0.0 and np.x <= 1.0 and np.y >= 0.0 and np.y <= 1.0:
			r_list.append({"grid_pos": np * float(MINIMAP_RES), "norm_pos": np, "res_type": rn.res_type})

	var s_list: Array[Dictionary] = []
	if generator:
		for sid in generator.site_positions.keys():
			var sp: Vector2i = generator.site_positions[sid]
			if not is_in_bounds(sp) or not GameState.is_cell_explored(sp):
				continue
			var np := (Vector2(sp - origin) + Vector2(0.5, 0.5)) / span_f
			if minimap_mode == "global" or (np.x >= -0.05 and np.x <= 1.05 and np.y >= -0.05 and np.y <= 1.05):
				s_list.append({"id": sid, "grid_pos": np * float(MINIMAP_RES), "norm_pos": np.clamp(Vector2.ZERO, Vector2.ONE)})
	for c in GameState.active_caves:
		var cuid: int = int(c.get("uid", 0))
		if not _cave_grid_map.has(cuid):
			continue
		var cpos: Vector2i = _cave_grid_map[cuid]
		if not GameState.is_cell_explored(cpos):
			continue
		var np := (Vector2(cpos - origin) + Vector2(0.5, 0.5)) / span_f
		if minimap_mode == "global" or (np.x >= -0.05 and np.x <= 1.05 and np.y >= -0.05 and np.y <= 1.05):
			s_list.append({"id": "cave_%d" % cuid, "grid_pos": np * float(MINIMAP_RES), "norm_pos": np.clamp(Vector2.ZERO, Vector2.ONE), "kind": "cave", "name": String(c.get("name", "仙家洞府"))})

	var has_active_raid := false
	var beast_list: Array[Dictionary] = []
	for b in wild_beasts:
		var bg: Vector2i = b.grid_pos
		if not GameState.is_cell_visible(bg):
			continue
		var is_r := bool(b.get("is_raid", false))
		if is_r:
			has_active_raid = true
		var np := (Vector2(bg - origin) + Vector2(0.5, 0.5)) / span_f
		if np.x >= 0.0 and np.x <= 1.0 and np.y >= 0.0 and np.y <= 1.0:
			beast_list.append({"grid_pos": np * float(MINIMAP_RES), "norm_pos": np, "tier": int(b.tier), "is_raid": is_r})

	var camp_list: Array[Dictionary] = []
	for camp in _ecology_camps:
		var cg: Vector2i = camp.get("grid_pos", valley_center)
		if not GameState.is_cell_explored(cg):
			continue
		var np := (Vector2(cg - origin) + Vector2(0.5, 0.5)) / span_f
		if minimap_mode == "global" or (np.x >= -0.05 and np.x <= 1.05 and np.y >= -0.05 and np.y <= 1.05):
			camp_list.append({"grid_pos": np * float(MINIMAP_RES), "norm_pos": np.clamp(Vector2.ZERO, Vector2.ONE), "kind": String(camp.get("kind", "beast_den"))})

	return {
		"size": MINIMAP_RES,
		"world_size": span,
		"minimap_mode": minimap_mode,
		"tiles": _minimap_tiles_cache,
		"tiles_version": _minimap_tiles_version,
		"buildings": b_list,
		"sites": s_list,
		"wild_beasts": beast_list,
		"ecology_camps": camp_list,
		"raid_warning": has_active_raid,
		"raid_flash": _raid_warning_flash,
		"resource_nodes": r_list,
		"units": u_list,
		"camera_norm_rect": cam_rect,
	}


func focus_world_from_minimap(norm_pos: Vector2) -> void:
	var win := _get_minimap_window()
	var origin: Vector2i = win.origin
	var span := int(win.span)
	var delta := Vector2i((norm_pos.clamp(Vector2.ZERO, Vector2.ONE) * span).floor())
	var g := origin + delta.min(Vector2i.ONE * (span - 1))
	camera.focus_on(grid_to_world(g), true)
	camera.force_update_scroll()
	_update_visible_chunks(true)
	_rebuild_minimap_tiles_sync()
	minimap_updated.emit()


# ==================== VFX HELPERS ====================

func spawn_gather_burst(world_pos: Vector2, res_type: String) -> void:
	var col := Color("#d8ae58")
	if res_type == "wood" or res_type == "herb":
		col = Color("#6ec05f")
	elif res_type == "iron":
		col = Color("#5aa6e8")
	elif res_type == "coal":
		col = Color("#4a5568")
	elif res_type in ["spirit_stone", "spirit_jade"]:
		col = Color("#48f2ba")
	for i in range(6):
		var ang := randf() * TAU
		var spd := randf_range(24.0, 56.0)
		_fx_particles.append({
			"pos": world_pos,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 24.0),
			"col": col,
			"t": 0.0,
			"dur": randf_range(0.28, 0.48),
		})


func spawn_move_ripple(world_pos: Vector2, col: Color = Color("#3ea88e")) -> void:
	_fx_ripples.append({"pos": world_pos, "col": col, "t": 0.0, "dur": 0.55})


func spawn_harvest_popup(grid_pos: Vector2i, res_type: String, amount: float) -> void:
	const NAMES := {"wood": "木", "stone": "石", "coal": "煤", "iron": "铁", "herb": "药", "grain": "粮", "spirit_stone": "灵石", "spirit_jade": "灵玉"}
	const COLS := {"wood": "#6ec05f", "stone": "#d8ae58", "coal": "#9ca3af", "iron": "#5aa6e8", "herb": "#3ea88e", "grain": "#f0cc7a", "spirit_stone": "#3ea88e", "spirit_jade": "#48f2ba"}
	var lbl := "+%.0f %s" % [amount, NAMES.get(res_type, res_type)]
	var col := Color(String(COLS.get(res_type, "#f0cc7a")))
	FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(grid_pos) + Vector2(0.0, -44.0), lbl, col, 13, 1.45)


# ==================== INPUT & PROCESS ====================

func _process(delta: float) -> void:
	_drain_unit_paths()
	if not visible:
		return
	_anim_time += delta
	_minimap_tick += delta
	if _minimap_tick >= 0.55:
		_minimap_tick = 0.0
		_rebuild_minimap_tiles_sync()
		minimap_updated.emit()

	_fog_vision_accum += delta
	if _fog_vision_accum >= 0.25:
		_fog_vision_accum = 0.0
		_refresh_fog_vision_now()

	if camera:
		if ambient_motes:
			ambient_motes.position = camera.global_position
		if camera.global_position.distance_squared_to(_last_cam_draw_pos) > 4.0 or absf(camera.zoom.x - _last_cam_draw_zoom) > 0.002:
			_last_cam_draw_pos = camera.global_position
			_last_cam_draw_zoom = camera.zoom.x
			_update_visible_chunks(false)
			_refresh_fog_window(false)
			_update_hover(get_global_mouse_position())
			if fengshui_enabled:
				fengshui_layer.queue_redraw()

	_drain_pending_chunks(CHUNK_BUILD_BUDGET)
	_step_wild_beasts(delta)
	_step_defense_towers(delta)
	_step_unit_separation(delta)
	if _raid_warning_flash > 0.0 and screen_overlay:
		screen_overlay.queue_redraw()

	if fengshui_enabled:
		fengshui_layer.queue_redraw()
	if heat_overlay_enabled and _heat_overlay_layer != null:
		_heat_overlay_layer.queue_redraw()
	if not build_mode_id.is_empty() or not road_mode_type.is_empty():
		ghost_layer.queue_redraw()

	if not _fx_particles.is_empty() or not _fx_ripples.is_empty():
		var next_p: Array[Dictionary] = []
		for p in _fx_particles:
			p["t"] = float(p.t) + delta
			if float(p.t) < float(p.dur):
				p["pos"] = p.pos + p.vel * delta
				p["vel"] = p.vel + Vector2(0.0, 120.0) * delta
				next_p.append(p)
		_fx_particles = next_p

		var next_r: Array[Dictionary] = []
		for r in _fx_ripples:
			r["t"] = float(r.t) + delta
			if float(r.t) < float(r.dur):
				next_r.append(r)
		_fx_ripples = next_r
		effects_layer.queue_redraw()


func _event_to_world_pos(event: InputEventMouse) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * event.position


func _update_hover(wpos: Vector2) -> void:
	var ng := world_to_grid(wpos)
	var prev_res := hover_resource_uid
	var prev_bldg := hover_building_uid
	var prev_cave := hover_cave_uid
	var prev_beast := hover_beast_uid
	var rnode := _find_resource_at(wpos, ng)
	hover_resource_uid = int(rnode.get("uid", -1)) if not rnode.is_empty() else -1
	var hb := GameState.get_building_at(ng)
	hover_building_uid = int(hb.get("uid", -1)) if not hb.is_empty() else -1
	var hbeast := _find_beast_at(wpos, ng)
	hover_beast_uid = int(hbeast.get("uid", -1)) if not hbeast.is_empty() else -1
	var hcave := _find_cave_at(wpos, ng)
	hover_cave_uid = int(hcave.get("uid", -1)) if not hcave.is_empty() else -1

	if ng != hover_grid or prev_res != hover_resource_uid or prev_bldg != hover_building_uid or prev_cave != hover_cave_uid or prev_beast != hover_beast_uid:
		hover_grid = ng
		if prev_bldg != hover_building_uid:
			_refresh_building_highlights()
		ghost_layer.queue_redraw()
		screen_overlay.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var focus_owner := get_viewport().gui_get_focus_owner()
		if focus_owner is LineEdit or focus_owner is TextEdit:
			return
		var key := (event as InputEventKey).keycode
		if key == KEY_F:
			toggle_fengshui()
			get_viewport().set_input_as_handled()
		elif key == KEY_T:
			toggle_heat_overlay()
			get_viewport().set_input_as_handled()
		elif key == KEY_R and not build_mode_id.is_empty():
			build_mode_flip_h = not build_mode_flip_h
			AudioManager.play_sfx("ui_click")
			ghost_layer.queue_redraw()
			get_viewport().set_input_as_handled()
		elif key == KEY_ESCAPE:
			if not build_mode_id.is_empty():
				cancel_build_mode()
				get_viewport().set_input_as_handled()
			elif not road_mode_type.is_empty():
				cancel_road_mode()
				get_viewport().set_input_as_handled()
			else:
				_set_unit_selection([])
				select_building(-1)

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _box_pressing:
			_box_cur_screen = mm.position
			if _box_start_screen.distance_to(_box_cur_screen) > 8.0:
				_box_active = true
			screen_overlay.queue_redraw()

		var wpos := _event_to_world_pos(mm)
		var ng := world_to_grid(wpos)
		if _road_painting and not road_mode_type.is_empty() and ng != _last_painted_road_grid:
			_attempt_place_road_at(ng, true)
		if _wall_dragging and not build_mode_id.is_empty() and ng != hover_grid:
			_update_wall_drag(ng)
		_update_hover(wpos)

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			if camera.was_right_drag_consumed():
				return
			if not build_mode_id.is_empty():
				cancel_build_mode()
				get_viewport().set_input_as_handled()
				return
			if not road_mode_type.is_empty():
				cancel_road_mode()
				get_viewport().set_input_as_handled()
				return
			var right_world := _event_to_world_pos(mb)
			var right_grid := world_to_grid(right_world)
			if _handle_right_click_order(right_world, right_grid):
				get_viewport().set_input_as_handled()

		elif mb.button_index == MOUSE_BUTTON_LEFT:
			var click_world := _event_to_world_pos(mb)
			var click_grid := world_to_grid(click_world)
			hover_grid = click_grid

			if not build_mode_id.is_empty():
				if _is_wall_build_mode():
					if mb.pressed:
						_wall_dragging = true
						_wall_drag_start = click_grid
						_wall_drag_cells = [click_grid]
						ghost_layer.queue_redraw()
					else:
						_commit_wall_line()
					get_viewport().set_input_as_handled()
					return
				if mb.pressed:
					_attempt_place_at(click_grid)
					get_viewport().set_input_as_handled()
				return

			if not road_mode_type.is_empty():
				if mb.pressed:
					_road_painting = true
					_last_painted_road_grid = Vector2i(-999, -999)
					_attempt_place_road_at(click_grid, false)
				else:
					_road_painting = false
					_last_painted_road_grid = Vector2i(-999, -999)
				get_viewport().set_input_as_handled()
				return

			if mb.pressed:
				_box_pressing = true
				_box_active = false
				_box_start_screen = mb.position
				_box_cur_screen = mb.position
			else:
				if not _box_pressing:
					return
				_box_pressing = false
				if _box_active:
					_box_active = false
					screen_overlay.queue_redraw()
					_finish_box_select(mb.shift_pressed)
					get_viewport().set_input_as_handled()
				else:
					screen_overlay.queue_redraw()
					_handle_left_short_click(click_world, click_grid, mb.shift_pressed)
					get_viewport().set_input_as_handled()


func _finish_box_select(additive: bool) -> void:
	var box := Rect2(_box_start_screen, _box_cur_screen - _box_start_screen).abs()
	var xform := get_global_transform_with_canvas()
	var picked: Array[int] = []
	if additive:
		for uid in _selected_unit_uids:
			picked.append(uid)
	for u in _unit_nodes:
		if not is_instance_valid(u) or not u.visible or u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			continue
		var sp := xform * (u.position + Vector2(0.0, -14.0))
		if box.has_point(sp):
			if not picked.has(u.uid):
				picked.append(u.uid)
	if not picked.is_empty():
		AudioManager.play_sfx("ui_click")
		select_building(-1)
	_set_unit_selection(picked)


func _handle_left_short_click(click_world: Vector2, click_grid: Vector2i, shift: bool) -> void:
	if combat_controller.try_click_world_point(click_world):
		return

	# Check player unit or visitor/AI NPC click
	var hit_unit: WorldUnitScript = null
	var best_d := 26.0
	for u in _unit_nodes:
		if not is_instance_valid(u) or not u.visible:
			continue
		var d := click_world.distance_to(u.position + Vector2(0.0, -14.0))
		if d < best_d:
			best_d = d
			hit_unit = u

	if hit_unit != null:
		AudioManager.play_sfx("ui_click")
		if hit_unit.visitor_uid >= 0:
			select_building(-1)
			_set_unit_selection([])
			visitor_clicked.emit(hit_unit.visitor_data.duplicate(true))
			_spawn_unit_popup(hit_unit.position + Vector2(0.0, -44.0), "拜访【%s】" % hit_unit.unit_name, Color("#f0cc7a"))
			return
		if hit_unit.ai_settlement_uid >= 0:
			select_building(-1)
			_set_unit_selection([])
			npc_settlement_clicked.emit(hit_unit.ai_settlement_uid)
			return
		select_building(-1)
		var now_ms := Time.get_ticks_msec()
		var is_double := (not shift) and hit_unit._is_cultivator and hit_unit.resident_uid >= 0 and (_last_unit_click_uid == hit_unit.uid) and (now_ms - _last_unit_click_ms <= 380)
		_last_unit_click_uid = hit_unit.uid
		_last_unit_click_ms = now_ms
		if is_double:
			select_onscreen_cultivators()
			return
		if shift:
			var next_uids := _selected_unit_uids.duplicate()
			if next_uids.has(hit_unit.uid):
				next_uids.erase(hit_unit.uid)
			else:
				next_uids.append(hit_unit.uid)
			_set_unit_selection(next_uids)
		else:
			_set_unit_selection([hit_unit.uid])
		return

	# Check placed building
	var b := GameState.get_building_at(click_grid)
	if not b.is_empty():
		AudioManager.play_sfx("ui_click")
		if not shift:
			_set_unit_selection([])
		select_building(int(b.uid))
		return

	# Check AI neighbor settlement click -> open diplomacy panel
	for nuid_v in _npc_settlement_nodes.keys():
		var nnode_v: Variant = _npc_settlement_nodes[nuid_v]
		if not (nnode_v is Node2D) or not is_instance_valid(nnode_v) or not (nnode_v as Node2D).visible:
			continue
		var nnode: Node2D = nnode_v
		var ngrid: Vector2i = nnode.get_meta("grid_pos", Vector2i(-999, -999))
		if click_world.distance_to(nnode.position + Vector2(0.0, -34.0)) <= 64.0 or (absi(click_grid.x - ngrid.x) + absi(click_grid.y - ngrid.y) <= 2):
			AudioManager.play_sfx("ui_click")
			select_building(-1)
			_set_unit_selection([])
			npc_settlement_clicked.emit(int(nuid_v))
			var sname := String(nnode.get_meta("settlement_name", "邻村"))
			_spawn_unit_popup(nnode.position + Vector2(0.0, -68.0), "交涉【%s】" % sname, Color("#f0cc7a"))
			return

	# Check dynamic wild cave click -> dispatch real travel to cave!
	var cave := _find_cave_at(click_world, click_grid)
	if not cave.is_empty():
		AudioManager.play_sfx("ui_click")
		var cuid := int(cave.uid)
		var cgrid: Vector2i = _cave_grid_map.get(cuid, click_grid)
		var explorer := _pick_cave_explorer(cgrid)
		if explorer != null:
			var dist_m := int(round(explorer.current_grid.distance_to(Vector2(cgrid)) * 10.0))
			GameState.active_cave_dispatches[cuid] = {
				"explorer_uid": explorer.resident_uid,
				"explorer_name": explorer.unit_name,
				"status": "traveling",
				"dist_m": dist_m,
			}
			explorer.command_explore_cave(cuid, cgrid)
			spawn_move_ripple(grid_to_world_elevated(cgrid), Color("#3ea88e"))
			FloatingTextScript.spawn(ysort_root, explorer.position + Vector2(0, -34), "%s 已出发（距%d米）" % [explorer.unit_name, dist_m], Color("#3ea88e"), 13, 1.4)
			GameState.log_message.emit("【洞府启程】%s 已出发前往【%s】（距目标 %d 米）" % [explorer.unit_name, String(cave.name), dist_m], "jade")
			GameState.cave_dispatch_requested.emit(cuid, explorer.resident_uid)
		else:
			GameState.explore_cave(cuid, -1)
		return

	# Check wild site
	if generator:
		var sites: Dictionary = generator.site_positions
		for sid in sites.keys():
			var sp: Vector2i = sites[sid]
			if not is_in_bounds(sp) or not GameState.is_cell_explored(sp):
				continue
			if absi(sp.x - click_grid.x) + absi(sp.y - click_grid.y) <= 1:
				var sdata := GameData.get_wild_site(sid)
				AudioManager.play_sfx("ui_click")
				wild_site_clicked.emit(sid, sdata)
				return

	if not shift:
		_set_unit_selection([])
	if selected_building_uid >= 0:
		select_building(-1)


func _handle_right_click_order(right_world: Vector2, right_grid: Vector2i) -> bool:
	var units := _get_selected_unit_nodes()
	if units.is_empty():
		return false

	# 0. Wild beast hunt target
	var beast := _find_beast_at(right_world, right_grid)
	if not beast.is_empty():
		AudioManager.play_sfx("order_ack")
		for u in units:
			u.command_hunt_beast(int(beast.uid))
		var b_wpos: Vector2 = beast.get("world_pos", grid_to_world_elevated(right_grid))
		spawn_move_ripple(b_wpos, Color("#e06d3b"))
		FloatingTextScript.spawn(ysort_root, b_wpos + Vector2(0, -44), "遵命·围猎【%s】" % String(beast.get("name", "妖兽")), Color("#f0cc7a"), 13, 1.3)
		_emit_selection_changed()
		return true

	# 1. Resource node target
	var rn := _find_resource_at(right_world, right_grid)
	if not rn.is_empty():
		AudioManager.play_sfx("order_ack")
		var rtype := String(rn.get("res_type", "wood"))
		for u in units:
			if u.resident_uid >= 0 and u.realm_order >= 3 and rtype in ["wood", "stone", "coal", "iron", "herb"] and GameState.has_method("notify_cultivator_mortal_labor"):
				GameState.notify_cultivator_mortal_labor(u.resident_uid)
			u.command_gather_node(int(rn.uid))
		var txt := String({
			"wood": "遵命·伐木", "stone": "遵命·采石", "coal": "遵命·采煤",
			"iron": "遵命·采矿", "herb": "遵命·采药",
			"spirit_stone": "遵命·采灵石", "spirit_jade": "遵命·采灵玉"
		}.get(rtype, "遵命·采集"))
		var rpos := grid_to_world_elevated(rn.grid_pos)
		spawn_move_ripple(rpos, Color("#f0cc7a"))
		FloatingTextScript.spawn(ysort_root, rpos + Vector2(0, -34), txt, Color("#f0cc7a"), 13, 1.2)
		_emit_selection_changed()
		return true

	# 2. Building target (construction site / worker building / depot)
	var b := GameState.get_building_at(right_grid)
	if not b.is_empty():
		AudioManager.play_sfx("order_ack")
		var bpos := grid_to_world_elevated(b.grid_pos)
		if bool(b.get("under_construction", false)):
			var best_mult := 1.0
			for u in units:
				u.command_build_site(int(b.uid), true)
				if u.resident_uid >= 0:
					for rr in GameState.residents:
						if int(rr.get("uid", -1)) == u.resident_uid:
							best_mult = maxf(best_mult, GameState.get_cultivator_build_speed_mult(rr))
							break
			spawn_move_ripple(bpos, Color("#f0cc7a"))
			var btxt := ("遵命·仙法营建【%s】%.1fx" % [String(b.name), best_mult]) if best_mult > 1.0 else ("遵命·施工【%s】" % String(b.name))
			FloatingTextScript.spawn(ysort_root, bpos + Vector2(0, -44), btxt, Color("#f0cc7a"), 13, 1.3)
			_emit_selection_changed()
			return true
		for u in units:
			if u.resident_uid >= 0 and u.realm_order >= 3 and GameState.get_building_worker_capacity(b) <= 0 and GameState.has_method("notify_cultivator_mortal_labor"):
				GameState.notify_cultivator_mortal_labor(u.resident_uid)
			u.command_work_building(int(b.uid), true)
		spawn_move_ripple(bpos, Color("#6ec05f"))
		var wtxt := ("遵命·入驻【%s】" % String(b.name)) if GameState.get_building_worker_capacity(b) > 0 else ("遵命·前往【%s】" % String(b.name))
		FloatingTextScript.spawn(ysort_root, bpos + Vector2(0, -40), wtxt, Color("#6ec05f"), 13, 1.2)
		_emit_selection_changed()
		return true

	# 2.5 Incomplete road tile target
	var road_g := _find_incomplete_road_near(right_grid)
	if road_g.x >= 0:
		AudioManager.play_sfx("order_ack")
		for u in units:
			u.command_build_road(road_g)
		var rdpos := grid_to_world_elevated(road_g)
		spawn_move_ripple(rdpos, Color("#f0cc7a"))
		FloatingTextScript.spawn(ysort_root, rdpos + Vector2(0, -34), "遵命·修筑道路", Color("#f0cc7a"), 13, 1.2)
		_emit_selection_changed()
		return true

	# 2.8 Explored water tile target -> fetch fresh water from shore
	if is_in_bounds(right_grid) and GameState.is_cell_explored(right_grid) and generator != null and String(generator.sample_cell(right_grid.x, right_grid.y).get("tile", "")) == WorldGeneratorScript.TILE_WATER:
		var shore_g := find_adjacent_walkable(right_grid, units[0].current_grid)
		if is_in_bounds(shore_g) and not is_point_blocked(shore_g):
			AudioManager.play_sfx("order_ack")
			for u in units:
				u.command_fetch_water(shore_g)
			var wpos := grid_to_world_elevated(shore_g)
			spawn_move_ripple(wpos, Color("#38bdf8"))
			FloatingTextScript.spawn(ysort_root, wpos + Vector2(0, -34), "遵命·河畔取水", Color("#38bdf8"), 13, 1.2)
			_emit_selection_changed()
			return true

	# 3. Walkable ground move (also allows clicking unexplored fog to send scouts)
	if is_in_bounds(right_grid):
		var target_g := right_grid
		if is_point_blocked(target_g):
			target_g = find_adjacent_walkable(right_grid, units[0].current_grid)
		if is_in_bounds(target_g) and not is_point_blocked(target_g):
			AudioManager.play_sfx("order_ack")
			for i in range(units.size()):
				var dest := target_g
				if i > 0:
					var off := Vector2i((i % 3) - 1, (i / 3) % 3 - 1)
					var cand := target_g + off
					if is_in_bounds(cand) and not is_point_blocked(cand):
						dest = cand
				units[i].command_move_to(dest)
			spawn_move_ripple(grid_to_world_elevated(target_g), Color("#3ea88e"))
			_emit_selection_changed()
			return true

	return false


func _set_unit_selection(uids: Array[int]) -> void:
	_selected_unit_uids = uids
	for u in _unit_nodes:
		if is_instance_valid(u):
			u.set_selected(_selected_unit_uids.has(u.uid))
	_emit_selection_changed()


func _get_selected_unit_nodes() -> Array[WorldUnitScript]:
	var res: Array[WorldUnitScript] = []
	for u in _unit_nodes:
		if is_instance_valid(u) and _selected_unit_uids.has(u.uid):
			res.append(u)
	return res


func _emit_selection_changed() -> void:
	selection_changed.emit(get_selected_units_info())


func _attempt_place_at(grid_pos: Vector2i) -> void:
	var check := PlacementValidatorScript.validate_building_placement(self, GameState, build_mode_id, grid_pos)
	if not bool(check.get("ok", false)):
		FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(grid_pos), String(check.get("reason", "无法建造")), Color("#d14d3a"), 13, 1.2)
		return
	var placed := GameState.place_building(build_mode_id, grid_pos, false, build_mode_flip_h)
	if not placed.is_empty():
		select_building(int(placed.uid))
		cancel_build_mode()


func _is_wall_build_mode() -> bool:
	if build_mode_id.is_empty():
		return false
	return bool(GameData.get_building(build_mode_id).get("is_wall", false))


func _reset_wall_drag() -> void:
	_show_wall_preview({})
	_wall_dragging = false
	_wall_drag_start = Vector2i(-999, -999)
	_wall_drag_cells = []


func _wall_line_cells(from_grid: Vector2i, to_grid: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var dx := to_grid.x - from_grid.x
	var dy := to_grid.y - from_grid.y
	if absi(dx) >= absi(dy):
		var step_x := 1 if dx >= 0 else -1
		for i in range(absi(dx) + 1):
			cells.append(Vector2i(from_grid.x + i * step_x, from_grid.y))
	else:
		var step_y := 1 if dy >= 0 else -1
		for i in range(absi(dy) + 1):
			cells.append(Vector2i(from_grid.x, from_grid.y + i * step_y))
	return cells


func _update_wall_drag(grid_pos: Vector2i) -> void:
	_wall_drag_cells = _wall_line_cells(_wall_drag_start, grid_pos)
	ghost_layer.queue_redraw()


func get_wall_preview_cells(bid: String, cells: Array) -> Dictionary:
	# Follow placement order before sorting for drawing. Blocked cells
	# use no materials and must not give their neighbours false connections.
	var cost: Dictionary = GameData.get_building(bid).get("cost", {})
	var available := cells.size()
	for key in cost:
		if cost[key] > 0:
			available = mini(available, floori(float(GameState.resources.get(key, 0)) / float(cost[key])))
	var planned := {}
	for cell in cells:
		if planned.size() >= available:
			break
		if PlacementValidatorScript.validate_building_placement(self, GameState, bid, cell).get("ok", false):
			planned[cell] = true
	return planned


func _show_wall_preview(planned: Dictionary) -> void:
	# Reconnect real neighbours to the ghost, including the part hidden
	# behind a tower. Revisiting the previous neighbours also undoes a drag.
	if planned == _wall_preview_cells:
		return
	var changed := _wall_preview_cells.duplicate()
	changed.merge(planned)
	_wall_preview_cells = planned
	var updated := {}
	for cell: Vector2i in changed:
		for dir: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
			var pos := cell + dir
			if not _structure_occupied_cells.has(pos):
				continue
			var b := GameState.get_building_at(pos)
			if b.is_empty() or updated.has(b.uid) or not _building_nodes.has(b.uid):
				continue
			updated[b.uid] = true
			var cfg := GameData.get_building(b.id)
			if cfg.get("wall_connector", false):
				_sync_wall_joins(b, planned)
			elif cfg.get("is_wall", false):
				var root: Node2D = _building_nodes[b.uid]
				var sprite: Sprite2D = root.get_node("Sprite")
				sprite.texture = get_wall_tex(cfg.sprite, get_wall_mask_preview(pos, planned))
				var cast_shadow := root.get_node_or_null("CastShadow") as Sprite2D
				if cast_shadow != null:
					cast_shadow.texture = sprite.texture


func get_wall_mask_preview(g: Vector2i, extra: Dictionary) -> int:
	var mask := 0
	if _is_wall_at(g + Vector2i(1, 0)) or extra.has(g + Vector2i(1, 0)):
		mask |= 1
	if _is_wall_at(g + Vector2i(-1, 0)) or extra.has(g + Vector2i(-1, 0)):
		mask |= 2
	if _is_wall_at(g + Vector2i(0, 1)) or extra.has(g + Vector2i(0, 1)):
		mask |= 4
	if _is_wall_at(g + Vector2i(0, -1)) or extra.has(g + Vector2i(0, -1)):
		mask |= 8
	return mask


func _commit_wall_line() -> void:
	if build_mode_id.is_empty() or _wall_drag_cells.is_empty():
		_reset_wall_drag()
		ghost_layer.queue_redraw()
		return
	var placed := 0
	var fail_reason := ""
	var anchor_grid := _wall_drag_cells[0]
	for g in _wall_drag_cells:
		var check := PlacementValidatorScript.validate_building_placement(self, GameState, build_mode_id, g)
		if not bool(check.get("ok", false)):
			if fail_reason.is_empty():
				fail_reason = String(check.get("reason", "无法建造"))
			continue
		if GameState.place_building(build_mode_id, g, false, false).is_empty():
			fail_reason = "宗门资源不足"
			break
		placed += 1
	if placed == 0 and not fail_reason.is_empty():
		FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(anchor_grid), fail_reason, Color("#d14d3a"), 13, 1.2)
	_reset_wall_drag()
	ghost_layer.queue_redraw()


func _attempt_place_road_at(grid_pos: Vector2i, is_drag: bool) -> void:
	if road_mode_type.is_empty() or grid_pos == _last_painted_road_grid:
		return
	_last_painted_road_grid = grid_pos
	if not is_in_bounds(grid_pos) or is_point_blocked(grid_pos):
		if not is_drag:
			var reason := GameState.plot_block_reason(grid_pos)
			FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(grid_pos), reason if not reason.is_empty() else "此处不可铺路", Color("#d14d3a"), 12, 1.0)
		return
	var res: Dictionary = GameState.place_road(road_mode_type, grid_pos, false)
	if bool(res.get("ok", false)):
		spawn_move_ripple(grid_to_world_elevated(grid_pos), Color("#f0cc7a"))
		if road_layer:
			road_layer.queue_redraw()
		minimap_updated.emit()
	elif not is_drag:
		FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(grid_pos), String(res.get("message", "无法铺路")), Color("#d14d3a"), 12, 1.0)


func find_nearest_construction_building(from_grid: Vector2i) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 999999
	for b in GameState.buildings:
		if not bool(b.get("under_construction", false)):
			continue
		var bp: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var d := absi(bp.x - from_grid.x) + absi(bp.y - from_grid.y)
		if d < best_d:
			best_d = d
			best = b
	return best


func find_nearest_incomplete_road(from_grid: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_d := 999999
	for pos_v in GameState.roads.keys():
		var rd: Dictionary = GameState.roads[pos_v]
		if not bool(rd.get("under_construction", false)):
			continue
		var gp: Vector2i = pos_v
		var d := absi(gp.x - from_grid.x) + absi(gp.y - from_grid.y)
		if d < best_d:
			best_d = d
			best = gp
	return best


func _find_incomplete_road_near(grid_pos: Vector2i) -> Vector2i:
	for off in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var cg: Vector2i = grid_pos + off
		if GameState.roads.has(cg) and bool(GameState.roads[cg].get("under_construction", false)):
			return cg
	return Vector2i(-1, -1)


# ==================== LANDMARKS / CHUNK STREAMING / BUILDINGS / UNITS ====================

func _rebuild_landmarks() -> void:
	for sid in _site_nodes.keys():
		var n: Node = _site_nodes[sid]
		if is_instance_valid(n):
			n.queue_free()
	_site_nodes.clear()
	if generator == null:
		return

	_create_landmark_node("hermit_temple", generator.hermit_pos, "枯槐破庙", "site_hermit_temple", Color("#d8ae58"))

	var sites: Dictionary = generator.site_positions
	for sid in sites.keys():
		var sdata := GameData.get_wild_site(sid)
		var sp: Vector2i = sites[sid]
		var col := Color("#5aa6e8")
		if sid == "beast_pool":
			col = Color("#6ec05f")
		elif sid == "blood_ruin":
			col = Color("#e06d3b")
		elif sid == "ghost_field":
			col = Color("#9673e8")
		_create_landmark_node(sid, sp, String(sdata.get("name", sid)), String(sdata.get("sprite", "site_sword_tomb")), col)


func _create_landmark_node(id_key: String, gpos: Vector2i, label_text: String, sprite_key: String, col: Color) -> void:
	if not is_in_bounds(gpos):
		return
	var root := Node2D.new()
	root.name = "Site_%s" % id_key
	root.position = grid_to_world_elevated(gpos)

	root.add_child(_create_drop_shadow_node(44.0, 18.0))

	var sp := Sprite2D.new()
	sp.texture = _get_sprite_tex(sprite_key, col, Vector2i(128, 128))
	sp.centered = true
	sp.offset = _tex_base_offset(sp.texture, 128.0)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sp)

	var lbl := Label.new()
	lbl.name = "Tag"
	lbl.text = label_text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", _cn_font)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.position = Vector2(-68.0, -104.0)
	lbl.custom_minimum_size = Vector2(136.0, 20.0)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(lbl)

	ysort_root.add_child(root)
	_site_nodes[id_key] = root


func _ensure_chunk(cx: int, cy: int) -> Dictionary:
	var coord := Vector2i(cx, cy)
	if generator == null or not generator.contains_chunk(coord):
		return {}
	_chunk_tick += 1
	if _chunk_cache.has(coord):
		var cached: Dictionary = _chunk_cache[coord]
		cached["last_used_tick"] = _chunk_tick
		return cached
	var c := generator.generate_chunk(cx, cy, GameState.modified_resources, _slain_beasts)
	c["last_used_tick"] = _chunk_tick
	_chunk_cache[coord] = c

	if _chunk_cache.size() > MAX_CACHED_CHUNKS:
		var oldest_coord := Vector2i(-1, -1)
		var oldest_tick := 999999999
		for k in _chunk_cache.keys():
			if _loaded_chunk_set.has(k):
				continue
			var t := int(_chunk_cache[k].get("last_used_tick", 0))
			if t < oldest_tick:
				oldest_tick = t
				oldest_coord = k
		if oldest_coord.x >= 0:
			_chunk_cache.erase(oldest_coord)
	return c


func _update_visible_chunks(force: bool = false) -> void:
	if generator == null:
		return
	var vp_rect := get_viewport_rect().size
	if vp_rect.x <= 1.0 or vp_rect.y <= 1.0:
		vp_rect = Vector2(1280.0, 720.0)
	var inv := get_global_transform_with_canvas().affine_inverse()
	var w0 := inv * Vector2.ZERO
	var w1 := inv * Vector2(vp_rect.x, 0.0)
	var w2 := inv * vp_rect
	var w3 := inv * Vector2(0.0, vp_rect.y)
	var w_min := Vector2(minf(minf(w0.x, w1.x), minf(w2.x, w3.x)), minf(minf(w0.y, w1.y), minf(w2.y, w3.y)))
	var w_max := Vector2(maxf(maxf(w0.x, w1.x), maxf(w2.x, w3.x)), maxf(maxf(w0.y, w1.y), maxf(w2.y, w3.y)))
	_visible_world_rect = Rect2(w_min - Vector2(180.0, 220.0), (w_max - w_min) + Vector2(360.0, 440.0))
	_near_unit_rect = _visible_world_rect.grow(480.0)

	var g0 := world_to_grid_float(_visible_world_rect.position)
	var g1 := world_to_grid_float(Vector2(_visible_world_rect.end.x, _visible_world_rect.position.y))
	var g2 := world_to_grid_float(_visible_world_rect.end)
	var g3 := world_to_grid_float(Vector2(_visible_world_rect.position.x, _visible_world_rect.end.y))
	var gx_min := clampi(int(floor(minf(minf(g0.x, g1.x), minf(g2.x, g3.x)))) - 2, 0, map_size - 1)
	var gx_max := clampi(int(ceil(maxf(maxf(g0.x, g1.x), maxf(g2.x, g3.x)))) + 2, 0, map_size - 1)
	var gy_min := clampi(int(floor(minf(minf(g0.y, g1.y), minf(g2.y, g3.y)))) - 2, 0, map_size - 1)
	var gy_max := clampi(int(ceil(maxf(maxf(g0.y, g1.y), maxf(g2.y, g3.y)))) + 2, 0, map_size - 1)
	var area := generator.bounds
	_visible_grid_rect = Rect2i(gx_min, gy_min, gx_max - gx_min + 1, gy_max - gy_min + 1).intersection(area)

	var first := area.position / CHUNK_SIZE
	var last := (area.end - Vector2i.ONE) / CHUNK_SIZE
	var cx_min := maxi((gx_min / CHUNK_SIZE) - 1, first.x)
	var cx_max := mini((gx_max / CHUNK_SIZE) + 1, last.x)
	var cy_min := maxi((gy_min / CHUNK_SIZE) - 1, first.y)
	var cy_max := mini((gy_max / CHUNK_SIZE) + 1, last.y)
	var new_win := Rect2i(cx_min, cy_min, cx_max - cx_min + 1, cy_max - cy_min + 1)

	if not force and new_win == _last_chunk_window:
		return
	_last_chunk_window = new_win

	var desired_set: Dictionary = {}
	var next_active: Array[Vector2i] = []
	for cy in range(cy_min, cy_max + 1):
		for cx in range(cx_min, cx_max + 1):
			var cc := Vector2i(cx, cy)
			desired_set[cc] = true
			next_active.append(cc)

	var to_unload: Array[Vector2i] = []
	for k in _loaded_chunk_set.keys():
		if not desired_set.has(k):
			to_unload.append(k)
	for cc in to_unload:
		_unmount_chunk(cc)

	# Toggle visibility of cached ChunkRender nodes instantly
	for cc_v in _chunk_render_nodes.keys():
		var cr: Variant = _chunk_render_nodes[cc_v]
		if cr is Node2D and is_instance_valid(cr):
			(cr as Node2D).visible = desired_set.has(cc_v)

	# Queue missing chunks sorted nearest-to-camera first
	var cam_g := world_to_grid(camera.global_position) if camera else valley_center
	var cam_cc := Vector2(float(cam_g.x >> 4), float(cam_g.y >> 4))
	var missing: Array[Vector2i] = []
	for cc in next_active:
		if not _loaded_chunk_set.has(cc):
			missing.append(cc)
	missing.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return Vector2(a).distance_squared_to(cam_cc) < Vector2(b).distance_squared_to(cam_cc)
	)

	if force:
		_pending_chunk_queue.clear()
		for cc in missing:
			_mount_chunk(cc)
	else:
		_pending_chunk_queue = missing

	_active_chunk_coords = next_active


func _drain_pending_chunks(budget: int) -> void:
	while budget > 0 and not _pending_chunk_queue.is_empty():
		var cc: Vector2i = _pending_chunk_queue.pop_front()
		if not _loaded_chunk_set.has(cc):
			_mount_chunk(cc)
			budget -= 1


func _mount_chunk(cc: Vector2i) -> void:
	var c := _ensure_chunk(cc.x, cc.y)
	if c.is_empty():
		return
	_loaded_chunk_set[cc] = true

	# Build or show cached ChunkRender_<cx>_<cy> Node2D
	if _chunk_render_nodes.has(cc) and is_instance_valid(_chunk_render_nodes[cc]):
		(_chunk_render_nodes[cc] as Node2D).visible = true
	elif _chunk_render_script != null and ground_layer != null:
		var cr := Node2D.new()
		cr.name = "ChunkRender_%d_%d" % [cc.x, cc.y]
		cr.z_as_relative = true
		cr.z_index = cc.x + cc.y
		cr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cr.material = _meadow_materials[MeadowLayer.GROUND]
		cr.set_script(_chunk_render_script)
		cr.set("chunk_coord", cc)
		cr.set("tiles", c.tiles)
		cr.set("decals", c.decals)
		cr.set("seed_val", generator.world_seed)
		cr.set("atlas_tex", _world_atlas_tex)
		cr.set("grass_uvs", _grass_uvs)
		cr.set("tile_uvs", _tile_uvs)
		cr.set("atlas_decal_uvs", _atlas_decal_uvs)
		ground_layer.add_child(cr)
		cr.queue_redraw()
		_chunk_render_nodes[cc] = cr
		_evict_excess_chunk_renders()

	var prop_uids: Array[int] = []
	for rn_orig in c.get("resources", []):
		var rn: Dictionary = rn_orig
		var ruid := int(rn.uid)
		var gp: Vector2i = rn.grid_pos
		_res_by_uid[ruid] = rn
		_res_by_grid[gp] = rn
		prop_uids.append(ruid)

		if rn.depleted:
			continue
		if not _resource_prop_nodes.has(ruid) or not is_instance_valid(_resource_prop_nodes[ruid]):
			var root := Node2D.new()
			root.name = "Prop_%d" % ruid
			root.position = grid_to_world_elevated(gp)
			var sp := Sprite2D.new()
			sp.name = "Sprite"
			sp.centered = true
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(sp)
			ysort_root.add_child(root)
			_resource_prop_nodes[ruid] = root
		_update_resource_prop_visual(rn)
	_chunk_prop_uids[cc] = prop_uids
	_pathfinder.invalidate_chunk(cc)

	for b_info in c.get("beasts", []):
		var buid := int(b_info.uid)
		if _slain_beasts.has(buid) or _beast_by_uid.has(buid):
			continue
		_spawn_wild_beast(int(b_info.tier), b_info.grid_pos, buid, cc)


func _evict_excess_chunk_renders() -> void:
	while _chunk_render_nodes.size() > MAX_CHUNK_RENDERS:
		var evict_cc := Vector2i(-1, -1)
		var oldest_tick := 999999999
		for cc_v in _chunk_render_nodes.keys():
			if _loaded_chunk_set.has(cc_v):
				continue
			var t := 0
			if _chunk_cache.has(cc_v):
				t = int(_chunk_cache[cc_v].get("last_used_tick", 0))
			if t < oldest_tick:
				oldest_tick = t
				evict_cc = cc_v
		if evict_cc.x < 0:
			break
		var n: Variant = _chunk_render_nodes[evict_cc]
		if n is Node and is_instance_valid(n):
			(n as Node).queue_free()
		_chunk_render_nodes.erase(evict_cc)


func _unmount_chunk(cc: Vector2i) -> void:
	_pathfinder.invalidate_chunk(cc)
	_loaded_chunk_set.erase(cc)
	if _chunk_render_nodes.has(cc) and is_instance_valid(_chunk_render_nodes[cc]):
		(_chunk_render_nodes[cc] as Node2D).visible = false
	if _chunk_prop_uids.has(cc):
		var uids: Array = _chunk_prop_uids[cc]
		for ruid_v in uids:
			var ruid := int(ruid_v)
			if _res_by_uid.has(ruid):
				var rn: Dictionary = _res_by_uid[ruid]
				_res_by_grid.erase(rn.grid_pos)
				_res_by_uid.erase(ruid)
			if _resource_prop_nodes.has(ruid):
				var n: Variant = _resource_prop_nodes[ruid]
				if n is Node and is_instance_valid(n):
					(n as Node).queue_free()
				_resource_prop_nodes.erase(ruid)
		_chunk_prop_uids.erase(cc)

	var kept_beasts: Array[Dictionary] = []
	for b in wild_beasts:
		if b.get("chunk_coord", Vector2i(-1, -1)) == cc and float(b.hp) >= float(b.max_hp):
			var bn_v: Variant = b.get("node", null)
			if bn_v is Node and is_instance_valid(bn_v):
				(bn_v as Node).queue_free()
			_beast_by_uid.erase(int(b.uid))
		else:
			kept_beasts.append(b)
	wild_beasts = kept_beasts


func _update_resource_prop_visual(rn: Dictionary) -> void:
	var ruid := int(rn.uid)
	if not _resource_prop_nodes.has(ruid):
		return
	var root: Node2D = _resource_prop_nodes[ruid]
	var sp: Sprite2D = root.get_node("Sprite")
	var prop_key := String(rn.get("prop", ""))
	var gp: Vector2i = rn.get("grid_pos", Vector2i.ZERO)
	root.visible = not bool(rn.depleted)
	if prop_key.is_empty() or _structure_occupied_cells.has(gp):
		sp.visible = false
		var old_sh: Node = root.get_node_or_null("CastShadow")
		if old_sh != null:
			old_sh.visible = false
		return
	sp.visible = true
	var fb_col := Color("#6ec05f") if String(rn.res_type) in ["wood", "herb"] else (Color("#48f2ba") if String(rn.res_type) == "spirit_jade" else Color("#707a8a"))
	sp.texture = _get_prop_tex(prop_key, fb_col)
	sp.offset = _tex_base_offset(sp.texture, 64.0, 10.0)
	var sway := String(rn.res_type) in ["wood", "herb"]
	sp.material = _meadow_materials[MeadowLayer.FOLIAGE if sway else MeadowLayer.MINERAL]
	SunShadowSystemScript.attach_resource_shadow(root, sp, sway)


func _sync_all_buildings() -> void:
	_rebuild_structure_occupied_cells()
	for uid in _building_nodes.keys():
		var n: Node = _building_nodes[uid]
		if is_instance_valid(n):
			n.queue_free()
	_building_nodes.clear()

	for b in GameState.buildings:
		_spawn_or_update_building_node(b, false)
		if GameData.get_building(b.id).get("wall_connector", false):
			_sync_wall_joins(b)


func _spawn_or_update_building_node(b: Dictionary, animate: bool) -> void:
	var uid := int(b.uid)
	var cfg := GameData.get_building(b.id)
	var sprite_key := String(cfg.get("sprite", "bldg_hut"))
	var elem := String(b.get("elem", "土"))
	var elem_col: Color = ELEM_COLORS.get(elem, Color("#d8ae58"))
	var is_large := (String(b.id) in LARGE_BUILDINGS) or (sprite_key in LARGE_SPRITES)
	var is_under := bool(b.get("under_construction", false))
	var is_wall := bool(cfg.get("is_wall", false))
	var fb_sz := Vector2i(160, 160) if is_large else Vector2i(128, 128)
	var tex: Texture2D = WallSpritesScript.get_tex(sprite_key, get_wall_mask_preview(b.grid_pos, _wall_preview_cells)) if is_wall else _get_sprite_tex(sprite_key, elem_col, fb_sz)
	var b_level := maxi(1, int(b.get("level", 1)))

	var root: Node2D
	var b_world_pos: Vector2 = grid_to_world_elevated(b.grid_pos) + (Vector2(0.0, float(TILE_H) * 0.5) if is_large else Vector2.ZERO)
	if _building_nodes.has(uid) and is_instance_valid(_building_nodes[uid]):
		root = _building_nodes[uid]
		root.position = b_world_pos
	else:
		root = Node2D.new()
		root.name = "Bldg_%d" % uid
		root.position = b_world_pos
		ysort_root.add_child(root)
		_building_nodes[uid] = root

		if String(b.id) in WARM_GLOW_BUILDINGS and ResourceLoader.exists("res://assets/props/decal_warm_glow.png"):
			var glow := Sprite2D.new()
			glow.name = "WarmGlow"
			glow.texture = _get_prop_tex("decal_warm_glow", Color("#f0cc7a"))
			glow.centered = true
			glow.position = Vector2(12.0, 6.0)
			glow.z_index = -1
			var is_mist := String(b.id) in ["city_bathhouse", "sect_spirit_spring"]
			glow.modulate = Color(0.75, 0.96, 0.94, 0.56) if is_mist else Color(1.0, 0.94, 0.78, 0.58)
			glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(glow)

		var tier_glow := Sprite2D.new()
		tier_glow.name = "TierGlow"
		tier_glow.texture = _get_prop_tex("decal_warm_glow", Color("#f0cc7a")) if ResourceLoader.exists("res://assets/props/decal_warm_glow.png") else null
		tier_glow.centered = true
		tier_glow.position = Vector2(0.0, 8.0)
		tier_glow.scale = Vector2(1.45, 1.35) if is_large else Vector2(1.18, 1.12)
		tier_glow.z_index = -1
		tier_glow.visible = false
		tier_glow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(tier_glow)

		var sp := Sprite2D.new()
		sp.name = "Sprite"
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(sp)

		var tier_ov := Sprite2D.new()
		tier_ov.name = "TierOverlay"
		tier_ov.centered = true
		tier_ov.z_index = 1
		tier_ov.visible = false
		tier_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(tier_ov)

		var star_vis := Node2D.new()
		star_vis.name = "StarVisual"
		star_vis.set_script(_get_star_visual_script())
		star_vis.set("world_map", self)
		star_vis.z_index = 2
		star_vis.visible = false
		root.add_child(star_vis)

		var build_bar := Node2D.new()
		build_bar.name = "BuildBar"
		build_bar.z_index = 2
		build_bar.visible = false
		var bar_bg := ColorRect.new()
		bar_bg.name = "Bg"
		bar_bg.position = Vector2(-34.0, -78.0)
		bar_bg.size = Vector2(68.0, 7.0)
		bar_bg.color = Color(0.04, 0.05, 0.08, 0.90)
		bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		build_bar.add_child(bar_bg)
		var bar_fill := ColorRect.new()
		bar_fill.name = "Fill"
		bar_fill.position = Vector2(-33.0, -77.0)
		bar_fill.size = Vector2(0.0, 5.0)
		bar_fill.color = Color("#f0cc7a")
		bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		build_bar.add_child(bar_fill)
		var bar_lbl := Label.new()
		bar_lbl.name = "ProgressLbl"
		bar_lbl.position = Vector2(-56.0, -96.0)
		bar_lbl.custom_minimum_size = Vector2(112.0, 18.0)
		bar_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bar_lbl.add_theme_font_override("font", _cn_font)
		bar_lbl.add_theme_font_size_override("font_size", 10)
		bar_lbl.add_theme_color_override("font_color", Color("#f0cc7a"))
		bar_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.95))
		bar_lbl.add_theme_constant_override("outline_size", 3)
		bar_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		build_bar.add_child(bar_lbl)
		root.add_child(build_bar)

		var lbl := Label.new()
		lbl.name = "Tag"
		lbl.visible = false
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", _cn_font)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.position = Vector2(-72.0, -116.0 if is_large else -96.0)
		lbl.custom_minimum_size = Vector2(144.0, 20.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(lbl)

	var b_flip := bool(b.get("flip_h", false))
	var sprite_node: Sprite2D = root.get_node("Sprite")
	sprite_node.texture = tex
	sprite_node.flip_h = b_flip
	sprite_node.offset = get_wall_sprite_offset(sprite_key) if is_wall else _building_base_offset(tex, float(fb_sz.y), is_large)
	var is_flat_bldg := (not is_under) and SunShadowSystemScript.is_flat_ground_building(String(b.id))
	var cast_sh := SunShadowSystemScript.attach_cast_shadow(root, tex, sprite_node.offset, is_flat_bldg, is_large)
	if cast_sh is Sprite2D:
		(cast_sh as Sprite2D).flip_h = b_flip

	var is_heat_bldg := String(b.id) in ["village_bonfire", "hearth_furnace", "spirit_heat_array"]
	var heat_on := bool(b.get("heating_active", true)) if is_heat_bldg else true
	var warm_glow_node: Sprite2D = root.get_node_or_null("WarmGlow")
	if warm_glow_node != null:
		warm_glow_node.position.x = -12.0 if b_flip else 12.0
		warm_glow_node.visible = (not is_under) and heat_on

	var old_warm_light: Node = root.get_node_or_null("WarmLight")
	if old_warm_light != null:
		old_warm_light.queue_free()

	var build_bar_node: Node2D = root.get_node_or_null("BuildBar")
	var is_upg := bool(b.get("upgrade_in_progress", false))
	var build_ratio := 1.0
	if is_under:
		var prog: float = float(b.get("build_progress", 0.0))
		var total: float = maxf(1.0, float(b.get("build_total", 15.0)))
		build_ratio = clampf(prog / total, 0.0, 1.0)
	if build_bar_node != null:
		build_bar_node.visible = is_under
		if is_under:
			var prog2: float = float(b.get("build_progress", 0.0))
			var total2: float = maxf(1.0, float(b.get("build_total", 15.0)))
			var fill_rect: ColorRect = build_bar_node.get_node_or_null("Fill")
			if fill_rect != null:
				fill_rect.size.x = 66.0 * build_ratio
			var plbl: Label = build_bar_node.get_node_or_null("ProgressLbl")
			if plbl != null:
				plbl.text = ("升星 %.0f/%.0f" % [prog2, total2]) if is_upg else ("%s %.0f/%.0f" % [String(b.name), prog2, total2])
	root.set_meta("build_ratio", build_ratio)
	if is_under:
		sprite_node.modulate = Color(0.85, 0.92, 1.0, lerpf(0.28, 0.94, build_ratio))
		if cast_sh != null:
			cast_sh.modulate.a = lerpf(0.25, 1.0, build_ratio)
	else:
		sprite_node.modulate = Color.WHITE
		if cast_sh != null:
			cast_sh.modulate.a = 1.0

	var tier_overlay: Sprite2D = root.get_node_or_null("TierOverlay")
	var tier_glow_node: Sprite2D = root.get_node_or_null("TierGlow")
	if tier_overlay != null:
		if not is_under and b_level >= 3:
			var p3 := "res://assets/props/fx_bldg_tier3_jade.png"
			if ResourceLoader.exists(p3):
				var t3 := load(p3)
				if t3 is Texture2D:
					tier_overlay.texture = t3
					tier_overlay.offset = _tex_base_offset(t3 as Texture2D, 128.0)
					tier_overlay.scale = Vector2.ONE if is_large else Vector2(0.84, 0.84)
					tier_overlay.visible = true
		elif not is_under and b_level == 2:
			var p2 := "res://assets/props/fx_bldg_tier2_gold.png"
			if ResourceLoader.exists(p2):
				var t2 := load(p2)
				if t2 is Texture2D:
					tier_overlay.texture = t2
					tier_overlay.offset = _tex_base_offset(t2 as Texture2D, 128.0)
					tier_overlay.scale = Vector2(1.18, 1.18) if is_large else Vector2.ONE
					tier_overlay.visible = true
		else:
			tier_overlay.visible = false
			tier_overlay.texture = null
	if tier_glow_node != null:
		tier_glow_node.visible = (not is_under) and b_level >= 2 and tier_glow_node.texture != null
		if b_level >= 3:
			tier_glow_node.modulate = Color(0.98, 0.84, 0.42, 0.62)
		elif b_level == 2:
			tier_glow_node.modulate = Color(0.24, 0.88, 0.68, 0.52)

	var star_vis_node: Node2D = root.get_node_or_null("StarVisual")
	if star_vis_node != null:
		var show_star := (not is_under) and b_level >= 2
		star_vis_node.visible = show_star
		star_vis_node.set("b_level", b_level)
		star_vis_node.set("is_large", is_large)
		star_vis_node.set_process(show_star and b_level >= 3)
		if show_star:
			star_vis_node.queue_redraw()

	root.set_meta("under_construction", is_under)
	root.set_meta("last_level", b_level)
	root.set_meta("footprint_id", b.id)
	root.set_meta("footprint_pos", b.grid_pos)

	var tag_node: Label = root.get_node("Tag")
	var stars := "★".repeat(b_level)
	if is_under and is_upg:
		tag_node.text = "%s [升星→%d★]" % [String(b.name), int(b.get("upgrade_target_level", b_level + 1))]
	elif is_under:
		tag_node.text = "%s [施工中]" % String(b.name)
	else:
		var wcap := GameState.get_building_worker_capacity(b)
		if wcap > 0:
			var wcnt: int = (b.get("assigned_worker_uids", []) as Array).size()
			tag_node.text = "%s %s · 劳工%d/%d" % [String(b.name), stars, wcnt, wcap]
		else:
			tag_node.text = "%s %s" % [String(b.name), stars]
	tag_node.add_theme_color_override("font_color", elem_col)
	if is_under:
		tag_node.visible = false

	if animate:
		_pop_node(root)


func _refresh_building_highlights() -> void:
	for uid in _building_nodes.keys():
		var root: Node2D = _building_nodes[uid]
		if not is_instance_valid(root):
			continue
		var sp: Sprite2D = root.get_node("Sprite")
		var lbl: Label = root.get_node("Tag")
		var is_under := bool(root.get_meta("under_construction", false))
		var b_ratio := float(root.get_meta("build_ratio", 1.0))
		var is_sel := int(uid) == selected_building_uid
		var active := is_sel or int(uid) == hover_building_uid
		if is_under:
			var boost := 1.14 if is_sel else 1.0
			sp.modulate = Color(0.85 * boost, 0.92 * boost, 1.0 * boost, lerpf(0.28, 0.94, b_ratio))
			lbl.visible = false
		else:
			sp.modulate = Color(1.20, 1.16, 0.96, 1.0) if is_sel else Color.WHITE
			lbl.visible = active


func _resolve_resident_visual(r: Dictionary) -> Dictionary:
	var realm_id := String(r.get("realm", "mortal"))
	var rdata := GameData.get_realm(realm_id)
	var r_order := int(rdata.get("order", 0))
	var job := String(r.get("job", "farmer"))
	var apt := String(r.get("aptitude_grade", "F"))
	var phys := String(r.get("physique", ""))
	var is_prod := r_order >= 3 or (r_order >= 1 and (apt in ["S", "SS", "SSS"] or not phys.is_empty() or bool(r.get("empowered", false))))

	var role := "mortal"
	var tint := Color("#d8ae58")
	var tex_idle: Texture2D
	var tex_work: Texture2D
	var tex_carry: Texture2D

	if r_order == 0:
		if String(r.get("health_state", "healthy")) == "elderly_frail":
			role = "elder"
			tint = Color("#d9d0bd")
			tex_idle = _get_sprite_tex("unit_elder_mortal", tint, Vector2i(64, 64))
			tex_work = tex_idle
			tex_carry = tex_idle
		elif job == "merchant":
			role = "merchant"
			tint = Color("#f0cc7a")
			tex_idle = _get_sprite_tex("unit_merchant", tint, Vector2i(40, 48))
			tex_work = tex_idle
			tex_carry = tex_idle
		elif job == "gentry":
			role = "gentry"
			tint = Color("#e8dcc0")
			tex_idle = _get_sprite_tex("unit_gentry", tint, Vector2i(40, 48))
			tex_work = tex_idle
			tex_carry = tex_idle
		elif job == "guard":
			role = "militia"
			tint = Color("#c9d4de")
			tex_idle = _get_sprite_tex("unit_militia", tint, Vector2i(40, 48))
			tex_work = tex_idle
			tex_carry = tex_idle
		else:
			role = "mortal"
			tint = Color("#d8ae58")
			tex_idle = _get_sprite_tex("unit_mortal", tint, Vector2i(40, 48))
			tex_work = _get_sprite_tex("unit_mortal_work", Color("#f0cc7a"), Vector2i(40, 48))
			tex_carry = _get_sprite_tex("unit_mortal_carry", Color("#6ec05f"), Vector2i(40, 48))
	elif is_prod:
		role = "prodigy"
		tint = Color("#f0cc7a")
		tex_idle = _get_sprite_tex("unit_prodigy_sword", tint, Vector2i(40, 48))
		tex_work = tex_idle
		tex_carry = tex_idle
	else:
		var race := String(r.get("race", GameState.dao_evolution.get("primary_race", "human")))
		var tex_key := "unit_outer_sword"
		role = "outer_sword"
		tint = Color("#5aa6e8")
		if race == "yao":
			role = "yao_beast"
			tex_key = "unit_yao_beast"
			tint = Color("#6ec05f")
		elif race == "demon":
			role = "demon_guard"
			tex_key = "unit_demon_guard"
			tint = Color("#e06d3b")
		elif race == "ghost":
			role = "soul_soldier"
			tex_key = "unit_soul_soldier"
			tint = Color("#9673e8")
		tex_idle = _get_sprite_tex(tex_key, tint, Vector2i(40, 48))
		tex_work = tex_idle
		tex_carry = tex_idle

	return {
		"role": role,
		"tint": tint,
		"prodigy": is_prod,
		"tex_idle": tex_idle,
		"tex_work": tex_work,
		"tex_carry": tex_carry,
	}


func _pick_unique_spawn_grid(preferred: Vector2i, used_grids: Dictionary) -> Vector2i:
	for r in range(0, 8):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if r > 0 and absi(dx) != r and absi(dy) != r:
					continue
				var cand := preferred + Vector2i(dx, dy)
				if is_in_bounds(cand) and not is_point_blocked(cand) and not used_grids.has(cand):
					used_grids[cand] = true
					return cand
	var fb := find_adjacent_walkable(preferred, valley_center)
	used_grids[fb] = true
	return fb


func _step_unit_separation(delta: float) -> void:
	if GameState.sim_speed <= 0:
		return
	_sep_accum += delta
	_merchant_spawn_timer -= delta
	if _merchant_spawn_timer <= 0.0:
		_merchant_spawn_timer = 22.0
		_try_spawn_passing_merchant()
	if _sep_accum < 0.08:
		return
	var dt_step := _sep_accum
	_sep_accum = 0.0
	var foot_count := 0
	var grid_bins: Dictionary = {}
	var active: Array[WorldUnitScript] = []
	for u in _unit_nodes:
		if is_instance_valid(u) and u.visible and _near_unit_rect.has_point(u.position) and u.state != WorldUnitScript.State.EXPLORING_CAVE and u.state != WorldUnitScript.State.SWORD_PATROL:
			active.append(u)
			if foot_count < _footsteps.size() and u._moving_hold > 0.0 and _visible_world_rect.has_point(u.position):
				_footsteps[foot_count] = u.position
				foot_count += 1
			var bkey := Vector2i(int(floor(u.position.x / 32.0)), int(floor(u.position.y / 32.0)))
			if not grid_bins.has(bkey):
				grid_bins[bkey] = []
			(grid_bins[bkey] as Array).append(u)
	# Piggyback on the separation tick, without a second scan of the residents.
	var ground := _meadow_materials[MeadowLayer.GROUND]
	if foot_count > 0:
		ground.set_shader_parameter("footsteps", _footsteps)
	ground.set_shader_parameter("foot_count", foot_count)
	var n := active.size()
	if n <= 1:
		return
	const MIN_SEP := 22.0
	const MIN_SEP_SQ := 484.0
	var gain := minf(1.0, maxf(0.15, dt_step * 9.0))
	for i in range(n):
		var ua: WorldUnitScript = active[i]
		var bk := Vector2i(int(floor(ua.position.x / 32.0)), int(floor(ua.position.y / 32.0)))
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				var nbk := bk + Vector2i(ox, oy)
				if not grid_bins.has(nbk):
					continue
				for ub_v in grid_bins[nbk]:
					var ub: WorldUnitScript = ub_v
					if ub.uid <= ua.uid:
						continue
					var diff: Vector2 = ub.position - ua.position
					var d2: float = diff.length_squared()
					if d2 >= MIN_SEP_SQ:
						continue
					var dir: Vector2
					var d: float
					if d2 < 0.01:
						var ang := float(ua.uid * 7 + ub.uid * 13) * 0.91
						dir = Vector2(cos(ang), sin(ang))
						d = 0.1
					else:
						d = sqrt(d2)
						dir = diff / d
					var push := dir * (MIN_SEP - d) * 0.5 * gain
					var na_pos := ua.position - push
					var na_g := world_to_grid(na_pos)
					if is_in_bounds(na_g) and not is_point_blocked(na_g):
						ua.position = na_pos
						ua.current_grid = na_g
					var nb_pos := ub.position + push
					var nb_g := world_to_grid(nb_pos)
					if is_in_bounds(nb_g) and not is_point_blocked(nb_g):
						ub.position = nb_pos
						ub.current_grid = nb_g


var _syncing_eco_units: bool = false
var _eco_sync_pending: bool = false


func _queue_eco_sync() -> void:
	if _eco_sync_pending:
		return
	_eco_sync_pending = true
	_flush_eco_sync.call_deferred()


func _flush_eco_sync() -> void:
	if _eco_sync_pending and is_inside_tree() and not is_queued_for_deletion():
		_sync_eco_units()
		_emit_selection_changed()


func _sync_eco_units() -> void:
	if _syncing_eco_units:
		_queue_eco_sync()
		return
	_syncing_eco_units = true
	_eco_sync_pending = false

	var roster: Array[Dictionary] = GameState.residents
	var active_res_uids: Dictionary = {}
	for r in roster:
		var ruid := int(r.get("uid", -1))
		if ruid >= 0:
			active_res_uids[ruid] = r

	# Remove units whose resident died/departed, duplicate resident clones, or legacy ambient NPCs (1:1 strict population!)
	var kept_units: Array[WorldUnitScript] = []
	var existing_by_res: Dictionary = {}
	var used_spawn_grids: Dictionary = {}

	for u in _unit_nodes:
		if not is_instance_valid(u):
			continue
		if u.resident_uid >= 0:
			if active_res_uids.has(u.resident_uid) and not existing_by_res.has(u.resident_uid):
				kept_units.append(u)
				existing_by_res[u.resident_uid] = u
				used_spawn_grids[u.current_grid] = true
			else:
				_selected_unit_uids.erase(u.uid)
				u.queue_free()
		elif u.unit_role in ["suzerain_guard", "caravan", "merchant"]:
			kept_units.append(u)
			used_spawn_grids[u.current_grid] = true
		elif u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			kept_units.append(u)
			used_spawn_grids[u.current_grid] = true
		else:
			_selected_unit_uids.erase(u.uid)
			u.queue_free()

	_unit_nodes = kept_units

	# Sync or spawn strict 1:1 resident units (no extra ambient clones, zero overlap!)
	var spawn_idx := 0
	var newly_spawned: Array[WorldUnitScript] = []
	for r in roster:
		var ruid := int(r.get("uid", -1))
		if ruid < 0:
			continue
		var vis := _resolve_resident_visual(r)
		if existing_by_res.has(ruid):
			var u: WorldUnitScript = existing_by_res[ruid]
			u.sync_from_resident(r, vis.tex_idle, vis.tex_work, vis.tex_carry, vis.tint, bool(vis.prodigy), String(vis.role))
			continue

		var base_anchor := valley_center + Vector2i((spawn_idx % 4) - 2, (spawn_idx / 4) - 1)
		if String(vis.role) in ["prodigy", "outer_sword", "yao_beast", "demon_guard", "soul_soldier"]:
			base_anchor = valley_center + Vector2i(-2 + (spawn_idx % 5), -9)
		var spawn_g := _pick_unique_spawn_grid(base_anchor, used_spawn_grids)
		var nu := WorldUnitScript.new()
		nu.setup(self, _next_unit_uid, String(vis.role), String(r.get("name", "族人")), spawn_g, vis.tex_idle, vis.tex_work, vis.tex_carry, vis.tint, bool(vis.prodigy), _next_unit_uid)
		nu.sync_from_resident(r, vis.tex_idle, vis.tex_work, vis.tex_carry, vis.tint, bool(vis.prodigy), String(vis.role))
		_next_unit_uid += 1
		spawn_idx += 1
		ysort_root.add_child(nu)
		_unit_nodes.append(nu)
		newly_spawned.append(nu)

	for nu in newly_spawned:
		if is_instance_valid(nu) and nu.state == WorldUnitScript.State.IDLE:
			nu.try_auto_assign()
	_syncing_eco_units = false

	minimap_updated.emit()


# ==================== WILD BEASTS & DYNAMIC CAVES ====================

func _sync_custom_veins() -> void:
	for v in GameState.custom_veins:
		_on_custom_vein_spawned(v)


func _on_custom_vein_spawned(v: Dictionary) -> void:
	if v.is_empty():
		return
	var ruid := int(v.get("uid", -1))
	var gp: Vector2i = v.get("grid_pos", valley_center + Vector2i(7, -5))
	if ruid < 0 or not is_in_bounds(gp):
		return
	var rn := v.duplicate(true)
	rn["label"] = v.name
	if GameState.modified_resources.has(gp):
		var m: Dictionary = GameState.modified_resources[gp]
		rn["amount"] = int(m.get("amount", rn.amount))
		rn["depleted"] = bool(m.get("depleted", false))
	_res_by_uid[ruid] = rn
	_res_by_grid[gp] = rn
	_pathfinder.invalidate_cell(gp)
	if not _resource_prop_nodes.has(ruid) or not is_instance_valid(_resource_prop_nodes[ruid]):
		var root := Node2D.new()
		root.name = "Prop_%d" % ruid
		root.position = grid_to_world_elevated(gp)
		var sp := Sprite2D.new()
		sp.name = "Sprite"
		sp.centered = true
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(sp)
		var tag := Label.new()
		tag.name = "VeinTag"
		tag.text = "【%s】" % String(rn.get("name", "太古灵石矿母"))
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.add_theme_font_override("font", _cn_font)
		tag.add_theme_font_size_override("font_size", 10)
		tag.add_theme_color_override("font_color", Color("#ffd866"))
		tag.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.94))
		tag.add_theme_constant_override("outline_size", 2)
		tag.position = Vector2(-70.0, -48.0)
		tag.custom_minimum_size = Vector2(140.0, 16.0)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(tag)
		ysort_root.add_child(root)
		_resource_prop_nodes[ruid] = root
		_pop_node(root)
	_update_resource_prop_visual(rn)
	minimap_updated.emit()


func _spawn_wild_beast(tier: int, grid_pos: Vector2i, buid: int, chunk_coord: Vector2i = Vector2i(-1, -1)) -> void:
	if _beast_by_uid.has(buid):
		return
	var bcfg := GameData.get_beast_tier(tier)
	var b_name := String(bcfg.get("name", "荒野妖兽"))
	var spr_key := String(bcfg.get("sprite", "unit_beast_wolf"))
	var base_hp := 120.0 if tier == 1 else (360.0 if tier == 2 else 920.0)
	var brng := RandomNumberGenerator.new()
	brng.seed = int(GameState.world_seed) ^ (buid * 48271)
	var b_types: Array[String] = ["yao", "dragon", "demon", "ghost", "phoenix"]
	var b_blood_type: String = b_types[brng.randi_range(0, b_types.size() - 1)]
	if tier == 3 and brng.randf() < 0.45:
		b_blood_type = "dragon"
	var b_purity: float = snappedf(brng.randf_range(0.10, 0.40) if tier == 1 else (brng.randf_range(0.30, 0.70) if tier == 2 else brng.randf_range(0.60, 1.00)), 0.01)
	var b_stats := GameData.BloodlineData.get_bloodline_stats({"bloodline_type": b_blood_type, "bloodline_purity": b_purity})
	var blood_hp_mult := float(b_stats.get("def_mult", 1.0)) * 0.5 + float(b_stats.get("atk_mult", 1.0)) * 0.5
	var max_hp := snappedf(base_hp * blood_hp_mult, 1.0)
	var wpos := grid_to_world_elevated(grid_pos)
	var actor: Node2D = BeastActorScript.new()
	actor.name = "Beast_%d" % buid
	actor.position = wpos
	actor.visible = GameState.is_cell_visible(grid_pos)
	ysort_root.add_child(actor)

	var entry := {
		"uid": buid,
		"tier": tier,
		"name": b_name,
		"sprite": spr_key,
		"bloodline_type": b_blood_type,
		"bloodline_purity": b_purity,
		"bloodline_tenths": int(b_stats.tenths),
		"bloodline_short": String(b_stats.short),
		"bloodline_tier_name": String(b_stats.tier_name),
		"bloodline_color_hex": String(b_stats.get("color_hex", "#e06d3b")),
		"bloodline_atk_mult": float(b_stats.atk_mult),
		"grid_pos": grid_pos,
		"home_grid": grid_pos,
		"chunk_coord": chunk_coord,
		"world_pos": wpos,
		"hp": max_hp,
		"max_hp": max_hp,
		"wander_timer": _world_rng.randf_range(2.0, 5.5),
		"node": actor,
	}
	actor.call("setup", self, entry)
	actor.add_child(_create_drop_shadow_node(16.0 if tier == 3 else 12.0, 8.0 if tier == 3 else 6.0))
	_pop_node(actor)
	wild_beasts.append(entry)
	_beast_by_uid[buid] = entry


func _step_wild_beasts(delta: float) -> void:
	if not GameState.game_started or GameState.sim_speed <= 0:
		return
	var dt := delta * float(GameState.sim_speed)
	var has_raid := false
	for b in wild_beasts:
		var node_v: Variant = b.get("node", null)
		if not (node_v is Node2D) or not is_instance_valid(node_v):
			continue
		var bn: Node2D = node_v
		var wt := float(b.get("wander_timer", 3.0)) - dt
		if bool(b.get("is_raid", false)):
			has_raid = true
			if wt <= 0.0:
				wt = 0.80
				var target_g: Vector2i = b.get("raid_target_grid", valley_center)
				var cur_g: Vector2i = b.get("grid_pos", valley_center)
				if cur_g.distance_to(Vector2(target_g)) <= 2.8:
					var clash_cd := float(b.get("harass_cd", 0.0)) - 0.80
					if clash_cd <= 0.0:
						b["harass_cd"] = 4.5
						FloatingTextScript.spawn(ysort_root, bn.position + Vector2(0, -48), "山门受袭！", Color("#d14d3a"), 12, 1.3)
						camera.add_trauma(0.18)
						if GameState.has_method("spend_resources"):
							GameState.spend_resources({"grain": 4.0, "silver": 3.0})
					else:
						b["harass_cd"] = clash_cd
				else:
					# March toward sect, preferring road tiles when available
					var best_cand := cur_g
					var best_score := 999999.0
					for oy in range(-1, 2):
						for ox in range(-1, 2):
							if ox == 0 and oy == 0:
								continue
							var cand := cur_g + Vector2i(ox, oy)
							if not is_in_bounds(cand) or is_point_blocked(cand):
								continue
							var d := Vector2(cand).distance_to(Vector2(target_g))
							var road_bonus := -1.35 if GameState.roads.has(cand) else 0.0
							var sc := d + road_bonus
							if sc < best_score:
								best_score = sc
								best_cand = cand
					if best_cand != cur_g:
						b["grid_pos"] = best_cand
						b["home_grid"] = best_cand
						var target_wp := grid_to_world_elevated(best_cand)
						var sp: Sprite2D = bn.get_node_or_null("Sprite")
						if sp:
							sp.flip_h = target_wp.x < bn.position.x
		else:
			var h_cd := maxf(0.0, float(b.get("harass_cd", 0.0)) - dt)
			b["harass_cd"] = h_cd
			if wt <= 0.0:
				wt = _world_rng.randf_range(2.6, 5.2)
				var home: Vector2i = b.home_grid
				var cur_g: Vector2i = b.get("grid_pos", home)
				# Check for outer gatherers within 8.5 tiles to harass
				var prey: WorldUnitScript = null
				var prey_d := 8.5
				if cur_g.distance_to(Vector2(home)) <= 14.0:
					for u in _unit_nodes:
						if not is_instance_valid(u) or u.resident_uid < 0 or u.visitor_uid >= 0 or u.away_months > 0:
							continue
						if not (u.state in [WorldUnitScript.State.MOVING_TO_NODE, WorldUnitScript.State.GATHERING, WorldUnitScript.State.CARRYING_TO_DEPOT]):
							continue
						var ud := Vector2(cur_g).distance_to(Vector2(u.current_grid))
						if ud <= prey_d:
							prey_d = ud
							prey = u
				if prey != null:
					wt = 0.95
					if prey_d <= 1.9 and h_cd <= 0.0:
						b["harass_cd"] = 4.0
						if prey.carry_amount > 0.0:
							prey.carry_amount = maxf(0.0, prey.carry_amount - 2.0)
						prey.fatigue = minf(100.0, prey.fatigue + 6.0)
						FloatingTextScript.spawn(ysort_root, prey.position + Vector2(0, -44), "采集受袭！", Color("#e06d3b"), 11, 1.1)
						if prey.has_method("show_ephemeral_bubble"):
							prey.show_ephemeral_bubble("sick", "野兽袭扰", Color("#e06d3b"), 2.0)
					else:
						var dx := clampi(prey.current_grid.x - cur_g.x, -1, 1)
						var dy := clampi(prey.current_grid.y - cur_g.y, -1, 1)
						var cand_p := cur_g + Vector2i(dx, dy)
						if is_in_bounds(cand_p) and not is_point_blocked(cand_p):
							b["grid_pos"] = cand_p
							var twp := grid_to_world_elevated(cand_p)
							var sp_p: Sprite2D = bn.get_node_or_null("Sprite")
							if sp_p:
								sp_p.flip_h = twp.x < bn.position.x
				else:
					var cand: Vector2i = home + Vector2i(_world_rng.randi_range(-2, 2), _world_rng.randi_range(-2, 2))
					if is_in_bounds(cand) and not is_point_blocked(cand):
						b["grid_pos"] = cand
						var target_wp := grid_to_world_elevated(cand)
						var sp: Sprite2D = bn.get_node_or_null("Sprite")
						if sp:
							sp.flip_h = target_wp.x < bn.position.x
		b["wander_timer"] = wt
		var goal_wp := grid_to_world_elevated(b.grid_pos)
		bn.position = bn.position.lerp(goal_wp, minf(1.0, dt * 2.2))
		b["world_pos"] = bn.position
	if has_raid:
		_raid_warning_flash = fmod(_raid_warning_flash + delta * 4.2, TAU)
	else:
		_raid_warning_flash = 0.0


func _preload_road_textures() -> void:
	var paths := [
		"res://assets/tiles/tile_road_mud.png",
		"res://assets/tiles/tile_road_dirt.png",
		"res://assets/tiles/tile_road_brick.png",
		"res://assets/tiles/tile_road_stone.png",
		"res://assets/tiles/tile_road_spirit.png",
		"res://assets/tiles/tile_road_planned.png",
		"res://assets/props/prop_road_work.png",
		"res://assets/props/fx_tower_bolt.png",
	]
	for p in paths:
		get_road_preview_texture(p)


func get_road_preview_texture(path: String) -> Texture2D:
	if _road_tex_cache.has(path):
		return _road_tex_cache[path]
	var tex: Texture2D = null
	var is_road_tile := path.find("tile_road_") >= 0
	var abs_p := ProjectSettings.globalize_path(path)
	var img := Image.new()
	if FileAccess.file_exists(abs_p) and img.load(abs_p) == OK and not img.is_empty():
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		if (not is_road_tile) or (img.get_pixel(0, 0).a < 0.05 and img.get_pixel(img.get_width() - 1, 0).a < 0.05):
			tex = ImageTexture.create_from_image(img)
	elif ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is Texture2D:
			var r_img := (res as Texture2D).get_image()
			if r_img != null and not r_img.is_empty():
				if (not is_road_tile) or (r_img.get_pixel(0, 0).a < 0.05 and r_img.get_pixel(r_img.get_width() - 1, 0).a < 0.05):
					tex = res as Texture2D
			elif not is_road_tile:
				tex = res as Texture2D
	_road_tex_cache[path] = tex
	return tex


func _step_defense_towers(delta: float) -> void:
	if not GameState.game_started or GameState.sim_speed <= 0:
		return
	var dt := delta * float(GameState.sim_speed)
	fire_defense_towers_step(dt)


func fire_defense_towers_step(dt: float) -> void:
	# Advance active tower bolt projectiles
	if not _active_bolts.is_empty():
		var next_bolts: Array[Dictionary] = []
		for bolt in _active_bolts:
			var sp_v: Variant = bolt.get("sprite", null)
			if not (sp_v is Sprite2D) or not is_instance_valid(sp_v):
				continue
			var sp: Sprite2D = sp_v
			var t := float(bolt.get("t", 0.0)) + dt
			var dur := maxf(0.08, float(bolt.get("dur", 0.18)))
			var prog := clampf(t / dur, 0.0, 1.0)
			var from_p: Vector2 = bolt.get("from", sp.position)
			var to_p: Vector2 = bolt.get("to", sp.position)
			sp.position = from_p.lerp(to_p, prog)
			if prog >= 1.0:
				var buid_hit := int(bolt.get("target_uid", -1))
				if buid_hit > 0 and _beast_by_uid.has(buid_hit):
					damage_wild_beast(buid_hit, float(bolt.get("dmg", 14.0)), to_p)
				sp.queue_free()
			else:
				bolt["t"] = t
				next_bolts.append(bolt)
		_active_bolts = next_bolts

	if wild_beasts.is_empty():
		return

	var bolt_tex := get_road_preview_texture("res://assets/props/fx_tower_bolt.png")
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var cfg := GameData.get_building(String(b.get("id", "")))
		var trange := float(cfg.get("tower_range", 0.0))
		if trange <= 0.0:
			continue
		var buid := int(b.get("uid", -1))
		var cd := maxf(0.0, float(_tower_cooldowns.get(buid, 0.0)) - dt)
		if cd > 0.0:
			_tower_cooldowns[buid] = cd
			continue
		var bg: Vector2i = b.get("grid_pos", valley_center)
		var best_beast: Dictionary = {}
		var best_dist := trange + 0.01
		for beast in wild_beasts:
			var d := Vector2(bg).distance_to(Vector2(beast.get("grid_pos", bg)))
			if d <= best_dist:
				best_dist = d
				best_beast = beast
		if best_beast.is_empty():
			_tower_cooldowns[buid] = 0.0
			continue

		_tower_cooldowns[buid] = 1.35
		var tdmg := float(cfg.get("tower_dmg", 14.0)) * (1.0 + 0.25 * float(maxi(1, int(b.get("level", 1))) - 1))
		var from_w := grid_to_world_elevated(bg) + Vector2(0.0, -48.0)
		var to_w: Vector2 = best_beast.get("world_pos", grid_to_world_elevated(best_beast.get("grid_pos", bg))) + Vector2(0.0, -18.0)
		var bsp := Sprite2D.new()
		bsp.texture = bolt_tex
		bsp.centered = true
		bsp.position = from_w
		bsp.rotation = (to_w - from_w).angle()
		bsp.z_index = 4
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		effects_layer.add_child(bsp)
		AudioManager.play_sfx("sword_slash", -14.0)
		_active_bolts.append({
			"sprite": bsp,
			"from": from_w,
			"to": to_w,
			"t": 0.0,
			"dur": 0.18,
			"target_uid": int(best_beast.get("uid", -1)),
			"dmg": tdmg,
		})


func _on_beast_raid_triggered(raid_info: Dictionary) -> void:
	_active_raid_info = raid_info.duplicate(true)
	_active_raid_beast_uids.clear()
	var beasts_arr: Array = raid_info.get("beasts", [])
	if beasts_arr.is_empty():
		return
	var base_ang := _world_rng.randf_range(0.0, TAU)
	for i in range(beasts_arr.size()):
		var bd: Dictionary = beasts_arr[i]
		var ang := base_ang + float(i) * 0.42
		var rx := valley_center.x + int(round(cos(ang) * 15.0))
		var ry := valley_center.y + int(round(sin(ang) * 15.0))
		var sg := find_adjacent_walkable(Vector2i(clampi(rx, 4, map_size - 5), clampi(ry, 4, map_size - 5)), valley_center)
		var raid_buid := 700000 + _next_unit_uid * 10 + i
		_next_unit_uid += 1
		var tier := int(bd.get("tier", 1))
		_spawn_wild_beast(tier, sg, raid_buid, Vector2i(-99, -99))
		if _beast_by_uid.has(raid_buid):
			var entry: Dictionary = _beast_by_uid[raid_buid]
			var custom_hp := float(bd.get("hp", entry.get("max_hp", 180.0)))
			entry["hp"] = custom_hp
			entry["max_hp"] = custom_hp
			entry["is_raid"] = true
			entry["raid_target_grid"] = valley_center
			entry["wander_timer"] = 0.25
			var bn_v: Variant = entry.get("node", null)
			if bn_v is Node2D and is_instance_valid(bn_v):
				var tag_lbl: Label = (bn_v as Node2D).get_node_or_null("Tag")
				if tag_lbl != null:
					tag_lbl.text = "%s [袭村]" % String(bd.get("name", entry.get("name", "妖兽")))
					tag_lbl.add_theme_color_override("font_color", Color("#d14d3a"))
			_active_raid_beast_uids.append(raid_buid)
	camera.add_trauma(0.45)
	minimap_updated.emit()


func get_wild_beast_by_uid(beast_uid: int) -> Dictionary:
	if _beast_by_uid.has(beast_uid):
		return _beast_by_uid[beast_uid]
	return {}


func _find_beast_at(world_pos: Vector2, click_grid: Vector2i) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 44.0
	for b in wild_beasts:
		if not GameState.is_cell_visible(b.grid_pos):
			continue
		var bpos: Vector2 = b.get("world_pos", grid_to_world_elevated(b.grid_pos))
		var d := world_pos.distance_to(bpos + Vector2(0.0, -18.0))
		if d < best_d or b.grid_pos == click_grid:
			best_d = minf(best_d, d)
			best = b
	return best


func damage_wild_beast(beast_uid: int, dmg: float, _attacker_pos: Vector2 = Vector2.ZERO, _attacker_res_uid: int = -1, _attacker_name: String = "") -> bool:
	var idx := -1
	for i in range(wild_beasts.size()):
		if int(wild_beasts[i].get("uid", -1)) == beast_uid:
			idx = i
			break
	if idx < 0:
		return true

	var b := wild_beasts[idx]
	if _attacker_res_uid >= 0:
		var atk_list: Array = _beast_attackers.get(beast_uid, [])
		if not atk_list.has(_attacker_res_uid):
			atk_list.append(_attacker_res_uid)
			_beast_attackers[beast_uid] = atk_list
	b["hp"] = maxf(0.0, float(b.hp) - dmg)
	var bpos: Vector2 = b.get("world_pos", grid_to_world_elevated(b.grid_pos))
	spawn_gather_burst(bpos + Vector2(0.0, -18.0), "iron")
	FloatingTextScript.spawn(ysort_root, bpos + Vector2(randf_range(-10, 10), -44), "-%d" % int(round(dmg)), Color("#ff8a6b"), 11, 0.85)

	var bn_v: Variant = b.get("node", null)
	if bn_v is Node2D and is_instance_valid(bn_v):
		var bn: Node2D = bn_v
		var hp_fill: ColorRect = bn.get_node_or_null("HpBg/HpFill")
		if hp_fill:
			hp_fill.size.x = 34.0 * clampf(float(b.hp) / maxf(1.0, float(b.max_hp)), 0.0, 1.0)
		var sp: Sprite2D = bn.get_node_or_null("Sprite")
		if sp:
			sp.modulate = Color(1.6, 0.55, 0.55, 1.0)
			var tw := sp.create_tween()
			tw.tween_property(sp, "modulate", Color.WHITE, 0.16)

	if float(b.hp) > 0.0:
		return false

	# Beast slain -> drop loot through GameState.hunt_beast_drop(tier)
	var tier := int(b.tier)
	var was_raid := bool(b.get("is_raid", false))
	var contributors: Array = _beast_attackers.get(beast_uid, []).duplicate()
	_beast_attackers.erase(beast_uid)
	if bn_v is Node and is_instance_valid(bn_v):
		(bn_v as Node).queue_free()
	wild_beasts.remove_at(idx)
	_beast_by_uid.erase(beast_uid)
	if not was_raid:
		_slain_beasts[beast_uid] = 3
	if hover_beast_uid == beast_uid:
		hover_beast_uid = -1

	if was_raid and _active_raid_beast_uids.has(beast_uid):
		_active_raid_beast_uids.erase(beast_uid)
		if _active_raid_beast_uids.is_empty() and not _active_raid_info.is_empty():
			var done_raid := _active_raid_info.duplicate(true)
			_active_raid_info.clear()
			if GameState.has_method("resolve_beast_raid"):
				GameState.resolve_beast_raid(done_raid, true)

	if contributors.size() >= 2:
		var uid_a := int(contributors[0])
		var uid_b := int(contributors[1])
		if GameState.has_method("record_shared_survival"):
			GameState.record_shared_survival(uid_a, uid_b, "共战妖兽")
		for u in _unit_nodes:
			if is_instance_valid(u) and (u.resident_uid == uid_a or u.resident_uid == uid_b):
				u.show_ephemeral_bubble("bond", "【结为生死之交】", Color("#f0cc7a"), 3.2)

	var drops: Dictionary = GameState.hunt_beast_drop(tier)
	var eco_kind := String(b.get("ecology_kind", ""))
	if was_raid or not eco_kind.is_empty():
		var bonus_drops := {
			"beast_blood": 2 if was_raid else 1,
			"spirit_stone": (12 + tier * 6) if was_raid else (4 + tier * 2),
		}
		if tier >= 2 or was_raid:
			var core_k := "demon_core_2" if tier >= 2 else "demon_core_1"
			bonus_drops[core_k] = 1
		if was_raid and _world_rng.randf() < 0.45:
			if GameState.has_method("grant_manual_scrap"):
				GameState.call("grant_manual_scrap")
			else:
				bonus_drops["spirit_jade"] = 1
			FloatingTextScript.spawn(ysort_root, bpos + Vector2(0, -64), "缴获功法残页！", Color("#3ea88e"), 12, 1.5)
		GameState.add_resources(bonus_drops)
	var b_tenths := int(b.get("bloodline_tenths", 1))
	if b_tenths >= 5:
		var bonus_blood := int(b_tenths / 2)
		GameState.add_resources({"beast_blood": bonus_blood})
		drops["beast_blood"] = int(drops.get("beast_blood", 0)) + bonus_blood
	if _attacker_res_uid >= 0 and b_tenths >= 4:
		var slayer_idx := GameState._find_resident_idx(_attacker_res_uid)
		if slayer_idx >= 0 and _world_rng.randf() < (0.18 if b_tenths < 8 else 0.40):
			var sr: Dictionary = GameState.residents[slayer_idx]
			if float(sr.get("bloodline_purity", 0.1)) < float(b.get("bloodline_purity", 0.1)):
				sr["bloodline_purity"] = clampf(float(sr.get("bloodline_purity", 0.1)) + 0.05, 0.10, 1.00)
				sr = GameState.GeneticsSystem.refresh_aptitude_labels(sr)
				GameState.residents[slayer_idx] = sr
				GameState._sync_disciples_projection()
				GameState.residents_changed.emit(GameState.residents)
	var drop_parts: Array[String] = []
	if int(drops.get("demon_core_1", 0)) > 0:
		drop_parts.append("一阶妖丹×%d" % int(drops.demon_core_1))
	if int(drops.get("demon_core_2", 0)) > 0:
		drop_parts.append("二阶妖丹×%d" % int(drops.demon_core_2))
	if int(drops.get("demon_core_3", 0)) > 0:
		drop_parts.append("三阶妖丹×%d" % int(drops.demon_core_3))
	if int(drops.get("beast_blood", 0)) > 0:
		drop_parts.append("妖血×%d" % int(drops.beast_blood))
	var loot_txt := "斩杀【%s】" % String(b.name)
	if not drop_parts.is_empty():
		loot_txt = "%s · %s" % [loot_txt, " ".join(drop_parts)]
	FloatingTextScript.spawn(ysort_root, bpos + Vector2(0, -52), loot_txt, Color("#f0cc7a"), 13, 1.9)
	spawn_move_ripple(bpos, Color("#f0cc7a"))
	camera.add_trauma(0.16 if tier == 1 else 0.28)
	minimap_updated.emit()
	return true


func get_cave_by_uid(cave_uid: int) -> Dictionary:
	for c in GameState.active_caves:
		if int(c.get("uid", -1)) == cave_uid:
			return c
	return {}


func _sync_caves(caves_arr: Array) -> void:
	var active_ids: Dictionary = {}
	for c in caves_arr:
		if c is Dictionary:
			active_ids[int(c.get("uid", -1))] = c

	for cuid in _cave_nodes.keys():
		if not active_ids.has(cuid):
			var old_n: Variant = _cave_nodes[cuid]
			if old_n is Node and is_instance_valid(old_n):
				(old_n as Node).queue_free()
			_cave_nodes.erase(cuid)
			_cave_grid_map.erase(cuid)

	for cuid in active_ids.keys():
		if _cave_nodes.has(cuid) and is_instance_valid(_cave_nodes[cuid]):
			continue
		var c: Dictionary = active_ids[cuid]
		var gpos: Vector2i = c.grid_pos
		if not is_in_bounds(gpos):
			continue
		_cave_grid_map[cuid] = gpos

		var spr_key := String(c.get("sprite", "site_cave_qi"))
		var col := Color("#3ea88e")
		if "flame" in spr_key:
			col = Color("#e06d3b")
		elif "foundation" in spr_key:
			col = Color("#5aa6e8")
		elif "hidden_sect" in spr_key:
			col = Color("#f0cc7a")

		var root := Node2D.new()
		root.name = "Cave_%d" % cuid
		root.position = grid_to_world_elevated(gpos)
		root.visible = GameState.is_cell_explored(gpos)
		root.add_child(_create_drop_shadow_node(44.0, 18.0))

		var sp := Sprite2D.new()
		sp.texture = _get_sprite_tex(spr_key, col, Vector2i(128, 128))
		sp.centered = true
		sp.offset = _tex_base_offset(sp.texture, 128.0)
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(sp)

		var lbl := Label.new()
		lbl.name = "Tag"
		lbl.text = "%s\n[%s]" % [String(c.get("name", "洞府")), String(c.get("tier_label", "机缘"))]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", _cn_font)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", col)
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.position = Vector2(-72.0, -116.0)
		lbl.custom_minimum_size = Vector2(144.0, 32.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(lbl)

		ysort_root.add_child(root)
		_pop_node(root)
		_cave_nodes[cuid] = root

	minimap_updated.emit()


func _find_cave_at(world_pos: Vector2, click_grid: Vector2i) -> Dictionary:
	for c in GameState.active_caves:
		var cuid := int(c.get("uid", -1))
		var gpos: Vector2i = _cave_grid_map.get(cuid, c.get("grid_pos", Vector2i(-100, -100)))
		if not GameState.is_cell_explored(gpos):
			continue
		var wpos := grid_to_world_elevated(gpos)
		if world_pos.distance_to(wpos + Vector2(0.0, -28.0)) <= 54.0 or (absi(gpos.x - click_grid.x) + absi(gpos.y - click_grid.y) <= 1):
			return c
	return {}


func _apply_season_atmosphere(season: String, animate: bool) -> void:
	_current_season = season
	var ground_tint := Color(1.00, 1.02, 0.99, 1.0)
	var decal_tint := Color(1.00, 1.02, 0.99, 1.0)
	var mote_tint := Color(0.86, 0.96, 0.72, 0.44)
	match season:
		"夏":
			ground_tint = Color(1.03, 1.01, 0.94, 1.0)
			decal_tint = Color(1.03, 1.01, 0.95, 1.0)
			mote_tint = Color(0.96, 0.90, 0.62, 0.46)
		"秋":
			ground_tint = Color(1.05, 0.97, 0.88, 1.0)
			decal_tint = Color(1.06, 0.95, 0.85, 1.0)
			mote_tint = Color(0.95, 0.76, 0.45, 0.46)
		"冬":
			ground_tint = Color(0.92, 0.97, 1.05, 1.0)
			decal_tint = Color(0.92, 0.96, 1.04, 1.0)
			mote_tint = Color(0.90, 0.95, 1.00, 0.56)

	if _season_tween and _season_tween.is_valid():
		_season_tween.kill()
	if animate and is_inside_tree():
		_season_tween = create_tween()
		_season_tween.set_parallel(true)
		_season_tween.tween_property(ground_layer, "modulate", ground_tint, 1.4)
		_season_tween.tween_property(decal_layer, "modulate", decal_tint, 1.4)
		if ambient_motes:
			_season_tween.tween_property(ambient_motes, "color", mote_tint, 1.4)
	else:
		if ground_layer:
			ground_layer.modulate = ground_tint
		if decal_layer:
			decal_layer.modulate = decal_tint
		if ambient_motes:
			ambient_motes.color = mote_tint


# ==================== GAMESTATE HANDLERS ====================

func _on_resources_changed(_r: Dictionary) -> void:
	_emit_selection_changed()


func _on_residents_changed(_residents: Array) -> void:
	_queue_eco_sync()


func _on_caves_changed(caves: Array) -> void:
	_sync_caves(caves)


func _on_calendar_changed(_year: int, _month: int, season: String, _progress: float) -> void:
	if season != _current_season:
		_apply_season_atmosphere(season, true)


func find_nearest_beast_in_range(from_grid: Vector2i, max_tiles: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_tiles + 0.01
	for b in wild_beasts:
		var bg: Vector2i = b.grid_pos
		var d := from_grid.distance_to(Vector2(bg))
		if d <= best_d:
			best_d = d
			best = b
	return best


func find_cultivator_order_spot(order_type: String, near_grid: Vector2i) -> Vector2i:
	var preferred_ids: Array[String] = []
	var allow_sect_camp := false
	match order_type:
		"meditate":
			preferred_ids = ["spirit_array", "immortal_abode", "sect_main_hall"]
			allow_sect_camp = true
		"seclude":
			preferred_ids = ["immortal_abode", "sect_main_hall", "spirit_array"]
		"study":
			preferred_ids = ["scripture_tower", "ancestral_hall", "training"]
		"brew":
			preferred_ids = ["alchemy_pavilion", "cave_flame_chamber", "sect_pill_sanctuary"]
		"craft":
			preferred_ids = ["talisman_hall", "smithy", "demon_forge", "yellow_spring_forge"]
		_:
			return Vector2i(-1, -1)

	var best_pos := Vector2i(-1, -1)
	var best_d := 999999
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		if bid in preferred_ids:
			var bp: Vector2i = b.grid_pos
			var d := absi(bp.x - near_grid.x) + absi(bp.y - near_grid.y)
			if d < best_d:
				best_d = d
				best_pos = bp
	if allow_sect_camp:
		for sect in GameState.affiliated_sects:
			var cg: Vector2i = sect.get("camp_grid", Vector2i(-1, -1))
			if cg.x >= 0:
				var d := absi(cg.x - near_grid.x) + absi(cg.y - near_grid.y)
				if d < best_d:
					best_d = d
					best_pos = cg
	if best_pos.x >= 0:
		return find_adjacent_walkable(best_pos, near_grid)
	return Vector2i(-1, -1)


func find_rest_spot(near_grid: Vector2i) -> Vector2i:
	var preferred_ids := [
		"village_teahouse", "town_theater", "city_bathhouse", "city_tavern",
		"cave_dao_pavilion", "sect_spirit_spring", "town_inn", "city_cultivator_inn",
		"gentry_manor", "immortal_abode", "courtyard", "hut"
	]
	var best_pos := Vector2i(-1, -1)
	var best_score := 999999
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		var prio := preferred_ids.find(bid)
		if prio < 0:
			continue
		var bp: Vector2i = b.grid_pos
		var d := absi(bp.x - near_grid.x) + absi(bp.y - near_grid.y)
		var score := d + (0 if prio < 6 else 18)
		if score < best_score:
			best_score = score
			best_pos = bp
	if best_pos.x >= 0:
		return find_adjacent_walkable(best_pos, near_grid)
	return find_adjacent_walkable(valley_center, near_grid)


func find_sick_rest_spot(near_grid: Vector2i) -> Vector2i:
	var preferred_ids := [
		"village_clinic", "town_clinic", "city_hospital", "alchemy_pavilion",
		"immortal_abode", "courtyard", "hut"
	]
	var best_pos := Vector2i(-1, -1)
	var best_score := 999999
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		var prio := preferred_ids.find(bid)
		if prio < 0:
			continue
		var bp: Vector2i = b.grid_pos
		var d := absi(bp.x - near_grid.x) + absi(bp.y - near_grid.y)
		var score := d + (0 if prio < 4 else 24)
		if score < best_score:
			best_score = score
			best_pos = bp
	if best_pos.x >= 0:
		return find_adjacent_walkable(best_pos, near_grid)
	return find_adjacent_walkable(valley_center, near_grid)


func find_nearest_warm_spot(near_grid: Vector2i) -> Vector2i:
	var best_pos := Vector2i(-1, -1)
	var best_score := 999999
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		var cfg := GameData.get_building(bid)
		var is_heater := int(cfg.get("heat_radius", 0)) > 0 and bool(b.get("heating_active", false))
		var is_warm_house := String(cfg.get("category", "")) == "housing" or bid in ["village_kiln", "village_smithy", "city_bathhouse", "alchemy_pavilion"]
		if not is_heater and not is_warm_house:
			continue
		var bp: Vector2i = b.grid_pos
		var d := absi(bp.x - near_grid.x) + absi(bp.y - near_grid.y)
		var score := d + (0 if is_heater else 12)
		if score < best_score:
			best_score = score
			best_pos = bp
	if best_pos.x >= 0:
		return find_adjacent_walkable(best_pos, near_grid)
	return find_adjacent_walkable(valley_center, near_grid)


func find_nearest_sick_unit(near_grid: Vector2i) -> WorldUnit:
	var best_u: WorldUnit = null
	var best_d := 999999
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0 or u.away_months > 0:
			continue
		if u.ai_settlement_uid >= 0 or u.visitor_uid >= 0:
			continue
		if u.health_state != "sick":
			continue
		var d := absi(u.current_grid.x - near_grid.x) + absi(u.current_grid.y - near_grid.y)
		if d < best_d:
			best_d = d
			best_u = u
	return best_u


func command_resident_rest(res_uid: int) -> bool:
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid == res_uid and u.away_months <= 0:
			u.command_rest()
			_spawn_unit_popup(u.position + Vector2(0.0, -42.0), "前去歇息", Color("#f0cc7a"))
			_emit_selection_changed()
			return true
	return false


func _spawn_unit_popup(wpos: Vector2, txt: String, col: Color = Color("#f0cc7a")) -> void:
	if ysort_root == null or not is_instance_valid(ysort_root):
		return
	FloatingTextScript.spawn(ysort_root, wpos, txt, col, 13, 1.5)


func _sync_visitors() -> void:
	var pending: Array = GameState.pending_visitors
	var active_v_by_uid: Dictionary = {}
	for v in pending:
		if v is Dictionary:
			var vuid := int(v.get("uid", -1))
			if vuid >= 0:
				active_v_by_uid[vuid] = v

	var kept: Array[WorldUnitScript] = []
	var existing_v_uids: Dictionary = {}
	for u in _unit_nodes:
		if not is_instance_valid(u):
			continue
		if u.visitor_uid >= 0:
			if active_v_by_uid.has(u.visitor_uid):
				kept.append(u)
				existing_v_uids[u.visitor_uid] = u
				var vdata: Dictionary = active_v_by_uid[u.visitor_uid]
				u.visitor_data = vdata.duplicate(true)
				u.unit_name = String(vdata.get("name", u.unit_name))
				u._update_label()
			else:
				_selected_unit_uids.erase(u.uid)
				u.queue_free()
		else:
			kept.append(u)
	_unit_nodes = kept

	var anchor := valley_center + Vector2i(3, 2)
	for b in GameState.buildings:
		var bid := String(b.get("id", ""))
		if bid in ["city_cultivator_inn", "town_inn", "sect_main_hall"]:
			anchor = b.grid_pos
			break

	var tex_v := _get_sprite_tex("unit_wandering_cultivator", Color("#3ea88e"), Vector2i(64, 64))
	var v_idx := 0
	for vuid_v in active_v_by_uid.keys():
		var vuid := int(vuid_v)
		if existing_v_uids.has(vuid):
			continue
		var vdata: Dictionary = active_v_by_uid[vuid]
		var spawn_g := find_adjacent_walkable(anchor + Vector2i((v_idx % 3) - 1, 1 + v_idx / 3), valley_center)
		var vu := WorldUnitScript.new()
		var vname := String(vdata.get("name", "云游散修"))
		var rdata := GameData.get_realm(String(vdata.get("realm", "mortal")))
		var r_order := int(rdata.get("order", 0))
		vu.setup(self, _next_unit_uid, "visitor", vname, spawn_g, tex_v, tex_v, tex_v, Color("#3ea88e"), r_order >= 2, _next_unit_uid)
		vu.visitor_uid = vuid
		vu.visitor_data = vdata.duplicate(true)
		vu.realm_order = r_order
		vu._is_cultivator = r_order >= 1
		vu.mood = float(vdata.get("mood", 74.0))
		vu.fatigue = float(vdata.get("fatigue", 15.0))
		vu.charm = int(vdata.get("charm", 55))
		vu.personality = String(vdata.get("personality", "diligent"))
		vu._update_label()
		_next_unit_uid += 1
		v_idx += 1
		ysort_root.add_child(vu)
		_unit_nodes.append(vu)


func _on_visitors_changed(_visitors: Array) -> void:
	_sync_visitors()
	minimap_updated.emit()


func _on_family_event(event_type: String, text: String) -> void:
	if event_type != "marriage":
		return
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0 or u.away_months > 0:
			continue
		if not u.unit_name.is_empty() and text.find(u.unit_name) >= 0:
			u.show_ephemeral_bubble("love", "喜结良缘♥", Color("#f58ea8"), 3.6)


func _on_auto_settings_changed(_settings: Dictionary) -> void:
	_queue_eco_sync()


func _pick_cave_explorer(cave_grid: Vector2i) -> WorldUnitScript:
	var sel := _get_selected_unit_nodes()
	if not sel.is_empty():
		var best_sel: WorldUnitScript = sel[0]
		for u in sel:
			if u._is_cultivator and (not best_sel._is_cultivator or u.realm_order > best_sel.realm_order):
				best_sel = u
		return best_sel

	var best_cult: WorldUnitScript = null
	var best_score := -99999.0
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0:
			continue
		var sc := float(u.realm_order) * 100.0 - u.current_grid.distance_to(Vector2(cave_grid))
		if u._is_cultivator:
			sc += 500.0
		if sc > best_score:
			best_score = sc
			best_cult = u
	return best_cult


func _on_cave_dispatch_requested(cave_uid: int, explorer_uid: int) -> void:
	var cgrid: Vector2i = _cave_grid_map.get(cave_uid, Vector2i(-1, -1))
	var cname := "古修洞府"
	for c in GameState.active_caves:
		if int(c.get("uid", -1)) == cave_uid:
			cname = String(c.get("name", cname))
			break
	if cgrid.x < 0:
		GameState.arrive_at_cave(cave_uid, explorer_uid)
		return
	var explorer: WorldUnitScript = null
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid == explorer_uid:
			explorer = u
			break
	if explorer == null:
		explorer = _pick_cave_explorer(cgrid)
	if explorer != null:
		var dist_m := int(round(explorer.current_grid.distance_to(Vector2(cgrid)) * 10.0))
		GameState.active_cave_dispatches[cave_uid] = {
			"explorer_uid": explorer.resident_uid,
			"explorer_name": explorer.unit_name,
			"status": "traveling",
			"dist_m": dist_m,
		}
		explorer.command_explore_cave(cave_uid, cgrid)
		spawn_move_ripple(grid_to_world_elevated(cgrid), Color("#3ea88e"))
		FloatingTextScript.spawn(ysort_root, explorer.position + Vector2(0, -34), "%s 已出发（距%d米）" % [explorer.unit_name, dist_m], Color("#3ea88e"), 13, 1.4)
		GameState.log_message.emit("【洞府启程】%s 已出发前往【%s】（距目标 %d 米）" % [explorer.unit_name, cname, dist_m], "jade")
	else:
		GameState.arrive_at_cave(cave_uid, explorer_uid)


func _on_cave_return_requested(explorer_uid: int) -> void:
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid == explorer_uid:
			u.command_return_to_sect()
			FloatingTextScript.spawn(ysort_root, u.position + Vector2(0, -34), "御剑归宗" if u._is_cultivator else "启程归宗", Color("#e5c16c"), 13, 1.3)
			return


func _find_camp_tile(idx: int) -> Vector2i:
	var base_angles := [0.65, -2.35, -0.75, 2.35]
	var ang: float = base_angles[idx % base_angles.size()]
	for radius in [9, 10, 11, 8, 12]:
		var gx := valley_center.x + int(round(cos(ang) * float(radius)))
		var gy := valley_center.y + int(round(sin(ang) * float(radius)))
		var cand := Vector2i(clampi(gx, 4, map_size - 5), clampi(gy, 4, map_size - 5))
		if not is_point_blocked(cand):
			return cand
		var adj := find_adjacent_walkable(cand, valley_center)
		if is_in_bounds(adj) and not is_point_blocked(adj):
			return adj
	return find_adjacent_walkable(valley_center + Vector2i(8, -6), valley_center)


func _sync_affiliated_sect_camps() -> void:
	var active_sects: Dictionary = {}
	var idx := 0
	for s in GameState.affiliated_sects:
		if not (s is Dictionary):
			continue
		var sid := String(s.get("id", ""))
		if sid.is_empty():
			continue
		active_sects[sid] = s
		var cg: Vector2i = s.get("camp_grid", Vector2i(-1, -1))
		if cg.x < 0 or not is_in_bounds(cg) or not is_tile_walkable(cg):
			cg = _find_camp_tile(idx)
			if GameState.has_method("set_sect_camp_grid"):
				GameState.set_sect_camp_grid(sid, cg)
		idx += 1

	# Remove departed/betrayed sect camps
	for old_sid in _sect_camp_nodes.keys():
		if not active_sects.has(old_sid):
			var sc_n: Variant = _sect_camp_nodes[old_sid]
			if sc_n is Node and is_instance_valid(sc_n):
				(sc_n as Node).queue_free()
			_sect_camp_nodes.erase(old_sid)

	# Remove departed sect guards
	var kept_units: Array[WorldUnitScript] = []
	var guard_counts: Dictionary = {}
	for u in _unit_nodes:
		if not is_instance_valid(u):
			continue
		if u.unit_role == "suzerain_guard":
			if active_sects.has(u.sect_id) and not bool(active_sects[u.sect_id].get("guard_retained", false)):
				kept_units.append(u)
				guard_counts[u.sect_id] = int(guard_counts.get(u.sect_id, 0)) + 1
			else:
				_selected_unit_uids.erase(u.uid)
				u.queue_free()
		else:
			kept_units.append(u)
	_unit_nodes = kept_units

	# Spawn camps & 2 suzerain_guard elders for newly affiliated sects
	for sid in active_sects.keys():
		var sect: Dictionary = active_sects[sid]
		var cg: Vector2i = sect.get("camp_grid", valley_center + Vector2i(8, -6))
		if not _sect_camp_nodes.has(sid) or not is_instance_valid(_sect_camp_nodes[sid]):
			var root := Node2D.new()
			root.name = "SectCamp_%s" % sid
			root.position = grid_to_world_elevated(cg)
			root.add_child(_create_drop_shadow_node(54.0, 22.0))

			if ResourceLoader.exists("res://assets/props/fx_bagua_aura.png"):
				var aura := Sprite2D.new()
				aura.texture = load("res://assets/props/fx_bagua_aura.png")
				aura.centered = true
				aura.position = Vector2(0.0, 6.0)
				aura.scale = Vector2(1.45, 1.45)
				aura.modulate = Color(0.243, 0.659, 0.557, 0.58)
				aura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				root.add_child(aura)

			var sp := Sprite2D.new()
			sp.texture = _get_sprite_tex("bldg_suzerain_camp", Color("#3ea88e"), Vector2i(160, 160))
			sp.centered = true
			sp.offset = _tex_base_offset(sp.texture, 160.0)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(sp)

			var lbl := Label.new()
			lbl.name = "Tag"
			lbl.text = "【%s·驻寨行营】" % String(sect.get("name", sid))
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_override("font", _cn_font)
			lbl.add_theme_font_size_override("font_size", 11)
			lbl.add_theme_color_override("font_color", Color("#3ea88e"))
			lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
			lbl.add_theme_constant_override("outline_size", 3)
			lbl.position = Vector2(-84.0, -116.0)
			lbl.custom_minimum_size = Vector2(168.0, 20.0)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(lbl)

			ysort_root.add_child(root)
			_pop_node(root)
			_sect_camp_nodes[sid] = root

		var cur_g_count := int(guard_counts.get(sid, 0))
		var target_guards := 0 if bool(sect.get("guard_retained", false)) else 2
		var guard_order := maxi(2, int(sect.get("guard_realm_order", 3)))
		var g_tex := _get_sprite_tex("unit_suzerain_guard", Color("#3ea88e"), Vector2i(64, 64))
		while cur_g_count < target_guards:
			var sg := find_adjacent_walkable(cg + Vector2i(cur_g_count * 2 - 1, 1), cg)
			var gu := WorldUnitScript.new()
			var g_name := "%s护法" % String(sect.get("name", "上宗")).left(2)
			gu.setup(self, _next_unit_uid, "suzerain_guard", g_name, sg, g_tex, g_tex, g_tex, Color("#3ea88e"), true, _next_unit_uid)
			gu.sect_id = sid
			gu.realm_order = guard_order
			gu._is_cultivator = true
			gu.attack_power = clampf(95.0 * float(guard_order), 120.0, 600.0)
			gu.move_speed = 92.0
			_next_unit_uid += 1
			ysort_root.add_child(gu)
			_unit_nodes.append(gu)
			cur_g_count += 1


func _on_affiliations_changed(_sects: Array) -> void:
	_sync_affiliated_sect_camps()
	minimap_updated.emit()


func _sync_npc_settlements() -> void:
	_rebuild_structure_occupied_cells()
	var active_by_uid: Dictionary = {}
	for s in GameState.npc_settlements:
		if not (s is Dictionary):
			continue
		if String(s.get("stance", "neutral")) == "annexed" or not is_in_bounds(s.grid_pos):
			continue
		var nuid := int(s.get("uid", -1))
		if nuid >= 0:
			active_by_uid[nuid] = s

	for old_uid_v in _npc_settlement_nodes.keys():
		var old_uid := int(old_uid_v)
		if not active_by_uid.has(old_uid):
			var old_n: Variant = _npc_settlement_nodes[old_uid]
			if old_n is Node and is_instance_valid(old_n):
				(old_n as Node).queue_free()
			_npc_settlement_nodes.erase(old_uid)
			var old_sats: Variant = _npc_satellite_nodes.get(old_uid, [])
			if old_sats is Array:
				for sn in (old_sats as Array):
					if sn is Node and is_instance_valid(sn):
						(sn as Node).queue_free()
			_npc_satellite_nodes.erase(old_uid)

	# Count & clean up AI NPC units
	var kept_ai_units: Array[WorldUnitScript] = []
	var ai_counts: Dictionary = {}
	var used_ai_grids: Dictionary = {}
	for u in _unit_nodes:
		if not is_instance_valid(u):
			continue
		if u.ai_settlement_uid >= 0:
			if active_by_uid.has(u.ai_settlement_uid):
				var s_cur: Dictionary = active_by_uid[u.ai_settlement_uid]
				var max_ai := clampi(2 + int(int(s_cur.get("population", 6)) / 6), 2, 6)
				var cnt := int(ai_counts.get(u.ai_settlement_uid, 0))
				if cnt < max_ai:
					kept_ai_units.append(u)
					ai_counts[u.ai_settlement_uid] = cnt + 1
					used_ai_grids[u.current_grid] = true
					u.ai_trade_active = bool(s_cur.get("trade_active", false))
				else:
					u.queue_free()
			else:
				u.queue_free()
		else:
			kept_ai_units.append(u)
			used_ai_grids[u.current_grid] = true
	_unit_nodes = kept_ai_units

	const STANCE_NAMES := {
		"neutral": "中立",
		"friendly": "友好",
		"trade": "通商",
		"vassal": "附庸",
		"hostile": "敌对",
	}
	for nuid_v in active_by_uid.keys():
		var nuid := int(nuid_v)
		var s: Dictionary = active_by_uid[nuid]
		var gp: Vector2i = s.get("grid_pos", valley_center + Vector2i(48, 0))
		var stance := String(s.get("stance", "neutral"))
		var st_col := Color("#3ea88e") if stance in ["friendly", "trade", "vassal"] else (Color("#d14d3a") if stance == "hostile" else Color("#d8ae58"))
		var ai_ring_col := Color("#6dc2d9") if stance in ["friendly", "trade", "vassal"] else (Color("#d14d3a") if stance == "hostile" else Color("#7b93b8"))
		var spr_key := String(s.get("sprite", "bldg_npc_village"))
		var tex := _get_sprite_tex(spr_key, st_col, Vector2i(160, 160))
		var s_name := String(s.get("name", "邻村"))

		var root: Node2D
		var npc_world_pos: Vector2 = grid_to_world_elevated(gp) + Vector2(0.0, float(TILE_H) * 0.5)
		if _npc_settlement_nodes.has(nuid) and is_instance_valid(_npc_settlement_nodes[nuid]):
			root = _npc_settlement_nodes[nuid]
		else:
			root = Node2D.new()
			root.name = "NpcVillage_%d" % nuid
			root.position = npc_world_pos

			var sp := Sprite2D.new()
			sp.name = "Sprite"
			sp.centered = true
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(sp)

			var lbl := Label.new()
			lbl.name = "Tag"
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_override("font", _cn_font)
			lbl.add_theme_font_size_override("font_size", 11)
			lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.94))
			lbl.add_theme_constant_override("outline_size", 3)
			lbl.position = Vector2(-110.0, -118.0)
			lbl.custom_minimum_size = Vector2(220.0, 22.0)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(lbl)

			ysort_root.add_child(root)
			_pop_node(root)
			_npc_settlement_nodes[nuid] = root

		root.position = npc_world_pos
		var stage := String(s.get("contact_stage", "undiscovered"))
		var is_discovered := (stage != "undiscovered") or GameState.is_cell_explored(gp)
		var is_established := (stage == "established")
		root.visible = is_discovered
		root.set_meta("grid_pos", gp)
		root.set_meta("settlement_name", s_name)
		var sp_node: Sprite2D = root.get_node("Sprite")
		sp_node.texture = tex
		sp_node.offset = _building_base_offset(tex, 160.0, true)
		SunShadowSystemScript.attach_cast_shadow(root, tex, sp_node.offset, false, true)

		var tag_node: Label = root.get_node("Tag")
		var stance_cn := String(STANCE_NAMES.get(stance, stance))
		var ai_goal := String(s.get("ai_goal", ""))
		var ai_bs := GameData.BloodlineData.get_bloodline_stats(s)
		var goal_suffix := (" · %s" % ai_goal) if not ai_goal.is_empty() else ""
		if not is_discovered:
			tag_node.text = ""
		elif not is_established:
			tag_node.text = "【%s】已探明 · 未建交（血脉未明）" % s_name
		else:
			tag_node.text = "【%s】%s·%s%d成%s" % [s_name, stance_cn, String(ai_bs.short), int(ai_bs.tenths), goal_suffix]
		tag_node.add_theme_color_override("font_color", st_col if is_established else Color("#d8ae58"))

		# Sync satellite pixel buildings around AI neighbor settlement
		var sat_list: Array = s.get("buildings", [])
		if sat_list.is_empty():
			sat_list = [
				{"id": "hut", "offset": Vector2i(-3, 1)},
				{"id": "brick_house", "offset": Vector2i(-4, -1)},
				{"id": "farm", "offset": Vector2i(3, 1)},
				{"id": "lumber", "offset": Vector2i(0, -3)},
				{"id": "village_granary", "offset": Vector2i(2, -3)},
				{"id": "smithy", "offset": Vector2i(-2, -3)},
				{"id": "village_watchtower", "offset": Vector2i(-3, 4)},
				{"id": "town_archway", "offset": Vector2i(3, 4)},
			]
		var existing_sats: Array = _npc_satellite_nodes.get(nuid, [])
		if existing_sats.size() != sat_list.size():
			for sn in existing_sats:
				if sn is Node and is_instance_valid(sn):
					(sn as Node).queue_free()
			var new_sats: Array[Node2D] = []
			var used_sat_cells: Dictionary = {}
			for mfp in PlacementValidatorScript.get_npc_settlement_footprint(gp):
				used_sat_cells[mfp] = true
			for si in range(sat_list.size()):
				var sbd: Dictionary = sat_list[si]
				var sbid := String(sbd.get("id", "hut"))
				var soff: Vector2i = sbd.get("offset", Vector2i(-3 + si * 3, 2))
				var raw_sgp := Vector2i(clampi(gp.x + soff.x, 3, map_size - 4), clampi(gp.y + soff.y, 3, map_size - 4))
				var s_large := PlacementValidatorScript.is_building_large(sbid)
				var sgp := PlacementValidatorScript.find_clear_settlement_anchor(generator, raw_sgp, map_size, 5, used_sat_cells, 2 if s_large else 1)
				for sfp in PlacementValidatorScript.get_footprint(sbid, sgp):
					used_sat_cells[sfp] = true
				var bcfg := GameData.get_building(sbid)
				var bspr := String(bcfg.get("sprite", "bldg_hut"))
				var btex := _get_sprite_tex(bspr, st_col, Vector2i(160, 160) if s_large else Vector2i(128, 128))
				var sat_root := Node2D.new()
				sat_root.name = "NpcSat_%d_%d" % [nuid, si]
				sat_root.position = grid_to_world_elevated(sgp) + (Vector2(0.0, float(TILE_H) * 0.5) if s_large else Vector2.ZERO)
				sat_root.visible = is_discovered
				var sat_sp := Sprite2D.new()
				sat_sp.texture = btex
				sat_sp.centered = true
				sat_sp.offset = _building_base_offset(btex, 160.0 if s_large else 128.0, s_large)
				sat_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sat_root.add_child(sat_sp)
				SunShadowSystemScript.attach_cast_shadow(sat_root, btex, sat_sp.offset, SunShadowSystemScript.is_flat_ground_building(sbid), s_large)
				ysort_root.add_child(sat_root)
				_pop_node(sat_root)
				new_sats.append(sat_root)
			_npc_satellite_nodes[nuid] = new_sats

		for sn in _npc_satellite_nodes.get(nuid, []):
			if sn is Node2D and is_instance_valid(sn):
				(sn as Node2D).visible = is_discovered

		# Spawn living AI NPCs for this settlement (hidden until village discovered)
		var target_ai := clampi(2 + int(int(s.get("population", 6)) / 6), 2, 6)
		var cur_ai := int(ai_counts.get(nuid, 0))
		for au_ex in _unit_nodes:
			if is_instance_valid(au_ex) and au_ex.ai_settlement_uid == nuid:
				au_ex.visible = is_discovered
		var short_s := s_name.left(2)
		var is_trade := bool(s.get("trade_active", false))
		while cur_ai < target_ai:
			var a_role := "ai_villager"
			var a_spr := "unit_mortal"
			var a_role_cn := "村民"
			if cur_ai % 3 == 1:
				a_role = "ai_guard"
				a_spr = "unit_militia"
				a_role_cn = "乡勇"
			elif cur_ai % 3 == 2:
				a_role = "ai_trader"
				a_spr = "unit_merchant" if is_trade else "unit_mortal_work"
				a_role_cn = "商旅" if is_trade else "农夫"
			var atex := _get_sprite_tex(a_spr, ai_ring_col, Vector2i(40, 48))
			var ag := _pick_unique_spawn_grid(gp + Vector2i((cur_ai % 3) - 1, 1 + cur_ai / 3), used_ai_grids)
			var au := WorldUnitScript.new()
			var aname := "%s%s%d" % [short_s, a_role_cn, cur_ai + 1]
			au.setup(self, _next_unit_uid, a_role, aname, ag, atex, atex, atex, Color.WHITE, false, _next_unit_uid)
			au.village_patrol = cur_ai == 1
			au.ai_settlement_uid = nuid
			au.ai_home_grid = gp
			au.ai_trade_active = is_trade
			au.ai_label_prefix = "[%s·%s]" % [short_s, a_role_cn]
			au._aura_color = ai_ring_col
			au.move_speed = 64.0
			au.visible = is_discovered
			au._change_state(WorldUnitScript.State.PATROL)
			au._update_label()
			_next_unit_uid += 1
			ysort_root.add_child(au)
			_unit_nodes.append(au)
			cur_ai += 1


func _on_npc_settlements_changed(_settlements: Array) -> void:
	_sync_npc_settlements()
	_sync_caravans()


func _on_neighbor_envoy_requested(n_uid: int, resident_uid: int) -> void:
	var target_g := valley_center
	var sname := "邻村"
	for s in GameState.npc_settlements:
		if int(s.get("uid", -1)) == n_uid:
			target_g = s.get("grid_pos", valley_center)
			sname = String(s.get("name", "邻村"))
			break
	var envoy: WorldUnitScript = null
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid == resident_uid:
			envoy = u
			break
	if envoy == null:
		for u in _unit_nodes:
			if is_instance_valid(u) and u.resident_uid >= 0 and u.visitor_uid < 0 and u.ai_settlement_uid < 0 and u.away_months <= 0:
				envoy = u
				break
	if envoy != null:
		envoy.command_envoy_neighbor(n_uid, target_g, sname)
		spawn_move_ripple(envoy.position, Color("#f0cc7a"))
		FloatingTextScript.spawn(ysort_root, envoy.position + Vector2(0, -40), "遣使赴【%s】" % sname, Color("#f0cc7a"), 13, 1.5)
	else:
		GameState.complete_neighbor_first_contact(n_uid, resident_uid)


func focus_envoy_for_neighbor(n_uid: int) -> bool:
	for u in _unit_nodes:
		if is_instance_valid(u) and u.envoy_neighbor_uid == n_uid:
			camera.focus_on(u.position)
			return true
	return false


func _sync_caravans() -> void:
	var trade_buildings: Array[Dictionary] = []
	var max_trade_lv := 0
	for b in GameState.buildings:
		if not GameState.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		if bid in ["market", "sect_guild"]:
			trade_buildings.append(b)
			max_trade_lv = maxi(max_trade_lv, maxi(1, int(b.get("level", 1))))

	var active_partners: Dictionary = {}
	for s in GameState.npc_settlements:
		if not (s is Dictionary):
			continue
		if String(s.get("stance", "neutral")) == "annexed" or not is_in_bounds(s.grid_pos):
			continue
		if not bool(s.get("trade_active", false)):
			continue
		var nuid := int(s.get("uid", -1))
		if nuid >= 0:
			active_partners[nuid] = s

	var per_partner := (2 if max_trade_lv >= 2 else 1) if max_trade_lv > 0 else 0
	var kept: Array[WorldUnitScript] = []
	var counts: Dictionary = {}
	var used_grids: Dictionary = {}
	for u in _unit_nodes:
		if not is_instance_valid(u):
			continue
		if u.unit_role == "caravan":
			var nuid := u.caravan_neighbor_uid
			var cnt := int(counts.get(nuid, 0))
			if per_partner > 0 and active_partners.has(nuid) and cnt < per_partner:
				var home_b: Dictionary = trade_buildings[cnt % trade_buildings.size()]
				u.caravan_home_grid = home_b.get("grid_pos", valley_center)
				u.caravan_target_grid = (active_partners[nuid] as Dictionary).get("grid_pos", valley_center)
				u.caravan_neighbor_name = String((active_partners[nuid] as Dictionary).get("name", "邻村"))
				kept.append(u)
				counts[nuid] = cnt + 1
				used_grids[u.current_grid] = true
			else:
				_selected_unit_uids.erase(u.uid)
				u.queue_free()
		else:
			kept.append(u)
			used_grids[u.current_grid] = true
	_unit_nodes = kept

	if per_partner <= 0 or trade_buildings.is_empty():
		return

	var ctex := _get_sprite_tex("unit_merchant", Color("#f0cc7a"), Vector2i(40, 48))
	for nuid_v in active_partners.keys():
		var nuid := int(nuid_v)
		var s: Dictionary = active_partners[nuid]
		var cur := int(counts.get(nuid, 0))
		while cur < per_partner:
			var home_b: Dictionary = trade_buildings[cur % trade_buildings.size()]
			var home_g: Vector2i = home_b.get("grid_pos", valley_center)
			var sg := _pick_unique_spawn_grid(home_g, used_grids)
			var cu := WorldUnitScript.new()
			var sname := String(s.get("name", "邻村"))
			cu.setup(self, _next_unit_uid, "caravan", "商队%d" % (cur + 1), sg, ctex, ctex, ctex, Color.WHITE, false, _next_unit_uid)
			cu.caravan_neighbor_uid = nuid
			cu.caravan_neighbor_name = sname
			cu.caravan_home_grid = home_g
			cu.caravan_target_grid = s.get("grid_pos", valley_center)
			cu._caravan_heading_to_neighbor = true
			cu.move_speed = 68.0
			cu._change_state(WorldUnitScript.State.PATROL)
			cu._update_label()
			_next_unit_uid += 1
			ysort_root.add_child(cu)
			_unit_nodes.append(cu)
			cur += 1

var _merchant_spawn_timer: float = 14.0

func _try_spawn_passing_merchant() -> void:
	if not GameState.game_started or GameState.sim_speed <= 0:
		return
	for u in _unit_nodes:
		if is_instance_valid(u) and u.unit_role == "merchant":
			return
	var orders: Dictionary = GameState.get_trade_stall_orders() if GameState.has_method("get_trade_stall_orders") else {}
	var any_enabled := false
	for rk in orders.keys():
		if bool((orders[rk] as Dictionary).get("enabled", false)):
			any_enabled = true
			break
	if not any_enabled:
		return
	var shop_b: Dictionary = {}
	for b in GameState.buildings:
		if GameState.is_building_operational(b) and String(b.get("id", "")) in ["sect_guild", "market"]:
			shop_b = b
			if String(b.get("id", "")) == "sect_guild":
				break
	if shop_b.is_empty():
		return
	var shop_g: Vector2i = shop_b.get("grid_pos", valley_center)
	var ang: float = GameState.rng.randf_range(0.0, TAU)
	var spawn_cand := Vector2i(
		clampi(shop_g.x + int(round(cos(ang) * 24.0)), 4, map_size - 5),
		clampi(shop_g.y + int(round(sin(ang) * 24.0)), 4, map_size - 5)
	)
	var sg := find_adjacent_walkable(spawn_cand, shop_g)
	var mtex := _get_sprite_tex("unit_merchant", Color("#f0cc7a"), Vector2i(40, 48))
	var mu := WorldUnitScript.new()
	mu.setup(self, _next_unit_uid, "merchant", "云游行商", sg, mtex, mtex, mtex, Color.WHITE, false, _next_unit_uid)
	mu.merchant_target_buid = int(shop_b.get("uid", -1))
	mu.merchant_home_grid = shop_g
	mu.merchant_exit_grid = sg
	mu.move_speed = 70.0
	mu._change_state(WorldUnitScript.State.PATROL)
	mu._update_label()
	_next_unit_uid += 1
	ysort_root.add_child(mu)
	_unit_nodes.append(mu)


func _sync_ecology_camps() -> void:
	var era := int(GameState.current_era)
	var desired: Array[Dictionary] = []
	var den_specs := [
		{"id": "den_1", "kind": "beast_den", "name": "野狼巢穴", "ang": 0.65, "dist": 24.0, "tier": 1, "sprite": "unit_beast_wolf"},
		{"id": "den_2", "kind": "beast_den", "name": "山猪林窟", "ang": 2.75, "dist": 27.0, "tier": 1, "sprite": "unit_beast_boar"},
		{"id": "den_3", "kind": "beast_den", "name": "荒原兽穴", "ang": 4.55, "dist": 29.0, "tier": 1, "sprite": "unit_beast_wolf"},
	]
	for ds in den_specs:
		desired.append(ds)
	if era >= 1:
		desired.append({"id": "yao_1", "kind": "yao_territory", "name": "妖兽领地·东谷", "ang": 0.15, "dist": 34.0, "tier": 2, "sprite": "unit_beast_wolf"})
		desired.append({"id": "yao_2", "kind": "yao_territory", "name": "妖兽领地·西岭", "ang": 3.45, "dist": 36.0, "tier": 2, "sprite": "unit_beast_boar"})
	if era >= 2:
		desired.append({"id": "bandit_1", "kind": "bandit_camp", "name": "散修劫寨·黑风崖", "ang": 1.65, "dist": 38.0, "tier": 2, "sprite": "unit_militia"})
		desired.append({"id": "bandit_2", "kind": "bandit_camp", "name": "散修劫寨·断魂坡", "ang": 5.20, "dist": 40.0, "tier": 3, "sprite": "unit_militia"})

	var active_ids: Dictionary = {}
	_ecology_camps.clear()
	for spec in desired:
		var cid := String(spec.id)
		var ang := float(spec.ang)
		var dist := float(spec.dist)
		var raw_g := Vector2i(
			clampi(valley_center.x + int(round(cos(ang) * dist)), 6, map_size - 7),
			clampi(valley_center.y + int(round(sin(ang) * dist)), 6, map_size - 7)
		)
		if not is_in_bounds(raw_g):
			continue
		active_ids[cid] = true
		var cg := find_adjacent_walkable(raw_g, valley_center)
		var camp := {
			"id": cid,
			"kind": String(spec.kind),
			"name": String(spec.name),
			"grid_pos": cg,
			"tier": int(spec.tier),
			"sprite": String(spec.sprite),
		}
		_ecology_camps.append(camp)

		if not _ecology_camp_nodes.has(cid) or not is_instance_valid(_ecology_camp_nodes[cid]):
			var root := Node2D.new()
			root.name = "EcoCamp_%s" % cid
			root.position = grid_to_world_elevated(cg)
			root.add_child(_create_drop_shadow_node(26.0, 11.0))
			var sp := Sprite2D.new()
			var col := Color("#e06d3b") if camp.kind == "beast_den" else (Color("#d14d3a") if camp.kind == "bandit_camp" else Color("#6ec05f"))
			sp.texture = _get_prop_tex("prop_camp_tent" if camp.kind == "bandit_camp" else "prop_cave_portal", col)
			sp.centered = true
			sp.offset = _tex_base_offset(sp.texture, 64.0)
			sp.scale = Vector2(0.72, 0.72)
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			root.add_child(sp)
			var lbl := Label.new()
			lbl.text = "[%s]" % camp.name
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_override("font", _cn_font)
			lbl.add_theme_font_size_override("font_size", 10)
			lbl.add_theme_color_override("font_color", col)
			lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
			lbl.add_theme_constant_override("outline_size", 2)
			lbl.position = Vector2(-80.0, -48.0)
			lbl.custom_minimum_size = Vector2(160.0, 16.0)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(lbl)
			ysort_root.add_child(root)
			_ecology_camp_nodes[cid] = root

		# Ensure beast_den maintains up to 2 wild beasts nearby
		if camp.kind == "beast_den":
			var alive_cnt := 0
			for wb in wild_beasts:
				if String(wb.get("camp_id", "")) == cid:
					alive_cnt += 1
			for bi in range(alive_cnt, 2):
				var buid := 800000 + _next_unit_uid
				_next_unit_uid += 1
				var bg := find_adjacent_walkable(cg + Vector2i(bi * 2 - 1, 1), cg)
				_spawn_wild_beast(1, bg, buid, Vector2i(-99, -99))
				if _beast_by_uid.has(buid):
					var entry: Dictionary = _beast_by_uid[buid]
					entry["camp_id"] = cid
					entry["ecology_kind"] = "beast_den"

	for old_cid in _ecology_camp_nodes.keys():
		if not active_ids.has(old_cid):
			var old_n: Variant = _ecology_camp_nodes[old_cid]
			if old_n is Node and is_instance_valid(old_n):
				(old_n as Node).queue_free()
			_ecology_camp_nodes.erase(old_cid)


func _launch_ecology_raid(camp: Dictionary) -> void:
	var cg: Vector2i = camp.get("grid_pos", valley_center)
	var kind := String(camp.get("kind", "yao_territory"))
	var tier := int(camp.get("tier", 2))
	var cnt := 3 if kind == "bandit_camp" else 2
	for i in range(cnt):
		var buid := 850000 + _next_unit_uid
		_next_unit_uid += 1
		var sg := find_adjacent_walkable(cg + Vector2i(i - 1, 1), cg)
		_spawn_wild_beast(tier, sg, buid, Vector2i(-99, -99))
		if _beast_by_uid.has(buid):
			var entry: Dictionary = _beast_by_uid[buid]
			entry["is_raid"] = true
			entry["raid_target_grid"] = valley_center
			entry["ecology_kind"] = kind
			entry["wander_timer"] = 0.25
			if kind == "bandit_camp":
				entry["name"] = "劫掠散修"
			var bn_v: Variant = entry.get("node", null)
			if bn_v is Node2D and is_instance_valid(bn_v):
				var tag_lbl: Label = (bn_v as Node2D).get_node_or_null("Tag")
				if tag_lbl != null:
					tag_lbl.text = "%s [沿路袭宗]" % String(entry.get("name", "妖兽"))
					tag_lbl.add_theme_color_override("font_color", Color("#d14d3a"))
	if GameState.has_signal("log_message"):
		GameState.log_message.emit("警报：【%s】派出 %d 名袭扰者正沿道路逼近山门！" % [String(camp.get("name", "荒野营地")), cnt], "warn")
	camera.add_trauma(0.32)
	minimap_updated.emit()
	minimap_updated.emit()


func _on_suzerain_punitive_raid(sect: Dictionary) -> void:
	var s_name := String(sect.get("name", "上宗"))
	var border_g := find_adjacent_walkable(valley_center + Vector2i(-10, -10), valley_center)
	var bpos := grid_to_world_elevated(border_g)
	camera.add_trauma(0.55)
	spawn_move_ripple(bpos, Color("#d14d3a"))
	FloatingTextScript.spawn(ysort_root, bpos + Vector2(0, -48), "警报！【%s】执法讨伐队下山问罪！" % s_name, Color("#d14d3a"), 15, 2.5)
	if combat_controller and not combat_controller.active:
		var g_ord := maxi(2, int(sect.get("guard_realm_order", 3)))
		combat_controller.start_combat("punitive_%s" % String(sect.get("id", "sect")), {
			"name": "%s执法讨伐" % s_name,
			"terrain": "spirit_peak",
			"recommended_power": float(g_ord) * 380.0,
			"guardian": "%s·执法长老" % s_name,
			"enemy_realm": "jindan" if g_ord >= 4 else "zhuji",
		})


func _on_resident_order_changed(uid_res: int, order: String) -> void:
	for u in _unit_nodes:
		if is_instance_valid(u) and u.resident_uid == uid_res:
			if order == "idle":
				u.stop_orders()
			else:
				u.command_cultivator_order(order, false)
			_emit_selection_changed()
			return


func _on_month_passed(_year: int, _month: int) -> void:
	_sync_ecology_camps()
	if GameState.current_era >= 1 and not _ecology_camps.is_empty():
		_ecology_raid_cooldown_months -= 1
		if _ecology_raid_cooldown_months <= 0:
			var raid_camps: Array[Dictionary] = []
			for c in _ecology_camps:
				var ck := String(c.get("kind", ""))
				if ck == "yao_territory" or (ck == "bandit_camp" and GameState.current_era >= 2):
					raid_camps.append(c)
			if not raid_camps.is_empty():
				var picked: Dictionary = raid_camps[_world_rng.randi_range(0, raid_camps.size() - 1)]
				_launch_ecology_raid(picked)
			_ecology_raid_cooldown_months = _world_rng.randi_range(6, 11)
	if _slain_beasts.is_empty():
		return
	var recovered: Array[int] = []
	for buid_v in _slain_beasts.keys():
		var buid := int(buid_v)
		var rem := int(_slain_beasts[buid]) - 1
		if rem <= 0:
			recovered.append(buid)
		else:
			_slain_beasts[buid] = rem
	for buid in recovered:
		_slain_beasts.erase(buid)
	if not recovered.is_empty():
		for cc in _active_chunk_coords:
			var c: Dictionary = _chunk_cache.get(cc, {})
			for b_info in c.get("beasts", []):
				if recovered.has(int(b_info.uid)) and not _beast_by_uid.has(int(b_info.uid)):
					_spawn_wild_beast(int(b_info.tier), b_info.grid_pos, int(b_info.uid), cc)
		minimap_updated.emit()


func _on_building_placed(b: Dictionary) -> void:
	_rebuild_structure_occupied_cells()
	_spawn_or_update_building_node(b, true)
	_refresh_walls_around(b.grid_pos)
	var is_under := bool(b.get("under_construction", false))
	var ptxt := ("划定工地【%s】" % String(b.name)) if is_under else ("建成【%s】" % String(b.name))
	FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(b.grid_pos) + Vector2(0, -56), ptxt, Color("#f0cc7a"), 13, 1.4)
	_queue_eco_sync()
	if is_under:
		for u in _unit_nodes:
			if is_instance_valid(u) and u.state == WorldUnitScript.State.IDLE and u.resident_uid >= 0 and u.visitor_uid < 0 and not u._is_cultivator:
				u.try_auto_assign()
		_dispatch_nearby_assist_cultivators(b)
	fengshui_layer.queue_redraw()
	minimap_updated.emit()

func _dispatch_nearby_assist_cultivators(b: Dictionary) -> void:
	if not bool(b.get("under_construction", false)):
		return
	var bpos: Vector2 = Vector2(b.get("grid_pos", Vector2i.ZERO))
	var buid := int(b.get("uid", -1))
	if buid < 0:
		return
	for u in _unit_nodes:
		if not is_instance_valid(u) or not u._is_cultivator or not u.auto_assist_build or u._manual_hold:
			continue
		if u.resident_uid < 0 or u.visitor_uid >= 0 or u.health_state != "healthy" or u.away_months > 0:
			continue
		if u.state in [WorldUnitScript.State.BUILDING, WorldUnitScript.State.RESTING, WorldUnitScript.State.SICK_REST, WorldUnitScript.State.MOVING_TO_BEAST, WorldUnitScript.State.HUNTING_BEAST, WorldUnitScript.State.EXPLORING_CAVE]:
			continue
		if u.current_grid.distance_to(bpos) <= 28.0:
			u._snapshot_active_order()
			u.command_build_site(buid, false)


func _on_building_updated(b: Dictionary) -> void:
	var uid := int(b.get("uid", -1))
	var prev_node: Node2D = _building_nodes.get(uid, null)
	var previous_id := String(prev_node.get_meta("footprint_id", "")) if is_instance_valid(prev_node) else ""
	var previous_pos: Vector2i = prev_node.get_meta("footprint_pos", b.get("grid_pos", Vector2i.ZERO)) if is_instance_valid(prev_node) else b.get("grid_pos", Vector2i.ZERO)
	var current_id := String(b.get("id", ""))
	var current_pos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
	var footprint_changed := (not is_instance_valid(prev_node)
			or previous_id != current_id
			or previous_pos != current_pos)
	# Progress and staff updates are frequent. Only transmutation or relocation
	# can change an existing building's footprint.
	if footprint_changed:
		_rebuild_structure_occupied_cells()
	var was_under := bool(prev_node.get_meta("under_construction", false)) if is_instance_valid(prev_node) else false
	var prev_lvl := int(prev_node.get_meta("last_level", 1)) if is_instance_valid(prev_node) else 1
	var now_under := bool(b.get("under_construction", false))
	var now_lvl := maxi(1, int(b.get("level", 1)))
	var finished_now := was_under and not now_under
	var upgraded_now := (not now_under) and now_lvl > prev_lvl

	_spawn_or_update_building_node(b, finished_now or upgraded_now)
	if footprint_changed:
		if previous_id != current_id and GameData.get_building(previous_id).get("wall_connector", false):
			for link in prev_node.get_node("Sprite").get_children():
				if link.name.begins_with("WallJoin_"):
					link.free()
		_refresh_walls_around(previous_pos)
		if previous_pos != current_pos:
			_refresh_walls_around(current_pos)
	if (not was_under) and now_under:
		_dispatch_nearby_assist_cultivators(b)
	if finished_now:
		var fin_txt := ("【%s】升至 %d 星！" % [String(b.name), now_lvl]) if upgraded_now else ("【%s】竣工落成！" % String(b.name))
		FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(b.grid_pos) + Vector2(0, -60), fin_txt, Color("#f0cc7a"), 14, 1.5)
		spawn_move_ripple(grid_to_world_elevated(b.grid_pos), Color("#f0cc7a"))
		_queue_eco_sync()
		_sync_caravans()
		fengshui_layer.queue_redraw()
		minimap_updated.emit()
	elif upgraded_now:
		FloatingTextScript.spawn(ysort_root, grid_to_world_elevated(b.grid_pos) + Vector2(0, -60), "【%s】升至 %d 星！" % [String(b.name), now_lvl], Color("#3ea88e"), 14, 1.5)
		_queue_eco_sync()
		_sync_caravans()
		fengshui_layer.queue_redraw()
	if uid == selected_building_uid:
		building_selected.emit(b)


func _on_building_removed(uid: int, grid_pos: Vector2i) -> void:
	_rebuild_structure_occupied_cells()
	if _building_nodes.has(uid):
		var old_n: Variant = _building_nodes[uid]
		if old_n is Node and is_instance_valid(old_n):
			(old_n as Node).queue_free()
		_building_nodes.erase(uid)
	if hover_building_uid == uid:
		hover_building_uid = -1
	if selected_building_uid == uid:
		select_building(-1)
	var rpos := grid_to_world_elevated(grid_pos)
	spawn_move_ripple(rpos, Color("#d8ae58"))
	FloatingTextScript.spawn(ysort_root, rpos + Vector2(0, -44), "已拆除建筑", Color("#d8ae58"), 13, 1.3)
	_refresh_walls_around(grid_pos)
	_queue_eco_sync()
	_sync_caravans()
	fengshui_layer.queue_redraw()
	minimap_updated.emit()


func _on_roads_changed() -> void:
	_pathfinder.invalidate_roads()
	if road_layer:
		road_layer.queue_redraw()
	for u in _unit_nodes:
		if is_instance_valid(u) and u.state == WorldUnitScript.State.IDLE and u.resident_uid >= 0 and u.visitor_uid < 0 and not u._is_cultivator:
			u.try_auto_assign()
	minimap_updated.emit()


func _on_fengshui_updated(fs: Dictionary) -> void:
	var links: Array = fs.get("links", [])
	if links.size() > _last_link_count:
		for i in range(_last_link_count, links.size()):
			var l: Dictionary = links[i]
			var mid := grid_to_world_elevated(l.from_pos).lerp(grid_to_world_elevated(l.to_pos), 0.5)
			FloatingTextScript.spawn(ysort_root, mid + Vector2(0, -32), "+%d%% %s" % [int(l.bonus_pct), String(l.relation)], Color("#3ea88e"), 13, 1.7)
	_last_link_count = links.size()
	fengshui_layer.queue_redraw()


func _on_disciples_changed(_disciples: Array) -> void:
	_queue_eco_sync()


func _on_era_changed(_new_era: int, _era_info: Dictionary) -> void:
	_queue_eco_sync()
	_sync_ecology_camps()
	camera.add_trauma(0.28)


func _on_dao_changed(_dao_info: Dictionary) -> void:
	_queue_eco_sync()


func _on_combat_finished(site_id_done: String, victory: bool, _rewards: Dictionary) -> void:
	if victory and _site_nodes.has(site_id_done):
		var n: Node2D = _site_nodes[site_id_done]
		if is_instance_valid(n) and n.has_node("Tag"):
			var lbl: Label = n.get_node("Tag")
			lbl.text = "%s [已镇压]" % lbl.text.replace(" [已镇压]", "")
			lbl.add_theme_color_override("font_color", Color("#3ea88e"))


func _on_atmosphere_changed(blood: float, dearth: float) -> void:
	if blood > 0.4 or dearth > 0.4:
		camera.add_trauma(0.45)


func _on_gamestate_blueprint_selected(building_id: String) -> void:
	if build_mode_id != building_id:
		if building_id.is_empty():
			cancel_build_mode()
		else:
			start_build_mode(building_id)


func _on_gamestate_fengshui_toggled(enabled: bool) -> void:
	if fengshui_enabled != enabled:
		set_fengshui_enabled(enabled)


func _on_gamestate_building_selected(b: Dictionary) -> void:
	var uid := int(b.get("uid", -1))
	if uid != selected_building_uid:
		select_building(uid)


func _pop_node(node: Node2D) -> void:
	node.scale = Vector2(1.18, 0.84)
	var tw := node.create_tween()
	tw.tween_property(node, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _create_drop_shadow_node(rx: float, ry: float) -> Node2D:
	var n := Node2D.new()
	n.set_script(_create_shadow_drawer_script())
	n.set("rx", rx)
	n.set("ry", ry)
	return n


func _get_star_visual_script() -> GDScript:
	if _star_visual_script != null:
		return _star_visual_script
	var s := GDScript.new()
	s.source_code = """extends Node2D
var world_map: Node2D = null
var b_level: int = 1
var is_large: bool = false

func _process(_delta: float) -> void:
	if b_level >= 3 and visible:
		queue_redraw()

func _draw() -> void:
	if b_level < 2:
		return
	var rx := 52.0 if is_large else 40.0
	var ry := 22.0 if is_large else 17.0
	if b_level == 2:
		# Jade eave glow + 2-star gold badge
		var eave_y := -42.0 if is_large else -32.0
		var eave_r := 36.0 if is_large else 28.0
		draw_arc(Vector2(0.0, eave_y), eave_r, PI * 1.08, PI * 1.92, 20, Color(0.24, 0.90, 0.70, 0.42), 5.0)
		draw_arc(Vector2(0.0, eave_y + 2.0), eave_r - 3.0, PI * 1.12, PI * 1.88, 18, Color(0.45, 0.98, 0.82, 0.58), 2.0)
		var badge_y := -82.0 if is_large else -66.0
		draw_rect(Rect2(Vector2(-18.0, badge_y - 8.0), Vector2(36.0, 15.0)), Color(0.06, 0.08, 0.10, 0.86), true)
		draw_rect(Rect2(Vector2(-18.0, badge_y - 8.0), Vector2(36.0, 15.0)), Color(0.94, 0.80, 0.48, 0.92), false, 1.2)
		for sx in [-7.0, 7.0]:
			draw_circle(Vector2(sx, badge_y), 3.2, Color("#f0cc7a"))
	elif b_level >= 3:
		# Golden formation ring + aura particles + 3-star gold seal
		var t: float = float(world_map.get("_anim_time")) if world_map != null else 0.0
		var pts := PackedVector2Array()
		for i in range(33):
			var a := float(i) / 32.0 * TAU
			pts.append(Vector2(cos(a) * rx, sin(a) * ry + 4.0))
		draw_polyline(pts, Color(0.98, 0.84, 0.42, 0.78), 2.0)
		for ri in range(8):
			var ra := t * 0.65 + float(ri) * TAU / 8.0
			var rp := Vector2(cos(ra) * (rx + 5.0), sin(ra) * (ry + 3.0) + 4.0)
			draw_circle(rp, 2.2, Color(0.98, 0.88, 0.52, 0.85))
		# Rising aura particles
		for pi in range(6):
			var phase := fmod(t * 0.55 + float(pi) * 0.166, 1.0)
			var ang := float(pi) * 1.047 + t * 0.4
			var px := cos(ang) * (rx * 0.72)
			var py := -phase * (78.0 if is_large else 62.0) + sin(ang) * 8.0
			var pcol := Color(0.98, 0.86, 0.46, (1.0 - phase) * 0.85) if pi % 2 == 0 else Color(0.32, 0.92, 0.74, (1.0 - phase) * 0.80)
			draw_circle(Vector2(px, py), 2.4, pcol)
		# 3-star gold seal
		var seal_y := -88.0 if is_large else -72.0
		draw_circle(Vector2(0.0, seal_y), 14.0, Color(0.08, 0.06, 0.04, 0.88))
		draw_arc(Vector2(0.0, seal_y), 14.0, 0.0, TAU, 16, Color("#f0cc7a"), 1.8)
		for si in range(3):
			var sa := -PI * 0.5 + float(si - 1) * 0.65
			draw_circle(Vector2(cos(sa) * 7.5, seal_y + sin(sa) * 7.5 + 2.0), 2.8, Color("#ffd97d"))
"""
	s.reload()
	_star_visual_script = s
	return _star_visual_script


func _create_shadow_drawer_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
var rx: float = 40.0
var ry: float = 16.0

func _draw() -> void:
	var pts := PackedVector2Array()
	for i in range(20):
		var a := float(i) * TAU / 20.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry + 4.0))
	draw_colored_polygon(pts, Color(0.02, 0.03, 0.05, 0.34))
"""
	s.reload()
	return s



# ==================== TEXTURE LOADING & FALLBACK ====================

func _get_prop_tex(prop_key: String, fallback_col: Color) -> Texture2D:
	var path := "res://assets/props/%s.png" % prop_key
	var sz := Vector2i(80, 96) if ("pine" in prop_key or "bamboo" in prop_key) else (Vector2i(32, 24) if "decal" in prop_key else Vector2i(72, 56))
	return _load_tex_cached(prop_key, path, fallback_col, sz, false)


func _get_sprite_tex(sprite_key: String, fallback_col: Color, fallback_size: Vector2i) -> Texture2D:
	var path := "res://assets/sprites/%s.png" % sprite_key
	return _load_tex_cached(sprite_key, path, fallback_col, fallback_size, false)


func _load_tex_cached(key: String, path: String, fallback_col: Color, fallback_size: Vector2i, is_diamond: bool) -> Texture2D:
	if _textures.has(key):
		return _textures[key]
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is Texture2D:
			_textures[key] = res
			return res
	var fb := _create_fallback_texture(fallback_col, fallback_size, is_diamond)
	_textures[key] = fb
	return fb


func _create_fallback_texture(col: Color, size: Vector2i, is_diamond: bool) -> Texture2D:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if is_diamond:
		var hw := float(size.x) * 0.5
		var hh := float(size.y) * 0.5
		for py in range(size.y):
			for px in range(size.x):
				var dx := absf(float(px) + 0.5 - hw) / hw
				var dy := absf(float(py) + 0.5 - hh) / hh
				if dx + dy <= 1.0:
					img.set_pixel(px, py, col)
	else:
		var pad := maxi(3, size.x / 6)
		for py in range(pad, size.y - 2):
			for px in range(pad, size.x - pad):
				var border := py == pad or py == size.y - 3 or px == pad or px == size.x - pad - 1
				img.set_pixel(px, py, col.lightened(0.2) if border else col)
	return ImageTexture.create_from_image(img)


# ==================== CHUNK RENDER CACHE & GPU CLOUDS ====================

func _extract_rgba8_image(tex: Texture2D, target_size: Vector2i = Vector2i.ZERO) -> Image:
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if target_size.x > 0 and target_size.y > 0 and img.get_size() != target_size:
		img.resize(target_size.x, target_size.y, Image.INTERPOLATE_NEAREST)
	return img


func _preload_chunk_render_assets() -> void:
	_grass_uvs.clear()
	_tile_uvs.clear()
	_atlas_decal_uvs.clear()
	const ATLAS_W := 1024
	const ATLAS_H := 256
	const DECAL_Y := 112
	var atlas_img := Image.create(ATLAS_W, ATLAS_H, false, Image.FORMAT_RGBA8)
	var tile_size := Vector2i(TILE_W, TILE_H)
	var atlas_size := Vector2(atlas_img.get_size())

	var tile_defs := [
		["grass", "tile_grass", Color("#5b9265"), 0, 0],
		["grass", "tile_grass_1", Color("#5b9265"), 1, 0],
		["grass", "tile_grass_2", Color("#5b9265"), 2, 0],
		["grass", "tile_grass_3", Color("#5b9265"), 3, 0],
		["fertile", "tile_fertile", Color("#8b6e47"), 4, 0],
		["fertile", "tile_fertile_1", Color("#8b6e47"), 5, 0],
		["fertile", "tile_fertile_2", Color("#8b6e47"), 6, 0],
		["water", "tile_water", Color("#3a7ca5"), 7, 0],
		["water", "tile_water_1", Color("#3a7ca5"), 8, 0],
		["forest", "tile_forest", Color("#376348"), 9, 0],
		["rock", "tile_rock", Color("#5c6873"), 0, 1],
		["vein", "tile_vein", Color("#3b8a8c"), 1, 1],
		["blood", "tile_blood", Color("#7a3235"), 2, 1],
		["ghost", "tile_ghost", Color("#4e3e6e"), 3, 1],
		["peak", "tile_peak", Color("#6d828c"), 4, 1],
		["path", "tile_path", Color("#8b7355"), 5, 1],
	]
	for td in tile_defs:
		var tkey := String(td[0])
		var fname := String(td[1])
		var fb: Color = td[2]
		var col_i := int(td[3])
		var row_i := int(td[4])
		var tex := _load_tex_cached(fname, "res://assets/tiles/%s.png" % fname, fb, tile_size, true)
		var src := _extract_rgba8_image(tex, tile_size)
		if src == null:
			continue
		var tl := Vector2i(2 + col_i * (TILE_W + 4), 2 + row_i * (TILE_H + 6))
		atlas_img.blit_rect(src, Rect2i(Vector2i.ZERO, tile_size), tl)
		var uvr := Rect2(Vector2(tl) / atlas_size, Vector2(tile_size) / atlas_size)
		if not _tile_uvs.has(tkey):
			_tile_uvs[tkey] = []
		(_tile_uvs[tkey] as Array).append(uvr)
		if tkey == "grass":
			_grass_uvs.append(uvr)

	var dx_cursor := 2
	for prop_k in ["decal_flowers_1", "decal_flowers_2", "decal_grass_tuft"]:
		var dtex := _get_prop_tex(prop_k, Color("#6ec05f"))
		var dsrc := _extract_rgba8_image(dtex)
		if dsrc != null:
			var dsz := dsrc.get_size()
			if dx_cursor + dsz.x + 2 >= ATLAS_W:
				break
			atlas_img.blit_rect(dsrc, Rect2i(Vector2i.ZERO, dsz), Vector2i(dx_cursor, DECAL_Y))
			_atlas_decal_uvs[prop_k] = {
				"uv": Rect2(Vector2(dx_cursor, DECAL_Y) / atlas_size, Vector2(dsz) / atlas_size),
				"size": Vector2(dsz),
			}
			dx_cursor += dsz.x + 4

	_world_atlas_tex = ImageTexture.create_from_image(atlas_img)


func _setup_meadow_materials() -> void:
	_footsteps.resize(8)
	for layer in MeadowLayer.values():
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://assets/shaders/meadow_light.gdshader")
		mat.set_shader_parameter("layer", layer)
		mat.set_shader_parameter("clouds", _cloud_noise_tex)
		_meadow_materials.append(mat)


func _setup_fog_layer() -> void:
	if _fog_layer != null:
		return
	var fog_script := GDScript.new()
	fog_script.source_code = """extends Node2D
var world_map: Node2D
func _draw() -> void:
	if world_map == null:
		return
	var r: Rect2 = world_map.get("_visible_world_rect")
	if r.size.x < 10.0 or r.size.y < 10.0:
		r = Rect2(world_map.grid_to_world(world_map.valley_center) - Vector2(2048, 2048), Vector2(4096, 4096))
	else:
		r = r.grow(420.0)
	draw_rect(r, Color.WHITE, true)
"""
	fog_script.reload()
	_fog_layer = Node2D.new()
	_fog_layer.name = "FogOfWarLayer"
	_fog_layer.z_index = 2500
	_fog_layer.set_script(fog_script)
	_fog_layer.set("world_map", self)
	_fog_mat = ShaderMaterial.new()
	_fog_mat.shader = preload("res://assets/shaders/fog_of_war.gdshader")
	_fog_img = Image.create(FOG_WIN_SIZE, FOG_WIN_SIZE, false, Image.FORMAT_L8)
	_fog_tex = ImageTexture.create_from_image(_fog_img)
	var fog_noise := FastNoiseLite.new()
	fog_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fog_noise.frequency = 0.035
	fog_noise.fractal_octaves = 4
	var cloud_img := fog_noise.get_seamless_image(256, 256)
	_fog_cloud_tex = ImageTexture.create_from_image(cloud_img)
	_fog_mat.set_shader_parameter("fog_mask", _fog_tex)
	_fog_mat.set_shader_parameter("clouds", _fog_cloud_tex)
	_fog_mat.set_shader_parameter("fog_size", float(FOG_WIN_SIZE))
	_fog_mat.set_shader_parameter("tile_w", float(TILE_W))
	_fog_mat.set_shader_parameter("tile_h", float(TILE_H))
	_fog_layer.material = _fog_mat
	add_child(_fog_layer)


func _on_fog_updated() -> void:
	_refresh_fog_window(true)
	_update_entity_fog_visibility()
	_rebuild_minimap_tiles_sync()
	minimap_updated.emit()


func _refresh_fog_vision_now() -> void:
	if GameState.fog_of_war != null and GameState.fog_of_war.all_revealed:
		return
	var sig: int = GameState.buildings.size() * 17
	var sources: Array[Dictionary] = []
	for u in _unit_nodes:
		if not is_instance_valid(u) or u.resident_uid < 0 or u.visitor_uid >= 0 or u.ai_settlement_uid >= 0:
			continue
		var rinfo := GameState.get_resident(u.resident_uid)
		var rad := FogOfWarScript.ENVOY_RADIUS if u.envoy_neighbor_uid >= 0 else (
			FogOfWarScript.MILITIA_RADIUS if String(rinfo.get("job", "")) == "militia" else (
				FogOfWarScript.CULTIVATOR_RADIUS if u._is_cultivator else FogOfWarScript.VILLAGER_RADIUS
			)
		)
		rad = maxi(4, rad + int(GameState.GeneticsSystem.get_mortal_trait_info(rinfo).get("vision_delta", 0)))
		sig = (sig * 31 + u.resident_uid * 7 + u.current_grid.x * 131 + u.current_grid.y * 997 + rad) & 0x3FFFFFFF
		sources.append({"grid_pos": u.current_grid, "radius": rad})
	if sig == _last_vision_sig:
		return
	_last_vision_sig = sig
	GameState.update_fog_vision(sources)


func _refresh_fog_window(force: bool = false) -> void:
	if _fog_mat == null or _fog_img == null or _fog_tex == null or GameState.fog_of_war == null:
		return
	var cam_g := world_to_grid(camera.global_position) if camera else valley_center
	var half_win := FOG_WIN_SIZE / 2
	var desired_origin := Vector2i(cam_g.x - half_win, cam_g.y - half_win)
	var cur_ver: int = GameState.fog_of_war.version
	var shifted := absi(desired_origin.x - _fog_origin_grid.x) >= 12 or absi(desired_origin.y - _fog_origin_grid.y) >= 12
	if not force and not shifted and cur_ver == _last_fog_version:
		if _fog_layer:
			_fog_layer.queue_redraw()
		return
	_fog_origin_grid = desired_origin
	_last_fog_version = cur_ver
	GameState.fog_of_war.fill_window_image(_fog_img, _fog_origin_grid, FOG_WIN_SIZE)
	_fog_tex.update(_fog_img)
	_fog_mat.set_shader_parameter("fog_origin_grid", Vector2(_fog_origin_grid))
	if _fog_layer:
		_fog_layer.queue_redraw()


func _update_entity_fog_visibility() -> void:
	for sid in _site_nodes.keys():
		var snode: Variant = _site_nodes[sid]
		if snode is Node2D and is_instance_valid(snode):
			var sp: Vector2i = generator.hermit_pos if String(sid) == "hermit_temple" else generator.site_positions.get(sid, valley_center)
			(snode as Node2D).visible = GameState.is_cell_explored(sp)
	for cuid in _cave_nodes.keys():
		var cnode: Variant = _cave_nodes[cuid]
		if cnode is Node2D and is_instance_valid(cnode):
			var cpos: Vector2i = _cave_grid_map.get(cuid, valley_center)
			(cnode as Node2D).visible = GameState.is_cell_explored(cpos)
	for cid in _ecology_camp_nodes.keys():
		var ecnode: Variant = _ecology_camp_nodes[cid]
		if ecnode is Node2D and is_instance_valid(ecnode):
			var epos := valley_center
			for c in _ecology_camps:
				if String(c.get("id", "")) == String(cid):
					epos = c.get("grid_pos", valley_center)
					break
			(ecnode as Node2D).visible = GameState.is_cell_explored(epos)
	for ruid in _resource_prop_nodes.keys():
		if _res_by_uid.has(ruid):
			_update_resource_prop_visual(_res_by_uid[ruid])
	for b in wild_beasts:
		var bn: Variant = b.get("node", null)
		if bn is Node2D and is_instance_valid(bn):
			(bn as Node2D).visible = GameState.is_cell_visible(b.get("grid_pos", valley_center))
	for s in GameState.npc_settlements:
		if not (s is Dictionary):
			continue
		var nuid := int(s.get("uid", -1))
		var ngp: Vector2i = s.get("grid_pos", valley_center)
		var is_disc := (String(s.get("contact_stage", "undiscovered")) != "undiscovered") or GameState.is_cell_explored(ngp)
		if _npc_settlement_nodes.has(nuid) and is_instance_valid(_npc_settlement_nodes[nuid]):
			(_npc_settlement_nodes[nuid] as Node2D).visible = is_disc
		for sn in _npc_satellite_nodes.get(nuid, []):
			if sn is Node2D and is_instance_valid(sn):
				(sn as Node2D).visible = is_disc
		for u in _unit_nodes:
			if is_instance_valid(u) and u.ai_settlement_uid == nuid:
				u.visible = is_disc


func _on_meadow_weather(weather: String, _temp: float) -> void:
	var wind := float({"golden_wind": 1.55, "blizzard": 1.9, "spring_rain": 1.25,
		"spirit_rain": 1.3, "heatwave": 0.55, "snow": 0.75}.get(weather, 1.0))
	RenderingServer.global_shader_parameter_set("meadow_wind", wind)
	var overcast := weather in ["spring_rain", "spirit_rain", "cold_overcast", "snow", "blizzard"]
	RenderingServer.global_shader_parameter_set("meadow_sunlight", 0.42 if overcast else 1.0)


func _create_chunk_render_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
var chunk_coord: Vector2i = Vector2i.ZERO
var seed_val: int
var tiles: PackedStringArray
var decals: Array
var atlas_tex: Texture2D
var grass_uvs: Array[Rect2]
var tile_uvs: Dictionary
var atlas_decal_uvs: Dictionary
var _chunk_mesh: ArrayMesh = null

func _push_quad(
	verts: PackedVector2Array, uvs: PackedVector2Array, cols: PackedColorArray, indices: PackedInt32Array,
	p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2,
	u0: Vector2, u1: Vector2, u2: Vector2, u3: Vector2,
	col: Color
) -> void:
	var base := verts.size()
	verts.append(p0)
	verts.append(p1)
	verts.append(p2)
	verts.append(p3)
	uvs.append(u0)
	uvs.append(u1)
	uvs.append(u2)
	uvs.append(u3)
	cols.append(col)
	cols.append(col)
	cols.append(col)
	cols.append(col)
	indices.append(base)
	indices.append(base + 1)
	indices.append(base + 2)
	indices.append(base)
	indices.append(base + 2)
	indices.append(base + 3)

func _build_chunk_mesh() -> void:
	if tiles.size() < 256 or grass_uvs.is_empty() or atlas_tex == null:
		return
	var base_gx: int = chunk_coord.x * 16
	var base_gy: int = chunk_coord.y * 16
	var hw: float = 48.0
	var hh: float = 24.0

	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var indices := PackedInt32Array()

	for idx in tiles.size():
		var tid := tiles[idx]
		if tid.is_empty():
			continue
		var gx := base_gx + idx % 16
		var gy := base_gy + idx / 16
		var p := Vector2(float(gx - gy) * hw, float(gx + gy) * hh)
		var smooth_n := sin(gx * 0.31 + gy * 0.23 + (seed_val % 97)) * cos(gx * 0.19 - gy * 0.29)
		var variants: Array = tile_uvs.get(tid, grass_uvs)
		var variant_idx := floori((smooth_n + 1.0) * 0.5 * variants.size())
		var uv: Rect2 = variants[clampi(variant_idx, 0, variants.size() - 1)]
		var tint_amp := 0.035 if (tid == "grass" or tid == "forest" or tid == "fertile") else 0.015
		var tile_col := Color(1.0 + smooth_n * tint_amp, 1.0 + smooth_n * tint_amp, 1.0 + smooth_n * (tint_amp * 0.8))
		var tl := p - Vector2(hw, hh)
		var br := p + Vector2(hw, hh)
		_push_quad(verts, uvs, cols, indices,
			tl, Vector2(br.x, tl.y), br, Vector2(tl.x, br.y),
			uv.position, Vector2(uv.end.x, uv.position.y), uv.end, Vector2(uv.position.x, uv.end.y),
			tile_col)

	for d in decals:
		var gp: Vector2i = d.grid_pos
		var lx_d: int = gp.x - base_gx
		var ly_d: int = gp.y - base_gy
		if lx_d < 0 or lx_d >= 16 or ly_d < 0 or ly_d >= 16:
			continue
		var dinfo: Variant = atlas_decal_uvs.get(String(d.prop), null)
		if not (dinfo is Dictionary):
			continue
		var dd: Dictionary = dinfo
		var uvd: Rect2 = dd.uv
		var sz: Vector2 = dd.size * float(d.scale)
		var off: Vector2 = d.offset
		# Reuse the cell jitter to vary the silhouette without extra textures.
		if off.x < 0:
			uvd = Rect2(uvd.end.x, uvd.position.y, -uvd.size.x, uvd.size.y)
		sz.x *= 1.0 + off.y * 0.028
		var p := Vector2(float(gp.x - gp.y) * hw, float(gp.x + gp.y) * hh) + off
		var tl := p - Vector2(sz.x * 0.5, sz.y * 0.75)
		var br := tl + sz
		_push_quad(verts, uvs, cols, indices,
			tl, Vector2(br.x, tl.y), br, Vector2(tl.x, br.y),
			uvd.position, Vector2(uvd.end.x, uvd.position.y), uvd.end, Vector2(uvd.position.x, uvd.end.y),
			Color.WHITE)
		# Tag just the top two vertices for the grass shader.
		cols[-4] = Color(0.86 + off.y * 0.016, 0.93 + off.y * 0.008, 1, 0)
		cols[-3] = cols[-4]

	if verts.is_empty():
		return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = indices
	_chunk_mesh = ArrayMesh.new()
	_chunk_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

func _draw() -> void:
	if _chunk_mesh == null:
		_build_chunk_mesh()
	if _chunk_mesh != null and atlas_tex != null:
		draw_mesh(_chunk_mesh, atlas_tex)
"""
	s.reload()
	return s



func _create_road_drawer_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
var world_map: Node2D

func _get_road_tex(path: String) -> Texture2D:
	if world_map == null:
		return null
	return world_map.call("get_road_preview_texture", path)

func _draw() -> void:
	if world_map == null:
		return
	var roads: Dictionary = GameState.roads
	if roads.is_empty():
		return
	var cn_font: Font = world_map.get("_cn_font")
	var planned_tex := _get_road_tex("res://assets/tiles/tile_road_planned.png")
	var work_tex := _get_road_tex("res://assets/props/prop_road_work.png")
	for gp_v in roads.keys():
		var gp: Vector2i = gp_v
		var rd: Dictionary = roads[gp]
		var pos: Vector2 = world_map.call("grid_to_world_elevated", gp)
		if bool(rd.get("under_construction", false)):
			if planned_tex:
				draw_texture(planned_tex, pos - Vector2(48.0, 24.0))
			if work_tex:
				draw_texture(work_tex, pos - Vector2(32.0, 34.0))
			var prog := float(rd.get("progress", 0.0))
			var total := maxf(1.0, float(rd.get("total", 4.0)))
			var ratio := clampf(prog / total, 0.0, 1.0)
			draw_rect(Rect2(pos + Vector2(-20.0, -34.0), Vector2(40.0, 5.0)), Color(0.04, 0.05, 0.08, 0.90))
			draw_rect(Rect2(pos + Vector2(-19.0, -33.0), Vector2(38.0 * ratio, 3.0)), Color("#f0cc7a"))
			if cn_font:
				draw_string(cn_font, pos + Vector2(-36.0, -38.0), "筑路 %.0f/%.0f" % [prog, total], HORIZONTAL_ALIGNMENT_CENTER, 72.0, 9, Color("#f0cc7a"))
		else:
			var rcfg: Dictionary = GameData.get_road_type(String(rd.get("type", "mud")))
			var tname := String(rcfg.get("sprite", "tile_road_mud"))
			var rtex := _get_road_tex("res://assets/tiles/%s.png" % tname)
			if rtex:
				draw_texture(rtex, pos - Vector2(48.0, 24.0))
"""
	s.reload()
	return s



func _create_ghost_drawer_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
const PlacementValidatorScript := preload("res://scripts/world/placement_validator.gd")
var world_map: Node2D

func _draw() -> void:
	if world_map == null:
		return
	var bmode: String = String(world_map.get("build_mode_id"))
	var rmode: String = String(world_map.get("road_mode_type"))
	if bmode.is_empty() and rmode.is_empty():
		return
	var g: Vector2i = world_map.get("hover_grid")
	if not bool(world_map.call("is_in_bounds", g)):
		world_map.call("_show_wall_preview", {})
		return

	var hw: float = 48.0
	var hh: float = 24.0
	var center: Vector2 = world_map.call("grid_to_world_elevated", g)
	var solid: bool = bool(world_map.call("is_point_blocked", g))

	if not rmode.is_empty():
		var rcfg: Dictionary = GameData.get_road_type(rmode)
		var reason := GameState.plot_block_reason(g)
		var ok_road := (not solid) and reason.is_empty() and not rcfg.is_empty() and GameState.current_era >= int(rcfg.get("era", 0))
		var r_fill := Color(0.941, 0.800, 0.478, 0.36) if ok_road else Color(0.820, 0.302, 0.227, 0.45)
		var r_border := Color("#f0cc7a") if ok_road else Color("#d14d3a")
		var r_diamond := PackedVector2Array([
			center + Vector2(0.0, -hh),
			center + Vector2(hw, 0.0),
			center + Vector2(0.0, hh),
			center + Vector2(-hw, 0.0),
		])
		draw_colored_polygon(r_diamond, r_fill)
		draw_polyline(PackedVector2Array([r_diamond[0], r_diamond[1], r_diamond[2], r_diamond[3], r_diamond[0]]), r_border, 2.0)
		var rpath := "res://assets/tiles/%s.png" % String(rcfg.get("sprite", "tile_road_mud"))
		var rtex: Texture2D = world_map.call("get_road_preview_texture", rpath)
		if rtex != null:
			draw_texture(rtex, center - Vector2(48.0, 24.0), Color(1.0, 1.0, 1.0, 0.82))
		var r_lbl := "铺设【%s】· 移速 %.2fx（点/拖铺路，右键取消）" % [String(rcfg.get("name", rmode)), float(rcfg.get("speed_mult", 1.15))]
		if not ok_road:
			r_lbl = "不可铺路：" + (reason if not reason.is_empty() else ("已有聚落" if solid else "纪元未解锁"))
		var cn_font_r: Font = world_map.get("_cn_font")
		if cn_font_r:
			draw_string(cn_font_r, center + Vector2(-140.0, -46.0), r_lbl, HORIZONTAL_ALIGNMENT_CENTER, 280.0, 11, Color("#f0cc7a") if ok_road else Color("#f17a68"))
		return
	var check: Dictionary = PlacementValidatorScript.validate_building_placement(world_map, GameState, bmode, g)
	var fp_list: Array = world_map.call("get_building_footprint", bmode, g)
	var valid: bool = bool(check.get("ok", false))
	var fill_col := Color(0.243, 0.659, 0.557, 0.45) if valid else Color(0.820, 0.302, 0.227, 0.45)
	var border_col := Color("#3ea88e") if valid else Color("#d14d3a")

	var cfg: Dictionary = GameData.get_building(bmode)
	var elem := String(cfg.get("elem", "土"))
	var is_large_g: bool = bool(world_map.call("_is_building_large", bmode))
	var is_wall_g: bool = bool(cfg.get("is_wall", false))
	if not is_wall_g:
		var clear_cells: Array = PlacementValidatorScript.get_clearance_cells(bmode, g, String(cfg.get("sprite", "")))
		var clear_fill := Color(0.243, 0.659, 0.557, 0.10) if valid else Color(0.820, 0.302, 0.227, 0.10)
		var clear_border := Color(0.243, 0.659, 0.557, 0.55) if valid else Color(0.820, 0.302, 0.227, 0.55)
		for cc in clear_cells:
			var cpos: Vector2 = world_map.call("grid_to_world_elevated", cc)
			var cdiamond := PackedVector2Array([
				cpos + Vector2(0.0, -hh),
				cpos + Vector2(hw, 0.0),
				cpos + Vector2(0.0, hh),
				cpos + Vector2(-hw, 0.0),
			])
			draw_colored_polygon(cdiamond, clear_fill)
			draw_polyline(PackedVector2Array([cdiamond[0], cdiamond[1], cdiamond[2], cdiamond[3], cdiamond[0]]), clear_border, 1.2)

	for fp in fp_list:
		var fc: Vector2 = world_map.call("grid_to_world_elevated", fp)
		var diamond := PackedVector2Array([
			fc + Vector2(0.0, -hh),
			fc + Vector2(hw, 0.0),
			fc + Vector2(0.0, hh),
			fc + Vector2(-hw, 0.0),
		])
		draw_colored_polygon(diamond, fill_col)
		draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]), border_col, 2.2)

	if is_wall_g:
		var drag_cells: Array = world_map.get("_wall_drag_cells")
		var is_dragging: bool = drag_cells.size() > 1
		var cell_list: Array = drag_cells.duplicate() if not drag_cells.is_empty() else [g]
		var cost_w: Dictionary = cfg.get("cost", {})
		var cell_set: Dictionary = world_map.call("get_wall_preview_cells", bmode, cell_list)
		world_map.call("_show_wall_preview", cell_set)
		var ok_count := cell_set.size()
		cell_list.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a.x + a.y) < (b.x + b.y))
		var sprite_key_w := String(cfg.get("sprite", ""))
		var w_off: Vector2 = world_map.call("get_wall_sprite_offset", sprite_key_w)
		for c in cell_list:
			var cpos: Vector2 = world_map.call("grid_to_world_elevated", c)
			var cvalid := cell_set.has(c)
			if is_dragging:
				var cdiamond := PackedVector2Array([
					cpos + Vector2(0.0, -hh),
					cpos + Vector2(hw, 0.0),
					cpos + Vector2(0.0, hh),
					cpos + Vector2(-hw, 0.0),
				])
				draw_colored_polygon(cdiamond, Color(0.243, 0.659, 0.557, 0.45) if cvalid else Color(0.820, 0.302, 0.227, 0.45))
				draw_polyline(PackedVector2Array([cdiamond[0], cdiamond[1], cdiamond[2], cdiamond[3], cdiamond[0]]), Color("#3ea88e") if cvalid else Color("#d14d3a"), 2.2)
				if not cvalid:
					continue
			var ctex: Texture2D = world_map.call("get_wall_tex", sprite_key_w, int(world_map.call("get_wall_mask_preview", c, cell_set)))
			if ctex != null:
				draw_texture(ctex, cpos + w_off - Vector2(ctex.get_width(), ctex.get_height()) * 0.5, Color(1.0, 1.0, 1.0, 0.78))
		var cost_parts: Array[String] = []
		var count := ok_count if is_dragging else 1
		for k in cost_w.keys():
			cost_parts.append("%s %d" % [String(GameData.RES_CN_NAMES.get(k, k)), int(cost_w[k]) * count])
		var w_lbl := "%s ×%d · %s" % [String(cfg.get("name", "")), count, " ".join(cost_parts)]
		var segment_defense := float(cfg.get("defense_power", 0.0))
		w_lbl += " · 单段防御 %.0f" % segment_defense
		if ok_count < cell_list.size():
			w_lbl += " · %d 格不可建" % (cell_list.size() - ok_count)
		if not is_dragging:
			w_lbl += " · 按住左键拉线连建，右键取消"
		var cn_font_w: Font = world_map.get("_cn_font")
		if cn_font_w:
			draw_string(cn_font_w, center + Vector2(-160.0, -108.0), w_lbl, HORIZONTAL_ALIGNMENT_CENTER, 320.0, 12, Color("#f0cc7a") if ok_count > 0 else Color("#f17a68"))
		return
	var fb_sz := Vector2i(160, 160) if is_large_g else Vector2i(128, 128)
	var tex: Texture2D = world_map.call("_get_sprite_tex", String(cfg.get("sprite", "bldg_hut")), border_col, fb_sz)
	var base_off: Vector2 = world_map.call("_building_base_offset", tex, float(tex.get_height()) if tex else 128.0, is_large_g)
	var th := float(tex.get_height()) if tex else 128.0
	var tw := float(tex.get_width()) if tex else 128.0
	var anchor_pos: Vector2 = center + (Vector2(0.0, hh) if is_large_g else Vector2.ZERO)
	var flip_h_g: bool = bool(world_map.get("build_mode_flip_h"))
	if flip_h_g:
		draw_set_transform(anchor_pos + base_off, 0.0, Vector2(-1.0, 1.0))
		draw_texture(tex, Vector2(-tw * 0.5, -th * 0.5), Color(1.0, 1.0, 1.0, 0.74))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture(tex, anchor_pos + base_off - Vector2(tw * 0.5, th * 0.5), Color(1.0, 1.0, 1.0, 0.74))

	var hint_lines: Array[String] = []
	for b in GameState.buildings:
		var dist := absi(b.grid_pos.x - g.x) + absi(b.grid_pos.y - g.y)
		if dist > 2:
			continue
		var belem := String(b.get("elem", ""))
		var rel := ""
		if GameData.FengshuiSystem.GENERATES.get(elem, "") == belem:
			rel = "%s->%s" % [elem, belem]
		elif GameData.FengshuiSystem.GENERATES.get(belem, "") == elem:
			rel = "%s->%s" % [belem, elem]
		if not rel.is_empty():
			var bp: Vector2 = world_map.call("grid_to_world_elevated", b.grid_pos)
			bp += Vector2(0.0, -14.0)
			draw_dashed_line(center + Vector2(0.0, -14.0), bp, Color("#f0cc7a"), 2.0, 5.0)
			hint_lines.append(String(GameData.FengshuiSystem.LINK_TEXTS.get(rel, rel)))

	var label_txt := String(cfg.get("name", ""))
	if not valid:
		label_txt = "不可建：" + String(check.get("reason", "条件不足"))
	else:
		if not hint_lines.is_empty():
			label_txt += " · " + hint_lines[0]
		label_txt += " · [R]转向(%s)" % ("镜像" if flip_h_g else "正位")
	var cn_font: Font = world_map.get("_cn_font")
	if cn_font:
		draw_string(cn_font, center + Vector2(-120.0, -108.0), label_txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, 12, Color("#f0cc7a") if valid else Color("#f17a68"))
"""
	s.reload()
	return s



func _create_effects_drawer_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
var world_map: Node2D

func _draw() -> void:
	if world_map == null:
		return
	var particles: Array = world_map.get("_fx_particles")
	for p in particles:
		var prog := clampf(float(p.t) / float(p.dur), 0.0, 1.0)
		var c: Color = p.col
		draw_rect(Rect2(p.pos - Vector2(2, 2), Vector2(4, 4)), Color(c.r, c.g, c.b, 1.0 - prog))

	var ripples: Array = world_map.get("_fx_ripples")
	for r in ripples:
		var prog := clampf(float(r.t) / float(r.dur), 0.0, 1.0)
		var c: Color = r.col
		var rad := lerpf(6.0, 28.0, prog)
		draw_arc(r.pos, rad, 0.0, TAU, 24, Color(c.r, c.g, c.b, (1.0 - prog) * 0.9), 2.0)
"""
	s.reload()
	return s



func _create_screen_overlay_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Control
var world_map: Node2D

func _draw() -> void:
	if world_map == null:
		return
	var rflash := float(world_map.get("_raid_warning_flash"))
	if rflash > 0.0:
		var vp := get_viewport_rect().size
		var alpha := 0.25 + 0.35 * absf(sin(rflash))
		draw_rect(Rect2(Vector2(vp.x - 210.0, 12.0), Vector2(198.0, 198.0)), Color(0.92, 0.22, 0.18, alpha), false, 3.0)
	if bool(world_map.get("_box_active")):
		var p0: Vector2 = world_map.get("_box_start_screen")
		var p1: Vector2 = world_map.get("_box_cur_screen")
		var rect := Rect2(p0, p1 - p0).abs()
		draw_rect(rect, Color(0.243, 0.659, 0.557, 0.18), true)
		draw_rect(rect, Color(0.941, 0.800, 0.478, 0.92), false, 2.0)

	var bmode_empty := String(world_map.get("build_mode_id")).is_empty()
	var cn_font: Font = world_map.get("_cn_font")

	# Clean hover hint for wild beasts
	var buid: int = int(world_map.get("hover_beast_uid"))
	if buid > 0 and bmode_empty:
		var beast: Dictionary = world_map.call("get_wild_beast_by_uid", buid)
		if not beast.is_empty():
			var bwpos: Vector2 = beast.get("world_pos", Vector2.ZERO) + Vector2(0.0, -56.0)
			var bspos: Vector2 = world_map.get_global_transform_with_canvas() * bwpos
			var btip := "%s · 气血 %d/%d · 右键派兵围猎" % [String(beast.name), int(round(float(beast.hp))), int(round(float(beast.max_hp)))]
			var bbox := Rect2(bspos + Vector2(-125.0, -24.0), Vector2(250.0, 22.0))
			draw_rect(bbox, Color(0.047, 0.059, 0.078, 0.90), true)
			draw_rect(bbox, Color(0.878, 0.427, 0.231, 0.90), false, 1.0)
			if cn_font:
				draw_string(cn_font, bspos + Vector2(-120.0, -9.0), btip, HORIZONTAL_ALIGNMENT_CENTER, 240.0, 11, Color("#f0cc7a"))
			return

	# Clean hover hint for dynamic caves
	var cuid: int = int(world_map.get("hover_cave_uid"))
	if cuid > 0 and bmode_empty:
		var cave: Dictionary = world_map.call("get_cave_by_uid", cuid)
		if not cave.is_empty():
			var gmap: Dictionary = world_map.get("_cave_grid_map")
			var cg: Vector2i = gmap.get(cuid, cave.get("grid_pos", Vector2i(36, 30)))
			var cwpos: Vector2 = world_map.call("grid_to_world_elevated", cg) + Vector2(0.0, -90.0)
			var cspos: Vector2 = world_map.get_global_transform_with_canvas() * cwpos
			var ctip := "%s（%s）· 左键探秘寻缘" % [String(cave.name), String(cave.get("tier_label", "洞府"))]
			var cbox := Rect2(cspos + Vector2(-125.0, -24.0), Vector2(250.0, 22.0))
			draw_rect(cbox, Color(0.047, 0.059, 0.078, 0.90), true)
			draw_rect(cbox, Color(0.243, 0.659, 0.557, 0.90), false, 1.0)
			if cn_font:
				draw_string(cn_font, cspos + Vector2(-120.0, -9.0), ctip, HORIZONTAL_ALIGNMENT_CENTER, 240.0, 11, Color("#3ea88e"))
			return

	# Clean hover hint for natural resource nodes
	var ruid: int = int(world_map.get("hover_resource_uid"))
	if ruid > 0 and bmode_empty:
		var rn: Dictionary = world_map.call("get_resource_node_by_uid", ruid)
		if not rn.is_empty() and not bool(rn.get("depleted", false)):
			var wpos: Vector2 = world_map.call("grid_to_world_elevated", rn.grid_pos) + Vector2(0.0, -54.0)
			var spos: Vector2 = world_map.get_global_transform_with_canvas() * wpos
			var action_txt := String({"wood": "伐木", "stone": "采石", "coal": "采煤", "iron": "采矿", "herb": "采药", "spirit_stone": "采灵石", "spirit_jade": "采灵玉"}.get(String(rn.res_type), "采集"))
			var tip := "%s · 剩余 %d · 右键指派%s" % [String(rn.label), int(rn.amount), action_txt]
			var box_rect := Rect2(spos + Vector2(-115.0, -24.0), Vector2(230.0, 22.0))
			draw_rect(box_rect, Color(0.047, 0.059, 0.078, 0.88), true)
			draw_rect(box_rect, Color(0.847, 0.682, 0.345, 0.85), false, 1.0)
			if cn_font:
				draw_string(cn_font, spos + Vector2(-110.0, -9.0), tip, HORIZONTAL_ALIGNMENT_CENTER, 220.0, 11, Color("#f0cc7a"))
"""
	s.reload()
	return s


func _create_heat_overlay_script() -> GDScript:
	var s := GDScript.new()
	s.source_code = """extends Node2D
var world_map: Node2D

func _draw() -> void:
	if world_map == null or not bool(world_map.get("heat_overlay_enabled")):
		return
	var hmap: Dictionary = GameState.get("heat_map") if GameState.get("heat_map") is Dictionary else {}
	var fmap: Dictionary = GameState.get("frost_map") if GameState.get("frost_map") is Dictionary else {}
	var amb: float = float(GameState.get("ambient_temp")) if GameState.get("ambient_temp") != null else 15.0
	var hw := 48.0
	var hh := 24.0
	for gp_v in hmap.keys():
		var gp: Vector2i = gp_v
		if not world_map.is_in_bounds(gp):
			continue
		var boost := float(hmap[gp])
		var temp := amb + boost
		var c: Vector2 = world_map.call("grid_to_world_elevated", gp)
		var col := Color(0.96, 0.45, 0.18, 0.34) if temp >= 12.0 else (Color(0.94, 0.72, 0.28, 0.28) if temp >= 4.0 else Color(0.32, 0.72, 0.96, 0.26))
		if bool(fmap.get(gp, false)):
			col = Color(0.98, 0.56, 0.22, 0.38)
		var poly := PackedVector2Array([c + Vector2(0, -hh), c + Vector2(hw, 0), c + Vector2(0, hh), c + Vector2(-hw, 0)])
		draw_colored_polygon(poly, col)
		draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color(col.r, col.g, col.b, 0.65), 1.4)
"""
	s.reload()
	return s
