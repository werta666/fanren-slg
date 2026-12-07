extends Node2D
class_name CaveWorldMap
## Independent 2:1 isometric Cave World map (40x40) with procedural layout, treasure nodes, BeastActor monsters, and team control.

signal node_collected(node_data: Dictionary)
signal monster_defeated(monster_data: Dictionary)
signal ancient_cave_cleared(result: Dictionary)
signal entry_blocked(reason: String)
signal exit_requested()

const CaveWorldsData := preload("res://scripts/data/cave_worlds_data.gd")
const CaveWorldSystem := preload("res://scripts/systems/cave_world_system.gd")

const TILE_W: float = 96.0
const TILE_H: float = 48.0

@onready var _ground_layer: Node2D = $GroundLayer
@onready var _ysort_root: Node2D = $YSortRoot
@onready var _effects_layer: Node2D = $EffectsLayer
@onready var _camera: Camera2D = $WorldCamera
@onready var _panel_cave: PanelContainer = $UILayer/PanelCaveWorld

var _outpost: Dictionary = {}
var _layout: Dictionary = {}
var _grid: Array = []
var _map_size: int = 40
var _floor_textures: Array[Texture2D] = []
var _wall_texture: Texture2D = null

var _team_units: Array[Dictionary] = []
var _node_entries: Array[Dictionary] = []
var _monster_entries: Array[Dictionary] = []
var _camp_visuals: Node2D = null

const MONSTER_CN: Dictionary = {
	"cave_bat": "血翼石蝠",
	"cave_spider": "幽穴妖蛛",
	"beast_wolf": "噬灵妖狼",
	"ice_wraith": "玄冰阴魂",
	"water_serpent": "深潭蛟蛇",
	"lava_salamander": "地火蝾螈",
	"sword_spirit": "残碑剑灵",
	"blood_fiend": "血煞妖魔",
	"ghost_wisp": "冥火鬼魅",
	"stone_golem": "古阵石傀",
	"thunder_hawk": "紫霄雷鹰",
	"beast_king": "镇窟妖王",
}

const LOOT_ICONS: Dictionary = {
	"herb": "res://assets/icons/loot/spirit_fruit.png",
	"crystal": "res://assets/icons/loot/spirit_crystal.png",
	"stele": "res://assets/icons/loot/flying_sword.png",
	"altar": "res://assets/icons/loot/jade_pendant.png",
	"chest": "res://assets/icons/loot/ancient_key.png",
}

var _target_grid: Vector2i = Vector2i(20, 20)
var _pending_node_uid: int = -1
var _pending_monster_uid: int = -1
var _attack_cd: float = 0.0
var _dragging_cam: bool = false
var _backdrop_layer: CanvasLayer = null
var _backdrop_rect: TextureRect = null


func _ready() -> void:
	if _panel_cave:
		if _panel_cave.has_signal("exit_requested"):
			_panel_cave.connect("exit_requested", Callable(self, "_on_panel_exit"))
		if _panel_cave.has_signal("upgrade_completed"):
			_panel_cave.connect("upgrade_completed", Callable(self, "_on_upgrade_completed"))
	if not _outpost.is_empty():
		load_outpost(_outpost)


func _on_panel_exit() -> void:
	exit_requested.emit()
	if GameState.has_method("exit_cave_world"):
		GameState.call("exit_cave_world")


func _on_upgrade_completed(_b_id: String) -> void:
	var cid: int = int(_outpost.get("cave_uid", -1))
	if cid >= 0 and GameState.cave_outposts.has(cid):
		_outpost = GameState.cave_outposts[cid]
	_rebuild_camp_visuals()


func grid_to_world(g: Vector2i) -> Vector2:
	return Vector2(float(g.x - g.y) * (TILE_W * 0.5), float(g.x + g.y) * (TILE_H * 0.5))


func world_to_grid(wpos: Vector2) -> Vector2i:
	var hw: float = TILE_W * 0.5
	var hh: float = TILE_H * 0.5
	var gx: float = (wpos.x / hw + wpos.y / hh) * 0.5
	var gy: float = (wpos.y / hh - wpos.x / hw) * 0.5
	return Vector2i(int(round(gx)), int(round(gy)))


