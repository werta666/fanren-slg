extends RefCounted
class_name SunShadowSystem
## Dynamic sun-driven directional silhouette shadows & flat-ground AO contact.

const SeasonClimateDataScript := preload("res://scripts/data/season_climate_data.gd")
const SHADOW_SHADER_PATH := "res://assets/shaders/directional_shadow.gdshader"

const FLAT_GROUND_BUILDINGS: Array[String] = [
	"farm", "waterwheel_farm", "city_granary",
	"herb_garden", "immortal_herb_terrace", "village_herb_shed",
	"training", "duel_arena", "village_sheepfold",
]

static var _shared_material: ShaderMaterial = null
static var _flat_ao_script: GDScript = null
static var _resource_shadows: Dictionary[bool, ShaderMaterial] = {}


static func is_flat_ground_building(bid: String) -> bool:
	return bid in FLAT_GROUND_BUILDINGS


static func get_shared_material() -> ShaderMaterial:
	if _shared_material != null:
		return _shared_material
	if ResourceLoader.exists(SHADOW_SHADER_PATH):
		var sh := load(SHADOW_SHADER_PATH)
		if sh is Shader:
			_shared_material = ShaderMaterial.new()
			_shared_material.shader = sh as Shader
			_shared_material.set_shader_parameter("sun_skew_x", 0.35)
			_shared_material.set_shader_parameter("shadow_scale_y", 0.42)
			_shared_material.set_shader_parameter("shadow_color", Color(0.03, 0.04, 0.08, 0.34))
			_shared_material.set_shader_parameter("base_uv_y", 0.95)
			return _shared_material
	return null


static func update_sun(month: int, day_phase: float) -> Dictionary:
	var params: Dictionary = SeasonClimateDataScript.get_sun_params(month, day_phase)
	var mat := get_shared_material()
	if mat != null:
		mat.set_shader_parameter("sun_skew_x", float(params.get("skew_x", 0.35)))
		mat.set_shader_parameter("shadow_scale_y", float(params.get("scale_y", 0.42)))
		mat.set_shader_parameter("shadow_color", params.get("shadow_color", Color(0.03, 0.04, 0.08, 0.34)))
	var projection := Vector2(params.skew_x * 0.78, -params.scale_y)
	for sway: bool in _resource_shadows:
		var shadow := _resource_shadows[sway]
		shadow.set_shader_parameter("projection", projection)
		shadow.set_shader_parameter("shadow_color", params.shadow_color)
	return params


## Two shared materials cover vegetation and stone, independent of prop count.
static func attach_resource_shadow(parent: Node2D, sprite: Sprite2D, sway: bool) -> void:
	if not _resource_shadows.has(sway):
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/shaders/foliage_shadow.gdshader")
		material.set_shader_parameter("sway", sway)
		_resource_shadows[sway] = material
	var shadow := parent.get_node_or_null("CastShadow") as Sprite2D
	if shadow == null:
		shadow = Sprite2D.new()
		shadow.name = "CastShadow"
		shadow.z_index = -1
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		parent.add_child(shadow)
	shadow.texture = sprite.texture
	shadow.offset = sprite.offset
	shadow.material = _resource_shadows[sway]
	shadow.visible = true


static func _get_flat_ao_script() -> GDScript:
	if _flat_ao_script != null:
		return _flat_ao_script
	var s := GDScript.new()
	s.source_code = """extends Node2D
var hw: float = 46.0
var hh: float = 23.0
var offset_y: float = 0.0

func _draw() -> void:
	var c := Vector2(0.0, offset_y)
	var pts := PackedVector2Array([
		c + Vector2(0.0, -hh),
		c + Vector2(hw, 0.0),
		c + Vector2(0.0, hh),
		c + Vector2(-hw, 0.0),
	])
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(0.02, 0.03, 0.04, 0.16), 2.5)
"""
	s.reload()
	_flat_ao_script = s
	return _flat_ao_script


static func attach_cast_shadow(parent: Node2D, tex: Texture2D, sprite_offset: Vector2, is_flat: bool, is_large: bool, scale_vec: Vector2 = Vector2.ONE) -> Node2D:
	if parent == null:
		return null
	var old: Node = parent.get_node_or_null("CastShadow")
	if old != null and is_instance_valid(old):
		parent.remove_child(old)
		old.queue_free()

	if is_flat or tex == null:
		var ao := Node2D.new()
		ao.name = "CastShadow"
		ao.z_index = -1
		ao.set_script(_get_flat_ao_script())
		ao.set("hw", 90.0 if is_large else 46.0)
		ao.set("hh", 45.0 if is_large else 23.0)
		ao.set("offset_y", 0.0)
		parent.add_child(ao)
		return ao

	var sh_sp := Sprite2D.new()
	sh_sp.name = "CastShadow"
	sh_sp.texture = tex
	sh_sp.centered = true
	sh_sp.offset = sprite_offset
	sh_sp.scale = scale_vec
	sh_sp.z_index = -1
	sh_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := get_shared_material()
	if mat != null:
		sh_sp.material = mat
	else:
		sh_sp.modulate = Color(0.02, 0.03, 0.06, 0.30)
		sh_sp.scale = Vector2(scale_vec.x, scale_vec.y * 0.45)
	parent.add_child(sh_sp)
	return sh_sp
