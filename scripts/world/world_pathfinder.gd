extends RefCounted
class_name WorldPathfinder
## Local windowed A* pathfinding and walkable neighbor lookup for WorldMap.


const CHUNK_SIZE := preload("res://scripts/world/world_generator.gd").CHUNK_SIZE
const MAX_PATH_CHUNKS := 256

# Each world owns one scratch grid. Cache sparse obstacle lists, never finished
# paths. Clip the local 49x49 search window to the unlocked meadow.
var _grid := AStarGrid2D.new()
var _blocked_by_chunk: Dictionary = {}
var _roads_by_chunk: Dictionary = {}
var _roads_dirty := true
var _last_origin := Vector2i.ZERO


func invalidate_cell(g: Vector2i) -> void:
	invalidate_chunk(g / CHUNK_SIZE)


func invalidate_chunk(cc: Vector2i) -> void:
	_blocked_by_chunk.erase(cc)


func invalidate_roads() -> void:
	_roads_dirty = true


func _prepare_grid(world_map: Node2D, bounds: Rect2i) -> void:
	if _grid.region.size != bounds.size:
		_grid.region = Rect2i(Vector2i.ZERO, bounds.size)
		_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_grid.update()
	else:
		_grid.fill_solid_region(_grid.region, false)
		_grid.fill_weight_scale_region(_grid.region, 1.0)

	if _roads_dirty:
		_roads_by_chunk.clear()
		for g: Vector2i in GameState.roads:
			var cc := g / CHUNK_SIZE
			if not _roads_by_chunk.has(cc):
				_roads_by_chunk[cc] = []
			_roads_by_chunk[cc].append(g)
		_roads_dirty = false

	var first := bounds.position / CHUNK_SIZE
	var last := (bounds.end - Vector2i.ONE) / CHUNK_SIZE
	for cy in range(first.y, last.y + 1):
		for cx in range(first.x, last.x + 1):
			var cc := Vector2i(cx, cy)
			if not _blocked_by_chunk.has(cc):
				if _blocked_by_chunk.size() >= MAX_PATH_CHUNKS:
					_blocked_by_chunk.erase(_blocked_by_chunk.keys()[0])
				_blocked_by_chunk[cc] = world_map.call("get_path_blockers", cc)
			for g: Vector2i in _blocked_by_chunk[cc]:
				if bounds.has_point(g):
					_grid.set_point_solid(g - bounds.position, true)
			if _roads_by_chunk.has(cc):
				for g: Vector2i in _roads_by_chunk[cc]:
					if bounds.has_point(g):
						_grid.set_point_weight_scale(g - bounds.position, 0.60)


func find_world_path(world_map: Node2D, from_g: Vector2i, to_g: Vector2i, force_grid := false) -> Array[Vector2]:
	var result: Array[Vector2] = []
	if not world_map.call("is_in_bounds", from_g) or not world_map.call("is_in_bounds", to_g):
		return result
	if from_g == to_g:
		result.append(world_map.call("grid_to_world_elevated", to_g))
		return result

	var area: Rect2i = world_map.generator.bounds
	var min_x := maxi(area.position.x, from_g.x - 24)
	var max_x := mini(area.end.x - 1, from_g.x + 24)
	var min_y := maxi(area.position.y, from_g.y - 24)
	var max_y := mini(area.end.y - 1, from_g.y + 24)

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
	if not force_grid and d_max > 0 and d_max <= 20:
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

	var origin := Vector2i(min_x, min_y)
	_last_origin = origin
	_prepare_grid(world_map, Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1))
	# Endpoints can be inside a structure, and never receive a road discount.
	for endpoint in [from_g - origin, step_to - origin]:
		_grid.set_point_solid(endpoint, false)
		_grid.set_point_weight_scale(endpoint, 1.0)
	var pts := _grid.get_id_path(from_g - origin, step_to - origin)
	for i in range(1, pts.size()):
		result.append(world_map.call("grid_to_world_elevated", pts[i] + origin))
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
