extends Node
class_name HD2DPostFX
## HD-2D atmosphere controller: 2D HDR glow, tilt-shift DoF shader, day/night CanvasModulate, and ambient particles.

const SeasonClimateDataScript := preload("res://scripts/data/season_climate_data.gd")
const SunShadowSystemScript := preload("res://scripts/world/sun_shadow_system.gd")
const DOF_SHADER_PATH: String = "res://assets/shaders/tilt_shift_dof.gdshader"

var _world_env: WorldEnvironment = null
var _canvas_mod: CanvasModulate = null
var _dof_layer: CanvasLayer = null
var _dof_rect: ColorRect = null
var _fireflies: CPUParticles2D = null
var _leaves: CPUParticles2D = null
var _snow: CPUParticles2D = null
var _time_acc: float = 0.0
var _fx_accum: float = 0.0
var _is_headless: bool = false

func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	# Keep standard 8-bit 2D framebuffer (avoids heavy 16-bit HDR & 4K bloom passes under GL Compatibility)
	_setup_world_environment()
	_setup_canvas_modulate()
	if not _is_headless:
		_setup_tilt_shift_dof()
		_setup_ambient_particles()

func set_active(enabled: bool) -> void:
	set_process(enabled)
	if _dof_layer != null and is_instance_valid(_dof_layer):
		_dof_layer.visible = enabled
	if _canvas_mod != null and is_instance_valid(_canvas_mod):
		_canvas_mod.visible = enabled
	for p_n in [_fireflies, _leaves, _snow]:
		if p_n != null and is_instance_valid(p_n):
			(p_n as Node2D).visible = enabled

func _setup_world_environment() -> void:
	_world_env = WorldEnvironment.new()
	_world_env.name = "HD2DWorldEnv"
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.glow_enabled = false
	_world_env.environment = env
	add_child(_world_env)

func _setup_canvas_modulate() -> void:
	_canvas_mod = CanvasModulate.new()
	_canvas_mod.name = "HD2DDayNightModulate"
	_canvas_mod.color = Color(1.0, 1.0, 1.0, 1.0)
	add_child(_canvas_mod)

func _setup_tilt_shift_dof() -> void:
	if not ResourceLoader.exists(DOF_SHADER_PATH):
		return
	var sh: Resource = load(DOF_SHADER_PATH)
	if not (sh is Shader):
		return
	_dof_layer = CanvasLayer.new()
	_dof_layer.name = "TiltShiftLayer"
	_dof_layer.layer = 1
	add_child(_dof_layer)

	_dof_rect = ColorRect.new()
	_dof_rect.name = "TiltShiftRect"
	_dof_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dof_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = sh as Shader
	_dof_rect.material = mat
	_dof_layer.add_child(_dof_rect)

func _setup_ambient_particles() -> void:
	var parent_2d: Node = get_parent()
	if parent_2d == null:
		return

	_fireflies = CPUParticles2D.new()
	_fireflies.name = "HD2DFireflies"
	_fireflies.z_index = 89
	_fireflies.amount = 24
	_fireflies.lifetime = 5.5
	_fireflies.preprocess = 2.0
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(780.0, 440.0)
	_fireflies.direction = Vector2(0.2, -1.0)
	_fireflies.spread = 90.0
	_fireflies.gravity = Vector2(0.0, -4.0)
	_fireflies.initial_velocity_min = 6.0
	_fireflies.initial_velocity_max = 16.0
	_fireflies.scale_amount_min = 2.0
	_fireflies.scale_amount_max = 3.5
	_fireflies.color = Color(0.62, 0.98, 0.72, 0.55)
	parent_2d.add_child.call_deferred(_fireflies)

	_leaves = CPUParticles2D.new()
	_leaves.name = "HD2DFallingLeaves"
	_leaves.z_index = 89
	_leaves.amount = 18
	_leaves.lifetime = 8.0
	_leaves.preprocess = 3.0
	_leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_leaves.emission_rect_extents = Vector2(820.0, 460.0)
	_leaves.direction = Vector2(1.0, 0.6)
	_leaves.spread = 28.0
	_leaves.gravity = Vector2(4.0, 12.0)
	_leaves.initial_velocity_min = 12.0
	_leaves.initial_velocity_max = 24.0
	_leaves.scale_amount_min = 2.2
	_leaves.scale_amount_max = 4.0
	_leaves.color = Color(0.88, 0.78, 0.42, 0.48)
	parent_2d.add_child.call_deferred(_leaves)

	_snow = CPUParticles2D.new()
	_snow.name = "HD2DSnow"
	_snow.z_index = 90
	_snow.amount = 36
	_snow.lifetime = 6.5
	_snow.preprocess = 2.0
	_snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_snow.emission_rect_extents = Vector2(820.0, 460.0)
	_snow.direction = Vector2(0.35, 1.0)
	_snow.spread = 24.0
	_snow.gravity = Vector2(2.0, 14.0)
	_snow.initial_velocity_min = 16.0
	_snow.initial_velocity_max = 32.0
	_snow.scale_amount_min = 2.0
	_snow.scale_amount_max = 3.6
	_snow.color = Color(0.94, 0.97, 1.0, 0.72)
	_snow.emitting = false
	parent_2d.add_child.call_deferred(_snow)

func _process(delta: float) -> void:
	if _is_headless:
		return
	_time_acc += delta
	var cam_pos := Vector2.ZERO
	var p: Node = get_parent()
	if p != null and p.has_node("WorldCamera"):
		var cam_n: Node = p.get_node("WorldCamera")
		if cam_n is Node2D:
			cam_pos = (cam_n as Node2D).position
	if _fireflies != null and is_instance_valid(_fireflies):
		_fireflies.position = cam_pos
	if _leaves != null and is_instance_valid(_leaves):
		_leaves.position = cam_pos
	if _snow != null and is_instance_valid(_snow):
		_snow.position = cam_pos

	_fx_accum += delta
	if _fx_accum < 0.25:
		return
	var step_dt: float = _fx_accum
	_fx_accum = 0.0

	var cur_month: int = int(GameState.month) if GameState != null else 3
	var cur_season: String = SeasonClimateDataScript.get_season_for_month(cur_month)
	if _snow != null and is_instance_valid(_snow):
		_snow.emitting = (cur_season == "冬")
	if _fireflies != null and is_instance_valid(_fireflies):
		_fireflies.emitting = (cur_season == "夏" or cur_season == "春")
		_fireflies.color = Color(0.98, 0.78, 0.88, 0.50) if cur_season == "春" else Color(0.62, 0.98, 0.72, 0.55)
	if _leaves != null and is_instance_valid(_leaves):
		_leaves.emitting = (cur_season == "秋" or cur_season == "春")

	var day_val: float = float(GameState.get("day")) if GameState.get("day") != null else 1.0
	var day_phase: float = fmod(day_val + _time_acc * 0.04, 1.0)
	var sun_p: Dictionary = SunShadowSystemScript.update_sun(cur_month, day_phase)

	if _canvas_mod != null:
		var target_col: Color = sun_p.get("light_tint", Color.WHITE)
		_canvas_mod.color = _canvas_mod.color.lerp(target_col, minf(1.0, step_dt * 2.0))
