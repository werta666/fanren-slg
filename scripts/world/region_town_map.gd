extends Node2D
class_name RegionTownMap
## Full-scale zero-grid orthogonal 3/4 hand-painted living town scene.
## Features seamless meadow & bluestone avenues, canals & arch bridges, irrigated farm plots,
## picket-fenced yards, diegetic wooden building plaques, 35° cast shadows, drifting peach petals,
## foreground blurred parallax eaves, controllable player envoy, and full trade/auction/inn/teleport popups.

signal exit_requested()

const RegionTownGeneratorScript := preload("res://scripts/world/region_town_generator.gd")
const UnitAnimatorScript := preload("res://scripts/world/unit_animator.gd")
const RegionTradeSystemScript := preload("res://scripts/systems/region_trade_system.gd")
const RegionAuctionSystemScript := preload("res://scripts/systems/region_auction_system.gd")
const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const PAINTED_DIR := "res://assets/town_painted/"
const NPC_SHEETS: Array[String] = [
	"merchant", "mortal_m", "mortal_f", "gentry", "wandering_cultivator", "militia"
]
const WARM_LIGHT_BIDS: Array[String] = [
	"street_shops", "market", "river_pavilion", "town_inn", "city_cultivator_inn",
	"sect_embassy", "alchemy_pavilion", "smithy"
]

var _region: Dictionary = {}
var _region_state: Dictionary = {}
var _town_data: Dictionary = {}
var _world_size: Vector2 = Vector2(4600.0, 3400.0)
var _center_pos: Vector2 = Vector2(2300.0, 1700.0)

var _camera: Camera2D = null
var _ground_node: Node2D = null
var _ysort_node: Node2D = null
var _fg_parallax_node: Node2D = null
var _petals_node: _PetalParticlesNode = null
var _ui_layer: CanvasLayer = null
var _fade_curtain: ColorRect = null
var _title_label: Label = null
var _status_label: Label = null
var _hover_label: Label = null
var _btn_follow_cam: Button = null
var _btn_siege_town: Button = null

var _sprite_cache: Dictionary = {}
var _light_tex: Texture2D = null
var _npc_nodes: Array[Dictionary] = []
var _placed_buildings: Array[Dictionary] = []
var _fg_entries: Array[Dictionary] = []
var _pillar_fx: _TeleportAuraNode = null
var _pillar_light: Sprite2D = null
var _pillar_sprite: Sprite2D = null
var _building_popup: PanelContainer = null

var _envoy_node: Node2D = null
var _envoy_anim: UnitAnimatorScript = null
var _envoy_pos: Vector2 = Vector2.ZERO
var _envoy_target: Vector2 = Vector2.ZERO
var _follow_envoy: bool = false

var _dragging: bool = false
var _last_drag_pos: Vector2 = Vector2.ZERO
var _left_press_pos: Vector2 = Vector2.ZERO
var _pulse_time: float = 0.0
var _fx_accum: float = 0.0
var _hovered_bidx: int = -1
var _hud_root: Control = null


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

	_fg_parallax_node = Node2D.new()
	_fg_parallax_node.name = "ForegroundParallaxLayer"
	_fg_parallax_node.z_index = 80
	add_child(_fg_parallax_node)

	_petals_node = _PetalParticlesNode.new()
	_petals_node.name = "PetalDriftLayer"
	_petals_node.z_index = 90
	add_child(_petals_node)

	_camera = Camera2D.new()
	_camera.name = "TownCamera"
	_camera.zoom = Vector2(0.82, 0.82)
	_camera.enabled = true
	add_child(_camera)
	_camera.make_current()

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	_hud_root = Control.new()
	_hud_root.name = "HUDRoot"
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.theme = XianxiaTheme.create_theme()
	_ui_layer.add_child(_hud_root)

	# Top-Left Guofeng Return Pill
	var left_bar := PanelContainer.new()
	left_bar.position = Vector2(16, 10)
	XianxiaTheme.apply_panel_variant(left_bar, "topbar")
	_hud_root.add_child(left_bar)

	var btn_exit := Button.new()
	btn_exit.text = "⬅ 返回大地图"
	btn_exit.custom_minimum_size = Vector2(124, 30)
	btn_exit.add_theme_font_size_override("font_size", 12)
	XianxiaTheme.apply_compact_button_variant(btn_exit, "slate")
	btn_exit.pressed.connect(_on_exit_pressed)
	left_bar.add_child(btn_exit)

	# Top-Center Imperial Location Medallion
	var center_bar := PanelContainer.new()
	center_bar.anchor_left = 0.5
	center_bar.anchor_right = 0.5
	center_bar.offset_top = 8
	center_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	XianxiaTheme.apply_panel_variant(center_bar, "topbar")
	_hud_root.add_child(center_bar)

	var c_vbox := VBoxContainer.new()
	c_vbox.add_theme_constant_override("separation", 1)
	center_bar.add_child(c_vbox)

	_title_label = Label.new()
	_title_label.text = "❖ 九州城坊 ❖"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 15)
	_title_label.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
	c_vbox.add_child(_title_label)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", XianxiaTheme.JADE)
	c_vbox.add_child(_status_label)

	# Top-Right Guofeng Action Pill
	var right_bar := PanelContainer.new()
	right_bar.anchor_left = 1.0
	right_bar.anchor_right = 1.0
	right_bar.offset_top = 10
	right_bar.offset_right = -16
	right_bar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	XianxiaTheme.apply_panel_variant(right_bar, "topbar")
	_hud_root.add_child(right_bar)

	var r_hbox := HBoxContainer.new()
	r_hbox.add_theme_constant_override("separation", 8)
	right_bar.add_child(r_hbox)

	_btn_follow_cam = Button.new()
	_btn_follow_cam.text = "自由纵览"
	_btn_follow_cam.custom_minimum_size = Vector2(92, 30)
	_btn_follow_cam.add_theme_font_size_override("font_size", 12)
	XianxiaTheme.apply_compact_button_variant(_btn_follow_cam, "jade")
	_btn_follow_cam.pressed.connect(_toggle_follow_cam)
	r_hbox.add_child(_btn_follow_cam)

	_btn_siege_town = Button.new()
	_btn_siege_town.name = "BtnTownSiegeLive"
	_btn_siege_town.text = "⚔ 实景攻城"
	_btn_siege_town.custom_minimum_size = Vector2(108, 30)
	_btn_siege_town.add_theme_font_size_override("font_size", 12)
	XianxiaTheme.apply_compact_button_variant(_btn_siege_town, "cinnabar")
	_btn_siege_town.pressed.connect(_on_siege_town_pressed)
	r_hbox.add_child(_btn_siege_town)

	# Bottom-Center Slender Floating Hint Ribbon
	var hint_bar := PanelContainer.new()
	hint_bar.anchor_left = 0.5
	hint_bar.anchor_right = 0.5
	hint_bar.anchor_top = 1.0
	hint_bar.anchor_bottom = 1.0
	hint_bar.offset_top = -36
	hint_bar.offset_bottom = -10
	hint_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hst := StyleBoxFlat.new()
	hst.bg_color = Color(0.11, 0.09, 0.07, 0.80)
	hst.border_color = Color(0.78, 0.65, 0.34, 0.85)
	hst.set_border_width_all(1)
	hst.set_corner_radius_all(6)
	hst.content_margin_left = 14
	hst.content_margin_right = 14
	hst.content_margin_top = 3
	hst.content_margin_bottom = 3
	hint_bar.add_theme_stylebox_override("panel", hst)
	_hud_root.add_child(hint_bar)

	_hover_label = Label.new()
	_hover_label.text = "点击街面领队逛街 · 拖拽平移 · 点击堂口交互"
	_hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hover_label.add_theme_font_size_override("font_size", 11)
	_hover_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))
	hint_bar.add_child(_hover_label)

	# Smooth ink-wash transition curtain on enter
	_fade_curtain = ColorRect.new()
	_fade_curtain.color = Color(0.06, 0.07, 0.08, 0.85)
	_fade_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(_fade_curtain)


