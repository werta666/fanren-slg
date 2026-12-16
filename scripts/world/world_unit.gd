extends Node2D
class_name WorldUnit
## RTS-controlled Y-sorted unit with real labor & carrying state machine:
##   IDLE -> MOVING_TO_NODE -> GATHERING -> CARRYING_TO_DEPOT -> deliver_harvest()
## Starters begin IDLE (no phantom wandering or free resource generation).
## Supports 3-state mortal sprites (idle, work, carry) and spirit_glow shader for prodigies.

enum State {
	IDLE,
	MOVING_TO_NODE,
	GATHERING,
	CARRYING_TO_DEPOT,
	MOVING_TO_POS,
	PATROL,
	MOVING_TO_BEAST,
	HUNTING_BEAST,
	MEDITATING,
	SECLUDED,
	STUDYING_MANUAL,
	BREWING_ALCHEMY,
	CRAFTING,
	SWORD_PATROL,
	EXPLORING_CAVE,
	RESTING,
	SICK_REST,
	BUILDING,
	ROAD_BUILDING,
	WORKING_BUILDING,
	WARMING_UP,
	HEALING_PATIENT,
}

const SPIRIT_GLOW_SHADER_PATH := "res://assets/shaders/spirit_glow.gdshader"
const FX_BAGUA_PATH := "res://assets/props/fx_bagua_aura.png"
const FX_SEAL_PATH := "res://assets/props/fx_secluded_seal.png"
const FX_SWORD_PATH := "res://assets/props/fx_flying_sword.png"
const FX_STATUS_SICK_PATH := "res://assets/props/fx_status_sick.png"
const FX_STATUS_REST_PATH := "res://assets/props/fx_status_rest.png"
const FX_STATUS_LOVE_PATH := "res://assets/props/fx_status_love.png"
const FX_STATUS_BOND_PATH := "res://assets/props/fx_status_bond.png"
const GATHER_DURATION := 2.6
# Global resource priorities share one post. Positive IDs are buildings,
# while -1 denotes a direct player order, which always uses real movement.
const AUTO_GATHER_POST := 0
const UnitAnimator := preload("res://scripts/world/unit_animator.gd")
const UnitAura := preload("res://scripts/world/unit_aura.gd")
const RealmStatsSystem := preload("res://scripts/systems/realm_stats_system.gd")
const SeasonClimateDataScript := preload("res://scripts/data/season_climate_data.gd")
const VfxLibraryScript := preload("res://scripts/world/vfx_library.gd")
const GeneticsSystem := preload("res://scripts/systems/genetics_system.gd")
const MINE_RES := ["stone", "coal", "iron", "spirit_stone", "spirit_jade"]

var uid: int = 0
var resident_uid: int = -1
var visitor_uid: int = -1
var visitor_data: Dictionary = {}
var ai_settlement_uid: int = -1
var ai_home_grid: Vector2i = Vector2i(-1, -1)
var ai_label_prefix: String = ""
var ai_trade_active: bool = false
var village_patrol := false
var _ai_heading_to_player: bool = true
var caravan_neighbor_uid: int = -1
var caravan_neighbor_name: String = ""
var caravan_home_grid: Vector2i = Vector2i(-1, -1)
var caravan_target_grid: Vector2i = Vector2i(-1, -1)
var _caravan_heading_to_neighbor: bool = true
var envoy_neighbor_uid: int = -1
var envoy_neighbor_name: String = ""
var envoy_target_grid: Vector2i = Vector2i(-1, -1)
var fetch_water_target: Vector2i = Vector2i(-1, -1)
var _militia_ai_cooldown: float = 0.0
var merchant_target_buid: int = -1
var merchant_home_grid: Vector2i = Vector2i(-1, -1)
var merchant_exit_grid: Vector2i = Vector2i(-1, -1)
var _merchant_bought: bool = false
var _manual_hold: bool = false
const CULTIVATION_STATES := {
	"meditate": State.MEDITATING, "seclude": State.SECLUDED,
	"study": State.STUDYING_MANUAL, "brew": State.BREWING_ALCHEMY,
	"craft": State.CRAFTING, "sword_patrol": State.SWORD_PATROL,
	"heal_patients": State.HEALING_PATIENT,
}
var unit_role: String = "mortal"
var unit_name: String = "石娃"
var realm_id: String = "mortal"
var realm_order: int = 0
var job_id: String = "farmer"
var cultivator_order: String = "idle"
var manual_mastery: float = 0.0
var dao_heart: float = 80.0
var mood: float = 80.0
var fatigue: float = 10.0
var health_state: String = "healthy"
var illness_name: String = ""
var strike_reason: String = ""
var warmth: float = 100.0
var is_cold: bool = false
var _heal_target_uid: int = -1
var _heal_cd: float = 0.0
var personality: String = "diligent"
var charm: int = 50
var away_months: int = 0
var away_sect_id: String = ""
var _was_away: bool = false
var sect_id: String = ""
var attack_power: float = 40.0
var hp: float = -1.0
var max_hp: float = 100.0
var mp: float = -1.0
var max_mp: float = 0.0
var mp_regen: float = 0.0
var form_id: String = ""
var form_aura_vfx: String = ""
var form_scale: float = 1.0
var _school: String = ""
var _school_tint: String = ""
var is_prodigy: bool = false
var _is_cultivator: bool = false
var auto_assist_build: bool = false
var _aura_color: Color = Color("#3ea88e")
var is_selected: bool = false
var move_speed: float = 72.0
var current_grid: Vector2i = Vector2i(36, 44)
var role_color: Color = Color("#d8ae58")

var state: int = State.IDLE
var target_node_uid: int = -1
var target_building_uid: int = -1
var target_beast_uid: int = -1
var target_cave_uid: int = -1
var target_cave_grid: Vector2i = Vector2i(-1, -1)
var _returning_to_sect: bool = false
var _waiting_cave_settle: bool = false
var target_road_grid: Vector2i = Vector2i(-1, -1)
var preferred_depot_uid: int = -1
var target_res_type: String = ""
var carry_type: String = ""
var carry_amount: float = 0.0

var _world_map: Node2D = null
var _tex_idle: Texture2D
var _tex_work: Texture2D
var _tex_carry: Texture2D

var _state_timer: float = 0.0
var _gather_progress: float = 0.0
var _gather_speed_mult: float = 1.0
var _current_gather_duration: float = GATHER_DURATION
var _gather_sfx_tick: float = 0.0
var _build_tick: float = 0.0
var _auto_assign_cooldown: float = 0.8
var _build_speed_popup_shown: bool = false
var _saved_order: Dictionary = {}
var _hunt_cooldown: float = 0.0
var _fx_tick: float = 0.0
var _beast_scan_timer: float = 0.0
var _arrived_at_order_spot: bool = false
# A worker at a post stays on the resource tile while the round trip is timed.
# Direct gathering orders and a small number of primary haulers walk it.
var work_post_uid := -1
var mobile_hauler := false
var _delivery_remaining := 0.0
var _path_pending := false
var _alternate_approaches: Array[Vector2i] = []
var _sim_elapsed := 0.0
var _sim_tier := 0
var _waypoints: Array[Vector2] = []
var _wp_idx: int = 0
var _final_move_goal: Vector2i = Vector2i(-1, -1)
var _repath_stall_timer: float = 0.0
var _last_dist_to_wp: float = 999999.0
var _move_leg_count: int = 0
var _stall_recoveries: int = 0
var _walk_phase: float = 0.0
var _rng := RandomNumberGenerator.new()

var _sprite: Sprite2D
var _label: Label
var _fx_bagua: Sprite2D
var _fx_seal: Sprite2D
var _fx_sword: Sprite2D
var _bubble_sprite: Sprite2D
var _ephemeral_bubble_timer: float = 0.0
var _animator: UnitAnimator
var _aura: UnitAura
var _gender: String = "男"
var _dao: String = ""
var _flame_id: String = ""
var _head_y: float = -40.0
var _last_pos: Vector2 = Vector2.ZERO
var _moving_hold: float = 0.0
var _prev_realm_order: int = -1


func setup(
	world_map: Node2D,
	p_uid: int,
	role: String,
	display_name: String,
	start_grid: Vector2i,
	tex_idle: Texture2D,
	tex_work: Texture2D,
	tex_carry: Texture2D,
	tint: Color,
	prodigy_flag: bool,
	seed_offset: int
) -> void:
	_world_map = world_map
	uid = p_uid
	unit_role = role
	unit_name = display_name
	current_grid = start_grid
	_tex_idle = tex_idle
	_tex_work = tex_work if tex_work != null else tex_idle
	_tex_carry = tex_carry if tex_carry != null else tex_idle
	role_color = tint
	is_prodigy = prodigy_flag
	_rng.seed = int(GameState.world_seed) + seed_offset * 977
	move_speed = 92.0 if is_prodigy else (78.0 if role != "mortal" else 68.0)

	_build_visuals()
	if _world_map and _world_map.has_method("grid_to_world_elevated"):
		position = _world_map.call("grid_to_world_elevated", start_grid)
	_last_pos = position

	# Non-mortal cultivators/prodigies patrol mountain peaks when idle; mortals start purely IDLE!
	if role != "mortal":
		_change_state(State.PATROL)
	else:
		_change_state(State.IDLE)


func _apply_sprite_material() -> void:
	if _sprite == null:
		return
	if is_prodigy and ResourceLoader.exists(SPIRIT_GLOW_SHADER_PATH):
		var sh := load(SPIRIT_GLOW_SHADER_PATH)
		if sh is Shader:
			var mat := ShaderMaterial.new()
			mat.shader = sh
			mat.set_shader_parameter("glow_color_a", Color("#f0cc7a"))
			mat.set_shader_parameter("glow_color_b", Color("#3ea88e"))
			mat.set_shader_parameter("outline_width", 1.5)
			mat.set_shader_parameter("glow_intensity", 1.45)
			_sprite.material = mat
			if _animator:
				_animator.material = mat
			return
	_sprite.material = null
	if _animator:
		_animator.material = null


func _load_fx_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var t := load(path)
		if t is Texture2D:
			return t
	return null


