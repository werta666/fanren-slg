extends Control

## 右上角 GM 工具 · 全资源修改器弹窗 (ModalGM)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const GM_RES_LIST: Array[Array] = [
	["grain", "灵谷"], ["wood", "灵木"], ["stone", "青石"],
	["coal", "焦煤"], ["iron", "寒铁"], ["herb", "灵草"],
	["silver", "银两"], ["spirit_stone", "灵石"], ["spirit_jade", "灵玉"],
	["pill", "回元丹"], ["pill_juqi", "聚气丹"], ["pill_zhuji", "筑基丹"],
	["pill_jiejin", "结金丹"], ["pill_huaying", "化婴丹"], ["pill_xisui", "洗髓丹"],
	["pill_dujie", "渡劫丹"], ["flame_pills", "极品丹"], ["talisman_guard", "护体符"],
	["talisman_thunder", "引雷符"], ["beast_blood", "妖兽精血"], ["demon_core_1", "一阶妖丹"],
	["demon_core_2", "二阶妖丹"], ["demon_core_3", "三阶妖丹"],
	["pangu_bone", "盘古遗骨"], ["pangu_blood", "盘古精血"], ["pangu_marrow", "盘古髓玉"],
	["pop_cap", "人口上限"],
]

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _btn_close: Button = $CenterBox/Panel/Margin/VBox/Header/BtnCloseGM
@onready var _lbl_status: Label = $CenterBox/Panel/Margin/VBox/LblGMStatus
@onready var _btn_all_100: Button = $CenterBox/Panel/Margin/VBox/QuickRow/BtnAll100
@onready var _btn_all_1000: Button = $CenterBox/Panel/Margin/VBox/QuickRow/BtnAll1000
@onready var _btn_expand_cap: Button = $CenterBox/Panel/Margin/VBox/QuickRow/BtnExpandCap
@onready var _btn_restore_all: Button = $CenterBox/Panel/Margin/VBox/QuickRow/BtnRestoreAll
@onready var _res_grid: GridContainer = $CenterBox/Panel/Margin/VBox/Scroll/ResGrid


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "scroll")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_button_variant(_btn_all_100, "jade")
	XianxiaTheme.apply_button_variant(_btn_all_1000, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_expand_cap, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_restore_all, "jade")
	visible = false

	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	if _btn_all_100:
		_btn_all_100.pressed.connect(func() -> void:
			GameState.gm_grant_all(100)
			_set_status("已发放全部资源与盘古遗物 +100")
		)
	if _btn_all_1000:
		_btn_all_1000.pressed.connect(func() -> void:
			GameState.gm_grant_all(1000)
			_set_status("已发放全部资源与盘古遗物 +1000")
		)
	if _btn_expand_cap:
		_btn_expand_cap.pressed.connect(func() -> void:
			GameState.gm_expand_storage(5000)
			_set_status("全宗仓储上限已扩容 +5000")
		)
	if _btn_restore_all:
		_btn_restore_all.pressed.connect(func() -> void:
			GameState.gm_restore_all_residents()
			_set_status("全宗门人精力、心情与伤病已全额恢复")
		)
		var qrow := _btn_restore_all.get_parent()
		if qrow:
			var btn_unlock_map := Button.new()
			btn_unlock_map.name = "BtnUnlockFullMap"
			btn_unlock_map.custom_minimum_size = Vector2(0, 30)
			btn_unlock_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn_unlock_map.text = "一键解锁全地图"
			XianxiaTheme.apply_compact_button_variant(btn_unlock_map, "gold")
			btn_unlock_map.pressed.connect(func() -> void:
				GameState.gm_unlock_full_map()
				_set_status("已驱散全图迷雾、建交全部邻邦并解锁九州 9 城直达！")
			)
			qrow.add_child(btn_unlock_map)

	_build_res_grid()


func open_modal() -> void:
	_refresh_res_grid()
	visible = true


func _set_status(msg: String) -> void:
	if _lbl_status:
		_lbl_status.text = "GM 提示：" + msg
	_refresh_res_grid()


func _build_res_grid() -> void:
	if _res_grid == null:
		return
	for c in _res_grid.get_children():
		c.queue_free()
	for pair in GM_RES_LIST:
		var rkey := String(pair[0])
		var rname := String(pair[1])
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 4)

		var lbl := Label.new()
		lbl.name = "Lbl_" + rkey
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.text = "%s: 0" % rname
		row.add_child(lbl)

		var b1 := Button.new()
		b1.name = "BtnGMAdd100_" + rkey
		b1.custom_minimum_size = Vector2(52, 22)
		b1.add_theme_font_size_override("font_size", 10)
		b1.text = "+100"
		XianxiaTheme.apply_compact_button_variant(b1, "jade")
		var rk1 := rkey
		var rn1 := rname
		b1.pressed.connect(func() -> void:
			GameState.gm_grant_resources({rk1: 100}, true)
			_set_status("%s +100" % rn1)
		)
		row.add_child(b1)

		var b2 := Button.new()
		b2.name = "BtnGMAdd1000_" + rkey
		b2.custom_minimum_size = Vector2(58, 22)
		b2.add_theme_font_size_override("font_size", 10)
		b2.text = "+1000"
		XianxiaTheme.apply_compact_button_variant(b2, "gold")
		var rk2 := rkey
		var rn2 := rname
		b2.pressed.connect(func() -> void:
			GameState.gm_grant_resources({rk2: 1000}, true)
			_set_status("%s +1000" % rn2)
		)
		row.add_child(b2)
		_res_grid.add_child(row)


func _refresh_res_grid() -> void:
	if _res_grid == null:
		return
	for pair in GM_RES_LIST:
		var rkey := String(pair[0])
		var rname := String(pair[1])
		var lbl: Label = _res_grid.find_child("Lbl_" + rkey, true, false) as Label
		if lbl:
			lbl.text = "%s: %.0f" % [rname, float(GameState.resources.get(rkey, 0.0))]
