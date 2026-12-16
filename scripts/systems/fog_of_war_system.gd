extends RefCounted
class_name FogOfWarSystem
## Chunked 2-state exploration bitmask + live vision cache (Civilization-6 style).
## States:
##   0 = STATE_UNEXPLORED (thick ink-cloud fog, blocked for building/roads)
##   1 = STATE_EXPLORED   (previously seen terrain memory, tinted shroud)
##   2 = STATE_VISIBLE    (currently inside player unit/building vision)

const CHUNK_SIZE := 16
const STATE_UNEXPLORED := 0
const STATE_EXPLORED := 1
const STATE_VISIBLE := 2

const INITIAL_VALLEY_RADIUS := 12
const BUILDING_RADIUS := 9
const WATCH_BUILDING_RADIUS := 14
const VILLAGER_RADIUS := 7
const MILITIA_RADIUS := 10
const CULTIVATOR_RADIUS := 10
const ENVOY_RADIUS := 11

var map_size: int = 1024
var explored_count: int = 0
var version: int = 0
var all_revealed: bool = false

var _explored_chunks: Dictionary = {} # Vector2i -> PackedByteArray (256 bytes, 0/1)
var _visible_cells: Dictionary = {} # Vector2i -> true


func reset(p_map_size: int) -> void:
	map_size = clampi(p_map_size, 64, 4096)
	explored_count = 0
	all_revealed = false
	_explored_chunks.clear()
	_visible_cells.clear()
	version += 1


func reveal_all() -> void:
	all_revealed = true
	explored_count = map_size * map_size
	version += 1


func is_explored(g: Vector2i) -> bool:
	if g.x < 0 or g.y < 0 or g.x >= map_size or g.y >= map_size:
		return false
	if all_revealed:
		return true
	var cc := Vector2i(g.x >> 4, g.y >> 4)
	var chunk: Variant = _explored_chunks.get(cc, null)
	if chunk == null:
		return false
	var idx := (g.y & 15) * CHUNK_SIZE + (g.x & 15)
	return (chunk as PackedByteArray)[idx] != 0


func is_visible(g: Vector2i) -> bool:
	if all_revealed and g.x >= 0 and g.y >= 0 and g.x < map_size and g.y < map_size:
		return true
	return _visible_cells.has(g)


func get_state(g: Vector2i) -> int:
	if all_revealed and g.x >= 0 and g.y >= 0 and g.x < map_size and g.y < map_size:
		return STATE_VISIBLE
	if _visible_cells.has(g):
		return STATE_VISIBLE
	if is_explored(g):
		return STATE_EXPLORED
	return STATE_UNEXPLORED


func _mark_explored(g: Vector2i) -> bool:
	var cc := Vector2i(g.x >> 4, g.y >> 4)
	var chunk: PackedByteArray
	if _explored_chunks.has(cc):
		chunk = _explored_chunks[cc]
	else:
		chunk = PackedByteArray()
		chunk.resize(CHUNK_SIZE * CHUNK_SIZE)
		chunk.fill(0)
		_explored_chunks[cc] = chunk
	var idx := (g.y & 15) * CHUNK_SIZE + (g.x & 15)
	if chunk[idx] == 0:
		chunk[idx] = 1
		explored_count += 1
		return true
	return false


func reveal_circle(center: Vector2i, radius: int, mark_visible: bool = true) -> Array[Vector2i]:
	var newly: Array[Vector2i] = []
	if radius < 0 or map_size <= 0:
		return newly
	var r2 := radius * radius
	var min_x := maxi(0, center.x - radius)
	var max_x := mini(map_size - 1, center.x + radius)
	var min_y := maxi(0, center.y - radius)
	var max_y := mini(map_size - 1, center.y + radius)
	var changed := false
	for gy in range(min_y, max_y + 1):
		var dy := gy - center.y
		var dy2 := dy * dy
		for gx in range(min_x, max_x + 1):
			var dx := gx - center.x
			if dx * dx + dy2 > r2:
				continue
			var gp := Vector2i(gx, gy)
			if _mark_explored(gp):
				newly.append(gp)
				changed = true
			if mark_visible and not _visible_cells.has(gp):
				_visible_cells[gp] = true
				changed = true
	if changed:
		version += 1
	return newly


