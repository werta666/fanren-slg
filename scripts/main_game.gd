extends Node2D
class_name MainGame

const WorldMapScript := preload("res://scripts/world/world_map.gd")
const CombatControllerScript := preload("res://scripts/world/combat_controller.gd")
const CinematicPlayerScript := preload("res://scripts/cinematics/cinematic_player.gd")
const RegionTownMapScript := preload("res://scripts/world/region_town_map.gd")
const SiegeWorldMapScript := preload("res://scripts/world/siege_world_map.gd")
## Main gameplay scene orchestrator combining:
##   - WorldScene (2.5D isometric map, camera, eco units, dual-layer combat)
##   - AtmosphereLayer (ink_atmosphere.gdshader reacting to cataclysms)
##   - HUDLayer (res://scenes/ui/hud.tscn)
##   - CinematicLayer (res://scenes/ui/cinematic_player.tscn)

const HUD_SCENE_PATH := "res://scenes/ui/hud.tscn"
const CAVE_WORLD_SCENE_PATH := "res://scenes/world/cave_world_scene.tscn"

@onready var world_scene: WorldMapScript = $WorldScene
@onready var atmosphere_rect: ColorRect = $AtmosphereLayer/AtmosphereRect
@onready var hud_layer: CanvasLayer = $HUDLayer
@onready var cinematic_player: CinematicPlayerScript = $CinematicLayer/CinematicPlayer

var hud_node: Node = null
var _cave_world_node: Node = null
var _region_town_node: Node = null
var _siege_world_node: Node = null
var _saved_speed_before_cinematic: int = 1
var _cinematic_active: bool = false
var _atmo_tween: Tween = null


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#132229"))
	if not GameState.game_started:
		GameState.start_new_game()
		world_scene.rebuild_world(GameState.world_seed)

	_mount_hud_if_needed()
	_connect_signals()
	_apply_atmosphere(GameState.blood_intensity, GameState.dearth_intensity, true)


func _mount_hud_if_needed() -> void:
	if hud_layer.has_node("HUD"):
		hud_node = hud_layer.get_node("HUD")
	elif ResourceLoader.exists(HUD_SCENE_PATH):
		var packed := load(HUD_SCENE_PATH) as PackedScene
		if packed:
			hud_node = packed.instantiate()
			hud_node.name = "HUD"
			hud_layer.add_child(hud_node)

	if hud_node != null:
		if hud_node.has_method("bind_world"):
			hud_node.call("bind_world", world_scene, world_scene.combat_controller)
		if hud_node.has_signal("build_requested"):
			hud_node.connect("build_requested", Callable(world_scene, "start_build_mode"))
		if hud_node.has_signal("fengshui_toggle_requested"):
			hud_node.connect("fengshui_toggle_requested", Callable(world_scene, "toggle_fengshui"))


func _connect_signals() -> void:
	GameState.atmosphere_changed.connect(_on_atmosphere_changed)
	GameState.ascension_chosen.connect(_on_ascension_chosen)
	GameState.cataclysm_triggered.connect(_on_cataclysm_triggered)
	GameState.cave_world_entered.connect(_on_cave_world_entered)
	GameState.cave_world_exited.connect(_on_cave_world_exited)
	GameState.region_world_entered.connect(_on_region_world_entered)
	GameState.region_world_exited.connect(_on_region_world_exited)
	GameState.siege_world_entered.connect(_on_siege_world_entered)
	GameState.siege_world_exited.connect(_on_siege_world_exited)
	if cinematic_player:
		cinematic_player.transition_finished.connect(_on_cinematic_finished)

	if world_scene:
		world_scene.wild_site_clicked.connect(_on_wild_site_clicked)


func _on_atmosphere_changed(blood: float, dearth: float) -> void:
	_apply_atmosphere(blood, dearth, false)


func _apply_atmosphere(blood: float, dearth: float, instant: bool) -> void:
	if atmosphere_rect == null or not (atmosphere_rect.material is ShaderMaterial):
		return
	var mat := atmosphere_rect.material as ShaderMaterial
	if instant:
		mat.set_shader_parameter("blood_intensity", blood)
		mat.set_shader_parameter("dearth_intensity", dearth)
		return
	if _atmo_tween:
		_atmo_tween.kill()
	_atmo_tween = create_tween()
	_atmo_tween.set_parallel(true)
	_atmo_tween.tween_property(mat, "shader_parameter/blood_intensity", blood, 0.85)
	_atmo_tween.tween_property(mat, "shader_parameter/dearth_intensity", dearth, 0.85)


func _on_ascension_chosen(_path_id: String, _path_data: Dictionary) -> void:
	_play_cinematic("ascension")


func _on_cataclysm_triggered(_cataclysm_id: String, _cataclysm_data: Dictionary) -> void:
	_play_cinematic("cataclysm")


func _play_cinematic(key: String) -> void:
	if cinematic_player == null or _cinematic_active:
		return
	_cinematic_active = true
	_saved_speed_before_cinematic = GameState.sim_speed if GameState.sim_speed > 0 else 1
	GameState.set_speed(0)
	cinematic_player.play_transition(key)


func _on_cinematic_finished(_key: String) -> void:
	_cinematic_active = false
	if GameState.sim_speed == 0:
		GameState.set_speed(_saved_speed_before_cinematic)


