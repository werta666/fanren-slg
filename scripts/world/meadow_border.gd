extends Node2D
## A decorative backdrop only. The grove follows the projected edges of the
## clearing without creating any tiles, resource nodes or collision shapes.

const VERGE_WIDTH := 2
const GRASS: Array[Texture2D] = [
	preload("res://assets/tiles/tile_grass.png"),
	preload("res://assets/tiles/tile_grass_1.png"),
	preload("res://assets/tiles/tile_grass_2.png"),
	preload("res://assets/tiles/tile_grass_3.png"),
]
const FLOWERS := preload("res://assets/props/decal_flowers_1.png")
const BAMBOO := preload("res://assets/props/prop_bamboo.png")
const TUFT := preload("res://assets/props/decal_grass_tuft.png")
const MIST := preload("res://assets/shaders/meadow_mist.gdshader")

var _side: int
var _half_tile: Vector2
var _radius: Vector2
var _seed: int
var _mist: Polygon2D
var clouds := NoiseTexture2D.new()


func setup(world: Node2D) -> void:
	var bounds: Rect2i = world.generator.bounds
	var first: Vector2 = world.grid_to_world(bounds.position)
	var last: Vector2 = world.grid_to_world(bounds.end - Vector2i.ONE)
	position = (first + last) * 0.5
	_side = bounds.size.x
	_half_tile = world.grid_to_world(Vector2i.RIGHT)
	_radius = _half_tile * (_side + 2 * VERGE_WIDTH)
	_seed = world.generator.world_seed
	z_index = -1100

	if _mist == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.035
		noise.fractal_octaves = 4
		clouds.width = 256
		clouds.height = 256
		clouds.seamless = true
		clouds.noise = noise
		var mat := ShaderMaterial.new()
		mat.shader = MIST
		mat.set_shader_parameter("fog", clouds)
		_mist = Polygon2D.new()
		_mist.material = mat
		add_child(_mist)

	# One continuous band with a diamond-shaped hole. Skip shading the meadow,
	# even when the view lies entirely inside the expanded playable area.
	var vertices := _diamond(_radius)
	vertices.append_array(_diamond(_radius + Vector2(32768, 16384)))
	_mist.polygon = vertices
	_mist.polygons = [
		PackedInt32Array([0, 1, 5, 4]), PackedInt32Array([1, 2, 6, 5]),
		PackedInt32Array([2, 3, 7, 6]), PackedInt32Array([3, 0, 4, 7]),
	]
	(_mist.material as ShaderMaterial).set_shader_parameter("radius", _radius)
	queue_redraw()


func _diamond(radius: Vector2) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0, -radius.y), Vector2(radius.x, 0),
		Vector2(0, radius.y), Vector2(-radius.x, 0),
	])


func buildable_outline() -> PackedVector2Array:
	var corners := _diamond(_half_tile * _side)
	for i in corners.size():
		corners[i] += position
	return corners


# Draw only the perimeter of each decorative row. These tiles never enter
# the generator, minimap, resource index or pathfinding grid.
func _draw_verge(rng: RandomNumberGenerator) -> void:
	# Group by texture so the two rows cost six batches at every plot size.
	var batches: Dictionary[Texture2D, Array] = {}
	for texture in GRASS + [TUFT, FLOWERS]:
		batches[texture] = []
	for row in VERGE_WIDTH:
		var steps := _side + 2 * row + 1
		var corners := _diamond(_half_tile * steps)
		for side in 4:
			var a := corners[side]
			var b := corners[(side + 1) % 4]
			for i in steps:
				var p := a.lerp(b, float(i) / steps)
				var grass := GRASS[rng.randi_range(0, GRASS.size() - 1)]
				batches[grass].append(Rect2(p - _half_tile, 2 * _half_tile))
				if rng.randf() < 0.55 + 0.18 * row:
					var detail := FLOWERS if rng.randf() < 0.16 else TUFT
					var size := detail.get_size() * rng.randf_range(0.8, 1.5)
					var jitter := Vector2(rng.randf_range(-18, 18), rng.randf_range(-6, 6))
					batches[detail].append(Rect2(p + jitter - size * Vector2(0.5, 0.8), size))
	for texture in batches:
		for rect: Rect2 in batches[texture]:
			draw_texture_rect(texture, rect, false)

	# Fade from sunlit grass into bamboo shade without a hard seam.
	var inner := _diamond(_half_tile * _side)
	var outer := _diamond(_radius)
	var shade := Color("#0d403271")
	var fade := PackedColorArray([Color.TRANSPARENT, Color.TRANSPARENT, shade, shade])
	for i in 4:
		var j := (i + 1) % 4
		draw_polygon(PackedVector2Array([inner[i], inner[j], outer[j], outer[i]]), fade)


func _draw() -> void:
	if _radius == Vector2.ZERO:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	draw_colored_polygon(_diamond(_radius + Vector2(640, 320)), Color("#254d42"))
	for layer in range(3, -1, -1):
		var ring := _diamond(_radius + Vector2(2, 1) * (28 + layer * 50))
		for side in 4:
			var start := ring[side]
			var end := ring[(side + 1) % 4]
			var count := ceili(start.distance_to(end) / 47.0)
			for i in count:
				var t := (i + rng.randf_range(-0.35, 0.35)) / count
				var center := start.lerp(end, t) + Vector2(0, rng.randf_range(-16.0, 16.0))
				var size := BAMBOO.get_size() * Vector2(rng.randf_range(0.85, 1.3), rng.randf_range(0.85, 1.6))
				var tint := Color("#deffde").darkened(rng.randf_range(0.0, 0.23))
				draw_texture_rect(BAMBOO, Rect2(center - size * 0.5, size), false, tint)
	# A narrow shadow and irregular tufts soften the contact with the lawn.
	draw_colored_polygon(_diamond(_radius + Vector2(13, 6.5)), Color("#12372c99"))
	var edge := _diamond(_radius)
	for side in 4:
		var count := ceili(edge[side].distance_to(edge[(side + 1) % 4]) / 17.0)
		for i in count:
			var t := (i + rng.randf()) / count
			var base := edge[side].lerp(edge[(side + 1) % 4], t)
			var size := TUFT.get_size() * rng.randf_range(0.85, 1.8)
			var outward := Vector2(0, signf(base.y) * rng.randf_range(2.0, 10.0))
			draw_texture_rect(TUFT, Rect2(base + outward - size * Vector2(0.5, 0.85), size), false)
	# Hide branches under the transparent pixel edges of grass tiles.
	draw_colored_polygon(edge, Color("#609554"))
	_draw_verge(rng)
