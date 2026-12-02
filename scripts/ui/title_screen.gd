extends Control

## 标题页控制器：千里江山像素全景、墨漆雕花牌匾、太极八卦金印、世界种子输入、编年史、开场过渡跳转

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _main_card: PanelContainer = $CenterLayout/MainCard
@onready var _seed_input: LineEdit = $CenterLayout/MainCard/CardMargin/CardVBox/SeedRow/SeedInput
@onready var _btn_random_seed: Button = $CenterLayout/MainCard/CardMargin/CardVBox/SeedRow/BtnRandomSeed
@onready var _btn_size_512: Button = $CenterLayout/MainCard/CardMargin/CardVBox/MapSizeRow/BtnSize512
@onready var _btn_size_1024: Button = $CenterLayout/MainCard/CardMargin/CardVBox/MapSizeRow/BtnSize1024
@onready var _btn_size_2048: Button = $CenterLayout/MainCard/CardMargin/CardVBox/MapSizeRow/BtnSize2048
@onready var _btn_size_4096: Button = $CenterLayout/MainCard/CardMargin/CardVBox/MapSizeRow/BtnSize4096
@onready var _btn_neighbors_0: Button = $CenterLayout/MainCard/CardMargin/CardVBox/NeighborRow/BtnNeighbors0
@onready var _btn_neighbors_2: Button = $CenterLayout/MainCard/CardMargin/CardVBox/NeighborRow/BtnNeighbors2
@onready var _btn_neighbors_3: Button = $CenterLayout/MainCard/CardMargin/CardVBox/NeighborRow/BtnNeighbors3
@onready var _btn_pace_standard: Button = $CenterLayout/MainCard/CardMargin/CardVBox/PaceRow/BtnPaceStandard
@onready var _btn_pace_epic: Button = $CenterLayout/MainCard/CardMargin/CardVBox/PaceRow/BtnPaceEpic
@onready var _btn_new_game: Button = $CenterLayout/MainCard/CardMargin/CardVBox/ButtonsBox/BtnNewGame
@onready var _btn_load_game: Button = $CenterLayout/MainCard/CardMargin/CardVBox/ButtonsBox/BtnLoadGame
@onready var _btn_chronicle: Button = $CenterLayout/MainCard/CardMargin/CardVBox/ButtonsBox/BtnChronicle
@onready var _btn_settings: Button = $CenterLayout/MainCard/CardMargin/CardVBox/ButtonsBox/BtnSettings
@onready var _btn_quit: Button = $CenterLayout/MainCard/CardMargin/CardVBox/ButtonsBox/BtnQuit
@onready var _cinematic_player: Node = $CinematicPlayer
@onready var _modal_chronicle: Node = $ModalChronicle
@onready var _modal_saveload: Node = $ModalSaveLoad
@onready var _modal_settings: Node = $ModalSettings

const MAIN_GAME_SCENE_PATH := "res://scenes/main_game.tscn"

var _is_starting: bool = false
var _selected_map_size: int = 1024
var _selected_neighbor_count: int = 2
var _selected_era_pace: float = 1.0


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_main_card, "lacquer")
	XianxiaTheme.apply_button_variant(_btn_random_seed, "jade")
	XianxiaTheme.apply_button_variant(_btn_new_game, "gold")
	if _btn_load_game:
		XianxiaTheme.apply_button_variant(_btn_load_game, "jade")
	XianxiaTheme.apply_button_variant(_btn_chronicle, "slate")
	if _btn_settings:
		XianxiaTheme.apply_button_variant(_btn_settings, "slate")
		XianxiaTheme.set_btn_icon(_btn_settings, "ui_icon_settings")
	XianxiaTheme.apply_button_variant(_btn_quit, "cinnabar")
	XianxiaTheme.set_btn_icon(_btn_random_seed, "ui_tab_evo")
	XianxiaTheme.set_btn_icon(_btn_new_game, "ui_icon_play")
	XianxiaTheme.set_btn_icon(_btn_chronicle, "ui_tab_chronicle")
	XianxiaTheme.set_btn_icon(_btn_quit, "ui_act_stop")

	_btn_size_512.pressed.connect(func() -> void: _select_map_size(512))
	_btn_size_1024.pressed.connect(func() -> void: _select_map_size(1024))
	_btn_size_2048.pressed.connect(func() -> void: _select_map_size(2048))
	_btn_size_4096.pressed.connect(func() -> void: _select_map_size(4096))
	_refresh_map_size_buttons()

	_btn_neighbors_0.pressed.connect(func() -> void: _select_neighbor_count(0))
	_btn_neighbors_2.pressed.connect(func() -> void: _select_neighbor_count(2))
	_btn_neighbors_3.pressed.connect(func() -> void: _select_neighbor_count(3))
	_refresh_neighbor_buttons()

	if _btn_pace_standard:
		_btn_pace_standard.pressed.connect(func() -> void: _select_era_pace(1.0))
	if _btn_pace_epic:
		_btn_pace_epic.pressed.connect(func() -> void: _select_era_pace(2.0))
	_refresh_pace_buttons()

	_randomize_seed()

	if _btn_random_seed:
		_btn_random_seed.pressed.connect(_on_random_seed_pressed)
	if _btn_new_game:
		_btn_new_game.pressed.connect(_on_new_game_pressed)
	if _btn_load_game:
		_btn_load_game.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _modal_saveload and _modal_saveload.has_method("open_modal"):
				_modal_saveload.call("open_modal", "title")
		)
	if _btn_chronicle:
		_btn_chronicle.pressed.connect(_on_chronicle_pressed)
	if _btn_settings:
		_btn_settings.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _modal_settings and _modal_settings.has_method("open_modal"):
				_modal_settings.call("open_modal")
		)
	if _btn_quit:
		_btn_quit.pressed.connect(_on_quit_pressed)
	if _cinematic_player and _cinematic_player.has_signal("transition_finished"):
		_cinematic_player.connect("transition_finished", _on_transition_finished)


