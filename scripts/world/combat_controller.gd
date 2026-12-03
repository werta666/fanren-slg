extends Node2D
class_name CombatController

const WorldCameraScript := preload("res://scripts/world/world_camera.gd")
const FloatingTextScript := preload("res://scripts/world/floating_text.gd")
const CombatTraitsDataScript := preload("res://scripts/data/combat_traits_data.gd")
const CombatMechanicsScript := preload("res://scripts/systems/combat_mechanics.gd")
const BeastActorScript := preload("res://scripts/world/beast_actor.gd")
const RealmStatsSystemScript := preload("res://scripts/systems/realm_stats_system.gd")
const ManualVfxDataScript := preload("res://scripts/data/manual_vfx_data.gd")
## Dual-layer Real-Time-With-Pause (RTwP) Sect Combat Controller:
##   - Lower Layer: Outer sect squads (sword array / beast pack / demon guard / soul army)
##     collide on the frontline and consume GameState pills/talismans every 5.0 seconds.
##     Supply exhaustion collapses morale and triggers floating warnings.
##   - Upper Layer: Best Sect Prodigy (spirit_glow shader) battles enemy commander/formation core
##     with strict Realm Pressure (大境界威压) & 【越阶逆伐】 leap-tier bursts.
##     Clicking the enemy boss/core commands the prodigy to flank & snipe behind lines.
##   - Sect Ultimate Skills: 【万剑归宗】【九星镇狱】【十凶降世】【幽冥鬼域】【九转甘霖】【周天绝阵】
##     with Hit-stop freeze and Camera trauma shake.

signal combat_started(site_id: String, snapshot: Dictionary)
signal combat_state_updated(snapshot: Dictionary)
signal combat_ended(site_id: String, victory: bool, snapshot: Dictionary)
signal prodigy_target_changed(snipe_boss: bool)

const SUPPLY_TICK_INTERVAL := 5.0

var active: bool = false
var site_id: String = ""
var site_name: String = ""
var terrain_type: String = "spirit_peak"

var squad_hp: float = 500.0
var squad_max_hp: float = 500.0
var squad_morale: float = 100.0
var supply_ok: bool = true

var prodigy_name: String = "外门执剑"
var prodigy_realm: String = "qi"
var prodigy_hp: float = 400.0
var prodigy_max_hp: float = 400.0
var prodigy_mp: float = 160.0
var prodigy_max_mp: float = 160.0
var prodigy_mp_regen: float = 6.0
var prodigy_power: float = 200.0
var _prodigy_manual_dict: Dictionary = {}
var can_leap: bool = false
var snipe_boss: bool = false

var enemy_squad_hp: float = 400.0
var enemy_squad_max_hp: float = 400.0
var enemy_boss_name: String = "秘境守护"
var enemy_boss_realm: String = "foundation"
var enemy_boss_hp: float = 350.0
var enemy_boss_max_hp: float = 350.0

var _world_map: Node2D = null
var _camera: WorldCameraScript = null
var _arena_center: Vector2 = Vector2.ZERO
var _supply_timer: float = 0.0
var _attack_timer: float = 0.0
var _finish_delay: float = -1.0
var _pending_victory: bool = false
var _end_notified: bool = false

var _ally_squad_pos: Vector2
var _ally_prodigy_pos: Vector2
var _enemy_squad_pos: Vector2
var _enemy_boss_pos: Vector2

var _ally_squad_tex: Texture2D
var _ally_prodigy_tex: Texture2D
var _enemy_squad_tex: Texture2D
var _enemy_boss_tex: Texture2D
var _vfx_bursts: Array[Dictionary] = []
var _cn_font: SystemFont
var _mech_state: Dictionary = {}
var _actor_anims: Dictionary = {}
var _vfx_script_checked: bool = false
var _vfx_script: Script = null


func _ready() -> void:
	add_to_group("combat_controller")
	z_index = 60
	_cn_font = SystemFont.new()
	_cn_font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans SC", "SimSun"])
	GameState.combat_requested.connect(_on_combat_requested)
	GameState.skill_cast.connect(_on_skill_cast)


func bind_world(world_map: Node2D, cam: WorldCameraScript) -> void:
	_world_map = world_map
	_camera = cam


func get_combat_snapshot() -> Dictionary:
	var p_pct := (prodigy_hp / maxf(1.0, prodigy_max_hp)) * 100.0
	var s_pct := (squad_hp / maxf(1.0, squad_max_hp)) * 100.0
	var e_tot := maxf(1.0, enemy_squad_max_hp + enemy_boss_max_hp)
	var e_pct := ((enemy_squad_hp + enemy_boss_hp) / e_tot) * 100.0
	var boss_charging: bool = bool(_mech_state.get("boss_charging", false))
	var charge_dur: float = maxf(0.1, float(_mech_state.get("boss_charge_duration", 2.5)))
	var boss_charge_pct: float = clampf(float(_mech_state.get("boss_charge_timer", 0.0)) / charge_dur * 100.0, 0.0, 100.0) if boss_charging else 0.0
	var boss_charge_skill: String = String(_mech_state.get("charge_skill_name", ""))
	var st_txt := "双层战阵激战中"
	if boss_charging:
		st_txt = "⚠ 首领蓄力【%s】！点击首领或【破招切入】打断" % boss_charge_skill
	elif not supply_ok:
		st_txt = "⚠ 断丹缺符！战阵士气危殆"
	elif snipe_boss:
		st_txt = "天骄绕后直取阵眼：%s" % enemy_boss_name
	return {
		"active": active,
		"site_id": site_id,
		"site_name": site_name,
		"terrain": terrain_type,
		"squad_hp": squad_hp,
		"squad_max_hp": squad_max_hp,
		"squad_hp_pct": s_pct,
		"squad_morale": squad_morale,
		"supply_ok": supply_ok,
		"prodigy_name": prodigy_name,
		"prodigy_realm": prodigy_realm,
		"prodigy_hp": prodigy_hp,
		"prodigy_max_hp": prodigy_max_hp,
		"prodigy_hp_pct": p_pct,
		"prodigy_mp": prodigy_mp,
		"prodigy_max_mp": prodigy_max_mp,
		"prodigy_mp_pct": (prodigy_mp / maxf(1.0, prodigy_max_mp)) * 100.0 if prodigy_max_mp > 0.0 else 0.0,
		"can_leap": can_leap,
		"snipe_boss": snipe_boss,
		"enemy_squad_hp": enemy_squad_hp,
		"enemy_squad_max_hp": enemy_squad_max_hp,
		"enemy_boss_name": enemy_boss_name,
		"enemy_boss_realm": enemy_boss_realm,
		"enemy_boss_hp": enemy_boss_hp,
		"enemy_boss_max_hp": enemy_boss_max_hp,
		"enemy_hp_pct": e_pct,
		"status_text": st_txt,
		"boss_charging": boss_charging,
		"boss_charge_pct": boss_charge_pct,
		"boss_charge_skill": boss_charge_skill,
		"boss_stunned": float(_mech_state.get("boss_stun_timer", 0.0)) > 0.0,
		"trait_id": String(_mech_state.get("trait_id", "")),
		"trait_name": String(_mech_state.get("trait_name", "")),
		"trait_desc": String(_mech_state.get("trait_desc", "")),
		"trait_stacks": int(_mech_state.get("trait_stacks", 0)),
		"trait_color": String(_mech_state.get("trait_color", "#f0cc7a")),
	}


