class_name VfxLibrary
extends RefCounted
## Pixel VFX loader/spawner for pixelfx sprite sheets in res://assets/vfx/<id>.png + <id>.json.
## Missing assets never error: spawn/attach_loop return null and has() returns false.

const VFX_DIR := "res://assets/vfx/"
const DISCOVERY_PREFIXES := ["tpl_", "man_", "form_"]
## pixelfx effects are drawn at 1 px per native character pixel; characters are exported at 2x.
const PIXEL_SCALE := 2.0

# id -> {"frames": SpriteFrames, "pivot": Vector2, "size": Vector2}
static var _cache: Dictionary = {}


static func has(id: String) -> bool:
	return _get_entry(id) != null


static func list_available(prefix: String = "") -> PackedStringArray:
	var out := PackedStringArray()
	var dir := DirAccess.open(VFX_DIR)
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".json"):
			var id := fname.substr(0, fname.length() - 5)
			if prefix.is_empty() or id.begins_with(prefix):
				if FileAccess.file_exists(VFX_DIR + id + ".png"):
					out.append(id)
		fname = dir.get_next()
	dir.list_dir_end()
	out.sort()
	return out


static func preload_v7_sheets() -> int:
	var loaded := 0
	for id: String in list_available():
		for p: String in DISCOVERY_PREFIXES:
			if id.begins_with(p):
				if _get_entry(id) != null:
					loaded += 1
				break
	return loaded


static func spawn(parent: Node, id: String, pos: Vector2, opts: Dictionary = {}) -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = _make(parent, id, pos, bool(opts.get("flip", false)), float(opts.get("scale", 1.0)), int(opts.get("z", 0)))
	if sprite == null:
		return null
	_apply_tint(sprite, opts)
	sprite.animation_finished.connect(sprite.queue_free)
	sprite.play("once")
	return sprite


static func attach_loop(parent: Node, id: String, offset: Vector2, z: int = 0, opts: Dictionary = {}) -> AnimatedSprite2D:
	var sprite: AnimatedSprite2D = _make(parent, id, offset, bool(opts.get("flip", false)), float(opts.get("scale", 1.0)), z)
	if sprite == null:
		return null
	_apply_tint(sprite, opts)
	sprite.play("loop")
	return sprite


static func _apply_tint(sprite: AnimatedSprite2D, opts: Dictionary) -> void:
	if opts.has("modulate"):
		var m: Variant = opts["modulate"]
		sprite.modulate = m if m is Color else Color.from_string(String(m), Color.WHITE)
	elif opts.has("tint"):
		var t: Variant = opts["tint"]
		if t is Color:
			sprite.modulate = t
		elif typeof(t) == TYPE_STRING and not String(t).is_empty():
			sprite.modulate = Color.from_string(String(t), Color.WHITE)


static func _make(parent: Node, id: String, pos: Vector2, flip: bool, scale_mult: float, z: int) -> AnimatedSprite2D:
	if parent == null:
		return null
	var entry: Variant = _get_entry(id)
	if entry == null:
		return null
	var pivot: Vector2 = entry["pivot"]
	var size: Vector2 = entry["size"]
	var sprite := AnimatedSprite2D.new()
	sprite.name = "Vfx_" + id
	sprite.sprite_frames = entry["frames"]
	sprite.centered = false
	sprite.flip_h = flip
	# flip_h mirrors the texture inside its rect, so mirror the pivot too.
	sprite.offset = Vector2(-(size.x - pivot.x) if flip else -pivot.x, -pivot.y)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * PIXEL_SCALE * scale_mult
	sprite.position = pos
	sprite.z_index = z
	parent.add_child(sprite)
	return sprite


static func _resolve(id: String) -> String:
	# Flame ids in AlchemyFlameData already start with "flame_"; accept "flame_<flame id>" too.
	if id.begins_with("flame_flame_"):
		return id.substr(6)
	return id


static func _get_entry(id: String) -> Variant:
	var key := _resolve(id)
	if _cache.has(key):
		return _cache[key]
	var entry: Variant = _load(key)
	if entry != null:
		_cache[key] = entry
	return entry


static func _load(id: String) -> Variant:
	var json_path := VFX_DIR + id + ".json"
	var png_path := VFX_DIR + id + ".png"
	if not FileAccess.file_exists(json_path):
		return null
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if typeof(data) != TYPE_DICTIONARY:
		return null
	var tex: Texture2D = _load_texture(png_path)
	if tex == null:
		return null
	var meta: Dictionary = data.get("meta", {})
	var fx: Dictionary = meta.get("pixelfx", {})
	var frame_list: Array = data.get("frames", [])
	if frame_list.is_empty():
		return null
	var fps: float = float(fx.get("fps", 30))
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim: String in ["once", "loop"]:
		frames.add_animation(anim)
		frames.set_animation_speed(anim, fps)
		frames.set_animation_loop(anim, anim == "loop")
	for f: Variant in frame_list:
		var r: Dictionary = f["frame"]
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(float(r["x"]), float(r["y"]), float(r["w"]), float(r["h"]))
		frames.add_frame("once", atlas)
		frames.add_frame("loop", atlas)
	var fs: Array = fx.get("frameSize", [frame_list[0]["frame"]["w"], frame_list[0]["frame"]["h"]])
	var pv: Array = fx.get("pivot", [float(fs[0]) * 0.5, float(fs[1])])
	return {
		"frames": frames,
		"pivot": Vector2(float(pv[0]), float(pv[1])),
		"size": Vector2(float(fs[0]), float(fs[1])),
		"loop": bool(fx.get("loop", false)),
	}


static func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			return res
	# Not imported yet (fresh files, headless runs): read the PNG directly.
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)
