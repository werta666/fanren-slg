extends PanelContainer
class_name PanelWorldAtlas
## Nine-Provinces World Atlas, Real-Time Travel, Light-of-Time Teleport Waypoints, and Regional Merchant Trading UI.

const WorldAtlasDataScript := preload("res://scripts/data/world_atlas_data.gd")
const WorldTravelSystemScript := preload("res://scripts/systems/world_travel_system.gd")
const RegionTradeSystemScript := preload("res://scripts/systems/region_trade_system.gd")
const RegionAuctionSystemScript := preload("res://scripts/systems/region_auction_system.gd")
const RealmDataScript := preload("res://scripts/data/realm_data.gd")

const MAP_W: float = 520.0
const MAP_H: float = 500.0
const HOME_POS := Vector2(56.0, 248.0)

const RES_LABELS: Dictionary = {
	"silver": "银两",
	"spirit_stone": "灵石",
	"spirit_jade": "灵玉",
	"wood": "木材",
	"stone": "石料",
	"iron": "铁料",
	"coal": "煤炭",
	"grain": "灵谷",
	"herb": "草药",
	"pill": "丹药",
	"talisman_guard": "护体符",
	"talisman_thunder": "引雷符",
	"talisman_swift": "神行甲马符",
	"talisman_spirit": "聚灵引气符",
	"talisman_breach": "破阵穿城符",
	"talisman_heal": "回春净秽符",
	"talisman_soul": "镇魂伏魔符",
}

const REGION_MAP_OVERRIDES: Dictionary = {
	"town_qingxi": Vector2(0.30, 0.38),
	"post_jiuzhou_vein": Vector2(0.52, 0.16),
	"sect_taixu_fair": Vector2(0.82, 0.18),
	"town_chishi": Vector2(0.72, 0.36),
	"post_yunling": Vector2(0.46, 0.52),
	"sect_baicao_valley": Vector2(0.22, 0.68),
	"sect_qingyun_market": Vector2(0.34, 0.84),
	"post_hanjiang": Vector2(0.60, 0.84),
	"city_wangjiang": Vector2(0.82, 0.66),
}

var _selected_region_id: String = "town_qingxi"
var _selected_member_uids: Dictionary = {}
var _use_teleport_cb: CheckBox = null

var _era_banner: Label = null
var _map_bg: TextureRect = null
var _map_fog: ColorRect = null
var _fog_banner: PanelContainer = null
var _map_lines: Control = null
var _region_buttons: Dictionary = {}

var _detail_title: Label = null
var _detail_status_lbl: Label = null
var _detail_desc: Label = null
var _detail_meta: Label = null
var _btn_pay_entry: Button = null
var _btn_activate_tp: Button = null
var _btn_enter_town: Button = null
var _btn_siege_region: Button = null

var _member_grid: GridContainer = null
var _btn_dispatch: Button = null
var _travel_list_vbox: VBoxContainer = null
var _trade_list_vbox: VBoxContainer = null
var _auction_list_vbox: VBoxContainer = null
var _feedback_label: Label = null

var _built: bool = false


func _gs() -> Node:
	return get_node_or_null("/root/GameState")


func _ready() -> void:
	_build_ui()
	var gs: Node = _gs()
	if gs:
		if gs.has_signal("day_changed"):
			gs.day_changed.connect(func(_y: int, _m: int, _d: int, _s: String) -> void:
				if visible:
					refresh()
			)
		if gs.has_signal("era_changed"):
			gs.era_changed.connect(func(_e: int, _info: Dictionary) -> void:
				if visible:
					refresh()
			)
		if gs.has_signal("world_atlas_changed"):
			gs.connect("world_atlas_changed", func() -> void:
				if visible:
					refresh()
			)
	refresh()


func open_panel() -> void:
	visible = true
	refresh()


func _make_card_style(bg_col: Color, border_col: Color, radius: int = 8) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(1)
	st.set_corner_radius_all(radius)
	st.set_content_margin_all(10)
	return st


