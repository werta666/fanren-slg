extends Control
class_name MinimapCanvas

## 96x96 / 72x72 可交互小地图绘制与近域/全域点击跳转控制器

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const TERRAIN_COLORS := {
	"grass": Color("#4a7c59"),
	"fertile": Color("#9e7b52"),
	"forest": Color("#2d5a43"),
	"rock": Color("#5c6873"),
	"vein": Color("#3b8a8c"),
	"water": Color("#3a7ca5"),
	"blood": Color("#7a3235"),
	"ghost": Color("#4e3e6e"),
	"peak": Color("#6d828c"),
	"path": Color("#8b7355"),
}

var _world_map: Node = null
var _terrain_tex: ImageTexture = null
var _terrain_img: Image = null
var _cached_size: int = 0
var _cached_tiles_version: int = -1
var _terrain_dirty: bool = true
var _dragging: bool = false
var _last_data: Dictionary = {}
var _refresh_accum: float = 0.0
var _refresh_pending := false


func set_world_map(world_map: Node) -> void:
	_world_map = world_map
	_terrain_dirty = true
	refresh_now()


func mark_dirty() -> void:
	_terrain_dirty = true
	refresh_now()


func request_refresh() -> void:
	# 多个单位或建筑可能同帧变更，绘制前只采集一次小地图数据。
	_refresh_pending = true


func refresh_now() -> void:
	if _world_map == null or not _world_map.has_method("get_minimap_data"):
		return
	_refresh_pending = false
	_refresh_accum = 0.0
	_last_data = _world_map.call("get_minimap_data")
	var map_size := int(_last_data.get("size", 96))
	var tiles_ver := int(_last_data.get("tiles_version", -1))
	if _terrain_dirty or _cached_size != map_size or _terrain_tex == null or tiles_ver != _cached_tiles_version:
		_rebuild_terrain_texture(map_size, _last_data.get("tiles", []))
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_refresh_accum += delta
	if _refresh_pending or _refresh_accum >= 0.5:
		refresh_now()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if mb.pressed:
				_jump_to_pos(mb.position)
				accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		_jump_to_pos(mm.position)
		accept_event()


func _jump_to_pos(local_pos: Vector2) -> void:
	if _world_map == null or size.x <= 1.0 or size.y <= 1.0:
		return
	var norm := Vector2(
		clampf(local_pos.x / size.x, 0.0, 1.0),
		clampf(local_pos.y / size.y, 0.0, 1.0)
	)
	if _world_map.has_method("focus_world_from_minimap"):
		_world_map.call("focus_world_from_minimap", norm)
		refresh_now()


func _rebuild_terrain_texture(map_size: int, tiles: Variant) -> void:
	if map_size <= 0:
		return
	_cached_size = map_size
	if _terrain_img == null or _terrain_img.get_width() != map_size or _terrain_img.get_height() != map_size:
		_terrain_img = Image.create(map_size, map_size, false, Image.FORMAT_RGBA8)
	_terrain_img.fill(TERRAIN_COLORS["grass"])

	if tiles is Array and not tiles.is_empty():
		var arr: Array = tiles
		if arr[0] is Array:
			for y in range(mini(map_size, arr.size())):
				var row: Array = arr[y]
				for x in range(mini(map_size, row.size())):
					_terrain_img.set_pixel(x, y, _resolve_tile_color(row[x]))
		else:
			for idx in range(mini(map_size * map_size, arr.size())):
				_terrain_img.set_pixel(idx % map_size, idx / map_size, _resolve_tile_color(arr[idx]))
	elif tiles is PackedColorArray:
		var pca: PackedColorArray = tiles
		for idx in range(mini(map_size * map_size, pca.size())):
			_terrain_img.set_pixel(idx % map_size, idx / map_size, pca[idx])
	elif tiles is PackedStringArray:
		var psa: PackedStringArray = tiles
		for idx in range(mini(map_size * map_size, psa.size())):
			_terrain_img.set_pixel(idx % map_size, idx / map_size, _resolve_tile_color(psa[idx]))

	if _terrain_tex != null and _terrain_tex.get_width() == map_size and _terrain_tex.get_height() == map_size:
		_terrain_tex.update(_terrain_img)
	else:
		_terrain_tex = ImageTexture.create_from_image(_terrain_img)
	_cached_tiles_version = int(_last_data.get("tiles_version", _cached_tiles_version))
	_terrain_dirty = false


