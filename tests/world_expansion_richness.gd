extends SceneTree
## godot --headless --fixed-fps 60 --path <proj> --script res://tests/world_expansion_richness.gd

var state
var gd
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()
	create_timer(35.0).timeout.connect(func() -> void:
		push_error("world_expansion_richness test timed out")
		quit(1)
	)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		push_error("FAIL: " + msg)
		print("FAIL: " + msg)
		_failed += 1


func _run() -> void:
	var am := root.get_node_or_null("AudioManager")
	if am and am.has_method("set_muted"):
		am.set_muted(true)
	gd = root.get_node("GameData")
	state = root.get_node("GameState")

	var drama_script: GDScript = load("res://scripts/systems/character_drama_system.gd") as GDScript
	var region_gen_script: GDScript = load("res://scripts/world/region_town_generator.gd") as GDScript
	var siege_gen_script: GDScript = load("res://scripts/world/siege_world_generator.gd") as GDScript
	var siege_sys_script: GDScript = load("res://scripts/systems/siege_campaign_system.gd") as GDScript

	state.start_new_game(20261217, 512, 5)
	state.set_speed(0)
	state.gm_grant_all(3000)

	# 1. Artifacts (24) & Talismans (7)
	_check(gd.ORDERED_ARTIFACT_IDS.size() == 24, "Expected 24 artifacts, got %d" % gd.ORDERED_ARTIFACT_IDS.size())
	_check(gd.ARTIFACTS.size() == 24, "Expected 24 ARTIFACTS entries")
	state.grant_artifact_blueprint("chaos_lotus_lamp")
	var art_res: Dictionary = state.craft_artifact("chaos_lotus_lamp")
	_check(bool(art_res.get("ok", false)), "Failed crafting chaos_lotus_lamp")
	_check(int(state.artifact_inventory.get("chaos_lotus_lamp", 0)) == 1, "Expected 1 chaos_lotus_lamp in stock")

	var uid0: int = int(state.residents[0].uid)
	var pow_before: int = int(state.residents[0].evaluation.power)
	state.assign_disciple_gear(uid0, "", "chaos_lotus_lamp")
	var pow_after: int = int(state.residents[0].evaluation.power)
	_check(pow_after > pow_before, "Equipping chaos_lotus_lamp should increase resident power (%d -> %d)" % [pow_before, pow_after])

	state.current_era = 3
	for tid in gd.ORDERED_TALISMAN_IDS:
		var t_res: Dictionary = state.craft_talisman(tid)
		_check(bool(t_res.get("ok", false)), "Failed crafting talisman " + tid)
	var sick_r: Dictionary = state.residents[1]
	sick_r["health_state"] = "sick"
	state.residents[1] = sick_r
	var heal_res: Dictionary = state.use_talisman_effect("talisman_heal")
	_check(bool(heal_res.get("ok", false)), "talisman_heal failed")
	_check(String(state.residents[1].get("health_state", "")) == "healthy", "talisman_heal must heal sick resident")

	# 2. All 16 Personalities Event Engine
	_check(gd.PERSONALITIES.size() == 16, "Expected 16 personalities")
	for pcfg in gd.PERSONALITIES:
		var pid: String = String(pcfg.get("id", ""))
		var r_p: Dictionary = state.residents[0]
		r_p["personality"] = pid
		state.residents[0] = r_p
		state.pending_encounter = {}
		var ev: Dictionary = drama_script.trigger_personality_behavior_for(state, 0)
		_check(not ev.is_empty(), "Personality '%s' produced empty behavior!" % pid)
		var choices: Array = ev.get("choices", [])
		if not choices.is_empty():
			var c_id: String = String((choices[0] as Dictionary).get("id", ""))
			var r_msg: String = drama_script.resolve_choice(state, ev, c_id)
			_check(not r_msg.is_empty(), "Personality choice resolve failed for " + pid)
		else:
			_check(not String(ev.get("message", "")).is_empty(), "Personality message missing for " + pid)

	# 3. Mortal Town Exclusive Techs, Buildings & Heavy Troop Classes
	state.choose_village_route("mortal_town")
	_check(bool(state.unlocked_techs.get("tech_mortal_guild", false)), "mortal_town must auto-unlock tech_mortal_guild")
	for mtech in ["tech_heavy_armor", "tech_blackpowder", "tech_siege_engines", "tech_grand_charter"]:
		var tr: Dictionary = state.research_mortal_tech(mtech)
		_check(bool(tr.get("ok", false)), "Failed researching mortal tech " + mtech)

	var can_armory: Dictionary = state.can_place_building("mortal_armory", state.valley_center + Vector2i(0, 4))
	_check(bool(can_armory.get("ok", false)), "mortal_armory placement should succeed: " + String(can_armory.get("reason", "")))

	var uid_m: int = int(state.residents[2].uid)
	var base_mpow: int = int(state.residents[2].evaluation.power)
	var tr_assign: Dictionary = state.assign_mortal_troop_class(uid_m, "siege_ram_crew")
	_check(bool(tr_assign.get("ok", false)), "assign_mortal_troop_class siege_ram_crew failed")
	var boosted_mpow: int = int(state.residents[2].evaluation.power)
	_check(boosted_mpow > base_mpow, "siege_ram_crew should significantly boost power (%d -> %d)" % [base_mpow, boosted_mpow])

	state.village_route = "immortal_sect"
	var blocked_m: Dictionary = state.can_place_building("mortal_gunpowder_mill", state.valley_center + Vector2i(0, 5))
	_check(not bool(blocked_m.get("ok", true)), "immortal_sect must be blocked from mortal-exclusive buildings")
	state.village_route = "mortal_town"

	# 4. Big World Towns, Grand Towns, & Multi-Biome Live Siege Worlds
	_check(state.npc_settlements.size() == 5, "Expected 5 rich neighbor settlements, got %d" % state.npc_settlements.size())
	_check((state.npc_settlements[4].get("buildings", []) as Array).size() >= 8, "Grand neighbor town should spawn >= 8 satellite buildings")

	var city_dict: Dictionary = region_gen_script.generate_town({"id": "city_wangjiang", "name": "望江州城", "type": "city", "town_size": 22}, {})
	_check(Vector2(city_dict.get("world_size", Vector2.ZERO)).x >= 5000.0, "Grand city should be >= 5000px wide")
	_check((city_dict.get("buildings", []) as Array).size() >= 24, "Grand city should have >= 24 buildings")
	var sect_mkt: Dictionary = region_gen_script.generate_town({"id": "sect_qingyun_market", "name": "青云山麓剑市", "type": "sect_market", "town_size": 14}, {})
	_check(Vector2(sect_mkt.get("world_size", Vector2.ZERO)).x >= 5000.0, "Sect market should be >= 5000px wide")
	_check(not (sect_mkt.get("trees", []) as Array).is_empty(), "Sect market should include landscape trees & bamboo")

	var siege_ctx_nb: Dictionary = siege_gen_script.generate_siege(state, "neighbor_city", str(state.npc_settlements[0].uid), [uid0, uid_m])
	_check(String(siege_ctx_nb.get("biome", "")) == "frontier_fort", "Neighbor siege biome should be frontier_fort")
	var siege_ctx_city: Dictionary = siege_gen_script.generate_siege(state, "atlas_town", "city_wangjiang", [uid0, uid_m])
	_check(String(siege_ctx_city.get("biome", "")) == "grand_river_city", "Atlas city siege biome should be grand_river_city")
	var s_id: String = String(state.sects_universe[0].get("id", ""))
	var siege_ctx_sect: Dictionary = siege_gen_script.generate_siege(state, "rival_sect", s_id, [uid0, uid_m])
	_check(String(siege_ctx_sect.get("biome", "")) == "immortal_sect_peak", "Rival sect siege biome should be immortal_sect_peak")

	var has_pillar: bool = false
	for st in (siege_ctx_sect.get("structures", []) as Array):
		if String((st as Dictionary).get("role", "")) == "array_pillar":
			has_pillar = true
	_check(has_pillar, "Immortal sect siege must spawn protective array_pillar structures")

	var win_res: Dictionary = siege_sys_script.complete_live_siege_victory(state, siege_ctx_sect)
	_check(bool(win_res.get("victory", false)), "complete_live_siege_victory should succeed")
	_check(state.conquered_targets.has("rival_sect:" + s_id), "Conquered rival sect should persist in conquered_targets")

	# 5. Save & Load Persistence Check
	var save_d: Dictionary = state.export_save_payload()
	state.start_new_game(999, 512, 0)
	_check(state.import_save_payload(save_d), "import_save_payload failed")
	_check(bool(state.unlocked_techs.get("tech_grand_charter", false)), "Loaded save lost tech_grand_charter")
	_check(String(state.residents[2].get("mortal_troop", "")) == "siege_ram_crew", "Loaded save lost mortal_troop")
	_check(state.conquered_targets.has("rival_sect:" + s_id), "Loaded save lost conquered_targets")

	if _failed == 0:
		print("ALL EXPANSION RICHNESS TESTS PASSED!")
	quit(0 if _failed == 0 else 1)
