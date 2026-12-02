extends Control
class_name BaguaSeal

## 自定义绘制国风墨金太极八卦金印

var _angle: float = 0.0


func _process(delta: float) -> void:
	_angle = fmod(_angle + delta * 0.22, TAU)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.44
	if radius <= 8.0:
		return

	var gold := Color("#d8ae58")
	var gold_bright := Color("#f0cc7a")
	var ink := Color("#0c0f14")
	var panel := Color("#141922")
	var jade := Color("#3ea88e")

	# Outer aura ring
	draw_circle(center, radius * 1.06, Color(gold.r, gold.g, gold.b, 0.08))
	draw_arc(center, radius * 1.02, 0.0, TAU, 64, Color(gold.r, gold.g, gold.b, 0.45), 2.0, true)

	# Octagon Bagua frame
	var oct_pts := PackedVector2Array()
	for i in range(9):
		var a := _angle * 0.35 + float(i) * TAU / 8.0 + PI / 8.0
		oct_pts.append(center + Vector2(cos(a), sin(a)) * radius)
	draw_polyline(oct_pts, gold, 2.2, true)
	draw_arc(center, radius * 0.72, 0.0, TAU, 48, Color(gold.r, gold.g, gold.b, 0.65), 1.6, true)

	# 8 Trigrams (Bagua bars) between 0.76r and 0.92r
	for i in range(8):
		var dir_angle := _angle * 0.35 + float(i) * TAU / 8.0
		var radial := Vector2(cos(dir_angle), sin(dir_angle))
		var tangent := Vector2(-radial.y, radial.x)
		for bar in range(3):
			var r_bar := radius * (0.77 + float(bar) * 0.065)
			var bar_center := center + radial * r_bar
			var half_w := radius * 0.11
			var is_broken := ((i >> bar) & 1) == 1
			if is_broken:
				var gap := radius * 0.025
				draw_line(bar_center - tangent * half_w, bar_center - tangent * gap, gold_bright, 2.4, true)
				draw_line(bar_center + tangent * gap, bar_center + tangent * half_w, gold_bright, 2.4, true)
			else:
				draw_line(bar_center - tangent * half_w, bar_center + tangent * half_w, gold_bright, 2.4, true)

	# Inner Taiji disk
	var r_tj := radius * 0.54
	draw_circle(center, r_tj, panel)
	_draw_filled_arc(center, r_tj, _angle - PI * 0.5, _angle + PI * 0.5, gold)
	_draw_filled_arc(center, r_tj, _angle + PI * 0.5, _angle + PI * 1.5, ink)

	var up_dir := Vector2(cos(_angle - PI * 0.5), sin(_angle - PI * 0.5))
	var yang_c := center + up_dir * (r_tj * 0.5)
	var yin_c := center - up_dir * (r_tj * 0.5)
	draw_circle(yang_c, r_tj * 0.5, gold)
	draw_circle(yin_c, r_tj * 0.5, ink)

	# Taiji eyes
	draw_circle(yang_c, r_tj * 0.14, ink)
	draw_circle(yin_c, r_tj * 0.14, gold_bright)

	# Center jade seal glint & rim
	draw_arc(center, r_tj, 0.0, TAU, 48, gold_bright, 2.0, true)
	draw_arc(center, r_tj * 0.18, 0.0, TAU, 24, Color(jade.r, jade.g, jade.b, 0.45), 1.2, true)


func _draw_filled_arc(center: Vector2, r: float, from_a: float, to_a: float, col: Color) -> void:
	var pts := PackedVector2Array()
	pts.append(center)
	var steps := 28
	for i in range(steps + 1):
		var t := float(i) / float(steps)
		var a := lerpf(from_a, to_a, t)
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	draw_colored_polygon(pts, col)