func _resolve_tile_color(cell: Variant) -> Color:
	if cell is Color:
		return cell
	if cell is String:
		return TERRAIN_COLORS.get(cell, TERRAIN_COLORS["grass"])
	if cell is Dictionary:
		var t: String = cell.get("terrain", cell.get("type", "grass"))
		return TERRAIN_COLORS.get(t, TERRAIN_COLORS["grass"])
	return TERRAIN_COLORS["grass"]


func _item_to_px(item: Variant, map_size: float) -> Vector2:
	if item is Dictionary:
		if item.has("norm_pos"):
			return _to_vec2(item.norm_pos) * size
		var gp := _to_vec2(item.get("grid_pos", Vector2.ZERO))
		var denom := maxf(1.0, float(_last_data.get("world_size", map_size)))
		if gp.x <= map_size and gp.y <= map_size and not _last_data.has("world_size"):
			denom = map_size
		return Vector2((gp.x / denom) * size.x, (gp.y / denom) * size.y)
	var v := _to_vec2(item)
	return Vector2((v.x / map_size) * size.x, (v.y / map_size) * size.y)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), XianxiaTheme.MAP_BG, true)
	if _terrain_tex:
		draw_texture_rect(_terrain_tex, Rect2(Vector2.ZERO, size), false)

	var map_size := maxf(1.0, float(_last_data.get("size", 96)))

	# Natural resource nodes
	for rn in _last_data.get("resource_nodes", []):
		var px := _item_to_px(rn, map_size)
		var rtype: String = rn.get("res_type", rn.get("type", "wood")) if rn is Dictionary else "wood"
		var col := Color("#4f9d5a")
		if rtype == "stone":
			col = Color("#8f949e")
		elif rtype == "coal":
			col = Color("#242a34")
		elif rtype == "iron":
			col = Color("#8ab4d8")
		elif rtype == "spirit_stone":
			col = Color("#3ea88e")
		elif rtype == "spirit_jade":
			col = Color("#48f2ba")
		elif rtype == "herb":
			col = Color("#6ec05f")
		draw_rect(Rect2(px, Vector2(2.5, 2.5)), col, true)

	# Wild sites & caves
	for s in _last_data.get("sites", []):
		var px := _item_to_px(s, map_size)
		draw_circle(px, 3.0, XianxiaTheme.MAP_CINNABAR)

	# Buildings
	for b in _last_data.get("buildings", []):
		var px := _item_to_px(b, map_size)
		draw_rect(Rect2(px - Vector2(1.5, 1.5), Vector2(4.0, 4.0)), XianxiaTheme.MAP_GOLD, true)

	# Units
	for u in _last_data.get("units", []):
		var px := _item_to_px(u, map_size)
		var sel := bool(u.get("selected", false)) if u is Dictionary else false
		draw_circle(px, 2.5 if sel else 1.8, XianxiaTheme.MAP_JADE if sel else XianxiaTheme.MAP_AZURE)

	# Camera viewport rectangle
	var cam_rect: Rect2 = _last_data.get("camera_norm_rect", Rect2())
	if cam_rect.size.x > 0.001 and cam_rect.size.y > 0.001:
		var px_rect := Rect2(
			Vector2(clampf(cam_rect.position.x, 0.0, 1.0) * size.x, clampf(cam_rect.position.y, 0.0, 1.0) * size.y),
			Vector2(clampf(cam_rect.size.x, 0.02, 1.0) * size.x, clampf(cam_rect.size.y, 0.02, 1.0) * size.y)
		)
		draw_rect(px_rect, Color(1.0, 1.0, 1.0, 0.9), false, 1.5)

	draw_rect(Rect2(Vector2.ZERO, size), XianxiaTheme.MAP_BORDER, false, 1.0)


static func _to_vec2(v: Variant) -> Vector2:
	if v is Vector2i:
		return Vector2(v.x, v.y)
	if v is Vector2:
		return v
	return Vector2.ZERO