func _toggle_follow_cam() -> void:
	_follow_envoy = not _follow_envoy
	if _btn_follow_cam:
		_btn_follow_cam.text = "跟随领队" if _follow_envoy else "自由纵览"
		XianxiaTheme.apply_compact_button_variant(_btn_follow_cam, "gold" if _follow_envoy else "jade")


func _on_siege_town_pressed() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method("enter_siege_world"):
		return
	var kind: String = str(_town_data.get("kind", "town"))
	var n_uid: int = int(_town_data.get("neighbor_uid", -1))
	if kind == "neighbor_village" and n_uid >= 0:
		gs.call("enter_siege_world", "neighbor_city", str(n_uid))
	else:
		var rid: String = str(_town_data.get("region_id", _region.get("id", "")))
		if not rid.is_empty():
			gs.call("enter_siege_world", "atlas_town", rid)


func _on_exit_pressed() -> void:
	exit_requested.emit()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs and gs.has_method("exit_region_town"):
		gs.call("exit_region_town")


func _get_painted_tex(key: String) -> Texture2D:
	var cache_k := "painted:" + key
	if _sprite_cache.has(cache_k):
		return _sprite_cache[cache_k]
	var path := PAINTED_DIR + key + ".png"
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	_sprite_cache[cache_k] = tex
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


func _add_building_light(parent: Node2D, color: Color, energy: float, scale_val: float, y_offset: float = -36.0) -> Sprite2D:
	# Additive radial lantern glow sprite (single quad, zero multi-pass PointLight2D slowdown!)
	var glow := Sprite2D.new()
	glow.texture = _get_radial_light_tex()
	glow.modulate = Color(color.r, color.g, color.b, clampf(energy * 0.42, 0.14, 0.52))
	glow.scale = Vector2(scale_val * 0.85, scale_val * 0.65)
	glow.position = Vector2(0.0, y_offset)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	parent.add_child(glow)
	return glow


func _pick_npc_sheet(role: String, idx: int) -> String:
	if role.contains("商") or role.contains("贩") or role.contains("掌柜") or role.contains("货郎"):
		return "merchant"
	if role.contains("修") or role.contains("散") or role.contains("道"):
		return "wandering_cultivator"
	if role.contains("卫") or role.contains("兵") or role.contains("捕") or role.contains("武师"):
		return "militia"
	if role.contains("长老") or role.contains("茶客") or role.contains("儒"):
		return "gentry"
	if role.contains("织") or role.contains("女") or role.contains("姑"):
		return "mortal_f"
	return NPC_SHEETS[idx % NPC_SHEETS.size()]


func _make_cast_shadow(w: float, h: float) -> Polygon2D:
	# 35-degree directional bottom-right warm sunlight shadow
	var sh := Polygon2D.new()
	var sw: float = w * 0.44
	var sh_y: float = maxf(18.0, h * 0.16)
	sh.polygon = PackedVector2Array([
		Vector2(-sw * 0.72, -sh_y * 0.35),
		Vector2(sw * 0.85, -sh_y * 0.35),
		Vector2(sw * 1.15, sh_y * 0.78),
		Vector2(-sw * 0.42, sh_y * 0.78),
	])
	sh.color = Color(0.08, 0.10, 0.08, 0.28)
	sh.position = Vector2(w * 0.09, 2.0)
	return sh


func _attach_wooden_plaque(holder: Node2D, plaque_text: String, b_h: float) -> void:
	if plaque_text.is_empty():
		return
	var pw: float = clampf(float(plaque_text.length()) * 14.0 + 18.0, 58.0, 126.0)
	var py: float = -clampf(b_h * 0.36, 48.0, 86.0)
	var plaque_box := PanelContainer.new()
	plaque_box.position = Vector2(-pw * 0.5, py)
	plaque_box.custom_minimum_size = Vector2(pw, 22)
	plaque_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.14, 0.10, 0.07, 0.94)
	pst.border_color = Color(0.84, 0.68, 0.32, 0.96)
	pst.set_border_width_all(1)
	pst.set_corner_radius_all(2)
	pst.content_margin_left = 4
	pst.content_margin_right = 4
	pst.content_margin_top = 1
	pst.content_margin_bottom = 1
	plaque_box.add_theme_stylebox_override("panel", pst)

	var plbl := Label.new()
	plbl.text = plaque_text
	plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plbl.add_theme_font_size_override("font_size", 11)
	plbl.add_theme_color_override("font_color", Color(0.98, 0.86, 0.52))
	plbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque_box.add_child(plbl)
	holder.add_child(plaque_box)


