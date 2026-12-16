extends Control

## 标题页与开局设置共用山门背景，返回主菜单时保留已选参数。

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _main_card: PanelContainer = $CenterLayout/MainCard
@onready var _card: VBoxContainer = $CenterLayout/MainCard/CardMargin/CardVBox
@onready var _menu: VBoxContainer = _card.get_node("ButtonsBox")
@onready var _setup: VBoxContainer = _card.get_node("Setup")
@onready var _seed_input: LineEdit = _setup.get_node("SeedRow/SeedInput")
@onready var _btn_random_seed: Button = _setup.get_node("SeedRow/BtnRandomSeed")
@onready var _btn_size_512: Button = _setup.get_node("MapSizeRow/BtnSize512")
@onready var _btn_size_1024: Button = _setup.get_node("MapSizeRow/BtnSize1024")
@onready var _btn_size_2048: Button = _setup.get_node("MapSizeRow/BtnSize2048")
@onready var _btn_size_4096: Button = _setup.get_node("MapSizeRow/BtnSize4096")
@onready var _btn_neighbors_0: Button = _setup.get_node("NeighborRow/BtnNeighbors0")
@onready var _btn_neighbors_2: Button = _setup.get_node("NeighborRow/BtnNeighbors2")
@onready var _btn_neighbors_3: Button = _setup.get_node("NeighborRow/BtnNeighbors3")
@onready var _btn_pace_standard: Button = _setup.get_node("PaceRow/BtnPaceStandard")
@onready var _btn_pace_epic: Button = _setup.get_node("PaceRow/BtnPaceEpic")
@onready var _btn_new_game: Button = _menu.get_node("BtnNewGame")
@onready var _btn_load_game: Button = _menu.get_node("BtnLoadGame")
@onready var _btn_chronicle: Button = _menu.get_node("Links/BtnChronicle")
@onready var _btn_settings: Button = _menu.get_node("Links/BtnSettings")
@onready var _btn_quit: Button = _menu.get_node("Links/BtnQuit")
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
	_main_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var seal := _card.get_node("Heading/Seal") as Label
	seal.add_theme_stylebox_override("normal", XianxiaTheme.make_box(XianxiaTheme.CINNABAR, Color("#923621"), 1, 4, 4, 3))
	_btn_new_game.add_theme_color_override("font_color", XianxiaTheme.BG_CARD)
	_btn_new_game.add_theme_color_override("font_hover_color", Color("#ffda8b"))
	_btn_new_game.add_theme_color_override("font_pressed_color", Color("#efbe6e"))
	for link in [_btn_load_game, _btn_chronicle, _btn_settings, _btn_quit]:
		link.add_theme_color_override("font_hover_color", XianxiaTheme.CINNABAR)
		link.add_theme_stylebox_override("hover", XianxiaTheme.make_box(Color("#fff9e988"), Color.TRANSPARENT, 0, 4))
	XianxiaTheme.apply_button_variant(_btn_random_seed, "jade")
	var start := _setup.get_node("Actions/BtnStart") as Button
	XianxiaTheme.apply_button_variant(start, "jade")
	start.pressed.connect(_on_new_game_pressed)
	_setup.get_node("Actions/BtnBack").pressed.connect(_show_setup.bind(false))
	_btn_new_game.pressed.connect(_show_setup.bind(true))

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


func _show_setup(open: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_menu.visible = not open
	_setup.visible = open
	_card.get_node("LblSubtitle").visible = not open
	if open:
		_seed_input.grab_focus()
		_seed_input.select_all()
	else:
		_btn_new_game.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if _setup.visible and not _is_starting and event.is_action_pressed("ui_cancel"):
		_show_setup(false)
		get_viewport().set_input_as_handled()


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
