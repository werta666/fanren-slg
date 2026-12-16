extends Node2D
class_name RegionTownMap
## Full-scale 2.5D isometric town scene for explored Nine-Provinces regions (14-22 buildings, avenues, NPCs, teleport pillar).

signal exit_requested()

const RegionTownGeneratorScript := preload("res://scripts/world/region_town_generator.gd")
const UnitAnimatorScript := preload("res://scripts/world/unit_animator.gd")
const RegionTradeSystemScript := preload("res://scripts/systems/region_trade_system.gd")
const RegionAuctionSystemScript := preload("res://scripts/systems/region_auction_system.gd")

const TILE_W: float = 96.0
const TILE_H: float = 48.0
const NPC_SHEETS: Array[String] = [
	"merchant", "mortal_m", "mortal_f", "gentry", "wandering_cultivator", "militia"
]
const WARM_LIGHT_BUILDINGS: Array[String] = [
	"street_shops", "river_pavilion", "city_bell_tower", "town_inn"
]

var _region: Dictionary = {}
var _region_state: Dictionary = {}
var _town_data: Dictionary = {}

var _camera: Camera2D = null
var _ground_node: Node2D = null
var _ysort_node: Node2D = null
var _ui_layer: CanvasLayer = null
var _title_label: Label = null
var _status_label: Label = null

var _sprite_cache: Dictionary = {}
var _light_tex: Texture2D = null
var _npc_nodes: Array[Dictionary] = []
var _placed_buildings: Array[Dictionary] = []
var _pillar_fx: Node2D = null
var _pillar_light: PointLight2D = null
var _pillar_sprite: Sprite2D = null
var _building_popup: PanelContainer = null
var _btn_siege_town: Button = null
var _map_size: int = 46
var _dragging: bool = false
var _last_drag_pos: Vector2 = Vector2.ZERO
var _left_press_pos: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0


func _ready() -> void:
	_setup_nodes()
	if not _region.is_empty():
		_rebuild_town()


func load_town(region: Dictionary, region_state: Dictionary) -> void:
	_region = region.duplicate(true)
	_region_state = region_state.duplicate(true)
	if is_inside_tree():
		_rebuild_town()


func _setup_nodes() -> void:
	if _ground_node != null:
		return
	_ground_node = Node2D.new()
	_ground_node.name = "GroundLayer"
	add_child(_ground_node)

	_ysort_node = Node2D.new()
	_ysort_node.name = "YSortRoot"
	_ysort_node.y_sort_enabled = true
	add_child(_ysort_node)

	_camera = Camera2D.new()
	_camera.name = "TownCamera"
	_camera.zoom = Vector2(0.85, 0.85)
	_camera.enabled = true
	add_child(_camera)
	_camera.make_current()

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	if get_node_or_null("HD2DPostFX") == null and ResourceLoader.exists("res://scripts/world/hd2d_postfx.gd"):
		var postfx_script: GDScript = load("res://scripts/world/hd2d_postfx.gd") as GDScript
		if postfx_script:
			var postfx: Node = postfx_script.new()
			postfx.name = "HD2DPostFX"
			add_child(postfx)

	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(18, 18)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.12, 0.88)
	style.border_color = Color(0.78, 0.65, 0.35, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	top_bar.add_theme_stylebox_override("panel", style)
	_ui_layer.add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	top_bar.add_child(hbox)

	var btn_exit := Button.new()
	btn_exit.text = "⬅ 返回主山门"
	btn_exit.custom_minimum_size = Vector2(130, 34)
	btn_exit.pressed.connect(_on_exit_pressed)
	hbox.add_child(btn_exit)

	_title_label = Label.new()
	_title_label.text = "九州城镇"
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color(0.98, 0.9, 0.68))
	hbox.add_child(_title_label)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.add_theme_font_size_override("font_size", 14)
	_status_label.add_theme_color_override("font_color", Color(0.75, 0.9, 0.96))
	hbox.add_child(_status_label)

	var hint_lbl := Label.new()
	hint_lbl.text = "（右键/左键拖拽平移 · 滚轮缩放 · 点击建筑交互）"
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.72, 0.76, 0.82))
	hbox.add_child(hint_lbl)

	_btn_siege_town = Button.new()
	_btn_siege_town.name = "BtnTownSiegeLive"
	_btn_siege_town.text = "⚔ 兴兵攻伐此地"
	_btn_siege_town.custom_minimum_size = Vector2(138, 32)
	_btn_siege_town.pressed.connect(_on_siege_town_pressed)
	hbox.add_child(_btn_siege_town)


