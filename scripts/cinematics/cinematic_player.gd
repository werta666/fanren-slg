extends Control
class_name CinematicPlayer

## Universal transition player for intro, ascension, and cataclysm cinematics.
## Prefers res://assets/videos/<key>.ogv via VideoStreamPlayer and falls back to
## instantiating res://scenes/cinematics/cinematic_<key>.tscn (~3.0s) if .ogv is
## unavailable or fails to start.

signal transition_finished(key: String)

const VIDEO_PATHS := {
	"intro": "res://assets/videos/intro.ogv",
	"ascension": "res://assets/videos/ascension.ogv",
	"cataclysm": "res://assets/videos/cataclysm.ogv",
}

const SCENE_PATHS := {
	"intro": "res://scenes/cinematics/cinematic_intro.tscn",
	"ascension": "res://scenes/cinematics/cinematic_ascension.tscn",
	"cataclysm": "res://scenes/cinematics/cinematic_cataclysm.tscn",
}

const CAPTIONS := {
	"intro": "【纪元零 · 荒野微末】 荒野孤烟起凡村，一锄一粟开仙途。",
	"ascension": "【纪元二 · 灵脉冲霄】 凡镇灵脉破九霄，云阶初开叩仙门。",
	"cataclysm": "【天地大劫 · 血月妖潮】 血月悬天妖潮涌，护山剑阵镇山门。",
}

const FALLBACK_DURATION_SEC := 3.0

@onready var _video_player: VideoStreamPlayer = $VideoPlayer
@onready var _fallback_host: Control = $CinematicHost
@onready var _subtitle_band: PanelContainer = $ScrollFrame/SubtitleBand
@onready var _lbl_subtitle: Label = $ScrollFrame/SubtitleBand/LblSubtitle
@onready var _btn_skip: Button = $BtnSkipCinematic

var _current_key: String = ""
var _is_playing: bool = false
var _using_video: bool = false
var _fallback_instance: Node = null
var _fallback_elapsed: float = 0.0
var _video_started_frames: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _video_player:
		_video_player.finished.connect(_on_video_finished)
	if _btn_skip:
		_btn_skip.pressed.connect(skip_transition)


func _process(delta: float) -> void:
	if not _is_playing:
		return

	if _using_video:
		_video_started_frames += 1
		if _video_player and not _video_player.is_playing():
			# If video stopped immediately within first few frames, fall back to dynamic .tscn
			if _video_started_frames <= 6:
				_switch_to_fallback(_current_key)
			else:
				_finish_transition()
	else:
		_fallback_elapsed += delta
		if _fallback_elapsed >= FALLBACK_DURATION_SEC + 0.15:
			_finish_transition()


func _input(event: InputEvent) -> void:
	if not _is_playing or not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			skip_transition()


func play_transition(key: String) -> void:
	_cleanup_active_playback()

	if not SCENE_PATHS.has(key):
		push_warning("CinematicPlayer: unknown transition key '%s'" % key)
		transition_finished.emit(key)
		return

	_current_key = key
	_is_playing = true
	_fallback_elapsed = 0.0
	_video_started_frames = 0
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP

	if _lbl_subtitle:
		_lbl_subtitle.text = CAPTIONS.get(key, "")

	if _try_play_video(key):
		_using_video = true
		# Rendered .ogv videos already bake the animated Chinese caption card from cinematic_<key>.tscn.
		if _subtitle_band:
			_subtitle_band.visible = false
	else:
		_switch_to_fallback(key)

	if _btn_skip:
		_btn_skip.grab_focus()


func skip_transition() -> void:
	if not _is_playing:
		return
	_finish_transition()


func _try_play_video(key: String) -> bool:
	if not _video_player:
		return false
	var video_path: String = VIDEO_PATHS.get(key, "")
	if video_path.is_empty() or not ResourceLoader.exists(video_path):
		return false

	var stream: Resource = ResourceLoader.load(video_path)
	if stream == null or not (stream is VideoStream):
		return false

	_video_player.stream = stream as VideoStream
	_video_player.visible = true
	_video_player.play()
	return _video_player.is_playing()


func _switch_to_fallback(key: String) -> void:
	_using_video = false
	_fallback_elapsed = 0.0
	if _video_player:
		_video_player.stop()
		_video_player.stream = null
		_video_player.visible = false

	# Dynamic scene renders its own animated Chinese title + subtitle card
	if _subtitle_band:
		_subtitle_band.visible = false

	var scene_path: String = SCENE_PATHS.get(key, "")
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		_finish_transition()
		return

	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		_finish_transition()
		return

	_fallback_instance = packed.instantiate()
	if _fallback_host:
		_fallback_host.add_child(_fallback_instance)
	else:
		add_child(_fallback_instance)

	if _fallback_instance.has_signal("sequence_finished"):
		_fallback_instance.connect("sequence_finished", _on_fallback_finished, CONNECT_ONE_SHOT)


func _on_video_finished() -> void:
	if _is_playing and _using_video:
		_finish_transition()


func _on_fallback_finished() -> void:
	if _is_playing and not _using_video:
		_finish_transition()


func _finish_transition() -> void:
	if not _is_playing:
		return
	var finished_key := _current_key
	_is_playing = false
	_current_key = ""
	_cleanup_active_playback()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	transition_finished.emit(finished_key)


func _cleanup_active_playback() -> void:
	if _video_player:
		_video_player.stop()
		_video_player.stream = null
		_video_player.visible = false
	if is_instance_valid(_fallback_instance):
		_fallback_instance.queue_free()
	_fallback_instance = null
	_using_video = false
	_fallback_elapsed = 0.0
	_video_started_frames = 0
