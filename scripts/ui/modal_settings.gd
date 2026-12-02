extends Control

## 宗门托管心法设置弹窗 (ModalSettings)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _btn_close: Button = $CenterBox/Panel/Margin/VBox/Header/BtnCloseSettings
@onready var _settings_list: VBoxContainer = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList

@onready var _lbl_screen_info: Label = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/TitleRow/LblScreenInfo
@onready var _opt_display_mode: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/Grid/OptDisplayMode
@onready var _opt_resolution: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/Grid/OptResolution
@onready var _opt_vsync: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/Grid/OptVsync
@onready var _opt_max_fps: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/Grid/OptMaxFps
@onready var _chk_show_fps: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowDisplay/VBox/ChkShowFps

@onready var _chk_heal: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowHeal/VBox/ChkAutoHeal
@onready var _chk_rest: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowRest/VBox/ChkAutoRest
@onready var _chk_romance: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowRomance/VBox/ChkAutoRomance
@onready var _chk_induct: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowInduct/VBox/ChkAutoInduct
@onready var _chk_cult_ai: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowCultAi/VBox/ChkAutoCultAi
@onready var _chk_visitors: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowVisitors/VBox/ChkAutoAcceptVisitors
@onready var _chk_sect_diplo: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowSectDiplo/VBox/ChkAutoSectDiplomacy
@onready var _chk_auto_manual: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowAutoManual/VBox/ChkAutoAssignManual
@onready var _chk_spirit_boost: CheckBox = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowSpiritBoost/VBox/ChkSpiritStoneBoost
@onready var _opt_tpl_sword: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowManualTemplates/VBox/Grid/OptTplSword
@onready var _opt_tpl_body: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowManualTemplates/VBox/Grid/OptTplBody
@onready var _opt_tpl_alchemy: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowManualTemplates/VBox/Grid/OptTplAlchemy
@onready var _opt_tpl_general: OptionButton = $CenterBox/Panel/Margin/VBox/Scroll/SettingsList/RowManualTemplates/VBox/Grid/OptTplGeneral

const DISPLAY_MODES: Array[Dictionary] = [
	{"id": "borderless", "label": "无边框全屏 (跟随屏幕)"},
	{"id": "windowed", "label": "窗口化"},
	{"id": "fullscreen", "label": "独占全屏"},
]
const VSYNC_MODES: Array[Dictionary] = [
	{"id": "enabled", "label": "开启 (跟随刷新率)"},
	{"id": "adaptive", "label": "自适应"},
	{"id": "disabled", "label": "关闭"},
]
const FPS_OPTIONS: Array[Dictionary] = [
	{"fps": 60, "label": "60 FPS"},
	{"fps": 144, "label": "144 FPS"},
	{"fps": 240, "label": "240 FPS"},
	{"fps": 360, "label": "360 FPS"},
	{"fps": 0, "label": "无上限"},
]

var _syncing: bool = false
var _tpl_manual_ids: Array[String] = []


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	for row in _settings_list.get_children():
		if row is PanelContainer:
			XianxiaTheme.apply_panel_variant(row, "card")

	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)

	_init_display_options()
	_init_template_options()
	_bind_checkbox(_chk_heal, "auto_heal")
	_bind_checkbox(_chk_rest, "auto_rest")
	_bind_checkbox(_chk_romance, "auto_romance")
	_bind_checkbox(_chk_induct, "auto_induct")
	_bind_checkbox(_chk_cult_ai, "auto_cultivator_ai")
	_bind_checkbox(_chk_visitors, "auto_accept_visitors")
	_bind_checkbox(_chk_sect_diplo, "auto_sect_diplomacy")
	_bind_checkbox(_chk_auto_manual, "auto_assign_manual")
	_bind_checkbox(_chk_spirit_boost, "spirit_stone_boost")

	if GameState.has_signal("auto_settings_changed"):
		GameState.connect("auto_settings_changed", func(_s: Dictionary) -> void:
			_sync_from_state()
		)
	if GameState.has_signal("display_settings_changed"):
		GameState.connect("display_settings_changed", func(_s: Dictionary) -> void:
			_sync_from_state()
		)
	_sync_from_state()
	visible = false


