class_name XianxiaTheme
extends RefCounted

## 国风墨金青丹 2026 像素 9-Slice 纹理主题工厂与色板定义

const BG_DEEP := Color("#0c0f14")
const BG_PANEL := Color("#141922")
const BG_CARD := Color("#1a202c")
const BG_HOVER := Color("#232b3a")
const BG_PRESSED := Color("#0f131b")

const GOLD := Color("#d8ae58")
const GOLD_DIM := Color("#8a6d36")
const GOLD_BRIGHT := Color("#f0cc7a")

const JADE := Color("#3ea88e")
const CINNABAR := Color("#d14d3a")
const AZURE := Color("#5aa6e8")
const YAO_GREEN := Color("#6ec05f")
const DEMON_ORANGE := Color("#e06d3b")
const SOUL_PURPLE := Color("#9673e8")

const TEXT_PRIMARY := Color("#f2ead9")
const TEXT_SECONDARY := Color("#c4baa6")
const TEXT_MUTED := Color("#877f6f")
const TEXT_SHADOW := Color(0.03, 0.04, 0.06, 0.92)
const TEXT_OUTLINE := Color(0.06, 0.05, 0.04, 0.94)

const RACE_COLORS := {
	"human": AZURE,
	"yao": YAO_GREEN,
	"demon": DEMON_ORANGE,
	"soul": SOUL_PURPLE,
	"ghost": SOUL_PURPLE,
	"mortal": TEXT_SECONDARY,
}

const ELEMENT_COLORS := {
	"wood": Color("#6ec05f"),
	"fire": Color("#e06d3b"),
	"earth": Color("#d8ae58"),
	"metal": Color("#f0cc7a"),
	"water": Color("#5aa6e8"),
	"none": Color("#8b8375"),
}

const PANEL_SPECS := {
	"lacquer": {"path": "res://assets/ui/ui_panel_lacquer.png", "w": 64, "h": 64, "m": 16, "pad": Vector4(14, 12, 14, 12)},
	"card": {"path": "res://assets/ui/ui_panel_card.png", "w": 48, "h": 48, "m": 12, "pad": Vector4(10, 8, 10, 8)},
	"topbar": {"path": "res://assets/ui/ui_topbar_bar.png", "w": 64, "h": 48, "m": 16, "pad": Vector4(8, 3, 8, 3)},
	"dock": {"path": "res://assets/ui/ui_dock_frame.png", "w": 64, "h": 48, "m": 16, "pad": Vector4(10, 4, 10, 4)},
	"minimap": {"path": "res://assets/ui/ui_minimap_frame.png", "w": 64, "h": 64, "m": 16, "pad": Vector4(10, 8, 10, 10)},
	"chip": {"path": "res://assets/ui/ui_resource_chip.png", "w": 48, "h": 32, "m": 10, "pad": Vector4(5, 2, 5, 2)},
	"tooltip": {"path": "res://assets/ui/ui_tooltip.png", "w": 48, "h": 48, "m": 12, "pad": Vector4(10, 8, 10, 8)},
}

