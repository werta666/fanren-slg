extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/world_workforce.gd

var world
var sim
var failed := false
var staff_updates := 0


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		push_error("Workforce test timed out")
		quit(1)
	)


func _check(ok: bool, description: String) -> void:
	if not ok:
		failed = true
		push_error(description)


func _frames(count: int) -> void:
	for i in count:
		await process_frame
		_check(world._path_count <= world.MAX_UNIT_PATHS_PER_FRAME, "Exceeded path budget")


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	sim = root.get_node("GameState")
	sim.start_new_game(120314, 512, 0)
	sim.set_speed(0)
	var center: Vector2i = sim.valley_center
	var lumber: Dictionary = sim.place_building("lumber", center + Vector2i(-3, -1), true)
	change_scene_to_file("res://scenes/main_game.tscn")
	await scene_changed
	world = current_scene.get_node("WorldScene")
	await _frames(80)
	var workers: Array = []
	var farmers: Array = []
	var farm: Dictionary = sim.get_building_at(center + Vector2i(2, 0))
	for u in world._unit_nodes:
		if u.work_post_uid == lumber.uid:
			workers.append(u)
		if u.work_post_uid == farm.uid:
			farmers.append(u)
	_check(workers.size() == 2 and farmers.size() == 2, "Expected two workers at each post")
	if failed:
		quit(1)
		return
	_check(workers[0].mobile_hauler != workers[1].mobile_hauler, "One mobile lumber hauler")
	var posted = workers[1] if workers[0].mobile_hauler else workers[0]
	var farmer = farmers[0]
	sim.building_updated.connect(func(_b): staff_updates += 1)
	_check(sim.assign_worker_to_building(farmer.resident_uid, farm.uid), "Same-post assignment failed")
	_check(staff_updates == 0, "Same-post assignment sent redundant building updates")
	sim.set_speed(8)
	await _frames(65)
	var field_pos: Vector2i = farmer.current_grid
	var posted_pos: Vector2i = posted.current_grid
	var grain: float = sim.stats_harvested.grain
	var wood: float = sim.stats_harvested.wood
	_check(field_pos.distance_to(farm.grid_pos) <= 2.5, "Farmer never arrived at field")
	var resource_uid: int = posted.target_node_uid
	var amount: int = world.get_resource_node_by_uid(resource_uid).amount
	# In the starting meadow the entire plot fits the camera cache. Expand and
	# move to the outer corner to exercise the same off-screen worker behavior.
	for era in 4:
		sim.force_advance_era()
	world.camera._set_zoom_target(world.camera.max_zoom)
	var corner: Vector2i = sim.meadow.bounds.end - Vector2i.ONE
	if posted_pos.x >= center.x:
		corner.x = sim.meadow.bounds.position.x
	if posted_pos.y >= center.y:
		corner.y = sim.meadow.bounds.position.y
	world.camera.focus_on(world.grid_to_world_elevated(corner), true)
	await _frames(110)
	_check(posted._sim_tier == 3 and not world._res_by_uid.has(resource_uid), "Chunk did not unload")
	_check(world.get_resource_node_by_uid(resource_uid).amount < amount, "Unloaded stock not consumed")
	_check(sim.stats_harvested.wood > wood and sim.stats_harvested.grain > grain, "Offscreen work stopped")
	_check(farmer.current_grid == field_pos and posted.current_grid == posted_pos, "Posted workers left their posts")
	_check(staff_updates == 0, "Repeated deliveries changed staff")

	sim.set_speed(0)
	var frozen: Dictionary = sim.stats_harvested.duplicate()
	world.camera.focus_on(world.grid_to_world_elevated(center), true)
	await _frames(80)
	_check(sim.stats_harvested == frozen, "Work advanced while paused")
	_check(world._res_by_uid[resource_uid].amount < amount, "Remount restored spent resources")
	_check(not sim.assign_worker_to_building(posted.resident_uid, farm.uid), "Accepted a full post")
	_check(lumber.assigned_worker_uids.has(posted.resident_uid), "Failed transfer lost the old post")
	sim.unassign_worker(farmer.resident_uid)
	_check(sim.assign_worker_to_building(posted.resident_uid, farm.uid), "Transfer to vacant post failed")
	await _frames(3)
	_check(posted.work_post_uid == farm.uid and posted.target_node_uid < 0, "Worker kept the old task")
	_check(farmer.work_post_uid < 0, "Removed farmer kept producing")
	sim.demolish_building(lumber.uid, 0.0)
	await _frames(3)
	for u in world._unit_nodes:
		_check(u.work_post_uid != lumber.uid, "Removed building kept a worker")
	world.quick_dispatch_mortals("wood")
	var runners := 0
	var stationed := 0
	for u in world._unit_nodes:
		if u.work_post_uid == u.AUTO_GATHER_POST:
			if u.mobile_hauler:
				runners += 1
			else:
				stationed += 1
	_check(runners == 1 and stationed > 0, "Global priority did not share hauling")
	sim.auto_job_priority = "balanced"
	# More than a frame of orders, then replace and cancel a queued destination.
	for u in world._unit_nodes:
		u.command_move_to(center + Vector2i(3, -2))
	_check(not world._path_queue.is_empty(), "Burst of orders was not queued")
	var queued = world._path_queue.values().back()
	if queued == farmer:
		queued = world._path_queue.values().front()
	queued.stop_orders()
	_check(not world._path_queue.has(queued.uid), "Cancelled order kept a queue slot")
	farmer.command_move_to(center + Vector2i(0, -2))
	world.visible = false
	sim.set_speed(8)
	await _frames(35)
	world.visible = true
	_check(world._path_queue.is_empty() and not queued._path_pending, "Queue not drained")
	_check(queued.is_idle(), "Cancelled order resumed")
	_check(farmer.current_grid.distance_to(center + Vector2i(0, -2)) < 1.5, "Manual order ignored")
	if not failed:
		print("World workforce checks passed")
	quit(1 if failed else 0)
