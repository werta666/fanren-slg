extends Control
class_name ModalChronicle

## 《万古仙门编年史》记录查看弹窗

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _list_vbox: VBoxContainer = $CenterBox/Panel/Margin/VBox/Scroll/EntriesVBox
@onready var _lbl_summary: Label = $CenterBox/Panel/Margin/VBox/HeaderRow/LblSummary
@onready var _btn_close: Button = $CenterBox/Panel/Margin/VBox/HeaderRow/BtnCloseChronicle


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	visible = false
	if _btn_close:
		_btn_close.pressed.connect(close_modal)


func open_modal() -> void:
	refresh_entries()
	visible = true


func close_modal() -> void:
	AudioManager.play_sfx("ui_click")
	visible = false


func refresh_entries() -> void:
	if _list_vbox == null:
		return
	for child in _list_vbox.get_children():
		child.queue_free()

	var entries: Array[Dictionary] = GameState.load_chronicles()
	if _lbl_summary:
		_lbl_summary.text = "共铭刻 %d 条仙门传奇" % entries.size()

	if entries.is_empty():
		var empty_panel := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(empty_panel, "card")
		var lbl := Label.new()
		lbl.text = "尚无万古飞升记录。\n从三五凡人开荒起步，踏碎九天成仙路后，护宗天骄与道统英名将永久刻入此碑！"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		empty_panel.add_child(lbl)
		_list_vbox.add_child(empty_panel)
		return

	for i in range(entries.size() - 1, -1, -1):
		var e: Dictionary = entries[i]
		var card := PanelContainer.new()
		var is_vic := bool(e.get("victory", false))
		XianxiaTheme.apply_panel_variant(card, "card")

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)

		var title_lbl := Label.new()
		var badge := "【成仙留名】" if is_vic else "【宗门纪事】"
		title_lbl.text = "%s %s" % [badge, String(e.get("title", "无名纪事"))]
		title_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if is_vic else XianxiaTheme.JADE)
		title_lbl.add_theme_font_size_override("font_size", 16)
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(title_lbl)

		var meta_lbl := Label.new()
		meta_lbl.text = "世界种子: %s | 纪元 %d · 第 %d 年 | 道统: %s | 护宗天骄: %s | %s" % [
			str(e.get("seed", "-")),
			int(e.get("era", 0)),
			int(e.get("year", 1)),
			String(e.get("dao", "未知")),
			String(e.get("prodigy", "无")),
			String(e.get("timestamp", "")),
		]
		meta_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		meta_lbl.add_theme_font_size_override("font_size", 12)
		meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(meta_lbl)

		var sum_lbl := Label.new()
		sum_lbl.text = String(e.get("summary", ""))
		sum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sum_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
		vb.add_child(sum_lbl)

		card.add_child(vb)
		_list_vbox.add_child(card)
