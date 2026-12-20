extends SceneTree
## godot --headless --fixed-fps 60 --path <proj> --script res://tests/world_manuals_and_sect_roster.gd

const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const SectRosterData := preload("res://scripts/data/sect_roster_data.gd")
const SectRosterSystem := preload("res://scripts/systems/sect_roster_system.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const CombatTraitsData := preload("res://scripts/data/combat_traits_data.gd")

var state
var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(35.0).timeout.connect(func() -> void:
		push_error("world_manuals_and_sect_roster test timed out")
		quit(1)
	)


func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	state = root.get_node("GameState")
	state.start_new_game(20261220, 512, 2)
	state.set_speed(0)

	# 1. Verify expanded ManualRegistry (500+ total, 430+ curated, every one of 81 fixed sects has signature manual)
	var all_manuals: Dictionary = state.get_all_manuals()
	var curated_manuals: Dictionary = state.ManualRegistry.get_curated_manuals()
	_check(curated_manuals.size() >= 430, "Expected >=430 curated manuals, got %d" % curated_manuals.size())
	_check(all_manuals.size() >= 500, "Expected >=500 total manuals, got %d" % all_manuals.size())

	var fixed_sects := SectUniverseData.get_all_fixed_sects()
	_check(fixed_sects.size() == 81, "Expected 81 fixed sects, got %d" % fixed_sects.size())
	for fs in fixed_sects:
		var sid := String(fs.get("id", ""))
		var sig_list: Array = state.ManualRegistry.get_manuals_for_sect(sid, state.world_seed)
		_check(sig_list.size() >= 1, "Fixed sect %s has 0 sect_id-bound signature manuals" % sid)

	# 2. Verify every one of the 121 sects has full manual_library + full roster (宗主/长老/天骄) with valid attributes
	var univ: Array = state.get_sects_universe()
	_check(univ.size() == 121, "Expected 121 universe sects (81 fixed + 40 minor), got %d" % univ.size())

	var valid_pers := {}
	for p in ProdigyData.PERSONALITIES:
		valid_pers[String(p.get("id", ""))] = true

	var curated_npc_count := 0
	var total_npc_count := 0
	var seen_npc_ids := {}

	for s in univ:
		var sid := String(s.get("id", ""))
		var tier := String(s.get("tier", ""))
		var roster: Array = s.get("roster", [])
		_check(roster.size() >= 3, "Sect %s roster too small: %d" % [sid, roster.size()])
		if tier == "supreme":
			_check(roster.size() == 5, "Supreme sect %s should have 5 curated figures, got %d" % [sid, roster.size()])
		var master := SectRosterSystem.get_sect_master(s)
		var elders := SectRosterSystem.get_sect_elders(s)
		var prodigies := SectRosterSystem.get_sect_prodigies(s)
		_check(not master.is_empty(), "Sect %s missing sect_master" % sid)
		_check(elders.size() >= 1, "Sect %s missing elder" % sid)
		_check(prodigies.size() >= 1, "Sect %s missing prodigy" % sid)
		_check(not String(s.get("roster_summary", "")).is_empty(), "Sect %s missing roster_summary" % sid)

		# Verify sect vault contains sect's own signature manuals for fixed sects
		if tier != "minor":
			var v_items: Array = state.get_sect_vault_items_for_sect(s)
			var vault_has_sig := false
			for vit in v_items:
				var mid := String(vit.get("item_id", ""))
				if all_manuals.has(mid) and String(all_manuals[mid].get("sect_id", "")) == sid:
					vault_has_sig = true
					break
			_check(vault_has_sig, "Sect %s vault did not expose any of its own signature manuals" % sid)

		for npc in roster:
			total_npc_count += 1
			var nid := String(npc.get("id", ""))
			_check(not nid.is_empty() and not seen_npc_ids.has(nid), "Duplicate or empty npc id: %s" % nid)
			seen_npc_ids[nid] = true
			if bool(npc.get("is_curated", false)):
				curated_npc_count += 1
			_check(String(npc.get("sect_id", "")) == sid, "NPC %s sect_id mismatch" % nid)
			_check(RealmData.REALMS.has(String(npc.get("realm", ""))), "NPC %s invalid realm: %s" % [nid, str(npc.get("realm", ""))])
			_check(ProdigyData.SPIRIT_ROOTS.has(String(npc.get("root_id", ""))), "NPC %s invalid root_id: %s" % [nid, str(npc.get("root_id", ""))])
			_check(ProdigyData.PHYSIQUES.has(String(npc.get("physique", ""))), "NPC %s invalid physique: %s" % [nid, str(npc.get("physique", ""))])
			_check(BloodlineData.BLOODLINE_TYPES.has(String(npc.get("bloodline_type", ""))), "NPC %s invalid bloodline: %s" % [nid, str(npc.get("bloodline_type", ""))])
			_check(valid_pers.has(String(npc.get("personality", ""))), "NPC %s invalid personality: %s" % [nid, str(npc.get("personality", ""))])
			var mid := String(npc.get("manual", ""))
			_check(all_manuals.has(mid), "NPC %s invalid manual: %s" % [nid, mid])
			var aid := String(npc.get("artifact", ""))
			_check(aid.is_empty() or ProdigyData.ARTIFACTS.has(aid), "NPC %s invalid artifact: %s" % [nid, aid])
			var fid := String(npc.get("bound_flame_id", ""))
			_check(fid.is_empty() or AlchemyFlameData.HEAVENLY_FLAMES.has(fid), "NPC %s invalid flame: %s" % [nid, fid])
			_check(int(npc.get("power", 0)) > 0, "NPC %s has non-positive power" % nid)
			_check(float(npc.get("max_hp", 0.0)) > 0.0, "NPC %s has non-positive max_hp" % nid)

	_check(curated_npc_count == 111, "Expected 111 hand-crafted sect NPCs, got %d" % curated_npc_count)
	_check(total_npc_count >= 400, "Expected >=400 total sect NPCs across 121 sects, got %d" % total_npc_count)

	# 3. Verify ProdigySystem, CombatTraitsData, and CultivationSystem work with new manuals
	var test_res := {
		"name": "测法弟子", "race": "human", "realm": "jindan", "sub_stage": 1,
		"root_id": "mutant", "physique": "supreme_bone", "bloodline_type": "human", "bloodline_purity": 0.6,
		"manual": "man_sig_qingyun_03", "artifact": "seven_star_sword", "gengu": 85, "health_state": "healthy", "injury_months": 0,
	}
	var gdata = root.get_node("GameData")
	var ev: Dictionary = gdata.evaluate_disciple(test_res)
	_check(int(ev.get("fit", 0)) >= 90, "Expected >=90 fit for mutant/supreme_bone with man_sig_qingyun_03, got %d" % int(ev.get("fit", 0)))
	var ctrait := CombatTraitsData.get_trait_for_resident(test_res)
	_check(String(ctrait.get("dao", "")) == "剑道", "Expected 剑道 trait for man_sig_qingyun_03, got %s" % String(ctrait.get("dao", "")))
	var body_test := test_res.duplicate(true)
	body_test["manual"] = "man_sig_wuliang_03"
	body_test["root_id"] = "none_body"
	var bt_chk: Dictionary = gdata.check_body_temper_eligibility(body_test, 1, [{"id": "body_dojo", "under_construction": false}])
	_check(bool(bt_chk.get("ok", false)), "New body manual man_sig_wuliang_03 should satisfy body temper eligibility: %s" % str(bt_chk))

	# 4. Verify interact_sect_npc (visit, spar, recruit) & resident conversion
	state.add_resources({"spirit_stone": 2000.0, "spirit_jade": 20.0, "silver": 2000.0})
	var qy_roster: Array = state.get_sect_roster("sect_qingyun")
	_check(qy_roster.size() == 5, "sect_qingyun should return 5 roster NPCs")
	var bc_prodigy := SectRosterSystem.get_sect_prodigies(state.find_universe_sect("sect_baicao"))[0]
	var bc_pid := String(bc_prodigy.get("id", ""))
	var v1: Dictionary = state.interact_sect_npc("sect_baicao", bc_pid, "visit")
	_check(bool(v1.get("ok", false)), "Visit sect_baicao prodigy failed: %s" % str(v1))
	_check(int(state.get_sect_npc_state(bc_pid).get("favor", 0)) == 32, "Expected favor 32 after first visit")

	state.residents[0]["evaluation"]["power"] = 99999
	var sp1: Dictionary = state.interact_sect_npc("sect_baicao", bc_pid, "spar")
	_check(bool(sp1.get("ok", false)) and bool(sp1.get("victory", false)), "Sparring sect_baicao prodigy should win: %s" % str(sp1))
	var sp2: Dictionary = state.interact_sect_npc("sect_baicao", bc_pid, "spar")
	_check(not bool(sp2.get("ok", false)), "Second spar in same month should be rate-limited")

	# Raise favor via visits to >= 60 and recruit downstream prodigy
	state.interact_sect_npc("sect_baicao", bc_pid, "visit")
	var pop_before: int = state.residents.size()
	var rec1: Dictionary = state.interact_sect_npc("sect_baicao", bc_pid, "recruit")
	_check(bool(rec1.get("ok", false)), "Recruiting sect_baicao prodigy failed: %s" % str(rec1))
	_check(state.residents.size() == pop_before + 1, "Recruited sect prodigy must join GameState.residents")
	var joined: Dictionary = state.residents[state.residents.size() - 1]
	_check(String(joined.get("name", "")) == String(bc_prodigy.get("name", "")), "Recruited prodigy name mismatch")
	_check(String(joined.get("physique", "")) == String(bc_prodigy.get("physique", "")), "Recruited prodigy physique mismatch")
	_check(String(joined.get("manual", "")) == String(bc_prodigy.get("manual", "")), "Recruited prodigy manual mismatch")
	_check(state.owned_manuals.has(String(bc_prodigy.get("manual", ""))), "Recruiting prodigy must grant their signature manual")

	# Supreme sect master cannot be recruited before conquest
	var qy_master := SectRosterSystem.get_sect_master(state.find_universe_sect("sect_qingyun"))
	var master_chk: Dictionary = state.can_recruit_sect_npc("sect_qingyun", String(qy_master.get("id", "")))
	_check(not bool(master_chk.get("ok", true)), "Supreme sect master must not be recruitable before conquest")

	# 5. Verify SiegeWorldGenerator uses real named Sect Master & Elders/Prodigies
	var siege_gen = load("res://scripts/world/siege_world_generator.gd")
	var siege_data: Dictionary = siege_gen.generate_siege(state, "rival_sect", "sect_qingyun")
	var enemies: Array = siege_data.get("enemies", [])
	var found_master_boss := false
	var found_named_elite := false
	for e in enemies:
		var ename := String(e.get("name", ""))
		if bool(e.get("is_boss", false)) and ename.contains("顾凌霄"):
			found_master_boss = true
		if not bool(e.get("is_boss", false)) and (ename.contains("谢沧溟") or ename.contains("白素衣") or ename.contains("林青玄")):
			found_named_elite = true
	_check(found_master_boss, "Siege of sect_qingyun must spawn Sect Master 顾凌霄 as Boss")
	_check(found_named_elite, "Siege of sect_qingyun must spawn named Elders/Prodigies as defenders")

	# 6. Verify PanelDiplomacy renders roster button & expands NPC cards cleanly
	if change_scene_to_file("res://scenes/main_game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var dip := current_scene.find_child("PanelDiplomacy", true, false)
	_check(dip != null, "PanelDiplomacy not found in main_game")
	if dip != null:
		dip.visible = true
		dip.call("refresh")
		var btn_ros := dip.find_child("BtnUniverseRoster_sect_qingyun", true, false) as Button
		_check(btn_ros != null, "BtnUniverseRoster_sect_qingyun missing in PanelDiplomacy")
		if btn_ros != null:
			btn_ros.pressed.emit()
			var rbox := dip.find_child("RosterBox_sect_qingyun", true, false)
			_check(rbox != null, "RosterBox_sect_qingyun did not appear after clicking BtnUniverseRoster_sect_qingyun")
			var btn_visit := dip.find_child("BtnNpcVisit_npc_qingyun_master", true, false) as Button
			_check(btn_visit != null, "BtnNpcVisit_npc_qingyun_master missing inside expanded roster")

	# 7. Save/Load persistence of sect_npc_states & roster hydration
	var payload: Dictionary = state.export_save_payload()
	# Simulate older save missing roster arrays on sects_universe
	for si in range((payload["sects_universe"] as Array).size()):
		(payload["sects_universe"][si] as Dictionary).erase("roster")
	state.start_new_game(11111, 512, 2)
	_check(state.sect_npc_states.is_empty(), "start_new_game must clear sect_npc_states")
	_check(state.import_save_payload(payload), "import_save_payload failed")
	_check(bool(state.get_sect_npc_state(bc_pid).get("recruited", false)), "Save/load lost recruited state for sect NPC")
	_check(state.get_sect_roster("sect_qingyun").size() == 5, "Save/load failed to re-hydrate sect rosters")

	if not failed:
		print("ALL MANUALS & SECT ROSTER CHECKS PASSED! (manuals=%d, curated_manuals=%d, curated_npcs=%d, total_npcs=%d)" % [
			all_manuals.size(), curated_manuals.size(), curated_npc_count, total_npc_count
		])
	quit(1 if failed else 0)
