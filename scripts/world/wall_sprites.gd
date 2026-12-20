extends RefCounted
## Returns Pillow-generated wall tiles selected by their four-neighbour mask.
## Mask bits: 1 = +x, 2 = -x, 4 = +y, 8 = -y.

const CANVAS := 128
const ANCHOR := Vector2(64.0, 104.0)

static var _atlas_cache: Dictionary = {}
static var _mask_cache: Dictionary = {}


static func get_tex(sprite_key: String, mask: int) -> Texture2D:
	var normalized_mask := mask & 15
	var key := "%s|%d" % [sprite_key, normalized_mask]
	if _mask_cache.has(key):
		return _mask_cache[key]

	var atlas: Image = _get_atlas(sprite_key)
	if atlas == null:
		return null
	var rect := Rect2i((normalized_mask % 4) * CANVAS, int(normalized_mask / 4) * CANVAS, CANVAS, CANVAS)
	var tile := atlas.get_region(rect)
	var tex := ImageTexture.create_from_image(tile)
	_mask_cache[key] = tex
	return tex


static func get_sprite_offset(_sprite_key: String) -> Vector2:
	return Vector2(CANVAS, CANVAS) * 0.5 - ANCHOR


static func _get_atlas(sprite_key: String) -> Image:
	if _atlas_cache.has(sprite_key):
		return _atlas_cache[sprite_key]
	var path := "res://assets/sprites/generated_wall_masks/%s_atlas.png" % sprite_key
	if not ResourceLoader.exists(path):
		return null
	var resource: Resource = load(path)
	if not (resource is Texture2D):
		return null
	var image: Image = (resource as Texture2D).get_image()
	if image == null or image.is_empty():
		return null
	if image.is_compressed():
		image.decompress()
	if image.get_format() != Image.FORMAT_RGBA8:
		image.convert(Image.FORMAT_RGBA8)
	_atlas_cache[sprite_key] = image
	return image