func _make_pin_style(bg_col: Color, border_col: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg_col
	st.border_color = border_col
	st.set_border_width_all(1)
	st.set_corner_radius_all(5)
	st.content_margin_left = 7
	st.content_margin_right = 7
	st.content_margin_top = 3
	st.content_margin_bottom = 3
	return st


func _build_ui() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(1060, 600)
	add_theme_stylebox_override("panel", _make_card_style(Color(0.06, 0.08, 0.11, 0.97), Color(0.76, 0.62, 0.34, 0.92), 10))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)

	var title := Label.new()
	title.text = "九州舆图 · 光阴传阵与行商"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.98, 0.90, 0.65))
	header.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	_era_banner = Label.new()
	_era_banner.add_theme_font_size_override("font_size", 13)
	header.add_child(_era_banner)

	var btn_close := Button.new()
	btn_close.text = "✕ 关闭"
	btn_close.custom_minimum_size = Vector2(76, 30)
	btn_close.pressed.connect(func() -> void: visible = false)
	header.add_child(btn_close)

	# Main split
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	root.add_child(split)

	# Left: Painted Xianxia Map Viewport
	var map_frame := PanelContainer.new()
	map_frame.custom_minimum_size = Vector2(MAP_W + 4, MAP_H + 4)
	var mf_style := _make_card_style(Color(0.04, 0.05, 0.07, 1.0), Color(0.68, 0.56, 0.32, 0.88), 8)
	mf_style.set_content_margin_all(2)
	map_frame.add_theme_stylebox_override("panel", mf_style)
	split.add_child(map_frame)

	var map_root := Control.new()
	map_root.custom_minimum_size = Vector2(MAP_W, MAP_H)
	map_root.clip_contents = true
	map_frame.add_child(map_root)

	_map_bg = TextureRect.new()
	_map_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var tex_path := "res://assets/ui/world_atlas_bg.png"
	if ResourceLoader.exists(tex_path):
		_map_bg.texture = load(tex_path) as Texture2D
	map_root.add_child(_map_bg)

	_map_lines = _AtlasLines.new()
	_map_lines.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_root.add_child(_map_lines)

	# Home Sect Pin
	var home_pin := PanelContainer.new()
	home_pin.position = Vector2(12, HOME_POS.y - 14.0)
	home_pin.add_theme_stylebox_override("panel", _make_pin_style(Color(0.08, 0.22, 0.16, 0.94), Color(0.45, 0.92, 0.65, 0.95)))
	map_root.add_child(home_pin)
	var home_lbl := Label.new()
	home_lbl.text = "⛰ 主山门"
	home_lbl.add_theme_font_size_override("font_size", 11)
	home_lbl.add_theme_color_override("font_color", Color(0.78, 1.0, 0.85))
	home_pin.add_child(home_lbl)

	# 9 Region Pins
	for reg in WorldAtlasDataScript.get_all_regions():
		var rid: String = str(reg.get("id", ""))
		var pos: Vector2 = REGION_MAP_OVERRIDES.get(rid, reg.get("map_pos", Vector2(0.5, 0.5)))
		var btn := Button.new()
		btn.text = str(reg.get("name", rid))
		btn.custom_minimum_size = Vector2(96, 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.position = Vector2(
			clampf(pos.x * MAP_W - 48.0, 96.0, MAP_W - 104.0),
			clampf(pos.y * MAP_H - 13.0, 14.0, MAP_H - 36.0)
		)
		btn.pressed.connect(func() -> void:
			_selected_region_id = rid
			refresh()
		)
		map_root.add_child(btn)
		_region_buttons[rid] = btn

	# Era-0 Fog-of-War Veil
	_map_fog = ColorRect.new()
	_map_fog.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_fog.color = Color(0.07, 0.08, 0.10, 0.62)
	_map_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_root.add_child(_map_fog)

	_fog_banner = PanelContainer.new()
	_fog_banner.position = Vector2(72, 204)
	_fog_banner.custom_minimum_size = Vector2(376, 86)
	_fog_banner.add_theme_stylebox_override("panel", _make_card_style(Color(0.08, 0.09, 0.12, 0.94), Color(0.55, 0.58, 0.64, 0.85), 8))
	map_root.add_child(_fog_banner)
	var fog_lbl := Label.new()
	fog_lbl.text = "🔒 纪元 0 · 山门瘴雾封谷\n晋升【阶段 1 · 城镇时代】后解锁九州舆图\n派人探索或通商后各地势力方会亮起"
	fog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fog_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fog_lbl.add_theme_font_size_override("font_size", 13)
	fog_lbl.add_theme_color_override("font_color", Color(0.84, 0.86, 0.90))
	_fog_banner.add_child(fog_lbl)

	# Right: Scrollable details + actions + dispatch + trade
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_scroll)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	right_scroll.add_child(right)

	# Region info card
	var info_card := PanelContainer.new()
	info_card.add_theme_stylebox_override("panel", _make_card_style(Color(0.09, 0.11, 0.15, 0.94), Color(0.32, 0.38, 0.46, 0.85), 8))
	right.add_child(info_card)
	var info_box := VBoxContainer.new()
	info_box.add_theme_constant_override("separation", 6)
	info_card.add_child(info_box)

	var title_row := HBoxContainer.new()
	info_box.add_child(title_row)
	_detail_title = Label.new()
	_detail_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_title.add_theme_font_size_override("font_size", 17)
	_detail_title.add_theme_color_override("font_color", Color(0.98, 0.88, 0.58))
	title_row.add_child(_detail_title)

	_detail_status_lbl = Label.new()
	_detail_status_lbl.add_theme_font_size_override("font_size", 12)
	title_row.add_child(_detail_status_lbl)

	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_font_size_override("font_size", 12)
	_detail_desc.add_theme_color_override("font_color", Color(0.84, 0.86, 0.90))
	info_box.add_child(_detail_desc)

	_detail_meta = Label.new()
	_detail_meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_meta.add_theme_font_size_override("font_size", 12)
	_detail_meta.add_theme_color_override("font_color", Color(0.65, 0.88, 0.96))
	info_box.add_child(_detail_meta)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 8)
	info_box.add_child(act_row)

	_btn_pay_entry = Button.new()
	_btn_pay_entry.text = "缴纳通行费"
	_btn_pay_entry.pressed.connect(_on_pay_entry)
	act_row.add_child(_btn_pay_entry)

	_btn_activate_tp = Button.new()
	_btn_activate_tp.text = "点亮光阴古传阵"
	_btn_activate_tp.pressed.connect(_on_activate_tp)
	act_row.add_child(_btn_activate_tp)

	_btn_enter_town = Button.new()
	_btn_enter_town.text = "✦ 进入实景城坊"
	_btn_enter_town.pressed.connect(_on_enter_town)
	act_row.add_child(_btn_enter_town)

	_btn_siege_region = Button.new()
	_btn_siege_region.name = "BtnAtlasSiege"
	_btn_siege_region.text = "⚔ 实景攻城/伐宗"
	_btn_siege_region.pressed.connect(func() -> void:
		var gs_s: Node = _gs()
		if gs_s == null:
			return
		var res: Dictionary = gs_s.enter_siege_world("atlas_town", _selected_region_id)
		_feedback_label.text = str(res.get("message", "大军已拔营攻城！"))
		if bool(res.get("ok", false)):
			visible = false
		refresh()
	)
	act_row.add_child(_btn_siege_region)

	# Dispatch card
	var disp_card := PanelContainer.new()
	disp_card.add_theme_stylebox_override("panel", _make_card_style(Color(0.09, 0.11, 0.15, 0.94), Color(0.32, 0.38, 0.46, 0.85), 8))
	right.add_child(disp_card)
	var disp_box := VBoxContainer.new()
	disp_box.add_theme_constant_override("separation", 6)
	disp_card.add_child(disp_box)

	var disp_hdr := HBoxContainer.new()
	disp_hdr.add_theme_constant_override("separation", 8)
	disp_box.add_child(disp_hdr)
	var disp_lbl := Label.new()
	disp_lbl.text = "派遣行商/探索队"
	disp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	disp_lbl.add_theme_font_size_override("font_size", 14)
	disp_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	disp_hdr.add_child(disp_lbl)

	_use_teleport_cb = CheckBox.new()
	_use_teleport_cb.text = "光阴传阵（1日直达）"
	disp_hdr.add_child(_use_teleport_cb)

	_btn_dispatch = Button.new()
	_btn_dispatch.text = "派遣出发"
	_btn_dispatch.custom_minimum_size = Vector2(90, 28)
	_btn_dispatch.pressed.connect(_on_dispatch)
	disp_hdr.add_child(_btn_dispatch)

	_member_grid = GridContainer.new()
	_member_grid.columns = 2
	_member_grid.add_theme_constant_override("h_separation", 10)
	_member_grid.add_theme_constant_override("v_separation", 4)
	disp_box.add_child(_member_grid)

	# Active travels card
	var tr_card := PanelContainer.new()
	tr_card.add_theme_stylebox_override("panel", _make_card_style(Color(0.09, 0.11, 0.15, 0.94), Color(0.32, 0.38, 0.46, 0.85), 8))
	right.add_child(tr_card)
	var tr_box := VBoxContainer.new()
	tr_box.add_theme_constant_override("separation", 4)
	tr_card.add_child(tr_box)

	var tr_lbl := Label.new()
	tr_lbl.text = "在外行商与队伍"
	tr_lbl.add_theme_font_size_override("font_size", 14)
	tr_lbl.add_theme_color_override("font_color", Color(0.75, 0.92, 0.98))
	tr_box.add_child(tr_lbl)

	_travel_list_vbox = VBoxContainer.new()
	tr_box.add_child(_travel_list_vbox)

	# Market card
	var mkt_card := PanelContainer.new()
	mkt_card.add_theme_stylebox_override("panel", _make_card_style(Color(0.09, 0.11, 0.15, 0.94), Color(0.32, 0.38, 0.46, 0.85), 8))
	right.add_child(mkt_card)
	var mkt_box := VBoxContainer.new()
	mkt_box.add_theme_constant_override("separation", 4)
	mkt_card.add_child(mkt_box)

	var mkt_lbl := Label.new()
	mkt_lbl.text = "坊市行商交易（需队伍抵达且已入城）"
	mkt_lbl.add_theme_font_size_override("font_size", 14)
	mkt_lbl.add_theme_color_override("font_color", Color(0.98, 0.82, 0.45))
	mkt_box.add_child(mkt_lbl)

	_trade_list_vbox = VBoxContainer.new()
	mkt_box.add_child(_trade_list_vbox)

	var auc_sep := HSeparator.new()
	mkt_box.add_child(auc_sep)
	var auc_lbl := Label.new()
	auc_lbl.text = "城内季度拍卖（需商队驻城或古传阵）"
	auc_lbl.add_theme_font_size_override("font_size", 13)
	auc_lbl.add_theme_color_override("font_color", Color(0.98, 0.85, 0.52))
	mkt_box.add_child(auc_lbl)
	_auction_list_vbox = VBoxContainer.new()
	_auction_list_vbox.add_theme_constant_override("separation", 3)
	mkt_box.add_child(_auction_list_vbox)

	_feedback_label = Label.new()
	_feedback_label.add_theme_font_size_override("font_size", 12)
	_feedback_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.5))
	root.add_child(_feedback_label)