func _on_siege_town_pressed() -> void:
	var rid: String = str(_town_data.get("region_id", _region.get("id", "")))
	var gs: Node = get_node_or_null("/root/GameState")
	if gs and not rid.is_empty() and gs.has_method("enter_siege_world"):
		gs.call("enter_siege_world", "atlas_town", rid)


func _on_exit_pressed() -> void:
	exit_requested.emit()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs and gs.has_method("exit_region_town"):
		gs.call("exit_region_town")


func _grid_to_world(gx: float, gy: float) -> Vector2:
	return Vector2((gx - gy) * (TILE_W * 0.5), (gx + gy) * (TILE_H * 0.5))


func _get_sprite_tex(sprite_key: String) -> Texture2D:
	if _sprite_cache.has(sprite_key):
		return _sprite_cache[sprite_key]
	var path := "res://assets/sprites/%s.png" % sprite_key
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_sprite_cache[sprite_key] = tex
	return tex


func _get_radial_light_tex() -> Texture2D:
	if _light_tex != null:
		return _light_tex
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.width = 128
	gt.height = 128
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	_light_tex = gt
	return _light_tex


func _add_building_light(parent: Node2D, color: Color, energy: float, scale_val: float, y_offset: float = -24.0) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = _get_radial_light_tex()
	light.color = color
	light.energy = energy
	light.texture_scale = scale_val
	light.position = Vector2(0.0, y_offset)
	parent.add_child(light)
	return light


func _pick_npc_sheet(role: String, idx: int) -> String:
	if role.contains("商") or role.contains("贩") or role.contains("掌柜"):
		return "merchant"
	if role.contains("修") or role.contains("散") or role.contains("道"):
		return "wandering_cultivator"
	if role.contains("卫") or role.contains("兵") or role.contains("捕") or role.contains("巡"):
		return "militia"
	if role.contains("绅") or role.contains("员外") or role.contains("儒"):
		return "gentry"
	if role.contains("妇") or role.contains("女") or role.contains("姑"):
		return "mortal_f"
	return NPC_SHEETS[idx % NPC_SHEETS.size()]