func _on_wild_site_clicked(site_id: String, site_data: Dictionary) -> void:
	if world_scene and world_scene.camera:
		world_scene.focus_grid(world_scene.get_site_grid(site_id))
	GameState.log_message.emit("秘境探查：【%s】（推荐战力 %d）— %s" % [
		String(site_data.get("name", site_id)),
		int(site_data.get("recommended_power", 400)),
		String(site_data.get("desc", ""))
	], "sky")


func get_world_map() -> WorldMapScript:
	return world_scene


func _set_overworld_fx_active(enabled: bool) -> void:
	if world_scene:
		var fx: Node = world_scene.get_node_or_null("HD2DPostFX")
		if fx and fx.has_method("set_active"):
			fx.call("set_active", enabled)
		var sol: CanvasLayer = world_scene.get_node_or_null("ScreenOverlayLayer") as CanvasLayer
		if sol:
			sol.visible = enabled
	if atmosphere_rect:
		atmosphere_rect.visible = enabled or GameState.blood_intensity > 0.05 or GameState.dearth_intensity > 0.05


func _on_cave_world_entered(world: Dictionary) -> void:
	_set_overworld_fx_active(false)
	if world_scene:
		world_scene.visible = false
		# World units keep working while hidden and still need their path queue.
		world_scene.set_process_input(false)
		world_scene.set_process_unhandled_input(false)
	if hud_layer:
		hud_layer.visible = false
	if _cave_world_node != null:
		remove_child(_cave_world_node)
		_cave_world_node.queue_free()
		_cave_world_node = null
	if ResourceLoader.exists(CAVE_WORLD_SCENE_PATH):
		var packed := load(CAVE_WORLD_SCENE_PATH) as PackedScene
		if packed:
			_cave_world_node = packed.instantiate()
			add_child(_cave_world_node)
			if _cave_world_node.has_signal("exit_requested"):
				_cave_world_node.connect("exit_requested", Callable(GameState, "exit_cave_world"))
			if _cave_world_node.has_method("load_outpost"):
				_cave_world_node.call("load_outpost", world)


func _on_cave_world_exited(_world_id: String) -> void:
	if _cave_world_node != null:
		remove_child(_cave_world_node)
		_cave_world_node.queue_free()
		_cave_world_node = null
	_set_overworld_fx_active(true)
	if world_scene:
		world_scene.visible = true
		world_scene.set_process(true)
		world_scene.set_process_input(true)
		world_scene.set_process_unhandled_input(true)
		if world_scene.camera:
			world_scene.camera.make_current()
	if hud_layer:
		hud_layer.visible = true


func _on_region_world_entered(region_data: Dictionary) -> void:
	_set_overworld_fx_active(false)
	if world_scene:
		world_scene.visible = false
		# World units keep working while hidden and still need their path queue.
		world_scene.set_process_input(false)
		world_scene.set_process_unhandled_input(false)
	if hud_layer:
		hud_layer.visible = false
	if _region_town_node != null:
		remove_child(_region_town_node)
		_region_town_node.queue_free()
		_region_town_node = null
	var town_map := RegionTownMapScript.new()
	_region_town_node = town_map
	add_child(town_map)
	town_map.exit_requested.connect(Callable(GameState, "exit_region_town"))
	var rid: String = str(region_data.get("id", ""))
	var st: Dictionary = GameState.unlocked_regions.get(rid, {})
	town_map.load_town(region_data, st)


func _on_region_world_exited() -> void:
	if _region_town_node != null:
		remove_child(_region_town_node)
		_region_town_node.queue_free()
		_region_town_node = null
	_set_overworld_fx_active(true)
	if world_scene:
		world_scene.visible = true
		world_scene.set_process(true)
		world_scene.set_process_input(true)
		world_scene.set_process_unhandled_input(true)
		if world_scene.camera:
			world_scene.camera.make_current()
	if hud_layer:
		hud_layer.visible = true


func _on_siege_world_entered(siege_ctx: Dictionary) -> void:
	_set_overworld_fx_active(false)
	if world_scene:
		world_scene.visible = false
		world_scene.set_process_input(false)
		world_scene.set_process_unhandled_input(false)
	if hud_layer:
		hud_layer.visible = false
	if _siege_world_node != null:
		remove_child(_siege_world_node)
		_siege_world_node.queue_free()
		_siege_world_node = null
	var siege_map := SiegeWorldMapScript.new()
	_siege_world_node = siege_map
	add_child(siege_map)
	siege_map.exit_requested.connect(Callable(GameState, "exit_siege_world"))
	siege_map.load_siege(siege_ctx)


func _on_siege_world_exited() -> void:
	if _siege_world_node != null:
		remove_child(_siege_world_node)
		_siege_world_node.queue_free()
		_siege_world_node = null
	_set_overworld_fx_active(true)
	if world_scene:
		world_scene.visible = true
		world_scene.set_process(true)
		world_scene.set_process_input(true)
		world_scene.set_process_unhandled_input(true)
		if world_scene.camera:
			world_scene.camera.make_current()
	if hud_layer:
		hud_layer.visible = true


func get_combat_controller() -> CombatControllerScript:
	return world_scene.combat_controller if world_scene else null