func is_grid_walkable(g: Vector2i) -> bool:
	if g.x < 0 or g.y < 0 or g.x >= _map_size or g.y >= _map_size:
		return false
	var cell: int = int(_grid[g.x][g.y])
	return cell == 0 or cell == 3


func load_outpost(outpost: Dictionary) -> void:
	_outpost = outpost
	_layout = CaveWorldSystem.generate_layout(outpost)
	_grid = _layout.get("grid", [])
	_map_size = int(_layout.get("map_size", 40))
	_outpost["total_monsters"] = (_layout.get("monsters", []) as Array).size()

	_load_biome_textures(String(outpost.get("biome_id", "moss_grotto")))
	_setup_backdrop(String(outpost.get("biome_id", "moss_grotto")), int(outpost.get("cave_uid", 0)))
	_clear_children(_ground_layer)
	_clear_children(_ysort_root)
	_clear_children(_effects_layer)
	_team_units.clear()
	_node_entries.clear()
	_monster_entries.clear()

	_build_ground_tiles()
	_rebuild_camp_visuals()

	var gate := CaveWorldSystem.check_ancient_cave_entry(GameState, _outpost, _outpost.get("team_uids", []))
	if not bool(gate.get("ok", true)):
		var reason := String(gate.get("reason", "未满足远古秘境入内条件"))
		if GameState != null and GameState.has_signal("log_message"):
			GameState.log_message.emit(reason, "warn")
		entry_blocked.emit(reason)
		if _panel_cave and _panel_cave.has_method("bind_outpost"):
			_panel_cave.call("bind_outpost", _outpost)
		return

	_spawn_treasure_nodes()
	_spawn_monsters()
	_spawn_team_units()

	var camp_pos: Vector2i = _layout.get("camp_pos", Vector2i(20, 20))
	_target_grid = camp_pos
	if _camera:
		_camera.position = grid_to_world(camp_pos)
		_camera.zoom = Vector2(1.0, 1.0)
		_camera.make_current()

	if _panel_cave and _panel_cave.has_method("bind_outpost"):
		_panel_cave.call("bind_outpost", _outpost)


func _clear_children(node: Node) -> void:
	if node == null:
		return
	for ch in node.get_children():
		ch.queue_free()


func _load_biome_textures(biome_id: String) -> void:
	_floor_textures.clear()
	_wall_texture = null
	for i in range(3):
		var path: String = "res://assets/cave/%s/tile_floor_%d.png" % [biome_id, i]
		if ResourceLoader.exists(path):
			var tex: Resource = load(path)
			if tex is Texture2D:
				_floor_textures.append(tex as Texture2D)
	var wall_path: String = "res://assets/cave/%s/tile_wall.png" % biome_id
	if ResourceLoader.exists(wall_path):
		var wtex: Resource = load(wall_path)
		if wtex is Texture2D:
			_wall_texture = wtex as Texture2D


func _pick_backdrop_path(biome_id: String, cave_uid: int) -> String:
	var dark_path := "res://assets/cave/cave_bg_dark_cavern.png"
	var para_path := "res://assets/cave/cave_bg_paradise.png"
	var ruin_path := "res://assets/cave/cave_bg_ruins.png"
	var lava_path := "res://assets/cave/cave_bg_lava.png"
	var ice_path := "res://assets/cave/cave_bg_ice.png"
	if biome_id == "ice_jade":
		return ice_path
	if biome_id == "lava_flame":
		return lava_path
	if biome_id in ["herb_valley", "spirit_spring", "ancient_immortal_garden", "jade_grotto", "spirit_grove"]:
		return para_path
	if biome_id in ["sword_tomb", "ancient_sword_ruins", "ancient_alchemy_ruins", "ancient_array_ruins", "ruined_temple"]:
		return ruin_path
	if biome_id in ["blood_abyss", "thunder_peak", "ghost_tomb", "demon_pit"]:
		return dark_path
	var pool: Array[String] = [dark_path, para_path, ruin_path, lava_path, ice_path]
	return pool[absi(cave_uid + biome_id.hash()) % pool.size()]