func _rebuild_town() -> void:
	_town_data = RegionTownGeneratorScript.generate_town(_region, _region_state)
	for c in _ground_node.get_children():
		c.queue_free()
	for c in _ysort_node.get_children():
		c.queue_free()
	_npc_nodes.clear()
	_placed_buildings.clear()
	_pillar_fx = null
	_pillar_light = null
	_pillar_sprite = null
	_close_building_popup()

	var tiles: Array = _town_data.get("tiles", [])
	var map_sz: int = int(_town_data.get("map_size", 46))
	_map_size = map_sz
	var town_center_g: Vector2 = _town_data.get("center_g", Vector2(float(map_sz) * 0.5, float(map_sz) * 0.5))
	var buildings: Array = _town_data.get("buildings", [])
	var props: Array = _town_data.get("props", [])
	var npcs: Array = _town_data.get("npcs", [])
	var tp_active: bool = bool(_town_data.get("teleport_active", false))

	if _btn_siege_town:
		var gs_t: Node = get_node_or_null("/root/GameState")
		var rid_t: String = str(_town_data.get("region_id", ""))
		var is_conq: bool = gs_t != null and gs_t.conquered_targets is Dictionary and gs_t.conquered_targets.has("atlas_town:" + rid_t)
		_btn_siege_town.disabled = is_conq
		_btn_siege_town.text = "✓ 已归顺进贡" if is_conq else ("⚔ 实景伐宗" if str(_town_data.get("kind", "")) == "sect_market" else "⚔ 实景攻城")

	if _title_label:
		_title_label.text = "%s · 实景城坊" % str(_town_data.get("region_name", "城镇"))
	if _status_label:
		var tp_txt: String = "✦ 光阴古传阵：已点亮" if tp_active else "◇ 光阴古传阵：未激活"
		_status_label.text = "建筑 %d 座 · %s" % [buildings.size(), tp_txt]
		_status_label.add_theme_color_override("font_color", Color(0.42, 0.95, 1.0) if tp_active else Color(0.85, 0.78, 0.62))

	# Ground drawer node
	var ground_canvas := _TownGroundDrawer.new()
	ground_canvas.setup(tiles, map_sz, TILE_W, TILE_H)
	_ground_node.add_child(ground_canvas)

	# Place buildings
	for b in buildings:
		var gx: int = int(b.get("gx", 0))
		var gy: int = int(b.get("gy", 0))
		var sz: int = int(b.get("size", 1))
		var bid: String = str(b.get("id", ""))
		var skey: String = str(b.get("sprite", "bldg_" + bid))
		var bname: String = str(b.get("name", bid))
		var flip_h: bool = bool(b.get("flip_h", false))

		var center_g := Vector2(float(gx) + float(sz) * 0.5 - 0.5, float(gy) + float(sz) * 0.5 - 0.5)
		var wpos: Vector2 = _grid_to_world(center_g.x, center_g.y)

		var holder := Node2D.new()
		holder.position = wpos
		_ysort_node.add_child(holder)

		# Grounded shadow + stone plinth
		var shadow := Polygon2D.new()
		var sw: float = 42.0 * float(sz)
		var sh: float = 21.0 * float(sz)
		shadow.polygon = PackedVector2Array([
			Vector2(0, -sh * 0.65),
			Vector2(sw, 0),
			Vector2(0, sh * 0.85),
			Vector2(-sw, 0),
		])
		shadow.color = Color(0.05, 0.06, 0.08, 0.34)
		shadow.position = Vector2(10.0 * float(sz), 4.0)
		holder.add_child(shadow)

		if bid == "teleport_pillar":
			var ring := _TeleportAuraNode.new()
			ring.active = tp_active
			holder.add_child(ring)
			_pillar_fx = ring

		var tex: Texture2D = _get_sprite_tex(skey)
		if tex != null:
			var spr := Sprite2D.new()
			spr.texture = tex
			spr.flip_h = flip_h
			spr.centered = true
			spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.36)
			if bid == "teleport_pillar":
				_pillar_sprite = spr
				if not tp_active:
					spr.modulate = Color(0.75, 0.78, 0.82, 1.0)
			holder.add_child(spr)

		if bid in WARM_LIGHT_BUILDINGS:
			_add_building_light(holder, Color(1.0, 0.78, 0.46, 1.0), 0.72, 2.2 * float(sz), -22.0)
		elif bid == "teleport_pillar":
			_pillar_light = _add_building_light(holder, Color(0.32, 0.92, 1.0, 1.0), 0.95, 2.8, -28.0)
			_pillar_light.visible = tp_active

		_placed_buildings.append({
			"wpos": wpos,
			"radius": 48.0 * float(sz),
			"building": b,
			"holder": holder,
		})

		var lbl := Label.new()
		lbl.text = bname
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.position = Vector2(-56, 12)
		lbl.custom_minimum_size = Vector2(112, 20)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.98, 0.94, 0.82))
		lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.07, 0.92))
		lbl.add_theme_constant_override("outline_size", 3)
		holder.add_child(lbl)

	# Place decorative landscape props (pine, bamboo, rock)
	for pr in props:
		var pgx: int = int(pr.get("gx", 0))
		var pgy: int = int(pr.get("gy", 0))
		var pkind: String = str(pr.get("kind", "pine"))
		var pskey := "prop_pine" if pkind == "pine" else ("prop_bamboo" if pkind == "bamboo" else "prop_stone")
		var ptex: Texture2D = _get_sprite_tex(pskey)
		if ptex == null:
			continue
		var ph := Sprite2D.new()
		ph.texture = ptex
		ph.centered = true
		ph.position = _grid_to_world(float(pgx), float(pgy))
		ph.offset = Vector2(0.0, -float(ptex.get_height()) * 0.32)
		_ysort_node.add_child(ph)

	# Place NPCs
	for n in npcs:
		var ngx: float = float(n.get("gx", 17.0))
		var ngy: float = float(n.get("gy", 17.0))
		var role: String = str(n.get("role", "行人"))
		var idx: int = int(n.get("id", 0))
		var axis: String = str(n.get("axis", "y"))
		var dir: float = float(n.get("dir", 1.0))

		var npc_node := Node2D.new()
		npc_node.position = _grid_to_world(ngx, ngy)
		_ysort_node.add_child(npc_node)

		var anim := UnitAnimatorScript.new()
		var sheet_id: String = _pick_npc_sheet(role, idx)
		anim.scale = Vector2(0.78, 0.78)
		var init_dir := Vector2(-dir, dir) if axis == "y" else Vector2(dir, dir)
		if anim.load_sheet(sheet_id):
			anim.set_base("walk", init_dir)
		npc_node.add_child(anim)

		var lbl_y: float = -(anim.head_height() + 16.0) if anim.has_sheet() else -44.0
		var nlbl := Label.new()
		nlbl.text = role
		nlbl.position = Vector2(-32, lbl_y)
		nlbl.custom_minimum_size = Vector2(64, 16)
		nlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nlbl.add_theme_font_size_override("font_size", 10)
		nlbl.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98))
		nlbl.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.08, 0.88))
		nlbl.add_theme_constant_override("outline_size", 2)
		npc_node.add_child(nlbl)

		_npc_nodes.append({
			"node": npc_node,
			"anim": anim,
			"gx": ngx,
			"gy": ngy,
			"axis": axis,
			"dir": dir,
			"speed": float(n.get("speed", 0.9)),
		})

	if _camera:
		_camera.position = _grid_to_world(town_center_g.x, town_center_g.y)
		_camera.zoom = Vector2(0.75, 0.75)


