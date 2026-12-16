extends PanelContainer

## 百栋五阶营造、5阶铺路与点化面板 (PanelBuild)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const CAP_NAMES := {
	"grain": "粮", "wood": "木", "stone": "石", "coal": "煤",
	"iron": "铁", "herb": "药", "silver": "银",
	"spirit_stone": "灵", "spirit_jade": "玉",
}

const PROD_LABELS := {
	"pop_cap": "人口上限", "morale": "民心", "aura": "聚灵",
	"array_power": "阵法", "sword_power": "剑阵", "body_power": "体修",
	"beast_power": "兽力", "soul_power": "魂力", "insight_bonus": "悟性",
	"pill": "丹药",
}

const ELEM_KEYS := {
	"木": "wood", "火": "fire", "土": "earth", "金": "metal", "水": "water", "无": "none",
}

@onready var _btn_tier_all: Button = $Margin/VBox/TierTabs/BtnTierAll
@onready var _btn_tier_village: Button = $Margin/VBox/TierTabs/BtnTierVillage
@onready var _btn_tier_town: Button = $Margin/VBox/TierTabs/BtnTierTown
@onready var _btn_tier_city: Button = $Margin/VBox/TierTabs/BtnTierCity
@onready var _btn_tier_cave: Button = $Margin/VBox/TierTabs/BtnTierCave
@onready var _btn_tier_sect: Button = $Margin/VBox/TierTabs/BtnTierSect

@onready var _btn_cat_all: Button = $Margin/VBox/CategoryTabs/BtnCatAll
@onready var _btn_cat_housing: Button = $Margin/VBox/CategoryTabs/BtnCatHousing
@onready var _btn_cat_gather: Button = $Margin/VBox/CategoryTabs/BtnCatGather
@onready var _btn_cat_storage: Button = $Margin/VBox/CategoryTabs/BtnCatStorage
@onready var _btn_cat_civic: Button = $Margin/VBox/CategoryTabs/BtnCatCivic
@onready var _btn_cat_workshop: Button = $Margin/VBox/CategoryTabs/BtnCatWorkshop
@onready var _btn_cat_cult: Button = $Margin/VBox/CategoryTabs/BtnCatCultivation
@onready var _btn_cat_defense: Button = $Margin/VBox/CategoryTabs/BtnCatDefense

@onready var _road_icon: TextureRect = $Margin/VBox/RoadBox/RoadHeader/RoadIcon
@onready var _btn_cancel_road: Button = $Margin/VBox/RoadBox/RoadHeader/BtnCancelRoad
@onready var _road_tabs: GridContainer = $Margin/VBox/RoadBox/RoadTabs

@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseBuild
@onready var _list_vbox: VBoxContainer = $Margin/VBox/Scroll/BuildingsVBox
@onready var _lbl_hint: Label = $Margin/VBox/LblBuildHint

