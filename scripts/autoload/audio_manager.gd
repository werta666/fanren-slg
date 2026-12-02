extends Node
## Autoload: AudioManager
## Safely loads and plays SFX from res://assets/audio/*.wav without erroring if files are absent.

const AUDIO_DIR := "res://assets/audio/"
const PLAYER_POOL_SIZE := 6
const BGM_RELAX_PLAYLIST: Array[String] = ["bgm_town", "bgm_cultivation", "bgm_peak"]
const BGM_BATTLE_TRACK := "bgm_battle"
const ATTACK_SFX_POOL: Array[String] = ["sword_slash", "sword_hit", "sword_clash", "spell_cast"]

var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0
var _cache: Dictionary = {}
var _muted: bool = false
var _bgm_player: AudioStreamPlayer = null
var _bgm_mode: String = "relax"
var _bgm_playlist_idx: int = 0
var _bgm_volume_db: float = -12.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	for i in range(PLAYER_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		add_child(p)
		_players.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BgmPlayer"
	_bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)
	if DisplayServer.get_name() != "headless":
		call_deferred("play_relax_bgm")

func _exit_tree() -> void:
	_cache.clear()
	_players.clear()
	_bgm_player = null

func play_sfx(sfx_name: String, volume_db: float = -4.0) -> void:
	if _muted or sfx_name.is_empty() or _players.is_empty():
		return
	var stream := _get_stream(sfx_name)
	if stream == null:
		return
	var player := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	player.stream = stream
	player.volume_db = volume_db
	player.play()

func play_attack_sfx(volume_db: float = -8.0, is_thunder: bool = false) -> void:
	if is_thunder:
		play_sfx("lightning_strike", volume_db)
		return
	var pick := ATTACK_SFX_POOL[_rng.randi_range(0, ATTACK_SFX_POOL.size() - 1)]
	play_sfx(pick, volume_db)

func play_relax_bgm() -> void:
	_bgm_mode = "relax"
	if BGM_RELAX_PLAYLIST.is_empty():
		return
	_bgm_playlist_idx = _bgm_playlist_idx % BGM_RELAX_PLAYLIST.size()
	play_bgm(BGM_RELAX_PLAYLIST[_bgm_playlist_idx])

func play_battle_bgm() -> void:
	_bgm_mode = "battle"
	play_bgm(BGM_BATTLE_TRACK)

func play_bgm(track_name: String, volume_db: float = -12.0) -> void:
	_bgm_volume_db = volume_db
	if _bgm_player == null or track_name.is_empty():
		return
	var stream := _get_stream(track_name)
	if stream == null:
		return
	if _bgm_player.stream == stream and _bgm_player.playing:
		return
	_bgm_player.stream = stream
	_bgm_player.volume_db = _bgm_volume_db
	if not _muted:
		_bgm_player.play()

func stop_bgm() -> void:
	if _bgm_player:
		_bgm_player.stop()

func _on_bgm_finished() -> void:
	if _muted or _bgm_player == null:
		return
	if _bgm_mode == "battle":
		play_bgm(BGM_BATTLE_TRACK, _bgm_volume_db)
	elif not BGM_RELAX_PLAYLIST.is_empty():
		_bgm_playlist_idx = (_bgm_playlist_idx + 1) % BGM_RELAX_PLAYLIST.size()
		play_bgm(BGM_RELAX_PLAYLIST[_bgm_playlist_idx], _bgm_volume_db)

func set_muted(muted: bool) -> void:
	_muted = muted
	if _bgm_player:
		_bgm_player.stream_paused = _muted

func is_muted() -> bool:
	return _muted

func _get_stream(sfx_name: String) -> AudioStream:
	if _cache.has(sfx_name):
		return _cache[sfx_name]
	for ext in [".wav", ".ogg", ".mp3"]:
		var path := "%s%s%s" % [AUDIO_DIR, sfx_name, ext]
		if ResourceLoader.exists(path):
			var res := load(path)
			if res is AudioStream:
				_cache[sfx_name] = res
				return res
	_cache[sfx_name] = null
	return null
