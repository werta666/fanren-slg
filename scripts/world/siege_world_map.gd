extends Node2D
class_name SiegeWorldMap
## Real-time 2:1 isometric tactical Siege & Sect-Assault battlefield linked to Neighbor Cities, Nine-Provinces Towns, and Rival Sects.

signal exit_requested()

const UnitAnimatorScript := preload("res://scripts/world/unit_animator.gd")
const SiegeCampaignSystemScript := preload("res://scripts/systems/siege_campaign_system.gd")
const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const TILE_W: float = 96.0
const TILE_H: float = 48.0

var _siege_data: Dictionary = {}
var _tiles: Array = []
var _map_size: int = 44

var _ground_node: Node2D = null
var _ysort_node: Node2D = null
var _fx_node: Node2D = null
var _camera: Camera2D = null
var _ui_layer: CanvasLayer = null
var _title_label: Label = null
var _status_label: Label = null
var _outcome_banner: PanelContainer = null
var _outcome_label: Label = null
var _btn_thunder: Button = null
var _btn_shield: Button = null
var _btn_charge: Button = null

var _sprite_cache: Dictionary = {}
var _ally_units: Array[Dictionary] = []
var _enemy_units: Array[Dictionary] = []
var _structures: Array[Dictionary] = []
var _float_texts: Array[Dictionary] = []
var _fx_beams: Array[Dictionary] = []

var _rally_grid: Vector2 = Vector2(22.0, 25.0)
var _focus_struct_uid: int = -1
var _focus_enemy_uid: int = -1
var _battle_over: bool = false
var _victory: bool = false
var _charge_timer: float = 0.0
var _charge_cd: float = 0.0
var _dragging: bool = false
var _last_drag_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	_setup_nodes()
	if not _siege_data.is_empty():
		_rebuild_battlefield()