func _setup_backdrop(biome_id: String, cave_uid: int) -> void:
	if _backdrop_layer == null:
		_backdrop_layer = CanvasLayer.new()
		_backdrop_layer.layer = -10
		add_child(_backdrop_layer)
		_backdrop_rect = TextureRect.new()
		_backdrop_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_backdrop_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_backdrop_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_backdrop_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_backdrop_layer.add_child(_backdrop_rect)
	var bpath := _pick_backdrop_path(biome_id, cave_uid)
	if ResourceLoader.exists(bpath):
		_backdrop_rect.texture = load(bpath) as Texture2D
		_backdrop_rect.modulate = Color(0.72, 0.76, 0.82, 1.0)
	var old_pfx := get_node_or_null("CavePostFX")
	if old_pfx:
		old_pfx.queue_free()


func _build_ground_tiles() -> void:
	var biome_cfg: Dictionary = _layout.get("biome_cfg", {})
	var tiles_cfg: Dictionary = biome_cfg.get("tiles", {})
	var floor_col: Color = tiles_cfg.get("floor_color", Color(0.14, 0.20, 0.22, 1.0))
	var wall_col: Color = tiles_cfg.get("wall_color", Color(0.08, 0.10, 0.14, 1.0))
	var accent_col: Color = tiles_cfg.get("accent_color", Color(0.32, 0.68, 0.72, 1.0))

	for x in range(_map_size):
		for y in range(_map_size):
			var cell: int = int(_grid[x][y])
			var wpos: Vector2 = grid_to_world(Vector2i(x, y))
			if cell == 1:
				var near_walkable: bool = false
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = x + d.x
					var ny: int = y + d.y
					if nx >= 0 and ny >= 0 and nx < _map_size and ny < _map_size and int(_grid[nx][ny]) != 1:
						near_walkable = true
						break
				if near_walkable and (x * 7 + y * 13) % 4 == 0:
					var h_off: float = 32.0 + float((x * 11 + y * 5) % 20)
					var w_half: float = 16.0 + float((x + y) % 8)
					var spire := Polygon2D.new()
					spire.polygon = PackedVector2Array([
						Vector2(-w_half, 4.0),
						Vector2(-w_half * 0.55, -h_off * 0.68),
						Vector2(0.0, -h_off),
						Vector2(w_half * 0.50, -h_off * 0.62),
						Vector2(w_half, 4.0),
						Vector2(0.0, 12.0),
					])
					spire.color = wall_col.darkened(0.12)
					spire.position = wpos
					_ysort_root.add_child(spire)
			else:
				# Solid grounded stone/jade chamber platform with cliff rim on exposed edges
				var poly: Polygon2D = Polygon2D.new()
				poly.polygon = PackedVector2Array([
					Vector2(0, -24), Vector2(48, 0), Vector2(0, 24), Vector2(-48, 0),
				])
				var base_c: Color = floor_col
				if cell == 2:
					base_c = accent_col.darkened(0.28)
				elif cell == 3:
					base_c = floor_col.lightened(0.16)
				else:
					base_c = floor_col if ((x + y) % 2 == 0) else floor_col.darkened(0.07)
				base_c.a = 0.94
				poly.color = base_c
				poly.position = wpos
				_ground_layer.add_child(poly)

				var exposed_se: bool = (x + 1 >= _map_size or int(_grid[x + 1][y]) == 1)
				var exposed_sw: bool = (y + 1 >= _map_size or int(_grid[x][y + 1]) == 1)
				if exposed_se:
					var skirt_r := Polygon2D.new()
					skirt_r.polygon = PackedVector2Array([
						Vector2(48, 0), Vector2(48, 12), Vector2(0, 36), Vector2(0, 24)
					])
					skirt_r.color = wall_col.darkened(0.22)
					skirt_r.position = wpos
					_ground_layer.add_child(skirt_r)
				if exposed_sw:
					var skirt_l := Polygon2D.new()
					skirt_l.polygon = PackedVector2Array([
						Vector2(-48, 0), Vector2(0, 24), Vector2(0, 36), Vector2(-48, 12)
					])
					skirt_l.color = wall_col.darkened(0.35)
					skirt_l.position = wpos
					_ground_layer.add_child(skirt_l)

				var rim := Line2D.new()
				rim.points = PackedVector2Array([
					Vector2(0, -24), Vector2(48, 0), Vector2(0, 24), Vector2(-48, 0), Vector2(0, -24)
				])
				rim.width = 1.0
				rim.default_color = Color(accent_col.r, accent_col.g, accent_col.b, 0.22)
				rim.position = wpos
				_ground_layer.add_child(rim)


