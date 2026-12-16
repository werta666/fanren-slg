extends PanelContainer

## 天道卡牌与三维羁绊面板 (PanelCards)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _right_pane: PanelContainer = $Margin/VBox/BodySplit/RightPane
@onready var _btn_pray: Button = $Margin/VBox/Header/BtnPrayCard
@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseCards
@onready var _cost_filter_box: HBoxContainer = $Margin/VBox/FilterRow/CostFilters
@onready var _camp_filter_box: HBoxContainer = $Margin/VBox/FilterRow/CampFilters
@onready var _deck_slots_flow: GridContainer = $Margin/VBox/BodySplit/LeftPane/DeckSlotsGrid
@onready var _lbl_deck_count: Label = $Margin/VBox/BodySplit/LeftPane/DeckTitleRow/LblDeckCount
@onready var _cards_grid: GridContainer = $Margin/VBox/BodySplit/LeftPane/CardsScroll/CardsGrid
@onready var _synergy_vbox: VBoxContainer = $Margin/VBox/BodySplit/RightPane/SynergyScroll/SynergyVBox

var _cost_filter: int = -1
var _camp_filter: String = "all"
var _icon_cache: Dictionary = {}
var _last_refresh_ym: int = -1


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "scroll")
	XianxiaTheme.apply_panel_variant(_right_pane, "card")
	XianxiaTheme.apply_button_variant(_btn_pray, "gold")
	XianxiaTheme.set_btn_icon(_btn_pray, "ui_tab_cards")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	if _btn_pray:
		_btn_pray.pressed.connect(_on_pray_pressed)
	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	_build_filter_buttons()
	GameState.deck_changed.connect(func(_o: Array, _e: Array, _s: Dictionary) -> void:
		if visible:
			refresh()
	)
	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		if visible:
			_update_pray_button()
	)
	GameState.calendar_changed.connect(func(y: int, m: int, _s: String, _p: float) -> void:
		var ym := y * 100 + m
		if visible and ym != _last_refresh_ym:
			_last_refresh_ym = ym
			_refresh_card_pool()
	)
	refresh()


func _build_filter_buttons() -> void:
	if _cost_filter_box:
		for c in _cost_filter_box.get_children():
			c.queue_free()
		for item in [{"v": -1, "t": "全费"}, {"v": 1, "t": "1费"}, {"v": 2, "t": "2费"}, {"v": 3, "t": "3费"}, {"v": 4, "t": "4费"}, {"v": 5, "t": "5费"}]:
			var b := Button.new()
			b.text = item.t
			b.custom_minimum_size = Vector2(46, 28)
			var val: int = item.v
			b.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				_cost_filter = val
				refresh()
			)
			_cost_filter_box.add_child(b)

	if _camp_filter_box:
		for c in _camp_filter_box.get_children():
			c.queue_free()
		for camp in ["all", "凡俗", "人族", "妖族", "古魔", "魂族"]:
			var b := Button.new()
			b.text = "全宗" if camp == "all" else camp
			b.custom_minimum_size = Vector2(50, 28)
			var c_val: String = camp
			b.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				_camp_filter = c_val
				refresh()
			)
			_camp_filter_box.add_child(b)


func _on_pray_pressed() -> void:
	var drawn := GameState.pray_draw_card(false)
	if not drawn.is_empty():
		refresh()


func _update_pray_button() -> void:
	if _btn_pray == null:
		return
	if GameState.current_era >= 2:
		if GameState.village_route == "mortal_town" and float(GameState.resources.get("spirit_stone", 0.0)) < 40.0:
			_btn_pray.text = "祈天抽卡 (120银两)"
			_btn_pray.disabled = not GameState.can_afford({"silver": 120})
		else:
			_btn_pray.text = "祈天抽卡 (40灵石)"
			_btn_pray.disabled = not GameState.can_afford({"spirit_stone": 40})
	elif GameState.current_era == 1:
		_btn_pray.text = "纯随机抽卡 (50银两)"
		_btn_pray.disabled = not GameState.can_afford({"silver": 50})
	else:
		_btn_pray.text = "纯随机祈缘 (30银两)"
		_btn_pray.disabled = not GameState.can_afford({"silver": 30})


func refresh() -> void:
	_update_pray_button()
	_refresh_deck_slots()
	_refresh_card_pool()
	_refresh_synergy_panel()


