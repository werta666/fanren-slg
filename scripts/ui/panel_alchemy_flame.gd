extends PanelContainer

## 丹火炼器面板 (PanelAlchemyFlame) - 专精呈炼丹炉鼎、百工炼器与天地异火榜（交涉/坊市/来客已拆至 PanelDiplomacy）

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseAlchemy
@onready var _lbl_stock: Label = $Margin/VBox/Header/LblAlchemyStock

@onready var _col_alchemy: PanelContainer = $Margin/VBox/Columns/AlchemyCol
@onready var _opt_brewer: OptionButton = $Margin/VBox/Columns/AlchemyCol/VBox/OptBrewer
@onready var _recipes_vbox: VBoxContainer = $Margin/VBox/Columns/AlchemyCol/VBox/RecipesScroll/RecipesVBox

@onready var _col_forge: PanelContainer = $Margin/VBox/Columns/ForgeCol
@onready var _forge_vbox: VBoxContainer = $Margin/VBox/Columns/ForgeCol/VBox/ForgeScroll/ForgeVBox

@onready var _col_flames: PanelContainer = $Margin/VBox/Columns/FlamesCol
@onready var _opt_devourer: OptionButton = $Margin/VBox/Columns/FlamesCol/VBox/OptDevourer
@onready var _flames_vbox: VBoxContainer = $Margin/VBox/Columns/FlamesCol/VBox/FlamesScroll/FlamesVBox

var _resident_uids: Array[int] = []


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "lacquer")
	XianxiaTheme.apply_panel_variant(_col_alchemy, "card")
	XianxiaTheme.apply_panel_variant(_col_forge, "card")
	XianxiaTheme.apply_panel_variant(_col_flames, "card")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")

	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)

	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		if visible:
			refresh()
	)
	GameState.residents_changed.connect(func(_r: Array) -> void:
		if visible:
			refresh()
	)
	if GameState.has_signal("inventory_changed"):
		GameState.connect("inventory_changed", func() -> void:
			if visible:
				refresh()
		)
	GameState.flames_changed.connect(func(_f: Array) -> void:
		if visible:
			_refresh_flames()
	)
	refresh()


func set_world_map(_world_map: Node) -> void:
	pass


func refresh() -> void:
	_refresh_stock_header()
	_refresh_resident_selectors()
	_refresh_recipes()
	_refresh_forge()
	_refresh_flames()


func _refresh_stock_header() -> void:
	if _lbl_stock == null:
		return
	var r := GameState.resources
	_lbl_stock.text = "丹纹丹:%d | 丹方:%d | 器谱:%d | 妖丹(%d/%d/%d) | 异火:%d/6" % [
		int(r.get("flame_pills", 0)),
		GameState.owned_pill_recipes.size(),
		GameState.owned_artifact_blueprints.size(),
		int(r.get("demon_core_1", 0)),
		int(r.get("demon_core_2", 0)),
		int(r.get("demon_core_3", 0)),
		GameState.discovered_flames.size(),
	]


func _refresh_resident_selectors() -> void:
	var prev_brewer := _get_selected_uid(_opt_brewer)
	var prev_devourer := _get_selected_uid(_opt_devourer)
	_resident_uids.clear()
	if _opt_brewer:
		_opt_brewer.clear()
	if _opt_devourer:
		_opt_devourer.clear()

	for res in GameState.residents:
		var uid := int(res.uid)
		_resident_uids.append(uid)
		var realm_name: String = GameData.get_realm(res.get("realm", "mortal")).get("name", "凡人")
		var flame_id: String = String(res.get("bound_flame_id", ""))
		var flame_tag := (" [" + String(GameData.get_flame(flame_id).get("name", "")) + "]") if not flame_id.is_empty() else ""
		var label := "%s (%s)%s" % [String(res.name), realm_name, flame_tag]
		if _opt_brewer:
			_opt_brewer.add_item(label)
		if _opt_devourer:
			_opt_devourer.add_item(label)

	if not _resident_uids.is_empty():
		var b_idx := _resident_uids.find(prev_brewer)
		if b_idx >= 0 and _opt_brewer:
			_opt_brewer.selected = b_idx
		var d_idx := _resident_uids.find(prev_devourer)
		if d_idx >= 0 and _opt_devourer:
			_opt_devourer.selected = d_idx


