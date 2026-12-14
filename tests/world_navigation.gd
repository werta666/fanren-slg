extends SceneTree
## Run from the project root: godot --headless --log-file NUL --script res://tests/world_navigation.gd

var _world
var _center: Vector2i
var _failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		push_error("Navigation test timed out")
		quit(1)
	)


# The starter hut blocks this line, forcing A* even if the tested cell is free.
# Compare the live world and the grid actually used by the most recent search.
func _check_cell(label: String, cell: Vector2i, blocked: bool, weight := 1.0) -> void:
	var start := _center + Vector2i(-3, 0)
	var goal := _center + Vector2i(3, 0)
	var path: Array = _world.find_world_path(start, goal)
	var grid: AStarGrid2D = _world._pathfinder._grid
	var local: Vector2i = cell - _world.generator.bounds.position
	if (path.size() < 2 or path.back() != _world.grid_to_world_elevated(goal)
			or _world.is_point_blocked(cell) != blocked
			or grid.is_point_solid(local) != blocked
			or not is_equal_approx(grid.get_point_weight_scale(local), weight)):
		_failed = true
		push_error("Navigation mismatch after %s at %s" % [label, cell])


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	var state = root.get_node("GameState")
	state.start_new_game(120314, 512, 2)
	state.set_speed(0)
	_center = state.valley_center
	var neighbor: Dictionary = state.npc_settlements[0]
	neighbor.grid_pos = _center + Vector2i(0, 1)
	if change_scene_to_file("res://scenes/main_game.tscn") != OK:
		quit(1)
		return
	await scene_changed
	_world = current_scene.get_node("WorldScene")
	# Let Camera2D update the canvas transform and mount the starter chunks.
	for i in 80:
		await process_frame
	_check_cell("settlement placement", neighbor.grid_pos, true)
	neighbor.stance = "annexed"
	state.npc_settlements_changed.emit(state.npc_settlements)
	_check_cell("annexation", neighbor.grid_pos, false)

	# Expand a 1x1 hut across a chunk boundary, shrink it and remove it.
	var plot := _center + Vector2i(-1, -2)
	var extra := plot + Vector2i(1, 1)
	var building: Dictionary = state.place_building("hut", plot, true)
	_check_cell("building placement", plot, true)
	_check_cell("small footprint", extra, false)
	state.transmute_building(building.uid, "gentry_manor", true)
	_check_cell("large footprint", extra, true)
	state.transmute_building(building.uid, "hut", true)
	_check_cell("restored footprint", extra, false)
	state.demolish_building(building.uid, 0.0)
	_check_cell("demolition", plot, false)
	state.place_road("mud", plot, true)
	_check_cell("road placement", plot, false, 0.60)
	state.demolish_road(plot, 0.0)
	_check_cell("road removal", plot, false)

	var tree: Vector2i = _world.find_nearest_resource("wood", _center).grid_pos
	var cc: Vector2i = tree / _world.CHUNK_SIZE
	_check_cell("starter tree", tree, true)
	_world._unmount_chunk(cc)
	_check_cell("chunk eviction", tree, true)
	_world._mount_chunk(cc)
	_check_cell("chunk reload", tree, true)
	_world.extract_from_resource_node(_world.generator.coord_uid(tree.x, tree.y), 100000)
	_check_cell("depletion", tree, false)
	_world._unmount_chunk(cc)
	_world._mount_chunk(cc)
	_check_cell("reload after depletion", tree, false)

	if not _failed:
		print("World navigation checks passed")
	quit(1 if _failed else 0)
