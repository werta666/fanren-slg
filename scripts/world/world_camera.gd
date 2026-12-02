extends Camera2D
class_name WorldCamera
## 2.5D Isometric Camera Controller for 72x72 World:
##   - Frame-rate independent exponential pan & zoom smoothing (1 - exp(-rate * dt))
##   - WASD / Arrow keys + Middle/Right mouse drag panning (short right-click <= 8px reserved for RTS orders)
##   - Mouse wheel zoom (0.45x ~ 2.0x)
##   - View-rectangle bounds clamping accounting for zoom
##   - Trauma-based screen shake & overlapping-safe hit-stop

signal camera_moved(pos: Vector2, zoom_val: float)

@export var pan_speed: float = 640.0
@export var pan_smooth_rate: float = 12.0
@export var zoom_smooth_rate: float = 14.0
@export var min_zoom: float = 0.45
@export var max_zoom: float = 2.0
@export var zoom_step: float = 0.12

@export var decay: float = 1.4
@export var max_offset: Vector2 = Vector2(14.0, 9.0)
@export var max_roll: float = 0.045
@export var shake_strength: float = 1.0

var bounds_rect: Rect2 = Rect2(-3600.0, -300.0, 7200.0, 4200.0)
var trauma: float = 0.0

var _target_pos: Vector2 = Vector2.ZERO
var _target_zoom: float = 1.0
var _t: float = 0.0
var _hit_stop_id: int = 0

var _dragging: bool = false
var _drag_button: int = -1
var _drag_total_dist: float = 0.0
var _last_right_drag_consumed: bool = false


func _ready() -> void:
	ignore_rotation = false
	position_smoothing_enabled = false
	_target_pos = global_position
	_target_zoom = zoom.x
	make_current()


func setup_bounds(world_rect: Rect2, initial_focus: Vector2) -> void:
	bounds_rect = world_rect
	_target_pos = initial_focus
	global_position = initial_focus
	_clamp_target()
	global_position = _target_pos


func focus_on(world_pos: Vector2, immediate: bool = false) -> void:
	_target_pos = world_pos
	_clamp_target()
	if immediate:
		global_position = _target_pos


func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)


func hit_stop(duration: float = 0.08, slow_scale: float = 0.05) -> void:
	_hit_stop_id += 1
	var my_id := _hit_stop_id
	Engine.time_scale = clampf(slow_scale, 0.01, 1.0)
	await get_tree().create_timer(duration, true, false, true).timeout
	if is_inside_tree() and my_id == _hit_stop_id:
		Engine.time_scale = 1.0


func was_right_drag_consumed() -> bool:
	return _last_right_drag_consumed


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_set_zoom_target(_target_zoom + zoom_step)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_set_zoom_target(_target_zoom - zoom_step)
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_MIDDLE or mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				_dragging = true
				_drag_button = mb.button_index
				_drag_total_dist = 0.0
				_last_right_drag_consumed = false
			elif _dragging and mb.button_index == _drag_button:
				if _drag_button == MOUSE_BUTTON_RIGHT and _drag_total_dist > 8.0:
					_last_right_drag_consumed = true
					get_viewport().set_input_as_handled()
				_dragging = false
				_drag_button = -1

	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_drag_total_dist += mm.relative.length()
		if _drag_button == MOUSE_BUTTON_MIDDLE or _drag_total_dist > 8.0:
			_target_pos -= mm.relative / maxf(zoom.x, 0.1)
			_clamp_target()
			if _drag_button == MOUSE_BUTTON_RIGHT:
				_last_right_drag_consumed = true
			get_viewport().set_input_as_handled()


func _process(dt: float) -> void:
	var real_dt := dt / maxf(Engine.time_scale, 0.0001)

	var focus_owner := get_viewport().gui_get_focus_owner()
	if not (focus_owner is LineEdit or focus_owner is TextEdit):
		var move_vec := Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			move_vec.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			move_vec.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			move_vec.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			move_vec.x += 1.0
		if move_vec != Vector2.ZERO:
			_target_pos += move_vec.normalized() * (pan_speed / maxf(zoom.x, 0.4)) * real_dt
			_clamp_target()

	var pan_rate := pan_smooth_rate * (2.0 if _dragging else 1.0)
	var t_pan := 1.0 - exp(-pan_rate * real_dt)
	var t_zoom := 1.0 - exp(-zoom_smooth_rate * real_dt)
	var prev_pos := global_position
	var prev_zoom := zoom.x
	global_position = global_position.lerp(_target_pos, t_pan)
	if global_position.distance_squared_to(_target_pos) < 0.04:
		global_position = _target_pos
	var z := lerpf(zoom.x, _target_zoom, t_zoom)
	if absf(z - _target_zoom) < 0.0005:
		z = _target_zoom
	zoom = Vector2(z, z)
	_clamp_target()

	if trauma > 0.0:
		trauma = maxf(trauma - decay * real_dt, 0.0)
		var shake := trauma * trauma * shake_strength
		_t += real_dt * 30.0
		offset = Vector2(
			max_offset.x * shake * sin(_t * 1.7),
			max_offset.y * shake * sin(_t * 2.3)
		)
		rotation = max_roll * shake * sin(_t * 1.1)
		if trauma <= 0.001:
			trauma = 0.0
			offset = Vector2.ZERO
			rotation = 0.0

	if global_position.distance_squared_to(prev_pos) > 0.0025 or absf(zoom.x - prev_zoom) > 0.0002:
		camera_moved.emit(global_position, zoom.x)


func _set_zoom_target(new_z: float) -> void:
	_target_zoom = clampf(new_z, min_zoom, max_zoom)
	_clamp_target()


func _clamp_target() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var half_view := (vp * 0.5) / maxf(_target_zoom, 0.1)
	var min_x := bounds_rect.position.x + half_view.x
	var max_x := bounds_rect.end.x - half_view.x
	var min_y := bounds_rect.position.y + half_view.y
	var max_y := bounds_rect.end.y - half_view.y

	if min_x > max_x:
		_target_pos.x = bounds_rect.get_center().x
	else:
		_target_pos.x = clampf(_target_pos.x, min_x, max_x)

	if min_y > max_y:
		_target_pos.y = bounds_rect.get_center().y
	else:
		_target_pos.y = clampf(_target_pos.y, min_y, max_y)
