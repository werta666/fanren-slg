extends AnimatedSprite2D
class_name UnitAnimator
## Plays contract-A character sheets (`assets/anim/<id>.png` + `.json`).
## Picks `<anim>_se` / `<anim>_ne` from facing, mirrors left via flip_h,
## aligns the JSON foot pivot to the parent origin, and supports one-shot
## overrides (attack / cast / hurt / die / breakthrough).

const ANIM_DIR := "res://assets/anim/"
## Fallback chain when a sheet lacks an animation (e.g. cultivators have no `rest`).
const FALLBACK := {
	"carry_walk": "walk", "fly": "walk", "work_chop": "work_mine", "work_mine": "work_farm",
	"work_farm": "idle", "rest": "sleep", "sleep": "idle", "seclude": "meditate",
	"study": "meditate", "meditate": "idle", "craft": "cast", "breakthrough": "cast",
	"cast": "attack", "skill": "attack", "attack": "idle", "hurt": "idle", "die": "hurt",
}

static var _cache: Dictionary = {}  # id -> {"frames": SpriteFrames, "meta": Dictionary} or {}

var sheet_id: String = ""
var _meta: Dictionary = {}
var _pivot: Vector2 = Vector2.ZERO
var _frame_size: Vector2 = Vector2(64, 80)
var _base_anim: String = "idle"
var _facing: Vector2 = Vector2(1, 1)
var _once_anim: String = ""
var _once_left: float = 0.0
var _once_hold: bool = false
var _current: String = ""


func _init() -> void:
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func _load_entry(id: String) -> Dictionary:
	if _cache.has(id):
		return _cache[id]
	var entry: Dictionary = {}
	var json_path := ANIM_DIR + id + ".json"
	var png_path := ANIM_DIR + id + ".png"
	if FileAccess.file_exists(json_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
		var tex: Texture2D = _load_png(png_path)
		if parsed is Dictionary and tex != null:
			var meta: Dictionary = parsed
			var fw := int(meta.get("frame_w", 64))
			var fh := int(meta.get("frame_h", 80))
			var anims_v: Variant = meta.get("anims", {})
			var anims: Dictionary = anims_v if anims_v is Dictionary else {}
			var sf := SpriteFrames.new()
			for anim_name in anims.keys():
				var a: Dictionary = anims[anim_name]
				var key := String(anim_name)
				if not sf.has_animation(key):
					sf.add_animation(key)
				sf.set_animation_speed(key, float(a.get("fps", 8)))
				sf.set_animation_loop(key, bool(a.get("loop", true)))
				var row := int(a.get("row", 0))
				for col in range(int(a.get("frames", 1))):
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = Rect2(col * fw, row * fh, fw, fh)
					sf.add_frame(key, at)
			if not anims.is_empty():
				entry = {"frames": sf, "meta": meta}
	_cache[id] = entry
	return entry


static func _load_png(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			return res
	if FileAccess.file_exists(path):  # not yet imported (fresh art, headless runs)
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func sheet_exists(id: String) -> bool:
	return not _load_entry(id).is_empty()


## Loads sheet `id`; returns false (and hides) when no sheet exists.
func load_sheet(id: String) -> bool:
	if id == sheet_id and sprite_frames != null:
		return true
	var entry := _load_entry(id)
	if entry.is_empty():
		sheet_id = ""
		sprite_frames = null
		visible = false
		return false
	sheet_id = id
	_meta = entry["meta"]
	sprite_frames = entry["frames"]
	_frame_size = Vector2(float(_meta.get("frame_w", 64)), float(_meta.get("frame_h", 80)))
	var pv: Variant = _meta.get("pivot", [_frame_size.x * 0.5, _frame_size.y - 4.0])
	_pivot = Vector2(float(pv[0]), float(pv[1])) if pv is Array and pv.size() >= 2 else Vector2(_frame_size.x * 0.5, _frame_size.y)
	_current = ""
	visible = true
	_apply()
	return true


func has_sheet() -> bool:
	return sprite_frames != null and not sheet_id.is_empty()


## Height above the feet in local pixels (for labels / bubbles).
func head_height() -> float:
	return _pivot.y * scale.y


## Continuous state animation. `dir` = facing hint (zero keeps last facing).
func set_base(anim: String, dir: Vector2 = Vector2.ZERO) -> void:
	_base_anim = anim
	if dir.length_squared() > 0.0001:
		_facing = dir
	_apply()


func face(dir: Vector2) -> void:
	if dir.length_squared() > 0.0001:
		_facing = dir
		_apply()


## One-shot override; returns to the base animation afterwards unless `hold_last`.
func play_once(anim: String, hold_last: bool = false) -> void:
	if not has_sheet():
		return
	_once_anim = anim
	_once_hold = hold_last
	var key := _resolve(anim)
	var fps := sprite_frames.get_animation_speed(key) if not key.is_empty() else 8.0
	var n := sprite_frames.get_frame_count(key) if not key.is_empty() else 1
	_once_left = float(n) / maxf(1.0, fps)
	_current = ""
	_apply()


func is_playing_once() -> bool:
	return not _once_anim.is_empty()


func tick(dt: float) -> void:
	if _once_anim.is_empty() or _once_hold:
		return
	_once_left -= dt
	if _once_left <= 0.0:
		_once_anim = ""
		_apply()


func _resolve(anim: String) -> String:
	var suffix := "_ne" if _facing.y < -0.05 else "_se"
	var a := anim
	for _i in range(8):
		if sprite_frames.has_animation(a + suffix):
			return a + suffix
		if sprite_frames.has_animation(a + "_se"):
			return a + "_se"
		if not FALLBACK.has(a):
			break
		a = String(FALLBACK[a])
	if sprite_frames.has_animation("idle_se"):
		return "idle_se"
	var names := sprite_frames.get_animation_names()
	return String(names[0]) if names.size() > 0 else ""


func _apply() -> void:
	if not has_sheet():
		return
	flip_h = _facing.x < -0.05
	# centered=false: mirror the pivot inside the frame so the feet stay on the origin.
	offset = Vector2((_pivot.x - _frame_size.x) if flip_h else -_pivot.x, -_pivot.y)
	var key := _resolve(_once_anim if not _once_anim.is_empty() else _base_anim)
	if key.is_empty() or key == _current:
		return
	_current = key
	play(key)