func _process(delta: float) -> void:
	_pulse_time += delta
	if _pillar_fx and is_instance_valid(_pillar_fx):
		_pillar_fx.queue_redraw()
	var max_b: float = float(maxi(20, _map_size - 4))
	for entry in _npc_nodes:
		var node: Node2D = entry["node"]
		if not is_instance_valid(node):
			continue
		var gx: float = float(entry["gx"])
		var gy: float = float(entry["gy"])
		var dir: float = float(entry["dir"])
		var spd: float = float(entry["speed"])
		if str(entry["axis"]) == "y":
			gy += dir * spd * delta
			if gy > max_b:
				gy = max_b
				entry["dir"] = -1.0
			elif gy < 4.0:
				gy = 4.0
				entry["dir"] = 1.0
		else:
			gx += dir * spd * delta
			if gx > max_b:
				gx = max_b
				entry["dir"] = -1.0
			elif gx < 4.0:
				gx = 4.0
				entry["dir"] = 1.0
		var new_dir: float = float(entry["dir"])
		var anim: AnimatedSprite2D = entry.get("anim", null)
		if anim != null and is_instance_valid(anim) and anim.has_method("set_base"):
			var screen_dir := Vector2(-new_dir, new_dir) if str(entry["axis"]) == "y" else Vector2(new_dir, new_dir)
			anim.call("set_base", "walk", screen_dir)
		entry["gx"] = gx
		entry["gy"] = gy
		node.position = _grid_to_world(gx, gy)

	if _camera:
		var move := Vector2.ZERO
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			move.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			move.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			move.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			move.x += 1.0
		if move != Vector2.ZERO:
			_camera.position += move.normalized() * 620.0 * delta / _camera.zoom.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_last_drag_pos = mb.position
				_left_press_pos = mb.position
			else:
				_dragging = false
				if mb.position.distance_to(_left_press_pos) < 8.0:
					_handle_town_click(get_global_mouse_position())
		elif mb.button_index == MOUSE_BUTTON_RIGHT or mb.button_index == MOUSE_BUTTON_MIDDLE:
			_dragging = mb.pressed
			_last_drag_pos = mb.position
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _camera:
			var nz: float = clampf(_camera.zoom.x * 1.12, 0.42, 1.8)
			_camera.zoom = Vector2(nz, nz)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _camera:
			var nz: float = clampf(_camera.zoom.x / 1.12, 0.42, 1.8)
			_camera.zoom = Vector2(nz, nz)
	elif event is InputEventMouseMotion and _dragging and _camera:
		var mm := event as InputEventMouseMotion
		var diff: Vector2 = (mm.position - _last_drag_pos) / _camera.zoom.x
		_camera.position -= diff
		_last_drag_pos = mm.position
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _building_popup != null and is_instance_valid(_building_popup):
			_close_building_popup()
		else:
			_on_exit_pressed()


func _handle_town_click(world_pos: Vector2) -> void:
	var best_b: Dictionary = {}
	var best_dist: float = INF
	for entry in _placed_buildings:
		var wpos: Vector2 = entry.get("wpos", Vector2.ZERO)
		var rad: float = float(entry.get("radius", 48.0))
		var d: float = world_pos.distance_to(wpos)
		if d <= rad and d < best_dist:
			best_dist = d
			best_b = entry.get("building", {})
	if not best_b.is_empty():
		_open_building_popup(best_b)