func _rebuild_camp_visuals() -> void:
	if _camp_visuals != null and is_instance_valid(_camp_visuals):
		_camp_visuals.queue_free()
	_camp_visuals = Node2D.new()
	var camp_pos: Vector2i = _layout.get("camp_pos", Vector2i(20, 20))
	_camp_visuals.position = grid_to_world(camp_pos)

	var camp_tex_path := "res://assets/sprites/bldg_cave_dao_pavilion.png"
	if ResourceLoader.exists(camp_tex_path):
		var camp_sp := Sprite2D.new()
		camp_sp.texture = load(camp_tex_path) as Texture2D
		camp_sp.offset = Vector2(0, -42)
		camp_sp.scale = Vector2(0.88, 0.88)
		_camp_visuals.add_child(camp_sp)

	var bldgs: Dictionary = _outpost.get("buildings", {})
	var camp_lbl: Label = Label.new()
	camp_lbl.text = "洞府营地 (阵Lv.%d 采Lv.%d 守Lv.%d)" % [
		int(bldgs.get("spirit_array", 0)),
		int(bldgs.get("gather_post", 0)),
		int(bldgs.get("guard_tower", 0)),
	]
	camp_lbl.position = Vector2(-84, 14)
	camp_lbl.add_theme_font_size_override("font_size", 11)
	camp_lbl.add_theme_color_override("font_color", Color(0.95, 0.90, 0.55, 1.0))
	camp_lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
	camp_lbl.add_theme_constant_override("outline_size", 3)
	_camp_visuals.add_child(camp_lbl)

	var ring := Line2D.new()
	var pts: PackedVector2Array = []
	for i in range(25):
		var ang: float = float(i) * TAU / 24.0
		pts.append(Vector2(cos(ang) * 44.0, sin(ang) * 22.0))
	ring.points = pts
	ring.width = 2.0
	ring.default_color = Color(0.45, 0.90, 0.85, 0.72)
	_camp_visuals.add_child(ring)
	_ysort_root.add_child(_camp_visuals)


func _spawn_treasure_nodes() -> void:
	var nodes: Array = _layout.get("nodes", [])
	for raw_n in nodes:
		var n: Dictionary = raw_n
		if bool(n.get("collected", false)):
			continue
		var gpos: Vector2i = n.get("grid_pos", Vector2i(20, 20))
		var holder: Node2D = Node2D.new()
		holder.position = grid_to_world(gpos)

		var kind: String = String(n.get("kind", "chest"))
		var col: Color = Color(0.95, 0.80, 0.25, 1.0)
		if kind == "herb":
			col = Color(0.35, 0.88, 0.45, 1.0)
		elif kind == "crystal":
			col = Color(0.45, 0.82, 0.98, 1.0)
		elif kind == "altar" or kind == "stele":
			col = Color(0.85, 0.55, 0.95, 1.0)

		var icon_path: String = str(LOOT_ICONS.get(kind, "res://assets/icons/loot/ancient_key.png"))
		if ResourceLoader.exists(icon_path):
			var icon_sp := Sprite2D.new()
			icon_sp.texture = load(icon_path) as Texture2D
			icon_sp.scale = Vector2(0.65, 0.65)
			icon_sp.position = Vector2(0, -10)
			holder.add_child(icon_sp)
		else:
			var marker: Polygon2D = Polygon2D.new()
			marker.polygon = PackedVector2Array([Vector2(0, -18), Vector2(14, -4), Vector2(0, 8), Vector2(-14, -4)])
			marker.color = col
			holder.add_child(marker)

		var lbl: Label = Label.new()
		lbl.text = String(n.get("name", "宝物"))
		lbl.position = Vector2(-42, -40)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", col)
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.9))
		lbl.add_theme_constant_override("outline_size", 2)
		holder.add_child(lbl)

		_ysort_root.add_child(holder)
		var entry: Dictionary = n.duplicate(true)
		entry["node2d"] = holder
		_node_entries.append(entry)