func _get_selected_uid(opt: OptionButton) -> int:
	if opt == null or _resident_uids.is_empty():
		return -1
	var idx := opt.selected
	if idx < 0 or idx >= _resident_uids.size():
		return _resident_uids[0]
	return _resident_uids[idx]


func _refresh_recipes() -> void:
	if _recipes_vbox == null:
		return
	for c in _recipes_vbox.get_children():
		_recipes_vbox.remove_child(c)
		c.queue_free()

	var brewer_uid := _get_selected_uid(_opt_brewer)
	for rid in GameData.ORDERED_RECIPE_IDS:
		var cfg := GameData.get_alchemy_recipe(rid)
		if cfg.is_empty():
			continue
		var has_recipe := GameState.owned_pill_recipes.has(rid)
		var min_era := int(cfg.get("min_era", 1))
		var unlocked := GameState.current_era >= min_era
		var affordable := GameState.can_afford(cfg.get("cost", {}))
		var out_key := String(cfg.get("output_key", "pill"))
		var owned_qty := int(GameState.resources.get(out_key, 0))

		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		if not has_recipe:
			card.modulate = Color(0.74, 0.74, 0.78, 0.92)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)

		var top := HBoxContainer.new()
		var name_lbl := Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.text = "%s (余 %d)%s" % [String(cfg.name), owned_qty, "" if has_recipe else " [未获丹方]"]
		name_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if (has_recipe and unlocked) else XianxiaTheme.TEXT_MUTED)
		name_lbl.add_theme_font_size_override("font_size", 12)
		top.add_child(name_lbl)

		var btn := Button.new()
		btn.name = "BtnCraft_" + rid
		btn.custom_minimum_size = Vector2(90, 24)
		btn.add_theme_font_size_override("font_size", 11)
		if not has_recipe:
			btn.text = "[锁] 未获丹方"
			btn.disabled = true
			btn.tooltip_text = "可从交涉面板→上宗宝库/邻邦互市、洞府探秘或天道卡牌习得【%s】丹方" % String(cfg.name)
			XianxiaTheme.apply_compact_button_variant(btn, "slate")
		elif not unlocked:
			btn.text = "需纪元%d" % min_era
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "slate")
		else:
			btn.text = "开炉炼丹"
			btn.disabled = not affordable
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if affordable else "slate")
			var r_key: String = rid
			btn.pressed.connect(func() -> void:
				GameState.craft_alchemy_pill(r_key, brewer_uid)
			)
		top.add_child(btn)
		vb.add_child(top)

		var info_lbl := Label.new()
		if not has_recipe:
			info_lbl.text = "途径: 交涉(上宗宝库/邻邦) · 洞府掉落 · 天道卡 | %s" % String(cfg.desc)
			info_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
		else:
			info_lbl.text = "耗: %s | %s" % [_format_alchemy_cost(cfg.get("cost", {})), String(cfg.desc)]
			info_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY if affordable else XianxiaTheme.CINNABAR)
		info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(info_lbl)

		card.add_child(vb)
		_recipes_vbox.add_child(card)


func _refresh_forge() -> void:
	if _forge_vbox == null:
		return
	for c in _forge_vbox.get_children():
		_forge_vbox.remove_child(c)
		c.queue_free()

	for aid in GameData.ORDERED_ARTIFACT_IDS:
		if aid.is_empty():
			continue
		var acfg: Dictionary = GameData.ARTIFACTS.get(aid, {})
		if acfg.is_empty():
			continue
		var has_bp := GameState.owned_artifact_blueprints.has(aid)
		var cost: Dictionary = acfg.get("craft_cost", {})
		var affordable := GameState.can_afford(cost)
		var stock_qty := int(GameState.artifact_inventory.get(aid, 0))

		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		if not has_bp:
			card.modulate = Color(0.74, 0.74, 0.78, 0.92)
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)

		var top := HBoxContainer.new()
		var name_lbl := Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.text = "%s [%s · 库存%d]" % [String(acfg.get("name", aid)), String(acfg.get("grade", "")), stock_qty]
		name_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if has_bp else XianxiaTheme.TEXT_MUTED)
		name_lbl.add_theme_font_size_override("font_size", 12)
		top.add_child(name_lbl)

		var btn := Button.new()
		btn.name = "BtnForge_" + aid
		btn.custom_minimum_size = Vector2(90, 24)
		btn.add_theme_font_size_override("font_size", 11)
		XianxiaTheme.set_btn_icon(btn, "ui_icon_forge")
		btn.expand_icon = true
		if not has_bp:
			btn.text = "[锁] 未获图谱"
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "slate")
		else:
			btn.text = "开炉铸器"
			btn.disabled = not affordable
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if affordable else "slate")
			var aid_copy := aid
			btn.pressed.connect(func() -> void:
				GameState.craft_artifact(aid_copy)
				refresh()
			)
		top.add_child(btn)
		vb.add_child(top)

		var desc_lbl := Label.new()
		desc_lbl.text = "战力+%d (%s) | 耗: %s" % [
			int(acfg.get("power_bonus", 0)), String(acfg.get("tag", "")), _format_alchemy_cost(cost)
		]
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY if (not has_bp or affordable) else XianxiaTheme.CINNABAR)
		desc_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(desc_lbl)

		card.add_child(vb)
		_forge_vbox.add_child(card)