func start_combat(p_site_id: String, site_data: Dictionary = {}) -> void:
	if site_data.is_empty():
		site_data = GameData.get_wild_site(p_site_id)
	if site_data.is_empty():
		site_data = {
			"id": p_site_id,
			"name": "血月妖潮来袭" if p_site_id == "bloodmoon_tide" else "敌宗护山战阵",
			"guardian": "暴走妖王" if p_site_id == "bloodmoon_tide" else "敌宗长老",
			"enemy_realm": "core",
			"recommended_power": 900,
			"terrain": "blood_ruin" if p_site_id == "bloodmoon_tide" else "spirit_peak",
		}

	active = true
	AudioManager.play_battle_bgm()
	_end_notified = false
	_finish_delay = -1.0
	site_id = p_site_id
	site_name = String(site_data.get("name", p_site_id))
	terrain_type = String(site_data.get("terrain", "spirit_peak"))
	_supply_timer = 0.0
	_attack_timer = 0.0
	_vfx_bursts.clear()
	snipe_boss = false

	# Position arena at the target wild site or valley outskirts
	var center_grid := GameState.valley_center
	if _world_map and _world_map.has_method("get_site_grid"):
		center_grid = _world_map.call("get_site_grid", p_site_id)
	if _world_map and _world_map.has_method("grid_to_world_elevated"):
		_arena_center = _world_map.call("grid_to_world_elevated", center_grid)
	else:
		_arena_center = Vector2.ZERO

	_ally_squad_pos = _arena_center + Vector2(-78.0, 12.0)
	_ally_prodigy_pos = _arena_center + Vector2(-95.0, -24.0)
	_enemy_squad_pos = _arena_center + Vector2(68.0, 12.0)
	_enemy_boss_pos = _arena_center + Vector2(105.0, -22.0)

	var power_info := GameState.get_world_combat_power()
	var sq_pow := float(power_info.get("squad_power", 200.0))
	var pr_pow := float(power_info.get("prodigy_power", 180.0))
	if site_data.has("squad_power_override"):
		sq_pow = maxf(80.0, float(site_data.get("squad_power_override", sq_pow)))
		pr_pow = maxf(60.0, sq_pow * 0.65)
	can_leap = bool(power_info.get("can_leap", false))

	var best := GameState.get_best_prodigy()
	if best.is_empty():
		prodigy_name = "外门大师兄"
		prodigy_realm = "foundation" if GameState.current_era >= 2 else "qi"
	else:
		prodigy_name = String(best.get("name", "真传天骄"))
		prodigy_realm = String(best.get("realm", "qi"))

	squad_max_hp = maxf(320.0, sq_pow * 1.45)
	squad_hp = squad_max_hp
	squad_morale = clampf(float(GameState.resources.get("morale", 80.0)), 40.0, 100.0)
	supply_ok = int(GameState.resources.get("pill", 0)) >= 3

	prodigy_max_hp = maxf(260.0, pr_pow * 1.15)
	prodigy_hp = prodigy_max_hp
	prodigy_power = pr_pow
	var r_src: Dictionary = best if not best.is_empty() else {"realm": prodigy_realm}
	var p_stats := RealmStatsSystemScript.compute_unit_stats(r_src, GameData.MANUALS)
	prodigy_max_mp = maxf(40.0, float(p_stats.get("max_mp", 160.0)))
	prodigy_mp = prodigy_max_mp
	prodigy_mp_regen = maxf(2.0, float(p_stats.get("mp_regen", 6.0)))
	var m_dict: Variant = p_stats.get("manual_dict", {})
	_prodigy_manual_dict = m_dict if m_dict is Dictionary else {}

	var rec_pow := float(site_data.get("recommended_power", 500.0))
	var e_blood_type := String(site_data.get("bloodline_type", "dragon" if p_site_id == "beast_pool" else ("demon" if p_site_id == "blood_ruin" else ("ghost" if p_site_id == "ghost_field" else "human"))))
	var e_blood_purity := float(site_data.get("bloodline_purity", 0.70 if p_site_id == "immortal_road_gate" else 0.50))
	var e_bstats := GameData.BloodlineData.get_bloodline_stats({"bloodline_type": e_blood_type, "bloodline_purity": e_blood_purity})
	var e_mult := (float(e_bstats.get("atk_mult", 1.0)) + float(e_bstats.get("def_mult", 1.0))) * 0.5
	enemy_boss_name = "%s [%s%d成]" % [String(site_data.get("guardian", "秘境守护")), String(e_bstats.short), int(e_bstats.tenths)]
	enemy_boss_realm = String(site_data.get("enemy_realm", "foundation"))
	enemy_squad_max_hp = rec_pow * 0.72 * e_mult
	enemy_squad_hp = enemy_squad_max_hp
	enemy_boss_max_hp = rec_pow * 0.65 * e_mult
	enemy_boss_hp = enemy_boss_max_hp

	_mech_state = CombatMechanicsScript.create_state(best, enemy_boss_name)
	_load_combat_textures(p_site_id)
	_setup_combat_anim_sprites(p_site_id)

	if _camera:
		_camera.focus_on(_arena_center)
		_camera.add_trauma(0.25)

	FloatingTextScript.spawn(self, _arena_center + Vector2(0.0, -48.0), "斗法开战：【%s】" % site_name, Color("#f0cc7a"), 16, 1.7)
	combat_started.emit(site_id, get_combat_snapshot())
	queue_redraw()