func _randomize_seed() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var s := rng.randi_range(100000, 999999)
	if _seed_input:
		_seed_input.text = str(s)


func _parse_seed() -> int:
	if _seed_input == null:
		return -1
	var raw := _seed_input.text.strip_edges()
	if raw.is_empty():
		return -1
	if raw.is_valid_int():
		return absi(int(raw))
	return absi(raw.hash()) % 999999 + 1


func _on_random_seed_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_randomize_seed()


func _select_map_size(sz: int) -> void:
	AudioManager.play_sfx("ui_click")
	_selected_map_size = sz
	_refresh_map_size_buttons()


func _refresh_map_size_buttons() -> void:
	var map := {
		512: _btn_size_512,
		1024: _btn_size_1024,
		2048: _btn_size_2048,
		4096: _btn_size_4096,
	}
	for k in map.keys():
		var b: Button = map[k]
		if b:
			XianxiaTheme.apply_button_variant(b, "gold" if k == _selected_map_size else "slate")


func _select_neighbor_count(cnt: int) -> void:
	AudioManager.play_sfx("ui_click")
	_selected_neighbor_count = cnt
	_refresh_neighbor_buttons()


func _refresh_neighbor_buttons() -> void:
	var map := {
		0: _btn_neighbors_0,
		2: _btn_neighbors_2,
		3: _btn_neighbors_3,
	}
	for k in map.keys():
		var b: Button = map[k]
		if b:
			XianxiaTheme.apply_button_variant(b, "gold" if k == _selected_neighbor_count else "slate")


func _select_era_pace(mult: float) -> void:
	AudioManager.play_sfx("ui_click")
	_selected_era_pace = mult
	_refresh_pace_buttons()


func _refresh_pace_buttons() -> void:
	if _btn_pace_standard:
		XianxiaTheme.apply_button_variant(_btn_pace_standard, "gold" if is_equal_approx(_selected_era_pace, 1.0) else "slate")
	if _btn_pace_epic:
		XianxiaTheme.apply_button_variant(_btn_pace_epic, "gold" if is_equal_approx(_selected_era_pace, 2.0) else "slate")


func _on_new_game_pressed() -> void:
	if _is_starting:
		return
	_is_starting = true
	if DisplayServer.get_name() != "headless":
		ResourceLoader.load_threaded_request(MAIN_GAME_SCENE_PATH)
	AudioManager.play_sfx("era_gong")
	var seed_val := _parse_seed()
	GameState.start_new_game(seed_val, _selected_map_size, _selected_neighbor_count)
	if GameState.has_method("set_era_pace_mult"):
		GameState.set_era_pace_mult(_selected_era_pace)
	if _seed_input and _seed_input.text.strip_edges().is_empty():
		_seed_input.text = str(GameState.world_seed)

	if _cinematic_player and _cinematic_player.has_method("play_transition"):
		_cinematic_player.call("play_transition", "intro")
	else:
		_enter_main_game()


func _on_transition_finished(key: String) -> void:
	if key == "intro":
		_enter_main_game()


func _enter_main_game() -> void:
	if ResourceLoader.load_threaded_get_status(MAIN_GAME_SCENE_PATH) == ResourceLoader.THREAD_LOAD_LOADED:
		var packed := ResourceLoader.load_threaded_get(MAIN_GAME_SCENE_PATH) as PackedScene
		if packed:
			get_tree().change_scene_to_packed(packed)
			return
	get_tree().change_scene_to_file(MAIN_GAME_SCENE_PATH)


func _on_chronicle_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	if _modal_chronicle and _modal_chronicle.has_method("open_modal"):
		_modal_chronicle.call("open_modal")


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	get_tree().quit()