func load_siege(siege_data: Dictionary) -> void:
	_siege_data = siege_data.duplicate(true)
	if is_inside_tree():
		_rebuild_battlefield()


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

	_fx_node = _SiegeFxOverlay.new()
	_fx_node.name = "FxLayer"
	add_child(_fx_node)

	_camera = Camera2D.new()
	_camera.name = "SiegeCamera"
	_camera.zoom = Vector2(0.82, 0.82)
	_camera.enabled = true
	add_child(_camera)
	_camera.make_current()

	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 25
	add_child(_ui_layer)

	var siege_hud_root := Control.new()
	siege_hud_root.name = "SiegeHUDRoot"
	siege_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	siege_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	siege_hud_root.theme = XianxiaTheme.create_theme()
	_ui_layer.add_child(siege_hud_root)

	# Top-Left Guofeng Retreat Pill
	var left_bar := PanelContainer.new()
	left_bar.position = Vector2(16, 10)
	XianxiaTheme.apply_panel_variant(left_bar, "topbar")
	siege_hud_root.add_child(left_bar)

	var btn_retreat := Button.new()
	btn_retreat.name = "BtnSiegeRetreat"
	btn_retreat.text = "🏳 鸣金收兵"
	btn_retreat.custom_minimum_size = Vector2(114, 30)
	btn_retreat.add_theme_font_size_override("font_size", 12)
	XianxiaTheme.apply_compact_button_variant(btn_retreat, "slate")
	btn_retreat.pressed.connect(_on_exit_pressed)
	left_bar.add_child(btn_retreat)

	# Top-Center Tactical War Plaque
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.5
	top_bar.anchor_right = 0.5
	top_bar.offset_top = 8
	top_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	XianxiaTheme.apply_panel_variant(top_bar, "topbar")
	siege_hud_root.add_child(top_bar)

	var tvbox := VBoxContainer.new()
	tvbox.add_theme_constant_override("separation", 1)
	top_bar.add_child(tvbox)

	_title_label = Label.new()
	_title_label.text = "⚔ 实景攻城战"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 15)
	_title_label.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
	tvbox.add_child(_title_label)

	_status_label = Label.new()
	_status_label.text = "左键点击地面行军 / 点选敌方城防集火"
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
	tvbox.add_child(_status_label)

	# Bottom tactical skill bar (Guofeng dock)
	var bot_bar := PanelContainer.new()
	bot_bar.anchor_left = 0.5
	bot_bar.anchor_right = 0.5
	bot_bar.anchor_top = 1.0
	bot_bar.anchor_bottom = 1.0
	bot_bar.offset_left = -280
	bot_bar.offset_right = 280
	bot_bar.offset_top = -58
	bot_bar.offset_bottom = -10
	XianxiaTheme.apply_panel_variant(bot_bar, "dock")
	siege_hud_root.add_child(bot_bar)

	var b_row := HBoxContainer.new()
	b_row.alignment = BoxContainer.ALIGNMENT_CENTER
	b_row.add_theme_constant_override("separation", 12)
	bot_bar.add_child(b_row)

	_btn_thunder = Button.new()
	_btn_thunder.name = "BtnSiegeThunder"
	_btn_thunder.text = "⚡ 引雷/破阵符轰击"
	_btn_thunder.custom_minimum_size = Vector2(168, 32)
	XianxiaTheme.apply_compact_button_variant(_btn_thunder, "gold")
	_btn_thunder.pressed.connect(_on_cast_bombard)
	b_row.add_child(_btn_thunder)

	_btn_shield = Button.new()
	_btn_shield.name = "BtnSiegeShield"
	_btn_shield.text = "🛡 护体/回春金光"
	_btn_shield.custom_minimum_size = Vector2(160, 32)
	XianxiaTheme.apply_compact_button_variant(_btn_shield, "jade")
	_btn_shield.pressed.connect(_on_cast_shield)
	b_row.add_child(_btn_shield)

	_btn_charge = Button.new()
	_btn_charge.name = "BtnSiegeCharge"
	_btn_charge.text = "💥 全军冲锋强攻"
	_btn_charge.custom_minimum_size = Vector2(150, 32)
	XianxiaTheme.apply_compact_button_variant(_btn_charge, "cinnabar")
	_btn_charge.pressed.connect(_on_cast_charge)
	b_row.add_child(_btn_charge)

	# Outcome banner (hidden until victory or defeat)
	_outcome_banner = PanelContainer.new()
	_outcome_banner.visible = false
	_outcome_banner.anchor_left = 0.5
	_outcome_banner.anchor_right = 0.5
	_outcome_banner.anchor_top = 0.5
	_outcome_banner.anchor_bottom = 0.5
	_outcome_banner.offset_left = -240
	_outcome_banner.offset_right = 240
	_outcome_banner.offset_top = -88
	_outcome_banner.offset_bottom = 88
	XianxiaTheme.apply_panel_variant(_outcome_banner, "scroll")
	siege_hud_root.add_child(_outcome_banner)

	var ovb := VBoxContainer.new()
	ovb.alignment = BoxContainer.ALIGNMENT_CENTER
	ovb.add_theme_constant_override("separation", 12)
	_outcome_banner.add_child(ovb)

	_outcome_label = Label.new()
	_outcome_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outcome_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_label.add_theme_font_size_override("font_size", 15)
	_outcome_label.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
	ovb.add_child(_outcome_label)

	var btn_done := Button.new()
	btn_done.name = "BtnSiegeCompleteReturn"
	btn_done.text = "✦ 班师回朝（返回大世界）"
	btn_done.custom_minimum_size = Vector2(220, 34)
	XianxiaTheme.apply_compact_button_variant(btn_done, "gold")
	btn_done.pressed.connect(_on_exit_pressed)
	ovb.add_child(btn_done)


func _on_exit_pressed() -> void:
	exit_requested.emit()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs and gs.has_method("exit_siege_world"):
		gs.call("exit_siege_world")


func _grid_to_world(gx: float, gy: float) -> Vector2:
	return Vector2((gx - gy) * (TILE_W * 0.5), (gx + gy) * (TILE_H * 0.5))


func _world_to_grid(wpos: Vector2) -> Vector2:
	var hw: float = TILE_W * 0.5
	var hh: float = TILE_H * 0.5
	var gx: float = (wpos.x / hw + wpos.y / hh) * 0.5
	var gy: float = (wpos.y / hh - wpos.x / hw) * 0.5
	return Vector2(gx, gy)


func _get_sprite_tex(sprite_key: String) -> Texture2D:
	if _sprite_cache.has(sprite_key):
		return _sprite_cache[sprite_key]
	var path: String = "res://assets/sprites/%s.png" % sprite_key
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_sprite_cache[sprite_key] = tex
	return tex