func _init_display_options() -> void:
	if _opt_display_mode:
		_opt_display_mode.clear()
		for item in DISPLAY_MODES:
			_opt_display_mode.add_item(String(item.label))
		_opt_display_mode.item_selected.connect(func(idx: int) -> void:
			if _syncing or idx < 0 or idx >= DISPLAY_MODES.size():
				return
			GameState.set_display_settings({"display_mode": String(DISPLAY_MODES[idx].id)})
		)
	if _opt_resolution:
		_opt_resolution.clear()
		for res in GameState.DISPLAY_RESOLUTIONS:
			_opt_resolution.add_item("跟随屏幕 (默认)" if res.x <= 0 else "%d × %d" % [res.x, res.y])
		_opt_resolution.item_selected.connect(func(idx: int) -> void:
			if _syncing or idx < 0 or idx >= GameState.DISPLAY_RESOLUTIONS.size():
				return
			var res: Vector2i = GameState.DISPLAY_RESOLUTIONS[idx]
			GameState.set_display_settings({"resolution_w": res.x, "resolution_h": res.y})
		)
	if _opt_vsync:
		_opt_vsync.clear()
		for item in VSYNC_MODES:
			_opt_vsync.add_item(String(item.label))
		_opt_vsync.item_selected.connect(func(idx: int) -> void:
			if _syncing or idx < 0 or idx >= VSYNC_MODES.size():
				return
			GameState.set_display_settings({"vsync": String(VSYNC_MODES[idx].id)})
		)
	if _opt_max_fps:
		_opt_max_fps.clear()
		for item in FPS_OPTIONS:
			_opt_max_fps.add_item(String(item.label))
		_opt_max_fps.item_selected.connect(func(idx: int) -> void:
			if _syncing or idx < 0 or idx >= FPS_OPTIONS.size():
				return
			GameState.set_display_settings({"max_fps": int(FPS_OPTIONS[idx].fps)})
		)
	if _chk_show_fps:
		_chk_show_fps.toggled.connect(func(pressed: bool) -> void:
			if _syncing:
				return
			GameState.set_display_settings({"show_fps": pressed})
		)


func _bind_checkbox(chk: CheckBox, key: String) -> void:
	if chk == null:
		return
	chk.toggled.connect(func(pressed: bool) -> void:
		if _syncing:
			return
		GameState.set_auto_setting(key, pressed)
	)


func open_modal() -> void:
	_sync_from_state()
	visible = true