func _rebuild_town() -> void:
	_town_data = RegionTownGeneratorScript.generate_town(_region, _region_state)
	for c in _ground_node.get_children():
		c.queue_free()
	for c in _ysort_node.get_children():
		c.queue_free()
	for c in _fg_parallax_node.get_children():
		c.queue_free()

	_npc_nodes.clear()
	_placed_buildings.clear()
	_fg_entries.clear()
	_pillar_fx = null
	_pillar_light = null
	_pillar_sprite = null
	_envoy_node = null
	_envoy_anim = null
	_hovered_bidx = -1
	_close_building_popup()

	_world_size = _town_data.get("world_size", Vector2(4600.0, 3400.0))
	_center_pos = _town_data.get("center_pos", _world_size * 0.5)
	var kind: String = str(_town_data.get("kind", "town"))
	var buildings: Array = _town_data.get("buildings", [])
	var farms: Array = _town_data.get("farms", [])
	var yards: Array = _town_data.get("yards", [])
	var trees: Array = _town_data.get("trees", [])
	var fg_roofs: Array = _town_data.get("foreground_roofs", [])
	var npcs: Array = _town_data.get("npcs", [])
	var tp_active: bool = bool(_town_data.get("teleport_active", false))

	var total_structures: int = buildings.size() + farms.size() + yards.size()
	if _btn_siege_town:
		var gs_t: Node = get_node_or_null("/root/GameState")
		var rid_t: String = str(_town_data.get("region_id", ""))
		var n_uid_t: int = int(_town_data.get("neighbor_uid", -1))
		var target_key: String = ("neighbor_city:" + str(n_uid_t)) if kind == "neighbor_village" else ("atlas_town:" + rid_t)
		var is_conq: bool = gs_t != null and gs_t.conquered_targets is Dictionary and gs_t.conquered_targets.has(target_key)
		_btn_siege_town.disabled = is_conq
		_btn_siege_town.text = "✓ 已归顺" if is_conq else ("⚔ 实景伐宗" if kind == "sect_market" else "⚔ 实景攻城")
		XianxiaTheme.apply_compact_button_variant(_btn_siege_town, "slate" if is_conq else "cinnabar")

	if _title_label:
		_title_label.text = "❖ %s · %s ❖" % [str(_town_data.get("region_name", "城镇")), "邻邦村镇" if kind == "neighbor_village" else "实景城坊"]
	if _status_label:
		if kind == "neighbor_village":
			_status_label.text = "建筑田舍 %d 处 · 居民 %d 名" % [total_structures, npcs.size()]
			_status_label.add_theme_color_override("font_color", XianxiaTheme.JADE)
		else:
			var tp_txt: String = "✦ 光阴传阵已亮" if tp_active else "◇ 传阵未启"
			_status_label.text = "建筑坊院 %d 处 · %s" % [total_structures, tp_txt]
			_status_label.add_theme_color_override("font_color", XianxiaTheme.AZURE if tp_active else XianxiaTheme.GOLD_BRIGHT)

	# 1. Seamless zero-grid orthogonal ground layer
	var ground_canvas := _OrthoTownGround.new()
	ground_canvas.setup(
		_world_size,
		_town_data.get("roads", []),
		_town_data.get("plazas", []),
		_town_data.get("canals", []),
		_town_data.get("bridges", []),
		farms,
		yards,
		_get_painted_tex("ground_meadow"),
		_get_painted_tex("road_bluestone")
	)
	_ground_node.add_child(ground_canvas)

	# 2. Painted buildings with 35° shadows + diegetic plaques + warm lantern light
	for b in buildings:
		var bid: String = str(b.get("id", ""))
		var skey: String = str(b.get("sprite", "residence_courtyard"))
		var bname: String = str(b.get("name", bid))
		var plaque: String = str(b.get("plaque", ""))
		var wx: float = float(b.get("wx", _center_pos.x))
		var wy: float = float(b.get("wy", _center_pos.y))
		var bw: float = float(b.get("w", 280.0))
		var bh: float = float(b.get("h", 200.0))
		var flip_h: bool = bool(b.get("flip_h", false))
		var interactive: bool = bool(b.get("interactive", true))

		var holder := Node2D.new()
		holder.position = Vector2(wx, wy)
		_ysort_node.add_child(holder)

		if bid != "teleport_pillar":
			holder.add_child(_make_cast_shadow(bw, bh))
		else:
			holder.z_index = -1

		if bid == "teleport_pillar":
			var ring := _TeleportAuraNode.new()
			ring.active = tp_active
			ring.position = Vector2(0.0, -bh * 0.42)
			holder.add_child(ring)
			_pillar_fx = ring

		var tex: Texture2D = _get_painted_tex(skey)
		var spr_node: Sprite2D = null
		if tex != null:
			spr_node = Sprite2D.new()
			spr_node.texture = tex
			spr_node.flip_h = flip_h
			spr_node.centered = true
			spr_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			var sx: float = bw / maxf(1.0, float(tex.get_width()))
			var sy: float = bh / maxf(1.0, float(tex.get_height()))
			spr_node.scale = Vector2(sx, sy)
			spr_node.position = Vector2(0.0, -bh * 0.46)
			if bid == "teleport_pillar":
				_pillar_sprite = spr_node
				if not tp_active:
					spr_node.modulate = Color(0.78, 0.80, 0.84, 1.0)
			holder.add_child(spr_node)

		if bid in WARM_LIGHT_BIDS and Vector2(wx, wy).distance_to(_center_pos) < 880.0:
			_add_building_light(holder, Color(1.0, 0.78, 0.46, 1.0), 0.55, 2.2, -bh * 0.30)
		elif bid == "teleport_pillar":
			_pillar_light = _add_building_light(holder, Color(0.32, 0.92, 1.0, 1.0), 0.95, 2.8, -bh * 0.42)
			_pillar_light.visible = tp_active

		_attach_wooden_plaque(holder, plaque, bh)

		if interactive:
			_placed_buildings.append({
				"rect": Rect2(wx - bw * 0.46, wy - bh * 0.88, bw * 0.92, bh * 0.88),
				"center": Vector2(wx, wy - bh * 0.40),
				"building": b,
				"holder": holder,
				"sprite": spr_node,
			})

	# 3. Landscape trees & bamboo groves (peach blossoms, round pines, bamboo clumps)
	for tr in trees:
		var tskey: String = str(tr.get("sprite", "tree_pine_round"))
		var tx: float = float(tr.get("wx", 0.0))
		var ty: float = float(tr.get("wy", 0.0))
		var tw: float = float(tr.get("w", 190.0))
		var th: float = float(tr.get("h", 180.0))
		var ttex: Texture2D = _get_painted_tex(tskey)
		if ttex == null:
			continue
		var tholder := Node2D.new()
		tholder.position = Vector2(tx, ty)
		_ysort_node.add_child(tholder)
		tholder.add_child(_make_cast_shadow(tw * 0.82, th * 0.78))
		var tspr := Sprite2D.new()
		tspr.texture = ttex
		tspr.flip_h = bool(tr.get("flip_h", false))
		tspr.centered = true
		tspr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tspr.scale = Vector2(tw / maxf(1.0, float(ttex.get_width())), th / maxf(1.0, float(ttex.get_height())))
		tspr.position = Vector2(0.0, -th * 0.44)
		tholder.add_child(tspr)

	# 4. Living pedestrian NPCs & farm workers
	for n in npcs:
		var nwx: float = float(n.get("wx", _center_pos.x))
		var nwy: float = float(n.get("wy", _center_pos.y))
		var role: String = str(n.get("role", "行人"))
		var idx: int = int(n.get("id", 0))
		var mode: String = str(n.get("mode", "walk_y"))
		var dir: float = float(n.get("dir", 1.0))

		var npc_node := Node2D.new()
		npc_node.position = Vector2(nwx, nwy)
		_ysort_node.add_child(npc_node)
		npc_node.add_child(_make_cast_shadow(38.0, 26.0))

		var anim := UnitAnimatorScript.new()
		var sheet_id: String = _pick_npc_sheet(role, idx)
		anim.scale = Vector2(0.84, 0.84)
		var init_dir := Vector2(0.0, dir) if mode == "walk_y" else Vector2(dir, 0.4)
		if anim.load_sheet(sheet_id):
			anim.set_base("walk" if mode != "farm" else "work_farm", init_dir)
		npc_node.add_child(anim)

		_npc_nodes.append({
			"node": npc_node,
			"anim": anim,
			"wx": nwx,
			"wy": nwy,
			"mode": mode,
			"min_pos": float(n.get("min_pos", 120.0)),
			"max_pos": float(n.get("max_pos", 2000.0)),
			"dir": dir,
			"speed": float(n.get("speed", 52.0)),
		})

	# 5. Controllable Player Envoy spawned squarely inside central plaza west of altar
	_envoy_pos = _center_pos + Vector2(-78.0, 82.0)
	_envoy_target = _envoy_pos
	_envoy_node = Node2D.new()
	_envoy_node.position = _envoy_pos
	_ysort_node.add_child(_envoy_node)
	_envoy_node.add_child(_make_cast_shadow(44.0, 28.0))

	var ring_poly := _EnvoyRingNode.new()
	_envoy_node.add_child(ring_poly)

	var gs_e: Node = get_node_or_null("/root/GameState")
	var is_mortal_e: bool = gs_e != null and gs_e.has_method("is_mortal_stage") and bool(gs_e.call("is_mortal_stage"))
	_envoy_anim = UnitAnimatorScript.new()
	_envoy_anim.scale = Vector2(0.92, 0.92)
	var envoy_sheet := "gentry" if is_mortal_e else "wandering_cultivator"
	if _envoy_anim.load_sheet(envoy_sheet):
		_envoy_anim.set_base("idle", Vector2(0.0, 1.0))
	_envoy_node.add_child(_envoy_anim)

	var elbl := Label.new()
	elbl.text = "本方领队"
	elbl.position = Vector2(-34.0, -76.0)
	elbl.custom_minimum_size = Vector2(68, 16)
	elbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elbl.add_theme_font_size_override("font_size", 10)
	elbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.50))
	elbl.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.07, 0.9))
	elbl.add_theme_constant_override("outline_size", 2)
	_envoy_node.add_child(elbl)

	# 6. Blurred Foreground Parallax Roofs Layer (depth-of-field eaves framing!)
	var blur_mat: ShaderMaterial = null
	if ResourceLoader.exists("res://assets/shaders/soft_blur.gdshader"):
		var sh: Shader = load("res://assets/shaders/soft_blur.gdshader") as Shader
		if sh:
			blur_mat = ShaderMaterial.new()
			blur_mat.shader = sh
			blur_mat.set_shader_parameter("blur_radius", 3.6)
			blur_mat.set_shader_parameter("tint_color", Color(1.0, 0.97, 0.90, 0.96))

	for fg in fg_roofs:
		var fkey: String = str(fg.get("sprite", "palace_gold_roof"))
		var ftex: Texture2D = _get_painted_tex(fkey)
		if ftex == null:
			continue
		var fspr := Sprite2D.new()
		fspr.texture = ftex
		fspr.centered = true
		fspr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var fscale: float = float(fg.get("scale", 1.28))
		fspr.scale = Vector2(fscale, fscale)
		var base_p := Vector2(float(fg.get("wx", _center_pos.x)), float(fg.get("wy", _center_pos.y)))
		fspr.position = base_p
		if blur_mat != null:
			fspr.material = blur_mat
		_fg_parallax_node.add_child(fspr)
		_fg_entries.append({"node": fspr, "base": base_p})

	# Setup drifting peach petal bounds & fade-in
	if _petals_node:
		_petals_node.setup(_center_pos, kind)

	if _camera:
		_camera.position = _center_pos + Vector2(0.0, -28.0)
		_camera.zoom = Vector2(0.80, 0.80)

	if _fade_curtain:
		_fade_curtain.color.a = 0.88
		var tw := create_tween()
		tw.tween_property(_fade_curtain, "color:a", 0.0, 0.36).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_pulse_time += delta
	_fx_accum += delta
	var fx_tick: bool = _fx_accum >= 0.033
	var fx_dt: float = _fx_accum
	if fx_tick:
		_fx_accum = 0.0
		if _pillar_fx and is_instance_valid(_pillar_fx):
			_pillar_fx.queue_redraw()

	var has_vis_rect: bool = _camera != null
	var vis_rect := Rect2()
	if has_vis_rect:
		var half_vp: Vector2 = (get_viewport_rect().size * 0.5) / maxf(0.25, _camera.zoom.x)
		vis_rect = Rect2(_camera.position - half_vp, half_vp * 2.0).grow(220.0)

	# Update NPC street pedestrians & farm tenders (frustum-culled for off-screen nodes)
	for entry in _npc_nodes:
		var node: Node2D = entry["node"]
		if not is_instance_valid(node):
			continue
		var wx: float = float(entry["wx"])
		var wy: float = float(entry["wy"])
		var mode: String = str(entry["mode"])
		var dir: float = float(entry["dir"])
		var spd: float = float(entry["speed"])
		var min_p: float = float(entry["min_pos"])
		var max_p: float = float(entry["max_pos"])
		if mode == "walk_y":
			wy += dir * spd * delta
			if wy > max_p:
				wy = max_p
				entry["dir"] = -1.0
			elif wy < min_p:
				wy = min_p
				entry["dir"] = 1.0
		elif mode == "walk_x" or mode == "farm":
			wx += dir * spd * delta
			if wx > max_p:
				wx = max_p
				entry["dir"] = -1.0
			elif wx < min_p:
				wx = min_p
				entry["dir"] = 1.0
		entry["wx"] = wx
		entry["wy"] = wy
		var on_screen: bool = (not has_vis_rect) or vis_rect.has_point(Vector2(wx, wy))
		if node.visible != on_screen:
			node.visible = on_screen
		if not on_screen:
			continue
		node.position = Vector2(wx, wy)
		var new_dir: float = float(entry["dir"])
		if float(entry.get("last_anim_dir", 999.0)) != new_dir:
			entry["last_anim_dir"] = new_dir
			var anim: AnimatedSprite2D = entry.get("anim", null)
			if anim != null and is_instance_valid(anim) and anim.has_method("set_base"):
				var fvec := Vector2(0.0, new_dir) if mode == "walk_y" else Vector2(new_dir, 0.4)
				anim.call("set_base", "walk" if mode != "farm" else "work_farm", fvec)

	# Update controllable player envoy
	if _envoy_node and is_instance_valid(_envoy_node):
		var diff: Vector2 = _envoy_target - _envoy_pos
		if diff.length() > 6.0:
			var step: float = minf(diff.length(), 175.0 * delta)
			var dir_v: Vector2 = diff.normalized()
			_envoy_pos += dir_v * step
			_envoy_node.position = _envoy_pos
			if _envoy_anim and is_instance_valid(_envoy_anim):
				_envoy_anim.set_base("walk", Vector2(dir_v.x, dir_v.y * 0.8 + 0.25))
		else:
			if _envoy_anim and is_instance_valid(_envoy_anim):
				_envoy_anim.set_base("idle", Vector2(0.0, 1.0))

	# Camera movement (follow or WASD free pan)
	if _camera:
		if _follow_envoy and _envoy_node:
			_camera.position = _camera.position.lerp(_envoy_pos, clampf(delta * 6.0, 0.0, 1.0))
		else:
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
				_camera.position += move.normalized() * 680.0 * delta / _camera.zoom.x
		_camera.position.x = clampf(_camera.position.x, 220.0, _world_size.x - 220.0)
		_camera.position.y = clampf(_camera.position.y, 180.0, _world_size.y - 180.0)

		# Update foreground parallax roofs gently
		var cam_delta: Vector2 = _camera.position - _center_pos
		for fg in _fg_entries:
			var n: Node2D = fg.get("node", null)
			if n and is_instance_valid(n):
				var bp: Vector2 = fg.get("base", Vector2.ZERO)
				n.position = bp + cam_delta * 0.14
		if _petals_node and fx_tick:
			_petals_node.update_center(_camera.position, fx_dt)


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
			var nz: float = clampf(_camera.zoom.x * 1.12, 0.42, 1.55)
			_camera.zoom = Vector2(nz, nz)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _camera:
			var nz: float = clampf(_camera.zoom.x / 1.12, 0.42, 1.55)
			_camera.zoom = Vector2(nz, nz)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging and _camera:
			var diff: Vector2 = (mm.position - _last_drag_pos) / _camera.zoom.x
			_camera.position -= diff
			_last_drag_pos = mm.position
		else:
			_update_hover_state(get_global_mouse_position())
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if _building_popup != null and is_instance_valid(_building_popup):
			_close_building_popup()
		else:
			_on_exit_pressed()