func _rebuild_battlefield() -> void:
	for ch in _ground_node.get_children():
		ch.queue_free()
	for ch in _ysort_node.get_children():
		ch.queue_free()
	_ally_units.clear()
	_enemy_units.clear()
	_structures.clear()
	_float_texts.clear()
	_fx_beams.clear()
	_battle_over = false
	_victory = false
	_focus_struct_uid = -1
	_focus_enemy_uid = -1
	if _outcome_banner:
		_outcome_banner.visible = false

	_tiles = _siege_data.get("tiles", [])
	_map_size = int(_siege_data.get("map_size", 44))
	_rally_grid = Vector2(float(_map_size) * 0.5, 25.0)

	var biome: String = str(_siege_data.get("biome", "frontier_fort"))
	var biome_cn: String = "仙宗绝峰大阵" if biome == "immortal_sect_peak" else ("护城河大城" if biome == "grand_river_city" else "边城木栅堡垒")
	if _title_label:
		_title_label.text = "⚔ %s · %s" % [str(_siege_data.get("target_name", "敌城")), biome_cn]

	var gdraw := _SiegeGroundDrawer.new()
	gdraw.setup(_tiles, _map_size, TILE_W, TILE_H)
	_ground_node.add_child(gdraw)

	# Build destructible structures
	var raw_structs: Array = _siege_data.get("structures", [])
	for s_v in raw_structs:
		var s: Dictionary = (s_v as Dictionary).duplicate(true)
		var gx: float = float(s.get("gx", 20))
		var gy: float = float(s.get("gy", 20))
		var holder := Node2D.new()
		holder.position = _grid_to_world(gx, gy)
		_ysort_node.add_child(holder)

		var tex: Texture2D = _get_sprite_tex(str(s.get("sprite", "bldg_city_wall")))
		if tex != null:
			var sp := Sprite2D.new()
			sp.texture = tex
			sp.centered = true
			sp.offset = Vector2(0.0, -float(tex.get_height()) * 0.35)
			holder.add_child(sp)
			s["sprite_node"] = sp

		var bar := ColorRect.new()
		bar.color = Color(0.88, 0.28, 0.24, 0.92)
		bar.position = Vector2(-28, -56)
		bar.size = Vector2(56, 5)
		bar.visible = str(s.get("role", "")) != "decor"
		holder.add_child(bar)

		var lbl := Label.new()
		lbl.text = str(s.get("name", "建筑"))
		lbl.position = Vector2(-56, 12)
		lbl.custom_minimum_size = Vector2(112, 18)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.62) if str(s.get("role", "")) == "core" else Color(0.9, 0.9, 0.94))
		lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.07, 0.95))
		lbl.add_theme_constant_override("outline_size", 2)
		holder.add_child(lbl)

		s["node"] = holder
		s["hp_bar"] = bar
		_structures.append(s)

	# Build player units
	for a_v in (_siege_data.get("ally_units", []) as Array):
		var a: Dictionary = (a_v as Dictionary).duplicate(true)
		_spawn_combat_unit(a, true)

	# Build enemy defenders
	for e_v in (_siege_data.get("enemies", []) as Array):
		var e: Dictionary = (e_v as Dictionary).duplicate(true)
		_spawn_combat_unit(e, false)

	if _camera:
		_camera.position = _grid_to_world(float(_map_size) * 0.5, 25.0)
	_refresh_status_hud()


func _spawn_combat_unit(u: Dictionary, is_ally: bool) -> void:
	var holder := Node2D.new()
	holder.position = _grid_to_world(float(u.get("gx", 22.0)), float(u.get("gy", 30.0)))
	_ysort_node.add_child(holder)

	var anim := UnitAnimatorScript.new()
	var sh: String = str(u.get("sheet", "militia"))
	anim.scale = Vector2(0.88, 0.88) if not bool(u.get("is_boss", false)) else Vector2(1.06, 1.06)
	if anim.load_sheet(sh):
		anim.set_base("idle", Vector2(0, -1 if is_ally else 1))
	holder.add_child(anim)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.08, 0.08, 0.1, 0.85)
	bar_bg.position = Vector2(-20, -48)
	bar_bg.size = Vector2(40, 5)
	holder.add_child(bar_bg)

	var bar := ColorRect.new()
	bar.color = Color(0.28, 0.90, 0.52) if is_ally else Color(0.95, 0.30, 0.25)
	bar.position = Vector2(-20, -48)
	bar.size = Vector2(40, 5)
	holder.add_child(bar)

	var nlbl := Label.new()
	nlbl.text = str(u.get("name", "士卒"))
	nlbl.position = Vector2(-52, -62)
	nlbl.custom_minimum_size = Vector2(104, 14)
	nlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nlbl.add_theme_font_size_override("font_size", 9)
	nlbl.add_theme_color_override("font_color", Color(0.68, 0.98, 0.78) if is_ally else (Color(1.0, 0.58, 0.45) if bool(u.get("is_boss", false)) else Color(0.98, 0.80, 0.78)))
	nlbl.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06, 0.94))
	nlbl.add_theme_constant_override("outline_size", 2)
	holder.add_child(nlbl)

	u["node"] = holder
	u["anim"] = anim
	u["hp_bar"] = bar
	if is_ally:
		_ally_units.append(u)
	else:
		_enemy_units.append(u)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and _camera:
			var z: float = clampf(_camera.zoom.x * 1.12, 0.48, 1.55)
			_camera.zoom = Vector2(z, z)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and _camera:
			var z2: float = clampf(_camera.zoom.x * 0.89, 0.48, 1.55)
			_camera.zoom = Vector2(z2, z2)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mb.pressed
			_last_drag_pos = mb.position
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and not _battle_over:
			var world_p: Vector2 = get_global_mouse_position()
			_handle_tactical_click(world_p)
	elif event is InputEventMouseMotion and _dragging and _camera:
		var mm := event as InputEventMouseMotion
		var diff: Vector2 = mm.position - _last_drag_pos
		_last_drag_pos = mm.position
		_camera.position -= diff / _camera.zoom


