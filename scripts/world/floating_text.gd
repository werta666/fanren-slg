extends Node2D
class_name FloatingText
## Lightweight animated floating text for fengshui bonuses, combat damage,
## supply warnings, and breakthrough popups.

var text: String = ""
var color: Color = Color("#f0cc7a")
var rise_distance: float = 34.0
var duration: float = 1.4
var font_size: int = 14

var _label: Label


func _ready() -> void:
	z_index = 120
	_label = Label.new()
	_label.text = text
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sys_font := SystemFont.new()
	sys_font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans SC", "SimSun"])
	_label.add_theme_font_override("font", sys_font)
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", color)
	_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.06, 0.92))
	_label.add_theme_constant_override("outline_size", 3)
	_label.position = Vector2(-120.0, -24.0)
	_label.custom_minimum_size = Vector2(240.0, 28.0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)

	scale = Vector2(0.85, 1.2)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", position.y - rise_distance, duration).set_ease(Tween.EASE_OUT)
	tw.tween_property(_label, "modulate:a", 0.0, duration * 0.45).set_delay(duration * 0.55)
	tw.chain().tween_callback(queue_free)


static func spawn(parent: Node, world_pos: Vector2, msg: String, col: Color = Color("#f0cc7a"), fsize: int = 14, dur: float = 1.45) -> Node2D:
	var script_res := ResourceLoader.load("res://scripts/world/floating_text.gd") as GDScript
	var ft: Node2D = script_res.new()
	ft.set("text", msg)
	ft.set("color", col)
	ft.set("font_size", fsize)
	ft.set("duration", dur)
	ft.position = world_pos
	parent.add_child(ft)
	return ft