func _update_hover_state(world_pos: Vector2) -> void:
	var best_idx: int = -1
	var best_dist: float = INF
	for i in range(_placed_buildings.size()):
		var entry: Dictionary = _placed_buildings[i]
		var r: Rect2 = entry.get("rect", Rect2())
		if r.has_point(world_pos):
			var c: Vector2 = entry.get("center", Vector2.ZERO)
			var d: float = world_pos.distance_to(c)
			if d < best_dist:
				best_dist = d
				best_idx = i
	if best_idx == _hovered_bidx:
		return
	if _hovered_bidx >= 0 and _hovered_bidx < _placed_buildings.size():
		var prev_spr: Sprite2D = _placed_buildings[_hovered_bidx].get("sprite", null)
		if prev_spr and is_instance_valid(prev_spr):
			prev_spr.modulate = Color.WHITE
	_hovered_bidx = best_idx
	if best_idx >= 0:
		var cur_entry: Dictionary = _placed_buildings[best_idx]
		var cur_spr: Sprite2D = cur_entry.get("sprite", null)
		if cur_spr and is_instance_valid(cur_spr):
			cur_spr.modulate = Color(1.10, 1.07, 0.96, 1.0)
		var b: Dictionary = cur_entry.get("building", {})
		if _hover_label:
			_hover_label.text = "点击【%s】进入交互" % str(b.get("name", "建筑"))
			_hover_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.54))
	elif _hover_label:
		_hover_label.text = "点击街面领队逛街 · 拖拽平移 · 点击堂口交互"
		_hover_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.78))