func _fmt_cost(cost: Dictionary) -> String:
	if cost.is_empty():
		return "免费"
	var labels := {"silver": "银两", "spirit_stone": "灵石", "spirit_jade": "灵玉"}
	var parts: Array[String] = []
	for k in cost.keys():
		parts.append("%s%s" % [str(labels.get(str(k), str(k))), str(cost[k])])
	return " ".join(parts)


func _get_seeded_region_rogues(gs: Node, region_id: String) -> Array[Dictionary]:
	var world_seed: int = int(gs.get("world_seed")) if gs != null else 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("region_rogues_%s_%d" % [region_id, world_seed])
	var surnames := ["陆", "顾", "沈", "苏", "叶", "韩", "萧", "温", "白", "林"]
	var given := ["青", "墨", "尘", "澜", "渊", "霜", "羽", "玄", "川", "衡"]
	var n1 := "%s%s" % [surnames[rng.randi() % surnames.size()], given[rng.randi() % given.size()]]
	var n2 := "%s%s" % [surnames[rng.randi() % surnames.size()], given[rng.randi() % given.size()]]
	if n2 == n1:
		n2 += "子"
	return [
		{
			"name": n1,
			"label": "炼气后期散修 · %s" % n1,
			"realm": "lianqi",
			"cost": {"silver": 120, "spirit_stone": 15},
		},
		{
			"name": n2,
			"label": "筑基游方散修 · %s" % n2,
			"realm": "zhuji",
			"cost": {"silver": 240, "spirit_stone": 45},
		},
	]


func _close_building_popup() -> void:
	if _building_popup != null and is_instance_valid(_building_popup):
		_building_popup.queue_free()
	_building_popup = null


