extends Node2D
class_name BeastActor

## Animated wild beast / cave monster actor (Contract A & B).
## Supports sprite-sheet state machine (idle/wander/chase/attack/skill/hurt/die),
## hit flash + knockback + floating damage, skill windup bar, and VfxLibrary hooks.
## Gracefully falls back to static textures when anim sheets or VfxLibrary are absent.

const FloatingTextScript := preload("res://scripts/world/floating_text.gd")

signal died(beast_uid: int)
signal skill_triggered(beast_uid: int, skill_id: String)

enum State {
	IDLE,
	WANDER,
	CHASE,
	ATTACK,
	SKILL,
	HURT,
	DIE,
}

static var _anim_cache: Dictionary = {}
static var _vfx_script_checked: bool = false
static var _vfx_script: Script = null

var beast_uid: int = -1
var beast_id: String = "beast_wolf"
var beast_name: String = "荒野妖兽"
var tier: int = 1
var bloodline_type: String = "yao"
var hp: float = 120.0
var max_hp: float = 120.0
var state: int = State.IDLE
var facing: Vector2 = Vector2(1.0, 1.0)
var auto_drop_on_death: bool = false

var _world_map: Node2D = null
var _beast_data: Dictionary = {}
var _anim_meta: Dictionary = {}
var _has_sheet: bool = false
var _state_timer: float = 0.0
var _skill_duration: float = 0.9
var _skill_id: String = "beast_bite"
var _knockback_vel: Vector2 = Vector2.ZERO
var _home_pos: Vector2 = Vector2.ZERO
var _dead_emitted: bool = false

var _anim_sprite: AnimatedSprite2D = null
var _fallback_sprite: Sprite2D = null
var _hp_bg: ColorRect = null
var _hp_fill: ColorRect = null
var _skill_bg: ColorRect = null
var _skill_fill: ColorRect = null
var _tag_lbl: Label = null


func setup(world_map: Node2D, beast_data: Dictionary) -> void:
	_world_map = world_map
	_beast_data = beast_data.duplicate(true)
	beast_uid = int(beast_data.get("uid", -1))
	tier = int(beast_data.get("tier", 1))
	beast_name = String(beast_data.get("name", "荒野妖兽"))
	bloodline_type = String(beast_data.get("bloodline_type", "yao"))
	max_hp = maxf(1.0, float(beast_data.get("max_hp", 120.0)))
	hp = clampf(float(beast_data.get("hp", max_hp)), 0.0, max_hp)
	auto_drop_on_death = bool(beast_data.get("auto_drop", false))
	beast_id = _resolve_beast_id(beast_data)
	_home_pos = position

	_build_visuals()
	_refresh_hp_bar()
	set_state(State.IDLE)


func _resolve_beast_id(data: Dictionary) -> String:
	var explicit_id: String = String(data.get("beast_id", ""))
	if not explicit_id.is_empty():
		return explicit_id
	var sp_key: String = String(data.get("sprite", ""))
	if sp_key.begins_with("unit_"):
		sp_key = sp_key.substr(5)
	if not sp_key.is_empty() and ResourceLoader.exists("res://assets/anim/%s.json" % sp_key):
		return sp_key
	if tier >= 3:
		return "beast_king"
	return "beast_wolf"