func _handle_town_click(world_pos: Vector2) -> void:
	var best_b: Dictionary = {}
	var best_dist: float = INF
	for entry in _placed_buildings:
		var r: Rect2 = entry.get("rect", Rect2())
		var c: Vector2 = entry.get("center", Vector2.ZERO)
		if r.has_point(world_pos):
			var d: float = world_pos.distance_to(c)
			if d < best_dist:
				best_dist = d
				best_b = entry.get("building", {})
	if not best_b.is_empty():
		_envoy_target = Vector2(float(best_b.get("wx", world_pos.x)), float(best_b.get("wy", world_pos.y)) + 26.0)
		_open_building_popup(best_b)
	else:
		# Move envoy smoothly along streets/grounds
		_envoy_target = Vector2(
			clampf(world_pos.x, 120.0, _world_size.x - 120.0),
			clampf(world_pos.y, 120.0, _world_size.y - 120.0)
		)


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
		{"name": n1, "label": "炼气后期散修 · %s" % n1, "realm": "lianqi", "cost": {"silver": 120, "spirit_stone": 15}},
		{"name": n2, "label": "筑基游方散修 · %s" % n2, "realm": "zhuji", "cost": {"silver": 240, "spirit_stone": 45}},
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
	var kind: String = str(_town_data.get("kind", "town"))
	var n_uid: int = int(_town_data.get("neighbor_uid", -1))
	var gs: Node = get_node_or_null("/root/GameState")

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 82)
	panel.custom_minimum_size = Vector2(380, 0)
	XianxiaTheme.apply_panel_variant(panel, "scroll")
	if _hud_root:
		_hud_root.add_child(panel)
	else:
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
	title.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
	header.add_child(title)
	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(28, 28)
	XianxiaTheme.apply_compact_button_variant(btn_close, "cinnabar")
	btn_close.pressed.connect(_close_building_popup)
	header.add_child(btn_close)

	var feedback := Label.new()
	feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback.add_theme_font_size_override("font_size", 12)
	feedback.add_theme_color_override("font_color", XianxiaTheme.JADE)
	feedback.visible = false

	if bid in ["street_shops", "market", "river_pavilion"]:
		var market: Dictionary = RegionTradeSystemScript.get_region_market(gs, region_id if kind != "neighbor_village" else "town_qingxi")
		if market.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = "坊市暂未开市。"
			empty_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			vbox.add_child(empty_lbl)
		else:
			var sub := Label.new()
			sub.text = "坊市快捷贸易（每次 10 份）"
			sub.add_theme_font_size_override("font_size", 12)
			sub.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
			vbox.add_child(sub)

			var trade_rid := region_id if kind != "neighbor_village" else "town_qingxi"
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
				glbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
				row.add_child(glbl)

				var btn_buy := Button.new()
				btn_buy.text = "买10"
				XianxiaTheme.apply_compact_button_variant(btn_buy, "gold")
				btn_buy.pressed.connect(func() -> void:
					if gs and gs.has_method("trade_with_region"):
						var res: Dictionary = gs.call("trade_with_region", trade_rid, str(gid), "buy", 10)
						feedback.text = str(res.get("message", "交易完成"))
						feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if bool(res.get("ok", false)) else XianxiaTheme.CINNABAR)
						feedback.visible = true
				)
				row.add_child(btn_buy)

				var btn_sell := Button.new()
				btn_sell.text = "卖10"
				XianxiaTheme.apply_compact_button_variant(btn_sell, "jade")
				btn_sell.pressed.connect(func() -> void:
					if gs and gs.has_method("trade_with_region"):
						var res: Dictionary = gs.call("trade_with_region", trade_rid, str(gid), "sell", 10)
						feedback.text = str(res.get("message", "交易完成"))
						feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if bool(res.get("ok", false)) else XianxiaTheme.CINNABAR)
						feedback.visible = true
				)
				row.add_child(btn_sell)

		if kind != "neighbor_village":
			var auc_sep := HSeparator.new()
			vbox.add_child(auc_sep)
			var auc_title := Label.new()
			auc_title.text = "季度拍卖会"
			auc_title.add_theme_font_size_override("font_size", 13)
			auc_title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
			vbox.add_child(auc_title)

			var lots: Array[Dictionary] = RegionAuctionSystemScript.get_or_refresh_auction(gs, region_id)
			if lots.is_empty():
				var no_lot := Label.new()
				no_lot.text = "本季暂无拍卖拍品。"
				no_lot.add_theme_font_size_override("font_size", 12)
				no_lot.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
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
					llbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
					lrow.add_child(llbl)

					var btn_bid := Button.new()
					btn_bid.text = "已拍出" if sold else "竞拍"
					btn_bid.disabled = sold
					XianxiaTheme.apply_compact_button_variant(btn_bid, "slate" if sold else "gold")
					btn_bid.pressed.connect(func() -> void:
						if gs and gs.has_method("bid_region_auction"):
							var res: Dictionary = gs.call("bid_region_auction", region_id, lot_id)
							var ok := bool(res.get("ok", false))
							feedback.text = str(res.get("message", "竞拍完成"))
							feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if ok else XianxiaTheme.CINNABAR)
							feedback.visible = true
							if ok:
								btn_bid.disabled = true
								btn_bid.text = "已拍出"
								XianxiaTheme.apply_compact_button_variant(btn_bid, "slate")
					)
					lrow.add_child(btn_bid)

	elif bid in ["town_inn", "city_cultivator_inn", "city_tavern"]:
		var inn_lbl := Label.new()
		inn_lbl.text = "客栈打听"
		inn_lbl.add_theme_font_size_override("font_size", 13)
		inn_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		vbox.add_child(inn_lbl)

		var btn_rumor := Button.new()
		btn_rumor.text = "打探修真界与周边动向"
		XianxiaTheme.apply_compact_button_variant(btn_rumor, "jade")
		btn_rumor.pressed.connect(func() -> void:
			if gs and gs.has_method("inquire_world_rumors"):
				var res: Dictionary = gs.call("inquire_world_rumors")
				var ok := bool(res.get("ok", false))
				feedback.text = str(res.get("message", "打探完成"))
				feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if ok else XianxiaTheme.CINNABAR)
				feedback.visible = true
		)
		vbox.add_child(btn_rumor)

		if kind != "neighbor_village":
			var rec_sep := HSeparator.new()
			vbox.add_child(rec_sep)
			var rec_lbl := Label.new()
			rec_lbl.text = "招募游方散修"
			rec_lbl.add_theme_font_size_override("font_size", 13)
			rec_lbl.add_theme_color_override("font_color", XianxiaTheme.AZURE)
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
				rlbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
				rrow.add_child(rlbl)

				var btn_rec_rogue := Button.new()
				btn_rec_rogue.text = "招募"
				XianxiaTheme.apply_compact_button_variant(btn_rec_rogue, "gold")
				btn_rec_rogue.pressed.connect(func() -> void:
					if gs and gs.has_method("recruit_region_rogue"):
						var res: Dictionary = gs.call("recruit_region_rogue", region_id, r_name, r_realm, r_cost)
						var ok := bool(res.get("ok", false))
						feedback.text = str(res.get("message", "招募完成"))
						feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if ok else XianxiaTheme.CINNABAR)
						feedback.visible = true
						if ok:
							btn_rec_rogue.disabled = true
							btn_rec_rogue.text = "已招募"
							XianxiaTheme.apply_compact_button_variant(btn_rec_rogue, "slate")
				)
				rrow.add_child(btn_rec_rogue)

	elif bid == "teleport_pillar":
		var tp_active: bool = bool(_town_data.get("teleport_active", false))
		var st_lbl := Label.new()
		st_lbl.text = "状态：✦ 光阴古传阵已点亮，可直通往返。" if tp_active else "状态：◇ 古传阵尚未激活。"
		st_lbl.add_theme_font_size_override("font_size", 13)
		st_lbl.add_theme_color_override("font_color", XianxiaTheme.AZURE if tp_active else XianxiaTheme.GOLD_BRIGHT)
		vbox.add_child(st_lbl)
		if not tp_active:
			var btn_act := Button.new()
			btn_act.text = "激活光阴古传阵"
			XianxiaTheme.apply_compact_button_variant(btn_act, "gold")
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
							var total_b: int = (_town_data.get("buildings", []) as Array).size() + (_town_data.get("farms", []) as Array).size() + (_town_data.get("yards", []) as Array).size()
							_status_label.text = "建筑坊院 %d 处 · ✦ 光阴传阵已亮" % total_b
							_status_label.add_theme_color_override("font_color", XianxiaTheme.AZURE)
						_open_building_popup(b)
					else:
						feedback.text = str(res.get("message", "激活失败"))
						feedback.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
						feedback.visible = true
			)
			vbox.add_child(btn_act)

	elif bid == "sect_embassy" or bid == "hall_mingpai":
		const REGION_TO_SECT := {
			"sect_qingyun_market": "sect_qingyun",
			"sect_baicao_valley": "sect_baicao",
			"sect_taixu_fair": "sect_taixu",
		}
		var linked_sid := String(REGION_TO_SECT.get(region_id, ""))
		if not linked_sid.is_empty() and gs and gs.has_method("get_sect_roster"):
			var roster: Array = gs.call("get_sect_roster", linked_sid)
			if not roster.is_empty():
				var r_hdr := Label.new()
				r_hdr.text = "本宗驻市核心名录（宗主 · 长老 · 天骄）"
				r_hdr.add_theme_font_size_override("font_size", 12)
				r_hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
				vbox.add_child(r_hdr)
				for npc_v in roster:
					if not (npc_v is Dictionary):
						continue
					var npc: Dictionary = npc_v
					var nrow := HBoxContainer.new()
					nrow.add_theme_constant_override("separation", 6)
					vbox.add_child(nrow)
					var nlbl := Label.new()
					nlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					nlbl.text = "[%s] %s · %s · 战%d · %s" % [
						String(npc.get("role_title", "长老")),
						String(npc.get("name", "")),
						String(npc.get("realm_name", "")),
						int(npc.get("power", 0)),
						String(npc.get("manual_name", "")),
					]
					nlbl.add_theme_font_size_override("font_size", 11)
					nlbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
					nrow.add_child(nlbl)
					var nid := String(npc.get("id", ""))
					var btn_v := Button.new()
					btn_v.text = "拜访"
					btn_v.custom_minimum_size = Vector2(56, 22)
					btn_v.add_theme_font_size_override("font_size", 10)
					XianxiaTheme.apply_compact_button_variant(btn_v, "jade")
					var sid_v := linked_sid
					var nid_v := nid
					btn_v.pressed.connect(func() -> void:
						if gs and gs.has_method("interact_sect_npc"):
							var res: Dictionary = gs.call("interact_sect_npc", sid_v, nid_v, "visit")
							var ok := bool(res.get("ok", false))
							feedback.text = str(res.get("message", "拜访完成"))
							feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if ok else XianxiaTheme.CINNABAR)
							feedback.visible = true
					)
					nrow.add_child(btn_v)

		var travels_v: Variant = gs.get("active_travels") if gs else []
		var travels: Array = travels_v if travels_v is Array else []
		var local_travels: Array = []
		for t in travels:
			if t is Dictionary and str(t.get("region_id", "")) == region_id:
				local_travels.append(t)
		var sub_info := Label.new()
		sub_info.text = "堂口户籍与悬赏行商记录（%s）" % str(_town_data.get("region_name", ""))
		sub_info.add_theme_font_size_override("font_size", 12)
		sub_info.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		vbox.add_child(sub_info)
		if local_travels.is_empty():
			var none_lbl := Label.new()
			none_lbl.text = "当前暂无驻留此城的我方队伍。"
			none_lbl.add_theme_font_size_override("font_size", 12)
			none_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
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
				tlbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
				trow.add_child(tlbl)
				var uid: int = int(t.get("uid", 0))
				var btn_rec := Button.new()
				btn_rec.text = "召回"
				XianxiaTheme.apply_compact_button_variant(btn_rec, "gold")
				btn_rec.pressed.connect(func() -> void:
					if gs and gs.has_method("recall_world_travel"):
						var res: Dictionary = gs.call("recall_world_travel", uid)
						if bool(res.get("ok", false)):
							_open_building_popup(b)
						else:
							feedback.text = str(res.get("message", "召回失败"))
							feedback.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
							feedback.visible = true
				)
				trow.add_child(btn_rec)

	elif bid in ["ancestral_hall", "hall_village_elders"] and n_uid >= 0:
		var v_lbl := Label.new()
		v_lbl.text = "%s村中祠堂议事 · 可赠礼交好或互市换物" % str(_town_data.get("region_name", "邻村"))
		v_lbl.add_theme_font_size_override("font_size", 12)
		v_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		vbox.add_child(v_lbl)
		var btn_gift := Button.new()
		btn_gift.text = "敬奉薄礼（银两 30 ➔ 友好度 +12）"
		XianxiaTheme.apply_compact_button_variant(btn_gift, "gold")
		btn_gift.pressed.connect(func() -> void:
			if gs and gs.has_method("diplomacy_gift_neighbor"):
				var res: Dictionary = gs.call("diplomacy_gift_neighbor", n_uid, {"silver": 30})
				var ok := bool(res.get("ok", false))
				feedback.text = str(res.get("message", "已致送礼仪！"))
				feedback.add_theme_color_override("font_color", XianxiaTheme.JADE if ok else XianxiaTheme.CINNABAR)
				feedback.visible = true
		)
		vbox.add_child(btn_gift)

	elif bid in ["alchemy_pavilion", "smithy"]:
		var is_alc: bool = (bid == "alchemy_pavilion")
		var c_lbl := Label.new()
		c_lbl.text = "地方丹药灵草货架" if is_alc else "地方矿铁兵甲工坊"
		c_lbl.add_theme_font_size_override("font_size", 12)
		c_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		vbox.add_child(c_lbl)
		var res_id: String = "herb" if is_alc else "iron"
		var btn_buy_local := Button.new()
		btn_buy_local.text = ("购入灵草 ×15（45银两）" if is_alc else "购入寒铁 ×15（55银两）")
		XianxiaTheme.apply_compact_button_variant(btn_buy_local, "jade")
		btn_buy_local.pressed.connect(func() -> void:
			if gs and gs.has_method("spend_resources") and gs.has_method("add_resources"):
				var cost_s: Dictionary = {"silver": 45 if is_alc else 55}
				if bool(gs.call("spend_resources", cost_s)):
					gs.call("add_resources", {res_id: 15})
					feedback.text = "采买成功！物资已入仓。"
					feedback.add_theme_color_override("font_color", XianxiaTheme.JADE)
				else:
					feedback.text = "银两不足！"
					feedback.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
				feedback.visible = true
		)
		vbox.add_child(btn_buy_local)

	else:
		var info_lbl := Label.new()
		info_lbl.text = "%s · 城坊雅筑（%s）" % [bname, str(_town_data.get("region_name", "城镇"))]
		info_lbl.add_theme_font_size_override("font_size", 12)
		info_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		vbox.add_child(info_lbl)

	vbox.add_child(feedback)


