extends PanelContainer

## 四族道统演化面板 (PanelEvolution) - 人妖魔魂实时占比、纯血T5 vs 双道T3、10大奇观一览

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _race_box: PanelContainer = $Margin/VBox/TopSplit/RaceBarsBox
@onready var _route_box: PanelContainer = $Margin/VBox/TopSplit/CurrentRouteBox
@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseEvo
@onready var _race_bars_vbox: VBoxContainer = $Margin/VBox/TopSplit/RaceBarsBox/Margin/BarsVBox
@onready var _current_route_vbox: VBoxContainer = $Margin/VBox/TopSplit/CurrentRouteBox/Margin/RouteVBox
@onready var _wonders_grid: GridContainer = $Margin/VBox/WondersScroll/WondersGrid


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "lacquer")
	XianxiaTheme.apply_panel_variant(_race_box, "card")
	XianxiaTheme.apply_panel_variant(_route_box, "card")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	GameState.dao_evolution_changed.connect(func(_info: Dictionary) -> void:
		if visible:
			refresh()
	)
	refresh()


func refresh() -> void:
	_refresh_race_bars()
	_refresh_current_route()
	_refresh_wonders_catalog()


func _refresh_race_bars() -> void:
	if _race_bars_vbox == null:
		return
	for c in _race_bars_vbox.get_children():
		_race_bars_vbox.remove_child(c)
		c.queue_free()

	var evo := GameState.dao_evolution
	var pcts: Dictionary = evo.get("percentages", {})
	for r_id in ["human", "yao", "demon", "ghost"]:
		var r_cfg: Dictionary = GameData.RACES.get(r_id, {})
		var pct := int(pcts.get(r_id, 0))
		var col: Color = XianxiaTheme.RACE_COLORS.get(r_id, XianxiaTheme.GOLD)

		var row := VBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 2)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s [%s] · %d%%" % [r_cfg.get("name", r_id), r_cfg.get("talent", ""), pct]
		lbl.add_theme_color_override("font_color", col)
		lbl.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl)

		var pb := ProgressBar.new()
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.min_value = 0
		pb.max_value = 100
		pb.value = pct
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 12)
		pb.add_theme_stylebox_override("fill", XianxiaTheme.make_box(col, col, 0, 2, 0, 0))
		row.add_child(pb)

		_race_bars_vbox.add_child(row)


func _refresh_current_route() -> void:
	if _current_route_vbox == null:
		return
	for c in _current_route_vbox.get_children():
		_current_route_vbox.remove_child(c)
		c.queue_free()

	var evo := GameState.dao_evolution
	var mode: String = evo.get("mode", "mortal")
	var badge_col := XianxiaTheme.GOLD_BRIGHT if mode == "pure_t5" else (XianxiaTheme.JADE if mode == "hybrid_t3" else XianxiaTheme.TEXT_SECONDARY)

	_add_route_line(String(evo.get("badge", "")), badge_col, 13)
	_add_route_line(String(evo.get("title", "")), XianxiaTheme.GOLD_BRIGHT, 16)
	_add_route_line("境界上限: " + String(evo.get("ceiling", "")), XianxiaTheme.TEXT_PRIMARY, 12)
	_add_route_line("奇观核心: " + String(evo.get("wonder", "")), XianxiaTheme.JADE, 12)
	_add_route_line("主力战阵: " + String(evo.get("army", "")), XianxiaTheme.AZURE, 12)
	_add_route_line("演化推演: " + String(evo.get("note", "")) + "\n规则：单一主族占比 ≥60% 可直冲纯血 T5 极道；双族 ≥32%/26% 可走双道合流 T3（锁死 T4/T5，可原地点化跨道建筑）。", XianxiaTheme.TEXT_SECONDARY, 12)


func _add_route_line(text: String, col: Color, fsize: int) -> void:
	var l := Label.new()
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", fsize)
	_current_route_vbox.add_child(l)


func _refresh_wonders_catalog() -> void:
	if _wonders_grid == null:
		return
	for c in _wonders_grid.get_children():
		_wonders_grid.remove_child(c)
		c.queue_free()

	var current_id: String = GameState.dao_evolution.get("id", "")
	var all_entries: Array[Dictionary] = []
	for k in ["human", "yao", "demon", "ghost"]:
		all_entries.append(GameData.PURE_DAO_MAP[k])
	for k in GameData.HYBRID_DAO_MAP.keys():
		all_entries.append(GameData.HYBRID_DAO_MAP[k])

	for item in all_entries:
		var is_cur: bool = (item.get("id", "") == current_id)
		var is_pure: bool = (item.get("tier_mode", "") == "pure_t5")
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(460, 108)
		XianxiaTheme.apply_panel_variant(card, "card")
		if is_cur:
			card.modulate = Color(1.12, 1.08, 0.96)

		var margin := MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 8)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 8)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 4)

		var t := Label.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.text = ("[当前] " if is_cur else "") + String(item.get("title", ""))
		t.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if is_pure else XianxiaTheme.JADE)
		t.add_theme_font_size_override("font_size", 13)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(t)

		var w := Label.new()
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w.text = "奇观: %s\n上限: %s\n特性: %s" % [item.get("wonder", ""), item.get("ceiling", ""), item.get("note", "")]
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		w.add_theme_font_size_override("font_size", 11)
		vb.add_child(w)

		margin.add_child(vb)
		card.add_child(margin)
		_wonders_grid.add_child(card)