const BUTTON_SPECS := {
	"slate": {
		"normal": "res://assets/ui/ui_btn_slate_normal.png",
		"hover": "res://assets/ui/ui_btn_slate_hover.png",
		"pressed": "res://assets/ui/ui_btn_slate_pressed.png",
		"disabled": "res://assets/ui/ui_btn_slate_disabled.png",
		"font": TEXT_PRIMARY,
		"hover_font": GOLD_BRIGHT,
	},
	"gold": {
		"normal": "res://assets/ui/ui_btn_gold_normal.png",
		"hover": "res://assets/ui/ui_btn_gold_hover.png",
		"pressed": "res://assets/ui/ui_btn_gold_pressed.png",
		"disabled": "res://assets/ui/ui_btn_slate_disabled.png",
		"font": Color("#fff9e6"),
		"hover_font": Color("#ffffff"),
	},
	"jade": {
		"normal": "res://assets/ui/ui_btn_jade_normal.png",
		"hover": "res://assets/ui/ui_btn_jade_hover.png",
		"pressed": "res://assets/ui/ui_btn_jade_pressed.png",
		"disabled": "res://assets/ui/ui_btn_slate_disabled.png",
		"font": Color("#f2fff9"),
		"hover_font": Color("#ffffff"),
	},
	"cinnabar": {
		"normal": "res://assets/ui/ui_btn_cinnabar_normal.png",
		"hover": "res://assets/ui/ui_btn_cinnabar_hover.png",
		"pressed": "res://assets/ui/ui_btn_cinnabar_pressed.png",
		"disabled": "res://assets/ui/ui_btn_slate_disabled.png",
		"font": Color("#fff3ef"),
		"hover_font": Color("#ffffff"),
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
	return sb


static func get_panel_stylebox(variant: String) -> StyleBox:
	if _panel_box_cache.has(variant):
		return _panel_box_cache[variant]
	var spec: Dictionary = PANEL_SPECS.get(variant, PANEL_SPECS["card"])
	var tex := load_tex(spec.path)
	if tex == null:
		return make_box(BG_PANEL, GOLD_DIM, 2, 4, 10, 8)
	var m := int(spec.m)
	var pad: Vector4 = spec.pad
	var sb := make_9slice(spec.path, int(spec.w), int(spec.h), m, m, m, m, pad.x, pad.y, pad.z, pad.w)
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
	btn.add_theme_constant_override("outline_size", 2)


static func apply_bar_variant(bar: ProgressBar, variant: String = "jade") -> void:
	if bar == null:
		return
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bar.add_theme_stylebox_override("background", make_9slice("res://assets/ui/ui_bar_bg.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))
	if variant == "gold":
		bar.add_theme_stylebox_override("fill", make_9slice("res://assets/ui/ui_bar_fill_gold.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))
	elif variant == "cinnabar":
		bar.add_theme_stylebox_override("fill", make_box(CINNABAR, GOLD_DIM, 1, 2, 0, 0))
	else:
		bar.add_theme_stylebox_override("fill", make_9slice("res://assets/ui/ui_bar_fill_jade.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0))


static func create_theme() -> Theme:
	var theme := Theme.new()
	var font := get_system_font()
	theme.default_font = font
	theme.default_font_size = 14

	# Panel / PanelContainer -> 9-Slice lacquer
	var panel_sb := get_panel_stylebox("lacquer")
	theme.set_stylebox("panel", "Panel", panel_sb)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	# Button / OptionButton / MenuButton -> 9-Slice slate 4-state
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
		theme.set_constant("outline_size", cls, 2)
		theme.set_font("font", cls, font)
		theme.set_font_size("font_size", cls, 14)

	# Label / RichTextLabel with subtle pixel shadow
	theme.set_color("font_color", "Label", TEXT_PRIMARY)
	theme.set_color("font_shadow_color", "Label", TEXT_SHADOW)
	theme.set_constant("shadow_offset_x", "Label", 1)
	theme.set_constant("shadow_offset_y", "Label", 1)
	theme.set_font("font", "Label", font)
	theme.set_font_size("font_size", "Label", 14)

	theme.set_color("default_color", "RichTextLabel", TEXT_PRIMARY)
	theme.set_color("font_shadow_color", "RichTextLabel", TEXT_SHADOW)
	theme.set_constant("shadow_offset_x", "RichTextLabel", 1)
	theme.set_constant("shadow_offset_y", "RichTextLabel", 1)
	theme.set_font("normal_font", "RichTextLabel", font)
	theme.set_font_size("normal_font_size", "RichTextLabel", 14)

	# LineEdit -> 9-Slice input
	var le_normal := make_9slice("res://assets/ui/ui_input_normal.png", 48, 32, 10, 10, 10, 10, 10.0, 6.0, 10.0, 6.0)
	var le_focus := make_9slice("res://assets/ui/ui_input_focus.png", 48, 32, 10, 10, 10, 10, 10.0, 6.0, 10.0, 6.0)
	theme.set_stylebox("normal", "LineEdit", le_normal)
	theme.set_stylebox("focus", "LineEdit", le_focus)
	theme.set_color("font_color", "LineEdit", GOLD_BRIGHT)
	theme.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	theme.set_font("font", "LineEdit", font)
	theme.set_font_size("font_size", "LineEdit", 14)

	# PopupMenu
	var popup_sb: StyleBox = get_panel_stylebox("card")
	var slate_boxes := _get_button_boxes("slate")
	var popup_hover: StyleBox = slate_boxes.hover
	theme.set_stylebox("panel", "PopupMenu", popup_sb)
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_color("font_color", "PopupMenu", TEXT_PRIMARY)
	theme.set_color("font_hover_color", "PopupMenu", GOLD_BRIGHT)
	theme.set_font("font", "PopupMenu", font)
	theme.set_font_size("font_size", "PopupMenu", 13)

	# ProgressBar -> 9-Slice bar
	var pb_bg := make_9slice("res://assets/ui/ui_bar_bg.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0)
	var pb_fill := make_9slice("res://assets/ui/ui_bar_fill_jade.png", 32, 16, 6, 6, 6, 6, 0, 0, 0, 0)
	theme.set_stylebox("background", "ProgressBar", pb_bg)
	theme.set_stylebox("fill", "ProgressBar", pb_fill)
	theme.set_color("font_color", "ProgressBar", TEXT_PRIMARY)
	theme.set_font("font", "ProgressBar", font)
	theme.set_font_size("font_size", "ProgressBar", 12)

	# TooltipPanel -> 9-Slice tooltip
	theme.set_stylebox("panel", "TooltipPanel", get_panel_stylebox("tooltip"))
	theme.set_color("font_color", "TooltipLabel", TEXT_PRIMARY)
	theme.set_font("font", "TooltipLabel", font)
	theme.set_font_size("font_size", "TooltipLabel", 13)

	# ScrollBar
	var sb_grabber := make_box(GOLD_DIM, GOLD, 1, 2, 0, 0)
	var sb_grabber_hi := make_box(GOLD, GOLD_BRIGHT, 1, 2, 0, 0)
	var sb_scroll := make_box(BG_DEEP, Color(0, 0, 0, 0), 0, 2, 0, 0)
	for cls in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", cls, sb_scroll)
		theme.set_stylebox("grabber", cls, sb_grabber)
		theme.set_stylebox("grabber_highlight", cls, sb_grabber_hi)
		theme.set_stylebox("grabber_pressed", cls, sb_grabber_hi)

	return theme
