extends Node2D
## Fengshui & Aura Field overlay renderer for WorldMap.

var world_map: Node2D

const GATHERING_EYES: Array[String] = [
	"spirit_array",
	"cave_meditation_room",
	"immortal_abode",
]

func _draw() -> void:
	if world_map == null or not bool(world_map.get("fengshui_enabled")):
		return

	var n: int = int(world_map.get("map_size"))
	var vgrid_v: Variant = world_map.get("_visible_grid_rect")
	if not (vgrid_v is Rect2i):
		return
	var vgrid: Rect2i = vgrid_v
	var gx_min: int = maxi(0, vgrid.position.x)
	var gx_max: int = mini(n - 1, vgrid.end.x - 1)
	var gy_min: int = maxi(0, vgrid.position.y)
	var gy_max: int = mini(n - 1, vgrid.end.y - 1)
	var hw: float = 48.0
	var hh: float = 24.0
	var elem_colors_v: Variant = world_map.get("ELEM_COLORS")
	var elem_colors: Dictionary = elem_colors_v if elem_colors_v is Dictionary else {}
	var cn_font_v: Variant = world_map.get("_cn_font")
	var cn_font: Font = cn_font_v if cn_font_v is Font else null

	var aura_field: Dictionary = {}
	var gs_field_v: Variant = GameState.get("aura_field")
	if gs_field_v is Dictionary and not (gs_field_v as Dictionary).is_empty():
		aura_field = gs_field_v
	else:
		var wm_field_v: Variant = world_map.get("aura_field")
		if wm_field_v is Dictionary:
			aura_field = wm_field_v

	for y in range(gy_min, gy_max + 1):
		for x in range(gx_min, gx_max + 1):
			var gp := Vector2i(x, y)
			var tid: String = String(world_map.call("get_tile_at", gp))
			var heat_col := Color(0.0, 0.0, 0.0, 0.0)
			if tid == "vein":
				heat_col = Color(0.243, 0.659, 0.557, 0.34)
			elif tid == "water":
				heat_col = Color(0.353, 0.651, 0.910, 0.22)
			elif tid == "peak":
				heat_col = Color(0.847, 0.682, 0.345, 0.18)
			elif tid == "blood":
				heat_col = Color(0.878, 0.427, 0.231, 0.24)
			elif tid == "ghost":
				heat_col = Color(0.588, 0.451, 0.910, 0.24)
			elif tid == "fertile":
				heat_col = Color(0.431, 0.753, 0.373, 0.14)

			var aura_val: float = 0.0
			if aura_field.has(gp):
				var acell_v: Variant = aura_field[gp]
				if acell_v is Dictionary:
					aura_val = float((acell_v as Dictionary).get("aura", 0.0))

			if heat_col.a > 0.01 or aura_val > 1.0:
				var c: Vector2 = world_map.call("grid_to_world_elevated", gp)
				var poly := PackedVector2Array([
					c + Vector2(0.0, -hh),
					c + Vector2(hw, 0.0),
					c + Vector2(0.0, hh),
					c + Vector2(-hw, 0.0),
				])
				if heat_col.a > 0.01:
					draw_colored_polygon(poly, heat_col)
				if aura_val > 1.0:
					var t: float = clampf(aura_val / 240.0, 0.0, 1.0)
					var jade_col := Color(0.243, 0.745, 0.588, 0.14 + 0.16 * t)
					var gold_col := Color(0.941, 0.800, 0.400, 0.24 + 0.24 * t)
					draw_colored_polygon(poly, jade_col.lerp(gold_col, t))

	for b in GameState.buildings:
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var bp: Vector2 = world_map.call("grid_to_world_elevated", bpos)
		var ecol: Color = elem_colors.get(String(b.get("elem", "")), Color("#d8ae58"))
		draw_arc(bp, 32.0, 0.0, TAU, 28, Color(ecol.r, ecol.g, ecol.b, 0.75), 2.2)

		var bid: String = String(b.get("id", ""))
		if bid in GATHERING_EYES and cn_font != null:
			var cell_v: Variant = aura_field.get(bpos, {})
			var cell: Dictionary = cell_v if cell_v is Dictionary else {}
			var aura_num: int = int(round(float(cell.get("aura", 0.0))))
			var tag: String = String(cell.get("source_tag", "聚灵阵眼"))
			if tag.is_empty():
				tag = "聚灵阵眼"
			draw_string(cn_font, bp + Vector2(-60.0, -40.0), "灵气 %d · %s" % [aura_num, tag], HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color("#f0cc7a"))

	var links_v: Variant = GameState.fengshui_summary.get("links", [])
	var links: Array = links_v if links_v is Array else []
	var anim_t: float = float(world_map.get("_anim_time"))
	var phase: float = fmod(anim_t * 0.75, 1.0)
	for l in links:
		var p_from: Vector2 = world_map.call("grid_to_world_elevated", l.from_pos)
		p_from += Vector2(0.0, -14.0)
		var p_to: Vector2 = world_map.call("grid_to_world_elevated", l.to_pos)
		p_to += Vector2(0.0, -14.0)
		var col: Color = elem_colors.get(String(l.from_elem), Color("#3ea88e"))
		draw_line(p_from, p_to, Color(col.r, col.g, col.b, 0.9), 3.2)
		var orb: Vector2 = p_from.lerp(p_to, phase)
		draw_circle(orb, 5.0, Color("#f0cc7a"))
		var mid: Vector2 = p_from.lerp(p_to, 0.5) + Vector2(-46.0, -14.0)
		if cn_font != null:
			draw_string(cn_font, mid, "+%d%% %s" % [int(l.bonus_pct), String(l.relation)], HORIZONTAL_ALIGNMENT_CENTER, 92.0, 11, Color("#f0cc7a"))
