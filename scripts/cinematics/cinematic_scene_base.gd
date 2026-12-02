extends Control
class_name CinematicSceneBase

## Standalone animated Chinese ink-wash cinematic scene controller.
## Has zero Autoload dependencies and supports standalone playback or movie rendering.

signal sequence_finished

@export var chapter_title: String = "纪元零 · 荒野微末"
@export var subtitle_text: String = "荒野孤烟起凡村，一锄一粟开仙途。"
@export var duration: float = 3.0
@export var zoom_from: Vector2 = Vector2(1.0, 1.0)
@export var zoom_to: Vector2 = Vector2(1.08, 1.08)
@export var pan_from: Vector2 = Vector2(0.0, 0.0)
@export var pan_to: Vector2 = Vector2(-42.0, -24.0)
@export var particle_color_start: Color = Color(0.941, 0.800, 0.478, 0.9)
@export var particle_color_end: Color = Color(0.941, 0.800, 0.478, 0.0)
@export var particle_gravity: Vector2 = Vector2(6.0, -28.0)
@export var accent_color: Color = Color(0.847, 0.682, 0.345, 1.0)
@export var target_blood_intensity: float = 0.0
@export var target_dearth_intensity: float = 0.0
@export var vignette_strength: float = 0.42

@onready var _camera_pivot: Control = $CameraPivot
@onready var _artwork: TextureRect = $CameraPivot/Artwork
@onready var _particles: CPUParticles2D = $AmbientParticles
@onready var _atmosphere: ColorRect = $AtmosphereOverlay
@onready var _seal_icon: TextureRect = $CaptionLayer/CaptionBox/HBox/SealIcon
@onready var _lbl_title: Label = $CaptionLayer/CaptionBox/HBox/VBox/LblTitle
@onready var _lbl_subtitle: Label = $CaptionLayer/CaptionBox/HBox/VBox/LblSubtitle
@onready var _caption_box: PanelContainer = $CaptionLayer/CaptionBox

var _tween: Tween = null


func _ready() -> void:
	_setup_texts()
	_setup_seal_texture()
	_setup_particles()
	_play_animation()


func _setup_texts() -> void:
	if _lbl_title:
		_lbl_title.text = chapter_title
		_lbl_title.add_theme_color_override("font_color", accent_color)
	if _lbl_subtitle:
		_lbl_subtitle.text = subtitle_text


func _setup_seal_texture() -> void:
	if not _seal_icon:
		return
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var gold := Color(0.941, 0.800, 0.478, 1.0)
	var center := Vector2(11.5, 11.5)
	for y in range(24):
		for x in range(24):
			var d := Vector2(x, y).distance_to(center)
			if d >= 7.5 and d <= 9.5:
				img.set_pixel(x, y, gold)
			elif abs(x - 11.5) < 1.2 and d < 7.0:
				img.set_pixel(x, y, gold)
			elif abs(y - 11.5) < 1.2 and d < 7.0:
				img.set_pixel(x, y, gold)
	_seal_icon.texture = ImageTexture.create_from_image(img)


func _setup_particles() -> void:
	if not _particles:
		return
	_particles.gravity = particle_gravity
	var grad := Gradient.new()
	grad.set_color(0, particle_color_start)
	grad.set_color(1, particle_color_end)
	_particles.color_ramp = grad
	_particles.emitting = true


func _play_animation() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()

	if _camera_pivot:
		_camera_pivot.pivot_offset = Vector2(640.0, 360.0)
		_camera_pivot.scale = zoom_from
		_camera_pivot.position = pan_from

	var scroll_mat := _artwork.material as ShaderMaterial if _artwork else null
	if scroll_mat:
		scroll_mat.set_shader_parameter("progress", 0.18)

	var atmo_mat := _atmosphere.material as ShaderMaterial if _atmosphere else null
	if atmo_mat:
		atmo_mat.set_shader_parameter("vignette_strength", vignette_strength)
		atmo_mat.set_shader_parameter("blood_intensity", target_blood_intensity * 0.4)
		atmo_mat.set_shader_parameter("dearth_intensity", target_dearth_intensity * 0.4)

	if _caption_box:
		_caption_box.modulate.a = 0.0

	_tween = create_tween()
	_tween.set_parallel(true)

	if _camera_pivot:
		_tween.tween_property(_camera_pivot, "scale", zoom_to, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_camera_pivot, "position", pan_to, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	if scroll_mat:
		_tween.tween_method(
			func(v: float) -> void: scroll_mat.set_shader_parameter("progress", v),
			0.18,
			1.0,
			minf(0.85, duration * 0.35)
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if atmo_mat:
		_tween.tween_method(
			func(v: float) -> void: atmo_mat.set_shader_parameter("blood_intensity", v),
			target_blood_intensity * 0.4,
			target_blood_intensity,
			duration * 0.7
		)
		_tween.tween_method(
			func(v: float) -> void: atmo_mat.set_shader_parameter("dearth_intensity", v),
			target_dearth_intensity * 0.4,
			target_dearth_intensity,
			duration * 0.7
		)

	if _caption_box:
		_tween.tween_property(_caption_box, "modulate:a", 1.0, 0.55).set_delay(0.25)

	_tween.chain().tween_callback(func() -> void: sequence_finished.emit())