func _build_visuals() -> void:
	_fx_bagua = Sprite2D.new()
	_fx_bagua.texture = _load_fx_tex(FX_BAGUA_PATH)
	_fx_bagua.centered = true
	_fx_bagua.position = Vector2(0.0, 2.0)
	_fx_bagua.z_index = -1
	_fx_bagua.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fx_bagua.visible = false
	add_child(_fx_bagua)

	_fx_sword = Sprite2D.new()
	_fx_sword.texture = _load_fx_tex(FX_SWORD_PATH)
	_fx_sword.centered = true
	_fx_sword.position = Vector2(0.0, 2.0)
	_fx_sword.z_index = -1
	_fx_sword.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fx_sword.visible = false
	add_child(_fx_sword)

	_sprite = Sprite2D.new()
	_sprite.texture = _tex_idle
	_sprite.centered = true
	_sprite.offset = Vector2(0.0, -18.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.modulate = role_color
	_apply_sprite_material()
	add_child(_sprite)

	_animator = UnitAnimator.new()
	add_child(_animator)
	_aura = UnitAura.new()
	add_child(_aura)

	_fx_seal = Sprite2D.new()
	_fx_seal.texture = _load_fx_tex(FX_SEAL_PATH)
	_fx_seal.centered = true
	_fx_seal.position = Vector2(0.0, -44.0)
	_fx_seal.z_index = 2
	_fx_seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fx_seal.visible = false
	add_child(_fx_seal)

	_bubble_sprite = Sprite2D.new()
	_bubble_sprite.centered = true
	_bubble_sprite.position = Vector2(0.0, -58.0)
	_bubble_sprite.z_index = 4
	_bubble_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bubble_sprite.visible = false
	add_child(_bubble_sprite)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans SC", "SimSun"])
	_label.add_theme_font_override("font", sf)
	_label.add_theme_font_size_override("font_size", 11 if is_prodigy else 10)
	_label.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
	_label.add_theme_constant_override("outline_size", 2)
	_label.position = Vector2(-72.0, -48.0)
	_label.custom_minimum_size = Vector2(144.0, 18.0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	_update_label()
	_refresh_anim_sheet()


func _sprite_base_offset(tex: Texture2D, dy_adjust: float = 0.0) -> Vector2:
	var h := float(tex.get_height()) if tex != null else 48.0
	return Vector2(0.0, -(h * 0.5) + 6.0 + dy_adjust)


## Contract A sheet ids for this unit, most specific first.
func _anim_sheet_candidates() -> Array[String]:
	match unit_role:
		"visitor":
			return ["wandering_cultivator", "cult_qi"]
		"suzerain_guard":
			return ["suzerain_guard", "cult_foundation", "cult_qi"]
		"demon_guard":
			return ["demon_guard", "cult_qi"]
		"merchant", "caravan", "ai_trader":
			return ["merchant", "mortal_m"]
		"gentry":
			return ["gentry", "mortal_m"]
		"militia", "ai_guard":
			return ["militia", "mortal_m"]
		"elder":
			return ["elder_mortal", "mortal_m"]
	if _is_cultivator:
		var rid := "cult_nascent" if realm_order >= 5 else ("cult_core" if realm_order == 4 else ("cult_foundation" if realm_order == 3 else "cult_qi"))
		return [rid, "cult_foundation", "cult_qi"]
	return ["mortal_f" if _gender == "女" else "mortal_m", "mortal_m"]


## Swaps between the animated sheet and the legacy static Sprite2D fallback.
func _refresh_anim_sheet() -> void:
	if _animator == null or _sprite == null:
		return
	var has_sheet := false
	for id in _anim_sheet_candidates():
		if _animator.load_sheet(id):
			has_sheet = true
			break
	_sprite.visible = not has_sheet
	_animator.material = _sprite.material
	_head_y = -_animator.head_height() if has_sheet else -40.0
	if _label:
		_label.position.y = _head_y - 8.0
	if _fx_seal:
		_fx_seal.position.y = _head_y - 4.0
	if _bubble_sprite:
		_bubble_sprite.position.y = _head_y - 18.0
	if _aura:
		_aura.body_height = -_head_y


func _gather_anim() -> String:
	if target_res_type == "wood":
		return "work_chop"
	if target_res_type in MINE_RES:
		return "work_mine"
	return "work_farm"


func _state_anim(moving: bool) -> String:
	if _is_cultivator and (state == State.SWORD_PATROL or state == State.EXPLORING_CAVE):
		return "fly"
	if moving:
		return "carry_walk" if state == State.CARRYING_TO_DEPOT else "walk"
	if _is_cultivator:
		match state:
			State.MEDITATING, State.RESTING:
				return "meditate"
			State.SECLUDED:
				return "seclude"
			State.STUDYING_MANUAL:
				return "study"
			State.BREWING_ALCHEMY, State.CRAFTING:
				return "craft"
			State.GATHERING, State.BUILDING, State.ROAD_BUILDING, State.WORKING_BUILDING, State.HEALING_PATIENT:
				return "cast"
			State.SICK_REST:
				return "sleep"
		return "idle"
	match state:
		State.GATHERING:
			return _gather_anim()
		State.BUILDING, State.ROAD_BUILDING:
			return "work_mine"
		State.WORKING_BUILDING:
			return "work_farm"
		State.RESTING, State.WARMING_UP:
			return "rest"
		State.SICK_REST:
			return "sleep"
	return "idle"


## Drives the sheet from state + per-frame displacement (facing and walk detection).
func _update_anim(dt: float) -> void:
	var step := position - _last_pos
	_last_pos = position
	if _animator == null or not _animator.has_sheet():
		return
	_animator.tick(dt)
	if step.length_squared() > 0.01:
		_moving_hold = 0.18
	else:
		_moving_hold = maxf(0.0, _moving_hold - dt)
		step = Vector2.ZERO
	var anim := _state_anim(_moving_hold > 0.0)
	_animator.set_base(anim, step)
	if _aura:
		_aura.step(dt, anim == "walk" or anim == "carry_walk")


func play_attack() -> void:
	if _animator:
		_animator.play_once("attack")


func play_cast() -> void:
	if _animator:
		_animator.play_once("cast")


func play_hurt() -> void:
	if _animator:
		_animator.play_once("hurt")


func play_die() -> void:
	if _animator:
		_animator.play_once("die", true)


func play_breakthrough() -> void:
	if _animator:
		_animator.play_once("breakthrough")
	if _aura:
		_aura.breakthrough()


func sync_from_resident(
	r: Dictionary,
	tex_idle: Texture2D,
	tex_work: Texture2D,
	tex_carry: Texture2D,
	tint: Color,
	prodigy_flag: bool,
	role_str: String
) -> void:
	resident_uid = int(r.get("uid", resident_uid))
	unit_name = String(r.get("name", unit_name))
	realm_id = String(r.get("realm", "mortal"))
	job_id = String(r.get("job", "farmer"))
	cultivator_order = String(r.get("cultivator_order", "idle"))
	auto_assist_build = bool(r.get("auto_assist_build", false))
	manual_mastery = float(r.get("manual_mastery", 0.0))
	dao_heart = float(r.get("dao_heart", 80.0))
	mood = float(r.get("mood", 80.0))
	fatigue = float(r.get("fatigue", 10.0))
	health_state = String(r.get("health_state", "healthy"))
	illness_name = String(r.get("illness_name", ""))
	strike_reason = String(r.get("strike_reason", ""))
	warmth = 100.0 if int(GameData.get_realm(realm_id).get("order", 0)) >= 1 else float(r.get("warmth", 100.0))
	personality = String(r.get("personality", "diligent"))
	charm = int(r.get("charm", 50))
	away_months = int(r.get("away_months", 0))
	away_sect_id = String(r.get("away_sect_id", ""))
	unit_role = role_str
	is_prodigy = prodigy_flag
	_gender = String(r.get("gender", "男"))
	var manual_id := String(r.get("manual", ""))
	var manual_v: Variant = GameData.MANUALS.get(manual_id, {})
	_dao = String(manual_v.get("dao", "")) if manual_v is Dictionary else ""
	_school = String(manual_v.get("school", "")) if manual_v is Dictionary else ""
	_school_tint = String(manual_v.get("vfx_tint", "")) if manual_v is Dictionary else ""
	_flame_id = String(r.get("bound_flame_id", ""))

	var rdata: Dictionary = GameData.get_realm(realm_id)
	var new_realm_order := int(rdata.get("order", 0))
	var did_breakthrough := _prev_realm_order >= 0 and new_realm_order > _prev_realm_order
	realm_order = new_realm_order
	_prev_realm_order = new_realm_order
	_is_cultivator = realm_order >= 1

	var rstats := RealmStatsSystem.compute_unit_stats(r, GameData.MANUALS)
	max_hp = maxf(1.0, float(rstats.get("max_hp", 100.0)))
	hp = max_hp if hp < 0.0 else clampf(hp, 1.0, max_hp)
	max_mp = maxf(0.0, float(rstats.get("max_mp", 0.0)))
	mp = max_mp if mp < 0.0 else clampf(mp, 0.0, max_mp)
	mp_regen = maxf(0.0, float(rstats.get("mp_regen", 0.0)))
	form_id = String(rstats.get("form_id", ""))
	form_aura_vfx = String(rstats.get("form_aura_vfx", ""))
	form_scale = float(rstats.get("form_scale", 1.0))

	if is_prodigy or bool(rdata.get("immortal", false)):
		_aura_color = Color("#f0cc7a")
	elif realm_order >= 3:
		_aura_color = Color("#6db3ff")
	elif realm_order >= 1:
		_aura_color = Color("#3ea88e")
	else:
		_aura_color = Color("#8aa89b")

	var eval_v: Variant = r.get("evaluation", {})
	var eval_d: Dictionary = eval_v if eval_v is Dictionary else {}
	var raw_pow: float = float(eval_d.get("power", float(rdata.get("power", 35.0))))
	attack_power = clampf(maxf(25.0, raw_pow * 0.48 + float(rstats.get("atk_bonus", 0.0))), 25.0, 900.0)
	move_speed = 92.0 if is_prodigy else (84.0 if _is_cultivator else 78.0)
	if health_state == "elderly_frail":
		move_speed *= 0.5

	_tex_idle = tex_idle
	_tex_work = tex_work if tex_work != null else tex_idle
	_tex_carry = tex_carry if tex_carry != null else tex_idle
	role_color = tint
	if _sprite:
		_sprite.modulate = role_color
		_apply_sprite_material()
		match state:
			State.GATHERING, State.BUILDING, State.ROAD_BUILDING, State.WORKING_BUILDING:
				_sprite.texture = _tex_work
			State.CARRYING_TO_DEPOT:
				_sprite.texture = _tex_carry
			_:
				_sprite.texture = _tex_idle
		_sprite.offset = _sprite_base_offset(_sprite.texture)
	if _label:
		_label.add_theme_font_size_override("font_size", 11 if is_prodigy else 10)
	_refresh_anim_sheet()
	if _aura:
		_aura.refresh(_dao, realm_order, _flame_id, form_aura_vfx, form_scale, _school, _school_tint)
	if did_breakthrough:
		play_breakthrough()

	# Handle away at suzerain sect vs return to valley
	if away_months > 0:
		_was_away = true
		visible = false
		_sim_elapsed = 0.0
		if is_selected and _world_map:
			set_selected(false)
		return
	elif _was_away:
		_was_away = false
		visible = true
		if _world_map and _world_map.has_method("spawn_move_ripple"):
			_world_map.call("spawn_move_ripple", position, Color("#f0cc7a"))
			_world_map.call("_spawn_unit_popup", position + Vector2(0, -48), "【%s】学成归宗！" % unit_name, Color("#f0cc7a"))
	else:
		visible = true

	var assigned_b := int(r.get("assigned_building_uid", -1))
	var active_post := target_building_uid if state == State.WORKING_BUILDING else work_post_uid
	if active_post > 0 and active_post != assigned_b:
		# A roster edit or demolition invalidates even an en-route order.
		if state == State.CARRYING_TO_DEPOT:
			_deposit_cargo()
		target_building_uid = -1
		preferred_depot_uid = -1
		target_node_uid = -1
		_auto_assign_cooldown = 2.0
		_change_state(State.IDLE)

	# Health / Auto-Rest / Elderly behavior state transitions
	if health_state == "sick":
		if state != State.SICK_REST:
			command_sick_rest()
	elif state == State.SICK_REST and health_state != "sick":
		if not _resume_saved_order():
			if not try_auto_assign():
				_change_state(State.PATROL if _is_cultivator else State.IDLE)
	elif health_state == "elderly_frail":
		if state in [State.IDLE, State.MOVING_TO_NODE, State.GATHERING, State.CARRYING_TO_DEPOT]:
			target_node_uid = -1
			target_building_uid = -1
			_change_state(State.PATROL)
	elif (bool(GameState.auto_settings.get("auto_rest", false)) and fatigue >= 85.0) or mood <= 25.0:
		if not (state in [State.RESTING, State.SICK_REST, State.MOVING_TO_BEAST, State.HUNTING_BEAST, State.EXPLORING_CAVE]):
			command_rest()
	elif state == State.RESTING and fatigue <= 20.0 and mood >= 45.0:
		if not _resume_saved_order():
			if not try_auto_assign():
				_change_state(State.PATROL if _is_cultivator else State.IDLE)

	if not _manual_hold:
		if _is_cultivator and health_state == "healthy" and cultivator_order != "idle" and state in [State.IDLE, State.PATROL, State.MEDITATING, State.SECLUDED, State.STUDYING_MANUAL, State.BREWING_ALCHEMY, State.CRAFTING, State.SWORD_PATROL]:
			if state != int(CULTIVATION_STATES.get(cultivator_order, -1)):
				command_cultivator_order(cultivator_order, false)
		elif health_state == "healthy" and not (state in [State.RESTING, State.SICK_REST, State.MOVING_TO_BEAST, State.HUNTING_BEAST, State.EXPLORING_CAVE, State.GATHERING, State.MOVING_TO_NODE, State.CARRYING_TO_DEPOT, State.MOVING_TO_POS, State.BUILDING, State.ROAD_BUILDING]):
			if assigned_b >= 0:
				if state == State.IDLE or (target_building_uid != assigned_b and preferred_depot_uid != assigned_b):
					var ab := GameState.get_building_by_uid(assigned_b)
					if not ab.is_empty():
						if bool(ab.get("under_construction", false)):
							command_build_site(assigned_b, false)
						elif GameState.get_building_worker_capacity(ab) > 0:
							command_work_building(assigned_b, false)
			elif state == State.WORKING_BUILDING:
				_change_state(State.PATROL if _is_cultivator else State.IDLE)
	_update_fx_visibility()
	_update_label()
	queue_redraw()


func set_selected(sel: bool) -> void:
	if is_selected == sel:
		return
	is_selected = sel
	_update_label()
	queue_redraw()


func is_idle() -> bool:
	return state == State.IDLE and resident_uid >= 0 and visitor_uid < 0 and ai_settlement_uid < 0


func get_info_dict() -> Dictionary:
	return {
		"uid": uid,
		"resident_uid": resident_uid,
		"visitor_uid": visitor_uid,
		"name": unit_name,
		"role": unit_role,
		"unit_role": unit_role,
		"job": job_id,
		"realm": realm_id,
		"realm_order": realm_order,
		"is_cultivator": _is_cultivator,
		"cultivator_order": cultivator_order,
		"auto_assist_build": auto_assist_build,
		"manual_mastery": manual_mastery,
		"dao_heart": dao_heart,
		"mood": mood,
		"fatigue": fatigue,
		"health_state": health_state,
		"illness_name": illness_name,
		"personality": personality,
		"charm": charm,
		"away_months": away_months,
		"sect_id": sect_id,
		"state_text": _get_state_text(),
		"carry_text": _get_carry_text(),
		"is_idle": is_idle(),
	}


func _get_state_text() -> String:
	if visitor_uid >= 0:
		return "驻留待访"
	match state:
		State.IDLE:
			return "待命"
		State.MOVING_TO_NODE:
			return "前往采集"
		State.GATHERING:
			match target_res_type:
				"wood": return "伐木中"
				"stone": return "采石中"
				"coal": return "采煤中"
				"iron": return "采矿中"
				"herb": return "采药中"
				"spirit_stone": return "采灵石"
				"spirit_jade": return "采灵玉"
				"grain": return "耕作中"
				_: return "劳作中"
		State.CARRYING_TO_DEPOT:
			return "驻岗交货" if _delivery_remaining > 0.0 else "搬运归仓"
		State.MOVING_TO_POS:
			if envoy_neighbor_uid >= 0:
				return "出使·赴%s" % envoy_neighbor_name
			return "行进中"
		State.PATROL:
			if unit_role == "caravan":
				return "往返贸易"
			elif unit_role == "suzerain_guard":
				return "驻寨巡卫"
			elif health_state == "elderly_frail":
				return "漫步颐养"
			return "护山巡游" if _patrol_required() else "驻守待命"
		State.MOVING_TO_BEAST:
			return "趋前猎妖"
		State.HUNTING_BEAST:
			return "斩妖搏杀"
		State.MEDITATING:
			return "打坐吐纳"
		State.SECLUDED:
			return "闭关冲关"
		State.STUDYING_MANUAL:
			return "参悟功法"
		State.BREWING_ALCHEMY:
			return "驻炉炼丹"
		State.CRAFTING:
			return "画符温器"
		State.SWORD_PATROL:
			return "御剑巡山"
		State.EXPLORING_CAVE:
			if _returning_to_sect and _world_map:
				var vc: Vector2i = _world_map.get("valley_center") if _world_map.get("valley_center") != null else current_grid
				var dist_r := int(round(current_grid.distance_to(Vector2(vc)) * 10.0))
				return ("御剑归宗·距%d米" % dist_r) if _is_cultivator else ("徒步归宗·距%d米" % dist_r)
			if _waiting_cave_settle:
				return "洞口候命·待结算"
			if target_cave_grid.x >= 0:
				var dist_m := int(round(current_grid.distance_to(Vector2(target_cave_grid)) * 10.0))
				return "探秘赴程·距%d米" % dist_m
			return "御剑探洞"
		State.RESTING:
			return "茶肆歇息"
		State.SICK_REST:
			return "风寒·罢工" if illness_name == "风寒" else "染疾·罢工"
		State.WARMING_UP:
			return "烤火取暖"
		State.HEALING_PATIENT:
			return "悬壶行医"
		State.BUILDING:
			return "施工营建" if _arrived_at_order_spot else "前往工地"
		State.ROAD_BUILDING:
			return "修筑道路" if _arrived_at_order_spot else "前往筑路"
		State.WORKING_BUILDING:
			return "驻守劳作" if _arrived_at_order_spot else "前往上工"
	return "待命"


func _get_carry_text() -> String:
	if carry_amount <= 0.0 or carry_type.is_empty():
		return "空手"
	const NAMES := {"wood": "木", "stone": "石", "coal": "煤", "iron": "铁", "herb": "药", "grain": "粮", "spirit_stone": "灵石", "spirit_jade": "灵玉"}
	return "%s %.0f" % [NAMES.get(carry_type, carry_type), carry_amount]


func _update_label() -> void:
	if _label == null:
		return
	if visitor_uid >= 0:
		_label.visible = true
		_label.text = "【散修来客·%s·点击结交】" % unit_name
		_label.add_theme_color_override("font_color", Color("#3ea88e"))
	elif ai_settlement_uid >= 0:
		_label.visible = true
		_label.text = ai_label_prefix if not ai_label_prefix.is_empty() else "[邻村·%s]" % unit_name
		_label.add_theme_color_override("font_color", _aura_color)
	elif unit_role == "caravan":
		_label.visible = true
		_label.text = "[商队·%s]" % (caravan_neighbor_name if not caravan_neighbor_name.is_empty() else unit_name)
		_label.add_theme_color_override("font_color", Color("#f0cc7a"))
	elif envoy_neighbor_uid >= 0:
		_label.visible = true
		_label.text = "[使者·赴%s] %s" % [envoy_neighbor_name, unit_name]
		_label.add_theme_color_override("font_color", Color("#f0cc7a"))
	elif unit_role == "suzerain_guard":
		_label.visible = true
		_label.text = "[上宗护法] %s" % unit_name
		_label.add_theme_color_override("font_color", Color("#3ea88e"))
	elif is_prodigy:
		_label.visible = true
		_label.text = unit_name
		_label.add_theme_color_override("font_color", Color("#f0cc7a"))
	elif health_state == "sick" and resident_uid >= 0:
		_label.visible = true
		_label.text = "[%s·罢工] %s" % [illness_name if not illness_name.is_empty() else "染疾", unit_name]
		_label.add_theme_color_override("font_color", Color("#ef4444"))
	elif is_cold and not _is_cultivator and resident_uid >= 0:
		_label.visible = true
		_label.text = "[受寒] %s" % unit_name
		_label.add_theme_color_override("font_color", Color("#7dd3fc"))
	elif is_selected:
		_label.visible = true
		_label.text = "%s · %s" % [unit_name, _get_state_text()]
		_label.add_theme_color_override("font_color", Color("#3ea88e"))
	elif state == State.IDLE and unit_role == "mortal":
		_label.visible = true
		_label.text = "待命"
		_label.add_theme_color_override("font_color", Color("#d8ae58"))
	else:
		_label.visible = false


# ==================== RTS COMMAND API ====================

func _refresh_gather_profile() -> void:
	if target_res_type.is_empty():
		_gather_speed_mult = 1.0
		_current_gather_duration = GATHER_DURATION
		return
	var prof: Dictionary = GameState.get_best_gather_profile(target_res_type, current_grid)
	var tr_info := GeneticsSystem.get_mortal_trait_info(_get_resident_dict())
	_gather_speed_mult = maxf(0.4, float(prof.get("speed_mult", 1.0)) * float(tr_info.get("gather_mult", 1.0)))
	_current_gather_duration = GATHER_DURATION / _gather_speed_mult
	if preferred_depot_uid < 0 and int(prof.get("depot_uid", -1)) >= 0:
		preferred_depot_uid = int(prof.get("depot_uid", -1))


func command_gather_node(node_uid: int, depot_uid: int = -1, post_uid: int = -1) -> void:
	if _world_map == null:
		return
	_manual_hold = false
	var rnode: Dictionary = _world_map.call("get_resource_node_by_uid", node_uid)
	if rnode.is_empty() or bool(rnode.get("depleted", false)):
		return
	if depot_uid < 0 and resident_uid >= 0:
		GameState.unassign_worker(resident_uid)
	work_post_uid = post_uid
	mobile_hauler = post_uid >= 0 and _world_map.can_haul(self)
	target_node_uid = node_uid
	target_building_uid = -1
	target_beast_uid = -1
	preferred_depot_uid = depot_uid
	target_res_type = String(rnode.get("res_type", "wood"))
	_refresh_gather_profile()

	var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", rnode.grid_pos, current_grid)
	if _set_path_to(approach_g):
		_change_state(State.MOVING_TO_NODE)
	else:
		_change_state(State.IDLE)


func command_work_building(b_uid: int, sync_assign: bool = true) -> void:
	_manual_hold = false
	var b := GameState.get_building_by_uid(b_uid)
	if b.is_empty() or _world_map == null:
		return
	if bool(b.get("under_construction", false)):
		command_build_site(b_uid, sync_assign)
		return
	if sync_assign and resident_uid >= 0 and GameState.get_building_worker_capacity(b) > 0:
		if not GameState.assign_worker_to_building(resident_uid, b_uid):
			_auto_assign_cooldown = 2.0
			return
	var bid := String(b.get("id", ""))
	if bid in ["lumber", "lumber_mill", "spirit_timber_yard"]:
		var n: Dictionary = _world_map.call("find_nearest_resource", "wood", b.grid_pos)
		if not n.is_empty():
			command_gather_node(int(n.uid), b_uid, b_uid)
			return
	elif bid in ["coal_pit", "deep_coal_mine"]:
		var nc: Dictionary = _world_map.call("find_nearest_resource", "coal", b.grid_pos)
		if not nc.is_empty():
			command_gather_node(int(nc.uid), b_uid, b_uid)
			return
	elif bid in ["mine", "iron_foundry_mine"]:
		var n2: Dictionary = _world_map.call("find_nearest_resource", "iron", b.grid_pos)
		if n2.is_empty():
			n2 = _world_map.call("find_nearest_resource", "stone", b.grid_pos)
		if not n2.is_empty():
			command_gather_node(int(n2.uid), b_uid, b_uid)
			return
	elif bid == "spirit_vein_mine":
		var nj: Dictionary = _world_map.call("find_nearest_resource", "spirit_jade", b.grid_pos)
		if nj.is_empty():
			nj = _world_map.call("find_nearest_resource", "spirit_stone", b.grid_pos)
		if not nj.is_empty():
			command_gather_node(int(nj.uid), b_uid, b_uid)
			return
	elif bid in ["herb_garden", "immortal_herb_terrace"]:
		var n3: Dictionary = _world_map.call("find_nearest_resource", "herb", b.grid_pos)
		if not n3.is_empty():
			command_gather_node(int(n3.uid), b_uid, b_uid)
			return
	elif bid in ["farm", "waterwheel_farm", "city_granary"]:
		work_post_uid = b_uid
		mobile_hauler = false
		target_building_uid = b_uid
		preferred_depot_uid = b_uid
		target_node_uid = -1
		target_beast_uid = -1
		target_road_grid = Vector2i(-1, -1)
		target_res_type = "grain"
		_refresh_gather_profile()
		var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", b.grid_pos, current_grid)
		if _set_path_to(approach_g):
			_change_state(State.MOVING_TO_NODE)
		else:
			_change_state(State.IDLE)
		return

	if GameState.get_building_worker_capacity(b) > 0:
		target_building_uid = b_uid
		preferred_depot_uid = b_uid
		target_node_uid = -1
		target_beast_uid = -1
		target_cave_uid = -1
		target_road_grid = Vector2i(-1, -1)
		target_res_type = ""
		var approach_w: Vector2i = _world_map.call("find_adjacent_walkable", b.grid_pos, current_grid)
		if approach_w == current_grid:
			_arrived_at_order_spot = true
			_clear_route()
		elif _set_path_to(approach_w):
			_arrived_at_order_spot = false
		else:
			_arrived_at_order_spot = true
			_clear_route()
		_change_state(State.WORKING_BUILDING)
		return

	# Generic building move order
	command_move_to(b.grid_pos)


func _find_reachable_adjacent_and_path(target_g: Vector2i, allow_center: bool = false) -> bool:
	if _world_map == null:
		return false
	if current_grid.distance_to(target_g) <= 1.5 and (current_grid != target_g or allow_center):
		_arrived_at_order_spot = true
		_clear_route()
		return true
	var candidates: Array[Vector2i] = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var c := Vector2i(target_g.x + dx, target_g.y + dy)
			if _world_map.call("is_in_bounds", c) and not _world_map.call("is_point_blocked", c):
				candidates.append(c)
	candidates.sort_custom(func(a: Vector2i, b_pt: Vector2i) -> bool:
		return a.distance_squared_to(current_grid) < b_pt.distance_squared_to(current_grid)
	)
	if candidates.is_empty():
		var approach: Vector2i = _world_map.find_adjacent_walkable(target_g, current_grid)
		if approach.distance_to(target_g) <= 2.5 and not _world_map.is_point_blocked(approach):
			candidates.append(approach)
	if allow_center and not _world_map.is_point_blocked(target_g) and target_g not in candidates:
		candidates.push_front(target_g)
	return _try_site_approaches(candidates)


func _try_site_approaches(candidates: Array[Vector2i]) -> bool:
	while not candidates.is_empty():
		var c: Vector2i = candidates.pop_front()
		if c == current_grid:
			_arrived_at_order_spot = true
			_clear_route()
			return true
		if _set_path_to(c):
			if _path_pending:
				_alternate_approaches = candidates
			_arrived_at_order_spot = false
			return true
	return false


func command_build_site(b_uid: int, sync_assign: bool = true) -> void:
	if _world_map == null or b_uid < 0:
		return
	var b := GameState.get_building_by_uid(b_uid)
	if b.is_empty() or not bool(b.get("under_construction", false)):
		return
	if sync_assign and resident_uid >= 0 and not GameState.assign_worker_to_building(resident_uid, b_uid):
		_auto_assign_cooldown = 2.0
		return
	_manual_hold = false
	target_node_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	preferred_depot_uid = -1
	target_road_grid = Vector2i(-1, -1)
	target_res_type = ""
	target_building_uid = b_uid
	_build_tick = 0.0
	_build_speed_popup_shown = false
	if not _find_reachable_adjacent_and_path(b.grid_pos, false):
		target_building_uid = -1
		if sync_assign and resident_uid >= 0:
			GameState.unassign_worker(resident_uid)
		_arrived_at_order_spot = false
		_clear_route()
		_change_state(State.IDLE)
		return
	_change_state(State.BUILDING)


func command_build_road(road_grid: Vector2i) -> void:
	if _world_map == null or road_grid.x < 0:
		return
	var rd: Variant = GameState.roads.get(road_grid, {})
	if not (rd is Dictionary) or not bool((rd as Dictionary).get("under_construction", false)):
		return
	_manual_hold = false
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	preferred_depot_uid = -1
	target_res_type = ""
	target_road_grid = road_grid
	_build_tick = 0.0
	_build_speed_popup_shown = false
	if not _find_reachable_adjacent_and_path(road_grid, true):
		target_road_grid = Vector2i(-1, -1)
		_arrived_at_order_spot = false
		_clear_route()
		_change_state(State.IDLE)
		return
	_change_state(State.ROAD_BUILDING)


func _get_resident_dict() -> Dictionary:
	if resident_uid < 0:
		return {}
	for r in GameState.residents:
		if int(r.get("uid", -1)) == resident_uid:
			return r
	return {}


func try_auto_assign() -> bool:
	if _manual_hold:
		return false
	if String(_get_resident_dict().get("job", "")) == "militia":
		return false
	if _world_map == null or resident_uid < 0 or visitor_uid >= 0 or away_months > 0 or health_state != "healthy":
		return false
	if _is_cultivator and cultivator_order != "idle":
		return false
	_auto_assign_cooldown = 1.5 + 0.1 * (uid % 6)
	var assign: Dictionary = GameState.get_next_auto_assignment(resident_uid)
	var atype := String(assign.get("type", "idle"))
	match atype:
		"build":
			command_build_site(int(assign.get("target_uid", -1)), true)
			return true
		"road":
			command_build_road(assign.get("grid_pos", Vector2i(-1, -1)))
			return true
		"work":
			command_work_building(int(assign.get("target_uid", -1)), true)
			return true
		"gather":
			var rtype := String(assign.get("res_type", "wood"))
			var nr: Dictionary = _world_map.call("find_nearest_resource", rtype, current_grid)
			if not nr.is_empty():
				command_gather_node(int(nr.uid), -1, AUTO_GATHER_POST)
				return true
	_auto_assign_cooldown = 2.0
	return false


func command_move_to(grid_pos: Vector2i) -> void:
	envoy_neighbor_uid = -1
	envoy_neighbor_name = ""
	envoy_target_grid = Vector2i(-1, -1)
	fetch_water_target = Vector2i(-1, -1)
	_move_leg_count = 0
	_stall_recoveries = 0
	if resident_uid >= 0:
		GameState.unassign_worker(resident_uid)
	if _is_cultivator:
		cultivator_order = "idle"
		if resident_uid >= 0 and GameState.has_method("set_resident_cultivator_order"):
			GameState.set_resident_cultivator_order(resident_uid, "idle")
	_manual_hold = true
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	preferred_depot_uid = -1
	var goal_g := grid_pos
	if _world_map and _world_map.has_method("is_point_blocked") and _world_map.call("is_point_blocked", goal_g):
		goal_g = _world_map.call("find_adjacent_walkable", goal_g, current_grid)
	if _set_path_to(goal_g):
		_change_state(State.MOVING_TO_POS)
	else:
		_change_state(State.IDLE)


func command_hunt_beast(beast_uid: int) -> void:
	if _world_map == null:
		return
	_manual_hold = false
	var beast: Dictionary = _world_map.call("get_wild_beast_by_uid", beast_uid)
	if beast.is_empty():
		return
	target_node_uid = -1
	target_building_uid = -1
	preferred_depot_uid = -1
	target_beast_uid = beast_uid
	_hunt_cooldown = 0.15
	var b_grid: Vector2i = beast.get("grid_pos", current_grid)
	var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", b_grid, current_grid)
	if _set_path_to(approach_g):
		_change_state(State.MOVING_TO_BEAST)
	elif current_grid.distance_to(Vector2(b_grid)) <= 2.2:
		_change_state(State.HUNTING_BEAST)
	else:
		_change_state(State.IDLE)


func command_fetch_water(shore_grid: Vector2i) -> void:
	envoy_neighbor_uid = -1
	envoy_neighbor_name = ""
	envoy_target_grid = Vector2i(-1, -1)
	if resident_uid >= 0:
		GameState.unassign_worker(resident_uid)
	_manual_hold = false
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	preferred_depot_uid = -1
	fetch_water_target = shore_grid
	if _set_path_to(shore_grid):
		_change_state(State.MOVING_TO_POS)
	else:
		fetch_water_target = Vector2i(-1, -1)
		_change_state(State.IDLE)


func _tick_militia_ai() -> bool:
	if _world_map == null or _manual_hold:
		return false
	var res := _get_resident_dict()
	if String(res.get("job", "")) != "militia":
		return false
	if GameState.militia_mode == "scout":
		var frontier: Vector2i = _world_map.call("find_nearest_unexplored_frontier", current_grid, 56)
		if frontier.x >= 0 and _set_path_to(frontier):
			_militia_ai_cooldown = 1.4
			_change_state(State.MOVING_TO_POS)
			return true
	var vc: Vector2i = GameState.valley_center
	for _a in range(6):
		var ang := randf() * TAU
		var rad := randf_range(7.0, 11.0)
		var cand := vc + Vector2i(int(round(cos(ang) * rad)), int(round(sin(ang) * rad)))
		if not _world_map.call("is_point_blocked", cand) and _set_path_to(cand):
			_militia_ai_cooldown = 2.6
			_change_state(State.MOVING_TO_POS)
			return true
	_militia_ai_cooldown = 2.0
	return false


func stop_orders() -> void:
	_manual_hold = false
	fetch_water_target = Vector2i(-1, -1)
	if resident_uid >= 0:
		GameState.unassign_worker(resident_uid)
	_saved_order.clear()
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	target_cave_grid = Vector2i(-1, -1)
	target_road_grid = Vector2i(-1, -1)
	preferred_depot_uid = -1
	target_res_type = ""
	cultivator_order = "idle"
	_arrived_at_order_spot = false
	_auto_assign_cooldown = 6.0
	_clear_route()
	_change_state(State.IDLE)


func command_cultivator_order(order_type: String, sync_gamestate: bool = true) -> void:
	if _world_map == null:
		return
	_manual_hold = false
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	preferred_depot_uid = -1
	target_res_type = ""
	cultivator_order = order_type
	if sync_gamestate and resident_uid >= 0:
		# The map handles resident_order_changed synchronously.
		if GameState.set_resident_cultivator_order(resident_uid, order_type):
			return

	var next_st := int(CULTIVATION_STATES.get(order_type, State.IDLE))
	if next_st == State.IDLE:
		stop_orders()
		return

	if next_st == State.HEALING_PATIENT:
		_arrived_at_order_spot = false
		_heal_target_uid = -1
		_clear_route()
		_change_state(State.HEALING_PATIENT)
		return

	if next_st == State.SWORD_PATROL:
		_arrived_at_order_spot = true
		_clear_route()
		_change_state(State.SWORD_PATROL)
		return

	var spot: Vector2i = _world_map.call("find_cultivator_order_spot", order_type, current_grid)
	if spot.x >= 0 and spot != current_grid and _set_path_to(spot):
		_arrived_at_order_spot = false
	else:
		_arrived_at_order_spot = true
		_clear_route()
	_change_state(next_st)


func command_explore_cave(cave_uid: int, cave_grid: Vector2i) -> void:
	if _world_map == null or cave_uid <= 0:
		return
	_manual_hold = false
	_returning_to_sect = false
	_waiting_cave_settle = false
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	preferred_depot_uid = -1
	target_res_type = ""
	target_cave_uid = cave_uid
	target_cave_grid = cave_grid
	_arrived_at_order_spot = false
	var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", cave_grid, current_grid)
	if _set_path_to(approach_g):
		_change_state(State.EXPLORING_CAVE)
	else:
		# Cultivators fly on flying swords over rivers/cliffs directly to the cave
		_final_move_goal = approach_g
		_waypoints = [_world_map.call("grid_to_world_elevated", approach_g)]
		_wp_idx = 0
		_last_dist_to_wp = 999999.0
		_change_state(State.EXPLORING_CAVE)


func command_envoy_neighbor(n_uid: int, target_g: Vector2i, n_name: String) -> void:
	if _world_map == null or n_uid < 0:
		return
	if resident_uid >= 0:
		GameState.unassign_worker(resident_uid)
	_manual_hold = false
	_move_leg_count = 0
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	preferred_depot_uid = -1
	envoy_neighbor_uid = n_uid
	envoy_neighbor_name = n_name
	envoy_target_grid = target_g
	var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", target_g, current_grid)
	if not _set_path_to(approach_g):
		_final_move_goal = approach_g
		_waypoints = [_world_map.call("grid_to_world_elevated", approach_g)]
		_wp_idx = 0
		_last_dist_to_wp = 999999.0
	_change_state(State.MOVING_TO_POS)
	_update_label()


func command_return_to_sect() -> void:
	if _world_map == null:
		return
	_waiting_cave_settle = false
	_returning_to_sect = true
	_manual_hold = false
	target_cave_uid = -1
	target_cave_grid = Vector2i(-1, -1)
	var vc: Vector2i = _world_map.get("valley_center") if _world_map.get("valley_center") != null else current_grid
	var home_g: Vector2i = _world_map.call("find_adjacent_walkable", vc, current_grid)
	if not _set_path_to(home_g):
		_final_move_goal = home_g
		_waypoints = [_world_map.call("grid_to_world_elevated", home_g)]
		_wp_idx = 0
		_last_dist_to_wp = 999999.0
	_change_state(State.EXPLORING_CAVE)
	_update_label()


func _snapshot_active_order() -> void:
	if not _saved_order.is_empty() or state in [State.RESTING, State.SICK_REST]:
		return
	match state:
		State.GATHERING, State.MOVING_TO_NODE, State.CARRYING_TO_DEPOT:
			_saved_order = {
				"kind": "gather",
				"node_uid": target_node_uid,
				"post_uid": work_post_uid,
				"building_uid": target_building_uid,
				"depot_uid": preferred_depot_uid,
				"res_type": target_res_type,
			}
		State.BUILDING:
			_saved_order = {
				"kind": "build",
				"building_uid": target_building_uid,
			}
		State.ROAD_BUILDING:
			_saved_order = {
				"kind": "road",
				"road_grid": target_road_grid,
			}
		State.WORKING_BUILDING:
			_saved_order = {
				"kind": "work_bldg",
				"building_uid": target_building_uid,
			}
		State.MEDITATING, State.SECLUDED, State.STUDYING_MANUAL, State.BREWING_ALCHEMY, State.CRAFTING, State.SWORD_PATROL:
			if cultivator_order != "idle":
				_saved_order = {
					"kind": "cultivator",
					"order": cultivator_order,
				}
		_:
			if _is_cultivator and cultivator_order != "idle":
				_saved_order = {
					"kind": "cultivator",
					"order": cultivator_order,
				}


func _resume_saved_order() -> bool:
	if _saved_order.is_empty() or _world_map == null:
		return false
	var ord_d := _saved_order.duplicate(true)
	_saved_order.clear()
	var kind := String(ord_d.get("kind", ""))
	var post := int(ord_d.get("building_uid", -1)) if kind == "work_bldg" else int(ord_d.get("post_uid", -1))
	if post > 0 and post != int(_get_resident_dict().get("assigned_building_uid", -1)):
		return false
	match kind:
		"build":
			var buid := int(ord_d.get("building_uid", -1))
			var b := GameState.get_building_by_uid(buid)
			if not b.is_empty() and bool(b.get("under_construction", false)):
				command_build_site(buid, false)
				return true
		"road":
			var rg: Vector2i = ord_d.get("road_grid", Vector2i(-1, -1))
			var rd_v: Variant = GameState.roads.get(rg, {})
			if rd_v is Dictionary and bool((rd_v as Dictionary).get("under_construction", false)):
				command_build_road(rg)
				return true
		"work_bldg":
			var wb_uid := int(ord_d.get("building_uid", -1))
			var wb := GameState.get_building_by_uid(wb_uid)
			if not wb.is_empty():
				command_work_building(wb_uid, false)
				return true
		"gather":
			var nuid := int(ord_d.get("node_uid", -1))
			var duid := int(ord_d.get("depot_uid", -1))
			var buid_g := int(ord_d.get("building_uid", -1))
			var rtype := String(ord_d.get("res_type", ""))
			if nuid > 0:
				var rn: Dictionary = _world_map.call("get_resource_node_by_uid", nuid)
				if not rn.is_empty() and not bool(rn.get("depleted", false)):
					command_gather_node(nuid, duid, int(ord_d.get("post_uid", -1)))
					return true
			if buid_g > 0:
				var gb := GameState.get_building_by_uid(buid_g)
				if not gb.is_empty():
					command_work_building(buid_g, false)
					return true
			if not rtype.is_empty():
				var nr: Dictionary = _world_map.call("find_nearest_resource", rtype, current_grid)
				if not nr.is_empty():
					command_gather_node(int(nr.uid), duid, int(ord_d.get("post_uid", -1)))
					return true
		"cultivator":
			var co := String(ord_d.get("order", "idle"))
			if co != "idle":
				command_cultivator_order(co, false)
				return true
	return false


func command_rest() -> void:
	if _world_map == null:
		return
	_snapshot_active_order()
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	target_road_grid = Vector2i(-1, -1)
	preferred_depot_uid = -1
	target_res_type = ""
	var spot: Vector2i = _world_map.call("find_rest_spot", current_grid)
	if spot.x >= 0 and spot != current_grid and _set_path_to(spot):
		_arrived_at_order_spot = false
	else:
		_arrived_at_order_spot = true
		_clear_route()
	_change_state(State.RESTING)


func command_sick_rest() -> void:
	if _world_map == null:
		return
	_snapshot_active_order()
	target_node_uid = -1
	target_building_uid = -1
	target_beast_uid = -1
	target_cave_uid = -1
	target_road_grid = Vector2i(-1, -1)
	preferred_depot_uid = -1
	target_res_type = ""
	var spot: Vector2i = _world_map.call("find_sick_rest_spot", current_grid)
	if spot.x >= 0 and spot != current_grid and _set_path_to(spot):
		_arrived_at_order_spot = false
	else:
		_arrived_at_order_spot = true
		_clear_route()
	_change_state(State.SICK_REST)


func show_ephemeral_bubble(kind: String, popup_text: String = "", col: Color = Color("#f0cc7a"), dur: float = 2.6) -> void:
	if _bubble_sprite:
		var path := FX_STATUS_BOND_PATH if kind == "bond" else (FX_STATUS_LOVE_PATH if kind == "love" else FX_STATUS_REST_PATH)
		_bubble_sprite.texture = _load_fx_tex(path)
		_bubble_sprite.visible = _bubble_sprite.texture != null
		_ephemeral_bubble_timer = dur
	if not popup_text.is_empty() and _world_map and _world_map.has_method("_spawn_unit_popup"):
		_world_map.call("_spawn_unit_popup", position + Vector2(0, -68), popup_text, col)


func _update_fx_visibility() -> void:
	if _fx_bagua:
		_fx_bagua.visible = (state == State.MEDITATING and _arrived_at_order_spot)
	if _fx_seal:
		_fx_seal.visible = (state == State.SECLUDED and _arrived_at_order_spot)
	if _fx_sword:
		_fx_sword.visible = (state == State.SWORD_PATROL or (state == State.EXPLORING_CAVE and _is_cultivator))
	if _bubble_sprite and _ephemeral_bubble_timer <= 0.0:
		if state == State.SICK_REST or health_state == "sick":
			_bubble_sprite.texture = _load_fx_tex(FX_STATUS_SICK_PATH)
			_bubble_sprite.visible = _bubble_sprite.texture != null
		elif state == State.RESTING:
			_bubble_sprite.texture = _load_fx_tex(FX_STATUS_REST_PATH)
			_bubble_sprite.visible = _bubble_sprite.texture != null
		else:
			_bubble_sprite.visible = false


func get_micro_scatter() -> Vector2:
	var ang := float(uid) * 2.39996
	return Vector2(cos(ang), sin(ang)) * 15.0


func _clear_route() -> void:
	_waypoints.clear()
	_wp_idx = 0
	_alternate_approaches = []
	if _path_pending:
		_world_map.cancel_unit_path(self)
	_path_pending = false


func _set_path_to(dest_grid: Vector2i) -> bool:
	if _world_map == null:
		return false
	_clear_route()
	_final_move_goal = dest_grid
	if dest_grid != current_grid and not _world_map.reserve_unit_path(self):
		_path_pending = true
		return true
	return _solve_path()


func _solve_path() -> bool:
	_path_pending = false
	if current_grid == _final_move_goal:
		_waypoints.append(_world_map.grid_to_world_elevated(current_grid))
	else:
		_waypoints = _world_map.solve_unit_path(current_grid, _final_move_goal, _stall_recoveries > 0)
	if _waypoints.is_empty():
		return false
	if _stall_recoveries > 0:
		# A direct segment from a tile edge may graze an adjacent obstacle.
		# Retry from the tile center, following the exact grid path.
		_waypoints.push_front(_world_map.grid_to_world_elevated(current_grid))
	elif resident_uid >= 0 or ai_settlement_uid >= 0:
		_waypoints[-1] += get_micro_scatter()
	_wp_idx = 0
	_last_dist_to_wp = 999999.0
	return true


func resolve_pending_path() -> void:
	if not _path_pending:
		return
	var alternatives := _alternate_approaches
	_alternate_approaches = []
	if not _solve_path() and not _try_site_approaches(alternatives):
		_on_route_failed()


func _retry_destination() -> void:
	if not _set_path_to(_final_move_goal):
		_on_route_failed()


func _on_route_failed() -> void:
	_clear_route()
	# Do not treat an empty path as arrival at a distant resource / worksite.
	match state:
		State.EXPLORING_CAVE:
			_waypoints.append(_world_map.grid_to_world_elevated(_final_move_goal))
		State.PATROL, State.SWORD_PATROL:
			_state_timer = 0.0
		State.HEALING_PATIENT:
			_heal_cd = 1.0
		State.BUILDING, State.ROAD_BUILDING:
			if state == State.BUILDING and int(_get_resident_dict().get("assigned_building_uid", -1)) == target_building_uid:
				GameState.unassign_worker(resident_uid)
			target_building_uid = -1
			target_road_grid = Vector2i(-1, -1)
			_auto_assign_cooldown = 2.0
			if not _resume_saved_order():
				_change_state(State.IDLE)
		State.WARMING_UP:
			if not _resume_saved_order():
				_change_state(State.IDLE)
		State.CARRYING_TO_DEPOT:
			_deliver_to_depot()
		State.RESTING, State.SICK_REST, State.MEDITATING, State.SECLUDED, State.STUDYING_MANUAL, State.BREWING_ALCHEMY, State.CRAFTING:
			_arrived_at_order_spot = true
		_:
			_auto_assign_cooldown = 2.0
			_change_state(State.IDLE)


func _change_state(next_state: int) -> void:
	# A new order must not inherit time banked offscreen for the old task.
	_sim_elapsed = 0.0
	state = next_state
	if state not in [State.MOVING_TO_NODE, State.GATHERING, State.CARRYING_TO_DEPOT]:
		mobile_hauler = false
		work_post_uid = -1
	if state != State.CARRYING_TO_DEPOT:
		_delivery_remaining = 0.0
	if state in [State.IDLE, State.PATROL, State.GATHERING]:
		_clear_route()
	_state_timer = 0.0
	_gather_progress = 0.0
	_gather_sfx_tick = 0.0
	_repath_stall_timer = 0.0
	_stall_recoveries = 0
	_move_leg_count = 0
	_fx_tick = 0.0
	if state == State.GATHERING:
		_refresh_gather_profile()
	if _sprite:
		_sprite.position = Vector2.ZERO
		_sprite.rotation = 0.0
		match state:
			State.GATHERING, State.BUILDING, State.ROAD_BUILDING, State.WORKING_BUILDING:
				_sprite.texture = _tex_work
			State.CARRYING_TO_DEPOT:
				_sprite.texture = _tex_carry
			_:
				_sprite.texture = _tex_idle
		var dy_adj := 3.0 if (state == State.MEDITATING and _arrived_at_order_spot) else (-5.0 if (state == State.SWORD_PATROL or (state == State.EXPLORING_CAVE and _is_cultivator)) else 0.0)
		_sprite.offset = _sprite_base_offset(_sprite.texture, dy_adj)
	if _animator and _animator.has_sheet():
		_animator.set_base(_state_anim(false))
	_update_fx_visibility()
	_update_label()
	queue_redraw()


func _draw() -> void:
	var sun_p: Dictionary = SeasonClimateDataScript.get_sun_params(int(GameState.month) if GameState != null else 3, fmod(float(GameState.day if GameState != null else 1) * 0.27, 1.0))
	var sh_off := Vector2(float(sun_p.get("skew_x", 0.35)) * 4.5, 2.5)
	draw_set_transform(sh_off, 0.0, Vector2(1.0, 0.55))
	draw_circle(Vector2.ZERO, 8.5, sun_p.get("shadow_color", Color(0.02, 0.03, 0.05, 0.40)))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if is_selected:
		draw_arc(Vector2(0.0, 1.0), 14.0, 0.0, TAU, 24, Color("#3ea88e"), 2.2)
		draw_arc(Vector2(0.0, 1.0), 16.5, 0.0, TAU, 24, Color(0.941, 0.800, 0.478, 0.65), 1.2)
	if is_prodigy:
		var pulse := 0.72 + 0.28 * sin(_walk_phase * 2.5)
		draw_arc(Vector2(0.0, 0.0), 12.5, 0.0, TAU, 24, Color(0.941, 0.800, 0.478, 0.85 * pulse), 1.6)
	elif ai_settlement_uid >= 0:
		draw_arc(Vector2(0.0, 1.0), 10.5, 0.0, TAU, 20, Color(_aura_color.r, _aura_color.g, _aura_color.b, 0.82), 1.5)
	elif unit_role == "caravan":
		draw_arc(Vector2(0.0, 1.0), 11.0, 0.0, TAU, 20, Color(0.941, 0.800, 0.478, 0.78), 1.5)
	elif visitor_uid >= 0:
		draw_arc(Vector2(0.0, 1.0), 10.5, 0.0, TAU, 20, Color(0.243, 0.659, 0.557, 0.75), 1.4)
	elif _is_cultivator or unit_role == "suzerain_guard":
		var c_pulse := 0.65 + 0.25 * sin(_walk_phase * 2.0)
		draw_arc(Vector2(0.0, 1.0), 11.0, 0.0, TAU, 20, Color(_aura_color.r, _aura_color.g, _aura_color.b, 0.7 * c_pulse), 1.3)
	if state == State.GATHERING:
		var ratio := clampf(_gather_progress / maxf(0.1, _current_gather_duration), 0.0, 1.0)
		var bar_pos := Vector2(-15.0, -39.0)
		draw_rect(Rect2(bar_pos, Vector2(30.0, 4.0)), Color(0.05, 0.06, 0.08, 0.88))
		draw_rect(Rect2(bar_pos + Vector2(1.0, 1.0), Vector2(28.0 * ratio, 2.0)), Color("#f0cc7a"))
	if _is_cultivator and max_mp > 0.0:
		var bw := 28.0
		var hp_r := clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
		var mp_r := clampf(mp / maxf(1.0, max_mp), 0.0, 1.0)
		var hp_pos := Vector2(-bw * 0.5, _head_y - 6.0)
		draw_rect(Rect2(hp_pos, Vector2(bw, 3.5)), Color(0.05, 0.06, 0.08, 0.85))
		draw_rect(Rect2(hp_pos + Vector2(0.5, 0.5), Vector2((bw - 1.0) * hp_r, 2.5)), Color("#4ade80"))
		var mp_pos := hp_pos + Vector2(0.0, 4.0)
		draw_rect(Rect2(mp_pos, Vector2(bw, 3.0)), Color(0.05, 0.06, 0.08, 0.85))
		draw_rect(Rect2(mp_pos + Vector2(0.5, 0.5), Vector2((bw - 1.0) * mp_r, 2.0)), Color("#38bdf8"))


func _patrol_required() -> bool:
	if unit_role == "suzerain_guard" or unit_role == "caravan":
		return true
	if unit_role == "merchant" and merchant_target_buid >= 0:
		return true
	if ai_settlement_uid >= 0:
		return (unit_role == "ai_trader" and ai_trade_active) or (village_patrol and _sim_tier <= 1)
	return unit_role == "militia" and _sim_tier <= 1


func _process(delta: float) -> void:
	if not GameState.game_started or GameState.sim_speed <= 0 or away_months > 0 or _path_pending:
		return
	var speed := float(GameState.sim_speed)
	var tier: int = _world_map.unit_simulation_tier(position, current_grid)
	if tier != _sim_tier:
		_sim_tier = tier
		if _aura:
			_aura.process_mode = Node.PROCESS_MODE_INHERIT if tier == 0 else Node.PROCESS_MODE_DISABLED
		if tier == 0:
			_last_pos = position
			queue_redraw()
	_sim_elapsed += delta * speed
	if tier > 0 and not is_selected and state not in [State.HUNTING_BEAST, State.MOVING_TO_BEAST, State.SWORD_PATROL, State.HEALING_PATIENT]:
		# Real-time cadence near the camera, coarse simulation further away.
		# Wake up at production deadlines so panning away doesn't lose harvests.
		var interval := 0.1 if tier == 1 else (0.5 if tier == 2 else 1.0)
		var due := interval * speed
		if state == State.GATHERING:
			due = minf(due, _current_gather_duration - _gather_progress)
		elif _delivery_remaining > 0.0:
			due = minf(due, _delivery_remaining)
		elif _wp_idx < _waypoints.size() or state in [State.BUILDING, State.ROAD_BUILDING]:
			due = minf(due, 0.5)
		if _sim_elapsed < due:
			return
	var dt := _sim_elapsed
	_sim_elapsed = 0.0
	_state_timer += dt
	_walk_phase += dt * 4.5
	_fx_tick += dt
	if _is_cultivator and max_mp > 0.0 and mp < max_mp:
		mp = minf(max_mp, mp + mp_regen * dt * 0.25)

	if _fx_bagua and _fx_bagua.visible:
		_fx_bagua.rotation = fmod(_state_timer * 0.9, TAU)
		_fx_bagua.modulate.a = 0.72 + 0.24 * sin(_walk_phase * 1.4)
	if _fx_seal and _fx_seal.visible:
		_fx_seal.position.y = (_head_y - 4.0) + sin(_walk_phase * 1.2) * 3.0
		_fx_seal.modulate.a = 0.78 + 0.22 * sin(_walk_phase * 1.8)
	if _fx_sword and _fx_sword.visible:
		if _animator and _animator.has_sheet():
			_fx_sword.flip_h = _animator.flip_h
		elif _sprite:
			_fx_sword.flip_h = _sprite.flip_h
		_fx_sword.position.y = 2.0 + sin(_walk_phase * 2.0) * 1.8
	if _bubble_sprite and _bubble_sprite.visible:
		_bubble_sprite.position.y = (_head_y - 18.0) + sin(_walk_phase * 1.4) * 2.5
	if _ephemeral_bubble_timer > 0.0:
		_ephemeral_bubble_timer -= dt
		if _ephemeral_bubble_timer <= 0.0:
			_ephemeral_bubble_timer = 0.0
			_update_fx_visibility()

	if _sim_tier == 0 and (is_prodigy or _is_cultivator or state == State.GATHERING):
		queue_redraw()

	if _is_cultivator:
		warmth = 100.0
		is_cold = false
	elif resident_uid >= 0 and visitor_uid < 0 and ai_settlement_uid < 0 and GameState.has_method("get_tile_temperature"):
		var tile_t: float = float(GameState.get_tile_temperature(current_grid))
		var cold_thresh: float = -2.0 if bool(GameState.get("winter_clothes_active")) else 4.0
		if tile_t < cold_thresh:
			warmth = maxf(0.0, warmth - dt * clampf((cold_thresh - tile_t) * 0.45, 0.8, 5.0))
		else:
			warmth = minf(100.0, warmth + dt * 5.0)
		is_cold = warmth < 35.0
		if is_cold and health_state == "healthy" and not (state in [State.WARMING_UP, State.SICK_REST, State.RESTING]) and _world_map != null:
			var warm_spot: Vector2i = _world_map.call("find_nearest_warm_spot", current_grid)
			if warm_spot.x >= 0 and _set_path_to(warm_spot):
				_snapshot_active_order()
				_arrived_at_order_spot = false
				_change_state(State.WARMING_UP)

	if _heal_cd > 0.0:
		_heal_cd = maxf(0.0, _heal_cd - dt)

	match state:
		State.WARMING_UP:
			if not _arrived_at_order_spot:
				if _step_move(dt, 1.0):
					_arrived_at_order_spot = true
			else:
				warmth = minf(100.0, warmth + dt * 16.0)
				if warmth >= 90.0:
					is_cold = false
					if not _resume_saved_order():
						if not try_auto_assign():
							_change_state(State.IDLE)
		State.HEALING_PATIENT:
			if _is_cultivator and _world_map != null and _heal_cd <= 0.0:
				var sick_u: WorldUnit = _world_map.call("find_nearest_sick_unit", current_grid)
				if sick_u != null and is_instance_valid(sick_u):
					if current_grid.distance_to(Vector2(sick_u.current_grid)) > 2.0:
						if _waypoints.is_empty():
							_set_path_to(sick_u.current_grid)
						_step_move(dt, 1.3)
					else:
						_clear_route()
						VfxLibraryScript.spawn(_world_map.ysort_root, "tpl_lotus_bloom", sick_u.position, {"tint": Color("#4ade80"), "scale": 0.9})
						if GameState.has_method("cultivator_cure_resident"):
							GameState.cultivator_cure_resident(resident_uid, sick_u.resident_uid)
						_world_map.call("_spawn_unit_popup", sick_u.position + Vector2(0, -40), "妙手回春！", Color("#4ade80"))
						_heal_cd = 2.0
				elif not _waypoints.is_empty():
					_clear_route()
		State.IDLE:
			if _sprite and _sprite.visible:
				_sprite.position.y = sin(_walk_phase * 0.5) * 0.6
			if resident_uid >= 0 and visitor_uid < 0 and health_state == "healthy" and away_months <= 0:
				var r_idle := _get_resident_dict()
				if String(r_idle.get("job", "")) == "militia":
					if not _manual_hold:
						_militia_ai_cooldown -= dt
						if _militia_ai_cooldown <= 0.0:
							_tick_militia_ai()
					return
				if not _is_cultivator:
					_auto_assign_cooldown -= dt
					if _auto_assign_cooldown <= 0.0:
						try_auto_assign()
		State.BUILDING:
			if not _arrived_at_order_spot:
				if _step_move(dt, 1.25 if _is_cultivator else 1.0):
					var b_chk := GameState.get_building_by_uid(target_building_uid)
					var bg_chk: Vector2i = b_chk.get("grid_pos", _final_move_goal) if not b_chk.is_empty() else _final_move_goal
					if bg_chk.x >= 0 and current_grid.distance_to(Vector2(bg_chk)) <= 2.5:
						_arrived_at_order_spot = true
						_clear_route()
						_update_label()
					elif bg_chk.x >= 0 and _find_reachable_adjacent_and_path(bg_chk, false):
						pass
					else:
						target_building_uid = -1
						_change_state(State.IDLE)
			else:
				var b := GameState.get_building_by_uid(target_building_uid)
				if not b.is_empty() and current_grid.distance_to(Vector2(b.grid_pos)) > 2.5:
					_arrived_at_order_spot = false
					if not _find_reachable_adjacent_and_path(b.grid_pos, false):
						target_building_uid = -1
						_change_state(State.IDLE)
				elif b.is_empty() or not bool(b.get("under_construction", false)):
					var finished_uid := target_building_uid
					target_building_uid = -1
					if _is_cultivator and _resume_saved_order():
						pass
					elif not try_auto_assign():
						if not b.is_empty() and GameState.get_building_worker_capacity(b) > 0 and not _is_cultivator:
							command_work_building(finished_uid, true)
						else:
							_change_state(State.PATROL if _is_cultivator else State.IDLE)
				else:
					var res_d := _get_resident_dict()
					var mult: float = GameState.get_cultivator_build_speed_mult(res_d) if not res_d.is_empty() else 1.0
					if mult > 1.0 and not _build_speed_popup_shown and _world_map and _world_map.has_method("_spawn_unit_popup"):
						_build_speed_popup_shown = true
						_world_map.call("_spawn_unit_popup", position + Vector2(0.0, -46.0), "仙法营建 %.1fx" % mult, Color("#f0cc7a"))
					if _sprite and _sprite.visible:
						_sprite.rotation = sin(_walk_phase * 3.2) * 0.16
						_sprite.position.y = absf(sin(_walk_phase * 3.2)) * -2.2
					_build_tick += dt
					if _build_tick >= 0.25:
						GameState.advance_building_construction(target_building_uid, _build_tick * 3.2 * mult)
						_build_tick = 0.0
					if _fx_tick >= 0.85:
						_fx_tick = 0.0
						AudioManager.play_sfx("chop_wood", -14.0)
						if _world_map and _world_map.has_method("spawn_gather_burst"):
							_world_map.call("spawn_gather_burst", position + Vector2(0.0, -14.0), "wood")
		State.ROAD_BUILDING:
			if not _arrived_at_order_spot:
				if _step_move(dt, 1.25 if _is_cultivator else 1.0):
					if target_road_grid.x >= 0 and current_grid.distance_to(Vector2(target_road_grid)) <= 2.5:
						_arrived_at_order_spot = true
						_clear_route()
						_update_label()
					elif target_road_grid.x >= 0 and _find_reachable_adjacent_and_path(target_road_grid, true):
						pass
					else:
						target_road_grid = Vector2i(-1, -1)
						_change_state(State.IDLE)
			else:
				var rd_v: Variant = GameState.roads.get(target_road_grid, {})
				var rd: Dictionary = rd_v if rd_v is Dictionary else {}
				if not rd.is_empty() and target_road_grid.x >= 0 and current_grid.distance_to(Vector2(target_road_grid)) > 2.5:
					_arrived_at_order_spot = false
					if not _find_reachable_adjacent_and_path(target_road_grid, true):
						target_road_grid = Vector2i(-1, -1)
						_change_state(State.IDLE)
				elif rd.is_empty() or not bool(rd.get("under_construction", false)):
					target_road_grid = Vector2i(-1, -1)
					var next_rg: Vector2i = _world_map.call("find_nearest_incomplete_road", current_grid) if _world_map else Vector2i(-1, -1)
					if next_rg.x >= 0:
						command_build_road(next_rg)
					elif not try_auto_assign():
						_change_state(State.PATROL if _is_cultivator else State.IDLE)
				else:
					var res_d2 := _get_resident_dict()
					var mult2: float = GameState.get_cultivator_build_speed_mult(res_d2) if not res_d2.is_empty() else 1.0
					if mult2 > 1.0 and not _build_speed_popup_shown and _world_map and _world_map.has_method("_spawn_unit_popup"):
						_build_speed_popup_shown = true
						_world_map.call("_spawn_unit_popup", position + Vector2(0.0, -46.0), "仙法筑路 %.1fx" % mult2, Color("#f0cc7a"))
					if _sprite and _sprite.visible:
						_sprite.rotation = sin(_walk_phase * 2.8) * 0.14
						_sprite.position.y = absf(sin(_walk_phase * 2.8)) * -1.8
					_build_tick += dt
					if _build_tick >= 0.25:
						GameState.advance_road_construction(target_road_grid, _build_tick * 3.2 * mult2)
						_build_tick = 0.0
					if _fx_tick >= 0.85:
						_fx_tick = 0.0
						AudioManager.play_sfx("mine_rock", -14.0)
						if _world_map and _world_map.has_method("spawn_gather_burst"):
							_world_map.call("spawn_gather_burst", position + Vector2(0.0, -10.0), "stone")
		State.WORKING_BUILDING:
			if not _arrived_at_order_spot:
				if _step_move(dt):
					if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.0:
						_retry_destination()
					else:
						_arrived_at_order_spot = true
						_clear_route()
						_update_label()
			else:
				var wb := GameState.get_building_by_uid(target_building_uid)
				if wb.is_empty() or GameState.get_building_worker_capacity(wb) <= 0:
					target_building_uid = -1
					preferred_depot_uid = -1
					if not try_auto_assign():
						_change_state(State.PATROL if _is_cultivator else State.IDLE)
				else:
					if _sprite and _sprite.visible:
						_sprite.position.y = sin(_walk_phase * 1.4) * 1.1
					if _fx_tick >= 2.6:
						_fx_tick = 0.0
						if _world_map and _world_map.has_method("spawn_gather_burst"):
							_world_map.call("spawn_gather_burst", position + Vector2(0.0, -12.0), "herb")
		State.MOVING_TO_NODE:
			if _step_move(dt):
				if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.0:
					_retry_destination()
				else:
					_change_state(State.GATHERING)
		State.GATHERING:
			_step_gathering(dt)
		State.CARRYING_TO_DEPOT:
			if _delivery_remaining > 0.0:
				_delivery_remaining -= dt
				if _delivery_remaining <= 0.0:
					_deliver_to_depot()
			elif _step_move(dt):
				if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.0:
					_retry_destination()
				else:
					_deliver_to_depot()
		State.MOVING_TO_POS:
			if envoy_neighbor_uid >= 0 and _fx_tick >= 0.45:
				_fx_tick = 0.0
				var rem_d := int(round(current_grid.distance_to(Vector2(envoy_target_grid))))
				GameState.update_neighbor_envoy_distance(envoy_neighbor_uid, rem_d)
				if current_grid.distance_to(Vector2(envoy_target_grid)) <= 3.5:
					var done_uid := envoy_neighbor_uid
					envoy_neighbor_uid = -1
					envoy_neighbor_name = ""
					envoy_target_grid = Vector2i(-1, -1)
					GameState.complete_neighbor_first_contact(done_uid, resident_uid)
					_manual_hold = false
					command_return_to_sect()
					return
			var move_spd := 1.65 if (envoy_neighbor_uid >= 0 and _is_cultivator) else (1.25 if envoy_neighbor_uid >= 0 else 1.0)
			if _step_move(dt, move_spd):
				if envoy_neighbor_uid >= 0 and current_grid.distance_to(Vector2(envoy_target_grid)) <= 4.0:
					var done_uid2 := envoy_neighbor_uid
					envoy_neighbor_uid = -1
					envoy_neighbor_name = ""
					envoy_target_grid = Vector2i(-1, -1)
					GameState.complete_neighbor_first_contact(done_uid2, resident_uid)
					_manual_hold = false
					command_return_to_sect()
				elif _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 2.5 and _move_leg_count < 32:
					_move_leg_count += 1
					if not _set_path_to(_final_move_goal):
						if envoy_neighbor_uid >= 0:
							_waypoints = [_world_map.call("grid_to_world_elevated", _final_move_goal)]
							_wp_idx = 0
						else:
							_change_state(State.IDLE)
				else:
					if envoy_neighbor_uid >= 0:
						var done_uid3 := envoy_neighbor_uid
						envoy_neighbor_uid = -1
						envoy_neighbor_name = ""
						envoy_target_grid = Vector2i(-1, -1)
						GameState.complete_neighbor_first_contact(done_uid3, resident_uid)
						_manual_hold = false
						command_return_to_sect()
					elif fetch_water_target.x >= 0:
						fetch_water_target = Vector2i(-1, -1)
						GameState.fetch_water_delivery(resident_uid, 10.0)
						if _world_map and _world_map.has_method("_spawn_unit_popup"):
							_world_map.call("_spawn_unit_popup", position + Vector2(0.0, -38.0), "+10 清水", Color("#38bdf8"))
						_change_state(State.IDLE)
					else:
						_change_state(State.IDLE)
						if _world_map and _world_map.has_signal("selection_changed"):
							_world_map.call("_emit_selection_changed")
		State.MOVING_TO_BEAST:
			if _step_move(dt, 1.35 if _is_cultivator or unit_role == "suzerain_guard" else 1.0):
				_change_state(State.HUNTING_BEAST)
		State.HUNTING_BEAST:
			_step_hunting_beast(dt)
		State.MEDITATING, State.SECLUDED, State.STUDYING_MANUAL, State.BREWING_ALCHEMY, State.CRAFTING:
			if not _arrived_at_order_spot:
				if _step_move(dt, 1.25 if _is_cultivator else 1.0):
					if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.0:
						_retry_destination()
					else:
						_arrived_at_order_spot = true
						_clear_route()
						if _sprite:
							_sprite.offset = Vector2(0.0, -15.0 if state == State.MEDITATING else -18.0)
						_update_fx_visibility()
						_update_label()
			else:
				if _sprite and _sprite.visible:
					_sprite.position.y = sin(_walk_phase * 0.7) * (1.5 if state == State.MEDITATING else 1.0)
				if _fx_tick >= 1.4:
					_fx_tick = 0.0
					if state == State.BREWING_ALCHEMY and _world_map:
						_world_map.call("spawn_gather_burst", position + Vector2(0.0, -18.0), "spirit_jade")
					elif state == State.CRAFTING and _world_map:
						_world_map.call("spawn_gather_burst", position + Vector2(0.0, -18.0), "iron")
		State.RESTING, State.SICK_REST:
			if not _arrived_at_order_spot:
				if _step_move(dt, 0.85 if state == State.SICK_REST else 1.0):
					if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.0:
						_retry_destination()
					else:
						_arrived_at_order_spot = true
						_clear_route()
						_update_fx_visibility()
						_update_label()
			else:
				if _sprite and _sprite.visible:
					_sprite.position.y = sin(_walk_phase * 0.45) * 0.8
				if state == State.RESTING and _state_timer >= 8.0:
					if resident_uid >= 0 and GameState.has_method("finish_resident_rest"):
						GameState.finish_resident_rest(resident_uid)
					if not _resume_saved_order():
						if not try_auto_assign():
							_change_state(State.PATROL if _is_cultivator else State.IDLE)
		State.SWORD_PATROL:
			if _waypoints.is_empty() or _wp_idx >= _waypoints.size():
				if _state_timer >= _rng.randf_range(0.6, 1.4):
					var dest_sp: Vector2i = _world_map.call("request_patrol_destination", current_grid, _rng, "prodigy", job_id)
					_set_path_to(dest_sp)
					_state_timer = 0.0
			else:
				if _step_move(dt, 1.85):
					_clear_route()
					_state_timer = 0.0
			_beast_scan_timer += dt
			if _beast_scan_timer >= 0.45 and _world_map:
				_beast_scan_timer = 0.0
				var near_b: Dictionary = _world_map.call("find_nearest_beast_in_range", current_grid, 14.0)
				if not near_b.is_empty():
					command_hunt_beast(int(near_b.uid))
		State.EXPLORING_CAVE:
			if _waiting_cave_settle:
				_update_anim(dt)
				return
			var cave_spd := (2.6 if _returning_to_sect else 1.85) if _is_cultivator else (1.35 if _returning_to_sect else 1.2)
			if _fx_tick >= 0.5:
				_fx_tick = 0.0
				if target_cave_uid > 0 and target_cave_grid.x >= 0 and GameState.active_cave_dispatches.has(target_cave_uid):
					GameState.active_cave_dispatches[target_cave_uid]["dist_m"] = int(round(current_grid.distance_to(Vector2(target_cave_grid)) * 10.0))
				_update_label()
				if is_selected and _world_map and _world_map.has_method("_emit_selection_changed"):
					_world_map.call("_emit_selection_changed")
			if _step_move(dt, cave_spd):
				if _final_move_goal.x >= 0 and current_grid.distance_to(Vector2(_final_move_goal)) > 3.5:
					_retry_destination()
				elif _returning_to_sect:
					_returning_to_sect = false
					GameState.log_message.emit("【归宗】%s 已%s返回宗门。" % [unit_name, "御剑" if _is_cultivator else "徒步"], "jade")
					if _is_cultivator:
						_change_state(State.PATROL)
					else:
						_change_state(State.IDLE)
				else:
					var c_uid := target_cave_uid
					target_cave_uid = -1
					target_cave_grid = Vector2i(-1, -1)
					if c_uid > 0:
						_waiting_cave_settle = true
						_update_label()
						GameState.arrive_at_cave(c_uid, resident_uid)
					else:
						if _is_cultivator:
							_change_state(State.PATROL)
						else:
							_change_state(State.IDLE)
		State.PATROL:
			if not _patrol_required():
				# Visitors wait for recruitment. Idle residents and local guards
				# without a patrol route stay where they were posted.
				if _sim_tier == 0:
					_update_anim(dt)
				return
			if _waypoints.is_empty() or _wp_idx >= _waypoints.size():
				if _state_timer >= _rng.randf_range(1.4, 3.0):
					if unit_role == "merchant" and _world_map:
						var m_goal: Vector2i = merchant_exit_grid if _merchant_bought else merchant_home_grid
						if m_goal.x >= 0:
							if current_grid.distance_to(Vector2(m_goal)) <= 3.5:
								if not _merchant_bought:
									_merchant_bought = true
									if GameState.has_method("process_passing_merchant_purchase"):
										var pres: Dictionary = GameState.call("process_passing_merchant_purchase", merchant_target_buid)
										if bool(pres.get("ok", false)) and _world_map.has_method("_spawn_unit_popup"):
											_world_map.call("_spawn_unit_popup", position + Vector2(0, -44), "行商收购：%s" % String(pres.get("popup", "成交")), Color("#f0cc7a"))
									m_goal = merchant_exit_grid
								else:
									queue_free()
									return
							var step_m := Vector2(m_goal - current_grid)
							if step_m.length() > 14.0:
								step_m = step_m.normalized() * 14.0
							var hop_m := current_grid + Vector2i(int(round(step_m.x)), int(round(step_m.y)))
							var dest_m: Vector2i = _world_map.call("find_adjacent_walkable", hop_m, current_grid)
							if not _set_path_to(dest_m):
								_waypoints = [_world_map.call("grid_to_world_elevated", dest_m)]
								_wp_idx = 0
						_state_timer = 0.0
					elif unit_role == "caravan" and caravan_neighbor_uid >= 0 and _world_map:
						var goal_c: Vector2i = caravan_target_grid if _caravan_heading_to_neighbor else caravan_home_grid
						if goal_c.x >= 0:
							if current_grid.distance_to(Vector2(goal_c)) <= 4.5:
								if _caravan_heading_to_neighbor:
									_caravan_heading_to_neighbor = false
									if _world_map.has_method("_spawn_unit_popup"):
										_world_map.call("_spawn_unit_popup", position + Vector2(0, -42), "商队抵【%s】" % caravan_neighbor_name, Color("#6ec05f"))
								else:
									_caravan_heading_to_neighbor = true
									if GameState.has_method("on_caravan_trip_completed"):
										GameState.call("on_caravan_trip_completed", caravan_neighbor_uid)
									if _world_map.has_method("_spawn_unit_popup"):
										_world_map.call("_spawn_unit_popup", position + Vector2(0, -44), "商队归宗 · 通商获利", Color("#f0cc7a"))
								goal_c = caravan_target_grid if _caravan_heading_to_neighbor else caravan_home_grid
							var step_c := Vector2(goal_c - current_grid)
							if step_c.length() > 14.0:
								step_c = step_c.normalized() * 14.0
							var hop_c := current_grid + Vector2i(int(round(step_c.x)), int(round(step_c.y)))
							# Prefer road tile near hop_c when available
							var road_best := hop_c
							var road_best_d := 999999.0
							for ry in range(-2, 3):
								for rx in range(-2, 3):
									var rc := hop_c + Vector2i(rx, ry)
									if GameState.roads.has(rc) and not _world_map.call("is_point_blocked", rc):
										var rd := Vector2(rc).distance_to(Vector2(goal_c))
										if rd < road_best_d:
											road_best_d = rd
											road_best = rc
							var dest_c: Vector2i = road_best if road_best_d < 999999.0 else _world_map.call("find_adjacent_walkable", hop_c, current_grid)
							if not _set_path_to(dest_c):
								_waypoints = [_world_map.call("grid_to_world_elevated", dest_c)]
								_wp_idx = 0
						_state_timer = 0.0
					elif ai_settlement_uid >= 0 and _world_map:
						var dest_ai := ai_home_grid
						if unit_role == "ai_trader" and ai_trade_active:
							var goal_g: Vector2i = GameState.valley_center if _ai_heading_to_player else ai_home_grid
							if current_grid.distance_to(Vector2(goal_g)) <= 5.0:
								_ai_heading_to_player = not _ai_heading_to_player
								goal_g = GameState.valley_center if _ai_heading_to_player else ai_home_grid
							var step_v := Vector2(goal_g - current_grid)
							if step_v.length() > 14.0:
								step_v = step_v.normalized() * 14.0
							var hop_g := current_grid + Vector2i(int(round(step_v.x)), int(round(step_v.y)))
							dest_ai = _world_map.call("find_adjacent_walkable", hop_g, current_grid)
							if not _set_path_to(dest_ai):
								_waypoints = [_world_map.call("grid_to_world_elevated", dest_ai)]
								_wp_idx = 0
						else:
							var off_r := 5 if unit_role == "ai_guard" else 4
							var cand_ai := ai_home_grid + Vector2i(_rng.randi_range(-off_r, off_r), _rng.randi_range(-off_r, off_r))
							dest_ai = _world_map.call("find_adjacent_walkable", cand_ai, ai_home_grid)
							_set_path_to(dest_ai)
						_state_timer = 0.0
					else:
						var dest: Vector2i = _world_map.call("request_patrol_destination", current_grid, _rng, unit_role, job_id)
						_set_path_to(dest)
						_state_timer = 0.0
			else:
				if _step_move(dt):
					_clear_route()
					_state_timer = 0.0
			if unit_role == "suzerain_guard":
				_beast_scan_timer += dt
				if _beast_scan_timer >= 0.55 and _world_map:
					_beast_scan_timer = 0.0
					var threat: Dictionary = _world_map.call("find_nearest_beast_in_range", GameState.valley_center, 12.0)
					if threat.is_empty():
						threat = _world_map.call("find_nearest_beast_in_range", current_grid, 12.0)
					if not threat.is_empty():
						command_hunt_beast(int(threat.uid))
	if _sim_tier == 0:
		_update_anim(dt)


func _step_hunting_beast(dt: float) -> void:
	if _world_map == null or target_beast_uid <= 0:
		stop_orders()
		return
	var beast: Dictionary = _world_map.call("get_wild_beast_by_uid", target_beast_uid)
	if beast.is_empty():
		target_beast_uid = -1
		if cultivator_order == "sword_patrol":
			command_cultivator_order("sword_patrol", false)
		elif unit_role in ["outer_sword", "prodigy", "militia", "cultivator", "suzerain_guard"]:
			_change_state(State.PATROL)
		else:
			_change_state(State.IDLE)
		return

	var b_wpos: Vector2 = beast.get("world_pos", position)
	var to_beast := b_wpos - position
	if to_beast.length() > 58.0:
		var b_grid: Vector2i = beast.get("grid_pos", current_grid)
		var approach_g: Vector2i = _world_map.call("find_adjacent_walkable", b_grid, current_grid)
		if _set_path_to(approach_g):
			_change_state(State.MOVING_TO_BEAST)
			return

	if _animator and _animator.has_sheet():
		_animator.face(to_beast)
	if _sprite and _sprite.visible:
		_sprite.flip_h = to_beast.x < -2.0
		_sprite.rotation = sin(_walk_phase * 3.6) * 0.16
		_sprite.position.y = absf(sin(_walk_phase * 3.6)) * -3.0

	_hunt_cooldown -= dt
	if _hunt_cooldown > 0.0:
		return
	_hunt_cooldown = 0.72
	if _is_cultivator:
		play_cast()
	else:
		play_attack()
	AudioManager.play_attack_sfx(-11.0, false)
	var dmg: float = maxf(14.0, attack_power * (1.25 if _is_cultivator or unit_role == "suzerain_guard" else 0.65))
	var killed: bool = bool(_world_map.call("damage_wild_beast", target_beast_uid, dmg, position, resident_uid, unit_name))
	if killed:
		target_beast_uid = -1
		if cultivator_order == "sword_patrol":
			command_cultivator_order("sword_patrol", false)
		elif unit_role in ["outer_sword", "prodigy", "militia", "cultivator", "suzerain_guard"]:
			_change_state(State.PATROL)
		else:
			_change_state(State.IDLE)


func _step_gathering(dt: float) -> void:
	_gather_progress += dt
	_gather_sfx_tick += dt
	if _sprite and _sprite.visible:
		_sprite.rotation = sin(_walk_phase * 2.8) * 0.14
		_sprite.position.y = absf(sin(_walk_phase * 2.8)) * -2.0
	if _sim_tier == 0 and _gather_sfx_tick >= 0.85:
		_gather_sfx_tick = 0.0
		if target_res_type == "wood":
			AudioManager.play_sfx("chop_wood", -10.0)
		elif target_res_type in ["stone", "coal", "iron", "spirit_stone", "spirit_jade"]:
			AudioManager.play_sfx("mine_rock", -10.0)
		if _world_map and _world_map.has_method("spawn_gather_burst"):
			_world_map.call("spawn_gather_burst", position + Vector2(0.0, -14.0), target_res_type)

	if _gather_progress < _current_gather_duration:
		return

	if work_post_uid > 0 and not GameState.is_building_operational(GameState.get_building_by_uid(work_post_uid)):
		_change_state(State.IDLE)
		return
	# Complete gathering cycle and pick up cargo
	if target_building_uid > 0 and target_res_type == "grain":
		carry_type = "grain"
		carry_amount = 7.0
	elif target_node_uid > 0 and _world_map:
		var taken: Dictionary = _world_map.call("extract_from_resource_node", target_node_uid, 8.0)
		if taken.is_empty():
			# Try chaining to nearest similar resource node
			var nxt: Dictionary = _world_map.call("find_nearest_resource", target_res_type, current_grid)
			if not nxt.is_empty():
				command_gather_node(int(nxt.uid), preferred_depot_uid, work_post_uid)
			else:
				stop_orders()
			return
		carry_type = String(taken.get("res_type", "wood"))
		carry_amount = float(taken.get("amount", 6.0))
	else:
		stop_orders()
		return

	# Walk back to best matching depot (multi-tier aware via GameState.get_best_gather_profile)
	var prof: Dictionary = GameState.get_best_gather_profile(carry_type, current_grid)
	var prof_depot_uid := int(prof.get("depot_uid", -1))
	if prof_depot_uid >= 0:
		preferred_depot_uid = prof_depot_uid
		var dpos: Vector2i = prof.get("depot_pos", current_grid)
		if work_post_uid >= 0 and not mobile_hauler:
			# The same stock is extracted exactly once. Model the transport delay
			# instead of asking every worker to walk to storage and back.
			var dist := position.distance_to(_world_map.grid_to_world_elevated(dpos))
			var travel := maxf(0.0, dist - 54.0) / (move_speed * GameState.get_road_speed_mult(current_grid))
			_delivery_remaining = maxf(0.1, travel * 2.0)
			_change_state(State.CARRYING_TO_DEPOT)
			return
		var dest_g: Vector2i = _world_map.call("find_adjacent_walkable", dpos, current_grid)
		if _set_path_to(dest_g):
			_change_state(State.CARRYING_TO_DEPOT)
			return
	var depot: Dictionary = _world_map.call("find_best_depot", carry_type, current_grid, preferred_depot_uid)
	if not depot.is_empty():
		preferred_depot_uid = int(depot.uid)
		var dest_g2: Vector2i = _world_map.call("find_adjacent_walkable", depot.grid_pos, current_grid)
		if _set_path_to(dest_g2):
			_change_state(State.CARRYING_TO_DEPOT)
			return
	# Fallback deliver directly if path blocked
	_deliver_to_depot()


func _deposit_cargo() -> void:
	if carry_amount > 0.0 and not carry_type.is_empty():
		var deliver_pos := current_grid
		var depot := GameState.get_building_by_uid(preferred_depot_uid)
		if not depot.is_empty():
			deliver_pos = depot.grid_pos
		var res := GameState.deliver_harvest(carry_type, carry_amount, preferred_depot_uid, unit_name, deliver_pos)
		var actual := float(res.get("amount", 0.0))
		if actual > 0.0 and _sim_tier == 0 and _world_map and _world_map.has_method("spawn_harvest_popup"):
			_world_map.call("spawn_harvest_popup", deliver_pos, carry_type, actual)
	carry_amount = 0.0
	carry_type = ""


func _deliver_to_depot() -> void:
	_deposit_cargo()
	if work_post_uid > 0 and not GameState.is_building_operational(GameState.get_building_by_uid(work_post_uid)):
		_change_state(State.IDLE)
		return
	if target_building_uid > 0:
		_change_state(State.GATHERING)
	elif target_node_uid > 0 and _world_map:
		var rnode: Dictionary = _world_map.call("get_resource_node_by_uid", target_node_uid)
		if not rnode.is_empty() and not bool(rnode.get("depleted", false)):
			if work_post_uid >= 0 and not mobile_hauler:
				mobile_hauler = _world_map.can_haul(self)
				_change_state(State.GATHERING)
			else:
				command_gather_node(target_node_uid, preferred_depot_uid, work_post_uid)
			return
		var nxt: Dictionary = _world_map.call("find_nearest_resource", target_res_type, current_grid)
		if not nxt.is_empty():
			command_gather_node(int(nxt.uid), preferred_depot_uid, work_post_uid)
		else:
			stop_orders()
	else:
		stop_orders()


func _step_move(dt: float, speed_scale: float = 1.0) -> bool:
	if _path_pending:
		return false
	if _wp_idx >= _waypoints.size():
		return true

	# Far from the camera advance by elapsed distance along the planned route.
	# No per-pixel collision checks, animation updates or trail effects.
	if _sim_tier >= 2 and not is_selected and state not in [State.MOVING_TO_BEAST, State.SWORD_PATROL]:
		return _step_remote_route(dt, speed_scale)
	var road_mult: float = GameState.get_road_speed_mult(current_grid)
	var tr_spd := float(GeneticsSystem.get_mortal_trait_info(_get_resident_dict()).get("move_mult", 1.0)) if resident_uid >= 0 else 1.0
	var eff_speed := move_speed * speed_scale * road_mult * tr_spd
	var wp: Vector2 = _waypoints[_wp_idx]
	var to_wp := wp - position
	var dist := to_wp.length()
	var arrive_radius := maxf(4.5, eff_speed * dt)
	if dist <= arrive_radius:
		position = wp
		if _world_map and _world_map.has_method("world_to_grid"):
			current_grid = _world_map.call("world_to_grid", position)
		_wp_idx += 1
		_repath_stall_timer = 0.0
		_last_dist_to_wp = 999999.0
		if _wp_idx >= _waypoints.size():
			return true
		return false

	var dir := to_wp / dist
	var next_pos := position + dir * eff_speed * dt
	var blocked := false
	if _world_map and _world_map.has_method("world_to_grid") and _world_map.has_method("is_point_blocked"):
		var next_g: Vector2i = _world_map.call("world_to_grid", next_pos)
		if next_g != current_grid and next_g != _final_move_goal and bool(_world_map.call("is_point_blocked", next_g)):
			blocked = true
		else:
			position = next_pos
			if next_g != current_grid:
				_stall_recoveries = 0
			current_grid = next_g
	else:
		position = next_pos
	if _sprite and _sprite.visible:
		_sprite.flip_h = dir.x < -0.05
		_sprite.position.y = absf(sin(_walk_phase * 2.5)) * -2.2

	if not blocked and dist < _last_dist_to_wp - 0.4:
		_last_dist_to_wp = dist
		_repath_stall_timer = 0.0
	else:
		_repath_stall_timer += dt * (4.0 if blocked else 1.0)
		if _repath_stall_timer >= 0.65:
			_repath_stall_timer = 0.0
			_stall_recoveries += 1
			if _stall_recoveries >= 4:
				_stall_recoveries = 0
				_on_route_failed()
				return false
			if _final_move_goal.x >= 0:
				_retry_destination()
	return false

func _step_remote_route(dt: float, speed_scale: float) -> bool:
	while dt > 0.0 and _wp_idx < _waypoints.size():
		var wp := _waypoints[_wp_idx]
		var speed := move_speed * speed_scale * GameState.get_road_speed_mult(current_grid)
		# Sample at less than half a tile so newly built obstacles are checked
		# even on roads or during a long offscreen simulation step.
		var travel_time := position.distance_to(wp) / speed
		var step := minf(dt, 20.0 / speed)
		var next := position.move_toward(wp, speed * step)
		var grid: Vector2i = _world_map.world_to_grid(next)
		if grid != current_grid and grid != _final_move_goal and _world_map.is_point_blocked(grid):
			_stall_recoveries += 1
			if _stall_recoveries >= 4:
				_stall_recoveries = 0
				_on_route_failed()
			else:
				_retry_destination()
			return false
		position = next
		if current_grid != grid:
			_stall_recoveries = 0
		current_grid = grid
		dt -= minf(step, travel_time)
		if travel_time <= step:
			_wp_idx += 1
	return _wp_idx >= _waypoints.size()