var _current_tier: String = "all"
var _current_category: String = "all"
var _active_road_id: String = ""
var _world_map: Node = null
var _dirty: bool = true
var _last_sig: String = ""


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "lacquer")
	XianxiaTheme.apply_compact_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_compact_button_variant(_btn_cancel_road, "cinnabar")
	if _road_icon:
		_road_icon.texture = XianxiaTheme.load_ui_icon("ui_icon_road")

	_btn_tier_all.pressed.connect(func() -> void: _set_tier("all"))
	_btn_tier_village.pressed.connect(func() -> void: _set_tier("village"))
	_btn_tier_town.pressed.connect(func() -> void: _set_tier("town"))
	_btn_tier_city.pressed.connect(func() -> void: _set_tier("city"))
	_btn_tier_cave.pressed.connect(func() -> void: _set_tier("cave_mansion"))
	_btn_tier_sect.pressed.connect(func() -> void: _set_tier("sect"))

	_btn_cat_all.pressed.connect(func() -> void: _set_category("all"))
	_btn_cat_housing.pressed.connect(func() -> void: _set_category("housing"))
	_btn_cat_gather.pressed.connect(func() -> void: _set_category("gather"))
	_btn_cat_storage.pressed.connect(func() -> void: _set_category("storage"))
	_btn_cat_civic.pressed.connect(func() -> void: _set_category("civic"))
	_btn_cat_workshop.pressed.connect(func() -> void: _set_category("workshop"))
	_btn_cat_cult.pressed.connect(func() -> void: _set_category("cultivation"))
	_btn_cat_defense.pressed.connect(func() -> void: _set_category("defense"))

	if _btn_cancel_road:
		_btn_cancel_road.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_cancel_road_mode()
		)

	_btn_close.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		visible = false
	)
	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		_dirty = true
		if visible:
			refresh()
	)
	GameState.era_changed.connect(func(_e: int, _info: Dictionary) -> void:
		_dirty = true
		if visible:
			refresh()
	)
	if GameState.has_signal("inventory_changed"):
		GameState.connect("inventory_changed", func() -> void:
			_dirty = true
			if visible:
				refresh()
		)
	GameState.build_blueprint_selected.connect(func(bid: String) -> void:
		if not bid.is_empty():
			_active_road_id = ""
		_dirty = true
		if visible:
			refresh()
	)
	refresh()


func set_world_map(world_map: Node) -> void:
	_world_map = world_map