func set_prodigy_snipe_boss(enabled: bool) -> void:
	if not active:
		return
	snipe_boss = enabled
	AudioManager.play_sfx("ui_click")
	var msg := "【%s】绕后直取阵眼：%s！" % [prodigy_name, enemy_boss_name] if snipe_boss else "【%s】回援前排战阵！" % prodigy_name
	FloatingTextScript.spawn(self, _ally_prodigy_pos + Vector2(0.0, -24.0), msg, Color("#5aa6e8"), 13, 1.2)
	if enabled:
		_try_boss_interrupt()
	prodigy_target_changed.emit(snipe_boss)
	combat_state_updated.emit(get_combat_snapshot())


func _try_boss_interrupt() -> bool:
	var res: Dictionary = CombatMechanicsScript.try_interrupt(_mech_state)
	if not bool(res.get("interrupted", false)):
		return false
	var crit_mult: float = float(res.get("crit_mult", 1.65))
	var burst_dmg: float = (38.0 + prodigy_power * 0.09) * crit_mult
	enemy_boss_hp = maxf(0.0, enemy_boss_hp - burst_dmg)
	AudioManager.play_attack_sfx(-2.0, true)
	if _camera:
		_camera.add_trauma(0.65)
		_camera.hit_stop(0.11, 0.05)
	FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0.0, -34.0), "【破招打断！】 -%.0f" % burst_dmg, Color("#f0cc7a"), 16, 1.5)
	_play_actor_anim("ally_prodigy", "attack")
	_play_actor_anim("enemy_boss", "hurt")
	_spawn_vfx("hit_crit_interrupt", _enemy_boss_pos + Vector2(0.0, -16.0))
	_spawn_skill_vfx("leap_slash", "破招打断", _enemy_boss_pos)
	_check_combat_resolution()
	return true


func try_click_world_point(world_pos: Vector2) -> bool:
	if not active:
		return false
	if world_pos.distance_to(_enemy_boss_pos) <= 36.0:
		set_prodigy_snipe_boss(not snipe_boss)
		return true
	return false


func _on_combat_requested(p_site_id: String, site_data: Dictionary) -> void:
	start_combat(p_site_id, site_data)


func _on_skill_cast(skill_id: String, skill_name: String, _dao_name: String) -> void:
	if not active:
		# Even out of active combat, show dramatic VFX at valley center
		var pos: Vector2 = _arena_center
		if _world_map and _world_map.has_method("grid_to_world_elevated"):
			pos = _world_map.call("grid_to_world_elevated", GameState.valley_center)
		_spawn_skill_vfx(skill_id, skill_name, pos)
		return

	_spawn_skill_vfx(skill_id, skill_name, _enemy_squad_pos.lerp(_enemy_boss_pos, 0.5))
	_play_actor_anim("ally_prodigy", "cast")
	var cast_pos := _enemy_squad_pos.lerp(_enemy_boss_pos, 0.5)
	var vfx_skill_id: String = "skill_ghost_domain" if skill_id == "nether_domain" else "skill_" + skill_id
	_spawn_vfx(vfx_skill_id, cast_pos)
	var mp_cost := maxf(12.0, prodigy_max_mp * 0.18)
	var manual_cast_mult := 1.0
	if prodigy_mp >= mp_cost:
		prodigy_mp = maxf(0.0, prodigy_mp - mp_cost)
		manual_cast_mult = 1.15
		if not _prodigy_manual_dict.is_empty():
			var mvfx := ManualVfxDataScript.resolve_vfx(_prodigy_manual_dict)
			_spawn_vfx(String(mvfx.get("vfx_id", "")), cast_pos, {
				"tint": mvfx.get("tint", "#ffffff"),
				"scale": float(mvfx.get("scale", 1.0)),
			})
	_try_boss_interrupt()
	match skill_id:
		"ten_thousand_swords":
			var dmg := (260.0 + prodigy_power * 0.45) * manual_cast_mult
			enemy_squad_hp = maxf(0.0, enemy_squad_hp - dmg)
			enemy_boss_hp = maxf(0.0, enemy_boss_hp - dmg * 0.72)
			FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0, -30), "万剑归宗 -%.0f!" % dmg, Color("#f0cc7a"), 16, 1.5)
			if _camera:
				_camera.add_trauma(0.85)
				_camera.hit_stop(0.11, 0.05)
		"nine_star_prison":
			var dmg2 := 320.0 + prodigy_power * 0.55
			enemy_boss_hp = maxf(0.0, enemy_boss_hp - dmg2)
			enemy_squad_hp = maxf(0.0, enemy_squad_hp - dmg2 * 0.4)
			FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0, -32), "九星镇狱 -%.0f!" % dmg2, Color("#e06d3b"), 16, 1.5)
			if _camera:
				_camera.add_trauma(0.80)
				_camera.hit_stop(0.10, 0.06)
		"ten_fiends_descent":
			var dmg3 := 240.0 + squad_max_hp * 0.3
			enemy_squad_hp = maxf(0.0, enemy_squad_hp - dmg3)
			squad_morale = minf(100.0, squad_morale + 25.0)
			FloatingTextScript.spawn(self, _enemy_squad_pos + Vector2(0, -30), "十凶降世 -%.0f!" % dmg3, Color("#6ec05f"), 16, 1.5)
			if _camera:
				_camera.add_trauma(0.75)
				_camera.hit_stop(0.09, 0.06)
		"nether_domain":
			var dmg4 := 250.0 + prodigy_power * 0.42
			enemy_boss_hp = maxf(0.0, enemy_boss_hp - dmg4)
			squad_hp = minf(squad_max_hp, squad_hp + 120.0)
			FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0, -30), "幽冥鬼域 -%.0f!" % dmg4, Color("#9673e8"), 16, 1.5)
			if _camera:
				_camera.add_trauma(0.72)
				_camera.hit_stop(0.09, 0.06)
		_:
			squad_hp = minf(squad_max_hp, squad_hp + squad_max_hp * 0.35)
			prodigy_hp = minf(prodigy_max_hp, prodigy_hp + prodigy_max_hp * 0.35)
			squad_morale = minf(100.0, squad_morale + 20.0)
			FloatingTextScript.spawn(self, _ally_squad_pos + Vector2(0, -28), "%s 护阵回元!" % skill_name, Color("#3ea88e"), 15, 1.4)
			if _camera:
				_camera.add_trauma(0.4)

	combat_state_updated.emit(get_combat_snapshot())
	_check_combat_resolution()


