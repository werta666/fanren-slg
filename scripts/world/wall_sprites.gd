extends RefCounted
## Isometric wall tiles re-projected from the authored wall sprite.
## The sprite is normalised (mirrored onto the +x axis when needed, baseline fitted per column so the
## slope is exactly 2:1) and re-projected onto exact grid geometry with a per-pixel depth test, so
## neighbouring cells join seamlessly, corners / T-junctions are mitred and wall ends get end caps.
## Mask bits: 1 = +x, 2 = -x, 4 = +y, 8 = -y (grid axes).

const CANVAS := 128
const ANCHOR := Vector2(64.0, 104.0)
const COLS := 48
const BLEND := 6
const ROWS_MAX := 124
const SHADE_SIDE := 0.86
const SHADE_CAP := 0.76

## h = height of the visible long face in px, t = wall thickness in cells.
const WALLS := {
	"bldg_village_wall": {"h": 58.0, "t": 0.30},
	"bldg_town_wall": {"h": 47.0, "t": 0.40},
	"bldg_city_wall": {"h": 43.0, "t": 0.33},
	"bldg_cave_wall": {"h": 45.0, "t": 0.90},
	"bldg_sect_wall": {"h": 44.0, "t": 0.42},
}

static var _meta_cache: Dictionary = {}
static var _mask_cache: Dictionary = {}


static func get_tex(sprite_key: String, mask: int) -> Texture2D:
	var key := "%s|%d" % [sprite_key, mask & 15]
	if _mask_cache.has(key):
		return _mask_cache[key]
	var tex := ImageTexture.create_from_image(_render(sprite_key, mask & 15))
	_mask_cache[key] = tex
	return tex


static func get_sprite_offset(_sprite_key: String) -> Vector2:
	return Vector2(CANVAS, CANVAS) * 0.5 - ANCHOR


static func _meta(sprite_key: String) -> Dictionary:
	if _meta_cache.has(sprite_key):
		return _meta_cache[sprite_key]
	var cfg: Dictionary = WALLS.get(sprite_key, {})
	var h := float(cfg.get("h", 46.0))
	var t := float(cfg.get("t", 0.34))
	var src := _load_sprite(sprite_key)
	var meta := {"tile": Image.create(COLS, 8, false, Image.FORMAT_RGBA8), "h": h, "t": t, "dmax": t}
	if src != null:
		meta = _build_meta(src, h, t)
	_meta_cache[sprite_key] = meta
	return meta


static func _load_sprite(sprite_key: String) -> Image:
	var path := "res://assets/sprites/%s.png" % sprite_key
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if not (res is Texture2D):
		return null
	var img: Image = (res as Texture2D).get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if img.get_width() != CANVAS or img.get_height() != CANVAS:
		img.resize(CANVAS, CANVAS, Image.INTERPOLATE_NEAREST)
	return img


static func _profile(src: Image) -> Dictionary:
	var w := src.get_width()
	var sh := src.get_height()
	var bottom := PackedInt32Array()
	var top := PackedInt32Array()
	bottom.resize(w)
	top.resize(w)
	var x_min := -1
	var x_max := -1
	var x_br := -1
	for x in w:
		var b := -1
		var tp := -1
		for y in sh:
			if src.get_pixel(x, y).a > 0.1:
				if tp < 0:
					tp = y
				b = y
		bottom[x] = b
		top[x] = tp
		if b >= 0:
			if x_min < 0:
				x_min = x
			x_max = x
			if x_br < 0 or b > bottom[x_br]:
				x_br = x
	return {"bottom": bottom, "top": top, "x_min": x_min, "x_max": x_max, "x_br": x_br}


static func _flip_h(src: Image) -> Image:
	var w := src.get_width()
	var sh := src.get_height()
	var out := Image.create(w, sh, false, Image.FORMAT_RGBA8)
	for y in sh:
		for x in w:
			out.set_pixel(w - 1 - x, y, src.get_pixel(x, y))
	return out


static func _src_px(src: Image, x: int, y: float) -> Color:
	var iy := int(round(y))
	if x < 0 or x >= src.get_width() or iy < 0 or iy >= src.get_height():
		return Color(0, 0, 0, 0)
	return src.get_pixel(x, iy)