func _handle_tactical_click(world_p: Vector2) -> void:
	# Check enemy unit click
	for e in _enemy_units:
		if float(e.get("hp", 0.0)) <= 0.0:
			continue
		var en: Node2D = e.get("node", null)
		if en and en.position.distance_to(world_p) <= 38.0:
			_focus_enemy_uid = int(e.get("uid", -1))
			_focus_struct_uid = -1
			_rally_grid = Vector2(float(e.get("gx", 22.0)), float(e.get("gy", 22.0)))
			_spawn_float_text(en.position + Vector2(0, -56), "⚔ 集火：%s" % str(e.get("name", "")), Color(1.0, 0.45, 0.35))
			return

	# Check enemy structure click
	for s in _structures:
		if float(s.get("hp", 0.0)) <= 0.0 or str(s.get("role", "")) == "decor":
			continue
		var sn: Node2D = s.get("node", null)
		if sn and sn.position.distance_to(world_p) <= 52.0:
			_focus_struct_uid = int(s.get("uid", -1))
			_focus_enemy_uid = -1
			_rally_grid = Vector2(float(s.get("gx", 22.0)), float(s.get("gy", 22.0)))
			_spawn_float_text(sn.position + Vector2(0, -56), "⚔ 强攻：%s" % str(s.get("name", "")), Color(1.0, 0.85, 0.38))
			return

	# Otherwise move rally point
	var g: Vector2 = _world_to_grid(world_p)
	_rally_grid = Vector2(clampf(g.x, 3.0, float(_map_size - 4)), clampf(g.y, 3.0, float(_map_size - 4)))
	_focus_enemy_uid = -1
	_focus_struct_uid = -1


func _process(delta: float) -> void:
	if _battle_over:
		_update_fx_only(delta)
		return
	if _charge_timer > 0.0:
		_charge_timer = maxf(0.0, _charge_timer - delta)
	if _charge_cd > 0.0:
		_charge_cd = maxf(0.0, _charge_cd - delta)

	_tick_allies(delta)
	_tick_enemies(delta)
	_tick_towers(delta)
	_update_fx_only(delta)
	_check_battle_end()
	_refresh_status_hud()


func _core_shielded() -> bool:
	for s in _structures:
		if bool(s.get("protects_core", false)) and float(s.get("hp", 0.0)) > 0.0:
			return true
	return false


func _is_tile_passable(gx: float, gy: float) -> bool:
	var ix: int = clampi(int(round(gx)), 0, _map_size - 1)
	var iy: int = clampi(int(round(gy)), 0, _map_size - 1)
	if ix < _tiles.size() and iy < (_tiles[ix] as Array).size():
		var t: int = int(_tiles[ix][iy])
		if t == 4 or t == 6:
			return false
	for s in _structures:
		if float(s.get("hp", 0.0)) <= 0.0:
			continue
		var r: String = str(s.get("role", ""))
		if r == "wall" or r == "gate":
			var dist: float = Vector2(gx - float(s.get("gx", 0)), gy - float(s.get("gy", 0))).length()
			if dist < 0.9:
				return false
	return true