func _process(delta: float) -> void:
	# Always tick visual skill bursts
	if not _vfx_bursts.is_empty():
		var next_bursts: Array[Dictionary] = []
		for b in _vfx_bursts:
			b["t"] = float(b.t) + delta
			if float(b.t) < float(b.dur):
				next_bursts.append(b)
		_vfx_bursts = next_bursts
		queue_redraw()

	if not active:
		return

	if _finish_delay >= 0.0:
		_finish_delay -= delta
		if _finish_delay <= 0.0 and not _end_notified:
			_end_notified = true
			active = false
			_clear_combat_anim_sprites()
			AudioManager.play_relax_bgm()
			var snap := get_combat_snapshot()
			GameState.complete_combat(site_id, _pending_victory)
			combat_ended.emit(site_id, _pending_victory, snap)
			queue_redraw()
		return

	if GameState.sim_speed <= 0:
		return

	var dt := delta * float(GameState.sim_speed)
	_supply_timer += dt
	_attack_timer += dt
	if prodigy_max_mp > 0.0 and prodigy_mp < prodigy_max_mp:
		prodigy_mp = minf(prodigy_max_mp, prodigy_mp + prodigy_mp_regen * dt * 0.5)

	var charge_ev: Dictionary = CombatMechanicsScript.tick_charge(_mech_state, dt)
	if bool(charge_ev.get("started", false)):
		var sk_name: String = String(charge_ev.get("skill_name", "血煞灭世斩"))
		FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0.0, -36.0), "⚠ 首领蓄力【%s】！" % sk_name, Color("#d14d3a"), 14, 1.5)
		combat_state_updated.emit(get_combat_snapshot())
	elif bool(charge_ev.get("fired", false)):
		var sk_fired: String = String(charge_ev.get("skill_name", "血煞灭世斩"))
		var raw_burst: float = enemy_boss_max_hp * 0.24
		var hit_res: Dictionary = CombatMechanicsScript.apply_boss_hit(_mech_state, raw_burst, prodigy_hp, prodigy_max_hp)
		var dmg_taken: float = float(hit_res.get("damage_taken", raw_burst))
		var reflect_dmg: float = float(hit_res.get("reflect_dmg", 0.0))
		prodigy_hp = maxf(0.0, prodigy_hp - dmg_taken)
		squad_hp = maxf(0.0, squad_hp - dmg_taken * 0.45)
		if reflect_dmg > 0.0:
			enemy_boss_hp = maxf(0.0, enemy_boss_hp - reflect_dmg)
		if bool(hit_res.get("immortal_triggered", false)):
			FloatingTextScript.spawn(self, _ally_prodigy_pos + Vector2(0.0, -34.0), "【不灭金身！】", Color("#e06d3b"), 14, 1.4)
		FloatingTextScript.spawn(self, _ally_prodigy_pos + Vector2(0.0, -24.0), "【%s】爆发 -%.0f!" % [sk_fired, dmg_taken], Color("#d14d3a"), 15, 1.4)
		if _camera:
			_camera.add_trauma(0.6)
		combat_state_updated.emit(get_combat_snapshot())
		_check_combat_resolution()

	# Animate prodigy flanking toward boss when snipe_boss is active
	var desired_prodigy := _enemy_boss_pos + Vector2(-28.0, 12.0) if snipe_boss else _arena_center + Vector2(-34.0, -16.0)
	_ally_prodigy_pos = _ally_prodigy_pos.lerp(desired_prodigy, 1.0 - exp(-5.0 * dt))
	_sync_combat_anim_positions()

	# Lower-layer supply consumption every 5 seconds
	if _supply_timer >= SUPPLY_TICK_INTERVAL:
		_supply_timer -= SUPPLY_TICK_INTERVAL
		var is_elixir: bool = String(_mech_state.get("trait_id", "")) == "elixir_sustain"
		var pill_cost: int = 2 if is_elixir else 3
		var res := GameState.consume_combat_supplies(pill_cost, 2, 1)
		supply_ok = bool(res.get("ok", false))
		if supply_ok:
			var heal_pct: float = 0.22 if is_elixir else 0.10
			var heal := squad_max_hp * heal_pct
			squad_hp = minf(squad_max_hp, squad_hp + heal)
			if is_elixir:
				prodigy_hp = minf(prodigy_max_hp, prodigy_hp + prodigy_max_hp * 0.08)
			squad_morale = minf(100.0, squad_morale + 6.0)
			AudioManager.play_sfx("pill_chime", -8.0)
			var sup_msg: String = "丹蕴生息+金刚符 稳阵 (+%.0f)" % heal if is_elixir else "回元丹+金刚符 稳阵 (+%.0f)" % heal
			FloatingTextScript.spawn(self, _ally_squad_pos + Vector2(0.0, -26.0), sup_msg, Color("#3ea88e"), 12, 1.2)
		else:
			squad_morale = maxf(0.0, squad_morale - 32.0)
			FloatingTextScript.spawn(self, _ally_squad_pos + Vector2(0.0, -32.0), "断丹！战阵士气崩溃！", Color("#d14d3a"), 14, 1.5)
			if _camera:
				_camera.add_trauma(0.35)

	# Combat exchange tick every 1.0s
	if _attack_timer >= 1.0:
		_attack_timer -= 1.0
		_resolve_exchange_tick()

	queue_redraw()


