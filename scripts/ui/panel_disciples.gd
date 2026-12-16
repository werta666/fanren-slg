extends PanelContainer

## 生灵谱系 · 传道授法面板 (PanelDisciples) - 顶部名片卡 + 4 子页签（命格属性 / 功法破境 / 淬体疗养 / 社交族谱）

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")
const ManualVfxData := preload("res://scripts/data/manual_vfx_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")

const PILL_OPTIONS: Array[String] = ["", "pill_juqi", "pill_zhuji", "pill_jiejin", "pill_huaying", "pill_xisui", "pill_dujie"]

@onready var _btn_filter_all: Button = $Margin/VBox/Header/FilterRow/BtnFilterAll
@onready var _btn_filter_cult: Button = $Margin/VBox/Header/FilterRow/BtnFilterCult
@onready var _btn_filter_mortal: Button = $Margin/VBox/Header/FilterRow/BtnFilterMortal
@onready var _lbl_panel_title: Label = $Margin/VBox/Header/Title
@onready var _btn_filter_breed: Button = $Margin/VBox/Header/FilterRow/BtnFilterBreed
@onready var _btn_sort_mode: Button = $Margin/VBox/Header/FilterRow/BtnSortMode
@onready var _btn_recruit: Button = $Margin/VBox/Header/BtnRecruitDisciple
@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseDisciples
@onready var _lbl_count: Label = $Margin/VBox/Header/LblDiscipleCount
@onready var _list_vbox: VBoxContainer = $Margin/VBox/BodySplit/LeftScroll/DisciplesVBox

@onready var _header_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/HeaderCard
@onready var _lbl_name_realm: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/TopRow/LblNameRealm
@onready var _lbl_realm_badge: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/TopRow/LblRealmBadge
@onready var _lbl_origin_meta: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/MetaRow/LblOriginMeta
@onready var _lifespan_bar: ProgressBar = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/MetaRow/LifespanBar
@onready var _lbl_tag_personality: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/TagsRow/LblTagPersonality
@onready var _lbl_tag_health: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/TagsRow/LblTagHealth
@onready var _lbl_tag_whereabouts: Label = $Margin/VBox/BodySplit/RightPane/HeaderCard/VBox/TagsRow/LblTagWhereabouts

@onready var _btn_sub_stats: Button = $Margin/VBox/BodySplit/RightPane/SubTabs/BtnSubTabStats
@onready var _btn_sub_gear: Button = $Margin/VBox/BodySplit/RightPane/SubTabs/BtnSubTabGear
@onready var _btn_sub_body: Button = $Margin/VBox/BodySplit/RightPane/SubTabs/BtnSubTabBody
@onready var _btn_sub_social: Button = $Margin/VBox/BodySplit/RightPane/SubTabs/BtnSubTabSocial

@onready var _tab_stats: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats
@onready var _bars_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/BarsCard
@onready var _stats_bars_grid: GridContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/BarsCard/StatsBarsGrid
@onready var _root_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/TraitRow/RootCard
@onready var _lbl_root_card: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/TraitRow/RootCard/LblRootCard
@onready var _physique_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/TraitRow/PhysiqueCard
@onready var _lbl_physique_card: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabStats/TraitRow/PhysiqueCard/LblPhysiqueCard

@onready var _tab_gear: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear
@onready var _lbl_qi_title: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/LblQiTitle
@onready var _qi_exp_bar: ProgressBar = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/QiExpBar
@onready var _qi_breakdown_box: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/QiBreakdownBox
@onready var _lbl_qi_breakdown: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/QiBreakdownBox/LblQiBreakdown
@onready var _opt_manual: OptionButton = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearGrid/OptManual
@onready var _opt_artifact: OptionButton = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearGrid/OptArtifact
@onready var _opt_break_pill: OptionButton = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearGrid/PillRow/OptBreakPill
@onready var _chk_flame_pill: CheckBox = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearGrid/PillRow/ChkFlamePill
@onready var _lbl_inv_hint: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/LblInventoryHint
@onready var _lbl_fit_badge: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/BadgesRow/LblFitScore
@onready var _lbl_leap_badge: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/BadgesRow/LblLeapBadge
@onready var _clash_box: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/ClashAlertBox
@onready var _lbl_clash: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/ClashAlertBox/LblClashAlert
@onready var _break_breakdown_box: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/BreakBreakdownBox
@onready var _lbl_break_breakdown: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/BreakBreakdownBox/LblBreakBreakdown
@onready var _btn_induct: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearActionsRow/BtnInduct
@onready var _btn_breakthrough: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabGear/GearActionsRow/BtnBreakthrough

@onready var _tab_body: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody
@onready var _gates_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/GatesCard
@onready var _gates_vbox: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/GatesCard/GatesVBox
@onready var _btn_use_xisui: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/BodyActionsRow/BtnUseXisui
@onready var _btn_temper_body: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/BodyActionsRow/BtnTemperBody
@onready var _btn_cure_illness: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/BodyActionsRow/BtnCureIllness
@onready var _btn_heal_injury: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/BodyActionsRow/BtnHealInjury
@onready var _btn_command_rest: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabBody/BodyActionsRow/BtnCommandRest

@onready var _tab_social: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial
@onready var _family_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/FamilyCard
@onready var _lbl_lineage: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/FamilyCard/LblLineage
@onready var _bonds_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/BondsCard
@onready var _bonds_vbox: VBoxContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/BondsCard/BondsVBox
@onready var _marry_card: PanelContainer = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/MarryCard
@onready var _opt_spouse: OptionButton = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/MarryCard/VBox/MarryRow/OptSpouseCandidate
@onready var _btn_marry: Button = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/MarryCard/VBox/MarryRow/BtnMarry
@onready var _lbl_marry_eval: Label = $Margin/VBox/BodySplit/RightPane/TabScroll/TabStack/TabSocial/MarryCard/VBox/LblMarryEval

