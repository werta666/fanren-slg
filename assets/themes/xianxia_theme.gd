class_name XianxiaTheme
extends RefCounted

## 宣纸承载正文，青玉用于导航与主要操作，鎏金标示当前选择。

const BG_DEEP := Color("#112d2c")
const BG_PANEL := Color("#f4eedc")
const BG_CARD := Color("#fff9ea")
const BG_INPUT := Color("#fffdf5")
const BG_HOVER := Color("#e1eee3")
const BG_PRESSED := Color("#bcd5c7")

const BRASS := Color("#b89355")
const GOLD := Color("#77501e")
const GOLD_DIM := Color("#806438")
const GOLD_BRIGHT := Color("#885513")

const JADE := Color("#176154")
const CINNABAR := Color("#a03d2b")
const AZURE := Color("#2F5E8C")
const YAO_GREEN := Color("#3D6B33")
const DEMON_ORANGE := Color("#8A4A22")
const SOUL_PURPLE := Color("#5A467F")

const TEXT_PRIMARY := Color("#172f2e")
const TEXT_SECONDARY := Color("#314b46")
const TEXT_MUTED := Color("#566258")
const TEXT_SHADOW := Color(0, 0, 0, 0)
const TEXT_OUTLINE := Color(0, 0, 0, 0)

## 小地图深色画布专用亮色
const MAP_BG := Color("#142e2b")
const MAP_BORDER := Color("#c7a663")
const MAP_GOLD := Color("#E6C873")
const MAP_JADE := Color("#6FD08C")
const MAP_AZURE := Color("#6FB4E6")
const MAP_CINNABAR := Color("#E0604A")

const RACE_COLORS := {
	"human": Color("#4A3320"),
	"yao": YAO_GREEN,
	"demon": DEMON_ORANGE,
	"soul": SOUL_PURPLE,
	"ghost": SOUL_PURPLE,
	"mortal": TEXT_SECONDARY,
}

const ELEMENT_COLORS := {
	"wood": Color("#3D6B33"),
	"fire": Color("#8E2F1F"),
	"earth": Color("#7A5A2A"),
	"metal": Color("#7E5E26"),
	"water": Color("#2F5E8C"),
	"none": TEXT_MUTED,
}

# 底色、悬停、按下、边线、文字
const BUTTON_COLORS := {
	"slate": [Color("#f9f5e7"), BG_HOVER, BG_PRESSED, Color("#b8ae91"), TEXT_PRIMARY],
	"gold": [Color("#ebc987"), Color("#f8dba1"), Color("#d5aa61"), BRASS, Color("#462e13")],
	"jade": [JADE, Color("#247665"), Color("#10483f"), Color("#124d43"), BG_CARD],
	"cinnabar": [CINNABAR, Color("#b54732"), Color("#803025"), Color("#853724"), BG_CARD],
	"ink": [Color("#234845"), Color("#35615b"), BG_DEEP, Color("#547269"), BG_CARD],
}

static var _tex_cache: Dictionary = {}
static var _panel_box_cache: Dictionary = {}
static var _btn_boxes_cache: Dictionary = {}


static func get_system_font() -> SystemFont:
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "SimSun", "Noto Sans SC"])
	font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	return font


## 浅底可读性保护：过亮的数据驱动颜色按比例压暗后再用作文字色
static func ink_safe(col: Color, max_lum: float = 0.42) -> Color:
	var lum := col.r * 0.299 + col.g * 0.587 + col.b * 0.114
	if lum <= max_lum:
		return col
	var k := max_lum / lum
	return Color(col.r * k, col.g * k, col.b * k, col.a)


static func load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_tex_cache[path] = tex
	return tex


static func load_ui_icon(icon_name: String) -> Texture2D:
	return load_tex("res://assets/icons/%s.png" % icon_name)


