class_name XianxiaTheme
extends RefCounted

## 古风像素羊皮纸主题工厂与色板定义：暖旧黄褐纸面、边缘做旧、卷轴轴头、浅米卡片细双线边框。
## 所有 9-slice 素材均为 2px 像素网格、阶梯圆角，依赖项目最近邻纹理过滤。

const BG_DEEP := Color("#2E1F12")
const BG_PANEL := Color("#DBC59A")
const BG_CARD := Color("#E9D8B2")
const BG_INPUT := Color("#C9B183")
const BG_HOVER := Color("#D2B982")
const BG_PRESSED := Color("#B99F72")

const BRASS := Color("#B98E45")
const GOLD := Color("#6B4E30")
const GOLD_DIM := Color("#4E3320")
const GOLD_BRIGHT := Color("#7E5E26")

const JADE := Color("#2F5A40")
const CINNABAR := Color("#8E2F1F")
const AZURE := Color("#2F5E8C")
const YAO_GREEN := Color("#3D6B33")
const DEMON_ORANGE := Color("#8A4A22")
const SOUL_PURPLE := Color("#5A467F")

const TEXT_PRIMARY := Color("#2E1F12")
const TEXT_SECONDARY := Color("#4A3320")
const TEXT_MUTED := Color("#6B4E30")
const TEXT_SHADOW := Color(0, 0, 0, 0)
const TEXT_OUTLINE := Color(0, 0, 0, 0)

## 小地图深色画布专用亮色
const MAP_BG := Color("#1B2420")
const MAP_BORDER := Color("#8C6E48")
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

const PANEL_SPECS := {
	"scroll": {"path": "res://assets/ui/ui_gq_scroll.png", "w": 128, "h": 128,
		"ml": 28, "mt": 26, "mr": 28, "mb": 26, "pad": Vector4(26, 28, 26, 26)},
	"banner": {"path": "res://assets/ui/ui_gq_banner.png", "w": 112, "h": 96,
		"ml": 26, "mt": 24, "mr": 26, "mb": 24, "pad": Vector4(30, 26, 30, 26)},
	"panel": {"path": "res://assets/ui/ui_gq_panel.png", "w": 64, "h": 64, "m": 16, "pad": Vector4(16, 16, 16, 16)},
	"lacquer": {"path": "res://assets/ui/ui_gq_panel.png", "w": 64, "h": 64, "m": 16, "pad": Vector4(16, 16, 16, 16)},
	"card": {"path": "res://assets/ui/ui_gq_card.png", "w": 64, "h": 64, "m": 14, "pad": Vector4(14, 12, 14, 12)},
	"minimap": {"path": "res://assets/ui/ui_gq_minimap.png", "w": 64, "h": 64, "m": 12, "pad": Vector4(10, 8, 10, 8)},
	"topbar": {"path": "res://assets/ui/ui_gq_topbar.png", "w": 64, "h": 48,
		"ml": 18, "mt": 8, "mr": 18, "mb": 8, "pad": Vector4(12, 6, 12, 6)},
	"dock": {"path": "res://assets/ui/ui_gq_dock.png", "w": 64, "h": 48,
		"ml": 18, "mt": 8, "mr": 18, "mb": 8, "pad": Vector4(12, 6, 12, 6)},
	"chip": {"path": "res://assets/ui/ui_gq_chip.png", "w": 48, "h": 32, "m": 10, "pad": Vector4(8, 2, 8, 2)},
	"tooltip": {"path": "res://assets/ui/ui_gq_tooltip.png", "w": 48, "h": 48, "m": 12, "pad": Vector4(10, 7, 10, 7)},
}