var _selected_uid: int = -1
var _filter_mode: String = "all"
var _sort_mode: String = "default"
var _sub_tab: String = "stats"
var _manual_ids: Array[String] = []
var _artifact_ids: Array[String] = []
var _spouse_uids: Array[int] = []
var _suppress_gear_signal: bool = false
var _world_map: Node = null
var _refresh_queued: bool = false
var _btn_auto_assign_all: Button = null
var _btn_tournament: Button = null
var _btn_militia_toggle: Button = null
var _btn_militia_mode: Button = null
var _btn_heal_congenital: Button = null
var _btn_banish_resident: Button = null
var _opt_mortal_troop: OptionButton = null
var _mortal_troop_ids: Array[String] = []
var _tomb_box: PanelContainer = null
var _lbl_tomb_status: Label = null
var _btn_tomb_dig: Button = null
var _btn_tomb_fuse: Button = null
var _lbl_manual_vfx_tag: Label = null


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "scroll")
	for card in [_header_card, _bars_card, _root_card, _physique_card, _qi_breakdown_box, _break_breakdown_box, _gates_card, _family_card, _bonds_card, _marry_card]:
		XianxiaTheme.apply_panel_variant(card, "card")
	XianxiaTheme.apply_bar_variant(_lifespan_bar, "gold")
	_lifespan_bar.custom_minimum_size = Vector2(120, 12)
	if _lbl_origin_meta:
		_lbl_origin_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lbl_origin_meta.clip_text = true
	XianxiaTheme.apply_bar_variant(_qi_exp_bar, "jade")

	XianxiaTheme.apply_button_variant(_btn_recruit, "gold")
	XianxiaTheme.set_btn_icon(_btn_recruit, "ui_tab_disciples")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_button_variant(_btn_induct, "jade")
	XianxiaTheme.apply_button_variant(_btn_breakthrough, "jade")
	XianxiaTheme.set_btn_icon(_btn_breakthrough, "ui_icon_play")

	XianxiaTheme.apply_compact_button_variant(_btn_use_xisui, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_temper_body, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_cure_illness, "jade")
	XianxiaTheme.set_btn_icon(_btn_cure_illness, "ui_icon_medicine")
	XianxiaTheme.apply_compact_button_variant(_btn_heal_injury, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_command_rest, "jade")
	XianxiaTheme.set_btn_icon(_btn_command_rest, "ui_icon_mood")
	XianxiaTheme.apply_compact_button_variant(_btn_marry, "gold")

	_btn_filter_all.pressed.connect(func() -> void: _set_filter("all"))
	_btn_filter_cult.pressed.connect(func() -> void: _set_filter("cult"))
	if _btn_filter_mortal:
		_btn_filter_mortal.pressed.connect(func() -> void: _set_filter("mortal"))
	_btn_filter_breed.pressed.connect(func() -> void: _set_filter("breed"))
	if _btn_sort_mode:
		_btn_sort_mode.pressed.connect(func() -> void: _cycle_sort_mode())

	_btn_sub_stats.pressed.connect(func() -> void: _set_sub_tab("stats"))
	_btn_sub_gear.pressed.connect(func() -> void: _set_sub_tab("gear"))
	_btn_sub_body.pressed.connect(func() -> void: _set_sub_tab("body"))
	_btn_sub_social.pressed.connect(func() -> void: _set_sub_tab("social"))

	if _btn_recruit:
		_btn_recruit.pressed.connect(_on_recruit_pressed)
		var hdr := _btn_recruit.get_parent()
		if hdr:
			_btn_auto_assign_all = Button.new()
			_btn_auto_assign_all.name = "BtnAutoAssignAll"
			_btn_auto_assign_all.custom_minimum_size = Vector2(106, 30)
			_btn_auto_assign_all.add_theme_font_size_override("font_size", 11)
			_btn_auto_assign_all.text = "一键全宗配法"
			_btn_auto_assign_all.tooltip_text = "按灵根、血脉与职责自动为全宗修士匹配最优已藏功法"
			XianxiaTheme.apply_compact_button_variant(_btn_auto_assign_all, "jade")
			_btn_auto_assign_all.pressed.connect(_on_auto_assign_all_pressed)
			hdr.add_child(_btn_auto_assign_all)
			if _btn_close and _btn_close.get_parent() == hdr:
				hdr.move_child(_btn_auto_assign_all, _btn_close.get_index())
			_btn_tournament = Button.new()
			_btn_tournament.name = "BtnSectTournament"
			_btn_tournament.custom_minimum_size = Vector2(138, 30)
			_btn_tournament.add_theme_font_size_override("font_size", 11)
			_btn_tournament.text = "宗门大比（3年一届）"
			_btn_tournament.tooltip_text = "举办宗门大比，角逐前三甲，奖励灵石、贡献与忠诚度"
			XianxiaTheme.apply_compact_button_variant(_btn_tournament, "gold")
			_btn_tournament.pressed.connect(_on_tournament_pressed)
			hdr.add_child(_btn_tournament)
			if _btn_close and _btn_close.get_parent() == hdr:
				hdr.move_child(_btn_tournament, _btn_close.get_index())
	var card_vbox: Node = _header_card.get_node_or_null("VBox") if _header_card else null
	if card_vbox:
		var militia_row := HBoxContainer.new()
		militia_row.name = "MilitiaRow"
		militia_row.add_theme_constant_override("separation", 6)
		_btn_militia_toggle = Button.new()
		_btn_militia_toggle.name = "BtnMilitiaToggle"
		_btn_militia_toggle.custom_minimum_size = Vector2(98, 24)
		_btn_militia_toggle.add_theme_font_size_override("font_size", 11)
		_btn_militia_toggle.text = "编入自卫队"
		_btn_militia_toggle.tooltip_text = "将当前选中成员编入或退出村落自卫队"
		XianxiaTheme.apply_compact_button_variant(_btn_militia_toggle, "jade")
		_btn_militia_toggle.pressed.connect(func() -> void:
			if _selected_uid < 0:
				return
			var sr := GameState.get_resident(_selected_uid)
			var is_mil := String(sr.get("job", "")) == "militia"
			GameState.set_resident_militia(_selected_uid, not is_mil)
			refresh()
		)
		militia_row.add_child(_btn_militia_toggle)

		_btn_militia_mode = Button.new()
		_btn_militia_mode.name = "BtnMilitiaMode"
		_btn_militia_mode.custom_minimum_size = Vector2(138, 24)
		_btn_militia_mode.add_theme_font_size_override("font_size", 11)
		_btn_militia_mode.text = "自卫队:护村巡逻"
		_btn_militia_mode.tooltip_text = "切换自卫队策略：护村巡逻 / 自动驱散山岚迷雾探荒"
		XianxiaTheme.apply_compact_button_variant(_btn_militia_mode, "gold")
		_btn_militia_mode.pressed.connect(func() -> void:
			var next_m := "scout" if GameState.militia_mode != "scout" else "patrol"
			GameState.set_militia_mode(next_m)
			refresh()
		)
		militia_row.add_child(_btn_militia_mode)

		_btn_heal_congenital = Button.new()
		_btn_heal_congenital.name = "BtnHealCongenital"
		_btn_heal_congenital.custom_minimum_size = Vector2(96, 24)
		_btn_heal_congenital.add_theme_font_size_override("font_size", 11)
		_btn_heal_congenital.text = "根治先天疾"
		_btn_heal_congenital.tooltip_text = "用洗髓丹 / 丹药灵草 / 修士运功根治先天顽疾并恢复寿元"
		XianxiaTheme.apply_compact_button_variant(_btn_heal_congenital, "jade")
		_btn_heal_congenital.pressed.connect(func() -> void:
			if _selected_uid >= 0:
				GameState.heal_congenital_trait(_selected_uid)
				refresh()
		)
		militia_row.add_child(_btn_heal_congenital)

		_btn_banish_resident = Button.new()
		_btn_banish_resident.name = "BtnBanishResident"
		_btn_banish_resident.custom_minimum_size = Vector2(82, 24)
		_btn_banish_resident.add_theme_font_size_override("font_size", 11)
		_btn_banish_resident.text = "放逐离村"
		_btn_banish_resident.tooltip_text = "将当前门人放逐离村，腾出人口名额招募新来客"
		XianxiaTheme.apply_compact_button_variant(_btn_banish_resident, "cinnabar")
		_btn_banish_resident.pressed.connect(func() -> void:
			if _selected_uid >= 0:
				GameState.banish_resident(_selected_uid)
				_selected_uid = -1
				refresh()
		)
		militia_row.add_child(_btn_banish_resident)
		card_vbox.add_child(militia_row)

		_opt_mortal_troop = OptionButton.new()
		_opt_mortal_troop.name = "OptMortalTroop"
		_opt_mortal_troop.custom_minimum_size = Vector2(220, 24)
		_opt_mortal_troop.add_theme_font_size_override("font_size", 11)
		_opt_mortal_troop.tooltip_text = "【凡俗重镇专属】列装刀盾重甲、神臂强弩、霹雳火器或破城机关车"
		_opt_mortal_troop.item_selected.connect(func(idx_t: int) -> void:
			if _suppress_gear_signal or _selected_uid < 0 or idx_t < 0 or idx_t >= _mortal_troop_ids.size():
				return
			GameState.assign_mortal_troop_class(_selected_uid, _mortal_troop_ids[idx_t])
			refresh()
		)
		card_vbox.add_child(_opt_mortal_troop)
	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	if _opt_manual:
		_opt_manual.item_selected.connect(_on_gear_changed)
	if _opt_artifact:
		_opt_artifact.item_selected.connect(_on_gear_changed)
	if _opt_break_pill:
		_opt_break_pill.item_selected.connect(func(_i: int) -> void: _refresh_selected_inspector())
	if _chk_flame_pill:
		_chk_flame_pill.toggled.connect(func(_b: bool) -> void: _refresh_selected_inspector())
	if _opt_spouse:
		_opt_spouse.item_selected.connect(func(_i: int) -> void: _refresh_marry_eval())

	if _btn_induct:
		_btn_induct.pressed.connect(_on_induct_pressed)
	if _btn_breakthrough:
		_btn_breakthrough.pressed.connect(_on_breakthrough_pressed)
	if _btn_use_xisui:
		_btn_use_xisui.pressed.connect(_on_use_xisui_pressed)
	if _btn_temper_body:
		_btn_temper_body.pressed.connect(_on_temper_pressed)
	if _btn_cure_illness:
		_btn_cure_illness.pressed.connect(_on_cure_illness_pressed)
	if _btn_heal_injury:
		_btn_heal_injury.pressed.connect(_on_heal_pressed)
	if _btn_command_rest:
		_btn_command_rest.pressed.connect(_on_command_rest_pressed)
	if _btn_marry:
		_btn_marry.pressed.connect(_on_marry_pressed)
	_build_bloodline_controls()

	GameState.residents_changed.connect(func(_r: Array) -> void:
		if visible:
			_queue_refresh()
	)
	GameState.disciples_changed.connect(func(_d: Array) -> void:
		if visible:
			_queue_refresh()
	)
	if GameState.has_signal("inventory_changed"):
		GameState.connect("inventory_changed", func() -> void:
			if visible:
				_queue_refresh()
		)
	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		if visible:
			_update_action_buttons()
			_refresh_pill_dropdown()
	)
	refresh()

func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_flush_deferred_refresh")

func _flush_deferred_refresh() -> void:
	while visible and is_inside_tree() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		await get_tree().process_frame
	if not visible or not is_inside_tree():
		_refresh_queued = false
		return
	_refresh_queued = false
	refresh()


func set_world_map(world_map: Node) -> void:
	_world_map = world_map


func focus_resident(uid: int) -> void:
	_filter_mode = "all"
	_selected_uid = uid
	refresh()


func _set_filter(mode: String) -> void:
	AudioManager.play_sfx("ui_click")
	_filter_mode = mode
	refresh()


func _set_sub_tab(tab_key: String) -> void:
	AudioManager.play_sfx("ui_click")
	_sub_tab = tab_key
	_update_sub_tab_visibility()


func _update_sub_tab_visibility() -> void:
	var mortal_only: bool = GameState.is_mortal_stage()
	if mortal_only and _sub_tab == "gear":
		_sub_tab = "stats"
	if _btn_sub_gear:
		_btn_sub_gear.visible = not mortal_only
	if _btn_sub_body:
		_btn_sub_body.text = "身躯调理" if mortal_only else "淬体疗养"
	if _btn_induct:
		_btn_induct.visible = (not mortal_only) and (_selected_uid >= 0)
	if _tab_stats: _tab_stats.visible = (_sub_tab == "stats")
	if _tab_gear: _tab_gear.visible = (_sub_tab == "gear")
	if _tab_body: _tab_body.visible = (_sub_tab == "body")
	if _tab_social: _tab_social.visible = (_sub_tab == "social")
	var sub_map := {
		"stats": _btn_sub_stats,
		"gear": _btn_sub_gear,
		"body": _btn_sub_body,
		"social": _btn_sub_social,
	}
	for k in sub_map.keys():
		var btn: Button = sub_map[k]
		if btn:
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if k == _sub_tab else "slate")


func _refresh_gear_dropdowns(sel: Dictionary) -> void:
	_manual_ids.clear()
	_artifact_ids.clear()
	var cur_manual := String(sel.get("manual", ""))
	var cur_art := String(sel.get("artifact", ""))

	if _opt_manual:
		_opt_manual.clear()
		_manual_ids.append("")
		_opt_manual.add_item("无功法（未修习）")
		var all_manuals: Dictionary = GameState.get_all_manuals()
		var candidate_ids: Array[String] = []
		for mid in GameData.ORDERED_MANUAL_IDS:
			if not mid.is_empty() and not candidate_ids.has(mid):
				candidate_ids.append(mid)
		for mid in GameState.owned_manuals:
			if not mid.is_empty() and not candidate_ids.has(mid):
				candidate_ids.append(mid)
		if not cur_manual.is_empty() and not candidate_ids.has(cur_manual):
			candidate_ids.append(cur_manual)
		var candidates: Array[Dictionary] = []
		for mid in candidate_ids:
			if mid.is_empty() or not all_manuals.has(mid):
				continue
			var is_base := mid == "basic_breath"
			var is_owned := GameState.owned_manuals.has(mid)
			var is_current := mid == cur_manual
			if is_base or is_owned or is_current:
				var m: Dictionary = all_manuals[mid]
				var fit_info := GameData.preview_manual_fit(sel, mid)
				candidates.append({
					"id": mid,
					"manual": m,
					"fit": int(fit_info.get("fit", 0)),
					"allowed": bool(fit_info.get("allowed", true)),
					"reason": String(fit_info.get("reason", "")),
				})
		candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if bool(a.get("allowed", true)) != bool(b.get("allowed", true)):
				return bool(a.get("allowed", true))
			return int(a.get("fit", 0)) > int(b.get("fit", 0))
		)
		for ci in range(candidates.size()):
			var c: Dictionary = candidates[ci]
			var mid: String = String(c.get("id", ""))
			var m: Dictionary = c.get("manual", {})
			var fit_val := int(c.get("fit", 0))
			var allowed := bool(c.get("allowed", true))
			var reason := String(c.get("reason", ""))
			_manual_ids.append(mid)
			var g_str := String(m.get("grade", ""))
			var prefix := ("[%s] " % g_str) if not g_str.is_empty() else ""
			var fit_tag := ""
			if allowed and ci == 0 and fit_val >= 65:
				fit_tag = "[契合 %d%% · 推荐]" % fit_val
			elif not reason.is_empty():
				fit_tag = "[契合 %d%% · %s]" % [fit_val, reason]
			else:
				fit_tag = "[契合 %d%%]" % fit_val
			_opt_manual.add_item("%s%s %s" % [prefix, String(m.get("name", mid)), fit_tag])

	if _opt_artifact:
		_opt_artifact.clear()
		_artifact_ids.append("")
		_opt_artifact.add_item("卸下法器（无佩戴）")
		for aid in GameData.ORDERED_ARTIFACT_IDS:
			if aid.is_empty() or not GameData.ARTIFACTS.has(aid):
				continue
			var qty := int(GameState.artifact_inventory.get(aid, 0))
			var is_cur := aid == cur_art
			if is_cur or qty > 0:
				var a: Dictionary = GameData.ARTIFACTS[aid]
				_artifact_ids.append(aid)
				var tag_qty := "已配" if is_cur and qty <= 0 else ("已配/余%d" % qty if is_cur else "余%d" % qty)
				var bp_pct := int(round((float(a.get("bonus_power", 1.0)) - 1.0) * 100.0))
				_opt_artifact.add_item("%s (%s·战+%d%%·%s)" % [String(a.get("name", aid)), String(a.get("grade", "")), bp_pct, tag_qty])

	if _lbl_inv_hint:
		var hints: Array[String] = []
		if GameState.owned_manuals.is_empty():
			hints.append("藏经库暂无正统功法，请往【丹火宗门 -> 上宗宝库】或探索洞府获取")
		if GameState.artifact_inventory.is_empty() and cur_art.is_empty():
			hints.append("法宝库房暂无实物，请在丹火宗门【百工炼器】凭图谱锻造")
		_lbl_inv_hint.text = "；".join(hints)
		_lbl_inv_hint.visible = not hints.is_empty()

	_refresh_pill_dropdown()