func _refresh_flames() -> void:
	if _flames_vbox == null:
		return
	for c in _flames_vbox.get_children():
		_flames_vbox.remove_child(c)
		c.queue_free()

	var devourer_uid := _get_selected_uid(_opt_devourer)
	var devourer := GameState.get_resident(devourer_uid)
	var r_order := int(GameData.get_realm(devourer.get("realm", "mortal")).get("order", 0)) if not devourer.is_empty() else 0

	for fid in GameData.ORDERED_FLAME_IDS:
		var fcfg := GameData.get_flame(fid)
		if fcfg.is_empty():
			continue
		var disc := GameState.discovered_flames.has(fid)
		var min_era := int(fcfg.get("min_era", 1))
		var min_ord := int(fcfg.get("min_realm_order", 1))
		var can_try := GameState.current_era >= min_era and r_order >= min_ord and not devourer.is_empty()
		var already_bound := String(devourer.get("bound_flame_id", "")) == fid

		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)

		var top := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s [%s]%s" % [String(fcfg.name), String(fcfg.tier_label), " [已现世]" if disc else ""]
		lbl.add_theme_color_override("font_color", XianxiaTheme.DEMON_ORANGE if disc else XianxiaTheme.GOLD_BRIGHT)
		lbl.add_theme_font_size_override("font_size", 13)
		top.add_child(lbl)

		var btn := Button.new()
		btn.name = "BtnDevour_" + fid
		btn.custom_minimum_size = Vector2(84, 24)
		btn.add_theme_font_size_override("font_size", 11)
		if already_bound:
			btn.text = "已认主"
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "jade")
		else:
			btn.text = "吞噬炼化"
			btn.disabled = not can_try
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if can_try else "slate")
			var f_key: String = fid
			btn.pressed.connect(func() -> void:
				GameState.attempt_devour_flame(devourer_uid, f_key)
			)
		top.add_child(btn)
		vb.add_child(top)

		var risk_pct := int(round(float(fcfg.get("fire_poison_risk", 0.2)) * 100.0))
		var req_realm_name := String(GameData.get_realm(GameData.REALM_ORDER[clampi(min_ord, 0, GameData.REALM_ORDER.size() - 1)]).get("name", "引气"))
		var desc_lbl := Label.new()
		desc_lbl.text = "吐纳+%d%% 炼丹+%d%% 破境+%d%% | 火毒风险:%d%% (需纪元%d·%s)\n%s" % [
			int(fcfg.qi_bonus_pct), int(fcfg.alchemy_bonus_pct), int(fcfg.breakthrough_bonus_pct),
			risk_pct, min_era, req_realm_name, String(fcfg.desc)
		]
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		desc_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(desc_lbl)

		card.add_child(vb)
		_flames_vbox.add_child(card)


static func _format_alchemy_cost(cost: Dictionary) -> String:
	const NAMES := {
		"herb": "草药", "spirit_stone": "灵石", "beast_blood": "妖血",
		"iron": "寒铁", "coal": "焦煤", "spirit_jade": "灵玉",
		"wood": "灵木", "stone": "青石", "silver": "银两",
		"demon_core_1": "一阶妖丹", "demon_core_2": "二阶妖丹", "demon_core_3": "三阶妖丹",
	}
	var parts: Array[String] = []
	for k in cost.keys():
		parts.append("%s%d" % [NAMES.get(k, k), int(cost[k])])
	return " ".join(parts)