func _resolve_exchange_tick() -> void:
	# 1. Lower layer frontline clash
	var morale_mult := 0.45 + 0.55 * (squad_morale / 100.0)
	if not supply_ok and squad_morale <= 15.0:
		morale_mult = 0.25
	var ally_sq_dmg := (squad_max_hp * 0.085) * morale_mult
	var enemy_sq_dmg := enemy_squad_max_hp * (0.095 if supply_ok else 0.145)

	if enemy_squad_hp > 0.0:
		enemy_squad_hp = maxf(0.0, enemy_squad_hp - ally_sq_dmg)
		FloatingTextScript.spawn(self, _enemy_squad_pos + Vector2(randf_range(-10, 10), -20), "-%.0f" % ally_sq_dmg, Color("#eee7d8"), 11, 0.85)
	else:
		enemy_boss_hp = maxf(0.0, enemy_boss_hp - ally_sq_dmg * 0.6)

	if squad_hp > 0.0:
		squad_hp = maxf(0.0, squad_hp - enemy_sq_dmg)
	else:
		prodigy_hp = maxf(0.0, prodigy_hp - enemy_sq_dmg * 0.85)

	# 2. Upper layer prodigy duel with Realm Pressure & Leap-tier burst
	var my_order := int(GameData.REALMS.get(prodigy_realm, {}).get("order", 0))
	var en_order := int(GameData.REALMS.get(enemy_boss_realm, {}).get("order", 1))
	var diff := my_order - en_order

	var realm_mult := 1.0
	var triggered_leap := false
	if diff > 0:
		realm_mult = 1.0 + 0.35 * float(diff)
	elif diff < 0:
		if can_leap and randf() < 0.42:
			realm_mult = 1.65
			triggered_leap = true
		else:
			realm_mult = maxf(0.40, 1.0 + 0.25 * float(diff))

	var terrain_mult := 1.15 if terrain_type == "spirit_peak" else 1.0
	var prodigy_dmg := (38.0 + prodigy_power * 0.09) * realm_mult * terrain_mult

	var hit_boss: bool = snipe_boss or enemy_squad_hp <= 0.0
	var t_hp: float = enemy_boss_hp if hit_boss else enemy_squad_hp
	var t_max: float = enemy_boss_max_hp if hit_boss else enemy_squad_max_hp
	var trait_hit: Dictionary = CombatMechanicsScript.apply_prodigy_hit(_mech_state, prodigy_dmg, t_hp, t_max)
	prodigy_dmg = float(trait_hit.get("damage", prodigy_dmg))

	if hit_boss:
		enemy_boss_hp = maxf(0.0, enemy_boss_hp - prodigy_dmg)
		_play_actor_anim("ally_prodigy", "attack")
		_play_actor_anim("enemy_boss", "hurt")
		_spawn_manual_attack_vfx(_enemy_boss_pos + Vector2(0.0, -14.0), triggered_leap or bool(trait_hit.get("triggered", false)))
		var tag := "越阶逆伐! -%.0f" % prodigy_dmg if triggered_leap else "-%.0f" % prodigy_dmg
		var col := Color("#f0cc7a") if triggered_leap else Color("#5aa6e8")
		if bool(trait_hit.get("triggered", false)):
			tag = "%s -%.0f" % [String(trait_hit.get("tag", "")), prodigy_dmg]
			col = Color(String(_mech_state.get("trait_color", "#f0cc7a")))
		FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0.0, -28.0), tag, col, 14 if (triggered_leap or bool(trait_hit.get("triggered", false))) else 12, 1.0)
	else:
		enemy_squad_hp = maxf(0.0, enemy_squad_hp - prodigy_dmg)
		_play_actor_anim("ally_prodigy", "attack")
		_play_actor_anim("enemy_squad", "hurt")
		_spawn_manual_attack_vfx(_enemy_squad_pos + Vector2(0.0, -12.0), bool(trait_hit.get("triggered", false)))
		var sq_tag := "-%.0f" % prodigy_dmg
		var sq_col := Color("#f0cc7a")
		if bool(trait_hit.get("triggered", false)):
			sq_tag = "%s -%.0f" % [String(trait_hit.get("tag", "")), prodigy_dmg]
			sq_col = Color(String(_mech_state.get("trait_color", "#f0cc7a")))
		FloatingTextScript.spawn(self, _enemy_squad_pos + Vector2(0.0, -26.0), sq_tag, sq_col, 13 if bool(trait_hit.get("triggered", false)) else 12, 0.9)

	if triggered_leap and _camera:
		AudioManager.play_attack_sfx(-4.0, true)
		_camera.add_trauma(0.42)
		_camera.hit_stop(0.055, 0.08)
		_spawn_skill_vfx("leap_slash", "越阶逆伐", _enemy_boss_pos)

	# Enemy boss counter-attack (skipped if stunned by interrupt)
	if float(_mech_state.get("boss_stun_timer", 0.0)) > 0.0:
		FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0.0, -18.0), "破招眩晕中", Color("#f0cc7a"), 11, 0.8)
	else:
		var raw_boss_dmg := (enemy_boss_max_hp * 0.09) * (1.25 if diff < 0 else 0.85)
		var boss_hit: Dictionary = CombatMechanicsScript.apply_boss_hit(_mech_state, raw_boss_dmg, prodigy_hp, prodigy_max_hp)
		var boss_dmg: float = float(boss_hit.get("damage_taken", raw_boss_dmg))
		var reflect_dmg: float = float(boss_hit.get("reflect_dmg", 0.0))
		if reflect_dmg > 0.0:
			enemy_boss_hp = maxf(0.0, enemy_boss_hp - reflect_dmg)
			FloatingTextScript.spawn(self, _enemy_boss_pos + Vector2(0.0, -14.0), "反震 -%.0f" % reflect_dmg, Color("#e06d3b"), 10, 0.8)
		if bool(boss_hit.get("immortal_triggered", false)):
			FloatingTextScript.spawn(self, _ally_prodigy_pos + Vector2(0.0, -34.0), "【不灭金身！】", Color("#e06d3b"), 14, 1.4)
		_play_actor_anim("enemy_boss", "attack")
		_spawn_vfx("beast_roar" if site_id == "beast_pool" else "hit_blunt", (_ally_prodigy_pos if (snipe_boss or squad_hp <= 0.0) else _ally_squad_pos) + Vector2(0.0, -14.0), {"flip": true})
		if snipe_boss or squad_hp <= 0.0:
			prodigy_hp = maxf(0.0, prodigy_hp - boss_dmg)
			_play_actor_anim("ally_prodigy", "hurt")
		else:
			squad_hp = maxf(0.0, squad_hp - boss_dmg * 0.8)
			prodigy_hp = maxf(0.0, prodigy_hp - boss_dmg * 0.2)
			_play_actor_anim("ally_squad", "hurt")

	combat_state_updated.emit(get_combat_snapshot())
	_check_combat_resolution()