func _start_road_mode(road_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	if not GameState.selected_build_id.is_empty():
		GameState.select_build_blueprint("")
	_active_road_id = road_id
	if _world_map and _world_map.has_method("start_road_mode"):
		_world_map.call("start_road_mode", road_id)
	refresh()


func _cancel_road_mode() -> void:
	_active_road_id = ""
	if _world_map and _world_map.has_method("cancel_road_mode"):
		_world_map.call("cancel_road_mode")
	refresh()


func _set_tier(tier: String) -> void:
	AudioManager.play_sfx("ui_click")
	_current_tier = tier
	_dirty = true
	refresh()


func _set_category(category: String) -> void:
	AudioManager.play_sfx("ui_click")
	_current_category = category
	_dirty = true
	refresh()


func refresh() -> void:
	if _list_vbox == null:
		return
	var sig := "%s|%s|%d|%d|%s" % [_current_tier, _current_category, GameState.current_era, GameState.unlocked_techs.size(), GameState.village_route]
	if not _dirty and _last_sig == sig and not _list_vbox.get_children().is_empty():
		return
	_dirty = false
	_update_tab_styles()
	_refresh_road_buttons()

	if _last_sig != sig or _list_vbox.get_children().is_empty():
		_last_sig = sig
		for c in _list_vbox.get_children():
			_list_vbox.remove_child(c)
			c.queue_free()
		if GameState.village_route == "mortal_town":
			_append_mortal_tech_section()
		var list: Array[Dictionary] = GameData.get_buildings_by_tier_and_category(_current_tier, _current_category)
		for cfg in list:
			_list_vbox.add_child(_create_building_row(cfg))
	else:
		for card in _list_vbox.get_children():
			_refresh_building_row_state(card)

	if _lbl_hint:
		if not _active_road_id.is_empty():
			var rcfg: Dictionary = GameData.get_road_type(_active_road_id)
			_lbl_hint.text = "铺路中：【%s】移速%.2fx — 左键点/拖铺设，右键取消。" % [
				String(rcfg.get("name", _active_road_id)), float(rcfg.get("speed_mult", 1.15))
			]
		elif not GameState.selected_build_id.is_empty():
			var sel := GameData.get_building(GameState.selected_build_id)
			_lbl_hint.text = "已选【%s】— 左键绿格落成，右键取消。" % sel.get("name", "")
		else:
			_lbl_hint.text = "筛选 %d 栋 · 点选【选定建造】后在地图绿格左键落成；红格不可建，右键取消。" % _list_vbox.get_child_count()

func _refresh_building_row_state(card: Node) -> void:
	var bid := String(card.get_meta("bid", ""))
	if bid.is_empty():
		return
	var cfg := GameData.get_building(bid)
	var unlock_era := int(cfg.get("unlock_era", 0))
	var tech_req := String(cfg.get("tech_req", ""))
	var route_req := String(cfg.get("route_req", ""))
	var era_ok := GameState.current_era >= unlock_era
	var tech_ok := tech_req.is_empty() or bool(GameState.unlocked_techs.get(tech_req, false))
	var route_ok := route_req.is_empty() or GameState.village_route == route_req
	var affordable := GameState.can_afford(cfg.get("cost", {}))
	var is_selected := GameState.selected_build_id == bid
	if card is Control:
		(card as Control).modulate = Color(1.0, 0.93, 0.78) if is_selected else Color.WHITE
	var cost_lbl := card.get_meta("cost_label", null) as Label
	if cost_lbl:
		_apply_cost_label(cost_lbl, cfg.get("cost", {}))
	var btn := card.get_meta("action_btn", null) as Button
	if btn and era_ok and tech_ok and route_ok:
		btn.text = "已选中" if is_selected else "选定建造"
		btn.disabled = not affordable
		XianxiaTheme.apply_compact_button_variant(btn, "jade" if is_selected else ("gold" if affordable else "slate"))


func _refresh_road_buttons() -> void:
	if _btn_cancel_road:
		_btn_cancel_road.visible = not _active_road_id.is_empty()
	if _road_tabs == null:
		return
	for c in _road_tabs.get_children():
		_road_tabs.remove_child(c)
		c.queue_free()

	for rid in GameData.ORDERED_ROAD_IDS:
		var rcfg: Dictionary = GameData.get_road_type(rid)
		if rcfg.is_empty():
			continue
		var req_era := int(rcfg.get("era", 0))
		var unlocked := GameState.current_era >= req_era
		var cost: Dictionary = rcfg.get("cost", {})
		var affordable := GameState.can_afford(cost)
		var spd := float(rcfg.get("speed_mult", 1.15))
		var short_name := String(rcfg.get("name", rid)).replace("路", "").replace("大道", "").replace("仙", "")

		var btn := Button.new()
		btn.name = "BtnRoad_" + rid
		btn.custom_minimum_size = Vector2(0, 22)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 10)
		var cost_txt := "免费" if cost.is_empty() else _format_cost(cost)
		btn.tooltip_text = "%s (移速 %.2fx | 工期 %.0f | 造价 %s | %s)\n%s" % [
			String(rcfg.get("name", rid)), spd, float(rcfg.get("work", 4.0)), cost_txt,
			"已解锁" if unlocked else ("需纪元%d" % req_era), String(rcfg.get("desc", ""))
		]
		if not unlocked:
			btn.text = "%s(纪元%d)" % [short_name, req_era]
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "slate")
		else:
			btn.text = "%s %.2fx" % [short_name, spd]
			btn.disabled = not affordable
			var is_act := _active_road_id == rid
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if is_act else ("jade" if affordable else "slate"))
			var r_copy := rid
			btn.pressed.connect(func() -> void:
				_start_road_mode(r_copy)
			)
		_road_tabs.add_child(btn)


func _update_tab_styles() -> void:
	var tier_map := {
		"all": _btn_tier_all,
		"village": _btn_tier_village,
		"town": _btn_tier_town,
		"city": _btn_tier_city,
		"cave_mansion": _btn_tier_cave,
		"sect": _btn_tier_sect,
	}
	for k in tier_map.keys():
		var btn: Button = tier_map[k]
		if btn:
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if k == _current_tier else "slate")

	var cat_map := {
		"all": _btn_cat_all,
		"housing": _btn_cat_housing,
		"gather": _btn_cat_gather,
		"storage": _btn_cat_storage,
		"civic": _btn_cat_civic,
		"workshop": _btn_cat_workshop,
		"cultivation": _btn_cat_cult,
		"defense": _btn_cat_defense,
	}
	for k in cat_map.keys():
		var btn: Button = cat_map[k]
		if btn:
			XianxiaTheme.apply_compact_button_variant(btn, "jade" if k == _current_category else "slate")