func _refresh_pill_dropdown() -> void:
	if _opt_break_pill == null:
		return
	var prev_idx := _opt_break_pill.selected
	_opt_break_pill.clear()
	for pid in PILL_OPTIONS:
		if pid.is_empty():
			_opt_break_pill.add_item("不使用破境丹药")
		else:
			var rcfg := GameData.get_alchemy_recipe(pid)
			var out_key := String(rcfg.get("output_key", pid))
			var cnt := int(GameState.resources.get(out_key, 0))
			_opt_break_pill.add_item("%s (余 %d · +%d%%)" % [String(rcfg.get("name", pid)), cnt, int(rcfg.get("break_bonus", 10))])
	if prev_idx >= 0 and prev_idx < PILL_OPTIONS.size():
		_opt_break_pill.selected = prev_idx
	if _chk_flame_pill:
		var fp := int(GameState.resources.get("flame_pills", 0))
		_chk_flame_pill.text = "丹纹极品丹 (+12%% · 余%d)" % fp
		_chk_flame_pill.disabled = fp <= 0
		if fp <= 0:
			_chk_flame_pill.set_pressed_no_signal(false)


func _on_recruit_pressed() -> void:
	var d := GameState.recruit_disciple(false)
	if not d.is_empty():
		_selected_uid = int(d.uid)
		refresh()


func _on_auto_assign_all_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var cnt := int(GameState.auto_assign_all_manuals()) if GameState.has_method("auto_assign_all_manuals") else 0
	if cnt <= 0:
		GameState.log_message.emit("全宗修士功法已属最优或暂无更好适配藏书。", "info")
	_queue_refresh()


func _on_tournament_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	if not GameState.has_method("hold_sect_tournament"):
		return
	var res: Variant = GameState.call("hold_sect_tournament")
	if res is Dictionary:
		var msg := str(res.get("message", ""))
		if not msg.is_empty():
			GameState.log_message.emit(msg, "gold" if bool(res.get("ok", false)) else "warn")
	refresh()


func _on_gear_changed(_idx: int) -> void:
	if _suppress_gear_signal or _selected_uid < 0:
		return
	var m_idx := _opt_manual.selected
	var a_idx := _opt_artifact.selected
	if m_idx < 0 or m_idx >= _manual_ids.size() or a_idx < 0 or a_idx >= _artifact_ids.size():
		return
	GameState.assign_disciple_gear(_selected_uid, _manual_ids[m_idx], _artifact_ids[a_idx])


func _on_induct_pressed() -> void:
	if _selected_uid < 0:
		return
	GameState.induct_cultivator(_selected_uid)
	refresh()


func _on_use_xisui_pressed() -> void:
	if _selected_uid < 0:
		return
	GameState.use_xisui_pill(_selected_uid)
	refresh()


func _on_temper_pressed() -> void:
	if _selected_uid < 0:
		return
	var tier := _pick_available_core_tier()
	GameState.temper_body_with_demon(_selected_uid, tier)
	refresh()


func _pick_available_core_tier() -> int:
	if int(GameState.resources.get("demon_core_3", 0)) > 0:
		return 3
	if int(GameState.resources.get("demon_core_2", 0)) > 0:
		return 2
	return 1


func _on_breakthrough_pressed() -> void:
	if _selected_uid < 0:
		return
	var pill_id := _get_selected_pill_id()
	var use_flame := _chk_flame_pill != null and _chk_flame_pill.button_pressed
	GameState.attempt_resident_breakthrough(_selected_uid, pill_id, use_flame)
	refresh()


func _on_cure_illness_pressed() -> void:
	if _selected_uid < 0:
		return
	GameState.cure_resident_illness(_selected_uid)
	refresh()


func _on_heal_pressed() -> void:
	if _selected_uid < 0:
		return
	GameState.heal_resident_injury(_selected_uid)
	refresh()


func _on_command_rest_pressed() -> void:
	if _selected_uid < 0:
		return
	AudioManager.play_sfx("ui_click")
	if _world_map and _world_map.has_method("command_resident_rest"):
		_world_map.call("command_resident_rest", _selected_uid)
	else:
		GameState.log_message.emit("已传令安排该成员前往茶楼歇息恢复。", "jade")
	refresh()


func _on_marry_pressed() -> void:
	if _selected_uid < 0 or _opt_spouse == null or _spouse_uids.is_empty():
		return
	var idx := _opt_spouse.selected
	if idx < 0 or idx >= _spouse_uids.size():
		return
	GameState.marry_residents(_selected_uid, _spouse_uids[idx])
	refresh()


func _get_selected_pill_id() -> String:
	if _opt_break_pill == null:
		return ""
	var idx := _opt_break_pill.selected
	if idx < 0 or idx >= PILL_OPTIONS.size():
		return ""
	var pid := PILL_OPTIONS[idx]
	if pid.is_empty():
		return ""
	var out_key := String(GameData.get_alchemy_recipe(pid).get("output_key", pid))
	return pid if int(GameState.resources.get(out_key, 0)) > 0 else ""


func refresh() -> void:
	_update_filter_styles()
	_update_sub_tab_visibility()
	_update_action_buttons()
	_refresh_resident_list()
	_refresh_selected_inspector()


func _cycle_sort_mode() -> void:
	AudioManager.play_sfx("ui_click")
	var order := ["default", "lifespan_desc", "lifespan_asc", "power_desc", "power_asc"]
	var idx := order.find(_sort_mode)
	_sort_mode = order[(idx + 1) % order.size()]
	refresh()

func _update_filter_styles() -> void:
	var mortal_only: bool = GameState.is_mortal_stage()
	if _btn_filter_cult:
		_btn_filter_cult.visible = not mortal_only
	if mortal_only and _filter_mode == "cult":
		_filter_mode = "all"
	XianxiaTheme.apply_compact_button_variant(_btn_filter_all, "gold" if _filter_mode == "all" else "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_filter_cult, "gold" if _filter_mode == "cult" else "slate")
	if _btn_filter_mortal:
		XianxiaTheme.apply_compact_button_variant(_btn_filter_mortal, "gold" if _filter_mode == "mortal" else "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_filter_breed, "gold" if _filter_mode == "breed" else "slate")
	if _btn_sort_mode:
		var slabels := {
			"default": "排序:默认",
			"lifespan_desc": "寿元↓",
			"lifespan_asc": "寿元↑",
			"power_desc": "战力↓",
			"power_asc": "战力↑",
		}
		_btn_sort_mode.text = String(slabels.get(_sort_mode, "排序:默认"))
		XianxiaTheme.apply_compact_button_variant(_btn_sort_mode, "jade" if _sort_mode != "default" else "slate")


func _update_action_buttons() -> void:
	var mortal_only: bool = GameState.is_mortal_stage()
	if _lbl_panel_title:
		_lbl_panel_title.text = "部落族谱 · 村民名录" if mortal_only else "生灵谱系 · 传道授法"
	if _btn_auto_assign_all:
		_btn_auto_assign_all.visible = not mortal_only
	if _btn_tournament:
		_btn_tournament.visible = not mortal_only
	if _btn_recruit:
		if GameState.current_era >= 2:
			_btn_recruit.text = "收徒大典 (35灵石)"
			_btn_recruit.disabled = not GameState.can_afford({"spirit_stone": 35})
		else:
			_btn_recruit.text = "凡俗招贤 (60银两)"
			_btn_recruit.disabled = not GameState.can_afford({"silver": 60})
	if _lbl_count:
		_lbl_count.text = ("村民 %d 人" % GameState.residents.size()) if mortal_only else ("生灵 %d · 修士 %d" % [GameState.residents.size(), GameState.disciples.size()])


func _get_filtered_residents() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in GameState.residents:
		if _filter_mode == "cult" and String(r.get("realm", "mortal")) == "mortal":
			continue
		if _filter_mode == "mortal" and String(r.get("realm", "mortal")) != "mortal":
			continue
		if _filter_mode == "breed" and int(r.get("age", 18)) < 16:
			continue
		out.append(r)
	if _sort_mode != "default":
		out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			match _sort_mode:
				"lifespan_desc":
					return (int(a.get("max_lifespan", 75)) - int(a.get("age", 18))) > (int(b.get("max_lifespan", 75)) - int(b.get("age", 18)))
				"lifespan_asc":
					return (int(a.get("max_lifespan", 75)) - int(a.get("age", 18))) < (int(b.get("max_lifespan", 75)) - int(b.get("age", 18)))
				"power_desc":
					return int(a.get("evaluation", {}).get("power", 25)) > int(b.get("evaluation", {}).get("power", 25))
				"power_asc":
					return int(a.get("evaluation", {}).get("power", 25)) < int(b.get("evaluation", {}).get("power", 25))
			return false
		)
	return out


func _refresh_resident_list() -> void:
	if _list_vbox == null:
		return
	for c in _list_vbox.get_children():
		_list_vbox.remove_child(c)
		c.queue_free()

	var pool := _get_filtered_residents()
	if pool.is_empty():
		var lbl := Label.new()
		lbl.text = "当前筛选下暂无生灵。"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		_list_vbox.add_child(lbl)
		return

	var found_selected := false
	for r in pool:
		if int(r.uid) == _selected_uid:
			found_selected = true
			break
	if not found_selected:
		_selected_uid = int(pool[0].uid)

	for r in pool:
		var uid := int(r.uid)
		var realm_id := String(r.get("realm", "mortal"))
		var realm_cfg := GameData.get_realm(realm_id)
		var sub_name := GameData.get_sub_stage_name(realm_id, int(r.get("sub_stage", 0)))
		var root_id := String(r.get("root_id", "mortal_none"))
		var root_label := String(GameData.SPIRIT_ROOTS.get(root_id, {}).get("label", "无根"))
		var is_sel := uid == _selected_uid

		var realm_txt := String(realm_cfg.get("name", "凡人"))
		if realm_id != "mortal":
			realm_txt += "·" + sub_name
		var tags := ""
		if int(r.get("away_months", 0)) > 0:
			tags += " [赴宗]"
		var hstate := String(r.get("health_state", "healthy"))
		if hstate in ["sick", "ill"]:
			tags += " [疾]"
		elif hstate == "elderly_frail":
			tags += " [衰]"
		if int(r.get("injury_months", 0)) > 0:
			tags += " [伤]"
		if int(r.get("spouse_id", -1)) >= 0 and _filter_mode == "breed":
			tags += " [婚]"

		var badge_tag: String = String(r.get("mortal_trait_label", "平实凡胎")).left(4) if GameState.is_mortal_stage() else root_label.left(4)
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 12)
		btn.text = "%s (%s · %s)%s" % [String(r.get("name", "无名")), realm_txt, badge_tag, tags]
		XianxiaTheme.apply_compact_button_variant(btn, "gold" if is_sel else ("jade" if realm_id != "mortal" else "slate"))
		btn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_selected_uid = uid
			refresh()
		)
		_list_vbox.add_child(btn)