func _check_combat_resolution() -> void:
	if _finish_delay >= 0.0:
		return
	if enemy_boss_hp <= 0.0 and enemy_squad_hp <= 0.0:
		_pending_victory = true
		_finish_delay = 0.75
		FloatingTextScript.spawn(self, _arena_center + Vector2(0, -45), "大捷破阵！【%s】" % site_name, Color("#f0cc7a"), 18, 1.8)
		if _camera:
			_camera.add_trauma(0.55)
	elif prodigy_hp <= 0.0:
		_pending_victory = false
		_finish_delay = 0.75
		FloatingTextScript.spawn(self, _arena_center + Vector2(0, -45), "阵线溃败，天骄负伤撤离！", Color("#d14d3a"), 17, 1.8)
		if _camera:
			_camera.add_trauma(0.55)


func _spawn_skill_vfx(skill_id: String, skill_name: String, pos: Vector2) -> void:
	_vfx_bursts.append({
		"id": skill_id,
		"name": skill_name,
		"pos": pos,
		"t": 0.0,
		"dur": 0.9,
	})
	queue_redraw()


func _load_combat_textures(p_site_id: String) -> void:
	var primary: String = String(GameState.dao_evolution.get("primary_race", "human"))
	var sq_path := "res://assets/sprites/unit_outer_sword.png"
	if primary == "yao":
		sq_path = "res://assets/sprites/unit_yao_beast.png"
	elif primary == "demon":
		sq_path = "res://assets/sprites/unit_demon_guard.png"
	elif primary == "ghost":
		sq_path = "res://assets/sprites/unit_soul_soldier.png"

	var en_sq_path := "res://assets/sprites/unit_yao_beast.png"
	if p_site_id == "blood_ruin":
		en_sq_path = "res://assets/sprites/unit_demon_guard.png"
	elif p_site_id == "ghost_field":
		en_sq_path = "res://assets/sprites/unit_soul_soldier.png"
	elif p_site_id == "sword_tomb" or p_site_id == "immortal_road_gate":
		en_sq_path = "res://assets/sprites/unit_outer_sword.png"

	_ally_squad_tex = _safe_tex(sq_path)
	_ally_prodigy_tex = _safe_tex("res://assets/sprites/unit_prodigy_sword.png")
	_enemy_squad_tex = _safe_tex(en_sq_path)
	_enemy_boss_tex = _safe_tex("res://assets/sprites/unit_enemy_elder.png")


func _safe_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var r := load(path)
		if r is Texture2D:
			return r
	return null


