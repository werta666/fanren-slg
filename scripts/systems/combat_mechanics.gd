extends RefCounted
class_name CombatMechanics

## Pure combat mechanics state machine for Boss charge-interrupt cycles
## and Prodigy manual-trait triggers.

const CombatTraitsDataScript := preload("res://scripts/data/combat_traits_data.gd")

const BOSS_CHARGE_COOLDOWN: float = 7.5
const BOSS_CHARGE_DURATION: float = 2.5
const BOSS_STUN_DURATION: float = 2.0
const INTERRUPT_CRIT_MULT: float = 1.65


static func create_state(prodigy: Dictionary, boss_name: String) -> Dictionary:
	var trait_cfg: Dictionary = CombatTraitsDataScript.get_trait_for_resident(prodigy)
	return {
		"trait_id": String(trait_cfg.get("id", "sword_intent_stack")),
		"trait_dao": String(trait_cfg.get("dao", "剑道")),
		"trait_name": String(trait_cfg.get("name", "剑意叠层")),
		"trait_desc": String(trait_cfg.get("desc", "")),
		"trait_color": String(trait_cfg.get("color", "#f0cc7a")),
		"max_stacks": int(trait_cfg.get("max_stacks", 5)),
		"trait_stacks": 0,
		"immortal_body_timer": 0.0,
		"immortal_body_used": false,
		"soul_harvest_milestone": 0,
		"shield": 0.0,
		"boss_name": boss_name,
		"boss_charging": false,
		"boss_charge_timer": 0.0,
		"boss_charge_cooldown": BOSS_CHARGE_COOLDOWN,
		"boss_charge_duration": BOSS_CHARGE_DURATION,
		"boss_stun_timer": 0.0,
		"charge_skill_name": _pick_charge_skill(boss_name, 0),
		"charge_count": 0,
	}


static func _pick_charge_skill(boss_name: String, count: int) -> String:
	if boss_name.contains("妖") or boss_name.contains("龙"):
		return "太古妖啸" if count % 2 == 0 else "血煞灭世斩"
	if boss_name.contains("魂") or boss_name.contains("冥"):
		return "九幽镇魂印" if count % 2 == 0 else "血煞灭世斩"
	return "血煞灭世斩" if count % 2 == 0 else "太古妖啸"


static func tick_charge(state: Dictionary, dt: float) -> Dictionary:
	if state.is_empty() or dt <= 0.0:
		return {"fired": false, "started": false, "skill_name": ""}

	var ib_timer: float = float(state.get("immortal_body_timer", 0.0))
	if ib_timer > 0.0:
		state["immortal_body_timer"] = maxf(0.0, ib_timer - dt)

	var stun_timer: float = float(state.get("boss_stun_timer", 0.0))
	if stun_timer > 0.0:
		state["boss_stun_timer"] = maxf(0.0, stun_timer - dt)
		return {"fired": false, "started": false, "skill_name": String(state.get("charge_skill_name", ""))}

	var slow_mult: float = 1.0 / 1.4 if String(state.get("trait_id", "")) == "array_disrupt" else 1.0
	var eff_dt: float = dt * slow_mult

	if bool(state.get("boss_charging", false)):
		var t: float = float(state.get("boss_charge_timer", 0.0)) + eff_dt
		var dur: float = maxf(0.1, float(state.get("boss_charge_duration", BOSS_CHARGE_DURATION)))
		if t >= dur:
			state["boss_charging"] = false
			state["boss_charge_timer"] = 0.0
			return {
				"fired": true,
				"started": false,
				"skill_name": String(state.get("charge_skill_name", "血煞灭世斩")),
			}
		state["boss_charge_timer"] = t
		return {"fired": false, "started": false, "skill_name": String(state.get("charge_skill_name", ""))}

	var cd_t: float = float(state.get("boss_charge_timer", 0.0)) + eff_dt
	var cd: float = maxf(0.1, float(state.get("boss_charge_cooldown", BOSS_CHARGE_COOLDOWN)))
	if cd_t >= cd:
		var cnt: int = int(state.get("charge_count", 0)) + 1
		var skill_name: String = _pick_charge_skill(String(state.get("boss_name", "")), cnt)
		state["charge_count"] = cnt
		state["charge_skill_name"] = skill_name
		state["boss_charging"] = true
		state["boss_charge_timer"] = 0.0
		return {"fired": false, "started": true, "skill_name": skill_name}

	state["boss_charge_timer"] = cd_t
	return {"fired": false, "started": false, "skill_name": ""}