func _refresh_selected_inspector() -> void:
	_update_sub_tab_visibility()
	var sel := GameState.get_resident(_selected_uid)
	if sel.is_empty():
		_lbl_name_realm.text = "未选中生灵"
		_lbl_realm_badge.text = ""
		_lbl_origin_meta.text = ""
		_btn_breakthrough.disabled = true
		_btn_induct.disabled = true
		_btn_temper_body.disabled = true
		return

	var eval: Dictionary = sel.get("evaluation", {})
	var realm_id := String(sel.get("realm", "mortal"))
	var realm_cfg := GameData.get_realm(realm_id)
	var sub_name := GameData.get_sub_stage_name(realm_id, int(sel.get("sub_stage", 0)))
	var age := int(sel.get("age", 18))
	var max_life := maxi(1, RealmData.get_max_lifespan(realm_id))
	var pill_tox := clampf(float(sel.get("pill_toxicity", 0.0)), 0.0, 100.0)

	var r_stats := GameState.get_unit_realm_stats(sel)
	var max_hp := int(round(float(r_stats.get("max_hp", 80.0))))
	var max_mp := int(round(float(r_stats.get("max_mp", 0.0))))
	var form_label := String(r_stats.get("form_label", ""))
	var form_str := (" · 法相:%s" % form_label) if not form_label.is_empty() else ""

	_lbl_name_realm.text = "%s · %s" % [String(sel.name), String(sel.get("gender", "男"))]
	_lbl_realm_badge.text = String(realm_cfg.get("name", "凡人")) + ((" · " + sub_name) if realm_id != "mortal" else "") + form_str
	_lbl_realm_badge.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if realm_id != "mortal" else XianxiaTheme.TEXT_SECONDARY)

	var origin := String(sel.get("origin", "初代先民"))
	var mtrait_lbl := String(sel.get("mortal_trait_label", "平实凡胎"))
	if GameState.is_mortal_stage():
		_lbl_origin_meta.text = "第 %d 代 · %s · 【%s】 · 寿数: %d/%d 岁 · HP %d · 战力 %d" % [
			int(sel.get("generation", 1)), origin, mtrait_lbl, age, max_life, max_hp, int(eval.get("power", 25))
		]
	else:
		_lbl_origin_meta.text = "第 %d 代 · %s · 【%s】 · 寿元: %d/%d 岁 · 丹毒: %.0f/100 · HP %d / MP %d · 战力 %d" % [
			int(sel.get("generation", 1)), origin, mtrait_lbl, age, max_life, pill_tox, max_hp, max_mp, int(eval.get("power", 25))
		]
	if _btn_militia_toggle:
		var is_m := String(sel.get("job", "")) == "militia"
		_btn_militia_toggle.disabled = false
		_btn_militia_toggle.text = "退出自卫队" if is_m else "编入自卫队"
		XianxiaTheme.apply_compact_button_variant(_btn_militia_toggle, "gold" if is_m else "jade")
	if _btn_militia_mode:
		var sc := GameState.militia_mode == "scout"
		var mc := GameState.get_militia_residents().size()
		_btn_militia_mode.text = "自卫队(%d):%s" % [mc, "自动探荒" if sc else "巡逻护村"]
		XianxiaTheme.apply_compact_button_variant(_btn_militia_mode, "jade" if sc else "gold")
	if _btn_heal_congenital:
		var is_flaw := GameState.GeneticsSystem.is_congenital_flaw(sel)
		_btn_heal_congenital.visible = is_flaw
	if _btn_banish_resident:
		_btn_banish_resident.disabled = GameState.residents.size() <= 1
	if _opt_mortal_troop:
		var show_tr := GameState.village_route == "mortal_town" or String(sel.get("mortal_troop", "none")) != "none"
		_opt_mortal_troop.visible = show_tr
		if show_tr:
			_suppress_gear_signal = true
			_opt_mortal_troop.clear()
			_mortal_troop_ids.clear()
			var cur_tr := String(sel.get("mortal_troop", "none"))
			var sel_i := 0
			for tid_m in GameData.MortalMilitaryData.ORDERED_TROOP_IDS:
				var tc: Dictionary = GameData.MortalMilitaryData.get_troop(tid_m)
				var req_t := String(tc.get("req_tech", ""))
				var ok_t := req_t.is_empty() or bool(GameState.unlocked_techs.get(req_t, false))
				var lbl_t := String(tc.get("name", tid_m))
				if not ok_t:
					lbl_t += " [需:%s]" % GameData.get_tech_cn(req_t)
				elif tid_m != "none":
					lbl_t += " (×%.2f战力)" % float(tc.get("power_mult", 1.0))
				_mortal_troop_ids.append(tid_m)
				_opt_mortal_troop.add_item(lbl_t)
				var last_i := _opt_mortal_troop.item_count - 1
				_opt_mortal_troop.set_item_disabled(last_i, not ok_t)
				if tid_m == cur_tr:
					sel_i = last_i
			_opt_mortal_troop.selected = sel_i
			_suppress_gear_signal = false
	_lifespan_bar.value = clampf(float(age) / float(max_life) * 100.0, 0.0, 100.0)

	var pcfg := _get_personality_cfg(String(sel.get("personality", "diligent")))
	_lbl_tag_personality.text = "[性格: %s]" % String(pcfg.get("label", "勤勉踏实"))
	_lbl_tag_personality.tooltip_text = String(pcfg.get("desc", ""))

	var hstate := String(sel.get("health_state", "healthy"))
	var inj_months := int(sel.get("injury_months", 0))
	if hstate in ["sick", "ill"]:
		_lbl_tag_health.text = "[健康: 染疾·%s]" % String(sel.get("illness_name", "疾厄"))
		_lbl_tag_health.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
	elif hstate == "elderly_frail":
		_lbl_tag_health.text = "[健康: 年迈体衰]"
		_lbl_tag_health.add_theme_color_override("font_color", XianxiaTheme.DEMON_ORANGE)
	elif inj_months > 0:
		_lbl_tag_health.text = "[健康: 道伤余%d月]" % inj_months
		_lbl_tag_health.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
	else:
		_lbl_tag_health.text = "[健康: 气血健旺]"
		_lbl_tag_health.add_theme_color_override("font_color", XianxiaTheme.JADE)

	var away_m := int(sel.get("away_months", 0))
	if away_m > 0:
		var a_sect := String(sel.get("away_sect_id", ""))
		_lbl_tag_whereabouts.text = "[去向: 赴上宗进修中 · 余%d月 (%s)]" % [away_m, a_sect]
		_lbl_tag_whereabouts.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	else:
		const JOBS := {"farmer": "农夫", "lumber": "樵夫", "miner": "矿工", "militia": "民兵", "idle": "待命"}
		var duty := String(JOBS.get(sel.get("job"), "劳作"))
		if realm_id != "mortal":
			duty = GameState.CULTIVATOR_ORDER_LABELS.get(sel.get("cultivator_order"), "待命")
		_lbl_tag_whereabouts.text = "[去向: 在山 · %s]" % duty
		_lbl_tag_whereabouts.add_theme_color_override("font_color", XianxiaTheme.AZURE)
	if _btn_cure_illness and realm_id != "mortal" and _btn_cure_illness.get_parent():
		var hbox := _btn_cure_illness.get_parent()
		var doc_btn: Button = hbox.get_node_or_null("BtnToggleHealerOrder")
		if doc_btn == null:
			doc_btn = Button.new()
			doc_btn.name = "BtnToggleHealerOrder"
			doc_btn.custom_minimum_size = Vector2(96, 28)
			doc_btn.add_theme_font_size_override("font_size", 11)
			hbox.add_child(doc_btn)
			doc_btn.pressed.connect(func() -> void:
				if _selected_uid < 0:
					return
				var cur_s: Dictionary = {}
				for rr in GameState.residents:
					if int(rr.get("uid", -1)) == _selected_uid:
						cur_s = rr
						break
				if cur_s.is_empty():
					return
				var next_o := "idle" if String(cur_s.get("cultivator_order", "idle")) == "heal_patients" else "heal_patients"
				GameState.set_resident_cultivator_order(_selected_uid, next_o)
				refresh()
			)
		var is_doc := String(sel.get("cultivator_order", "idle")) == "heal_patients"
		doc_btn.visible = true
		doc_btn.text = "取消行医" if is_doc else "指派行医"
		XianxiaTheme.apply_compact_button_variant(doc_btn, "gold" if is_doc else "jade")
	elif _btn_cure_illness and _btn_cure_illness.get_parent():
		var doc_btn_m: Node = _btn_cure_illness.get_parent().get_node_or_null("BtnToggleHealerOrder")
		if doc_btn_m is Control:
			(doc_btn_m as Control).visible = false

	_refresh_tab_stats(sel)
	_refresh_tab_gear(sel, eval)
	_refresh_tab_body(sel)
	_refresh_tab_social(sel)


