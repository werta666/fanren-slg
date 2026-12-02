extends Node2D
class_name MainGame

const WorldMapScript := preload("res://scripts/world/world_map.gd")
const CombatControllerScript := preload("res://scripts/world/combat_controller.gd")
const CinematicPlayerScript := preload("res://scripts/cinematics/cinematic_player.gd")
## Main gameplay scene orchestrator combining:
##   - WorldScene (2.5D isometric map, camera, eco units, dual-layer combat)
##   - AtmosphereLayer (ink_atmosphere.gdshader reacting to cataclysms)
##   - HUDLayer (res://scenes/ui/hud.tscn)
##   - CinematicLayer (res://scenes/ui/cinematic_player.tscn)

const HUD_SCENE_PATH := "res://scenes/ui/hud.tscn"

@onready var world_scene: WorldMapScript = $WorldScene
@onready var atmosphere_rect: ColorRect = $AtmosphereLayer/AtmosphereRect
@onready var hud_layer: CanvasLayer = $HUDLayer
@onready var cinematic_player: CinematicPlayerScript = $CinematicLayer/CinematicPlayer

var hud_node: Node = null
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


func get_combat_controller() -> CombatControllerScript:
	return world_scene.combat_controller if world_scene else null