func _pick_ally_target(a: Dictionary) -> Dictionary:
	var ax: float = float(a.get("gx", 22.0))
	var ay: float = float(a.get("gy", 30.0))

	if _focus_enemy_uid >= 0:
		for e in _enemy_units:
			if int(e.get("uid", -1)) == _focus_enemy_uid and float(e.get("hp", 0.0)) > 0.0:
				return {"kind": "enemy", "obj": e, "dist": Vector2(ax - float(e["gx"]), ay - float(e["gy"])).length()}
	if _focus_struct_uid >= 0:
		for s in _structures:
			if int(s.get("uid", -1)) == _focus_struct_uid and float(s.get("hp", 0.0)) > 0.0:
				return {"kind": "struct", "obj": s, "dist": Vector2(ax - float(s["gx"]), ay - float(s["gy"])).length()}

	# Priority: close enemies within 6 tiles -> gate -> array_pillar/tower -> core
	var best_e: Dictionary = {}
	var best_ed: float = 999.0
	for e in _enemy_units:
		if float(e.get("hp", 0.0)) <= 0.0:
			continue
		var d: float = Vector2(ax - float(e["gx"]), ay - float(e["gy"])).length()
		if d < best_ed:
			best_ed = d
			best_e = e
	if not best_e.is_empty() and best_ed <= 5.5:
		return {"kind": "enemy", "obj": best_e, "dist": best_ed}

	# Check gate blocking southern path if alive
	for s in _structures:
		if float(s.get("hp", 0.0)) <= 0.0:
			continue
		if str(s.get("role", "")) == "gate":
			return {"kind": "struct", "obj": s, "dist": Vector2(ax - float(s["gx"]), ay - float(s["gy"])).length()}

	# Otherwise array pillars first, then towers, then core
	for role_prio in ["array_pillar", "tower", "core"]:
		var best_s: Dictionary = {}
		var best_sd: float = 999.0
		for s in _structures:
			if float(s.get("hp", 0.0)) <= 0.0 or str(s.get("role", "")) != role_prio:
				continue
			var d: float = Vector2(ax - float(s["gx"]), ay - float(s["gy"])).length()
			if d < best_sd:
				best_sd = d
				best_s = s
		if not best_s.is_empty():
			return {"kind": "struct", "obj": best_s, "dist": best_sd}

	if not best_e.is_empty():
		return {"kind": "enemy", "obj": best_e, "dist": best_ed}
	return {}


func _tick_allies(delta: float) -> void:
	var spd_mult: float = 1.55 if _charge_timer > 0.0 else 1.0
	var atk_mult: float = 1.45 if _charge_timer > 0.0 else 1.0
	for a in _ally_units:
		if float(a.get("hp", 0.0)) <= 0.0:
			continue
		a["cd"] = maxf(0.0, float(a.get("cd", 0.0)) - delta * atk_mult)
		var tgt: Dictionary = _pick_ally_target(a)
		if tgt.is_empty():
			continue
		var obj: Dictionary = tgt["obj"]
		var tx: float = float(obj.get("gx", _rally_grid.x))
		var ty: float = float(obj.get("gy", _rally_grid.y))
		var dist: float = float(tgt["dist"])
		var rng_t: float = float(a.get("range_tiles", 2.0))
		var ax: float = float(a["gx"])
		var ay: float = float(a["gy"])
		var node: Node2D = a.get("node", null)
		var anim: AnimatedSprite2D = a.get("anim", null)

		if dist > rng_t:
			var step_dir: Vector2 = Vector2(tx - ax, ty - ay).normalized()
			var nx: float = ax + step_dir.x * float(a.get("speed", 3.2)) * spd_mult * delta
			var ny: float = ay + step_dir.y * float(a.get("speed", 3.2)) * spd_mult * delta
			if _is_tile_passable(nx, ny):
				a["gx"] = nx
				a["gy"] = ny
			elif _is_tile_passable(nx, ay):
				a["gx"] = nx
			elif _is_tile_passable(ax, ny):
				a["gy"] = ny
			else:
				# Guide toward center avenue / bridge at x = _map_size/2
				var bridge_x: float = float(_map_size) * 0.5 - 0.5
				var bx: float = ax + signf(bridge_x - ax) * 2.8 * spd_mult * delta
				if _is_tile_passable(bx, ay):
					a["gx"] = bx
			if node:
				node.position = _grid_to_world(float(a["gx"]), float(a["gy"]))
			if anim and anim.has_method("set_base"):
				anim.set_base("walk", Vector2(step_dir.x, step_dir.y))
		elif float(a["cd"]) <= 0.0:
			a["cd"] = 0.85
			if anim and anim.has_method("set_base"):
				anim.set_base("attack", Vector2(tx - ax, ty - ay).normalized())
			var raw_dmg: float = float(a.get("atk", 25.0)) * atk_mult
			if str(tgt["kind"]) == "struct":
				raw_dmg *= float(a.get("wall_mult", 1.15))
				_damage_structure(obj, raw_dmg, node.position if node else Vector2.ZERO)
			else:
				_damage_unit(obj, raw_dmg, node.position if node else Vector2.ZERO)
				if bool(a.get("aoe", false)):
					for other_e in _enemy_units:
						if other_e == obj or float(other_e.get("hp", 0.0)) <= 0.0:
							continue
						if Vector2(float(other_e["gx"]) - tx, float(other_e["gy"]) - ty).length() <= 2.2:
							_damage_unit(other_e, raw_dmg * 0.45, node.position if node else Vector2.ZERO)