func _create_building_row(cfg: Dictionary) -> Control:
	var bid: String = String(cfg.get("id", ""))
	var unlock_era := int(cfg.get("unlock_era", 0))
	var tech_req := String(cfg.get("tech_req", ""))
	var route_req := String(cfg.get("route_req", ""))
	var era_ok := GameState.current_era >= unlock_era
	var tech_ok := tech_req.is_empty() or bool(GameState.unlocked_techs.get(tech_req, false))
	var route_ok := route_req.is_empty() or GameState.village_route == route_req
	var unlocked := era_ok and tech_ok and route_ok
	var affordable := GameState.can_afford(cfg.get("cost", {}))
	var is_selected := GameState.selected_build_id == bid
	var prod_txt := _format_produces(cfg.get("produces", {}))

	var card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(card, "card")
	if is_selected:
		card.modulate = Color(1.0, 0.93, 0.78)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.add_child(_make_building_preview(cfg, unlocked))

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)

	var name_lbl := Label.new()
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text = String(cfg.get("name", bid))
	name_lbl.clip_text = true
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if unlocked else XianxiaTheme.TEXT_MUTED)
	name_lbl.add_theme_font_size_override("font_size", 13)
	top.add_child(name_lbl)

	var elem := String(cfg.get("elem", "无"))
	var elem_lbl := Label.new()
	elem_lbl.text = elem
	elem_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elem_lbl.add_theme_color_override("font_color", XianxiaTheme.ELEMENT_COLORS.get(ELEM_KEYS.get(elem, "none"), XianxiaTheme.TEXT_SECONDARY))
	elem_lbl.add_theme_font_size_override("font_size", 11)
	top.add_child(elem_lbl)

	var tier_lbl := Label.new()
	tier_lbl.text = String(cfg.get("tier_label", ""))
	tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tier_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
	tier_lbl.add_theme_font_size_override("font_size", 10)
	top.add_child(tier_lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(76, 24)
	btn.add_theme_font_size_override("font_size", 11)
	if not route_ok:
		btn.text = "凡俗专属"
		btn.disabled = true
		btn.tooltip_text = "须在路线抉择中选择【凡俗重镇】后方可建造"
		XianxiaTheme.apply_compact_button_variant(btn, "slate")
	elif not era_ok:
		btn.text = "需纪元%d" % unlock_era
		btn.disabled = true
		XianxiaTheme.apply_compact_button_variant(btn, "slate")
	elif not tech_ok:
		btn.text = "未解技艺"
		btn.disabled = true
		btn.tooltip_text = "需先解锁技艺【%s】" % GameData.get_tech_cn(tech_req)
		XianxiaTheme.apply_compact_button_variant(btn, "slate")
	else:
		btn.text = "已选中" if is_selected else "选定建造"
		btn.disabled = not affordable
		XianxiaTheme.apply_compact_button_variant(btn, "jade" if is_selected else ("gold" if affordable else "slate"))
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _world_map and _world_map.has_method("cancel_road_mode"):
				_world_map.call("cancel_road_mode")
			_active_road_id = ""
			GameState.select_build_blueprint(bid)
		)
	top.add_child(btn)
	info.add_child(top)

	var prod_lbl := Label.new()
	prod_lbl.text = "产出  " + (prod_txt if not prod_txt.is_empty() else "无直接产出")
	prod_lbl.clip_text = true
	prod_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prod_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if unlocked else XianxiaTheme.TEXT_MUTED)
	prod_lbl.add_theme_font_size_override("font_size", 11)
	info.add_child(prod_lbl)

	var meta_parts: Array[String] = []
	meta_parts.append("工期 %.0f" % float(cfg.get("build_work", 15.0)))
	if bool(cfg.get("requires_workers", false)):
		meta_parts.append("定员 %d人" % int(cfg.get("worker_slots", 2)))
	var cap_dict: Dictionary = cfg.get("storage_cap", {})
	if not cap_dict.is_empty():
		var cap_parts: Array[String] = []
		for ck in cap_dict.keys():
			cap_parts.append("%s+%d" % [CAP_NAMES.get(ck, ck), int(cap_dict[ck])])
		meta_parts.append("库容 " + "/".join(cap_parts))
	var mood_b := float(cfg.get("mood_bonus", 0.0))
	if mood_b > 0.0:
		meta_parts.append("心情+%.1f" % mood_b)
	var heal_p := float(cfg.get("heal_power", 0.0))
	if heal_p > 0.0:
		meta_parts.append("疗效+%.1f" % heal_p)
	var spd := float(cfg.get("gather_speed_mult", 1.0))
	var yld := float(cfg.get("yield_bonus", 0.0))
	if spd > 1.01 or yld > 0.0:
		meta_parts.append("采速%.1fx·产出+%d%%" % [maxf(1.0, spd), int(round(yld * 100.0))])
	if not tech_req.is_empty():
		meta_parts.append(("技艺已通" if tech_ok else "需技艺:" + GameData.get_tech_cn(tech_req)))

	var meta_lbl := Label.new()
	meta_lbl.text = " · ".join(meta_parts)
	meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	meta_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY if tech_ok else XianxiaTheme.DEMON_ORANGE)
	meta_lbl.add_theme_font_size_override("font_size", 10)
	info.add_child(meta_lbl)

	var cost_lbl := Label.new()
	cost_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cost_lbl.add_theme_font_size_override("font_size", 11)
	_apply_cost_label(cost_lbl, cfg.get("cost", {}))
	info.add_child(cost_lbl)

	row.add_child(info)
	card.add_child(row)

	var tip: Array[String] = []
	var desc := String(cfg.get("description", ""))
	if not desc.is_empty():
		tip.append(desc)
	if not prod_txt.is_empty():
		tip.append("产出：" + prod_txt)
	tip.append("造价：" + _format_cost(cfg.get("cost", {})))
	if not tech_req.is_empty():
		tip.append("技艺：" + GameData.get_tech_cn(tech_req) + ("（已解锁）" if tech_ok else "（未解锁）"))
	card.tooltip_text = "\n".join(tip)

	card.set_meta("bid", bid)
	card.set_meta("action_btn", btn)
	card.set_meta("cost_label", cost_lbl)
	return card


