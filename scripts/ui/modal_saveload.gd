extends Control

## 轻量极速存档/读档弹窗 (ModalSaveLoad) - 兼容首页与局内（局内打开/保存自动暂停）

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

signal save_loaded_in_game()

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _lbl_title: Label = $CenterBox/Panel/Margin/VBox/Header/Title
@onready var _btn_close: Button = $CenterBox/Panel/Margin/VBox/Header/BtnCloseSaveLoad
@onready var _lbl_status: Label = $CenterBox/Panel/Margin/VBox/LblSaveStatus
@onready var _slots_vbox: VBoxContainer = $CenterBox/Panel/Margin/VBox/Scroll/SlotsVBox
@onready var _btn_return_title: Button = $CenterBox/Panel/Margin/VBox/Footer/BtnReturnTitle

var _mode: String = "ingame"
var _prev_speed: int = 1


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_button_variant(_btn_return_title, "slate")
	visible = false

	if _btn_close:
		_btn_close.pressed.connect(_on_close_pressed)
	if _btn_return_title:
		_btn_return_title.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
			GameState.game_started = false
			get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")
		)


func open_modal(mode: String = "ingame") -> void:
	_mode = mode
	if _mode == "ingame":
		_prev_speed = GameState.sim_speed
		if GameState.sim_speed > 0:
			GameState.set_speed(0)
	if _lbl_title:
		_lbl_title.text = "仙途存档 · 读取或管理存档" if _mode == "title" else "仙途存档 · 保存 / 读取（已暂停演化）"
	if _btn_return_title:
		_btn_return_title.visible = (_mode == "ingame")
	if _lbl_status:
		_lbl_status.text = "请选择存档槽位进行读取。" if _mode == "title" else "提示：存档期间系统自动暂停，确保数据完整与极速写入。"
	_refresh_slots()
	visible = true


func _on_close_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	visible = false
	if _mode == "ingame" and _prev_speed > 0 and GameState.sim_speed == 0:
		GameState.set_speed(_prev_speed)


func _refresh_slots() -> void:
	if _slots_vbox == null:
		return
	for c in _slots_vbox.get_children():
		c.queue_free()

	var slots: Array[Dictionary] = GameState.list_save_slots()
	for s in slots:
		var sid := String(s.get("slot_id", "slot_1"))
		var exists := bool(s.get("exists", false))
		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 2)

		var lbl_name := Label.new()
		lbl_name.text = String(s.get("label", sid))
		lbl_name.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if exists else XianxiaTheme.TEXT_MUTED)
		lbl_name.add_theme_font_size_override("font_size", 14)
		vb.add_child(lbl_name)

		var lbl_info := Label.new()
		if exists:
			lbl_info.text = "%s | 纪元%d · 第%d年%d月%d日 | 人口:%d | 战力:%.0f | %s" % [
				String(s.get("sect_name", "万古仙门")),
				int(s.get("era", 0)),
				int(s.get("year", 1)), int(s.get("month", 1)), int(s.get("day", 1)),
				int(s.get("population", 0)),
				float(s.get("total_power", 0.0)),
				String(s.get("saved_at", "")),
			]
			lbl_info.add_theme_color_override("font_color", XianxiaTheme.JADE)
		else:
			lbl_info.text = "（空存档槽）"
			lbl_info.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
		lbl_info.add_theme_font_size_override("font_size", 11)
		vb.add_child(lbl_info)
		hb.add_child(vb)

		if _mode == "ingame" and sid != "auto":
			var b_save := Button.new()
			b_save.name = "BtnSaveSlot_" + sid
			b_save.custom_minimum_size = Vector2(78, 28)
			b_save.text = "保存至此"
			XianxiaTheme.apply_compact_button_variant(b_save, "gold")
			var sid_s := sid
			b_save.pressed.connect(func() -> void:
				var res := GameState.save_to_slot(sid_s)
				if _lbl_status:
					_lbl_status.text = String(res.get("message", "保存完成"))
				_refresh_slots()
			)
			hb.add_child(b_save)

		var b_load := Button.new()
		b_load.name = "BtnLoadSlot_" + sid
		b_load.custom_minimum_size = Vector2(72, 28)
		b_load.text = "读取"
		b_load.disabled = not exists
		XianxiaTheme.apply_compact_button_variant(b_load, "jade" if exists else "slate")
		var sid_l := sid
		b_load.pressed.connect(func() -> void:
			var res := GameState.load_from_slot(sid_l)
			if bool(res.get("ok", false)):
				visible = false
				if _mode == "title":
					get_tree().change_scene_to_file("res://scenes/main_game.tscn")
				else:
					save_loaded_in_game.emit()
			elif _lbl_status:
				_lbl_status.text = String(res.get("message", "读档失败"))
		)
		hb.add_child(b_load)

		var b_del := Button.new()
		b_del.name = "BtnDelSlot_" + sid
		b_del.custom_minimum_size = Vector2(54, 28)
		b_del.text = "删除"
		b_del.disabled = not exists
		XianxiaTheme.apply_compact_button_variant(b_del, "cinnabar" if exists else "slate")
		var sid_d := sid
		b_del.pressed.connect(func() -> void:
			GameState.delete_save_slot(sid_d)
			if _lbl_status:
				_lbl_status.text = "已删除存档【%s】" % sid_d
			_refresh_slots()
		)
		hb.add_child(b_del)

		card.add_child(hb)
		_slots_vbox.add_child(card)