static func _build_meta(src: Image, h: float, t: float) -> Dictionary:
	var prof := _profile(src)
	var x_min := int(prof["x_min"])
	var x_max := int(prof["x_max"])
	var x_br := int(prof["x_br"])
	if x_min < 0:
		return {"tile": Image.create(COLS, 8, false, Image.FORMAT_RGBA8), "h": h, "t": t, "dmax": t}
	if (x_max - x_br) > (x_br - x_min):
		src = _flip_h(src)
		prof = _profile(src)
		x_min = int(prof["x_min"])
		x_max = int(prof["x_max"])
		x_br = int(prof["x_br"])
	var bottom: PackedInt32Array = prof["bottom"]
	var top: PackedInt32Array = prof["top"]

	var n := 0.0
	var sx := 0.0
	var sy := 0.0
	var sxx := 0.0
	var sxy := 0.0
	for x in range(x_min + 3, x_br):
		if bottom[x] < 0:
			continue
		n += 1.0
		sx += float(x)
		sy += float(bottom[x])
		sxx += float(x * x)
		sxy += float(x * bottom[x])
	var fit_a := 0.0
	var fit_b := 0.5
	if n >= 4.0:
		var den := n * sxx - sx * sx
		if absf(den) > 0.001:
			fit_b = (n * sxy - sx * sy) / den
			fit_a = (sy - fit_b * sx) / n

	var c_lo := x_min + 1
	var c_hi := maxi(c_lo, x_br - COLS - BLEND - 1)
	var best_c0 := c_lo
	var best_cost := 1.0e18
	var r_cmp := maxi(8, int(h + 24.0 * t))
	for c in range(c_lo, c_hi + 1):
		var cost := 0.0
		for j in range(0, COLS, 2):
			var y1 := fit_a + fit_b * float(c + j)
			var y2 := fit_a + fit_b * float(c + COLS + j)
			for r in range(0, r_cmp, 2):
				var p1 := _src_px(src, c + j, y1 - float(r))
				var p2 := _src_px(src, c + COLS + j, y2 - float(r))
				cost += absf(p1.r - p2.r) + absf(p1.g - p2.g) + absf(p1.b - p2.b) + absf(p1.a - p2.a)
		if cost < best_cost:
			best_cost = cost
			best_c0 = c

	var max_h := 0.0
	for j in range(-BLEND, COLS + BLEND):
		var x := best_c0 + j
		if x < 0 or x >= src.get_width() or top[x] < 0:
			continue
		max_h = maxf(max_h, fit_a + fit_b * float(x) - float(top[x]))
	var rows := clampi(int(ceil(max_h)) + 2, 8, ROWS_MAX)

	var tile := Image.create(COLS, rows, false, Image.FORMAT_RGBA8)
	tile.fill(Color(0, 0, 0, 0))
	for j in COLS:
		var x := best_c0 + j
		var y1 := fit_a + fit_b * float(x)
		var y2 := fit_a + fit_b * float(x + COLS)
		var wgt := 1.0 if j >= BLEND else float(j) / float(BLEND)
		for r in rows:
			var c1 := _src_px(src, x, y1 - float(r))
			if j < BLEND:
				c1 = _src_px(src, x + COLS, y2 - float(r)).lerp(c1, wgt)
			tile.set_pixel(j, r, c1)

	return {"tile": tile, "h": h, "t": t, "dmax": minf(maxf(t, (max_h - h) / 48.0), 1.4)}


static func _tex(tile: Image, col: float, row: float) -> Color:
	var ri := int(floor(row))
	if ri < 0 or ri >= tile.get_height():
		return Color(0, 0, 0, 0)
	return tile.get_pixel(posmod(int(floor(col)), COLS), ri)