func _build_visuals() -> void:
	for c in get_children():
		c.queue_free()

	_anim_meta = _load_anim_sheet(beast_id)
	_has_sheet = not _anim_meta.is_empty()

	if _has_sheet:
		_anim_sprite = AnimatedSprite2D.new()
		_anim_sprite.name = "AnimSprite"
		_anim_sprite.sprite_frames = _anim_meta.get("frames") as SpriteFrames
		_anim_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_anim_sprite.centered = false
		var pivot: Vector2 = _anim_meta.get("pivot", Vector2(48, 60))
		_anim_sprite.position = -pivot
		add_child(_anim_sprite)
		_fallback_sprite = null
	else:
		_anim_sprite = null
		_fallback_sprite = Sprite2D.new()
		_fallback_sprite.name = "Sprite"
		var spr_key: String = String(_beast_data.get("sprite", "unit_beast_wolf"))
		var tex_path: String = "res://assets/sprites/%s.png" % spr_key
		if not ResourceLoader.exists(tex_path):
			tex_path = "res://assets/sprites/unit_beast_wolf.png"
		if ResourceLoader.exists(tex_path):
			var loaded: Resource = load(tex_path)
			if loaded is Texture2D:
				_fallback_sprite.texture = loaded as Texture2D
		_fallback_sprite.centered = true
		_fallback_sprite.offset = Vector2(0.0, -22.0 if tier >= 3 else -18.0)
		_fallback_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(_fallback_sprite)

	_hp_bg = ColorRect.new()
	_hp_bg.name = "HpBg"
	_hp_bg.color = Color(0.04, 0.05, 0.07, 0.88)
	_hp_bg.position = Vector2(-18.0, -48.0 if tier >= 3 else -42.0)
	_hp_bg.size = Vector2(36.0, 4.0)
	_hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hp_bg)

	_hp_fill = ColorRect.new()
	_hp_fill.name = "HpFill"
	_hp_fill.color = Color("#e06d3b") if tier < 3 else Color("#f0cc7a")
	_hp_fill.position = Vector2(1.0, 1.0)
	_hp_fill.size = Vector2(34.0, 2.0)
	_hp_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_bg.add_child(_hp_fill)

	_skill_bg = ColorRect.new()
	_skill_bg.name = "SkillBg"
	_skill_bg.color = Color(0.08, 0.03, 0.03, 0.90)
	_skill_bg.position = Vector2(-18.0, _hp_bg.position.y - 6.0)
	_skill_bg.size = Vector2(36.0, 3.0)
	_skill_bg.visible = false
	_skill_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_skill_bg)

	_skill_fill = ColorRect.new()
	_skill_fill.name = "SkillFill"
	_skill_fill.color = Color("#ff453a")
	_skill_fill.position = Vector2(1.0, 0.5)
	_skill_fill.size = Vector2(0.0, 2.0)
	_skill_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_bg.add_child(_skill_fill)

	var tag_text: String = String(_beast_data.get("tag_text", beast_name))
	_tag_lbl = Label.new()
	_tag_lbl.name = "Tag"
	_tag_lbl.text = tag_text
	_tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tag_lbl.add_theme_font_size_override("font_size", 10)
	_tag_lbl.add_theme_color_override("font_color", Color(String(_beast_data.get("color_hex", "#e06d3b"))))
	_tag_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
	_tag_lbl.add_theme_constant_override("outline_size", 2)
	_tag_lbl.position = Vector2(-78.0, _hp_bg.position.y - 16.0)
	_tag_lbl.custom_minimum_size = Vector2(156.0, 16.0)
	_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tag_lbl)

	queue_redraw()


func _draw() -> void:
	# Soft AO contact shadow at feet origin (Contract D)
	var rx: float = 16.0 if tier >= 3 else 12.0
	var ry: float = 7.0 if tier >= 3 else 5.5
	var pts := PackedVector2Array()
	for i in range(20):
		var ang: float = float(i) * TAU / 20.0
		pts.append(Vector2(cos(ang) * rx, sin(ang) * ry + 2.0))
	draw_colored_polygon(pts, Color(0.02, 0.03, 0.05, 0.45))


func _process(delta: float) -> void:
	if _knockback_vel.length_squared() > 1.0:
		position += _knockback_vel * delta
		_knockback_vel = _knockback_vel.lerp(Vector2.ZERO, 1.0 - exp(-12.0 * delta))

	if state == State.DIE:
		_state_timer -= delta
		if _state_timer <= 0.0:
			queue_free()
		return

	if state == State.HURT:
		_state_timer -= delta
		if _state_timer <= 0.0:
			set_state(State.IDLE)
	elif state == State.ATTACK:
		_state_timer -= delta
		if _state_timer <= 0.0:
			set_state(State.IDLE)
	elif state == State.SKILL:
		_state_timer += delta
		var pct: float = clampf(_state_timer / maxf(0.1, _skill_duration), 0.0, 1.0)
		if _skill_fill:
			_skill_fill.size.x = 34.0 * pct
		if _state_timer >= _skill_duration:
			if _skill_bg:
				_skill_bg.visible = false
			_spawn_vfx(_skill_id, position + Vector2(0.0, -16.0), {"flip": facing.x < 0.0})
			skill_triggered.emit(beast_uid, _skill_id)
			set_state(State.IDLE)