func _open_building_popup(b: Dictionary) -> void:
	_close_building_popup()
	if _ui_layer == null:
		return

	var bid: String = str(b.get("id", ""))
	var bname: String = str(b.get("name", bid))
	var region_id: String = str(_region.get("id", ""))
	var gs: Node = get_node_or_null("/root/GameState")

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 86)
	panel.custom_minimum_size = Vector2(360, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.08, 0.11, 0.94)
	style.border_color = Color(0.78, 0.65, 0.35, 0.92)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	_ui_layer.add_child(panel)
	_building_popup = panel

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = bname
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(0.98, 0.9, 0.68))
	header.add_child(title)
	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(28, 28)
	btn_close.pressed.connect(_close_building_popup)
	header.add_child(btn_close)

	var feedback := Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.add_theme_font_size_override("font_size", 12)
	feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78))
	feedback.visible = false

	if bid == "street_shops" or bid == "market" or bid == "river_pavilion":
		var market: Dictionary = RegionTradeSystemScript.get_region_market(gs, region_id)
		if market.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = "坊市暂未开市。"
			vbox.add_child(empty_lbl)
		else:
			var sub := Label.new()
			sub.text = "坊市快捷贸易（每次 10 份）"
			sub.add_theme_font_size_override("font_size", 12)
			sub.add_theme_color_override("font_color", Color(0.75, 0.82, 0.9))
			vbox.add_child(sub)

			var keys: Array = market.keys()
			keys.sort_custom(func(a, c) -> bool:
				var ma: Dictionary = market[a]
				var mc: Dictionary = market[c]
				var pa: int = 2 if bool(ma.get("is_specialty", false)) else (1 if bool(ma.get("is_demand", false)) else 0)
				var pc: int = 2 if bool(mc.get("is_specialty", false)) else (1 if bool(mc.get("is_demand", false)) else 0)
				return pa > pc
			)
			var shown: int = 0
			for gid in keys:
				if shown >= 6:
					break
				shown += 1
				var ginfo: Dictionary = market[gid]
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 6)
				vbox.add_child(row)

				var tag: String = " [特]" if bool(ginfo.get("is_specialty", false)) else (" [缺]" if bool(ginfo.get("is_demand", false)) else "")
				var glbl := Label.new()
				glbl.text = "%s%s  买%d / 卖%d" % [str(ginfo.get("name", gid)), tag, int(ginfo.get("buy_silver", 1)), int(ginfo.get("sell_silver", 1))]
				glbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				glbl.add_theme_font_size_override("font_size", 12)
				row.add_child(glbl)

				var btn_buy := Button.new()
				btn_buy.text = "买10"
				btn_buy.pressed.connect(func() -> void:
					if gs and gs.has_method("trade_with_region"):
						var res: Dictionary = gs.call("trade_with_region", region_id, str(gid), "buy", 10)
						feedback.text = str(res.get("message", "交易完成"))
						feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78) if bool(res.get("ok", false)) else Color(0.96, 0.55, 0.5))
						feedback.visible = true
				)
				row.add_child(btn_buy)

				var btn_sell := Button.new()
				btn_sell.text = "卖10"
				btn_sell.pressed.connect(func() -> void:
					if gs and gs.has_method("trade_with_region"):
						var res: Dictionary = gs.call("trade_with_region", region_id, str(gid), "sell", 10)
						feedback.text = str(res.get("message", "交易完成"))
						feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78) if bool(res.get("ok", false)) else Color(0.96, 0.55, 0.5))
						feedback.visible = true
				)
				row.add_child(btn_sell)

		var auc_sep := HSeparator.new()
		vbox.add_child(auc_sep)
		var auc_title := Label.new()
		auc_title.text = "季度拍卖会"
		auc_title.add_theme_font_size_override("font_size", 13)
		auc_title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.52))
		vbox.add_child(auc_title)

		var lots: Array[Dictionary] = RegionAuctionSystemScript.get_or_refresh_auction(gs, region_id)
		if lots.is_empty():
			var no_lot := Label.new()
			no_lot.text = "本季暂无拍卖拍品。"
			no_lot.add_theme_font_size_override("font_size", 12)
			vbox.add_child(no_lot)
		else:
			for lot in lots:
				var lot_id := str(lot.get("lot_id", lot.get("uid", "")))
				var sold := bool(lot.get("sold", false))
				var lrow := HBoxContainer.new()
				lrow.add_theme_constant_override("separation", 6)
				vbox.add_child(lrow)

				var llbl := Label.new()
				llbl.text = "%s (%s)" % [str(lot.get("name", lot_id)), _fmt_cost(lot.get("cost", {}))]
				llbl.tooltip_text = str(lot.get("desc", ""))
				llbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				llbl.add_theme_font_size_override("font_size", 12)
				lrow.add_child(llbl)

				var btn_bid := Button.new()
				btn_bid.text = "已拍出" if sold else "竞拍"
				btn_bid.disabled = sold
				btn_bid.pressed.connect(func() -> void:
					if gs and gs.has_method("bid_region_auction"):
						var res: Dictionary = gs.call("bid_region_auction", region_id, lot_id)
						var ok := bool(res.get("ok", false))
						feedback.text = str(res.get("message", "竞拍完成"))
						feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78) if ok else Color(0.96, 0.55, 0.5))
						feedback.visible = true
						if ok:
							btn_bid.disabled = true
							btn_bid.text = "已拍出"
				)
				lrow.add_child(btn_bid)
	elif bid == "town_inn" or bid == "city_cultivator_inn" or bid == "city_tavern":
		var inn_lbl := Label.new()
		inn_lbl.text = "客栈打听"
		inn_lbl.add_theme_font_size_override("font_size", 13)
		inn_lbl.add_theme_color_override("font_color", Color(0.98, 0.85, 0.52))
		vbox.add_child(inn_lbl)

		var btn_rumor := Button.new()
		btn_rumor.text = "打探修真界动向"
		btn_rumor.pressed.connect(func() -> void:
			if gs and gs.has_method("inquire_world_rumors"):
				var res: Dictionary = gs.call("inquire_world_rumors")
				var ok := bool(res.get("ok", false))
				feedback.text = str(res.get("message", "打探完成"))
				feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78) if ok else Color(0.96, 0.55, 0.5))
				feedback.visible = true
		)
		vbox.add_child(btn_rumor)

		var rec_sep := HSeparator.new()
		vbox.add_child(rec_sep)
		var rec_lbl := Label.new()
		rec_lbl.text = "招募游方散修"
		rec_lbl.add_theme_font_size_override("font_size", 13)
		rec_lbl.add_theme_color_override("font_color", Color(0.72, 0.92, 0.98))
		vbox.add_child(rec_lbl)

		for rogue in _get_seeded_region_rogues(gs, region_id):
			var r_name := str(rogue.get("name", "游方散修"))
			var r_realm := str(rogue.get("realm", "lianqi"))
			var r_label := str(rogue.get("label", r_name))
			var r_cost: Dictionary = rogue.get("cost", {"silver": 120, "spirit_stone": 15})
			var rrow := HBoxContainer.new()
			rrow.add_theme_constant_override("separation", 6)
			vbox.add_child(rrow)

			var rlbl := Label.new()
			rlbl.text = "%s (%s)" % [r_label, _fmt_cost(r_cost)]
			rlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rlbl.add_theme_font_size_override("font_size", 12)
			rrow.add_child(rlbl)

			var btn_rec_rogue := Button.new()
			btn_rec_rogue.text = "招募"
			btn_rec_rogue.pressed.connect(func() -> void:
				if gs and gs.has_method("recruit_region_rogue"):
					var res: Dictionary = gs.call("recruit_region_rogue", region_id, r_name, r_realm, r_cost)
					var ok := bool(res.get("ok", false))
					feedback.text = str(res.get("message", "招募完成"))
					feedback.add_theme_color_override("font_color", Color(0.62, 0.94, 0.78) if ok else Color(0.96, 0.55, 0.5))
					feedback.visible = true
					if ok:
						btn_rec_rogue.disabled = true
						btn_rec_rogue.text = "已招募"
			)
			rrow.add_child(btn_rec_rogue)
	elif bid == "teleport_pillar":
		var tp_active: bool = bool(_town_data.get("teleport_active", false))
		var st_lbl := Label.new()
		st_lbl.text = "状态：✦ 光阴古传阵已点亮，可直通往返。" if tp_active else "状态：◇ 古传阵尚未激活。"
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", Color(0.42, 0.95, 1.0) if tp_active else Color(0.86, 0.78, 0.62))
		vbox.add_child(st_lbl)
		if not tp_active:
			var btn_act := Button.new()
			btn_act.text = "激活光阴古传阵"
			btn_act.pressed.connect(func() -> void:
				if gs and gs.has_method("activate_region_teleport"):
					var res: Dictionary = gs.call("activate_region_teleport", region_id)
					if bool(res.get("ok", false)):
						_region_state["teleport_active"] = true
						_town_data["teleport_active"] = true
						if _pillar_fx and is_instance_valid(_pillar_fx):
							_pillar_fx.active = true
							_pillar_fx.queue_redraw()
						if _pillar_light and is_instance_valid(_pillar_light):
							_pillar_light.visible = true
						if _pillar_sprite and is_instance_valid(_pillar_sprite):
							_pillar_sprite.modulate = Color.WHITE
						if _status_label:
							var bcount: int = (_town_data.get("buildings", []) as Array).size()
							_status_label.text = "建筑 %d 座 · ✦ 光阴古传阵：已点亮" % bcount
							_status_label.add_theme_color_override("font_color", Color(0.42, 0.95, 1.0))
						_open_building_popup(b)
					else:
						feedback.text = str(res.get("message", "激活失败"))
						feedback.add_theme_color_override("font_color", Color(0.96, 0.55, 0.5))
						feedback.visible = true
			)
			vbox.add_child(btn_act)
	elif bid == "sect_embassy":
		var travels_v: Variant = gs.get("active_travels") if gs else []
		var travels: Array = travels_v if travels_v is Array else []
		var local_travels: Array = []
		for t in travels:
			if t is Dictionary and str(t.get("region_id", "")) == region_id:
				local_travels.append(t)
		if local_travels.is_empty():
			var none_lbl := Label.new()
			none_lbl.text = "当前暂无驻留或往返此城的宗门队伍。"
			none_lbl.add_theme_font_size_override("font_size", 12)
			vbox.add_child(none_lbl)
		else:
			for t in local_travels:
				var trow := HBoxContainer.new()
				trow.add_theme_constant_override("separation", 8)
				vbox.add_child(trow)
				var names_arr: Array = t.get("member_names", [])
				var tlbl := Label.new()
				tlbl.text = "%s（%s · 剩 %d 日）" % ["、".join(names_arr), str(t.get("status", "")), int(t.get("days_left", 0))]
				tlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tlbl.add_theme_font_size_override("font_size", 12)
				trow.add_child(tlbl)
				var uid: int = int(t.get("uid", 0))
				var btn_rec := Button.new()
				btn_rec.text = "召回"
				btn_rec.pressed.connect(func() -> void:
					if gs and gs.has_method("recall_world_travel"):
						var res: Dictionary = gs.call("recall_world_travel", uid)
						if bool(res.get("ok", false)):
							_open_building_popup(b)
						else:
							feedback.text = str(res.get("message", "召回失败"))
							feedback.add_theme_color_override("font_color", Color(0.96, 0.55, 0.5))
							feedback.visible = true
				)
				trow.add_child(btn_rec)
	else:
		var info_lbl := Label.new()
		info_lbl.text = "%s · 城坊设施（%s）" % [bname, str(_town_data.get("region_name", "城镇"))]
		info_lbl.add_theme_font_size_override("font_size", 12)
		info_lbl.add_theme_color_override("font_color", Color(0.8, 0.84, 0.9))
		vbox.add_child(info_lbl)

	vbox.add_child(feedback)