func _draw() -> void:
	# Draw active skill VFX even outside combat
	for b in _vfx_bursts:
		var prog := clampf(float(b.t) / float(b.dur), 0.0, 1.0)
		var p: Vector2 = b.pos
		var sid := String(b.id)
		var col := Color("#f0cc7a")
		if sid == "nine_star_prison":
			col = Color("#e06d3b")
		elif sid == "ten_fiends_descent":
			col = Color("#6ec05f")
		elif sid == "nether_domain":
			col = Color("#9673e8")

		var rad := lerpf(16.0, 115.0, prog)
		var alpha := (1.0 - prog) * 0.9
		draw_arc(p, rad, 0.0, TAU, 32, Color(col.r, col.g, col.b, alpha), 3.0)
		if sid == "ten_thousand_swords" or sid == "leap_slash":
			for k in range(10):
				var ox := (float(k) - 4.5) * 18.0
				var sy := p.y - 120.0 + prog * 140.0 + float(k % 3) * 10.0
				draw_line(Vector2(p.x + ox, sy - 22.0), Vector2(p.x + ox, sy + 6.0), Color(col.r, col.g, col.b, alpha), 2.5)
		elif sid == "nine_star_prison":
			for k in range(9):
				var ang := float(k) * (TAU / 9.0) + prog * 2.4
				var sp := p + Vector2(cos(ang), sin(ang) * 0.55) * (rad * 0.75)
				draw_circle(sp, 6.0 * (1.0 - prog * 0.5), Color(col.r, col.g, col.b, alpha))

	if not active:
		return

	# Arena ring
	draw_arc(_arena_center, 130.0, 0.0, TAU, 48, Color(0.847, 0.682, 0.345, 0.28), 2.0)

	# Draw 4 actor clusters with miniature HP bars
	_draw_actor(_ally_squad_pos, _ally_squad_tex, Color("#3ea88e"), "护宗战阵", squad_hp / maxf(1.0, squad_max_hp), false, _actor_anims.has("ally_squad"))
	_draw_actor(_ally_prodigy_pos, _ally_prodigy_tex, Color("#f0cc7a"), prodigy_name, prodigy_hp / maxf(1.0, prodigy_max_hp), true, _actor_anims.has("ally_prodigy"), prodigy_mp / maxf(1.0, prodigy_max_mp) if prodigy_max_mp > 0.0 else -1.0)
	_draw_actor(_enemy_squad_pos, _enemy_squad_tex, Color("#d14d3a"), "敌方前阵", enemy_squad_hp / maxf(1.0, enemy_squad_max_hp), false, _actor_anims.has("enemy_squad"))
	_draw_actor(_enemy_boss_pos, _enemy_boss_tex, Color("#e06d3b"), "%s [点击斩首]" % enemy_boss_name, enemy_boss_hp / maxf(1.0, enemy_boss_max_hp), true, _actor_anims.has("enemy_boss"))

	# Target indicator line for prodigy
	var target_pos := _enemy_boss_pos if snipe_boss else _enemy_squad_pos
	draw_dashed_line(_ally_prodigy_pos + Vector2(0, -10), target_pos + Vector2(0, -10), Color(0.941, 0.800, 0.478, 0.65), 1.5, 6.0)

	# Prodigy trait stack badge
	if not _mech_state.is_empty():
		var t_name: String = String(_mech_state.get("trait_name", ""))
		var t_stacks: int = int(_mech_state.get("trait_stacks", 0))
		var t_max: int = int(_mech_state.get("max_stacks", 1))
		var t_col := Color(String(_mech_state.get("trait_color", "#f0cc7a")))
		var badge_txt: String = "%s %d/%d" % [t_name, t_stacks, t_max] if t_max > 1 else t_name
		if _cn_font and not t_name.is_empty():
			draw_string(_cn_font, _ally_prodigy_pos + Vector2(-50.0, -52.0), badge_txt, HORIZONTAL_ALIGNMENT_CENTER, 100.0, 9, t_col)

	# Boss red charge warning bar or stun indicator
	if bool(_mech_state.get("boss_charging", false)) and enemy_boss_hp > 0.0:
		var dur: float = maxf(0.1, float(_mech_state.get("boss_charge_duration", 2.5)))
		var pct: float = clampf(float(_mech_state.get("boss_charge_timer", 0.0)) / dur, 0.0, 1.0)
		var cb_pos: Vector2 = _enemy_boss_pos + Vector2(-28.0, -56.0)
		draw_rect(Rect2(cb_pos, Vector2(56.0, 6.0)), Color(0.12, 0.02, 0.02, 0.92))
		draw_rect(Rect2(cb_pos + Vector2(1.0, 1.0), Vector2(54.0 * pct, 4.0)), Color("#ff3b30"))
		if _cn_font:
			var sk_txt: String = "⚠ %s" % String(_mech_state.get("charge_skill_name", "蓄力"))
			draw_string(_cn_font, _enemy_boss_pos + Vector2(-60.0, -61.0), sk_txt, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 9, Color("#ff6b5a"))
	elif float(_mech_state.get("boss_stun_timer", 0.0)) > 0.0 and enemy_boss_hp > 0.0:
		if _cn_font:
			draw_string(_cn_font, _enemy_boss_pos + Vector2(-40.0, -52.0), "[眩晕]", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 9, Color("#f0cc7a"))


func _draw_actor(pos: Vector2, tex: Texture2D, col: Color, title: String, hp_ratio: float, is_hero: bool, has_anim_sprite: bool = false, mp_ratio: float = -1.0) -> void:
	var r := clampf(hp_ratio, 0.0, 1.0)
	if r <= 0.0:
		return
	draw_circle(pos + Vector2(0, 2), 11.0 if is_hero else 9.0, Color(0.03, 0.04, 0.06, 0.55))
	if is_hero:
		draw_arc(pos, 16.0, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.8), 1.8)
	if not has_anim_sprite:
		if tex != null:
			var sz := tex.get_size()
			draw_texture(tex, pos - Vector2(sz.x * 0.5, sz.y - 4.0))
		else:
			draw_circle(pos - Vector2(0, 10), 10.0, col)

	# Mini HP bar + optional blue MP bar beneath
	var bw := 48.0 if is_hero else 40.0
	var bar_pos := pos + Vector2(-bw * 0.5, -36.0)
	draw_rect(Rect2(bar_pos, Vector2(bw, 5.0)), Color(0.05, 0.06, 0.08, 0.9))
	draw_rect(Rect2(bar_pos + Vector2(1, 1), Vector2((bw - 2.0) * r, 3.0)), col)
	if mp_ratio >= 0.0:
		var mr := clampf(mp_ratio, 0.0, 1.0)
		var mp_pos := bar_pos + Vector2(0.0, 5.5)
		draw_rect(Rect2(mp_pos, Vector2(bw, 4.0)), Color(0.05, 0.06, 0.08, 0.9))
		draw_rect(Rect2(mp_pos + Vector2(1, 1), Vector2((bw - 2.0) * mr, 2.0)), Color("#38bdf8"))
	if _cn_font:
		draw_string(_cn_font, pos + Vector2(-60.0, -40.0), title, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 10, col)


