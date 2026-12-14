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
	var bounds: Rect2i = meadow.bounds
	_check(bounds == Rect2i(state.valley_center - Vector2i(10, 10), Vector2i(20, 20)), "Wrong initial bounds")
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var g := Vector2i(x, y)
			var kind: String = meadow.resource_kind_at(g)
			if not kind.is_empty():
				layout[g] = kind
	for kind in ["pine", "bamboo", "stone", "iron", "coal", "herb"]:
		_check(kind in layout.values(), "Missing starter supply %s" % kind)
	_check(state.modified_resources.is_empty() and state.buildings.size() == 2, "New game kept prior changes")
	return layout


func _check_chunks(side: int) -> void:
	var meadow = state.meadow
	var bounds: Rect2i = meadow.bounds
	_check(world.generator == meadow and bounds.size == Vector2i(side, side), "Wrong live meadow")
	# The first expansion fills the same four chunks that held the starting plot.
	var grass := 0
	for cc: Vector2i in world._chunk_cache:
		_check(meadow.contains_chunk(cc), "Outside chunk cached at %s" % cc)
		var chunk: Dictionary = world._chunk_cache[cc]
		for i in 256:
			var g := cc * 16 + Vector2i(i % 16, i / 16)
			var inside := bounds.has_point(g)
			if inside:
				grass += 1
			_check(chunk.tiles[i] == ("grass" if inside else "") and chunk.elevs[i] == 0
					and chunk.walkables[i] == int(inside), "Wrong terrain at %s" % g)
		for item in chunk.resources + chunk.decals:
			_check(bounds.has_point(item.grid_pos), "Outside prop at %s" % item.grid_pos)
	_check(grass == side * side and world._chunk_cache.size() == 4, "Stale or missing edge chunks")
	var outside := bounds.end / 16 + Vector2i.ONE
	_check(meadow.generate_chunk(outside.x, outside.y).is_empty(), "Generated an outside chunk")
	_check(world._ensure_chunk(outside.x, outside.y).is_empty() and not world._chunk_cache.has(outside),
			"World cached an outside chunk on request")
	_check_grass_border(bounds)


func _check_grass_border(bounds: Rect2i) -> void:
	# The two visible rows of grass are decorative on all four sides.
	var center := bounds.get_center()
	for direction: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var edge := (center + direction * bounds.size.x).clamp(bounds.position, bounds.end - Vector2i.ONE)
		for depth in [1, 2]:
			var g: Vector2i = edge + direction * depth
			_check_blocked(g)
			_check(state.meadow.resource_kind_at(g).is_empty(), "Resource on decorative grass at %s" % g)
			_check(world.find_world_path(center, g).is_empty(), "Path reached decorative grass at %s" % g)
			# At era 1 the border falls entirely in the neighboring chunks.
			if state.current_era == 1:
				var cc: Vector2i = g / world.CHUNK_SIZE
				_check(state.meadow.generate_chunk(cc.x, cc.y).is_empty(), "Generated border chunk %s" % cc)
				_check(world._ensure_chunk(cc.x, cc.y).is_empty() and not world._chunk_cache.has(cc),
						"Cached border chunk %s" % cc)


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
	_check_chunks(32)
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
	_check_chunks(20)
	_check(world._site_nodes.is_empty() and world._ecology_camps.is_empty() and state.active_caves.is_empty(),
			"Opening meadow contained a landmark, camp or cave")
	var bounds: Rect2i = state.meadow.bounds
	var edge_checked := false
	for y in range(bounds.position.y, bounds.end.y - 1):
		var edge := Vector2i(bounds.end.x - 1, y)
		if state.plot_block_reason(edge).is_empty() and state.plot_block_reason(edge + Vector2i.DOWN).is_empty():
			_check_blocked(edge + Vector2i.RIGHT)
			_check(state.place_building("gentry_manor", edge, true).is_empty(), "2×2 crossed the edge")
			edge_checked = true
			break
	_check(edge_checked, "No testable edge cells")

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
	var expanded := false
	for y in range(bounds.position.y, bounds.end.y):
		var g := Vector2i(bounds.end.x, y)
		if not world.is_point_blocked(g) and not state.place_building("hut", g, true).is_empty():
			expanded = true
			break
	_check(expanded, "Newly unlocked ground was not buildable")

	var saved := var_to_bytes(state.export_save_payload())
	_check(_start(120314) == layout, "Same seed did not reproduce the meadow")
	world.rebuild_world(state.world_seed, state.map_size)
	await process_frame
	_check_chunks(20)
	_check_blocked(wood)
	_check_blocked(stone)
	var payload: Dictionary = bytes_to_var(saved)
	_check(state.import_save_payload(payload), "Could not load meadow save")
	state.set_speed(0)
	world.rebuild_world(state.world_seed, state.map_size)
	await process_frame
	_check_progress(wood, stone, herb, remaining)
	for side in [48, 64, 80]:
		_check(state.force_advance_era(), "Missing later era")
		await process_frame
		var area: Rect2i = state.meadow.bounds
		_check(area.size == Vector2i(side, side), "Wrong expansion size")
		world.set_minimap_mode("global")
		_check(world._get_minimap_window().span == side, "Minimap extends beyond unlocked area")
		world.camera.focus_on(world.grid_to_world(area.end + Vector2i(30, 30)), true)
		_check(world.world_to_grid(world.camera.global_position) == area.end - Vector2i.ONE, "Camera escaped")
		_check(world.find_world_path(state.valley_center, area.end).is_empty(), "Path crossed the boundary")
		for cc: Vector2i in world._chunk_cache:
			_check(state.meadow.contains_chunk(cc), "Exterior chunk after expansion")
	_check(not state.force_advance_era(), "Expanded beyond last era")
	payload.version -= 1
	_check(not state.import_save_payload(payload), "Accepted old save format")
	if not failed:
		print("World meadow checks passed")
	quit(1 if failed else 0)