func _tick_enemies(delta: float) -> void:
	for e in _enemy_units:
		if float(e.get("hp", 0.0)) <= 0.0:
			continue
		e["cd"] = maxf(0.0, float(e.get("cd", 0.0)) - delta)
		var ex: float = float(e["gx"])
		var ey: float = float(e["gy"])
		var best_a: Dictionary = {}
		var best_d: float = 999.0
		for a in _ally_units:
			if float(a.get("hp", 0.0)) <= 0.0:
				continue
			var d: float = Vector2(ex - float(a["gx"]), ey - float(a["gy"])).length()
			if d < best_d:
				best_d = d
				best_a = a
		if best_a.is_empty():
			continue
		var node: Node2D = e.get("node", null)
		var anim: AnimatedSprite2D = e.get("anim", null)
		var rng_t: float = float(e.get("range_tiles", 2.0))
		if best_d > rng_t and best_d <= 12.0:
			var sdir: Vector2 = Vector2(float(best_a["gx"]) - ex, float(best_a["gy"]) - ey).normalized()
			var nx: float = ex + sdir.x * float(e.get("speed", 2.4)) * delta
			var ny: float = ey + sdir.y * float(e.get("speed", 2.4)) * delta
			if _is_tile_passable(nx, ny):
				e["gx"] = nx
				e["gy"] = ny
			if node:
				node.position = _grid_to_world(float(e["gx"]), float(e["gy"]))
			if anim and anim.has_method("set_base"):
				anim.set_base("walk", sdir)
		elif best_d <= rng_t and float(e["cd"]) <= 0.0:
			e["cd"] = 1.05
			if anim and anim.has_method("set_base"):
				anim.set_base("attack", Vector2(float(best_a["gx"]) - ex, float(best_a["gy"]) - ey).normalized())
			_damage_unit(best_a, float(e.get("atk", 15.0)), node.position if node else Vector2.ZERO)


func _tick_towers(delta: float) -> void:
	for s in _structures:
		if float(s.get("hp", 0.0)) <= 0.0:
			continue
		var dmg: float = float(s.get("atk_dmg", 0.0))
		if dmg <= 0.0:
			continue
		s["atk_cd"] = maxf(0.0, float(s.get("atk_cd", 0.0)) - delta)
		if float(s["atk_cd"]) > 0.0:
			continue
		var sx: float = float(s.get("gx", 0))
		var sy: float = float(s.get("gy", 0))
		var rng_t: float = float(s.get("range_tiles", 7.0))
		var best_a: Dictionary = {}
		var best_d: float = 999.0
		for a in _ally_units:
			if float(a.get("hp", 0.0)) <= 0.0:
				continue
			var d: float = Vector2(sx - float(a["gx"]), sy - float(a["gy"])).length()
			if d <= rng_t and d < best_d:
				best_d = d
				best_a = a
		if not best_a.is_empty():
			s["atk_cd"] = 1.6
			var sn: Node2D = s.get("node", null)
			_damage_unit(best_a, dmg, sn.position if sn else Vector2.ZERO, Color(0.95, 0.68, 0.25))


func _damage_unit(u: Dictionary, dmg: float, from_pos: Vector2, beam_col: Color = Color(1.0, 0.88, 0.45)) -> void:
	u["hp"] = maxf(0.0, float(u.get("hp", 0.0)) - dmg)
	var bar: ColorRect = u.get("hp_bar", null)
	var max_hp: float = maxf(1.0, float(u.get("max_hp", 100.0)))
	if bar and is_instance_valid(bar):
		bar.size.x = 40.0 * clampf(float(u["hp"]) / max_hp, 0.0, 1.0)
	var node: Node2D = u.get("node", null)
	if node and is_instance_valid(node):
		if from_pos != Vector2.ZERO:
			_fx_beams.append({"from": from_pos + Vector2(0, -24), "to": node.position + Vector2(0, -20), "col": beam_col, "life": 0.16})
		_spawn_float_text(node.position + Vector2(0, -40), "-%d" % int(round(dmg)), beam_col)
		if float(u["hp"]) <= 0.0:
			node.visible = false