const BUTTON_SPECS := {
	"slate": {
		"normal": "res://assets/ui/ui_gq_btn_slate_normal.png",
		"hover": "res://assets/ui/ui_gq_btn_slate_hover.png",
		"pressed": "res://assets/ui/ui_gq_btn_slate_pressed.png",
		"disabled": "res://assets/ui/ui_gq_btn_slate_disabled.png",
		"font": TEXT_PRIMARY,
		"hover_font": TEXT_PRIMARY,
	},
	"gold": {
		"normal": "res://assets/ui/ui_gq_btn_gold_normal.png",
		"hover": "res://assets/ui/ui_gq_btn_gold_hover.png",
		"pressed": "res://assets/ui/ui_gq_btn_gold_pressed.png",
		"disabled": "res://assets/ui/ui_gq_btn_gold_disabled.png",
		"font": TEXT_PRIMARY,
		"hover_font": TEXT_PRIMARY,
	},
	"jade": {
		"normal": "res://assets/ui/ui_gq_btn_jade_normal.png",
		"hover": "res://assets/ui/ui_gq_btn_jade_hover.png",
		"pressed": "res://assets/ui/ui_gq_btn_jade_pressed.png",
		"disabled": "res://assets/ui/ui_gq_btn_jade_disabled.png",
		"font": BG_CARD,
		"hover_font": BG_CARD,
	},
	"cinnabar": {
		"normal": "res://assets/ui/ui_gq_btn_cinnabar_normal.png",
		"hover": "res://assets/ui/ui_gq_btn_cinnabar_hover.png",
		"pressed": "res://assets/ui/ui_gq_btn_cinnabar_pressed.png",
		"disabled": "res://assets/ui/ui_gq_btn_cinnabar_disabled.png",
		"font": BG_CARD,
		"hover_font": BG_CARD,
	},
}

static var _tex_cache: Dictionary = {}
static var _panel_box_cache: Dictionary = {}
static var _btn_boxes_cache: Dictionary = {}
static var _compact_btn_boxes_cache: Dictionary = {}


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


static func make_9slice(
	path: String,
	w: int,
	h: int,
	margin_l: int,
	margin_t: int,
	margin_r: int,
	margin_b: int,
	pad_l: float = 8.0,
	pad_t: float = 6.0,
	pad_r: float = 8.0,
	pad_b: float = 6.0
) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load_tex(path)
	sb.region_rect = Rect2(0, 0, w, h)
	sb.texture_margin_left = margin_l
	sb.texture_margin_top = margin_t
	sb.texture_margin_right = margin_r
	sb.texture_margin_bottom = margin_b
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.content_margin_left = pad_l
	sb.content_margin_top = pad_t
	sb.content_margin_right = pad_r
	sb.content_margin_bottom = pad_b
	return sb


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
	sb.anti_aliasing = false
	return sb


static func get_panel_stylebox(variant: String) -> StyleBox:
	if _panel_box_cache.has(variant):
		return _panel_box_cache[variant]
	var spec: Dictionary = PANEL_SPECS.get(variant, PANEL_SPECS["card"])
	var tex := load_tex(spec.path)
	if tex == null:
		return make_box(BG_PANEL, GOLD_DIM, 2, 4, 10, 8)
	var m := int(spec.get("m", 0))
	var pad: Vector4 = spec.pad
	var sb := make_9slice(spec.path, int(spec.w), int(spec.h),
		int(spec.get("ml", m)), int(spec.get("mt", m)), int(spec.get("mr", m)), int(spec.get("mb", m)),
		pad.x, pad.y, pad.z, pad.w)
	_panel_box_cache[variant] = sb
	return sb


static func _get_button_boxes(variant: String) -> Dictionary:
	if _btn_boxes_cache.has(variant):
		return _btn_boxes_cache[variant]
	var spec: Dictionary = BUTTON_SPECS.get(variant, BUTTON_SPECS["slate"])
	var boxes := {
		"normal": make_9slice(spec.normal, 48, 36, 12, 12, 12, 12, 10.0, 5.0, 10.0, 7.0),
		"hover": make_9slice(spec.hover, 48, 36, 12, 12, 12, 12, 10.0, 5.0, 10.0, 7.0),
		"pressed": make_9slice(spec.pressed, 48, 36, 12, 12, 12, 12, 10.0, 7.0, 10.0, 5.0),
		"disabled": make_9slice(spec.disabled, 48, 36, 12, 12, 12, 12, 10.0, 6.0, 10.0, 6.0),
		"font": spec.font,
		"hover_font": spec.hover_font,
	}
	_btn_boxes_cache[variant] = boxes
	return boxes


static func apply_panel_variant(panel: Control, variant: String) -> void:
	if panel == null:
		return
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", get_panel_stylebox(variant))


static func apply_button_variant(btn: Button, variant: String) -> void:
	_apply_button_boxes(btn, _get_button_boxes(variant))


