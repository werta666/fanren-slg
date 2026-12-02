extends Control

## 岁月推演总结弹窗 (ModalSkipSummary) - 展示有界快进期间的资源净变化与生态事件

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const DELTA_NAMES := {
	"grain": "灵谷", "wood": "灵木", "stone": "青石",
	"silver": "银两", "spirit_stone": "灵石", "pill": "丹药",
}

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _btn_close: Button = $CenterBox/Panel/Margin/VBox/Header/BtnCloseSummary
@onready var _lbl_period: Label = $CenterBox/Panel/Margin/VBox/LblPeriod
@onready var _stop_banner: PanelContainer = $CenterBox/Panel/Margin/VBox/StopBanner
@onready var _lbl_stop_reason: Label = $CenterBox/Panel/Margin/VBox/StopBanner/LblStopReason
@onready var _res_box: PanelContainer = $CenterBox/Panel/Margin/VBox/ResBox
@onready var _res_grid: GridContainer = $CenterBox/Panel/Margin/VBox/ResBox/ResGrid
@onready var _lbl_snapshot: Label = $CenterBox/Panel/Margin/VBox/LblSectSnapshot
@onready var _events_vbox: VBoxContainer = $CenterBox/Panel/Margin/VBox/EventsScroll/EventsVBox


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_panel_variant(_stop_banner, "card")
	XianxiaTheme.apply_panel_variant(_res_box, "card")
	XianxiaTheme.apply_button_variant(_btn_close, "gold")

	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	visible = false


func open_modal(summary: Dictionary) -> void:
	if summary.is_empty():
		return
	var from_d: Dictionary = summary.get("from_date", {})
	var to_d: Dictionary = summary.get("to_date", {})
	var days_skipped := int(summary.get("days_skipped", 0))
	var pop_delta := int(summary.get("pop_delta", 0))
	var pop_txt := ("+%d" % pop_delta) if pop_delta > 0 else ("%d" % pop_delta)
	if _lbl_period:
		_lbl_period.text = "推演跨度：%d年%d月%d日 -> %d年%d月%d日（实推 %d 天 | 人口变化 %s）" % [
			int(from_d.get("year", 1)), int(from_d.get("month", 1)), int(from_d.get("day", 1)),
			int(to_d.get("year", 1)), int(to_d.get("month", 1)), int(to_d.get("day", 1)),
			days_skipped, pop_txt
		]

	var stopped_early := bool(summary.get("stopped_early", false))
	var stop_reason := String(summary.get("stop_reason", ""))
	if _stop_banner:
		_stop_banner.visible = stopped_early
		if stopped_early and _lbl_stop_reason:
			_lbl_stop_reason.text = "途中遇重大事件提前停下：%s" % (stop_reason if not stop_reason.is_empty() else "需要宗主决断")

	if _res_grid:
		for c in _res_grid.get_children():
			c.queue_free()
		var deltas: Dictionary = summary.get("res_delta", {})
		for k in ["grain", "wood", "stone", "silver", "spirit_stone", "pill"]:
			var dval := float(deltas.get(k, 0.0))
			var lbl := Label.new()
			var sign_str := "+%.1f" % dval if dval > 0.0 else ("%.1f" % dval if dval < 0.0 else "0")
			lbl.text = "%s：%s" % [String(DELTA_NAMES.get(k, k)), sign_str]
			lbl.add_theme_font_size_override("font_size", 12)
			var col := XianxiaTheme.JADE if dval > 0.0 else (XianxiaTheme.CINNABAR if dval < 0.0 else XianxiaTheme.TEXT_SECONDARY)
			lbl.add_theme_color_override("font_color", col)
			_res_grid.add_child(lbl)

	if _lbl_snapshot:
		_lbl_snapshot.text = "当前宗门：生灵 %d/%d · 附属上宗 %d/2 · 藏经 %d / 丹方 %d / 器谱 %d · 待接访客 %d" % [
			GameState.residents.size(), int(GameState.resources.get("pop_cap", 8)),
			GameState.affiliated_sects.size(),
			GameState.owned_manuals.size(), GameState.owned_pill_recipes.size(), GameState.owned_artifact_blueprints.size(),
			GameState.pending_visitors.size()
		]

	if _events_vbox:
		for c in _events_vbox.get_children():
			c.queue_free()
		var evs: Array = summary.get("events", [])
		if evs.is_empty():
			var quiet := Label.new()
			quiet.text = "推演期间山门安宁有序，生灵各司其职（新生、疗养、耕作、吐纳正常运转）。"
			quiet.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			quiet.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
			quiet.add_theme_font_size_override("font_size", 12)
			_events_vbox.add_child(quiet)
		else:
			for ev in evs:
				var elbl := Label.new()
				elbl.text = "- " + String(ev)
				elbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				elbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
				elbl.add_theme_font_size_override("font_size", 12)
				_events_vbox.add_child(elbl)

	visible = true
