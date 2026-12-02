extends Control

## 四大天地大劫法典两难抉择弹窗 (ModalCataclysm)

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _story_box: PanelContainer = $CenterBox/Panel/Margin/VBox/StoryBox
@onready var _lbl_tag: Label = $CenterBox/Panel/Margin/VBox/LblCataclysmTag
@onready var _lbl_title: Label = $CenterBox/Panel/Margin/VBox/LblCataclysmTitle
@onready var _lbl_story: Label = $CenterBox/Panel/Margin/VBox/StoryBox/LblCataclysmStory
@onready var _choices_vbox: VBoxContainer = $CenterBox/Panel/Margin/VBox/ChoicesVBox

var _current_cataclysm_id: String = ""


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "lacquer")
	XianxiaTheme.apply_panel_variant(_story_box, "card")
	visible = false


func open_modal(cataclysm_id: String, cdata: Dictionary) -> void:
	_current_cataclysm_id = cataclysm_id
	if _lbl_tag:
		_lbl_tag.text = String(cdata.get("tag", "天地大劫"))
	if _lbl_title:
		_lbl_title.text = String(cdata.get("title", ""))
	if _lbl_story:
		_lbl_story.text = String(cdata.get("story", ""))

	if _choices_vbox:
		for c in _choices_vbox.get_children():
			c.queue_free()
		var choices: Array = cdata.get("choices", [])
		for i in range(choices.size()):
			var ch: Dictionary = choices[i]
			var btn := Button.new()
			btn.name = "BtnCataclysmChoice_%d" % i
			btn.custom_minimum_size = Vector2(0, 56)
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.text = "%s\n-> 后果预演：%s" % [String(ch.get("label", "")), String(ch.get("outcome", ""))]
			XianxiaTheme.apply_button_variant(btn, "gold" if i == 0 else "slate")
			var choice_id: String = ch.get("id", "")
			btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("era_gong")
				visible = false
				GameState.resolve_cataclysm_choice(_current_cataclysm_id, choice_id)
			)
			_choices_vbox.add_child(btn)

	visible = true