static func _get_compact_button_boxes(variant: String) -> Dictionary:
	if _compact_btn_boxes_cache.has(variant):
		return _compact_btn_boxes_cache[variant]
	var spec: Dictionary = BUTTON_SPECS.get(variant, BUTTON_SPECS["slate"])
	var boxes := {
		"normal": make_9slice(spec.normal, 48, 36, 12, 12, 12, 12, 6.0, 2.0, 6.0, 2.0),
		"hover": make_9slice(spec.hover, 48, 36, 12, 12, 12, 12, 6.0, 2.0, 6.0, 2.0),
		"pressed": make_9slice(spec.pressed, 48, 36, 12, 12, 12, 12, 6.0, 3.0, 6.0, 1.0),
		"disabled": make_9slice(spec.disabled, 48, 36, 12, 12, 12, 12, 6.0, 2.0, 6.0, 2.0),
		"font": spec.font,
		"hover_font": spec.hover_font,
	}
	_compact_btn_boxes_cache[variant] = boxes
	return boxes


static func apply_compact_button_variant(btn: Button, variant: String) -> void:
	_apply_button_boxes(btn, _get_compact_button_boxes(variant))


static func _apply_button_boxes(btn: Button, boxes: Dictionary) -> void:
	if btn == null:
		return
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_stylebox_override("normal", boxes.normal)
	btn.add_theme_stylebox_override("hover", boxes.hover)
	btn.add_theme_stylebox_override("pressed", boxes.pressed)
	btn.add_theme_stylebox_override("disabled", boxes.disabled)
	btn.add_theme_stylebox_override("focus", boxes.hover)
	btn.add_theme_color_override("font_color", boxes.font)
	btn.add_theme_color_override("font_hover_color", boxes.hover_font)
	btn.add_theme_color_override("font_pressed_color", boxes.hover_font)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.add_theme_color_override("font_outline_color", TEXT_OUTLINE)
	btn.add_theme_constant_override("outline_size", 0)


static func apply_bar_variant(bar: ProgressBar, variant: String = "jade") -> void:
	if bar == null:
		return
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_theme_stylebox_override("background", make_9slice("res://assets/ui/ui_gq_bar_bg.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))
	if variant == "gold":
		bar.add_theme_stylebox_override("fill", make_9slice("res://assets/ui/ui_gq_bar_fill_gold.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))
	elif variant == "cinnabar":
		bar.add_theme_stylebox_override("fill", make_9slice("res://assets/ui/ui_gq_bar_fill_cinnabar.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))
	else:
		bar.add_theme_stylebox_override("fill", make_9slice("res://assets/ui/ui_gq_bar_fill_jade.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))


static func create_theme() -> Theme:
	var theme := Theme.new()
	var font := get_system_font()
	theme.default_font = font
	theme.default_font_size = 14

	# Panel / PanelContainer -> 羊皮纸面板
	var panel_sb := get_panel_stylebox("panel")
	theme.set_stylebox("panel", "Panel", panel_sb)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	# Button / OptionButton / MenuButton -> 墨灰四态
	var slate := _get_button_boxes("slate")
	for cls in ["Button", "OptionButton", "MenuButton"]:
		theme.set_stylebox("normal", cls, slate.normal)
		theme.set_stylebox("hover", cls, slate.hover)
		theme.set_stylebox("pressed", cls, slate.pressed)
		theme.set_stylebox("disabled", cls, slate.disabled)
		theme.set_stylebox("focus", cls, slate.hover)
		theme.set_color("font_color", cls, slate.font)
		theme.set_color("font_hover_color", cls, slate.hover_font)
		theme.set_color("font_pressed_color", cls, slate.hover_font)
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
	var le_normal := make_9slice("res://assets/ui/ui_gq_input_normal.png", 48, 32, 10, 10, 10, 10, 10.0, 6.0, 10.0, 6.0)
	var le_focus := make_9slice("res://assets/ui/ui_gq_input_focus.png", 48, 32, 10, 10, 10, 10, 10.0, 6.0, 10.0, 6.0)
	theme.set_stylebox("normal", "LineEdit", le_normal)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_color("font_color", "LineEdit", TEXT_PRIMARY)
	theme.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	theme.set_color("caret_color", "LineEdit", TEXT_PRIMARY)
	theme.set_color("selection_color", "LineEdit", Color(BRASS, 0.35))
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
	var pb_bg := make_9slice("res://assets/ui/ui_gq_bar_bg.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0)
	var pb_fill := make_9slice("res://assets/ui/ui_gq_bar_fill_jade.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0)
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