func _refresh_tab_stats(sel: Dictionary) -> void:
	if _stats_bars_grid:
		for c in _stats_bars_grid.get_children():
			c.queue_free()
		var r_stats := GameState.get_unit_realm_stats(sel)
		var max_hp := float(r_stats.get("max_hp", 80.0))
		var max_mp := float(r_stats.get("max_mp", 0.0))
		var mp_regen := float(r_stats.get("mp_regen", 0.0))
		var mortal_stats: bool = GameState.is_mortal_stage()
		var stat_items: Array = [
			{"label": "气血", "val": max_hp, "max": maxf(max_hp, 200.0), "col": "cinnabar", "icon": ""},
			{"label": "悟性" if not mortal_stats else "聪慧", "val": float(sel.get("wuxing", 50)), "max": 100.0, "col": "jade", "icon": ""},
			{"label": "根骨" if not mortal_stats else "体魄", "val": float(sel.get("gengu", 50)), "max": 100.0, "col": "gold", "icon": ""},
			{"label": "气运" if not mortal_stats else "福缘", "val": float(sel.get("luck", sel.get("qiyun", 50))), "max": 100.0, "col": "gold", "icon": ""},
			{"label": "神识" if not mortal_stats else "敏锐", "val": float(sel.get("shenshi", 40)), "max": 100.0, "col": "jade", "icon": ""},
			{"label": "心境" if not mortal_stats else "定力", "val": float(sel.get("xinjing", 50)), "max": 100.0, "col": "jade", "icon": ""},
			{"label": "疲劳", "val": float(sel.get("fatigue", 10)), "max": 100.0, "col": "cinnabar" if float(sel.get("fatigue", 10)) >= 75.0 else "gold", "icon": ""},
			{"label": "心情", "val": float(sel.get("mood", 75)), "max": 100.0, "col": "jade" if float(sel.get("mood", 75)) >= 45.0 else "cinnabar", "icon": "ui_icon_mood"},
			{"label": "魅力", "val": float(sel.get("charm", 50)), "max": 100.0, "col": "gold", "icon": "ui_icon_charm"},
		]
		if not mortal_stats:
			stat_items.insert(1, {"label": "灵力", "val": max_mp, "max": maxf(max_mp, 100.0), "col": "jade", "icon": "", "suffix": " (+%.1f/s)" % mp_regen if mp_regen > 0.0 else ""})
		for st in stat_items:
			var row := HBoxContainer.new()
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_theme_constant_override("separation", 6)
			if not String(st.icon).is_empty():
				var ic := TextureRect.new()
				ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ic.custom_minimum_size = Vector2(16, 16)
				ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ic.texture = XianxiaTheme.load_ui_icon(String(st.icon))
				row.add_child(ic)
			var lbl := Label.new()
			lbl.custom_minimum_size = Vector2(56, 0)
			lbl.text = "%s %d" % [String(st.label), int(round(float(st.val)))]
			lbl.add_theme_font_size_override("font_size", 12)
			lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
			row.add_child(lbl)

			var bar := ProgressBar.new()
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.custom_minimum_size = Vector2(120, 10)
			bar.show_percentage = false
			bar.value = clampf(float(st.val) / float(st.max) * 100.0, 0.0, 100.0)
			XianxiaTheme.apply_bar_variant(bar, String(st.col))
			row.add_child(bar)
			_stats_bars_grid.add_child(row)

	var root_id := String(sel.get("root_id", "mortal_none"))
	var root_cfg: Dictionary = GameData.SPIRIT_ROOTS.get(root_id, {})
	var flame_id := String(sel.get("bound_flame_id", ""))
	var flame_txt := String(GameData.get_flame(flame_id).get("name", flame_id)) if not flame_id.is_empty() else "未炼化异火"
	if _lbl_root_card:
		if GameState.is_mortal_stage():
			_lbl_root_card.text = "【先天体格】凡俗血肉之躯\n天地灵气尚未显露（派自卫队探查迷雾古洞开启灵气时代）"
		else:
			_lbl_root_card.text = "【灵根卡】%s\n%s\n本命异火：%s" % [
				String(root_cfg.get("label", "凡俗无根")), String(root_cfg.get("desc", "尚无灵根感应")), flame_txt
			]

	var body_id := String(sel.get("physique", "mortal_body"))
	var body_cfg: Dictionary = GameData.PHYSIQUES.get(body_id, {})
	var rec_names: Array[String] = []
	for g in sel.get("recessive_genes", []):
		rec_names.append(String(GameData.PHYSIQUES.get(String(g), {}).get("label", String(g))))
	var rec_txt := "、".join(rec_names) if not rec_names.is_empty() else "无"
	var vessel_txt := "已开启炼体灵胚" if bool(sel.get("tempered_vessel", false)) else "未洗骨灵胚"
	var bstats := GameData.BloodlineData.get_bloodline_stats(sel)
	var loyal_tag := " | 【忠诚: 100% 永不叛离】" if bool(sel.get("loyalty_locked", false)) or int(sel.get("guardian_loyalty", 0)) >= 100 else ""
	var mtr := GameState.GeneticsSystem.get_mortal_trait_info(sel)
	if _lbl_physique_card:
		if GameState.is_mortal_stage():
			_lbl_physique_card.text = "【先民体格】%s | 出生：%s\n外貌与气力：%s（%s）\n当前尚无灵气修炼与炼体灵胚传承。" % [
				String(sel.get("origin", "初代先民")), String(sel.get("rarity_label", "凡胎")),
				String(mtr.get("label", "平实凡胎")), String(mtr.get("desc", ""))
			]
		else:
			_lbl_physique_card.text = "【体质与血脉卡】%s (%s)%s | 先天凡躯：%s（%s）\n主血脉：%s · %d成【%s】（天赋：%s +%d%%）\n隐性血脉：%s | 炼体灵胚：%s" % [
				String(body_cfg.get("label", "寻常凡胎")), String(sel.get("aptitude_grade", "凡庸")), loyal_tag,
				String(mtr.get("label", "平实凡胎")), String(mtr.get("desc", "")),
				String(bstats.type_name), int(bstats.tenths), String(bstats.tier_name), String(bstats.talent_name), int(round(float(bstats.bonus_pct))),
				rec_txt, vessel_txt
			]


func _refresh_tab_gear(sel: Dictionary, eval: Dictionary) -> void:
	var realm_id := String(sel.get("realm", "mortal"))
	var root_id := String(sel.get("root_id", "mortal_none"))
	var qi_exp := float(sel.get("qi_exp", 0.0))
	var qi_req := maxf(1.0, float(sel.get("qi_req", 100.0)))
	var m_cap := float(eval.get("mastery_cap", GameState.get_resident_mastery_cap(sel)))
	if _lbl_qi_title:
		_lbl_qi_title.text = "潜质：%s (%s) | 灵气：%.0f / %.0f | 功法熟练：%.0f%% / 上限%.0f%%" % [
			String(sel.get("aptitude_grade", "凡庸")), String(sel.get("rarity_label", "平庸凡胎")),
			qi_exp, qi_req, float(sel.get("manual_mastery", 0.0)), m_cap
		]
	if _tab_gear and _lbl_manual_vfx_tag == null:
		_lbl_manual_vfx_tag = Label.new()
		_lbl_manual_vfx_tag.name = "LblManualVfxTag"
		_lbl_manual_vfx_tag.add_theme_font_size_override("font_size", 11)
		_tab_gear.add_child(_lbl_manual_vfx_tag)
		if _lbl_qi_title:
			_tab_gear.move_child(_lbl_manual_vfx_tag, _lbl_qi_title.get_index() + 1)
	if _lbl_manual_vfx_tag:
		var cur_mid := String(sel.get("manual", ""))
		var m_dict: Dictionary = GameState.get_all_manuals().get(cur_mid, {})
		if m_dict.is_empty():
			_lbl_manual_vfx_tag.text = "主修功法：暂无（未修习）"
			_lbl_manual_vfx_tag.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
		else:
			var vfx_res := ManualVfxData.resolve_vfx(m_dict)
			var m_grade := String(m_dict.get("grade", "凡下"))
			var m_school := String(m_dict.get("school", "arcane"))
			var v_id := String(vfx_res.get("vfx_id", "tpl_qi_pulse"))
			var v_tag := "定制神通" if bool(vfx_res.get("is_custom", false)) else "流派模板"
			_lbl_manual_vfx_tag.text = "主修功法：[%s] %s · 流派:%s · 特效:%s (%s)" % [
				m_grade, String(m_dict.get("name", cur_mid)), m_school, v_id, v_tag
			]
			_lbl_manual_vfx_tag.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if bool(vfx_res.get("is_custom", false)) else XianxiaTheme.AZURE)
	if _qi_exp_bar:
		_qi_exp_bar.value = clampf((qi_exp / qi_req) * 100.0, 0.0, 100.0) if realm_id != "mortal" else 0.0

	var qi_info: Dictionary = GameData.calculate_monthly_qi_gain(sel, float(GameState.resources.get("aura", 10.0)), GameState.get_season(), GameState.buildings, GameState.equipped_card_ids)
	var qi_lines: Array = qi_info.get("lines", [])
	if _lbl_qi_breakdown:
		_lbl_qi_breakdown.text = "【月度吐纳灵气拆解】预计每月 +%.1f 灵气（顿悟率 %.1f%%）：\n%s" % [
			float(qi_info.get("total", 0.0)), float(qi_info.get("insight_chance", 0.0)) * 100.0, " | ".join(qi_lines)
		]

	_refresh_gear_dropdowns(sel)
	_suppress_gear_signal = true
	var m_idx := _manual_ids.find(String(sel.get("manual", "")))
	if m_idx >= 0 and _opt_manual:
		_opt_manual.selected = m_idx
	var a_idx := _artifact_ids.find(String(sel.get("artifact", "")))
	if a_idx >= 0 and _opt_artifact:
		_opt_artifact.selected = a_idx
	_suppress_gear_signal = false

	var fit := int(eval.get("fit", 0))
	var tone: String = String(eval.get("fit_tone", "jade"))
	var fit_col := XianxiaTheme.GOLD_BRIGHT if tone == "gold" else (XianxiaTheme.DEMON_ORANGE if tone == "demon" else (XianxiaTheme.CINNABAR if tone == "cinnabar" else XianxiaTheme.JADE))
	if _lbl_fit_badge:
		_lbl_fit_badge.text = "【契合度 %d%% · %s】" % [fit, String(eval.get("fit_grade", ""))]
		_lbl_fit_badge.add_theme_color_override("font_color", fit_col)

	var can_leap := bool(eval.get("can_leap", false))
	if _lbl_leap_badge:
		_lbl_leap_badge.visible = can_leap
		_lbl_leap_badge.text = "[越阶逆伐金色星标] 无视大境界压制"

	var clash_msg := String(eval.get("clash_alert", ""))
	if _clash_box:
		_clash_box.visible = not clash_msg.is_empty()
		if not clash_msg.is_empty():
			_clash_box.add_theme_stylebox_override("panel", XianxiaTheme.make_box(Color(0.26, 0.07, 0.07, 0.92), XianxiaTheme.CINNABAR, 2, 4, 10, 6))
			_lbl_clash.text = "[走火入魔红色警报] " + clash_msg
			_lbl_clash.add_theme_color_override("font_color", Color("#ff8b7b"))

	var pill_id := _get_selected_pill_id()
	var use_flame := _chk_flame_pill != null and _chk_flame_pill.button_pressed
	var card_bonus := 18.0 if GameState.equipped_card_ids.has("c26") else 0.0
	var bd: Dictionary = GameData.calculate_breakthrough_breakdown(sel, pill_id, float(GameState.resources.get("aura", 10.0)), use_flame, card_bonus)

	if realm_id == "mortal":
		_lbl_break_breakdown.text = "【破境概率拆解】尚属凡人：携带灵根者可点击【引入仙途】；凡庸无根者须先完成【淬体疗养】或遇高人灌顶开脉。"
		_btn_breakthrough.disabled = true
		_btn_breakthrough.text = "需先引入仙途"
	elif String(bd.get("next_realm_id", "")).is_empty():
		_lbl_break_breakdown.text = "【破境概率拆解】" + String(bd.get("warning", "已达万古道祖极巅！"))
		_btn_breakthrough.disabled = true
		_btn_breakthrough.text = "已达极巅"
	else:
		var item_parts: Array[String] = []
		for it in bd.get("items", []):
			var v := float(it.get("value", 0.0))
			var sign_str := "+%.1f%%" % v if v >= 0.0 else "%.1f%%" % v
			item_parts.append("%s %s" % [String(it.get("label", "")), sign_str])
		var warn_str := ("\n[提示] " + String(bd.warning)) if not String(bd.get("warning", "")).is_empty() else ""
		_lbl_break_breakdown.text = "【破境拆解 -> %s·%s】总成功率: %.1f%%\n%s%s" % [
			String(bd.next_realm_name), String(bd.next_sub_name), float(bd.chance_pct),
			" | ".join(item_parts), warn_str
		]
		var in_crit := qi_exp >= qi_req * 0.90
		_btn_breakthrough.disabled = not in_crit
		_btn_breakthrough.text = ("临界破境 (%.0f%%)" % float(bd.chance_pct)) if in_crit else ("未至临界 %.0f%% (≥90%%自动感悟)" % clampf((qi_exp / qi_req) * 100.0, 0.0, 99.0))

	var can_induct := realm_id == "mortal" and (root_id != "mortal_none" or bool(sel.get("empowered", false)))
	_btn_induct.disabled = not can_induct
	_btn_induct.visible = realm_id == "mortal"