func _fmt_cost(cost: Dictionary) -> String:
	if cost.is_empty():
		return "无"
	var parts: Array[String] = []
	for k in cost.keys():
		var cname: String = str(RES_LABELS.get(str(k), str(k)))
		parts.append("%s %s" % [cname, str(cost[k])])
	return "、".join(parts)


func _realm_cn(realm_id: String) -> String:
	var rinfo: Dictionary = RealmDataScript.get_realm(realm_id)
	return str(rinfo.get("name", "凡人"))


func refresh() -> void:
	var gs: Node = _gs()
	if not _built or gs == null:
		return
	var unlocked: bool = WorldTravelSystemScript.is_world_unlocked(gs)
	var has_pillar: bool = WorldTravelSystemScript.has_home_teleport_pillar(gs)

	if unlocked:
		var pillar_txt: String = "  |  ✦ 本山门光阴传阵柱加成：激活8折 · 传送半价" if has_pillar else ""
		_era_banner.text = "✦ 阶段 %d · 九州舆图已开放%s" % [int(gs.current_era), pillar_txt]
		_era_banner.add_theme_color_override("font_color", Color(0.45, 0.95, 0.65))
		_map_bg.modulate = Color(1.0, 1.0, 1.0, 1.0)
		_map_fog.visible = false
		_fog_banner.visible = false
	else:
		_era_banner.text = "🔒 阶段 0 封谷中（需晋升阶段 1：城镇）"
		_era_banner.add_theme_color_override("font_color", Color(0.72, 0.74, 0.78))
		_map_bg.modulate = Color(0.38, 0.40, 0.44, 0.72)
		_map_fog.visible = true
		_fog_banner.visible = true

	if _map_lines:
		_map_lines.queue_redraw()

	var reg: Dictionary = WorldAtlasDataScript.get_region(_selected_region_id)
	var state: Dictionary = gs.unlocked_regions.get(_selected_region_id, {})
	var reached: bool = bool(state.get("reached", false))
	var entry_paid: bool = bool(state.get("entered", false))
	var tp_active: bool = bool(state.get("teleport_active", false))

	# Update 9 region pins (Era 0 = grey/locked; Era 1+ = dim grey until reached/entered/teleport, then lit!)
	for rid in _region_buttons.keys():
		var b: Button = _region_buttons[rid]
		var rdata: Dictionary = WorldAtlasDataScript.get_region(rid)
		var rst: Dictionary = gs.unlocked_regions.get(rid, {})
		var r_tp: bool = bool(rst.get("teleport_active", false))
		var r_ent: bool = bool(rst.get("entered", false))
		var r_rch: bool = bool(rst.get("reached", false))
		var is_lit: bool = unlocked and (r_tp or r_ent or r_rch)
		var is_sel: bool = (rid == _selected_region_id) and unlocked

		var req_era: int = int(rdata.get("unlock_era", 1))
		var gm_free: bool = bool(gs.get("gm_full_map_unlocked"))
		var era_locked: bool = (not gm_free) and (req_era > int(gs.current_era))

		if not unlocked:
			b.text = "🔒 %s" % str(rdata.get("name", rid))
			b.disabled = true
			var st_lock := _make_pin_style(Color(0.14, 0.15, 0.18, 0.75), Color(0.32, 0.34, 0.38, 0.7))
			b.add_theme_stylebox_override("normal", st_lock)
			b.add_theme_stylebox_override("disabled", st_lock)
			b.add_theme_color_override("font_disabled_color", Color(0.55, 0.57, 0.62))
		elif era_locked:
			b.disabled = false
			b.text = "🔒 阶段%d %s" % [req_era, str(rdata.get("name", rid))]
			var st_era := _make_pin_style(Color(0.14, 0.15, 0.18, 0.82), Color(0.82, 0.72, 0.44, 0.95) if is_sel else Color(0.36, 0.39, 0.44, 0.75))
			b.add_theme_stylebox_override("normal", st_era)
			b.add_theme_stylebox_override("hover", st_era)
			b.add_theme_color_override("font_color", Color(0.62, 0.64, 0.68))
		else:
			b.disabled = false
			if r_tp:
				b.text = "✦ %s" % str(rdata.get("name", rid))
				var st_tp := _make_pin_style(Color(0.08, 0.25, 0.30, 0.96), Color(0.42, 0.94, 1.0, 1.0) if is_sel else Color(0.32, 0.78, 0.88, 0.9))
				b.add_theme_stylebox_override("normal", st_tp)
				b.add_theme_stylebox_override("hover", st_tp)
				b.add_theme_color_override("font_color", Color(0.82, 0.98, 1.0))
			elif is_lit:
				b.text = "✓ %s" % str(rdata.get("name", rid))
				var st_lit := _make_pin_style(Color(0.22, 0.18, 0.09, 0.95), Color(0.98, 0.85, 0.42, 1.0) if is_sel else Color(0.80, 0.68, 0.34, 0.9))
				b.add_theme_stylebox_override("normal", st_lit)
				b.add_theme_stylebox_override("hover", st_lit)
				b.add_theme_color_override("font_color", Color(0.98, 0.90, 0.62))
			else:
				b.text = "◇ %s" % str(rdata.get("name", rid))
				var st_dim := _make_pin_style(Color(0.14, 0.16, 0.19, 0.84), Color(0.82, 0.72, 0.44, 0.95) if is_sel else Color(0.36, 0.39, 0.44, 0.75))
				b.add_theme_stylebox_override("normal", st_dim)
				b.add_theme_stylebox_override("hover", st_dim)
				b.add_theme_color_override("font_color", Color(0.68, 0.71, 0.76))

	var dist: int = int(reg.get("distance_li", 100))
	var foot_days: int = WorldTravelSystemScript.estimate_travel_days(reg, [], false, tp_active)
	var tp_days: int = WorldTravelSystemScript.estimate_travel_days(reg, [], true, true)
	var t_label: String = str(reg.get("type_label", "九州据点"))
	_detail_title.text = "%s（%s · %d里）" % [str(reg.get("name", "")), t_label, dist]

	var req_era: int = int(reg.get("unlock_era", 1))
	var gm_free_sel: bool = bool(gs.get("gm_full_map_unlocked"))
	var era_locked: bool = (not gm_free_sel) and (req_era > int(gs.current_era))
	if not unlocked:
		_detail_status_lbl.text = "🔒 阶段0未解锁"
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.68, 0.70, 0.75))
	elif era_locked:
		_detail_status_lbl.text = "🔒 需晋升至阶段%d方可前往" % req_era
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.92, 0.65, 0.45))
	elif tp_active:
		_detail_status_lbl.text = "✦ 传阵已亮（1日通达）"
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.42, 0.95, 1.0))
	elif entry_paid:
		_detail_status_lbl.text = "✓ 已入城通商"
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.55, 0.92, 0.65))
	elif reached:
		_detail_status_lbl.text = "⚑ 队伍已抵达（可入城）"
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.98, 0.85, 0.45))
	else:
		_detail_status_lbl.text = "◇ 未探明（派人前往后亮起）"
		_detail_status_lbl.add_theme_color_override("font_color", Color(0.68, 0.72, 0.78))

	_detail_desc.text = str(reg.get("desc", ""))
	_detail_meta.text = "路途：%d天（传阵：%d天） | 入城费：%s | 点亮传阵：%s" % [
		foot_days, tp_days,
		_fmt_cost(reg.get("entry_cost", {})),
		_fmt_cost(reg.get("teleport_cost", {})),
	]

	_btn_pay_entry.disabled = not unlocked or era_locked or entry_paid
	_btn_pay_entry.text = "✓ 已缴纳通行" if entry_paid else "缴纳通行费"
	_btn_activate_tp.disabled = not unlocked or era_locked or not entry_paid or tp_active
	_btn_activate_tp.text = "✦ 传阵已点亮" if tp_active else "点亮光阴古传阵"
	_btn_enter_town.disabled = not unlocked or era_locked or not entry_paid
	if _btn_siege_region:
		var atlas_conq: bool = gs.conquered_targets is Dictionary and gs.conquered_targets.has("atlas_town:" + _selected_region_id)
		_btn_siege_region.disabled = atlas_conq or not unlocked
		_btn_siege_region.text = "✓ 已攻占进贡" if atlas_conq else ("⚔ 发兵打宗门" if str(reg.get("category", "")) == "sect" else "⚔ 发兵攻城")
	_use_teleport_cb.disabled = not tp_active or era_locked
	if not tp_active or era_locked:
		_use_teleport_cb.button_pressed = false
	_btn_dispatch.disabled = not unlocked or era_locked
	if era_locked:
		var lock_msg: String = "需晋升至阶段%d方可前往" % req_era
		_btn_dispatch.text = lock_msg
		_btn_dispatch.tooltip_text = lock_msg
	else:
		_btn_dispatch.text = "派遣出发"
		_btn_dispatch.tooltip_text = ""

	# Rebuild available members list (compact 2-col grid)
	for c in _member_grid.get_children():
		c.queue_free()
	var shown: int = 0
	for r in gs.residents:
		if bool(r.get("away_on_region", false)) or bool(r.get("away_on_expedition", false)):
			continue
		if not str(r.get("role", "")) in ["disciple", "cultivator", "elder", "merchant"] and int(r.get("realm_idx", 0)) <= 0 and shown >= 6:
			continue
		var uid: int = int(r.get("uid", 0))
		var cb := CheckBox.new()
		cb.text = "%s（%s）" % [str(r.get("name", "门人")), _realm_cn(str(r.get("realm", "mortal")))]
		cb.add_theme_font_size_override("font_size", 12)
		cb.add_theme_color_override("font_color", Color(0.88, 0.90, 0.94))
		cb.custom_minimum_size = Vector2(210, 26)
		cb.button_pressed = bool(_selected_member_uids.get(uid, false))
		cb.disabled = not unlocked or era_locked
		cb.toggled.connect(func(on: bool) -> void:
			_selected_member_uids[uid] = on
		)
		_member_grid.add_child(cb)
		shown += 1
		if shown >= 8:
			break
	if shown == 0:
		var none_lbl := Label.new()
		none_lbl.text = "暂无空闲门人可派遣。"
		none_lbl.add_theme_color_override("font_color", Color(0.68, 0.70, 0.75))
		_member_grid.add_child(none_lbl)

	# Rebuild active travels
	for c in _travel_list_vbox.get_children():
		c.queue_free()
	if gs.active_travels.is_empty():
		var emp := Label.new()
		emp.text = "当前无在外行商队伍。"
		emp.add_theme_font_size_override("font_size", 12)
		emp.add_theme_color_override("font_color", Color(0.62, 0.65, 0.70))
		_travel_list_vbox.add_child(emp)
	else:
		for tr in gs.active_travels:
			var row := HBoxContainer.new()
			var r_info: Dictionary = WorldAtlasDataScript.get_region(str(tr.get("region_id", "")))
			var st: String = str(tr.get("status", "traveling"))
			var dir_s: String = str(tr.get("direction", "outbound"))
			var st_txt: String = "已抵达" if st == "arrived" else ("返程中（剩%d天）" % int(tr.get("days_left", 0)) if dir_s == "return" else "前往中（剩%d天）" % int(tr.get("days_left", 0)))
			var lbl := Label.new()
			lbl.text = "%s · %d人 · %s" % [str(r_info.get("name", "")), (tr.get("member_uids", []) as Array).size(), st_txt]
			lbl.add_theme_font_size_override("font_size", 12)
			lbl.add_theme_color_override("font_color", Color(0.86, 0.90, 0.95))
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl)
			if st == "arrived":
				var tid: int = int(tr.get("uid", 0))
				var rbtn := Button.new()
				rbtn.text = "召回"
				rbtn.pressed.connect(func() -> void:
					var res: Dictionary = gs.recall_world_travel(tid)
					_feedback_label.text = str(res.get("message", ""))
					refresh()
				)
				row.add_child(rbtn)
			_travel_list_vbox.add_child(row)

	# Rebuild trade market
	for c in _trade_list_vbox.get_children():
		c.queue_free()
	var can_trade: bool = unlocked and entry_paid and (RegionTradeSystemScript.has_arrived_merchant_at(gs, _selected_region_id) or tp_active)
	var mkt: Dictionary = RegionTradeSystemScript.get_region_market(gs, _selected_region_id)
	for gid in mkt.keys():
		var it: Dictionary = mkt[gid]
		var row := HBoxContainer.new()
		var tag: String = "【特产】" if bool(it.get("is_specialty", false)) else ("【紧缺】" if bool(it.get("is_demand", false)) else "")
		var lbl := Label.new()
		lbl.text = "%s%s | 买:%d银  卖:%d银" % [
			str(it.get("name", gid)),
			tag,
			int(it.get("buy_silver", 10)),
			int(it.get("sell_silver", 10)),
		]
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.88, 0.65) if bool(it.get("is_specialty", false)) else Color(0.84, 0.87, 0.92))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var b_btn := Button.new()
		b_btn.text = "买10"
		b_btn.disabled = not can_trade
		b_btn.pressed.connect(func() -> void:
			var res: Dictionary = gs.trade_with_region(_selected_region_id, gid, "buy", 10)
			_feedback_label.text = str(res.get("message", ""))
			refresh()
		)
		row.add_child(b_btn)
		var s_btn := Button.new()
		s_btn.text = "卖10"
		s_btn.disabled = not can_trade
		s_btn.pressed.connect(func() -> void:
			var res: Dictionary = gs.trade_with_region(_selected_region_id, gid, "sell", 10)
			_feedback_label.text = str(res.get("message", ""))
			refresh()
		)
		row.add_child(s_btn)
		_trade_list_vbox.add_child(row)

	if _auction_list_vbox:
		for c in _auction_list_vbox.get_children():
			c.queue_free()
		var lots: Array[Dictionary] = RegionAuctionSystemScript.get_or_refresh_auction(gs, _selected_region_id)
		for lot in lots:
			var lot_id := str(lot.get("lot_id", lot.get("uid", "")))
			var sold := bool(lot.get("sold", false))
			var arow := HBoxContainer.new()
			var albl := Label.new()
			albl.text = "%s | %s" % [str(lot.get("name", lot_id)), _fmt_cost(lot.get("cost", {}))]
			albl.tooltip_text = str(lot.get("desc", ""))
			albl.add_theme_font_size_override("font_size", 12)
			albl.add_theme_color_override("font_color", Color(0.62, 0.65, 0.72) if sold else Color(0.96, 0.88, 0.62))
			albl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			arow.add_child(albl)
			var abtn := Button.new()
			abtn.text = "已拍出" if sold else "竞拍"
			abtn.disabled = sold or not can_trade
			abtn.pressed.connect(func() -> void:
				var res: Variant = gs.call("bid_region_auction", _selected_region_id, lot_id) if gs.has_method("bid_region_auction") else {}
				if res is Dictionary:
					_feedback_label.text = str(res.get("message", ""))
				refresh()
			)
			arow.add_child(abtn)
			_auction_list_vbox.add_child(arow)