func set_facing(dir: Vector2) -> void:
	if dir.length_squared() > 0.001:
		facing = dir.normalized()
		_update_anim()


func set_state(new_state: int) -> void:
	if state == State.DIE and new_state != State.DIE:
		return
	state = new_state
	if _skill_bg and state != State.SKILL:
		_skill_bg.visible = false
	match state:
		State.ATTACK:
			_state_timer = 0.45
		State.SKILL:
			_state_timer = 0.0
			if _skill_bg:
				_skill_bg.visible = true
			if _skill_fill:
				_skill_fill.size.x = 0.0
		State.HURT:
			_state_timer = 0.28
		State.DIE:
			_state_timer = 0.55
		_:
			_state_timer = 0.0
	_update_anim()


func play_attack(target_pos: Vector2 = Vector2.ZERO) -> void:
	if state == State.DIE:
		return
	if target_pos != Vector2.ZERO:
		set_facing(target_pos - position)
	set_state(State.ATTACK)
	var vfx_id: String = "beast_claw" if tier >= 2 else "beast_bite"
	var hit_pos: Vector2 = target_pos if target_pos != Vector2.ZERO else position + facing * 18.0
	_spawn_vfx(vfx_id, hit_pos + Vector2(0.0, -12.0), {"flip": facing.x < 0.0})


func play_skill(skill_id: String = "", target_pos: Vector2 = Vector2.ZERO) -> void:
	if state == State.DIE:
		return
	if target_pos != Vector2.ZERO:
		set_facing(target_pos - position)
	_skill_id = skill_id if not skill_id.is_empty() else _pick_default_skill_id()
	set_state(State.SKILL)


func take_damage(amount: float, source: Node = null) -> void:
	if state == State.DIE or hp <= 0.0:
		return
	hp = maxf(0.0, hp - maxf(0.0, amount))
	_refresh_hp_bar()

	# Floating damage text
	var parent_node: Node = get_parent() if get_parent() != null else self
	FloatingTextScript.spawn(parent_node, position + Vector2(randf_range(-10.0, 10.0), -44.0), "-%d" % int(round(amount)), Color("#ff8a6b"), 11, 0.85)

	# Hit flash & knockback
	var active_node: CanvasItem = _anim_sprite if _anim_sprite != null else _fallback_sprite
	if active_node != null:
		active_node.modulate = Color(1.75, 0.55, 0.55, 1.0)
		var tw := active_node.create_tween()
		tw.tween_property(active_node, "modulate", Color.WHITE, 0.16)

	if source is Node2D:
		var push_dir: Vector2 = (position - (source as Node2D).position).normalized()
		if push_dir.length_squared() > 0.01:
			_knockback_vel = push_dir * 95.0

	_spawn_vfx("hit_slash", position + Vector2(0.0, -16.0), {})

	if hp <= 0.0:
		_die()
	else:
		set_state(State.HURT)


func _die() -> void:
	if _dead_emitted:
		return
	_dead_emitted = true
	set_state(State.DIE)
	if auto_drop_on_death and GameState.has_method("hunt_beast_drop"):
		GameState.hunt_beast_drop(tier)
	died.emit(beast_uid)


func get_hp_ratio() -> float:
	return clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)


func is_dead() -> bool:
	return hp <= 0.0 or state == State.DIE


func _refresh_hp_bar() -> void:
	if _hp_fill:
		_hp_fill.size.x = 34.0 * get_hp_ratio()