func rebuild_visible(sources: Array[Dictionary]) -> Array[Vector2i]:
	var prev_vis_count := _visible_cells.size()
	var prev_first := _visible_cells.keys() if prev_vis_count > 0 else []
	_visible_cells.clear()
	var newly: Array[Vector2i] = []
	for src in sources:
		var center := Vector2i(src.get("grid_pos", Vector2i.ZERO))
		var radius := int(src.get("radius", VILLAGER_RADIUS))
		if radius < 0:
			continue
		var r2 := radius * radius
		var min_x := maxi(0, center.x - radius)
		var max_x := mini(map_size - 1, center.x + radius)
		var min_y := maxi(0, center.y - radius)
		var max_y := mini(map_size - 1, center.y + radius)
		for gy in range(min_y, max_y + 1):
			var dy := gy - center.y
			var dy2 := dy * dy
			for gx in range(min_x, max_x + 1):
				var dx := gx - center.x
				if dx * dx + dy2 > r2:
					continue
				var gp := Vector2i(gx, gy)
				if _mark_explored(gp):
					newly.append(gp)
				_visible_cells[gp] = true

	var vis_changed := not newly.is_empty() or _visible_cells.size() != prev_vis_count
	if not vis_changed:
		for g in prev_first:
			if not _visible_cells.has(g):
				vis_changed = true
				break
	if vis_changed:
		version += 1
	return newly


func fill_window_image(img: Image, origin: Vector2i, win_size: int) -> void:
	if img == null or win_size <= 0:
		return
	var bytes := PackedByteArray()
	bytes.resize(win_size * win_size)
	if all_revealed:
		for ly in range(win_size):
			var gy := origin.y + ly
			if gy < 0 or gy >= map_size:
				continue
			var row_off := ly * win_size
			for lx in range(win_size):
				var gx := origin.x + lx
				if gx >= 0 and gx < map_size:
					bytes[row_off + lx] = 255
		img.set_data(win_size, win_size, false, Image.FORMAT_L8, bytes)
		return
	for ly in range(win_size):
		var gy := origin.y + ly
		var row_off := ly * win_size
		if gy < 0 or gy >= map_size:
			continue
		for lx in range(win_size):
			var gx := origin.x + lx
			if gx < 0 or gx >= map_size:
				continue
			var gp := Vector2i(gx, gy)
			if _visible_cells.has(gp):
				bytes[row_off + lx] = 255
			else:
				var cc := Vector2i(gx >> 4, gy >> 4)
				var ch: Variant = _explored_chunks.get(cc, null)
				if ch != null and (ch as PackedByteArray)[(gy & 15) * CHUNK_SIZE + (gx & 15)] != 0:
					bytes[row_off + lx] = 128
				else:
					bytes[row_off + lx] = 0
	img.set_data(win_size, win_size, false, Image.FORMAT_L8, bytes)


func to_save_dict() -> Dictionary:
	var chunks_out: Dictionary = {}
	for cc in _explored_chunks.keys():
		var c: Vector2i = cc
		var pba: PackedByteArray = _explored_chunks[cc]
		chunks_out["%d,%d" % [c.x, c.y]] = pba
	return {
		"map_size": map_size,
		"explored_count": explored_count,
		"all_revealed": all_revealed,
		"chunks": chunks_out,
	}


func from_save_dict(data: Dictionary, p_map_size: int) -> bool:
	reset(clampi(int(data.get("map_size", p_map_size)), 64, 4096))
	all_revealed = bool(data.get("all_revealed", false))
	var chunks_in: Variant = data.get("chunks", null)
	if not (chunks_in is Dictionary) or (chunks_in as Dictionary).is_empty():
		if all_revealed:
			explored_count = map_size * map_size
			version += 1
			return true
		return false
	var recalc_count := 0
	for k in (chunks_in as Dictionary).keys():
		var parts := String(k).split(",")
		if parts.size() != 2:
			continue
		var cc := Vector2i(int(parts[0]), int(parts[1]))
		var raw: Variant = (chunks_in as Dictionary)[k]
		if raw is PackedByteArray and (raw as PackedByteArray).size() == CHUNK_SIZE * CHUNK_SIZE:
			var pba: PackedByteArray = (raw as PackedByteArray).duplicate()
			_explored_chunks[cc] = pba
			for b in pba:
				if b != 0:
					recalc_count += 1
	explored_count = recalc_count
	version += 1
	return explored_count > 0