func _on_pay_entry() -> void:
	var gs: Node = _gs()
	if gs == null:
		return
	var res: Dictionary = gs.pay_region_entry(_selected_region_id)
	_feedback_label.text = str(res.get("message", ""))
	refresh()


func _on_activate_tp() -> void:
	var gs: Node = _gs()
	if gs == null:
		return
	var res: Dictionary = gs.activate_region_teleport(_selected_region_id)
	_feedback_label.text = str(res.get("message", ""))
	refresh()


func _on_enter_town() -> void:
	var gs: Node = _gs()
	if gs == null:
		return
	var ok: bool = gs.enter_region_town(_selected_region_id)
	if ok:
		visible = false


func _on_dispatch() -> void:
	var gs: Node = _gs()
	if gs == null:
		return
	var uids: Array[int] = []
	for k in _selected_member_uids.keys():
		if bool(_selected_member_uids[k]):
			uids.append(int(k))
	var res: Dictionary = gs.dispatch_world_travel(_selected_region_id, uids, _use_teleport_cb.button_pressed)
	_feedback_label.text = str(res.get("message", ""))
	_selected_member_uids.clear()
	refresh()


class _AtlasLines extends Control:
	func _draw() -> void:
		var gs: Node = get_node_or_null("/root/GameState")
		var unlocked: bool = gs != null and WorldTravelSystemScript.is_world_unlocked(gs)
		var region_pts: Dictionary = {}
		for reg in WorldAtlasDataScript.get_all_regions():
			var rid: String = str(reg.get("id", ""))
			var pos: Vector2 = REGION_MAP_OVERRIDES.get(rid, reg.get("map_pos", Vector2(0.5, 0.5)))
			var pt := Vector2(
				clampf(pos.x * MAP_W, 96.0, MAP_W - 56.0),
				clampf(pos.y * MAP_H, 24.0, MAP_H - 24.0)
			)
			region_pts[rid] = pt
			var st: Dictionary = gs.unlocked_regions.get(rid, {}) if gs else {}
			var tp: bool = unlocked and bool(st.get("teleport_active", false))
			var lit: bool = unlocked and (tp or bool(st.get("entered", false)) or bool(st.get("reached", false)))
			var col := Color(0.35, 0.92, 1.0, 0.85) if tp else (Color(0.95, 0.82, 0.42, 0.72) if lit else Color(0.55, 0.58, 0.65, 0.25))
			draw_line(HOME_POS, pt, col, 2.2 if tp else (1.8 if lit else 1.0), true)

		if unlocked and gs != null:
			for tr in gs.active_travels:
				var rid: String = str(tr.get("region_id", ""))
				if not region_pts.has(rid):
					continue
				var pt: Vector2 = region_pts[rid]
				var status: String = str(tr.get("status", "traveling"))
				if status == "arrived":
					var badge_pos: Vector2 = pt + Vector2(0.0, -14.0)
					draw_circle(badge_pos, 6.0, Color(0.30, 0.96, 0.58, 0.38))
					draw_circle(badge_pos, 3.8, Color(0.45, 1.0, 0.70, 0.98))
					draw_arc(badge_pos, 4.4, 0.0, TAU, 16, Color(1.0, 0.98, 0.82, 0.95), 1.2, true)
				else:
					var days_left: int = int(tr.get("days_left", 0))
					var total_days: int = maxi(1, int(tr.get("total_days", 1)))
					var progress: float = clampf(1.0 - float(days_left) / float(total_days), 0.0, 1.0)
					if str(tr.get("direction", "outbound")) == "return":
						progress = 1.0 - progress
					var caravan_pos: Vector2 = HOME_POS.lerp(pt, progress)
					draw_circle(caravan_pos, 7.5, Color(1.0, 0.84, 0.28, 0.38))
					draw_circle(caravan_pos, 4.5, Color(1.0, 0.86, 0.32, 1.0))
					draw_arc(caravan_pos, 4.8, 0.0, TAU, 16, Color(0.20, 0.14, 0.04, 0.95), 1.3, true)