func _setup_combat_anim_sprites(p_site_id: String) -> void:
	_clear_combat_anim_sprites()
	var primary: String = String(GameState.dao_evolution.get("primary_race", "human"))
	var ally_sq_id: String = "militia"
	if primary == "yao":
		ally_sq_id = "beast_wolf"
	elif primary == "demon":
		ally_sq_id = "demon_guard"
	elif primary == "ghost":
		ally_sq_id = "ghost_wisp"

	var prodigy_id: String = "cult_qi"
	match prodigy_realm:
		"foundation":
			prodigy_id = "cult_foundation"
		"core":
			prodigy_id = "cult_core"
		"nascent", "spirit_sever":
			prodigy_id = "cult_nascent"

	var en_sq_id: String = "wandering_cultivator"
	if p_site_id == "beast_pool":
		en_sq_id = "beast_wolf"
	elif p_site_id == "blood_ruin":
		en_sq_id = "demon_guard"
	elif p_site_id == "ghost_field":
		en_sq_id = "ghost_wisp"

	var boss_id: String = "beast_king" if p_site_id == "beast_pool" else "enemy_elder"

	_create_actor_anim("ally_squad", ally_sq_id, _ally_squad_pos, false)
	_create_actor_anim("ally_prodigy", prodigy_id, _ally_prodigy_pos, false)
	_create_actor_anim("enemy_squad", en_sq_id, _enemy_squad_pos, true)
	_create_actor_anim("enemy_boss", boss_id, _enemy_boss_pos, true)


func _create_actor_anim(key: String, anim_id: String, pos: Vector2, flip: bool) -> void:
	var meta: Dictionary = BeastActorScript._load_anim_sheet(anim_id)
	if meta.is_empty():
		return
	var spr := AnimatedSprite2D.new()
	spr.name = "CombatAnim_" + key
	spr.sprite_frames = meta.get("frames") as SpriteFrames
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.centered = false
	spr.flip_h = flip
	var pivot: Vector2 = meta.get("pivot", Vector2(32, 76))
	spr.position = pos - pivot
	spr.animation_finished.connect(func() -> void:
		if is_instance_valid(spr) and spr.sprite_frames != null and spr.sprite_frames.has_animation("idle_se"):
			spr.play("idle_se")
	)
	if spr.sprite_frames != null and spr.sprite_frames.has_animation("idle_se"):
		spr.play("idle_se")
	add_child(spr)
	_actor_anims[key] = {"node": spr, "pivot": pivot}


func _clear_combat_anim_sprites() -> void:
	for k in _actor_anims.keys():
		var info: Dictionary = _actor_anims[k]
		var n: Variant = info.get("node", null)
		if n is Node and is_instance_valid(n):
			(n as Node).queue_free()
	_actor_anims.clear()


func _sync_combat_anim_positions() -> void:
	var map_pos: Dictionary = {
		"ally_squad": {"pos": _ally_squad_pos, "alive": squad_hp > 0.0},
		"ally_prodigy": {"pos": _ally_prodigy_pos, "alive": prodigy_hp > 0.0},
		"enemy_squad": {"pos": _enemy_squad_pos, "alive": enemy_squad_hp > 0.0},
		"enemy_boss": {"pos": _enemy_boss_pos, "alive": enemy_boss_hp > 0.0},
	}
	for k in _actor_anims.keys():
		var info: Dictionary = _actor_anims[k]
		var spr: AnimatedSprite2D = info.get("node", null) as AnimatedSprite2D
		if spr == null or not is_instance_valid(spr):
			continue
		var st: Dictionary = map_pos.get(k, {})
		var p: Vector2 = st.get("pos", Vector2.ZERO)
		var pivot: Vector2 = info.get("pivot", Vector2(32, 76))
		spr.position = p - pivot
		spr.visible = bool(st.get("alive", true))


func _play_actor_anim(key: String, anim_base: String) -> void:
	if not _actor_anims.has(key):
		return
	var info: Dictionary = _actor_anims[key]
	var spr: AnimatedSprite2D = info.get("node", null) as AnimatedSprite2D
	if spr == null or not is_instance_valid(spr) or spr.sprite_frames == null:
		return
	var target: String = "%s_se" % anim_base
	if not spr.sprite_frames.has_animation(target):
		if anim_base == "cast" and spr.sprite_frames.has_animation("attack_se"):
			target = "attack_se"
		else:
			return
	spr.play(target)


func _spawn_manual_attack_vfx(pos: Vector2, heavy: bool) -> void:
	if not _prodigy_manual_dict.is_empty():
		var mvfx := ManualVfxDataScript.resolve_vfx(_prodigy_manual_dict)
		var vid := String(mvfx.get("vfx_id", ""))
		var opts := {
			"tint": mvfx.get("tint", "#ffffff"),
			"scale": float(mvfx.get("scale", 1.0)) * (1.2 if heavy else 0.9),
		}
		if heavy:
			var cost := maxf(6.0, prodigy_max_mp * 0.06)
			if prodigy_mp >= cost:
				prodigy_mp = maxf(0.0, prodigy_mp - cost)
		if not vid.is_empty() and _spawn_vfx(vid, pos, opts):
			return
	_spawn_vfx("hit_slash", pos)


func _spawn_vfx(vfx_id: String, pos: Vector2, opts: Dictionary = {}) -> bool:
	if not _vfx_script_checked:
		_vfx_script_checked = true
		if ResourceLoader.exists("res://scripts/world/vfx_library.gd"):
			var res: Resource = load("res://scripts/world/vfx_library.gd")
			if res is Script:
				_vfx_script = res as Script
	if _vfx_script != null and _vfx_script.has_method("spawn"):
		var spawned: Variant = _vfx_script.call("spawn", self, vfx_id, pos, opts)
		return spawned != null
	return false
