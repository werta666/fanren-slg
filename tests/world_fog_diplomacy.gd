extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/world_fog_diplomacy.gd

const FogOfWarScript := preload("res://scripts/systems/fog_of_war_system.gd")

var state
var world
var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		push_error("world_fog_diplomacy test timed out")
		quit(1)
	)


func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func _find_unexplored_clear_cell() -> Vector2i:
	var vc: Vector2i = state.valley_center
	for r in range(FogOfWarScript.INITIAL_VALLEY_RADIUS + 4, 48):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var g: Vector2i = vc + Vector2i(dx, dy)
				if state.is_cell_explored(g):
					continue
				var cell: Dictionary = state.meadow.sample_cell(g.x, g.y)
				if bool(cell.get("walkable", false)) and state.meadow.resource_kind_at(g).is_empty():
					var blocked_by_settlement := false
					for n in state.npc_settlements:
						if Vector2(g).distance_to(Vector2(n.grid_pos)) < 6.0:
							blocked_by_settlement = true
							break
					if not blocked_by_settlement:
						return g
	return Vector2i(-1, -1)


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	state = root.get_node("GameState")

	# 0. Seed determinism & seed variation (terrain, neighbors, wild caves)
	state.start_new_game(111111, 512, 2)
	state.set_speed(0)
	var samples_111 := {}
	for off in [Vector2i(28, -19), Vector2i(-31, 22), Vector2i(19, 34), Vector2i(-24, -27)]:
		var p111: Vector2i = state.valley_center + off
		samples_111[off] = String(state.meadow.sample_cell(p111.x, p111.y).get("tile", ""))
	var n111_a: Vector2i = state.npc_settlements[0].grid_pos
	var caves_111_a: int = state.active_caves.size()
	_check(caves_111_a >= 2, "Expected >=2 initial seeded wild caves, got %d" % caves_111_a)
	var c111_a: Vector2i = state.active_caves[0].grid_pos
	for c in state.active_caves:
		_check(not bool(c.get("discovered", true)), "Initial wild cave %s should start hidden in fog" % String(c.get("name", "")))
		_check(not state.is_cell_explored(c.grid_pos), "Initial wild cave should spawn outside explored valley")
	state.reveal_fog_around(c111_a, 4, false)
	_check(bool(state.active_caves[0].get("discovered", false)), "Revealing fog at cave should flip discovered=true")

	state.start_new_game(222222, 512, 2)
	state.set_speed(0)
	var diff_terrain := false
	for off in samples_111.keys():
		var p222: Vector2i = state.valley_center + (off as Vector2i)
		if String(state.meadow.sample_cell(p222.x, p222.y).get("tile", "")) != String(samples_111[off]):
			diff_terrain = true
	var n222: Vector2i = state.npc_settlements[0].grid_pos
	var c222: Vector2i = state.active_caves[0].grid_pos
	_check(n222 != n111_a or c222 != c111_a or diff_terrain, "Different world seeds should randomize world layout")

	state.start_new_game(111111, 512, 2)
	state.set_speed(0)
	_check(state.npc_settlements[0].grid_pos == n111_a, "Same seed must deterministically reproduce neighbor position")
	_check(state.active_caves[0].grid_pos == c111_a, "Same seed must deterministically reproduce wild cave position")
	for off in samples_111.keys():
		var p_recheck: Vector2i = state.valley_center + (off as Vector2i)
		_check(String(state.meadow.sample_cell(p_recheck.x, p_recheck.y).get("tile", "")) == String(samples_111[off]), "Same seed must deterministically reproduce terrain")

	state.start_new_game(120314, 1024, 2)
	state.set_speed(0)

	# 1. Open-world multi-biome verification
	_check(state.meadow.bounds == Rect2i(0, 0, 1024, 1024), "WorldGenerator bounds should span full 1024x1024 world")
	var seen_tiles := {}
	for gy in range(state.valley_center.y - 70, state.valley_center.y + 70, 2):
		for gx in range(state.valley_center.x - 70, state.valley_center.x + 70, 2):
			seen_tiles[String(state.meadow.sample_cell(gx, gy).get("tile", ""))] = true
	for expected in ["grass", "fertile", "forest", "rock", "water"]:
		_check(seen_tiles.has(expected), "Missing open-world biome tile: %s" % expected)

	# 2. Initial Fog of War & Civ6 Neighbor undiscovered gating
	_check(state.is_cell_visible(state.valley_center) and state.is_cell_explored(state.valley_center), "Valley center should start visible & explored")
	_check(state.npc_settlements.size() == 2, "Expected 2 neighbor settlements")
	var n0: Dictionary = state.npc_settlements[0]
	var n0_uid := int(n0.uid)
	var n0_pos: Vector2i = n0.grid_pos
	_check(not state.is_cell_explored(n0_pos), "Neighbor %s at %s should start inside unexplored fog" % [n0.name, n0_pos])
	_check(String(n0.get("contact_stage", "")) == "undiscovered", "Neighbor should start undiscovered")

	var gift_locked: Dictionary = state.diplomacy_gift_neighbor(n0_uid)
	_check(not bool(gift_locked.get("ok", false)), "Diplomacy must be blocked while undiscovered")

	# 3. Exploration-gated road & building placement
	state.add_resources({"wood": 200.0, "stone": 200.0, "silver": 500.0})
	var fog_cell := _find_unexplored_clear_cell()
	_check(fog_cell.x >= 0, "Could not find unexplored clear walkable cell")
	var fog_build: Dictionary = state.can_place_building("hut", fog_cell)
	_check(not bool(fog_build.get("ok", false)) and "迷雾" in String(fog_build.get("reason", "")), "Building in unexplored fog must fail with fog reason")
	var fog_road: Dictionary = state.place_road("mud", fog_cell, false)
	_check(not bool(fog_road.get("ok", false)) and "迷雾" in String(fog_road.get("message", "")), "Paving road in unexplored fog must fail with fog reason")

	# Reveal fog -> now both road & building succeed!
	state.reveal_fog_around(fog_cell, 3, true)
	_check(state.is_cell_explored(fog_cell), "Revealed cell must be marked explored")
	var clear_road: Dictionary = state.place_road("mud", fog_cell, true)
	_check(bool(clear_road.get("ok", false)), "Paving road after exploration failed: %s" % str(clear_road))
	state.demolish_road(fog_cell, 0.0)
	var clear_build: Dictionary = state.can_place_building("hut", fog_cell)
	_check(bool(clear_build.get("ok", false)), "Building check after exploration failed: %s" % str(clear_build))

	# 4. Neighbor discovery -> Envoy -> First contact established
	state.reveal_fog_around(n0_pos, 4, true)
	n0 = state.npc_settlements[0]
	_check(String(n0.get("contact_stage", "")) == "discovered", "Revealing fog at neighbor should promote contact_stage to discovered")
	var gift_discovered: Dictionary = state.diplomacy_gift_neighbor(n0_uid)
	_check(not bool(gift_discovered.get("ok", false)), "Diplomacy must remain locked until Envoy completes first contact")

	var envoy_res: Dictionary = state.dispatch_neighbor_envoy(n0_uid)
	_check(bool(envoy_res.get("ok", false)), "dispatch_neighbor_envoy failed: %s" % str(envoy_res))
	_check(bool(state.npc_settlements[0].get("envoy_dispatched", false)), "envoy_dispatched should be true")

	var contact_res: Dictionary = state.complete_neighbor_first_contact(n0_uid, int(envoy_res.get("resident_uid", -1)))
	_check(bool(contact_res.get("ok", false)), "complete_neighbor_first_contact failed")
	_check(String(state.npc_settlements[0].get("contact_stage", "")) == "established", "contact_stage should be established")

	var gift_ok: Dictionary = state.diplomacy_gift_neighbor(n0_uid)
	_check(bool(gift_ok.get("ok", false)), "Diplomacy gift should succeed once contact is established: %s" % str(gift_ok))

	# 5. Live UI check in scene
	if change_scene_to_file("res://scenes/main_game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	world = current_scene.find_child("WorldScene", true, false)
	var hud = current_scene.find_child("HUD", true, false)
	_check(world != null and hud != null, "Expected WorldScene and HUD nodes")
	for _i in 6:
		await process_frame
	hud.call("open_diplomacy_panel", "neighbors", -1)
	await process_frame
	var pdip = hud.find_child("PanelDiplomacy", true, false)
	_check(pdip != null, "Expected PanelDiplomacy node")
	var n1_uid: int = int(state.npc_settlements[1].uid)
	var card_n0 = pdip.find_child("NeighborCard_%d" % n0_uid, true, false)
	var card_n1 = pdip.find_child("NeighborCard_%d" % n1_uid, true, false)
	_check(card_n0 != null and card_n1 != null, "Expected both NeighborCard UI nodes")
	_check(card_n0.find_child("BtnNeighborGift_%d" % n0_uid, true, false) != null, "Established neighbor should show diplomacy actions")
	_check(card_n1.find_child("BtnNeighborGift_%d" % n1_uid, true, false) == null, "Undiscovered neighbor #2 must NOT show diplomacy actions")
	_check(card_n1.find_child("BtnDispatchEnvoy_%d" % n1_uid, true, false) == null, "Undiscovered neighbor #2 must NOT show envoy button")

	# 6. Save/Load persistence of fog & contact stages
	var payload: Dictionary = state.export_save_payload()
	# Verify Stage-1 ("discovered") UI on #2 before testing load
	state.reveal_fog_around(state.npc_settlements[1].grid_pos, 4, false)
	_check(String(state.npc_settlements[1].get("contact_stage", "")) == "discovered", "Neighbor #2 should become discovered after reveal")
	pdip.call("refresh")
	await process_frame
	card_n1 = pdip.find_child("NeighborCard_%d" % n1_uid, true, false)
	_check(card_n1 != null and card_n1.find_child("BtnDispatchEnvoy_%d" % n1_uid, true, false) != null, "Discovered neighbor #2 should show BtnDispatchEnvoy")
	_check(card_n1 != null and card_n1.find_child("BtnNeighborGift_%d" % n1_uid, true, false) == null, "Discovered neighbor #2 must NOT show diplomacy actions before envoy arrival")

	state.start_new_game(99999, 512, 1)
	_check(not state.is_cell_explored(fog_cell), "New game should clear prior explored fog")
	_check(state.import_save_payload(payload), "Failed to import save with fog_of_war")
	_check(state.is_cell_explored(fog_cell), "Loaded save lost explored fog cell")
	_check(String(state.npc_settlements[0].get("contact_stage", "")) == "established", "Loaded save lost established neighbor stage")
	_check(String(state.npc_settlements[1].get("contact_stage", "")) == "undiscovered", "Loaded save lost undiscovered neighbor stage")

	if not failed:
		print("World fog & Civ6 diplomacy checks passed")
	quit(1 if failed else 0)