class _OrthoTownGround extends Node2D:
	var _world_size: Vector2 = Vector2(4600.0, 3400.0)
	var _roads: Array = []
	var _plazas: Array = []
	var _canals: Array = []
	var _bridges: Array = []
	var _farms: Array = []
	var _yards: Array = []
	var _meadow_tex: Texture2D = null
	var _road_tex: Texture2D = null
	var _flower_pts: Array[Dictionary] = []

	func setup(world_sz: Vector2, roads: Array, plazas: Array, canals: Array, bridges: Array, farms: Array, yards: Array, meadow_tex: Texture2D, road_tex: Texture2D) -> void:
		_world_size = world_sz
		_roads = roads
		_plazas = plazas
		_canals = canals
		_bridges = bridges
		_farms = farms
		_yards = yards
		_meadow_tex = meadow_tex
		_road_tex = road_tex
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_flower_pts.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = 88421
		for _i in range(260):
			_flower_pts.append({
				"pos": Vector2(rng.randf_range(40.0, world_sz.x - 40.0), rng.randf_range(40.0, world_sz.y - 40.0)),
				"col": [Color(0.96, 0.95, 0.84, 0.7), Color(0.98, 0.82, 0.86, 0.65), Color(0.95, 0.88, 0.56, 0.65)][rng.randi() % 3],
				"r": rng.randf_range(2.2, 4.2),
			})
		queue_redraw()

	func _draw_tiled(tex: Texture2D, rect: Rect2, mod: Color = Color.WHITE) -> void:
		if tex == null:
			draw_rect(rect, Color(0.45, 0.52, 0.36) * mod)
			return
		draw_texture_rect(tex, rect, true, mod)

	func _draw() -> void:
		# 1. Seamless painted meadow grass across entire world
		_draw_tiled(_meadow_tex, Rect2(Vector2.ZERO, _world_size), Color(0.98, 1.0, 0.95, 1.0))

		# Subtle tiny wildflower specks on grass
		for fp in _flower_pts:
			draw_circle(fp.pos, float(fp.r), fp.col)

		# 2. Orthogonal bluestone roads & central plazas with soft stone curbs
		for r_v in _roads:
			var r: Rect2 = r_v
			draw_rect(r.grow(4.0), Color(0.24, 0.27, 0.22, 0.38))
			_draw_tiled(_road_tex, r, Color(0.96, 0.96, 0.94, 1.0))
			draw_rect(r, Color(0.36, 0.38, 0.35, 0.55), false, 2.0)

		for p_v in _plazas:
			var p: Rect2 = p_v
			draw_rect(p.grow(6.0), Color(0.24, 0.26, 0.22, 0.42))
			_draw_tiled(_road_tex, p, Color(1.02, 1.0, 0.96, 1.0))
			draw_rect(p, Color(0.68, 0.64, 0.54, 0.68), false, 3.0)

		# 3. Scenic Canal + Embankments + White Marble Bridges
		for c_v in _canals:
			var c: Rect2 = c_v
			draw_rect(Rect2(c.position.x, c.position.y - 8.0, c.size.x, 10.0), Color(0.66, 0.64, 0.58, 1.0))
			draw_rect(Rect2(c.position.x, c.end.y - 2.0, c.size.x, 10.0), Color(0.58, 0.56, 0.50, 1.0))
			draw_rect(c, Color(0.18, 0.44, 0.52, 0.95))
			draw_rect(Rect2(c.position.x, c.position.y + 4.0, c.size.x, 14.0), Color(0.14, 0.35, 0.43, 0.85))
			var rx: float = c.position.x + 28.0
			while rx < c.end.x - 40.0:
				draw_line(Vector2(rx, c.position.y + c.size.y * 0.45), Vector2(rx + 46.0, c.position.y + c.size.y * 0.45), Color(0.64, 0.86, 0.90, 0.34), 2.0)
				rx += 120.0

		for br_v in _bridges:
			var br: Rect2 = br_v
			draw_rect(br.grow(4.0), Color(0.10, 0.16, 0.18, 0.36))
			_draw_tiled(_road_tex, br, Color(1.06, 1.04, 0.98, 1.0))
			draw_rect(Rect2(br.position.x, br.position.y, 10.0, br.size.y), Color(0.84, 0.82, 0.76, 1.0))
			draw_rect(Rect2(br.end.x - 10.0, br.position.y, 10.0, br.size.y), Color(0.84, 0.82, 0.76, 1.0))

		# 4. Irrigated Farm Plots & Spirit-Herb Beds (Image 1 bottom-right style!)
		for fm in _farms:
			var f_rect: Rect2 = fm.get("rect", Rect2())
			var ckind: String = str(fm.get("crop_kind", "grain"))
			var cols: int = int(fm.get("cols", 3))
			var rows: int = int(fm.get("rows", 3))
			# Raised wooden plot border + rich dark loam base
			draw_rect(f_rect.grow(5.0), Color(0.46, 0.35, 0.24, 0.92))
			draw_rect(f_rect, Color(0.56, 0.46, 0.34, 1.0))
			var pad_x: float = 14.0
			var pad_y: float = 12.0
			var gap: float = 10.0
			var bed_w: float = (f_rect.size.x - pad_x * 2.0 - gap * float(cols - 1)) / float(maxi(1, cols))
			var bed_h: float = (f_rect.size.y - pad_y * 2.0 - gap * float(rows - 1)) / float(maxi(1, rows))
			var leaf_col := Color(0.24, 0.56, 0.28, 1.0)
			var accent_col := Color(0.92, 0.80, 0.36, 1.0)
			if ckind == "herb":
				leaf_col = Color(0.22, 0.52, 0.38, 1.0)
				accent_col = Color(0.86, 0.44, 0.54, 1.0)
			elif ckind == "spirit":
				leaf_col = Color(0.22, 0.64, 0.58, 1.0)
				accent_col = Color(0.54, 0.94, 0.88, 1.0)
			for r_i in range(rows):
				for c_i in range(cols):
					var bx: float = f_rect.position.x + pad_x + float(c_i) * (bed_w + gap)
					var by: float = f_rect.position.y + pad_y + float(r_i) * (bed_h + gap)
					var bed_r := Rect2(bx, by, bed_w, bed_h)
					draw_rect(bed_r, Color(0.32, 0.23, 0.16, 1.0))
					draw_rect(bed_r, Color(0.22, 0.15, 0.10, 0.85), false, 2.0)
					# Crisp square crop tufts (batched rectangles -> 4x faster & sharper than draw_circle!)
					var tx_step: float = maxf(16.0, bed_w / 4.5)
					var ty_step: float = maxf(15.0, bed_h / 3.0)
					var px: float = bx + tx_step * 0.60
					while px < bx + bed_w - 6.0:
						var py: float = by + ty_step * 0.60
						while py < by + bed_h - 6.0:
							draw_rect(Rect2(px - 3.0, py - 2.0, 8.0, 7.0), Color(0.14, 0.10, 0.06, 0.34))
							draw_rect(Rect2(px - 4.0, py - 4.0, 8.0, 7.0), leaf_col)
							draw_rect(Rect2(px - 2.0, py - 3.0, 4.0, 3.0), accent_col)
							py += ty_step
						px += tx_step

		# 5. Dimensional 2.5D Cedar Picket-Fenced Courtyards with Planter Boxes / Wells / Tea Tables
		for yd in _yards:
			var yr: Rect2 = yd.get("rect", Rect2())
			var pkind: String = str(yd.get("prop_kind", "drying_rack"))
			draw_rect(yr.grow(4.0), Color(0.24, 0.28, 0.18, 0.28))
			draw_rect(yr, Color(0.47, 0.55, 0.37, 0.72))
			var wood_cap := Color(0.86, 0.72, 0.52, 1.0)
			var wood_col := Color(0.68, 0.52, 0.34, 1.0)
			var wood_dk := Color(0.36, 0.24, 0.14, 1.0)
			var gate_w: float = 52.0
			var side_w: float = (yr.size.x - gate_w) * 0.5
			# Fence horizontal cross-rails + cast shadow
			draw_rect(Rect2(yr.position.x, yr.position.y + 3.0, yr.size.x, 5.0), Color(0.10, 0.12, 0.08, 0.30))
			draw_rect(Rect2(yr.position.x, yr.position.y - 6.0, yr.size.x, 6.0), wood_col)
			draw_rect(Rect2(yr.position.x, yr.end.y - 6.0, side_w, 6.0), wood_col)
			draw_rect(Rect2(yr.end.x - side_w, yr.end.y - 6.0, side_w, 6.0), wood_col)
			# Stone gate threshold
			draw_rect(Rect2(yr.position.x + side_w, yr.end.y - 7.0, gate_w, 13.0), Color(0.70, 0.69, 0.65, 1.0))
			draw_rect(Rect2(yr.position.x + side_w, yr.end.y - 7.0, gate_w, 13.0), Color(0.45, 0.44, 0.40, 0.7), false, 1.5)
			# North & south chunky 3D cedar pickets
			var fx: float = yr.position.x
			while fx <= yr.end.x:
				draw_rect(Rect2(fx - 3.0, yr.position.y - 16.0, 8.0, 22.0), wood_col)
				draw_rect(Rect2(fx - 3.0, yr.position.y - 16.0, 8.0, 5.0), wood_cap)
				draw_rect(Rect2(fx - 3.0, yr.position.y - 16.0, 8.0, 22.0), wood_dk, false, 1.2)
				if fx < yr.position.x + side_w - 3.0 or fx > yr.end.x - side_w + 3.0:
					draw_rect(Rect2(fx - 3.0, yr.end.y - 18.0, 8.0, 22.0), wood_col)
					draw_rect(Rect2(fx - 3.0, yr.end.y - 18.0, 8.0, 5.0), wood_cap)
					draw_rect(Rect2(fx - 3.0, yr.end.y - 18.0, 8.0, 22.0), wood_dk, false, 1.2)
				fx += 14.0
			# East & West chunky 3D side rails & pickets
			draw_rect(Rect2(yr.position.x - 4.0, yr.position.y, 10.0, yr.size.y), Color(0.10, 0.12, 0.08, 0.25))
			draw_rect(Rect2(yr.end.x - 4.0, yr.position.y, 10.0, yr.size.y), Color(0.10, 0.12, 0.08, 0.25))
			draw_rect(Rect2(yr.position.x - 3.0, yr.position.y, 8.0, yr.size.y), wood_col)
			draw_rect(Rect2(yr.end.x - 5.0, yr.position.y, 8.0, yr.size.y), wood_col)
			var fy: float = yr.position.y + 12.0
			while fy < yr.end.y - 8.0:
				draw_rect(Rect2(yr.position.x - 4.0, fy - 7.0, 9.0, 15.0), wood_col)
				draw_rect(Rect2(yr.position.x - 4.0, fy - 7.0, 9.0, 4.0), wood_cap)
				draw_rect(Rect2(yr.position.x - 4.0, fy - 7.0, 9.0, 15.0), wood_dk, false, 1.0)
				draw_rect(Rect2(yr.end.x - 5.0, fy - 7.0, 9.0, 15.0), wood_col)
				draw_rect(Rect2(yr.end.x - 5.0, fy - 7.0, 9.0, 4.0), wood_cap)
				draw_rect(Rect2(yr.end.x - 5.0, fy - 7.0, 9.0, 15.0), wood_dk, false, 1.0)
				fy += 15.0
			# Sturdy corner & gate posts
			for pt in [yr.position, Vector2(yr.end.x, yr.position.y), Vector2(yr.position.x + side_w, yr.end.y), Vector2(yr.end.x - side_w, yr.end.y)]:
				draw_rect(Rect2(pt.x - 5.0, pt.y - 20.0, 11.0, 26.0), wood_cap)
				draw_rect(Rect2(pt.x - 5.0, pt.y - 20.0, 11.0, 26.0), wood_dk, false, 1.6)
			# Rich courtyard interior props (always clear and tactile)
			var yc := yr.get_center()
			if pkind == "drying_rack":
				for dx in [-54.0, 10.0]:
					var pr := Rect2(yc.x + dx, yc.y - 22.0, 46.0, 36.0)
					draw_rect(Rect2(pr.position.x + 4.0, pr.position.y + 4.0, pr.size.x, pr.size.y), Color(0.08, 0.10, 0.08, 0.30))
					draw_rect(pr, Color(0.66, 0.64, 0.60, 1.0))
					draw_rect(pr.grow(-4.0), Color(0.22, 0.50, 0.42, 1.0))
					draw_rect(pr, wood_dk, false, 2.0)
					draw_rect(Rect2(pr.position.x + 8.0, pr.position.y + 10.0, 10.0, 10.0), Color(0.42, 0.80, 0.58, 1.0))
					draw_rect(Rect2(pr.position.x + 24.0, pr.position.y + 12.0, 10.0, 9.0), Color(0.88, 0.78, 0.38, 1.0))
			elif pkind == "well":
				draw_circle(yc + Vector2(5.0, 5.0), 22.0, Color(0.08, 0.10, 0.08, 0.32))
				draw_circle(yc, 20.0, Color(0.72, 0.72, 0.74, 1.0))
				draw_circle(yc, 12.0, Color(0.20, 0.48, 0.60, 1.0))
				draw_rect(Rect2(yc.x - 22.0, yc.y - 28.0, 44.0, 13.0), Color(0.30, 0.48, 0.50, 1.0))
				draw_rect(Rect2(yc.x + 30.0, yc.y - 10.0, 24.0, 18.0), wood_col)
			else:
				draw_circle(yc + Vector2(4.0, 4.0), 20.0, Color(0.08, 0.10, 0.08, 0.30))
				draw_circle(yc, 18.0, Color(0.80, 0.79, 0.76, 1.0))
				draw_circle(yc, 18.0, Color(0.46, 0.45, 0.42, 0.85), false, 2.0)
				for sd in [Vector2(-26.0, 0.0), Vector2(26.0, 0.0), Vector2(0.0, -24.0), Vector2(0.0, 24.0)]:
					draw_circle(yc + sd, 6.5, Color(0.68, 0.67, 0.64, 1.0))
				draw_rect(Rect2(yc.x - 56.0, yc.y + 8.0, 24.0, 18.0), wood_col)
				draw_rect(Rect2(yc.x - 56.0, yc.y + 8.0, 24.0, 18.0), wood_dk, false, 1.5)