static func _shade(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


static func _render(sprite_key: String, mask: int) -> Image:
	var m := _meta(sprite_key)
	var tile: Image = m["tile"]
	var h := float(m["h"])
	var t := float(m["t"])
	var dmax := float(m["dmax"])
	var out := Image.create(CANVAS, CANVAS, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))

	var has_xp := (mask & 1) != 0
	var has_xn := (mask & 2) != 0
	var has_yp := (mask & 4) != 0
	var has_yn := (mask & 8) != 0
	var x_full := not (has_yp or has_yn)
	var y_full := (has_yp or has_yn) and not (has_xp or has_xn)
	var u_min := -0.5 if (has_xn or x_full) else -t * 0.5
	var u_max := 0.5 if (has_xp or x_full) else t * 0.5
	var v_min := -0.5 if (has_yn or y_full) else -t * 0.5
	var v_max := 0.5 if (has_yp or y_full) else t * 0.5
	var x_cap := x_full and not has_xp
	var y_cap := y_full and not has_yp

	var bx0 := minf(48.0 * (u_min - t * 0.5), 48.0 * (t * 0.5 - dmax - v_max))
	var bx1 := maxf(48.0 * (u_max + dmax - t * 0.5), 48.0 * (t * 0.5 - v_min))
	var by0 := minf(24.0 * (u_min - dmax + t * 0.5), 24.0 * (v_min - dmax + t * 0.5)) - h
	var by1 := maxf(24.0 * (u_max + t * 0.5), 24.0 * (v_max + t * 0.5))
	var px0 := clampi(int(floor(ANCHOR.x + bx0)), 0, CANVAS - 1)
	var px1 := clampi(int(ceil(ANCHOR.x + bx1)), 0, CANVAS - 1)
	var py0 := clampi(int(floor(ANCHOR.y + by0)), 0, CANVAS - 1)
	var py1 := clampi(int(ceil(ANCHOR.y + by1)), 0, CANVAS - 1)

	# Each strip is sampled as a billboard (pure screen translation of the normalised sprite), so
	# merlons / stake tips keep their authored shape; the flat-plane inverse is only used to decide
	# which strip a pixel belongs to and how deep it is.
	for py in range(py0, py1 + 1):
		var Y := float(py) + 0.5 - ANCHOR.y
		for px in range(px0, px1 + 1):
			var X := float(px) + 0.5 - ANCHOR.x
			var best_d := -1.0e9
			var best_c := Color(0, 0, 0, 0)

			var u_front := X / 48.0 + t * 0.5
			var row_x := X * 0.5 + 24.0 * t - Y
			if row_x >= 0.0:
				var d_x := maxf(0.0, (row_x - h) / 48.0)
				var u_along := u_front - d_x
				if u_along >= u_min and u_along < u_max:
					var c := _tex(tile, X + 48.0 * (0.5 + t * 0.5), row_x)
					if c.a > 0.02:
						var dz := u_front + t * 0.5 - 2.0 * d_x
						if dz > best_d:
							best_d = dz
							best_c = c

			var v_front := t * 0.5 - X / 48.0
			var row_y := 24.0 * t - X * 0.5 - Y
			if row_y >= 0.0:
				var d_y := maxf(0.0, (row_y - h) / 48.0)
				var v_along := v_front - d_y
				if v_along >= v_min and v_along < v_max:
					var c2 := _tex(tile, -X + 48.0 * (0.5 + t * 0.5), row_y)
					if c2.a > 0.02:
						var dz2 := t * 0.5 + v_front - 2.0 * d_y
						if dz2 > best_d:
							best_d = dz2
							best_c = _shade(c2, SHADE_SIDE) if row_y < h else c2

			if x_cap:
				var vc := 0.5 - X / 48.0
				if vc >= -t * 0.5 and vc < t * 0.5:
					var yc := 24.0 * (0.5 + vc) - Y
					if yc >= 0.0 and yc < h:
						var c5 := _tex(tile, 48.0 * (t * 0.5 - vc), yc)
						if c5.a > 0.02 and 0.5 + vc > best_d:
							best_d = 0.5 + vc
							best_c = _shade(c5, SHADE_CAP)

			if y_cap:
				var uc := X / 48.0 + 0.5
				if uc >= -t * 0.5 and uc < t * 0.5:
					var yc2 := 24.0 * (uc + 0.5) - Y
					if yc2 >= 0.0 and yc2 < h:
						var c6 := _tex(tile, 48.0 * (t * 0.5 - uc), yc2)
						if c6.a > 0.02 and uc + 0.5 > best_d:
							best_d = uc + 0.5
							best_c = _shade(c6, SHADE_CAP)

			if best_c.a > 0.02:
				out.set_pixel(px, py, best_c)
	return out