func _refresh_tab_body(sel: Dictionary) -> void:
	var core_tier := _pick_available_core_tier()
	var gate: Dictionary = GameData.check_body_temper_eligibility(sel, core_tier, GameState.buildings)
	var ok := bool(gate.get("ok", false))
	var g1 := bool(gate.get("gate_health", false))
	var g2 := bool(gate.get("gate_vessel", false))
	var g3 := bool(gate.get("gate_facility", false))
	var req_gg := int(gate.get("req_gengu", 55))

	if _gates_vbox:
		for c in _gates_vbox.get_children():
			c.queue_free()
		var title := Label.new()
		title.text = "【硬核三关妖血淬体校验（当前适用 %d 阶妖丹 / 妖血）】" % core_tier
		title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		title.add_theme_font_size_override("font_size", 13)
		_gates_vbox.add_child(title)

		var gates_info := [
			[g1, "第一关·体魄心境：根骨 ≥ %d（当前 %d）、无疾无伤、未衰老、心情 ≥ 40" % [req_gg, int(sel.get("gengu", 0))]],
			[g2, "第二关·炼体灵胚：服用【淬体洗髓丹】洗骨，或先天具炼体神体/纯体脉"],
			[g3, "第三关·功法阵坛：修习《蛮牛锻骨功》等炼体功法，且宗内建成【武道体修馆/妖血炼体池】"],
		]
		for row_g in gates_info:
			var passed: bool = row_g[0]
			var lbl := Label.new()
			lbl.text = "%s %s" % ["[已达]" if passed else "[未达]", String(row_g[1])]
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if passed else XianxiaTheme.CINNABAR)
			lbl.add_theme_font_size_override("font_size", 12)
			_gates_vbox.add_child(lbl)

		var reasons: Array = gate.get("reasons", [])
		if not reasons.is_empty():
			var r_lbl := Label.new()
			r_lbl.text = "尚缺条件：" + "；".join(reasons)
			r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
			r_lbl.add_theme_font_size_override("font_size", 11)
			_gates_vbox.add_child(r_lbl)

	var xisui_qty := int(GameState.resources.get("pill_xisui", 0))
	if _btn_use_xisui:
		_btn_use_xisui.text = "服用洗髓丹 (余%d)" % xisui_qty
		_btn_use_xisui.disabled = xisui_qty <= 0

	var has_temper_mat := int(GameState.resources.get("beast_blood", 0)) >= 2 or int(GameState.resources.get("demon_core_1", 0)) > 0 or int(GameState.resources.get("demon_core_2", 0)) > 0 or int(GameState.resources.get("demon_core_3", 0)) > 0
	if _btn_temper_body:
		_btn_temper_body.disabled = (not ok) or (not has_temper_mat)
		_btn_temper_body.tooltip_text = "三关全过且备齐妖血/妖丹即可淬体" if (ok and has_temper_mat) else "需满足三关门槛并持有妖血×2或妖丹"

	var is_sick := String(sel.get("health_state", "healthy")) == "sick"
	var has_med := int(GameState.resources.get("pill", 0)) >= 1 or int(GameState.resources.get("herb", 0)) >= 2
	if _btn_cure_illness:
		_btn_cure_illness.disabled = (not is_sick) or (not has_med)
		_btn_cure_illness.text = "喂药诊治" if is_sick else "当前无疾"

	var inj_months := int(sel.get("injury_months", 0))
	if _btn_heal_injury:
		_btn_heal_injury.visible = inj_months > 0
		_btn_heal_injury.disabled = inj_months <= 0 or int(GameState.resources.get("pill", 0)) <= 0

	if _btn_command_rest:
		_btn_command_rest.disabled = int(sel.get("away_months", 0)) > 0
	_refresh_bloodline_controls(sel)


var _blood_box: PanelContainer = null
var _lbl_blood_status: Label = null
var _opt_blood_target: OptionButton = null
var _btn_blood_convert: Button = null
var _btn_blood_purify: Button = null

func _build_bloodline_controls() -> void:
	if _tab_body == null or _blood_box != null:
		return
	_blood_box = PanelContainer.new()
	XianxiaTheme.apply_panel_variant(_blood_box, "card")
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)

	_lbl_blood_status = Label.new()
	_lbl_blood_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_blood_status.add_theme_font_size_override("font_size", 11)
	_lbl_blood_status.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	vb.add_child(_lbl_blood_status)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_opt_blood_target = OptionButton.new()
	_opt_blood_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for bt in GameData.BloodlineData.ORDERED_BLOODLINE_TYPES:
		var bc: Dictionary = GameData.BLOODLINE_TYPES.get(bt, {})
		_opt_blood_target.add_item("%s (%s)" % [String(bc.get("name", bt)), String(bc.get("talent", ""))])
	row.add_child(_opt_blood_target)

	_btn_blood_convert = Button.new()
	_btn_blood_convert.custom_minimum_size = Vector2(96, 24)
	_btn_blood_convert.text = "换血重塑"
	XianxiaTheme.apply_compact_button_variant(_btn_blood_convert, "gold")
	_btn_blood_convert.pressed.connect(func() -> void:
		if _selected_uid < 0 or _opt_blood_target == null:
			return
		var idx := clampi(_opt_blood_target.selected, 0, GameData.BloodlineData.ORDERED_BLOODLINE_TYPES.size() - 1)
		var bt := GameData.BloodlineData.ORDERED_BLOODLINE_TYPES[idx]
		GameState.inject_resident_bloodline(_selected_uid, bt, 0.15)
		refresh()
	)
	row.add_child(_btn_blood_convert)

	_btn_blood_purify = Button.new()
	_btn_blood_purify.custom_minimum_size = Vector2(96, 24)
	_btn_blood_purify.text = "提纯+1成"
	XianxiaTheme.apply_compact_button_variant(_btn_blood_purify, "jade")
	_btn_blood_purify.pressed.connect(func() -> void:
		if _selected_uid < 0:
			return
		GameState.purify_resident_bloodline(_selected_uid)
		refresh()
	)
	row.add_child(_btn_blood_purify)

	vb.add_child(row)
	_blood_box.add_child(vb)
	_tab_body.add_child(_blood_box)

	if _tomb_box == null:
		_tomb_box = PanelContainer.new()
		_tomb_box.name = "UndergroundTombBox"
		XianxiaTheme.apply_panel_variant(_tomb_box, "card")
		var tvb := VBoxContainer.new()
		tvb.add_theme_constant_override("separation", 4)
		_lbl_tomb_status = Label.new()
		_lbl_tomb_status.name = "LblTombStatus"
		_lbl_tomb_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lbl_tomb_status.add_theme_font_size_override("font_size", 11)
		_lbl_tomb_status.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		tvb.add_child(_lbl_tomb_status)
		var trow := HBoxContainer.new()
		trow.add_theme_constant_override("separation", 6)
		_btn_tomb_dig = Button.new()
		_btn_tomb_dig.name = "BtnTombExcavate"
		_btn_tomb_dig.custom_minimum_size = Vector2(110, 24)
		_btn_tomb_dig.text = "深挖地下古墓"
		XianxiaTheme.apply_compact_button_variant(_btn_tomb_dig, "gold")
		_btn_tomb_dig.pressed.connect(func() -> void:
			GameState.excavate_underground_tomb()
			refresh()
		)
		trow.add_child(_btn_tomb_dig)
		_btn_tomb_fuse = Button.new()
		_btn_tomb_fuse.name = "BtnFuseBloodline"
		_btn_tomb_fuse.custom_minimum_size = Vector2(138, 24)
		_btn_tomb_fuse.text = "融合异兽血脉·学秘法"
		XianxiaTheme.apply_compact_button_variant(_btn_tomb_fuse, "jade")
		_btn_tomb_fuse.pressed.connect(func() -> void:
			if _selected_uid >= 0:
				GameState.fuse_beast_bloodline(_selected_uid)
				refresh()
		)
		trow.add_child(_btn_tomb_fuse)
		tvb.add_child(trow)
		_tomb_box.add_child(tvb)
		_tab_body.add_child(_tomb_box)
		_tab_body.move_child(_tomb_box, mini(2, _tab_body.get_child_count() - 1))