class _TownGroundDrawer extends Node2D:
	const TILE_DIR := "res://assets/tiles/"
	const GRASS_TILES: Array[String] = ["tile_grass.png", "tile_grass_1.png", "tile_grass_2.png", "tile_grass_3.png"]
	const WATER_TILES: Array[String] = ["tile_water.png", "tile_water_1.png"]

	var _tiles: Array = []
	var _size: int = 36
	var _tw: float = 96.0
	var _th: float = 48.0
	var _tex_cache: Dictionary = {}

	func setup(tiles: Array, sz: int, tw: float, th: float) -> void:
		_tiles = tiles
		_size = sz
		_tw = tw
		_th = th
		queue_redraw()

	func _get_tile_tex(filename: String) -> Texture2D:
		if _tex_cache.has(filename):
			return _tex_cache[filename]
		var path := TILE_DIR + filename
		var tex: Texture2D = null
		if ResourceLoader.exists(path):
			tex = load(path) as Texture2D
		elif FileAccess.file_exists(path):
			var img := Image.load_from_file(ProjectSettings.globalize_path(path))
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
		_tex_cache[filename] = tex
		return tex

	func _draw() -> void:
		var hw: float = _tw * 0.5
		var hh: float = _th * 0.5
		for gx in range(_size):
			for gy in range(_size):
				var t: int = int(_tiles[gx][gy])
				var cx: float = float(gx - gy) * hw
				var cy: float = float(gx + gy) * hh
				var fname: String = GRASS_TILES[(gx * 7 + gy * 13) % GRASS_TILES.size()]
				if t == 1:
					fname = "tile_road_stone.png"
				elif t == 2:
					fname = "tile_road_brick.png"
				elif t == 3:
					fname = "tile_road_spirit.png"
				elif t == 4:
					fname = WATER_TILES[(gx + gy) % WATER_TILES.size()]
				elif t == 5:
					fname = "tile_road_stone.png"
				elif t == 6:
					fname = "tile_rock.png" if ((gx + gy) % 2 == 0) else "tile_peak.png"
				elif t == 7:
					fname = "tile_road_stone.png"
				elif t == 8:
					fname = "tile_vein.png" if ((gx + gy) % 3 == 0) else "tile_road_spirit.png"

				var tex: Texture2D = _get_tile_tex(fname)
				if tex != null:
					var mod := Color.WHITE
					if t == 5:
						mod = Color(1.08, 1.02, 0.90)
					elif t == 7:
						mod = Color(0.86, 0.76, 0.62)
					draw_texture_rect(tex, Rect2(cx - hw, cy - hh, _tw, _th), false, mod)
				else:
					var pts := PackedVector2Array([
						Vector2(cx, cy - hh),
						Vector2(cx + hw, cy),
						Vector2(cx, cy + hh),
						Vector2(cx - hw, cy),
					])
					var col := Color(0.28, 0.42, 0.25) if ((gx + gy) % 2 == 0) else Color(0.26, 0.40, 0.24)
					if t == 1:
						col = Color(0.55, 0.53, 0.49)
					elif t == 2:
						col = Color(0.49, 0.44, 0.39)
					elif t == 3:
						col = Color(0.64, 0.60, 0.52)
					elif t == 4:
						col = Color(0.18, 0.44, 0.58)
					draw_colored_polygon(pts, col)


class _TeleportAuraNode extends Node2D:
	var active: bool = false

	func _draw() -> void:
		if active:
			var t: float = float(Time.get_ticks_msec()) * 0.004
			var pulse: float = 0.5 + 0.5 * sin(t)
			draw_arc(Vector2.ZERO, 44.0 + pulse * 6.0, 0.0, TAU, 36, Color(0.32, 0.92, 1.0, 0.68), 3.0)
			draw_arc(Vector2.ZERO, 28.0, 0.0, TAU, 24, Color(0.62, 0.98, 1.0, 0.85), 2.0)
		else:
			draw_arc(Vector2.ZERO, 34.0, 0.0, TAU, 24, Color(0.45, 0.48, 0.52, 0.45), 2.0)