func _spawn_monsters() -> void:
	var monsters: Array = _layout.get("monsters", [])
	var has_beast_actor: bool = ResourceLoader.exists("res://scripts/world/beast_actor.gd")
	var beast_script: Script = load("res://scripts/world/beast_actor.gd") if has_beast_actor else null

	for raw_m in monsters:
		var m: Dictionary = (raw_m as Dictionary).duplicate(true)
		var mid: String = str(m.get("id", m.get("name", "")))
		if MONSTER_CN.has(mid):
			m["name"] = MONSTER_CN[mid]
		if bool(m.get("defeated", false)):
			continue
		var gpos: Vector2i = m.get("grid_pos", Vector2i(20, 20))
		var wpos: Vector2 = grid_to_world(gpos)
		var actor_node: Node2D = null

		if beast_script != null and beast_script.can_instantiate():
			var inst: Object = beast_script.new()
			if inst is Node2D:
				actor_node = inst as Node2D
				actor_node.position = wpos
				_ysort_root.add_child(actor_node)
				if actor_node.has_method("setup"):
					actor_node.call("setup", self, m)
				if actor_node.has_signal("died"):
					var m_uid: int = int(m.get("uid", -1))
					actor_node.connect("died", func(_uid: int) -> void:
						_on_monster_killed(m_uid)
					)

		if actor_node == null:
			actor_node = Node2D.new()
			actor_node.position = wpos
			var body: Polygon2D = Polygon2D.new()
			body.polygon = PackedVector2Array([Vector2(0, -28), Vector2(18, -8), Vector2(0, 8), Vector2(-18, -8)])
			body.color = Color(0.85, 0.24, 0.24, 1.0)
			actor_node.add_child(body)

			var lbl: Label = Label.new()
			lbl.text = "%s (HP %.0f)" % [String(m.get("name", "妖兽")), float(m.get("hp", 100.0))]
			lbl.position = Vector2(-42, -46)
			lbl.add_theme_font_size_override("font_size", 10)
			lbl.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 1.0))
			actor_node.add_child(lbl)
			_ysort_root.add_child(actor_node)

		var entry: Dictionary = m.duplicate(true)
		entry["node2d"] = actor_node
		_monster_entries.append(entry)