func _refresh_deck_slots() -> void:
	if _deck_slots_flow == null:
		return
	for c in _deck_slots_flow.get_children():
		_deck_slots_flow.remove_child(c)
		c.queue_free()

	var equipped := GameState.equipped_card_ids
	if _lbl_deck_count:
		_lbl_deck_count.text = "已装备道统牌组 (%d / %d)" % [equipped.size(), GameState.MAX_EQUIPPED_CARDS]

	for i in range(GameState.MAX_EQUIPPED_CARDS):
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(170, 34)
		slot_btn.clip_text = true
		if i < equipped.size():
			var cid: String = equipped[i]
			var card := GameData.get_card(cid)
			slot_btn.text = "[%d费] %s" % [int(card.get("cost", 1)), card.get("name", cid)]
			XianxiaTheme.apply_button_variant(slot_btn, "gold")
			slot_btn.pressed.connect(func() -> void:
				GameState.toggle_equip_card(cid)
			)
		else:
			slot_btn.text = "空牌槽 %d" % (i + 1)
			slot_btn.disabled = true
			XianxiaTheme.apply_button_variant(slot_btn, "slate")
		_deck_slots_flow.add_child(slot_btn)


func _refresh_card_pool() -> void:
	if _cards_grid == null:
		return
	_last_refresh_ym = GameState.year * 100 + GameState.month
	for c in _cards_grid.get_children():
		_cards_grid.remove_child(c)
		c.queue_free()

	var cards := GameData.get_cards_filtered(_cost_filter, _camp_filter)
	for card in cards:
		_cards_grid.add_child(_create_card_item(card))


func _create_card_item(card: Dictionary) -> Control:
	var cid: String = card.get("id", "")
	var owned := GameState.owned_card_ids.has(cid)
	var equipped := GameState.equipped_card_ids.has(cid)
	var race_key: String = card.get("race", "mortal")
	var accent: Color = XianxiaTheme.RACE_COLORS.get(race_key, XianxiaTheme.GOLD_DIM)

	var panel := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(panel, "card")
	if not owned:
		panel.modulate = Color(0.46, 0.40, 0.32, 0.92)
	elif equipped:
		panel.modulate = Color(1.0, 0.94, 0.80)
	panel.custom_minimum_size = Vector2(340, 0)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)

	var tex_rect := TextureRect.new()
	tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex_rect.custom_minimum_size = Vector2(32, 32)
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.texture = _load_icon(card.get("icon", "icon_card_sword"))
	tex_rect.modulate = Color.WHITE if owned else Color(0.38, 0.32, 0.25)
	hb.add_child(tex_rect)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 2)

	var head := HBoxContainer.new()
	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "[%d费] %s" % [int(card.get("cost", 1)), card.get("name", "")]
	title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if equipped else (XianxiaTheme.TEXT_PRIMARY if owned else XianxiaTheme.TEXT_MUTED))
	title.add_theme_font_size_override("font_size", 13)
	head.add_child(title)

	var kind_key := String(card.get("card_kind", "building"))
	var kind_label := String({"tech": "科技卡", "blueprint": "图谱卡", "opportunity": "机缘卡"}.get(kind_key, "建筑卡"))
	var kind_col := XianxiaTheme.AZURE if kind_key == "tech" else (XianxiaTheme.GOLD_BRIGHT if kind_key == "blueprint" else (XianxiaTheme.JADE if kind_key == "opportunity" else accent))

	var tag := Label.new()
	tag.text = "[%s] %s·%s" % [kind_label, card.get("camp", ""), card.get("elem", "")]
	tag.add_theme_color_override("font_color", kind_col)
	tag.add_theme_font_size_override("font_size", 11)
	head.add_child(tag)
	vb.add_child(head)

	var dao_str := " / ".join(card.get("dao", []))
	var eff := Label.new()
	var dec_txt := ""
	if card.has("active_decree"):
		var dec: Dictionary = card.get("active_decree", {})
		dec_txt = "\n[政令·%s] %s" % [String(dec.get("name", "神通")), String(dec.get("desc", ""))]
	eff.text = "道统:%s | %s%s" % [dao_str, card.get("effect", ""), dec_txt]
	eff.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eff.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY if owned else XianxiaTheme.TEXT_MUTED)
	eff.add_theme_font_size_override("font_size", 11)
	vb.add_child(eff)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 4)
	var status_lbl := Label.new()
	status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_lbl.text = "战力+%d" % int(card.get("power_bonus", 0))
	status_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
	status_lbl.add_theme_font_size_override("font_size", 11)
	action_row.add_child(status_lbl)

	if equipped and card.has("active_decree"):
		var dec: Dictionary = card.get("active_decree", {})
		var cd_left := int(GameState.card_decree_cooldowns.get(cid, 0))
		var btn_decree := Button.new()
		btn_decree.name = "BtnDecree_" + cid
		btn_decree.custom_minimum_size = Vector2(104, 28)
		btn_decree.add_theme_font_size_override("font_size", 11)
		btn_decree.text = "施展天道神通" if cd_left <= 0 else ("冷却 %d月" % cd_left)
		btn_decree.disabled = cd_left > 0
		btn_decree.tooltip_text = "%s：%s" % [String(dec.get("name", "天道神通")), String(dec.get("desc", ""))]
		XianxiaTheme.apply_compact_button_variant(btn_decree, "gold" if cd_left <= 0 else "slate")
		var cid_d := cid
		btn_decree.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			GameState.cast_card_decree(cid_d)
			call_deferred("refresh")
		)
		action_row.add_child(btn_decree)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(78, 28)
	if not owned:
		btn.text = "未持有"
		btn.disabled = true
		XianxiaTheme.apply_button_variant(btn, "slate")
	elif equipped:
		btn.text = "卸下"
		XianxiaTheme.apply_button_variant(btn, "gold")
		btn.pressed.connect(func() -> void: GameState.toggle_equip_card(cid))
	else:
		btn.text = "装备"
		XianxiaTheme.apply_button_variant(btn, "jade")
		btn.pressed.connect(func() -> void: GameState.toggle_equip_card(cid))
	action_row.add_child(btn)
	vb.add_child(action_row)

	hb.add_child(vb)
	panel.add_child(hb)
	return panel


