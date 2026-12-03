extends RefCounted
class_name WorldPathfinder
## Local windowed A* pathfinding and walkable neighbor lookup for WorldMap.


static func find_world_path(world_map: Node2D, from_g: Vector2i, to_g: Vector2i) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if not world_map.call("is_in_bounds", from_g) or not world_map.call("is_in_bounds", to_g):
		return result
	if from_g == to_g:
		result.append(world_map.call("grid_to_world_elevated", to_g))
		return result

	var map_sz: int = int(world_map.get("map_size"))
	var min_x := maxi(0, from_g.x - 24)
	var max_x := mini(map_sz - 1, from_g.x + 24)
	var min_y := maxi(0, from_g.y - 24)
	var max_y := mini(map_sz - 1, from_g.y + 24)

	var step_to := to_g
	var dx := to_g.x - from_g.x
	var dy := to_g.y - from_g.y
	var d_cheb := maxi(absi(dx), absi(dy))
	if d_cheb > 20:
		var scale_f := 20.0 / float(d_cheb)
		step_to = Vector2i(
			clampi(from_g.x + int(round(float(dx) * scale_f)), min_x + 1, max_x - 1),
			clampi(from_g.y + int(round(float(dy) * scale_f)), min_y + 1, max_y - 1)
		)
	else:
		step_to = Vector2i(clampi(to_g.x, min_x, max_x), clampi(to_g.y, min_y, max_y))

	if bool(world_map.call("is_point_blocked", step_to)):
		step_to = find_adjacent_walkable(world_map, step_to, from_g)
		step_to.x = clampi(step_to.x, min_x, max_x)
		step_to.y = clampi(step_to.y, min_y, max_y)

	var d_max := maxi(absi(step_to.x - from_g.x), absi(step_to.y - from_g.y))
	if d_max > 0 and d_max <= 20:
		var clear_line := true
		for s in range(1, d_max + 1):
			var t := float(s) / float(d_max)
			var gp := Vector2i(int(round(lerpf(float(from_g.x), float(step_to.x), t))), int(round(lerpf(float(from_g.y), float(step_to.y), t))))
			if gp != step_to and bool(world_map.call("is_point_blocked", gp)):
				clear_line = false
				break
		if clear_line:
			result.append(world_map.call("grid_to_world_elevated", step_to))
			return result

	var local_astar := AStarGrid2D.new()
	local_astar.region = Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)
	local_astar.cell_size = Vector2(1.0, 1.0)
	local_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	local_astar.update()

	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var gp := Vector2i(x, y)
			if gp == from_g or gp == step_to:
				continue
			if bool(world_map.call("is_point_blocked", gp)):
				local_astar.set_point_solid(gp, true)
			elif GameState.roads.has(gp):
				local_astar.set_point_weight_scale(gp, 0.60)

	var pts := local_astar.get_id_path(from_g, step_to)
	for i in range(1, pts.size()):
		result.append(world_map.call("grid_to_world_elevated", pts[i]))
	return result


static func find_adjacent_walkable(world_map: Node2D, target_g: Vector2i, from_g: Vector2i) -> Vector2i:
	if bool(world_map.call("is_in_bounds", target_g)) and not bool(world_map.call("is_point_blocked", target_g)):
		return target_g
	var best := target_g
	var best_dist := 999999
	for r in [1, 2]:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if dx == 0 and dy == 0:
					continue
				var c := Vector2i(target_g.x + dx, target_g.y + dy)
				if bool(world_map.call("is_in_bounds", c)) and not bool(world_map.call("is_point_blocked", c)):
					var d := absi(c.x - from_g.x) + absi(c.y - from_g.y)
					if d < best_dist:
						best_dist = d
						best = c
		if best != target_g:
			return best
	return best