class _TeleportAuraNode extends Node2D:
	var active: bool = false

	func _draw() -> void:
		if active:
			var t: float = float(Time.get_ticks_msec()) * 0.004
			var pulse: float = 0.5 + 0.5 * sin(t)
			draw_arc(Vector2.ZERO, 96.0 + pulse * 8.0, 0.0, TAU, 48, Color(0.32, 0.92, 1.0, 0.58), 3.0)
			draw_arc(Vector2.ZERO, 68.0, 0.0, TAU, 36, Color(0.62, 0.98, 1.0, 0.78), 2.0)
		else:
			draw_arc(Vector2.ZERO, 76.0, 0.0, TAU, 36, Color(0.48, 0.52, 0.56, 0.42), 2.0)


class _EnvoyRingNode extends Node2D:
	func _draw() -> void:
		draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 24, Color(0.98, 0.84, 0.36, 0.88), 2.0)


class _PetalParticlesNode extends Node2D:
	var _petals: Array[Dictionary] = []
	var _cam_center: Vector2 = Vector2.ZERO
	var _active: bool = true

	func setup(center: Vector2, kind: String) -> void:
		_cam_center = center
		_active = (kind != "outpost")
		_petals.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = 4099
		var cnt: int = 34 if _active else 14
		for _i in range(cnt):
			_petals.append({
				"off": Vector2(rng.randf_range(-740.0, 740.0), rng.randf_range(-420.0, 420.0)),
				"vel": Vector2(rng.randf_range(16.0, 34.0), rng.randf_range(14.0, 26.0)),
				"phase": rng.randf_range(0.0, TAU),
				"sz": rng.randf_range(2.4, 4.4),
			})
		queue_redraw()

	func update_center(center: Vector2, delta: float) -> void:
		_cam_center = center
		for p in _petals:
			var o: Vector2 = p["off"]
			var v: Vector2 = p["vel"]
			var ph: float = float(p["phase"]) + delta * 2.2
			p["phase"] = ph
			o += Vector2(v.x + sin(ph) * 10.0, v.y) * delta
			if o.x > 760.0:
				o.x = -760.0
			if o.y > 440.0:
				o.y = -440.0
			p["off"] = o
		queue_redraw()

	func _draw() -> void:
		var col := Color(0.98, 0.80, 0.86, 0.72) if _active else Color(0.86, 0.92, 0.76, 0.45)
		for p in _petals:
			var pos: Vector2 = _cam_center + (p["off"] as Vector2)
			draw_circle(pos, float(p["sz"]), col)