func _refresh_synergy_panel() -> void:
	if _synergy_vbox == null:
		return
	for c in _synergy_vbox.get_children():
		c.queue_free()

	var syn := GameState.synergy_state
	_add_syn_header("【四族纯血 / 双道预兆】")
	_add_syn_text(syn.get("race_trend", "未定型") + "\n卡牌总战力加成: +%d" % int(syn.get("total_power_bonus", 0)), XianxiaTheme.GOLD_BRIGHT)

	_add_syn_header("【道统 2 / 4 阶羁绊】")
	var tiers: Array = syn.get("dao_tiers", [])
	if tiers.is_empty():
		_add_syn_text("暂未装备任何道统卡牌。", XianxiaTheme.TEXT_MUTED)
	else:
		for dt in tiers:
			var t_val := int(dt.get("tier", 0))
			var col := XianxiaTheme.GOLD_BRIGHT if t_val >= 4 else (XianxiaTheme.JADE if t_val >= 2 else XianxiaTheme.TEXT_SECONDARY)
			var prefix := "[4阶] " if t_val >= 4 else ("[2阶] " if t_val >= 2 else "[未激活] ")
			_add_syn_text("%s%s (%d张)：%s" % [prefix, dt.get("dao", ""), int(dt.get("count", 0)), dt.get("note", "")], col)

	_add_syn_header("【五行相生共鸣】")
	var elems: Array = syn.get("elem_synergies", [])
	if elems.is_empty():
		_add_syn_text("装备相邻五行卡牌（木火土金水）可激活共鸣。", XianxiaTheme.TEXT_MUTED)
	else:
		for es in elems:
			_add_syn_text("[共鸣] %s：%s" % [es.get("title", ""), es.get("desc", "")], es.get("color", XianxiaTheme.JADE))


func _add_syn_header(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", XianxiaTheme.GOLD)
	l.add_theme_font_size_override("font_size", 14)
	_synergy_vbox.add_child(l)


func _add_syn_text(text: String, col: Color) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", 12)
	_synergy_vbox.add_child(l)


func _load_icon(icon_name: String) -> Texture2D:
	if _icon_cache.has(icon_name):
		return _icon_cache[icon_name]
	var path := "res://assets/icons/%s.png" % icon_name
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_icon_cache[icon_name] = tex
	return tex