func _pick_default_skill_id() -> String:
	match bloodline_type:
		"dragon", "phoenix":
			return "beast_fire_breath"
		"ghost":
			return "beast_ice_breath"
		"demon":
			return "beast_roar"
		_:
			return "beast_poison" if beast_id.contains("spider") else "beast_roar"


func _update_anim() -> void:
	if not _has_sheet or _anim_sprite == null or _anim_sprite.sprite_frames == null:
		return
	var base_anim: String = "idle"
	match state:
		State.WANDER, State.CHASE:
			base_anim = "walk"
		State.ATTACK:
			base_anim = "attack"
		State.SKILL:
			base_anim = "skill"
		State.HURT:
			base_anim = "hurt"
		State.DIE:
			base_anim = "die"
		_:
			base_anim = "idle"

	var dir_suffix: String = "ne" if facing.y < -0.15 else "se"
	var full_anim: String = "%s_%s" % [base_anim, dir_suffix]
	var sf: SpriteFrames = _anim_sprite.sprite_frames
	if not sf.has_animation(full_anim):
		full_anim = "%s_se" % base_anim
	if not sf.has_animation(full_anim):
		full_anim = "idle_se"
	if sf.has_animation(full_anim):
		_anim_sprite.flip_h = facing.x < -0.05
		if _anim_sprite.animation != full_anim:
			_anim_sprite.play(full_anim)


static func _load_anim_sheet(id: String) -> Dictionary:
	if _anim_cache.has(id):
		return _anim_cache[id]
	var json_path: String = "res://assets/anim/%s.json" % id
	var png_path: String = "res://assets/anim/%s.png" % id
	if not ResourceLoader.exists(json_path) or not ResourceLoader.exists(png_path):
		_anim_cache[id] = {}
		return {}
	var fa := FileAccess.open(json_path, FileAccess.READ)
	if fa == null:
		_anim_cache[id] = {}
		return {}
	var parsed: Variant = JSON.parse_string(fa.get_as_text())
	if not (parsed is Dictionary):
		_anim_cache[id] = {}
		return {}
	var cfg: Dictionary = parsed
	var tex_res: Resource = load(png_path)
	if not (tex_res is Texture2D):
		_anim_cache[id] = {}
		return {}
	var tex: Texture2D = tex_res as Texture2D
	var fw: int = int(cfg.get("frame_w", 96))
	var fh: int = int(cfg.get("frame_h", 64))
	var pv_arr: Array = cfg.get("pivot", [fw * 0.5, fh - 4])
	var pivot := Vector2(float(pv_arr[0]) if pv_arr.size() > 0 else fw * 0.5, float(pv_arr[1]) if pv_arr.size() > 1 else fh - 4)

	var sf := SpriteFrames.new()
	var anims: Dictionary = cfg.get("anims", {})
	for anim_name_v in anims.keys():
		var anim_name: String = String(anim_name_v)
		var a_cfg: Dictionary = anims[anim_name_v]
		var row: int = int(a_cfg.get("row", 0))
		var frames_cnt: int = int(a_cfg.get("frames", 1))
		var fps: float = float(a_cfg.get("fps", 8.0))
		var loop_flag: bool = bool(a_cfg.get("loop", true))
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop_flag)
		for col in range(frames_cnt):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(float(col * fw), float(row * fh), float(fw), float(fh))
			sf.add_frame(anim_name, atlas)

	var result: Dictionary = {
		"frames": sf,
		"pivot": pivot,
		"frame_size": Vector2(float(fw), float(fh)),
	}
	_anim_cache[id] = result
	return result


func _spawn_vfx(id: String, pos: Vector2, opts: Dictionary) -> void:
	if not _vfx_script_checked:
		_vfx_script_checked = true
		if ResourceLoader.exists("res://scripts/world/vfx_library.gd"):
			var res: Resource = load("res://scripts/world/vfx_library.gd")
			if res is Script:
				_vfx_script = res as Script
	if _vfx_script != null and _vfx_script.has_method("spawn"):
		var parent_node: Node = get_parent() if get_parent() != null else self
		_vfx_script.call("spawn", parent_node, id, pos, opts)
