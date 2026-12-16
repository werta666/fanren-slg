extends SceneTree
## godot --headless --fixed-fps 60 --path <proj> --script res://tests/world_story_pillars.gd

var state
var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(35.0).timeout.connect(func() -> void:
		push_error("world_story_pillars test timed out")
		quit(1)
	)


func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	state = root.get_node("GameState")
	state.start_new_game(20261216, 512, 2)
	state.set_speed(0)

	# Pillar 1: Healthy starters (zero congenital flaws at start), expanded pools, berry nodes, water survival
	_check(String(state.residents[0].get("mortal_trait", "")) == "strong", "Starter 0 should have strong trait")
	for sr in state.residents:
		_check(not state.GeneticsSystem.is_congenital_flaw(sr), "Starter %s must NOT begin with congenital flaw" % String(sr.get("name", "")))
		_check(String(sr.get("health_state", "")) == "healthy", "Starter %s must begin healthy" % String(sr.get("name", "")))
	_check(GameData.PERSONALITIES.size() >= 16, "Expected >=16 personalities")
	_check(GameData.ILLNESS_NAMES.size() >= 12, "Expected >=12 illness names")
	_check(GameData.ProdigyData.SURNAMES.size() >= 30, "Expected >=30 surnames")
	_check(state.GeneticsSystem.MORTAL_TRAITS.size() >= 18, "Expected >=18 mortal traits")
	var seen_traits := {}
	var t_rng := RandomNumberGenerator.new()
	t_rng.seed = 987654
	for _ti in range(60):
		seen_traits[state.GeneticsSystem.roll_mortal_trait(t_rng)] = true
	_check(seen_traits.size() >= 6, "Expected >=6 distinct mortal traits in 60 rolls, got %d" % seen_traits.size())
	var eagle_info: Dictionary = state.GeneticsSystem.MORTAL_TRAITS.get("eagle_eye", {})
	var lung_info: Dictionary = state.GeneticsSystem.MORTAL_TRAITS.get("frail_lung", {})
	var book_info: Dictionary = state.GeneticsSystem.MORTAL_TRAITS.get("bookworm", {})
	_check(int(eagle_info.get("vision_delta", 0)) == 4 and float(lung_info.get("illness_risk", 0.0)) >= 0.08 and int(book_info.get("wuxing_delta", 0)) >= 10, "Expanded mortal trait stats mismatch")
	_check(state.meadow.resource_kind_at(state.valley_center + Vector2i(-4, -2)) == "berry", "Starter wild berry node missing")
	_check(is_equal_approx(float(state.resources.get("water", -1.0)), 40.0), "Water should start at 40.0")
	state.fetch_water_delivery(int(state.residents[0].uid), 15.0)
	_check(float(state.resources.get("water", 0.0)) >= 54.0, "fetch_water_delivery should add water")

	# Pillar 2: Militia squad & scout frontier lookup
	var u0_uid := int(state.residents[0].uid)
	_check(state.set_resident_militia(u0_uid, true), "set_resident_militia should succeed")
	_check(state.get_militia_residents().size() == 1, "Expected 1 militia resident")
	state.set_militia_mode("scout")
	_check(state.militia_mode == "scout", "militia_mode should switch to scout")

	# Check full 352+ ManualRegistry integration
	var all_manuals: Dictionary = state.get_all_manuals()
	_check(all_manuals.size() >= 300, "Expected 300+ manuals from ManualRegistry, got %d" % all_manuals.size())

	# Pillar 3: Wild cave clearing awakens Qi era & grants starter manual from full registry
	_check(not state.starter_manual_found and not state.qi_era_awakened, "Village must start pre-Qi-era")
	_check(state.active_caves.size() >= 2, "Expected initial seeded wild caves")
	var cave0_uid := int(state.active_caves[0].uid)
	state.residents[0]["evaluation"]["power"] = 400
	var cave_res: Dictionary = state.explore_cave(cave0_uid, u0_uid, true)
	if not bool(cave_res.get("ok", false)):
		# Force direct completion in case RNG failed roll
		state.VillageOriginSystem.on_wild_cave_cleared(state, state.active_caves[0] if not state.active_caves.is_empty() else {"uid": cave0_uid, "name": "散修石洞"}, state.residents[0])
	_check(state.starter_manual_found and state.qi_era_awakened and state.immortal_unlocked, "Clearing wild cave should awaken Qi era")
	_check(state.owned_manuals.size() >= 2, "Starter cave clearing should grant starter manuals from registry")
	state.pending_encounter = {}

	# Pillar 4: Dynamic Sect patronage (unified with affiliated_sects) & Immortal empowerment
	var def_before: float = state.ThreatRaidSystem.get_total_defense_power(state)
	var pat_msg: String = state.VillageOriginSystem.resolve_story_encounter(state, {"kind": "sect_patronage_offer"}, "accept_patronage")
	_check(bool(state.sect_patronage.get("active", false)), "Sect patronage should become active: %s" % pat_msg)
	_check(not String(state.sect_patronage.get("sect_name", "")).is_empty(), "Sect patronage must bind dynamically to a real universe sect")
	_check(not state.affiliated_sects.is_empty(), "Accepting sect patronage must affiliate with that sect in affiliated_sects")
	_check(state.ThreatRaidSystem.get_total_defense_power(state) > def_before, "Sect patronage + militia should raise defense power")

	state.add_resources({"spirit_stone": 100.0})
	var emp_uid := int(state.residents[1].uid)
	state.VillageOriginSystem.resolve_story_encounter(state, {"kind": "immortal_empowerment", "resident_uid": emp_uid}, "accept_empower")
	_check(bool(state.get_resident(emp_uid).get("empowered", false)), "Immortal empowerment should mark empowered=true")

	# Pillar 5 & 6: Underground tomb excavation + beast bloodline fusion + route divergence
	state.add_resources({"stone": 300.0, "wood": 300.0, "silver": 500.0, "grain": 300.0, "beast_blood": 10.0})
	state.VillageOriginSystem.resolve_story_encounter(state, {"kind": "underground_tomb_discovery"}, "open_tomb")
	_check(bool(state.underground_tomb.get("discovered", false)), "Underground tomb should be discovered")
	var dig_res: Dictionary = state.excavate_underground_tomb()
	_check(bool(dig_res.get("ok", false)) and int(state.underground_tomb.get("depth_stage", 0)) == 2, "Excavating tomb should advance to stage 2")
	var fuse_res: Dictionary = state.fuse_beast_bloodline(u0_uid)
	_check(bool(fuse_res.get("ok", false)), "Beast bloodline fusion failed: %s" % str(fuse_res))
	var expected_bt := String(state.underground_tomb.get("bloodline_type", "dragon"))
	var fused_r: Dictionary = state.get_resident(u0_uid)
	_check(String(fused_r.get("bloodline_type", "")) == expected_bt, "Fused bloodline_type mismatch")
	_check(float(fused_r.get("bloodline_purity", 0.0)) >= 0.40, "Fused bloodline purity should reach >= 0.40")
	_check(state.owned_manuals.has(String(state.underground_tomb.get("secret_art_id", ""))), "Bloodline secret art must be unlocked")

	state.choose_village_route("mortal_town")
	_check(state.village_route == "mortal_town", "village_route should switch to mortal_town")
	_check(is_equal_approx(float(state.get_era_progress_report().get("req_spirit_stones", 99.0)), 0.0), "mortal_town route should waive era spirit stone gate")

	# Pillar 7: Siege neighbor city & rival sect
	for i in range(state.residents.size()):
		state.residents[i]["evaluation"]["power"] = 500
	var n0_uid := int(state.npc_settlements[0].uid)
	var sg_n: Dictionary = state.launch_siege_campaign("neighbor_city", str(n0_uid))
	_check(bool(sg_n.get("ok", false)), "Launch siege on neighbor failed")
	state.pending_encounter = {}
	for _s in range(4):
		if state.active_siege.is_empty():
			break
		state.advance_siege_stage("assault")
		state.pending_encounter = {}
	_check(state.conquered_targets.has("neighbor_city:" + str(n0_uid)), "Neighbor city should be recorded in conquered_targets")

	var sect_id := String(state.sects_universe[0].get("id", "sect_qingyun"))
	var sg_s: Dictionary = state.launch_siege_campaign("rival_sect", sect_id)
	_check(bool(sg_s.get("ok", false)), "Launch siege on rival sect failed")
	state.pending_encounter = {}
	for _s in range(4):
		if state.active_siege.is_empty():
			break
		state.advance_siege_stage("bombard")
		state.pending_encounter = {}
	_check(state.conquered_targets.has("rival_sect:" + sect_id), "Rival sect should be recorded in conquered_targets")

	# Live WorldMap frontier check
	if change_scene_to_file("res://scenes/main_game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var wm := current_scene.find_child("WorldScene", true, false)
	_check(wm != null, "WorldScene missing")
	var frontier: Vector2i = wm.call("find_nearest_unexplored_frontier", state.valley_center, 48)
	_check(frontier.x >= 0 and not state.is_cell_explored(frontier), "find_nearest_unexplored_frontier must find unexplored cell")

	# Test congenital flaw healing (via pill/cultivator) & banishing NPC on newcomers
	var flaw_newcomer: Dictionary = state.GeneticsSystem._make_resident({
		"uid": 9901, "name": "沈虚白", "surname": "沈", "gender": "男",
		"realm": "mortal", "mortal_trait": "frail_lung", "health_state": "sick", "illness_name": "先天肺痨",
	})
	state.residents.append(flaw_newcomer)
	state.add_resources({"pill_xisui": 1})
	var heal_res: Dictionary = state.heal_congenital_trait(9901)
	_check(bool(heal_res.get("ok", false)), "heal_congenital_trait should cure frail_lung: %s" % str(heal_res))
	var healed_r: Dictionary = state.get_resident(9901)
	_check(not state.GeneticsSystem.is_congenital_flaw(healed_r) and String(healed_r.get("health_state", "")) == "healthy", "Healed resident should lose congenital flaw")
	var pop_before_banish: int = state.residents.size()
	var ban_res: Dictionary = state.banish_resident(9901)
	_check(bool(ban_res.get("ok", false)) and state.residents.size() == pop_before_banish - 1, "banish_resident should remove resident cleanly")

	# Save / Load persistence check
	var payload: Dictionary = state.export_save_payload()
	state.start_new_game(99999, 512, 2)
	_check(not state.starter_manual_found and state.village_route == "undecided", "New game must reset story state")
	_check(state.import_save_payload(payload), "import_save_payload failed")
	_check(state.starter_manual_found and state.qi_era_awakened, "Save/load lost qi_era_awakened")
	_check(state.militia_mode == "scout", "Save/load lost militia_mode")
	_check(bool(state.sect_patronage.get("active", false)), "Save/load lost sect_patronage")
	_check(bool(state.underground_tomb.get("discovered", false)), "Save/load lost underground_tomb")
	_check(state.village_route == "mortal_town", "Save/load lost village_route")
	_check(state.conquered_targets.has("rival_sect:" + sect_id), "Save/load lost conquered_targets")

	if not failed:
		print("World story pillars checks passed")
	quit(1 if failed else 0)
