extends Control

## 纪元 2 随机入仙奇遇弹窗 (ModalAscension) - 4 选 1 命定路径

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _detail_box: PanelContainer = $CenterBox/Panel/Margin/VBox/DetailBox
@onready var _paths_hbox: HBoxContainer = $CenterBox/Panel/Margin/VBox/PathsHBox
@onready var _lbl_story: Label = $CenterBox/Panel/Margin/VBox/DetailBox/DetailVBox/LblPathStory
@onready var _lbl_bonus: Label = $CenterBox/Panel/Margin/VBox/DetailBox/DetailVBox/LblPathBonus
@onready var _btn_confirm: Button = $CenterBox/Panel/Margin/VBox/Footer/BtnConfirmAscension

var _selected_path_id: String = "vassal"
var _available_paths: Array[String] = ["vassal", "vein", "hermit", "abyss"]
var _path_buttons: Dictionary = {}


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_panel_variant(_detail_box, "card")
	XianxiaTheme.apply_button_variant(_btn_confirm, "gold")
	XianxiaTheme.set_btn_icon(_btn_confirm, "ui_icon_play")
	visible = false
	if _btn_confirm:
		_btn_confirm.pressed.connect(_on_confirm_pressed)


func open_modal(paths: Array = ["vassal", "vein", "hermit", "abyss"]) -> void:
	_available_paths.clear()
	for p in paths:
		_available_paths.append(String(p))
	if _available_paths.is_empty():
		_available_paths = ["vassal", "vein", "hermit", "abyss"]
	_selected_path_id = _available_paths[0]
	_rebuild_path_cards()
	_update_selected_detail()
	visible = true


func _rebuild_path_cards() -> void:
	if _paths_hbox == null:
		return
	for c in _paths_hbox.get_children():
		c.queue_free()
	_path_buttons.clear()

	for pid in _available_paths:
		var p := GameData.get_ascension_path(pid)
		if p.is_empty():
			continue
		var col: Color = XianxiaTheme.RACE_COLORS.get(p.get("camp_hint", "human"), XianxiaTheme.GOLD)
		var btn := Button.new()
		btn.name = "BtnPath_" + pid
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(210, 124)
		btn.clip_text = false
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.text = "%s\n[%s]\n%s" % [p.get("name", pid), p.get("badge", ""), p.get("headline", "")]
		XianxiaTheme.apply_button_variant(btn, "slate")
		var path_key: String = pid
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_selected_path_id = path_key
			_update_selected_detail()
		)
		_paths_hbox.add_child(btn)
		_path_buttons[pid] = btn


func _update_selected_detail() -> void:
	var p := GameData.get_ascension_path(_selected_path_id)
	if p.is_empty():
		return

	for pid in _path_buttons.keys():
		var b: Button = _path_buttons[pid]
		XianxiaTheme.apply_button_variant(b, "gold" if pid == _selected_path_id else "slate")

	if _lbl_story:
		_lbl_story.text = "【%s · %s】\n起手村情：%s\n地脉特征：%s\n仙缘纪事：%s\n前期方略：%s" % [
			p.get("name", ""),
			p.get("badge", ""),
			p.get("village_start", ""),
			p.get("map_feature", ""),
			p.get("story", ""),
			p.get("early_goal", ""),
		]

	if _lbl_bonus:
		var cid: String = p.get("free_card_id", "")
		var card := GameData.get_card(cid)
		var bonus_parts: Array[String] = []
		var bres: Dictionary = p.get("bonus_resources", {})
		for k in bres.keys():
			bonus_parts.append("%s+%d" % [GameData.get_res_cn(String(k)), int(bres[k])])
		_lbl_bonus.text = "获赠天道卡：【%s】(%d费 · %s) | 初始仙缘馈赠：%s" % [
			card.get("name", cid),
			int(card.get("cost", 1)),
			card.get("camp", ""),
			" / ".join(bonus_parts),
		]


func _on_confirm_pressed() -> void:
	visible = false
	GameState.choose_ascension_path(_selected_path_id)