func _sync_from_state() -> void:
	_syncing = true
	var info: Dictionary = GameState.get_screen_info()
	var scr_sz: Vector2i = info.get("size", Vector2i(1280, 720))
	var scr_hz: float = float(info.get("refresh_rate", 60.0))
	if _lbl_screen_info:
		_lbl_screen_info.text = "当前屏幕：%d×%d @ %.0f Hz" % [scr_sz.x, scr_sz.y, scr_hz]

	var ds: Dictionary = GameState.display_settings
	var mode := String(ds.get("display_mode", "borderless"))
	if _opt_display_mode:
		for i in DISPLAY_MODES.size():
			if String(DISPLAY_MODES[i].id) == mode:
				_opt_display_mode.select(i)
				break
	if _opt_resolution:
		var rw := int(ds.get("resolution_w", 0))
		var rh := int(ds.get("resolution_h", 0))
		var res_idx := 0
		for i in GameState.DISPLAY_RESOLUTIONS.size():
			var r: Vector2i = GameState.DISPLAY_RESOLUTIONS[i]
			if r.x == rw and r.y == rh:
				res_idx = i
				break
		_opt_resolution.select(res_idx)
		_opt_resolution.disabled = (mode != "windowed")
	if _opt_vsync:
		var vs := String(ds.get("vsync", "enabled"))
		for i in VSYNC_MODES.size():
			if String(VSYNC_MODES[i].id) == vs:
				_opt_vsync.select(i)
				break
	if _opt_max_fps:
		var fps := int(ds.get("max_fps", 60))
		for i in FPS_OPTIONS.size():
			if int(FPS_OPTIONS[i].fps) == fps:
				_opt_max_fps.select(i)
				break
	if _chk_show_fps:
		_chk_show_fps.set_pressed_no_signal(bool(ds.get("show_fps", true)))

	var s: Dictionary = GameState.auto_settings
	if _chk_heal: _chk_heal.set_pressed_no_signal(bool(s.get("auto_heal", false)))
	if _chk_rest: _chk_rest.set_pressed_no_signal(bool(s.get("auto_rest", true)))
	if _chk_romance: _chk_romance.set_pressed_no_signal(bool(s.get("auto_romance", true)))
	if _chk_induct: _chk_induct.set_pressed_no_signal(bool(s.get("auto_induct", false)))
	if _chk_cult_ai: _chk_cult_ai.set_pressed_no_signal(bool(s.get("auto_cultivator_ai", true)))
	if _chk_visitors: _chk_visitors.set_pressed_no_signal(bool(s.get("auto_accept_visitors", false)))
	if _chk_sect_diplo: _chk_sect_diplo.set_pressed_no_signal(bool(s.get("auto_sect_diplomacy", false)))
	if _chk_auto_manual: _chk_auto_manual.set_pressed_no_signal(bool(s.get("auto_assign_manual", true)))
	if _chk_spirit_boost: _chk_spirit_boost.set_pressed_no_signal(bool(s.get("spirit_stone_boost", true)))
	_sync_template_options()
	_syncing = false


func _init_template_options() -> void:
	var pairs := [
		["sword", _opt_tpl_sword],
		["body", _opt_tpl_body],
		["alchemy", _opt_tpl_alchemy],
		["general", _opt_tpl_general],
	]
	for p in pairs:
		var rk: String = p[0]
		var opt: OptionButton = p[1]
		if opt == null:
			continue
		opt.item_selected.connect(func(idx: int) -> void:
			if _syncing or idx < 0 or idx >= _tpl_manual_ids.size():
				return
			if GameState.has_method("set_default_manual_template"):
				GameState.set_default_manual_template(rk, _tpl_manual_ids[idx])
		)


func _sync_template_options() -> void:
	_tpl_manual_ids.clear()
	_tpl_manual_ids.append("")
	for mid in GameData.ORDERED_MANUAL_IDS:
		if mid.is_empty() or not GameData.MANUALS.has(mid):
			continue
		if mid == "basic_breath" or GameState.owned_manuals.has(mid) or int(GameData.MANUALS[mid].get("min_blood_tenths", 0)) == 0:
			_tpl_manual_ids.append(mid)

	var tpls: Dictionary = GameState.get("default_manual_templates") if GameState.get("default_manual_templates") != null else {}
	var pairs := [
		["sword", _opt_tpl_sword],
		["body", _opt_tpl_body],
		["alchemy", _opt_tpl_alchemy],
		["general", _opt_tpl_general],
	]
	for p in pairs:
		var rk: String = p[0]
		var opt: OptionButton = p[1]
		if opt == null:
			continue
		opt.clear()
		for mid in _tpl_manual_ids:
			if mid.is_empty():
				opt.add_item("智能契合度自动")
			else:
				var m: Dictionary = GameData.MANUALS.get(mid, {})
				opt.add_item("[%s] %s" % [String(m.get("grade", "")), String(m.get("name", mid))])
		var cur_mid := String(tpls.get(rk, ""))
		var idx := _tpl_manual_ids.find(cur_mid)
		opt.select(maxi(0, idx))
