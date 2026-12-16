extends Control

## 情景奇遇弹窗 (ModalEncounter) - 洞府探索 / 宗门使者附属 / 游方高人灌顶

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _panel: PanelContainer = $CenterBox/Panel
@onready var _story_box: PanelContainer = $CenterBox/Panel/Margin/VBox/StoryBox
@onready var _lbl_title: Label = $CenterBox/Panel/Margin/VBox/LblEncounterTitle
@onready var _lbl_story: RichTextLabel = $CenterBox/Panel/Margin/VBox/StoryBox/LblEncounterStory
@onready var _lbl_prompt: Label = $CenterBox/Panel/Margin/VBox/Prompt
@onready var _choices_vbox: VBoxContainer = $CenterBox/Panel/Margin/VBox/ChoicesVBox

var _encounter_id: String = ""
var _pending_return_uid: int = -1


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(_panel, "scroll")
	XianxiaTheme.apply_panel_variant(_story_box, "card")
	_panel.custom_minimum_size = Vector2(640, 0)
	_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if _lbl_story:
		_lbl_story.fit_content = true
		_lbl_story.scroll_active = false
		_lbl_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lbl_story.custom_minimum_size = Vector2(588, 60)
		_lbl_story.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	visible = false


func open_modal(enc: Dictionary) -> void:
	if enc.is_empty():
		return
	_encounter_id = String(enc.get("id", ""))
	var ekind := String(enc.get("kind", ""))
	_pending_return_uid = int(enc.get("explorer_uid", -1)) if ekind in ["cave_explore", "cave_outcome"] else -1
	if _lbl_title:
		var def_title: String = "村中要务" if GameState.is_mortal_stage() else "山野仙缘奇遇"
		_lbl_title.text = String(enc.get("title", def_title))
	if _lbl_prompt:
		_lbl_prompt.text = "请%s定夺：" % GameState.get_leader_title()
	if _lbl_story:
		_lbl_story.text = String(enc.get("story", ""))
	if bool(enc.get("auto_outcome", false)):
		_show_outcome(String(enc.get("story", "")))
		visible = true
		return

	if _choices_vbox:
		for c in _choices_vbox.get_children():
			_choices_vbox.remove_child(c)
			c.queue_free()
		var choices: Array = enc.get("choices", [])
		var raw_choices: Array = enc.get("raw_choices", [])
		for i in range(choices.size()):
			var ch: Dictionary = choices[i]
			var raw_ch: Dictionary = raw_choices[i] if i < raw_choices.size() and raw_choices[i] is Dictionary else {}
			var cid: String = String(ch.get("id", ""))
			var cost: Dictionary = raw_ch.get("cost", ch.get("cost", {}))
			var karma := String(raw_ch.get("karma_followup", ch.get("karma_followup", "")))
			var affordable := cost.is_empty() or GameState.can_afford(cost)
			var btn := Button.new()
			btn.name = "BtnEncounterChoice_%d" % i
			btn.custom_minimum_size = Vector2(588, 44)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.add_theme_font_size_override("font_size", 13)
			var suffix := ""
			if not cost.is_empty():
				var c_parts: Array[String] = []
				for ck in cost.keys():
					c_parts.append("%s×%d" % [GameData.get_res_cn(String(ck)), int(cost[ck])])
				suffix += " [耗: %s]" % " ".join(c_parts)
			if not karma.is_empty():
				suffix += " [因果]"
			btn.text = String(ch.get("label", cid)) + suffix
			if not karma.is_empty():
				btn.tooltip_text = "因果伏笔：未来将触发后续际遇"
			var variant := "cinnabar" if (cid == "decline" or cid == "leave_cave" or not affordable) else ("gold" if i == 0 else "jade")
			XianxiaTheme.apply_button_variant(btn, variant)
			var eid_copy := _encounter_id
			var cid_copy := cid
			btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				var outcome := GameState.respond_encounter(eid_copy, cid_copy)
				if outcome == "__DISPATCHED__" or outcome == "__ENTERED_CAVE_WORLD__" or cid_copy in ["leave_cave", "decline"] or outcome.is_empty():
					_pending_return_uid = -1
					visible = false
					return
				_show_outcome(outcome)
			)
			_choices_vbox.add_child(btn)

	visible = true


func _show_outcome(outcome: String) -> void:
	if _lbl_title and not _lbl_title.text.begins_with("【结果"):
		_lbl_title.text = "【结果回报】" + _lbl_title.text
	if _lbl_story:
		_lbl_story.text = outcome
	if _choices_vbox:
		for c in _choices_vbox.get_children():
			_choices_vbox.remove_child(c)
			c.queue_free()
		var ok_btn := Button.new()
		ok_btn.name = "BtnEncounterConfirm"
		ok_btn.custom_minimum_size = Vector2(588, 42)
		ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ok_btn.add_theme_font_size_override("font_size", 14)
		ok_btn.text = "确认收下并归宗"
		XianxiaTheme.apply_button_variant(ok_btn, "gold")
		ok_btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var ruid := _pending_return_uid
			_pending_return_uid = -1
			if ruid >= 0:
				GameState.confirm_cave_return(ruid)
			visible = false
		)
		_choices_vbox.add_child(ok_btn)