static func set_btn_icon(btn: Button, icon_name: String) -> void:
	if btn == null:
		return
	var tex := load_ui_icon(icon_name)
	if tex:
		btn.icon = tex
		btn.expand_icon = false
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func make_box(
	bg: Color,
	border: Color = GOLD_DIM,
	border_width: int = 1,
	corner_radius: int = 4,
	pad_h: int = 8,
	pad_v: int = 5
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(corner_radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.anti_aliasing = corner_radius > 0
	return sb


static func get_panel_stylebox(variant: String) -> StyleBox:
	if _panel_box_cache.has(variant):
		return _panel_box_cache[variant]
	var sb: StyleBox
	match variant:
		"scroll":
			var frame := StyleBoxTexture.new()
			frame.texture = preload("res://assets/ui/jade_frame.svg")
			frame.set_texture_margin_all(25)
			frame.set_content_margin_all(24)
			sb = frame
		"banner", "panel", "lacquer", "minimap":
			var pad := 12 if variant == "banner" else 16
			var panel := make_box(BG_PANEL, Color("#375c52"), 2, 5, pad, pad)
			if variant == "minimap":
				panel.set_content_margin_all(8)
			panel.shadow_color = Color(0.04, 0.13, 0.10, 0.32)
			panel.shadow_size = 5
			panel.shadow_offset = Vector2(0, 3)
			sb = panel
		"topbar", "dock":
			sb = make_box(BG_PANEL, BRASS, 1, 3, 12, 6)
		"chip":
			sb = make_box(BG_CARD, BRASS, 1, 3, 8, 2)
		"tooltip":
			sb = make_box(BG_DEEP, BRASS, 1, 4, 10, 7)
		_:
			sb = make_box(BG_CARD, Color("#c8b995"), 1, 4, 14, 12)
	_panel_box_cache[variant] = sb
	return sb


static func _get_button_boxes(variant: String, compact: bool = false) -> Dictionary:
	var key := variant + ("_compact" if compact else "")
	if _btn_boxes_cache.has(key):
		return _btn_boxes_cache[key]
	var colors: Array = BUTTON_COLORS.get(variant, BUTTON_COLORS.slate)
	var h := 6 if compact else 10
	var v := 2 if compact else 6
	var boxes := {
		"normal": make_box(colors[0], colors[3], 1, 3, h, v),
		"hover": make_box(colors[1], BRASS if variant != "slate" else JADE, 1, 3, h, v),
		"pressed": make_box(colors[2], colors[3], 1, 3, h, v),
		"disabled": make_box(Color("#dfdece"), Color("#c8c3ac"), 1, 3, h, v),
		"font": colors[4],
	}
	_btn_boxes_cache[key] = boxes
	return boxes


static func apply_panel_variant(panel: Control, variant: String) -> void:
	if panel:
		panel.add_theme_stylebox_override("panel", get_panel_stylebox(variant))


static func apply_button_variant(btn: Button, variant: String) -> void:
	_apply_button_boxes(btn, _get_button_boxes(variant))


static func apply_compact_button_variant(btn: Button, variant: String) -> void:
	_apply_button_boxes(btn, _get_button_boxes(variant, true))


static func _apply_button_boxes(btn: Button, boxes: Dictionary) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", boxes.normal)
	btn.add_theme_stylebox_override("hover", boxes.hover)
	btn.add_theme_stylebox_override("pressed", boxes.pressed)
	btn.add_theme_stylebox_override("disabled", boxes.disabled)
	btn.add_theme_color_override("font_color", boxes.font)
	btn.add_theme_color_override("font_hover_color", boxes.font)
	btn.add_theme_color_override("font_pressed_color", boxes.font)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.add_theme_color_override("font_outline_color", TEXT_OUTLINE)
	btn.add_theme_constant_override("outline_size", 0)


static func apply_bar_variant(bar: ProgressBar, variant: String = "jade") -> void:
	if bar == null:
		return
	var fill := JADE
	if variant == "gold":
		fill = BRASS
	elif variant == "cinnabar":
		fill = CINNABAR
	bar.add_theme_stylebox_override("background", make_box(Color("#dcd7bf"), Color.TRANSPARENT, 0, 3, 0, 0))
	bar.add_theme_stylebox_override("fill", make_box(fill, Color.TRANSPARENT, 0, 3, 0, 0))


static func create_theme() -> Theme:
	var theme := Theme.new()
	var font := get_system_font()
	theme.default_font = font
	theme.default_font_size = 14

	# Panel / PanelContainer -> 宣纸面板
	var panel_sb := get_panel_stylebox("panel")
	theme.set_stylebox("panel", "Panel", panel_sb)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	# Button / OptionButton / MenuButton -> 四态与独立焦点框
	var slate := _get_button_boxes("slate")
	var focus := make_box(Color.TRANSPARENT, BRASS, 2, 3, 0, 0)
	for cls in ["Button", "OptionButton", "MenuButton"]:
		theme.set_stylebox("normal", cls, slate.normal)
		theme.set_stylebox("hover", cls, slate.hover)
		theme.set_stylebox("pressed", cls, slate.pressed)
		theme.set_stylebox("disabled", cls, slate.disabled)
		theme.set_stylebox("focus", cls, focus)
		theme.set_color("font_color", cls, slate.font)
		theme.set_color("font_hover_color", cls, slate.font)
		theme.set_color("font_pressed_color", cls, slate.font)
		theme.set_color("font_disabled_color", cls, TEXT_MUTED)
		theme.set_color("font_outline_color", cls, TEXT_OUTLINE)
		theme.set_constant("outline_size", cls, 0)
		theme.set_font("font", cls, font)
		theme.set_font_size("font_size", cls, 14)

	# Label / RichTextLabel -> 墨字、无阴影
	theme.set_color("font_color", "Label", TEXT_PRIMARY)
	theme.set_color("font_shadow_color", "Label", TEXT_SHADOW)
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 0)
	theme.set_font("font", "Label", font)
	theme.set_font_size("font_size", "Label", 14)

	theme.set_color("default_color", "RichTextLabel", TEXT_PRIMARY)
	theme.set_color("font_shadow_color", "RichTextLabel", TEXT_SHADOW)
	theme.set_constant("shadow_offset_x", "RichTextLabel", 0)
	theme.set_constant("shadow_offset_y", "RichTextLabel", 0)
	theme.set_font("normal_font", "RichTextLabel", font)
	theme.set_font_size("normal_font_size", "RichTextLabel", 14)

	# LineEdit -> 内凹输入框
	var le_normal := make_box(BG_INPUT, Color("#aca082"), 1, 3, 10, 6)
	var le_focus := make_box(BG_INPUT, JADE, 2, 3, 10, 6)
	theme.set_stylebox("normal", "LineEdit", le_normal)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_color("font_color", "LineEdit", TEXT_PRIMARY)
	theme.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	theme.set_color("caret_color", "LineEdit", TEXT_PRIMARY)
	theme.set_color("selection_color", "LineEdit", JADE)
	theme.set_color("font_selected_color", "LineEdit", BG_CARD)
	theme.set_font("font", "LineEdit", font)
	theme.set_font_size("font_size", "LineEdit", 14)

	# PopupMenu -> 纸卡 + 浅米悬停
	var popup_sb: StyleBox = get_panel_stylebox("card")
	var popup_hover: StyleBox = make_box(BG_HOVER, BRASS, 1, 2, 4, 2)
	theme.set_stylebox("panel", "PopupMenu", popup_sb)
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_color("font_color", "PopupMenu", TEXT_PRIMARY)
	theme.set_color("font_hover_color", "PopupMenu", TEXT_PRIMARY)
	theme.set_color("font_disabled_color", "PopupMenu", TEXT_MUTED)
	theme.set_font("font", "PopupMenu", font)
	theme.set_font_size("font_size", "PopupMenu", 13)

	# ProgressBar -> 墨槽 + 青玉填充
	var pb_bg := make_box(Color("#dcd7bf"), Color.TRANSPARENT, 0, 3, 0, 0)
	var pb_fill := make_box(JADE, Color.TRANSPARENT, 0, 3, 0, 0)
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)
	theme.set_color("font_color", "ProgressBar", TEXT_PRIMARY)
	theme.set_font("font", "ProgressBar", font)
	theme.set_font_size("font_size", "ProgressBar", 12)

	# TooltipPanel -> 墨底纸字
	theme.set_stylebox("panel", "TooltipPanel", get_panel_stylebox("tooltip"))
	theme.set_color("font_color", "TooltipLabel", BG_CARD)
	theme.set_font("font", "TooltipLabel", font)
	theme.set_font_size("font_size", "TooltipLabel", 13)

	# ScrollBar -> 墨轨 + 铜金滑块（内边距决定滑条粗细，12px 便于点击与辨认）
	var sb_grabber := make_box(BRASS, GOLD_DIM, 1, 2, 5, 5)
	var sb_grabber_hi := make_box(Color("#D9B96E"), GOLD_DIM, 1, 2, 5, 5)
	var sb_scroll := make_box(Color(0.18, 0.12, 0.07, 0.6), Color(0, 0, 0, 0), 0, 2, 5, 5)
	for cls in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", cls, sb_scroll)
		theme.set_stylebox("grabber", cls, sb_grabber)
		theme.set_stylebox("grabber_highlight", cls, sb_grabber_hi)
		theme.set_stylebox("grabber_pressed", cls, sb_grabber_hi)

	return theme
