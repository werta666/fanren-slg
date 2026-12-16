extends SceneTree
## godot --headless --fixed-fps 60 --path <proj> --script res://tests/world_progression_gating.gd

var state
var gd
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()
	create_timer(35.0).timeout.connect(func() -> void:
		push_error("world_progression_gating test timed out")
		quit(1)
	)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		print("FAIL: " + msg)
		_failed += 1


func _contains_banned(txt: String, banned: Array[String]) -> String:
	for b in banned:
		if txt.find(b) >= 0:
			return b
	return ""


func _run() -> void:
	var am := root.get_node_or_null("AudioManager")
	if am and am.has_method("set_muted"):
		am.set_muted(true)
	gd = root.get_node("GameData")
	state = root.get_node("GameState")

	var drama_script: GDScript = load("res://scripts/systems/character_drama_system.gd") as GDScript

	state.start_new_game(20261218, 512, 2)
	state.set_speed(0)

	# 1. Era-0 Primitive State Assertions
	_check(is_zero_approx(float(state.resources.get("aura", 99.0))), "Era 0 must start with 0.0 aura, got %s" % str(state.resources.get("aura")))
	_check(state.is_mortal_stage(), "Fresh Era-0 game must be in mortal stage")
	_check(not state.is_cultivation_visible(), "Cultivation must not be visible at fresh Era 0")
	_check(state.get_leader_title() == "族长", "Fresh 2-building tribe leader title should be 族长, got " + state.get_leader_title())
	_check(not state.is_mortal_forge_unlocked(), "Mortal forge should start locked without smithy/Era1")
	_check(not state.is_alchemy_unlocked(), "Alchemy must be locked at Era 0")
	_check(not state.is_talisman_unlocked(), "Talismans must be locked at Era 0")
	_check(not state.is_flames_unlocked(), "Heavenly flames must be locked at Era 0")
	_check(not state.is_evolution_unlocked(), "Dao evolution must be locked at Era 0")
	_check(not state.is_combat_expedition_unlocked(), "Combat expedition must be locked at Era 0")

	# 2. All 16 Personalities & Monthly Drama in Era 0 Must Have Zero Cultivation Leaks
	var banned: Array[String] = ["散修", "长老", "山门", "外道", "灵石", "剑意", "法宝", "道心", "道侣", "挖角", "宗门", "妖丹"]
	for pcfg in gd.PERSONALITIES:
		var pid: String = String(pcfg.get("id", ""))
		var r0: Dictionary = state.residents[0]
		r0["personality"] = pid
		state.residents[0] = r0
		state.pending_encounter = {}
		var ev: Dictionary = drama_script.trigger_personality_behavior_for(state, 0)
		_check(not ev.is_empty(), "Mortal personality '%s' returned empty!" % pid)
		var combined: String = String(ev.get("title", "")) + " " + String(ev.get("story", "")) + " " + String(ev.get("message", ""))
		var bad: String = _contains_banned(combined, banned)
		_check(bad.is_empty(), "Era-0 mortal personality '%s' leaked '%s' in: %s" % [pid, bad, combined])
		var chs: Array = ev.get("choices", [])
		if not chs.is_empty():
			var out_msg: String = drama_script.resolve_choice(state, ev, String((chs[0] as Dictionary).get("id", "")))
			_check(not out_msg.is_empty(), "Mortal personality choice resolve failed for " + pid)
			var bad_out: String = _contains_banned(out_msg, banned)
			_check(bad_out.is_empty(), "Era-0 mortal choice outcome leaked '%s' in: %s" % [bad_out, out_msg])

	for _k in range(60):
		state.pending_encounter = {}
		var md: Dictionary = drama_script.tick_monthly_drama(state)
		if not md.is_empty():
			var md_txt: String = String(md.get("title", "")) + " " + String(md.get("story", "")) + " " + String(md.get("message", ""))
			var bad_md: String = _contains_banned(md_txt, banned)
			_check(bad_md.is_empty(), "Era-0 tick_monthly_drama leaked '%s' in: %s" % [bad_md, md_txt])

	# 3. Random Events in Era 0 Must Never Pick req_qi or 宗门奇遇 Events
	for _r in range(25):
		state.pending_encounter = {}
		state._trigger_dynamic_random_event()
		if not state.pending_encounter.is_empty():
			_check(String(state.pending_encounter.get("category", "")) != "宗门奇遇", "Era-0 random event leaked 宗门奇遇: " + String(state.pending_encounter.get("title", "")))
			var ev_id: String = String(state.pending_encounter.get("event_id", ""))
			_check(ev_id != "evt_jianghu_01" and ev_id != "evt_weather_01" and ev_id != "evt_sect_01", "Era-0 leaked qi event: " + ev_id)

	# 4. Pure-Random Heavenly Dao Cards From Era 0 + 18 New Rich Cards (66 total)
	_check(gd.CARDS.size() == 66, "Expected 66 cards total, got %d" % gd.CARDS.size())
	var saw_high_cost: bool = false
	for _d in range(36):
		var c: Dictionary = state.pray_draw_card(true)
		_check(not c.is_empty(), "pray_draw_card(true) in Era 0 must succeed")
		if int(c.get("cost", 1)) >= 3:
			saw_high_cost = true
	_check(saw_high_cost, "Pure-random Era-0 card draw should include cost >= 3 cards across 36 draws")

	# Test new card special handlers cleanly on fresh save
	state.start_new_game(20261219, 512, 1)
	state.set_speed(0)
	var pre_caves: int = state.active_caves.size()
	var pre_pop: int = state.residents.size()
	var r_sick: Dictionary = state.residents[0]
	r_sick["health_state"] = "sick"
	state.residents[0] = r_sick

	for cid_test in ["c49", "c52", "c54", "c60", "c62", "c63"]:
		state._grant_card(cid_test)
	state.toggle_equip_card("c1")
	state._grant_card("c64")

	_check(String(state.residents[0].get("health_state", "")) == "healthy", "c49 should cure sick resident")
	_check(bool(state.unlocked_techs.get("tech_heavy_armor", false)), "c52 should unlock tech_heavy_armor")
	_check(int(state.artifact_inventory.get("repeating_crossbow", 0)) >= 1, "c54 should grant physical repeating_crossbow")
	_check(int(state.resources.get("talisman_breach", 0)) >= 3, "c60 should grant talisman_breach")
	_check(bool(state.underground_tomb.get("discovered", false)), "c62 should discover underground tomb")
	_check(state.active_caves.size() >= pre_caves + 2, "c63 should spawn 2 wild caves")
	_check(state.residents.size() >= pre_pop + 1, "c64 should recruit mortal hero")

	# 5. Progressive World Evolution Gates (Era 0 -> Era 1 -> Qi -> Era 2 -> Era 3)
	state.start_new_game(20261220, 512, 1)
	state.current_era = 1
	_check(state.is_mortal_forge_unlocked(), "Era 1 unlocks mortal forge")
	_check(not state.is_alchemy_unlocked(), "Era 1 without Qi must still lock alchemy")
	_check(not state.is_flames_unlocked(), "Era 1 must lock heavenly flames")

	state.qi_era_awakened = true
	_check(state.is_cultivation_visible(), "qi_era_awakened exposes cultivation UI")
	_check(state.is_evolution_unlocked(), "qi_era_awakened unlocks Dao evolution")

	state.current_era = 2
	_check(state.is_alchemy_unlocked(), "Era 2 unlocks alchemy")
	_check(state.is_talisman_unlocked(), "Era 2 unlocks talismans")
	_check(not state.is_flames_unlocked(), "Era 2 without flame chamber/alchemy pavilion keeps flames locked")

	state.current_era = 3
	_check(state.is_flames_unlocked(), "Era 3 unlocks heavenly flames")
	_check(state.get_leader_title() == "宗主", "Era 3 leader title should be 宗主")

	if _failed == 0:
		print("ALL PROGRESSION GATING TESTS PASSED!")
	quit(0 if _failed == 0 else 1)