func _spawn_team_units() -> void:
	var camp_pos: Vector2i = _layout.get("camp_pos", Vector2i(20, 20))
	var team_uids: Array = _outpost.get("team_uids", [])
	if team_uids.is_empty():
		team_uids = [-1]

	for idx in range(team_uids.size()):
		var uid: int = int(team_uids[idx])
		var res: Dictionary = GameState.get_resident(uid) if uid >= 0 and GameState.has_method("get_resident") else {}
		var uname: String = String(res.get("name", "探险弟子"))
		var p_eval: Dictionary = res.get("evaluation", {}) if res.get("evaluation") is Dictionary else {}
		var upow: float = float(p_eval.get("power", 65.0))

		var u_node: Node2D = Node2D.new()
		var offset_g: Vector2i = Vector2i(idx % 2, idx / 2)
		u_node.position = grid_to_world(camp_pos + offset_g)

		var realm_str: String = str(res.get("realm", "yinqi"))
		var sheet_id: String = "cult_qi"
		if realm_str in ["zhuji"]:
			sheet_id = "cult_foundation"
		elif realm_str in ["jindan"]:
			sheet_id = "cult_core"
		elif realm_str in ["yuanying", "huashen", "lianxu", "heti", "dacheng", "dujie", "dixian", "tianxian", "jinxian", "taiyi", "daluo", "xianwang"]:
			sheet_id = "cult_nascent"
		elif realm_str == "mortal":
			sheet_id = "mortal_f" if str(res.get("gender", "M")) == "F" else "mortal_m"

		var shadow := Polygon2D.new()
		shadow.polygon = PackedVector2Array([
			Vector2(0, -6), Vector2(14, 0), Vector2(0, 6), Vector2(-14, 0)
		])
		shadow.color = Color(0.03, 0.04, 0.06, 0.48)
		u_node.add_child(shadow)

		var anim_ref: Node = null
		if ResourceLoader.exists("res://scripts/world/unit_animator.gd"):
			var anim_script := load("res://scripts/world/unit_animator.gd") as GDScript
			if anim_script:
				var anim: Node = anim_script.new() as Node
				u_node.add_child(anim)
				var loaded_ok: bool = false
				if anim.has_method("load_sheet"):
					loaded_ok = bool(anim.call("load_sheet", sheet_id))
				if loaded_ok and anim.has_method("set_base"):
					anim.call("set_base", "idle", Vector2(1, 1))
					anim_ref = anim
		if anim_ref == null:
			var body: Polygon2D = Polygon2D.new()
			body.polygon = PackedVector2Array([Vector2(0, -30), Vector2(14, -8), Vector2(0, 6), Vector2(-14, -8)])
			body.color = Color(0.28, 0.85, 0.72, 1.0)
			u_node.add_child(body)

		var lbl: Label = Label.new()
		lbl.text = uname
		lbl.position = Vector2(-28, -60)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.88, 0.98, 0.92, 1.0))
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.92))
		lbl.add_theme_constant_override("outline_size", 2)
		u_node.add_child(lbl)

		_ysort_root.add_child(u_node)
		_team_units.append({
			"uid": uid,
			"name": uname,
			"power": upow,
			"node2d": u_node,
			"anim": anim_ref,
		})


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging_cam = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP and _camera:
			_camera.zoom = (_camera.zoom * 1.1).clamp(Vector2(0.5, 0.5), Vector2(2.0, 2.0))
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and _camera:
			_camera.zoom = (_camera.zoom * 0.9).clamp(Vector2(0.5, 0.5), Vector2(2.0, 2.0))
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_handle_left_click(get_global_mouse_position())
	elif event is InputEventMouseMotion and _dragging_cam and _camera:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_camera.position -= mm.relative / _camera.zoom


func _handle_left_click(wpos: Vector2) -> void:
	_pending_node_uid = -1
	_pending_monster_uid = -1

	for m_entry in _monster_entries:
		if bool(m_entry.get("defeated", false)):
			continue
		var m_node: Node2D = m_entry.get("node2d", null)
		if m_node != null and is_instance_valid(m_node) and m_node.position.distance_to(wpos) <= 44.0:
			_pending_monster_uid = int(m_entry.get("uid", -1))
			_target_grid = m_entry.get("grid_pos", _target_grid)
			return

	for n_entry in _node_entries:
		if bool(n_entry.get("collected", false)):
			continue
		var n_node: Node2D = n_entry.get("node2d", null)
		if n_node != null and is_instance_valid(n_node) and n_node.position.distance_to(wpos) <= 40.0:
			_pending_node_uid = int(n_entry.get("uid", -1))
			_target_grid = n_entry.get("grid_pos", _target_grid)
			return

	var g: Vector2i = world_to_grid(wpos)
	if is_grid_walkable(g):
		_target_grid = g