func _damage_structure(s: Dictionary, dmg: float, from_pos: Vector2) -> void:
	var final_dmg: float = dmg
	if str(s.get("role", "")) == "core" and _core_shielded():
		final_dmg *= 0.40
	s["hp"] = maxf(0.0, float(s.get("hp", 0.0)) - final_dmg)
	var bar: ColorRect = s.get("hp_bar", null)
	var max_hp: float = maxf(1.0, float(s.get("max_hp", 100.0)))
	if bar and is_instance_valid(bar):
		bar.size.x = 56.0 * clampf(float(s["hp"]) / max_hp, 0.0, 1.0)
	var node: Node2D = s.get("node", null)
	if node and is_instance_valid(node):
		if from_pos != Vector2.ZERO:
			_fx_beams.append({"from": from_pos + Vector2(0, -24), "to": node.position + Vector2(0, -26), "col": Color(1.0, 0.65, 0.25), "life": 0.18})
		_spawn_float_text(node.position + Vector2(0, -48), "-%d" % int(round(final_dmg)), Color(1.0, 0.72, 0.28))
		if float(s["hp"]) <= 0.0:
			var sp: Sprite2D = s.get("sprite_node", null)
			if sp:
				sp.modulate = Color(0.28, 0.24, 0.22, 0.45)
			if bar:
				bar.visible = false
			_spawn_float_text(node.position + Vector2(0, -64), "💥 已摧毁！", Color(1.0, 0.92, 0.42))


func _spawn_float_text(pos: Vector2, text_s: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = text_s
	lbl.position = pos - Vector2(45, 0)
	lbl.custom_minimum_size = Vector2(90, 18)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.04, 0.04, 0.06, 0.95))
	lbl.add_theme_constant_override("outline_size", 2)
	_fx_node.add_child(lbl)
	_float_texts.append({"node": lbl, "life": 0.75})


func _update_fx_only(delta: float) -> void:
	var keep_ft: Array[Dictionary] = []
	for ft in _float_texts:
		var l: float = float(ft["life"]) - delta
		var n: Label = ft["node"]
		if l > 0.0 and is_instance_valid(n):
			n.position.y -= 28.0 * delta
			n.modulate.a = clampf(l / 0.75, 0.0, 1.0)
			ft["life"] = l
			keep_ft.append(ft)
		elif is_instance_valid(n):
			n.queue_free()
	_float_texts = keep_ft

	var keep_bm: Array[Dictionary] = []
	for bm in _fx_beams:
		var bl: float = float(bm["life"]) - delta
		if bl > 0.0:
			bm["life"] = bl
			keep_bm.append(bm)
	_fx_beams = keep_bm
	if _fx_node and _fx_node.has_method("set_beams"):
		_fx_node.call("set_beams", _fx_beams)


func _on_cast_bombard() -> void:
	if _battle_over:
		return
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var used_key: String = ""
	var dmg: float = 160.0
	if int(gs.resources.get("talisman_breach", 0)) >= 1:
		used_key = "talisman_breach"
		dmg = 240.0
	elif int(gs.resources.get("talisman_thunder", 0)) >= 1:
		used_key = "talisman_thunder"
		dmg = 175.0
	if used_key.is_empty():
		_spawn_float_text(_grid_to_world(_rally_grid.x, _rally_grid.y), "引雷/破阵符不足！", Color(1.0, 0.4, 0.4))
		return
	gs.resources[used_key] = int(gs.resources[used_key]) - 1
	gs.resources_changed.emit(gs.resources)
	for s in _structures:
		if float(s.get("hp", 0.0)) > 0.0 and str(s.get("role", "")) != "decor":
			_damage_structure(s, dmg, Vector2.ZERO)
			var sn: Node2D = s.get("node", null)
			if sn:
				_fx_beams.append({"from": sn.position + Vector2(0, -260), "to": sn.position, "col": Color(0.55, 0.92, 1.0), "life": 0.35})
			break
	for e in _enemy_units:
		if float(e.get("hp", 0.0)) > 0.0:
			_damage_unit(e, dmg * 0.55, Vector2.ZERO, Color(0.55, 0.92, 1.0))


func _on_cast_shield() -> void:
	if _battle_over:
		return
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var used_key: String = ""
	var heal_amt: float = 110.0
	if int(gs.resources.get("talisman_heal", 0)) >= 1:
		used_key = "talisman_heal"
		heal_amt = 160.0
	elif int(gs.resources.get("talisman_guard", 0)) >= 1:
		used_key = "talisman_guard"
		heal_amt = 115.0
	if used_key.is_empty():
		_spawn_float_text(_grid_to_world(_rally_grid.x, _rally_grid.y), "护体/回春符不足！", Color(1.0, 0.4, 0.4))
		return
	gs.resources[used_key] = int(gs.resources[used_key]) - 1
	gs.resources_changed.emit(gs.resources)
	for a in _ally_units:
		if float(a.get("hp", 0.0)) > 0.0:
			a["hp"] = minf(float(a.get("max_hp", 200.0)), float(a["hp"]) + heal_amt)
			var bar: ColorRect = a.get("hp_bar", null)
			if bar and is_instance_valid(bar):
				bar.size.x = 40.0 * clampf(float(a["hp"]) / maxf(1.0, float(a["max_hp"])), 0.0, 1.0)
			var node: Node2D = a.get("node", null)
			if node:
				_spawn_float_text(node.position + Vector2(0, -52), "+%d 护佑" % int(heal_amt), Color(0.45, 0.98, 0.65))


