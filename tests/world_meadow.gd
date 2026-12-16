extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/world_meadow.gd

var state
var world
var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		push_error("Meadow test timed out")
		quit(1)
	)


func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func _start(seed_value: int) -> Dictionary:
	state.start_new_game(seed_value, 512, 0)
	state.set_speed(0)
	var layout := {}
	var meadow = state.meadow
	var starter_rect := Rect2i(state.valley_center - Vector2i(10, 10), Vector2i(20, 20))
	_check(meadow.bounds == Rect2i(0, 0, 512, 512), "Expected open 512x512 world bounds")
	for y in range(starter_rect.position.y, starter_rect.end.y):
		for x in range(starter_rect.position.x, starter_rect.end.x):
			var g := Vector2i(x, y)
			var kind: String = meadow.resource_kind_at(g)
			if not kind.is_empty():
				layout[g] = kind
	for kind in ["pine", "bamboo", "stone", "iron", "coal", "herb"]:
		_check(kind in layout.values(), "Missing starter supply %s" % kind)
	_check(state.modified_resources.is_empty() and state.buildings.size() == 2, "New game kept prior changes")
	return layout


func _check_open_chunks() -> void:
	var meadow = state.meadow
	_check(world.generator == meadow and not world._chunk_cache.is_empty(), "Wrong live world chunks")
	for cc: Vector2i in world._chunk_cache:
		_check(meadow.contains_chunk(cc), "Outside chunk cached at %s" % cc)


func _check_blocked(g: Vector2i) -> void:
	_check(world.is_point_blocked(g), "Walkable obstacle or exterior at %s" % g)
	_check(state.place_building("hut", g, true).is_empty(), "Hut placed at %s" % g)
	_check(not state.place_road("mud", g, true).ok, "Road placed at %s" % g)


func _clear(g: Vector2i) -> void:
	var uid: int = state.meadow.coord_uid(g.x, g.y)
	_check_blocked(g)
	var mined: Dictionary = world.extract_from_resource_node(uid, 1)
	_check(mined.get("remaining", 0) > 0, "No partial harvest at %s" % g)
	_check_blocked(g)
	var cleared: Dictionary = world.extract_from_resource_node(uid, 10000)
	_check(cleared.get("remaining", -1) == 0 and not world.is_point_blocked(g), "Still blocked at %s" % g)


func _check_progress(wood: Vector2i, stone: Vector2i, herb: Dictionary, amount: int) -> void:
	_check_open_chunks()
	for g: Vector2i in [wood, stone]:
		_check(not state.has_resource_obstacle(g) and state.modified_resources.get(g, {}).get("depleted", false),
				"Cleared obstacle returned at %s" % g)
	_check(state.get_building_at(stone).get("id") == "gentry_manor" and state.roads.has(wood), "Lost construction")
	_check(world.get_resource_node_by_uid(herb.uid).get("amount") == amount, "Partial harvest was reset")
	_check_blocked(herb.grid_pos)


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	state = root.get_node("GameState")
	var first := _start(12345)
	var layout := _start(120314)
	_check(layout != first, "Changing seed did not change the resource layout")
	if change_scene_to_file("res://scenes/main_game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	world = current_scene.get_node("WorldScene")
	for i in 10:
		await process_frame
	_check_open_chunks()
	_check(not world._site_nodes.is_empty(), "Open world should contain landmarks in the outer world")
	var edge := Vector2i(state.map_size - 1, state.valley_center.y)
	_check_blocked(edge + Vector2i.RIGHT)
	_check(state.place_building("gentry_manor", edge, true).is_empty(), "2x2 crossed world edge")

	# Isolate a stone in the last of four footprint cells so checking only the
	# origin would let construction through. The same plot must work once mined.
	var stone := Vector2i.ZERO
	for g: Vector2i in layout:
		if (layout[g] == "stone" and state.plot_block_reason(g - Vector2i.ONE).is_empty()
				and state.plot_block_reason(g - Vector2i.RIGHT).is_empty()
				and state.plot_block_reason(g - Vector2i.DOWN).is_empty()):
			stone = g
			break
	if stone == Vector2i.ZERO or failed:
		push_error("Could not prepare starter meadow")
		quit(1)
		return
	var origin := stone - Vector2i.ONE
	_check(state.place_building("gentry_manor", origin, true).is_empty(), "2×2 overlapped a stone")
	_clear(stone)
	_check(not state.place_building("gentry_manor", origin, true).is_empty(), "Could not build after mining")
	var wood: Vector2i = layout.find_key("pine")
	_clear(wood)
	_check(state.place_road("mud", wood, true).ok, "Could not pave after logging")
	var herb: Dictionary = world.find_nearest_resource("herb", state.valley_center)
	var remaining := int(herb.amount) - 3
	world.extract_from_resource_node(herb.uid, 3)
	_check(state.force_advance_era(), "Era advancement failed")
	await process_frame
	_check_progress(wood, stone, herb, remaining)

	var saved := var_to_bytes(state.export_save_payload())
	_check(_start(120314) == layout, "Same seed did not reproduce the meadow")
	world.rebuild_world(state.world_seed, state.map_size)
	await process_frame
	_check_open_chunks()
	_check_blocked(wood)
	_check_blocked(stone)
	var payload: Dictionary = bytes_to_var(saved)
	_check(state.import_save_payload(payload), "Could not load save")
	state.set_speed(0)
	world.rebuild_world(state.world_seed, state.map_size)
	await process_frame
	_check_progress(wood, stone, herb, remaining)
	for _era_step in range(3):
		_check(state.force_advance_era(), "Missing later era")
		await process_frame
	_check(not state.force_advance_era(), "Advanced beyond last era")
	payload.version -= 1
	_check(not state.import_save_payload(payload), "Accepted old save format")
	if not failed:
		print("World meadow checks passed")
	quit(1 if failed else 0)