func _refresh_bloodline_controls(sel: Dictionary) -> void:
	if _blood_box == null or _lbl_blood_status == null:
		return
	var bs := GameData.BloodlineData.get_bloodline_stats(sel)
	var m_cap := GameState.get_resident_mastery_cap(sel)
	_lbl_blood_status.text = "【1~10成血脉洗礼与种族天赋】当前：%s | %d成·%s | 天赋【%s】+%d%%（功法熟练上限 %.0f%%）\n%s" % [
		String(bs.type_name), int(bs.tenths), String(bs.tier_name),
		String(bs.talent_name), int(round(float(bs.bonus_pct))), m_cap, String(bs.desc)
	]
	if _btn_blood_purify:
		_btn_blood_purify.disabled = int(bs.tenths) >= 10
		_btn_blood_purify.text = "已本源纯血" if int(bs.tenths) >= 10 else "提纯+1成"
	if _tomb_box and _lbl_tomb_status:
		var tomb: Dictionary = GameState.underground_tomb if GameState.get("underground_tomb") is Dictionary else {}
		if bool(tomb.get("discovered", false)):
			var st_i := int(tomb.get("depth_stage", 1))
			var est := int(tomb.get("essence_stock", 0))
			_lbl_tomb_status.text = "【地下古墓 · %s】第 %d/3 层 · 【%s】真血原液:%d（可融合异兽血脉并学秘法）" % [
				String(tomb.get("name", "远古墓地")), st_i, String(tomb.get("beast_name", "太古异兽")), est
			]
			if _btn_tomb_dig:
				_btn_tomb_dig.disabled = st_i >= 3
				_btn_tomb_dig.text = "古墓已掘通" if st_i >= 3 else "深挖古墓 (%d/3)" % st_i
			if _btn_tomb_fuse:
				_btn_tomb_fuse.disabled = false
		else:
			_lbl_tomb_status.text = "【村底远古墓地】尚未探明（村镇扩建至 5 座建筑或晋升城镇后，地底将显露古墓遗址）。"
			if _btn_tomb_dig:
				_btn_tomb_dig.disabled = true
			if _btn_tomb_fuse:
				_btn_tomb_fuse.disabled = float(GameState.resources.get("beast_blood", 0)) < 3.0
	_ensure_pangu_controls()
	_refresh_pangu_controls(sel)


var _pangu_box: PanelContainer = null
var _lbl_pangu_status: Label = null
var _opt_pangu_school: OptionButton = null
var _btn_pangu_main: Button = null
var _btn_pangu_co: Button = null
var _btn_pangu_silver: Button = null
var _btn_pangu_heavy: Button = null
var _btn_pangu_break: Button = null

func _ensure_pangu_controls() -> void:
	if _tab_body == null or _pangu_box != null:
		return
	_pangu_box = PanelContainer.new()
	XianxiaTheme.apply_panel_variant(_pangu_box, "card")
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)

	_lbl_pangu_status = Label.new()
	_lbl_pangu_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_pangu_status.add_theme_font_size_override("font_size", 11)
	_lbl_pangu_status.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	vb.add_child(_lbl_pangu_status)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 6)
	_opt_pangu_school = OptionButton.new()
	_opt_pangu_school.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for sid in GameData.BodyCultivationData.ORDERED_SCHOOL_IDS:
		var scfg: Dictionary = GameData.BodyCultivationData.get_school_cfg(sid)
		_opt_pangu_school.add_item("%s (%s)" % [String(scfg.get("name", sid)), String(scfg.get("desc", ""))])
	row1.add_child(_opt_pangu_school)

	_btn_pangu_main = Button.new()
	_btn_pangu_main.custom_minimum_size = Vector2(76, 24)
	_btn_pangu_main.text = "设为主修"
	XianxiaTheme.apply_compact_button_variant(_btn_pangu_main, "gold")
	_btn_pangu_main.pressed.connect(func() -> void:
		if _selected_uid < 0 or _opt_pangu_school == null or _opt_pangu_school.item_count <= 0:
			return
		var meta: Variant = _opt_pangu_school.get_item_metadata(_opt_pangu_school.selected)
		if meta == null:
			return
		GameState.set_resident_body_school(_selected_uid, String(meta), false)
		refresh()
	)
	row1.add_child(_btn_pangu_main)

	_btn_pangu_co = Button.new()
	_btn_pangu_co.custom_minimum_size = Vector2(88, 24)
	_btn_pangu_co.text = "同修/取消"
	XianxiaTheme.apply_compact_button_variant(_btn_pangu_co, "jade")
	_btn_pangu_co.pressed.connect(func() -> void:
		if _selected_uid < 0 or _opt_pangu_school == null or _opt_pangu_school.item_count <= 0:
			return
		var meta: Variant = _opt_pangu_school.get_item_metadata(_opt_pangu_school.selected)
		if meta == null:
			return
		GameState.set_resident_body_school(_selected_uid, String(meta), true)
		refresh()
	)
	row1.add_child(_btn_pangu_co)
	vb.add_child(row1)

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	_btn_pangu_silver = Button.new()
	_btn_pangu_silver.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_pangu_silver.custom_minimum_size = Vector2(0, 26)
	_btn_pangu_silver.text = "药浴 (80银+15灵石)"
	XianxiaTheme.apply_compact_button_variant(_btn_pangu_silver, "jade")
	_btn_pangu_silver.pressed.connect(func() -> void:
		if _selected_uid >= 0:
			GameState.temper_pangu_body(_selected_uid, "silver")
			refresh()
	)
	row2.add_child(_btn_pangu_silver)

	_btn_pangu_heavy = Button.new()
	_btn_pangu_heavy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_pangu_heavy.custom_minimum_size = Vector2(0, 26)
	_btn_pangu_heavy.text = "重金 (320银+60灵石)"
	XianxiaTheme.apply_compact_button_variant(_btn_pangu_heavy, "gold")
	_btn_pangu_heavy.pressed.connect(func() -> void:
		if _selected_uid >= 0:
			GameState.temper_pangu_body(_selected_uid, "heavy")
			refresh()
	)
	row2.add_child(_btn_pangu_heavy)

	_btn_pangu_break = Button.new()
	_btn_pangu_break.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_pangu_break.custom_minimum_size = Vector2(0, 26)
	_btn_pangu_break.text = "炼体破境"
	XianxiaTheme.apply_compact_button_variant(_btn_pangu_break, "gold")
	_btn_pangu_break.pressed.connect(func() -> void:
		if _selected_uid >= 0:
			GameState.temper_pangu_body(_selected_uid, "break")
			refresh()
	)
	row2.add_child(_btn_pangu_break)
	vb.add_child(row2)

	_pangu_box.add_child(vb)
	_tab_body.add_child(_pangu_box)

func _refresh_pangu_controls(sel: Dictionary) -> void:
	if _pangu_box == null or _lbl_pangu_status == null:
		return
	var unlocked_schools: Array = GameState.unlocked_body_schools if GameState.get("unlocked_body_schools") != null else []
	if _opt_pangu_school:
		_opt_pangu_school.clear()
		if unlocked_schools.is_empty():
			_opt_pangu_school.add_item("尚未遇到盘古/十二祖巫传承（探索古迹/奇遇解锁）")
		else:
			for sid_v in unlocked_schools:
				var sid := String(sid_v)
				var scfg: Dictionary = GameData.BodyCultivationData.get_school_cfg(sid)
				_opt_pangu_school.add_item("%s (%s)" % [String(scfg.get("name", sid)), String(scfg.get("desc", ""))])
				_opt_pangu_school.set_item_metadata(_opt_pangu_school.item_count - 1, sid)

	var has_school := not unlocked_schools.is_empty()
	if _btn_pangu_main:
		_btn_pangu_main.disabled = not has_school
	if _btn_pangu_co:
		_btn_pangu_co.disabled = not has_school
	if _btn_pangu_silver:
		_btn_pangu_silver.disabled = (not has_school) or not GameState.can_afford({"silver": 80, "spirit_stone": 15})
	if _btn_pangu_heavy:
		_btn_pangu_heavy.disabled = (not has_school) or not GameState.can_afford({"silver": 320, "spirit_stone": 60})

	var btier := clampi(int(sel.get("body_tier", 0)), 0, 5)
	var bprog := float(sel.get("body_progress", 0.0))
	var bbonus := GameData.BodyCultivationData.get_body_power_bonus(sel)
	var main_sc := GameData.BodyCultivationData.get_school_cfg(String(sel.get("body_school", "houtu")))
	var co_names: Array[String] = []
	for s in sel.get("body_co_schools", []):
		co_names.append(String(GameData.BodyCultivationData.get_school_cfg(String(s)).get("short", s)))
	var chk := GameData.BodyCultivationData.check_next_tier_requirements(sel, GameState.resources)
	var req_str := "未遇传承，需探索古迹/洞府解锁祖巫流派" if not has_school else "已肉体成圣极境（一力破万法）"
	if has_school and not bool(chk.get("maxed", false)):
		var rlist: Array = chk.get("reasons", [])
		req_str = ("T%d 可突破！" % int(chk.get("next_tier", btier + 1))) if bool(chk.get("ok", false)) else ("突破缺：" + "；".join(rlist))
	_lbl_pangu_status.text = "【盘古炼体流 · 十二祖巫分脉】已悟 %d/12 脉 | T%d %s | 进度 %.0f | 战力+%d | 主修:%s | 同修:%s (×%.2f)\n遗物库存：盘古遗骨%d / 精血%d / 髓玉%d | %s" % [
		unlocked_schools.size(), btier, String(bbonus.get("tier_name", "")), bprog, int(bbonus.get("flat_power", 0)),
		String(main_sc.get("short", "未修")) if has_school else "未解锁", "、".join(co_names) if not co_names.is_empty() else "无", float(bbonus.get("co_mult", 1.0)),
		int(GameState.resources.get("pangu_bone", 0)), int(GameState.resources.get("pangu_blood", 0)), int(GameState.resources.get("pangu_marrow", 0)),
		req_str
	]
	if _btn_pangu_break:
		_btn_pangu_break.disabled = (not has_school) or not bool(chk.get("ok", false))
		_btn_pangu_break.text = "已成圣" if bool(chk.get("maxed", false)) else ("破境至 T%d" % int(chk.get("next_tier", btier + 1)))