func _on_cast_charge() -> void:
	if _battle_over or _charge_cd > 0.0:
		return
	_charge_timer = 6.0
	_charge_cd = 12.0
	for a in _ally_units:
		if float(a.get("hp", 0.0)) > 0.0:
			var n: Node2D = a.get("node", null)
			if n:
				_spawn_float_text(n.position + Vector2(0, -56), "💥 冲锋!", Color(1.0, 0.85, 0.35))


func _check_battle_end() -> void:
	var core_alive: bool = false
	for s in _structures:
		if str(s.get("role", "")) == "core" and float(s.get("hp", 0.0)) > 0.0:
			core_alive = true
			break
	if not core_alive:
		_battle_over = true
		_victory = true
		var gs: Node = get_node_or_null("/root/GameState")
		var msg: String = "攻城大捷！"
		if gs != null:
			var res: Dictionary = SiegeCampaignSystemScript.complete_live_siege_victory(gs, _siege_data)
			msg = str(res.get("message", msg))
		if _outcome_label and _outcome_banner:
			_outcome_label.text = "✦ 实景攻伐大胜！\n" + msg
			_outcome_banner.visible = true
		return

	var ally_alive: bool = false
	for a in _ally_units:
		if float(a.get("hp", 0.0)) > 0.0:
			ally_alive = true
			break
	if not ally_alive:
		_battle_over = true
		_victory = false
		if _outcome_label and _outcome_banner:
			_outcome_label.text = "全军力竭退走，请整军列装重甲/法宝后再来破阵！"
			_outcome_banner.visible = true


func _refresh_status_hud() -> void:
	if _status_label == null:
		return
	var ally_cnt: int = 0
	for a in _ally_units:
		if float(a.get("hp", 0.0)) > 0.0:
			ally_cnt += 1
	var enemy_cnt: int = 0
	for e in _enemy_units:
		if float(e.get("hp", 0.0)) > 0.0:
			enemy_cnt += 1
	var core_hp: float = 0.0
	var core_max: float = 1.0
	for s in _structures:
		if str(s.get("role", "")) == "core":
			core_hp = float(s.get("hp", 0.0))
			core_max = maxf(1.0, float(s.get("max_hp", 1.0)))
			break
	var shield_s: String = "（护山大阵护盾中）" if _core_shielded() else ""
	_status_label.text = "我军 %d | 敌军 %d | 核心中枢 %.0f/%.0f %s" % [ally_cnt, enemy_cnt, core_hp, core_max, shield_s]
	if _btn_charge:
		_btn_charge.disabled = _charge_cd > 0.0 or _battle_over
		_btn_charge.text = ("冲锋冷却 %.0fs" % _charge_cd) if _charge_cd > 0.0 else "💥 全军冲锋强攻"


class _SiegeGroundDrawer extends Node2D:
	const TILE_DIR := "res://assets/tiles/"
	var _tiles: Array = []
	var _size: int = 44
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
		var tex: Texture2D = load(path) as Texture2D if ResourceLoader.exists(path) else null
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
				var fname: String = "tile_grass.png" if ((gx + gy) % 2 == 0) else "tile_grass_1.png"
				var mod: Color = Color.WHITE
				match t:
					1: fname = "tile_road_stone.png"
					2: fname = "tile_road_brick.png"
					3: fname = "tile_road_spirit.png"
					4: fname = "tile_water.png" if ((gx + gy) % 2 == 0) else "tile_water_1.png"
					5:
						fname = "tile_road_stone.png"
						mod = Color(1.08, 1.02, 0.88)
					6:
						fname = "tile_rock.png" if ((gx + gy) % 2 == 0) else "tile_peak.png"
					8:
						fname = "tile_vein.png" if ((gx + gy) % 3 == 0) else "tile_road_spirit.png"
				var tex: Texture2D = _get_tile_tex(fname)
				if tex != null:
					draw_texture_rect(tex, Rect2(cx - hw, cy - hh, _tw, _th), false, mod)


class _SiegeFxOverlay extends Node2D:
	var _beams: Array[Dictionary] = []

	func set_beams(beams: Array[Dictionary]) -> void:
		_beams = beams
		queue_redraw()

	func _draw() -> void:
		for bm in _beams:
			draw_line(bm["from"], bm["to"], bm["col"], 3.0)
