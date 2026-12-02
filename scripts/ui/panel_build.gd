extends PanelContainer

## 百栋五阶营造、5阶铺路与点化面板 (PanelBuild)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const CAP_NAMES := {
	"grain": "粮", "wood": "木", "stone": "石", "coal": "煤",
	"iron": "铁", "herb": "药", "silver": "银",
	"spirit_stone": "灵", "spirit_jade": "玉",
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
	var sig := "%s|%s|%d|%d" % [_current_tier, _current_category, GameState.current_era, GameState.unlocked_techs.size()]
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
			_lbl_hint.text = "筛选 %d 栋：点选蓝图后左键地图绿格建造。" % _list_vbox.get_child_count()

func _refresh_building_row_state(card: Node) -> void:
	var bid := String(card.get_meta("bid", ""))
	if bid.is_empty():
		return
	var cfg := GameData.get_building(bid)
	var unlock_era := int(cfg.get("unlock_era", 0))
	var tech_req := String(cfg.get("tech_req", ""))
	var era_ok := GameState.current_era >= unlock_era
	var tech_ok := tech_req.is_empty() or bool(GameState.unlocked_techs.get(tech_req, false))
	var affordable := GameState.can_afford(cfg.get("cost", {}))
	var is_selected := GameState.selected_build_id == bid
	if card is Control:
		(card as Control).modulate = Color(1.12, 1.08, 0.96) if is_selected else Color.WHITE
	var btn := card.get_meta("action_btn", null) as Button
	if btn and era_ok and tech_ok:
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
	var era_ok := GameState.current_era >= unlock_era
	var tech_ok := tech_req.is_empty() or bool(GameState.unlocked_techs.get(tech_req, false))
	var unlocked := era_ok and tech_ok
	var affordable := GameState.can_afford(cfg.get("cost", {}))
	var is_selected := GameState.selected_build_id == bid

	var card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(card, "card")
	if is_selected:
		card.modulate = Color(1.12, 1.08, 0.96)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 3)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 4)

	var name_lbl := Label.new()
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text = "%s [%s行]" % [cfg.get("name", bid), cfg.get("elem", "无")]
	name_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if unlocked else XianxiaTheme.TEXT_MUTED)
	name_lbl.add_theme_font_size_override("font_size", 13)
	top.add_child(name_lbl)

	var tier_lbl := Label.new()
	tier_lbl.text = String(cfg.get("tier_label", ""))
	tier_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
	tier_lbl.add_theme_font_size_override("font_size", 11)
	top.add_child(tier_lbl)
	vb.add_child(top)

	var tags: Array[String] = []
	var b_work := float(cfg.get("build_work", 15.0))
	tags.append("工期%.0f" % b_work)
	if bool(cfg.get("requires_workers", false)):
		tags.append("定员%d人" % int(cfg.get("worker_slots", 2)))
	var cap_dict: Dictionary = cfg.get("storage_cap", {})
	if not cap_dict.is_empty():
		var cap_parts: Array[String] = []
		for ck in cap_dict.keys():
			cap_parts.append("%s+%d" % [CAP_NAMES.get(ck, ck), int(cap_dict[ck])])
		tags.append("库容 " + "/".join(cap_parts))
	var mood_b := float(cfg.get("mood_bonus", 0.0))
	if mood_b > 0.0:
		tags.append("心情 +%.1f" % mood_b)
	var heal_p := float(cfg.get("heal_power", 0.0))
	if heal_p > 0.0:
		tags.append("疗效 +%.1f" % heal_p)
	var spd := float(cfg.get("gather_speed_mult", 1.0))
	var yld := float(cfg.get("yield_bonus", 0.0))
	if spd > 1.01 or yld > 0.0:
		tags.append("采速 %.1fx · 产出+%d%%" % [maxf(1.0, spd), int(round(yld * 100.0))])
	if not tech_req.is_empty():
		tags.append(("技艺已通" if tech_ok else "[需卡牌解锁技艺:%s]" % GameData.get_tech_cn(tech_req)))

	var tag_lbl := Label.new()
	tag_lbl.text = " | ".join(tags)
	tag_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if tech_ok else XianxiaTheme.DEMON_ORANGE)
	tag_lbl.add_theme_font_size_override("font_size", 11)
	vb.add_child(tag_lbl)

	var desc_lbl := Label.new()
	desc_lbl.text = String(cfg.get("description", ""))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
	desc_lbl.add_theme_font_size_override("font_size", 11)
	vb.add_child(desc_lbl)

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 6)

	var cost_lbl := Label.new()
	cost_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_lbl.text = "耗: " + _format_cost(cfg.get("cost", {}))
	cost_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cost_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY if affordable else XianxiaTheme.CINNABAR)
	cost_lbl.add_theme_font_size_override("font_size", 11)
	bottom.add_child(cost_lbl)

	var btn := Button.new()
	btn.custom_minimum_size = Vector2(78, 26)
	btn.add_theme_font_size_override("font_size", 11)
	if not era_ok:
		btn.text = "需纪元%d" % unlock_era
		btn.disabled = true
		XianxiaTheme.apply_compact_button_variant(btn, "slate")
	elif not tech_ok:
		btn.text = "未解技艺"
		btn.disabled = true
		btn.tooltip_text = "需由天道卡牌或典籍解锁技艺【%s】" % GameData.get_tech_cn(tech_req)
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
	bottom.add_child(btn)
	vb.add_child(bottom)

	card.set_meta("bid", bid)
	card.set_meta("action_btn", btn)
	card.add_child(vb)
	return card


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