static func try_interrupt(state: Dictionary) -> Dictionary:
	if not bool(state.get("boss_charging", false)):
		return {"interrupted": false, "crit_mult": 1.0, "stun_sec": 0.0}
	state["boss_charging"] = false
	state["boss_charge_timer"] = 0.0
	state["boss_stun_timer"] = BOSS_STUN_DURATION
	return {
		"interrupted": true,
		"crit_mult": INTERRUPT_CRIT_MULT,
		"stun_sec": BOSS_STUN_DURATION,
	}


static func apply_prodigy_hit(state: Dictionary, base_dmg: float, target_hp: float, target_max_hp: float) -> Dictionary:
	var trait_id: String = String(state.get("trait_id", "sword_intent_stack"))
	var final_dmg: float = base_dmg
	var triggered: bool = false
	var tag: String = ""
	var shield_gained: float = 0.0

	match trait_id:
		"sword_intent_stack":
			var stacks: int = int(state.get("trait_stacks", 0)) + 1
			if stacks >= 5:
				state["trait_stacks"] = 0
				var missing_hp: float = maxf(0.0, target_max_hp - target_hp)
				final_dmg = base_dmg * 2.2 + missing_hp * 0.15
				triggered = true
				tag = "【剑意五层·破甲斩杀】"
			else:
				state["trait_stacks"] = stacks
		"soul_banner_harvest":
			var safe_max: float = maxf(1.0, target_max_hp)
			var loss_ratio: float = clampf((safe_max - maxf(0.0, target_hp)) / safe_max, 0.0, 1.0)
			var milestone: int = int(floor(loss_ratio / 0.20))
			var prev_milestone: int = int(state.get("soul_harvest_milestone", 0))
			if milestone > prev_milestone:
				var gained: int = milestone - prev_milestone
				state["soul_harvest_milestone"] = milestone
				var cur_stacks: int = int(state.get("trait_stacks", 0))
				var new_stacks: int = mini(5, cur_stacks + gained)
				state["trait_stacks"] = new_stacks
				shield_gained = float(new_stacks - cur_stacks) * 35.0
				state["shield"] = float(state.get("shield", 0.0)) + shield_gained
				if shield_gained > 0.0:
					triggered = true
					tag = "【万魂招幡·%d层】" % new_stacks
		"array_disrupt":
			var bleed_dmg: float = base_dmg * 0.12
			final_dmg = base_dmg + bleed_dmg
			state["trait_stacks"] = 1
		"indomitable_thorns":
			state["trait_stacks"] = 1 if float(state.get("immortal_body_timer", 0.0)) > 0.0 else 0
		_:
			pass

	var soul_stacks: int = int(state.get("trait_stacks", 0)) if trait_id == "soul_banner_harvest" else 0
	var boss_atk_mult: float = maxf(0.65, 1.0 - 0.06 * float(soul_stacks))
	var reflect_ratio: float = 0.22 if trait_id == "indomitable_thorns" else 0.0

	return {
		"damage": final_dmg,
		"triggered": triggered,
		"tag": tag,
		"stacks": int(state.get("trait_stacks", 0)),
		"shield_gained": shield_gained,
		"boss_atk_mult": boss_atk_mult,
		"reflect_ratio": reflect_ratio,
	}


static func apply_boss_hit(state: Dictionary, incoming_dmg: float, prodigy_hp: float, prodigy_max_hp: float) -> Dictionary:
	var trait_id: String = String(state.get("trait_id", ""))
	var soul_stacks: int = int(state.get("trait_stacks", 0)) if trait_id == "soul_banner_harvest" else 0
	var atk_mult: float = maxf(0.65, 1.0 - 0.06 * float(soul_stacks))
	var dmg: float = incoming_dmg * atk_mult

	var immortal_triggered: bool = false
	if trait_id == "indomitable_thorns":
		var hp_ratio: float = prodigy_hp / maxf(1.0, prodigy_max_hp)
		if hp_ratio < 0.35 and not bool(state.get("immortal_body_used", false)):
			state["immortal_body_used"] = true
			state["immortal_body_timer"] = 2.0
			state["trait_stacks"] = 1
			immortal_triggered = true
		if float(state.get("immortal_body_timer", 0.0)) > 0.0:
			dmg *= 0.20

	var shield: float = float(state.get("shield", 0.0))
	if shield > 0.0:
		var absorbed: float = minf(shield, dmg)
		state["shield"] = shield - absorbed
		dmg -= absorbed

	var reflect_dmg: float = incoming_dmg * 0.22 if trait_id == "indomitable_thorns" else 0.0
	return {
		"damage_taken": maxf(0.0, dmg),
		"reflect_dmg": reflect_dmg,
		"immortal_triggered": immortal_triggered,
	}