func _make_building_preview(cfg: Dictionary, unlocked: bool) -> Control:
	var holder := PanelContainer.new()
	holder.custom_minimum_size = Vector2(74, 74)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Color(0.16, 0.11, 0.07, 0.72) if unlocked else Color(0.16, 0.11, 0.07, 0.45)
	var border := XianxiaTheme.GOLD_DIM if unlocked else Color(0.42, 0.34, 0.24, 1.0)
	holder.add_theme_stylebox_override("panel", XianxiaTheme.make_box(bg, border, 1, 4, 2, 2))

	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(70, 70)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sprite_key := String(cfg.get("sprite", ""))
	var tex: Texture2D = null
	if not sprite_key.is_empty():
		tex = XianxiaTheme.load_tex("res://assets/sprites/%s.png" % sprite_key)
	if tex == null:
		tex = XianxiaTheme.load_ui_icon("ui_tab_build")
	tr.texture = tex
	if not unlocked:
		tr.modulate = Color(0.52, 0.46, 0.38, 0.8)
	holder.add_child(tr)
	return holder


func _apply_cost_label(lbl: Label, cost: Dictionary) -> void:
	if lbl == null:
		return
	var affordable := GameState.can_afford(cost)
	var txt := "造价  " + _format_cost(cost)
	if not affordable:
		var missing := _format_missing(cost)
		if not missing.is_empty():
			txt += "　缺 " + missing
	lbl.text = txt
	lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY if affordable else XianxiaTheme.CINNABAR)