func _process(delta: float) -> void:
	if _camera:
		var cam_dir: Vector2 = Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			cam_dir.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			cam_dir.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			cam_dir.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			cam_dir.x += 1.0
		if cam_dir != Vector2.ZERO:
			_camera.position += cam_dir.normalized() * 420.0 * delta

	if _attack_cd > 0.0:
		_attack_cd = maxf(0.0, _attack_cd - delta)

	var dest_wpos: Vector2 = grid_to_world(_target_grid)
	var lead_pos: Vector2 = dest_wpos
	for idx in range(_team_units.size()):
		var u: Dictionary = _team_units[idx]
		var u_node: Node2D = u.get("node2d", null)
		if u_node == null or not is_instance_valid(u_node):
			continue
		var slot_offset: Vector2 = Vector2(float(idx % 2) * 18.0 - 9.0, float(idx / 2) * 12.0)
		var target_p: Vector2 = dest_wpos + slot_offset
		var dist: float = u_node.position.distance_to(target_p)
		var anim_ref: Node = u.get("anim", null)
		if dist > 4.0:
			var dir_v: Vector2 = target_p - u_node.position
			u_node.position = u_node.position.move_toward(target_p, 165.0 * delta)
			if anim_ref != null and is_instance_valid(anim_ref) and anim_ref.has_method("set_base"):
				anim_ref.call("set_base", "walk", dir_v)
		else:
			if anim_ref != null and is_instance_valid(anim_ref) and anim_ref.has_method("set_base"):
				anim_ref.call("set_base", "idle")
		if idx == 0:
			lead_pos = u_node.position

	_process_interactions(lead_pos)


func _process_interactions(lead_pos: Vector2) -> void:
	if _pending_node_uid >= 0:
		for i in range(_node_entries.size()):
			var n_entry: Dictionary = _node_entries[i]
			if int(n_entry.get("uid", -1)) == _pending_node_uid and not bool(n_entry.get("collected", false)):
				var n_node: Node2D = n_entry.get("node2d", null)
				if n_node != null and is_instance_valid(n_node) and lead_pos.distance_to(n_node.position) <= 58.0:
					n_entry["collected"] = true
					_node_entries[i] = n_entry
					CaveWorldSystem.collect_node(GameState, _outpost, _pending_node_uid, n_entry.get("rewards", {}))
					n_node.queue_free()
					_pending_node_uid = -1
					node_collected.emit(n_entry)
					if _panel_cave and _panel_cave.has_method("bind_outpost"):
						_panel_cave.call("bind_outpost", _outpost)
				break

	if _pending_monster_uid >= 0 and _attack_cd <= 0.0:
		for i in range(_monster_entries.size()):
			var m_entry: Dictionary = _monster_entries[i]
			if int(m_entry.get("uid", -1)) == _pending_monster_uid and not bool(m_entry.get("defeated", false)):
				var m_node: Node2D = m_entry.get("node2d", null)
				if m_node != null and is_instance_valid(m_node) and lead_pos.distance_to(m_node.position) <= 72.0:
					_attack_cd = 0.55
					var team_dmg: float = 0.0
					for u in _team_units:
						team_dmg += maxf(20.0, float(u.get("power", 65.0)) * 0.45)
					if m_node.has_method("take_damage"):
						m_node.call("take_damage", team_dmg, self)
					else:
						var hp: float = float(m_entry.get("hp", 100.0)) - team_dmg
						m_entry["hp"] = hp
						_monster_entries[i] = m_entry
						if hp <= 0.0:
							_on_monster_killed(_pending_monster_uid)
				break


func _on_monster_killed(monster_uid: int) -> void:
	for i in range(_monster_entries.size()):
		var m_entry: Dictionary = _monster_entries[i]
		if int(m_entry.get("uid", -1)) == monster_uid and not bool(m_entry.get("defeated", false)):
			m_entry["defeated"] = true
			_monster_entries[i] = m_entry
			var m_node: Node2D = m_entry.get("node2d", null)
			if m_node != null and is_instance_valid(m_node):
				m_node.queue_free()
			CaveWorldSystem.record_monster_defeated(GameState, _outpost, monster_uid, {"spirit_stone": 18, "beast_blood": 1})
			var ancient_res := CaveWorldSystem.try_award_ancient_clear(GameState, _outpost)
			if bool(ancient_res.get("ok", false)):
				ancient_cave_cleared.emit(ancient_res)
				if _panel_cave and _panel_cave.has_method("bind_outpost"):
					_panel_cave.call("bind_outpost", _outpost)
			if _pending_monster_uid == monster_uid:
				_pending_monster_uid = -1
			monster_defeated.emit(m_entry)
			break