func _refresh_tab_social(sel: Dictionary) -> void:
	var father := GameState.get_resident(int(sel.get("father_id", -1)))
	var mother := GameState.get_resident(int(sel.get("mother_id", -1)))
	var spouse := GameState.get_resident(int(sel.get("spouse_id", -1)))
	var f_name := String(father.get("name", "初代")) if not father.is_empty() else "初代先民"
	var m_name := String(mother.get("name", "初代")) if not mother.is_empty() else "初代先民"
	var s_name := String(spouse.get("name", "未婚")) if not spouse.is_empty() else "未婚"
	if _lbl_lineage:
		_lbl_lineage.text = "【家族谱系】第 %d 代 | 出身:%s | 父母:%s & %s | 道侣配偶:%s | 血脉纯度:%d%%" % [
			int(sel.get("generation", 1)), String(sel.get("origin", "初代先民")),
			f_name, m_name, s_name, int(round(float(sel.get("bloodline_purity", 0.1)) * 100.0))
		]

	if _bonds_vbox:
		for c in _bonds_vbox.get_children():
			c.queue_free()
		var bh := HBoxContainer.new()
		bh.add_theme_constant_override("separation", 6)
		var ic := TextureRect.new()
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.custom_minimum_size = Vector2(16, 16)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture = XianxiaTheme.load_ui_icon("ui_icon_heart")
		bh.add_child(ic)
		var bt := Label.new()
		bt.text = "【生平社交羁绊】"
		bt.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		bt.add_theme_font_size_override("font_size", 13)
		bh.add_child(bt)
		_bonds_vbox.add_child(bh)

		var rels: Dictionary = sel.get("relationships", {})
		if rels.is_empty():
			var empty_l := Label.new()
			empty_l.text = "暂无特别生死交谊或情愫羁绊（共战妖兽或结伴求道可缔结生死之交）。"
			empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			empty_l.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			empty_l.add_theme_font_size_override("font_size", 12)
			_bonds_vbox.add_child(empty_l)
		else:
			for other_k in rels.keys():
				var other_uid := int(other_k)
				var other_res := GameState.get_resident(other_uid)
				var oname := String(other_res.get("name", "门人#%d" % other_uid)) if not other_res.is_empty() else "故人#%d" % other_uid
				var r_val: Variant = rels[other_k]
				var r_desc := ""
				if r_val is Dictionary:
					var rd: Dictionary = r_val
					var st_s := String(rd.get("status", rd.get("tag", "相识")))
					var aff_i := int(rd.get("affection", 0))
					r_desc = "%s (好感 %d)" % [st_s, aff_i] if aff_i != 0 else st_s
				else:
					r_desc = str(r_val)
				var lbl := Label.new()
				lbl.text = "- %s：【%s】" % [oname, r_desc]
				lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if r_desc.contains("生死之交") else XianxiaTheme.JADE)
				lbl.add_theme_font_size_override("font_size", 12)
				_bonds_vbox.add_child(lbl)

		var pinfo := GameState.get_resident_politics_info(int(sel.uid))
		var pol_hdr := Label.new()
		pol_hdr.text = "【宗门师承与心性】"
		pol_hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		pol_hdr.add_theme_font_size_override("font_size", 13)
		_bonds_vbox.add_child(pol_hdr)

		var pol_lbl := Label.new()
		var loy_v := float(pinfo.get("loyalty", 75.0))
		var dem_v := float(pinfo.get("inner_demon", 0.0))
		var sal_v := int(pinfo.get("salary", 0))
		var fac_s := String(pinfo.get("faction", "剑脉"))
		pol_lbl.text = "派系：%s | 忠诚：%.0f/100 | 月俸：%d 灵石 | 心魔：%.0f/100" % [fac_s, loy_v, sal_v, dem_v]
		pol_lbl.add_theme_color_override("font_color", XianxiaTheme.CINNABAR if (loy_v < 35.0 or dem_v >= 70.0) else XianxiaTheme.TEXT_PRIMARY)
		pol_lbl.add_theme_font_size_override("font_size", 12)
		_bonds_vbox.add_child(pol_lbl)

		var m_name_s := String(pinfo.get("master_name", ""))
		var app_arr: Array = pinfo.get("apprentice_uids", [])
		var app_names: Array[String] = []
		for auid in app_arr:
			var ar := GameState.get_resident(int(auid))
			if not ar.is_empty():
				app_names.append(String(ar.get("name", "弟子")))
		var lin_lbl := Label.new()
		var master_txt := ("师尊：%s（传道熟练+35%%）" % m_name_s) if not m_name_s.is_empty() else "师承：暂无师尊"
		var app_txt := ("门徒：%s" % "、".join(app_names)) if not app_names.is_empty() else "门徒：无"
		lin_lbl.text = "%s | %s" % [master_txt, app_txt]
		lin_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lin_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if not m_name_s.is_empty() else XianxiaTheme.TEXT_SECONDARY)
		lin_lbl.add_theme_font_size_override("font_size", 12)
		_bonds_vbox.add_child(lin_lbl)

		var pol_act := HBoxContainer.new()
		pol_act.add_theme_constant_override("separation", 6)
		var btn_pac := Button.new()
		btn_pac.text = "赏赐安抚 (20灵石)"
		btn_pac.custom_minimum_size = Vector2(126, 26)
		btn_pac.add_theme_font_size_override("font_size", 11)
		btn_pac.disabled = float(GameState.resources.get("spirit_stone", 0.0)) < 20.0
		XianxiaTheme.apply_compact_button_variant(btn_pac, "jade")
		var sel_uid_c := int(sel.uid)
		btn_pac.pressed.connect(func() -> void:
			GameState.pacify_resident(sel_uid_c, 20)
			refresh()
		)
		pol_act.add_child(btn_pac)

		if int(pinfo.get("master_uid", -1)) < 0:
			var cand_masters: Array[Dictionary] = []
			for mr in GameState.residents:
				if bool(GameData.MasterApprenticeSystem.can_take_apprentice(mr, sel).get("ok", false)):
					cand_masters.append(mr)
			if not cand_masters.is_empty():
				var opt_m := OptionButton.new()
				opt_m.custom_minimum_size = Vector2(120, 26)
				opt_m.add_theme_font_size_override("font_size", 11)
				for cm in cand_masters:
					opt_m.add_item(String(cm.get("name", "长老")), int(cm.get("uid", -1)))
				pol_act.add_child(opt_m)
				var btn_bind := Button.new()
				btn_bind.text = "行拜师礼"
				btn_bind.custom_minimum_size = Vector2(76, 26)
				btn_bind.add_theme_font_size_override("font_size", 11)
				XianxiaTheme.apply_compact_button_variant(btn_bind, "gold")
				btn_bind.pressed.connect(func() -> void:
					var m_uid_pick := opt_m.get_selected_id()
					if m_uid_pick >= 0:
						GameState.bind_master_apprentice(m_uid_pick, sel_uid_c)
						refresh()
				)
				pol_act.add_child(btn_bind)
		_bonds_vbox.add_child(pol_act)

	_refresh_spouse_candidates(sel)


func _refresh_spouse_candidates(sel: Dictionary) -> void:
	_spouse_uids.clear()
	if _opt_spouse:
		_opt_spouse.clear()
	var can_marry := int(sel.get("spouse_id", -1)) < 0 and int(sel.get("age", 18)) >= 16
	if not can_marry:
		if _marry_card:
			_marry_card.visible = false
		return

	var my_gender := String(sel.get("gender", "男"))
	var my_uid := int(sel.uid)
	for r in GameState.residents:
		if int(r.uid) == my_uid:
			continue
		if int(r.get("spouse_id", -1)) >= 0 or int(r.get("age", 18)) < 16:
			continue
		if String(r.get("gender", "男")) == my_gender:
			continue
		_spouse_uids.append(int(r.uid))
		var rp := _get_personality_cfg(String(r.get("personality", "diligent")))
		_opt_spouse.add_item("%s (%d岁 · %s · 魅力%d · %s)" % [
			String(r.name), int(r.get("age", 18)), String(rp.get("label", "")),
			int(r.get("charm", 50)), String(r.get("rarity_label", ""))
		])

	if _marry_card:
		_marry_card.visible = true
	_btn_marry.disabled = _spouse_uids.is_empty()
	if _spouse_uids.is_empty():
		_opt_spouse.add_item("暂无适龄未婚异性")
	_refresh_marry_eval()


func _refresh_marry_eval() -> void:
	if _lbl_marry_eval == null:
		return
	var sel := GameState.get_resident(_selected_uid)
	if sel.is_empty() or _spouse_uids.is_empty() or _opt_spouse == null:
		_lbl_marry_eval.text = "暂无适龄未婚异性，可开启【托管 -> NPC自主追求结缘】或招贤接纳来客。"
		return
	var idx := clampi(_opt_spouse.selected, 0, _spouse_uids.size() - 1)
	var cand := GameState.get_resident(_spouse_uids[idx])
	if cand.is_empty():
		return
	var p_a := String(sel.get("personality", "diligent"))
	var p_b := String(cand.get("personality", "diligent"))
	var cfg_a := _get_personality_cfg(p_a)
	var cfg_b := _get_personality_cfg(p_b)
	var charm_avg := int(round((float(sel.get("charm", 50)) + float(cand.get("charm", 50))) * 0.5))
	var compat := "性格相谐"
	if p_a == "affectionate" or p_b == "affectionate":
		compat = "温柔相濡（极易生情）"
	elif p_a == p_b:
		compat = "志同道合（默契甚佳）"
	elif (p_a == "unruly" and p_b == "serene") or (p_b == "unruly" and p_a == "serene"):
		compat = "动静互补"
	_lbl_marry_eval.text = "相性评价：%s vs %s -> %s | 双方均魅力：%d" % [
		String(cfg_a.get("label", "")), String(cfg_b.get("label", "")), compat, charm_avg
	]


static func _get_personality_cfg(pid: String) -> Dictionary:
	for p in GameData.PERSONALITIES:
		if String(p.get("id", "")) == pid:
			return p
	return {"id": pid, "label": "勤勉踏实", "desc": ""}