static func _format_missing(cost: Dictionary) -> String:
	const NAMES := {
		"grain": "粮", "wood": "木", "stone": "石",
		"silver": "银", "iron": "铁", "herb": "药",
		"coal": "煤", "spirit_jade": "玉",
		"spirit_stone": "灵", "pill": "丹",
	}
	var parts: Array[String] = []
	for k in cost.keys():
		var lack := int(cost[k]) - int(GameState.resources.get(k, 0))
		if lack > 0:
			parts.append("%s%d" % [NAMES.get(k, k), lack])
	return " ".join(parts)


static func _format_produces(produces: Dictionary) -> String:
	var parts: Array[String] = []
	for raw_key in produces.keys():
		var k := String(raw_key)
		var v := float(produces[raw_key])
		if is_zero_approx(v):
			continue
		var label := String(PROD_LABELS.get(k, GameData.RES_CN_NAMES.get(k, k)))
		if k == "insight_bonus":
			parts.append("%s+%d%%" % [label, int(round(v))])
		elif is_equal_approx(v, roundf(v)):
			parts.append("%s+%d" % [label, int(round(v))])
		else:
			parts.append("%s+%.1f" % [label, v])
	return " · ".join(parts)


static func _format_cost(cost: Dictionary) -> String:
	const NAMES := {
		"grain": "粮", "wood": "木", "stone": "石",
		"silver": "银", "iron": "铁", "herb": "药",
		"coal": "煤", "spirit_jade": "玉",
		"spirit_stone": "灵", "pill": "丹",
	}
	var parts: Array[String] = []
	for k in cost.keys():
		parts.append("%s%d" % [NAMES.get(k, k), int(cost[k])])
	return " ".join(parts)


func _append_mortal_tech_section() -> void:
	var box := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(box, "card")
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	var hdr := Label.new()
	hdr.text = "【凡俗重镇技艺司】重甲 / 火药 / 墨家机关 / 市舶司研发"
	hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	hdr.add_theme_font_size_override("font_size", 12)
	vb.add_child(hdr)

	for tid in GameData.MortalMilitaryData.ORDERED_MORTAL_TECH_IDS:
		var tcfg: Dictionary = GameData.MortalMilitaryData.MORTAL_TECHS.get(tid, {})
		if tcfg.is_empty():
			continue
		var unlocked_t := bool(GameState.unlocked_techs.get(tid, false))
		var min_era := int(tcfg.get("min_era", 0))
		var era_ok := GameState.current_era >= min_era
		var cost: Dictionary = tcfg.get("cost", {})
		var aff := GameState.can_afford(cost)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s (%s)" % [String(tcfg.get("name", tid)), "已掌握" if unlocked_t else _format_cost(cost)]
		lbl.tooltip_text = String(tcfg.get("desc", ""))
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if unlocked_t else (XianxiaTheme.TEXT_PRIMARY if era_ok else XianxiaTheme.TEXT_MUTED))
		row.add_child(lbl)

		var btn := Button.new()
		btn.name = "BtnMortalTech_" + tid
		btn.custom_minimum_size = Vector2(78, 22)
		btn.add_theme_font_size_override("font_size", 10)
		if unlocked_t:
			btn.text = "✓ 已通晓"
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "jade")
		elif not era_ok:
			btn.text = "需纪元%d" % min_era
			btn.disabled = true
			XianxiaTheme.apply_compact_button_variant(btn, "slate")
		else:
			btn.text = "研习突破"
			btn.disabled = not aff
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if aff else "slate")
			var tid_c := tid
			btn.pressed.connect(func() -> void:
				GameState.research_mortal_tech(tid_c)
				_dirty = true
				refresh()
			)
		row.add_child(btn)
		vb.add_child(row)

	box.add_child(vb)
	_list_vbox.add_child(box)
