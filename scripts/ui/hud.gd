extends Control

## 主游戏 HUD 总控：v7 年月日历法/8x倍速/仓储上限Tooltip/有界快进/托管弹窗/总结卷轴/双态法旨栏

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

const LOG_FADE_DURATION := 8.0
const LOG_FADE_MIN_ALPHA := 0.45
const MAX_LOG_HISTORY := 60

const RES_GROUP_DEFS := [["all", "全部"], ["base", "基础"], ["spirit", "修仙"], ["war", "战备"]]
const NAV_GROUP_DEFS := {
	"build": {"name": "营造", "members": ["build", "data"]},
	"people": {"name": "人物", "members": ["disciples", "cards"]},
	"cultivate": {"name": "修行", "members": ["alchemy", "evo", "combat"]},
	"sect": {"name": "宗门", "members": ["diplomacy", "chronicle"]},
}
const CAP_LABELS := {
	"grain": "灵谷", "wood": "灵木", "stone": "青石", "coal": "焦煤",
	"iron": "寒铁", "herb": "灵草", "silver": "银两",
	"spirit_stone": "灵石", "spirit_jade": "灵玉",
}

@onready var _top_bar: PanelContainer = $TopBar
@onready var _bottom_bar: PanelContainer = $Dock/BottomBar
@onready var _top_left_col: VBoxContainer = $TopLeftColumn
@onready var _log_banner: PanelContainer = $TopLeftColumn/LogBanner
@onready var _resource_row: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2
@onready var _icon_storage: TextureRect = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/IconStorage

@onready var _lbl_era_badge: Label = $TopBar/Margin/VBox/Row1/LblEraBadge
@onready var _lbl_sect_badge: Label = $TopBar/Margin/VBox/Row1/LblSectBadge
@onready var _lbl_dao_title: Label = $TopBar/Margin/VBox/Row1/LblDaoTitle
@onready var _lbl_year: Label = $TopBar/Margin/VBox/Row1/LblYear
@onready var _peace_icon: TextureRect = $TopBar/Margin/VBox/Row1/PeaceIcon
@onready var _lbl_cataclysm_warn: Label = $TopBar/Margin/VBox/Row1/LblCataclysmWarn
@onready var _cataclysm_bar: ProgressBar = $TopBar/Margin/VBox/Row1/CataclysmBar
@onready var _btn_pause: Button = $TopBar/Margin/VBox/Row1/BtnPause
@onready var _btn_speed1: Button = $TopBar/Margin/VBox/Row1/BtnSpeed1
@onready var _btn_speed2: Button = $TopBar/Margin/VBox/Row1/BtnSpeed2
@onready var _btn_speed4: Button = $TopBar/Margin/VBox/Row1/BtnSpeed4
@onready var _btn_speed8: Button = $TopBar/Margin/VBox/Row1/BtnSpeed8
@onready var _btn_fast_forward: Button = $TopBar/Margin/VBox/Row1/BtnFastForward
@onready var _btn_settings: Button = $TopBar/Margin/VBox/Row1/BtnSettings
@onready var _btn_fengshui: Button = $TopBar/Margin/VBox/Ledger/Tools/BtnFengshui
@onready var _btn_hud_minimal: Button = $TopBar/Margin/VBox/Ledger/Tools/BtnHudMinimal
@onready var _btn_hud_scale: Button = $TopBar/Margin/VBox/Ledger/Tools/BtnHudScale
@onready var _btn_gm: Button = $TopBar/Margin/VBox/Ledger/Tools/BtnGM
@onready var _btn_save_load: Button = $TopBar/Margin/VBox/Row1/BtnSaveLoad

@onready var _chip_pop: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipPop
@onready var _chip_grain: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipGrain
@onready var _chip_wood: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipWood
@onready var _chip_stone: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipStone
@onready var _chip_coal: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipCoal
@onready var _chip_silver: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipSilver
@onready var _chip_iron: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipIron
@onready var _chip_herb: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipHerb
@onready var _chip_spirit: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipSpirit
@onready var _chip_jade: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipJade
@onready var _chip_pill: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipPill
@onready var _chip_talisman: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipTalisman
@onready var _chip_demon_core: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipDemonCore
@onready var _chip_beast_blood: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipBeastBlood
@onready var _chip_aura: HBoxContainer = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipAura

@onready var _val_pop: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipPop/ValPop
@onready var _val_grain: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipGrain/ValGrain
@onready var _val_wood: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipWood/ValWood
@onready var _val_stone: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipStone/ValStone
@onready var _val_coal: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipCoal/ValCoal
@onready var _val_silver: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipSilver/ValSilver
@onready var _val_iron: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipIron/ValIron
@onready var _val_herb: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipHerb/ValHerb
@onready var _val_spirit_stone: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipSpirit/ValSpiritStone
@onready var _val_spirit_jade: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipJade/ValSpiritJade
@onready var _val_pill: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipPill/ValPill
@onready var _val_talisman: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipTalisman/ValTalisman
@onready var _val_demon_core: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipDemonCore/ValDemonCore
@onready var _val_beast_blood: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipBeastBlood/ValBeastBlood
@onready var _val_aura: Label = $TopBar/Margin/VBox/Ledger/Tools/Scroll/Row2/ChipAura/ValAura

@onready var _lbl_log1: Label = $TopLeftColumn/LogBanner/LogMargin/LogVBox/LblLog1
@onready var _lbl_log2: Label = $TopLeftColumn/LogBanner/LogMargin/LogVBox/LblLog2
@onready var _btn_mini_obj: Button = $TopBar/Margin/VBox/Ledger/Tools/BtnMiniObjectives
@onready var _objective_card: PanelContainer = $TopLeftColumn/ObjectiveCard
@onready var _obj_title: Label = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjHeader/LblObjTitle
@onready var _btn_idle_workers: Button = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjHeader/BtnIdleWorkers
@onready var _btn_activity_toggle: Button = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjHeader/BtnActivityToggle
@onready var _btn_toggle_objectives: Button = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjHeader/BtnToggleObjectives
@onready var _obj_body: VBoxContainer = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjectiveBody
@onready var _objectives_list: VBoxContainer = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjectiveBody/ObjectivesList
@onready var _activity_section: VBoxContainer = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjectiveBody/ActivitySection
@onready var _lbl_activity_summary: Label = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjectiveBody/ActivitySection/LblActivitySummary
@onready var _activity_vbox: VBoxContainer = $TopLeftColumn/ObjectiveCard/ObjMargin/ObjVBox/ObjectiveBody/ActivitySection/ActivityScroll/ActivityVBox

@onready var _blueprint_banner: PanelContainer = $BlueprintBanner
@onready var _lbl_blueprint: Label = $BlueprintBanner/HBox/LblBlueprint
@onready var _blueprint_preview: TextureRect = $BlueprintBanner/HBox/BlueprintPreview

@onready var _detail_card: PanelContainer = $BuildingDetailCard
@onready var _lbl_detail_name: Label = $BuildingDetailCard/Margin/VBox/Header/LblDetailName
@onready var _detail_preview: TextureRect = $BuildingDetailCard/Margin/VBox/Header/DetailPreview
@onready var _btn_close_detail: Button = $BuildingDetailCard/Margin/VBox/Header/BtnCloseDetail
@onready var _lbl_detail_meta: Label = $BuildingDetailCard/Margin/VBox/LblDetailMeta
@onready var _build_progress_box: VBoxContainer = $BuildingDetailCard/Margin/VBox/BuildProgressBox
@onready var _lbl_build_progress: Label = $BuildingDetailCard/Margin/VBox/BuildProgressBox/LblBuildProgress
@onready var _build_progress_bar: ProgressBar = $BuildingDetailCard/Margin/VBox/BuildProgressBox/BuildProgressBar
@onready var _workers_box: VBoxContainer = $BuildingDetailCard/Margin/VBox/WorkersBox
@onready var _lbl_workers_status: Label = $BuildingDetailCard/Margin/VBox/WorkersBox/LblWorkersStatus
@onready var _btn_assign_idle_worker: Button = $BuildingDetailCard/Margin/VBox/WorkersBox/WorkersBtnRow/BtnAssignIdleWorker
@onready var _btn_unassign_worker: Button = $BuildingDetailCard/Margin/VBox/WorkersBox/WorkersBtnRow/BtnUnassignWorker
@onready var _lbl_detail_links: Label = $BuildingDetailCard/Margin/VBox/LblDetailLinks
@onready var _lbl_detail_desc: Label = $BuildingDetailCard/Margin/VBox/LblDetailDesc
@onready var _lbl_upgrade_preview: Label = $BuildingDetailCard/Margin/VBox/LblUpgradePreview
@onready var _btn_upgrade_bldg: Button = $BuildingDetailCard/Margin/VBox/BtnUpgradeBuilding
@onready var _transmute_vbox: VBoxContainer = $BuildingDetailCard/Margin/VBox/TransmuteVBox
@onready var _opt_refund_ratio: OptionButton = $BuildingDetailCard/Margin/VBox/DemolishRow/OptRefundRatio
@onready var _btn_demolish_bldg: Button = $BuildingDetailCard/Margin/VBox/DemolishRow/BtnDemolishBuilding

@onready var _selection_panel: PanelContainer = $SelectionPanel
@onready var _lbl_selection_summary: Label = $SelectionPanel/SelMargin/SelVBox/SelHeader/LblSelectionSummary
@onready var _btn_mode_mortals: Button = $SelectionPanel/SelMargin/SelVBox/SelHeader/BtnModeMortals
@onready var _btn_mode_cultivators: Button = $SelectionPanel/SelMargin/SelVBox/SelHeader/BtnModeCultivators
@onready var _btn_inspect_resident: Button = $SelectionPanel/SelMargin/SelVBox/SelHeader/BtnInspectResident
var _btn_cult_page: Button = null
var _cult_page: int = 0

@onready var _orders_mortal_row: GridContainer = $SelectionPanel/SelMargin/SelVBox/OrdersRow
@onready var _btn_order_chop: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderChop
@onready var _btn_order_mine: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderMine
@onready var _btn_order_coal: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderCoal
@onready var _btn_order_iron: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderIron
@onready var _btn_order_farm: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderFarm
@onready var _btn_order_herb: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderHerb
@onready var _btn_order_spirit: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderSpirit
@onready var _btn_order_stop: Button = $SelectionPanel/SelMargin/SelVBox/OrdersRow/BtnOrderStop

@onready var _orders_cult_row: GridContainer = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow
@onready var _btn_cult_meditate: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultMeditate
@onready var _btn_cult_seclude: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultSeclude
@onready var _btn_cult_study: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultStudy
@onready var _btn_cult_brew: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultBrew
@onready var _btn_cult_craft: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultCraft
@onready var _btn_cult_sword: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultSwordPatrol
@onready var _btn_cult_build: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultBuild
@onready var _btn_cult_stop: Button = $SelectionPanel/SelMargin/SelVBox/CultivatorOrdersRow/BtnCultStop

@onready var _minimap_panel: PanelContainer = $MinimapPanel
@onready var _lbl_minimap: Label = $MinimapPanel/MapMargin/MapVBox/MapHeader/LblMinimap
@onready var _btn_minimap_home: Button = $MinimapPanel/MapMargin/MapVBox/MapHeader/BtnMinimapHome
@onready var _btn_minimap_mode: Button = $MinimapPanel/MapMargin/MapVBox/MapHeader/BtnMinimapMode
@onready var _btn_toggle_minimap: Button = $MinimapPanel/MapMargin/MapVBox/MapHeader/BtnToggleMinimap
@onready var _base_nav_row: HBoxContainer = $MinimapPanel/MapMargin/MapVBox/BaseNavRow
@onready var _opt_saved_bases: OptionButton = $MinimapPanel/MapMargin/MapVBox/BaseNavRow/OptSavedBases
@onready var _btn_pin_base: Button = $MinimapPanel/MapMargin/MapVBox/BaseNavRow/BtnPinBase
@onready var _minimap_canvas: Control = $MinimapPanel/MapMargin/MapVBox/MinimapCanvas

@onready var _skip_popup: PanelContainer = $SkipPopupPanel
@onready var _btn_close_skip: Button = $SkipPopupPanel/Margin/VBox/Header/BtnCloseSkip
@onready var _btn_skip7: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip7
@onready var _btn_skip15: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip15
@onready var _btn_skip30: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip30
@onready var _btn_skip90: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip90
@onready var _btn_skip180: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip180
@onready var _btn_skip360: Button = $SkipPopupPanel/Margin/VBox/PresetGrid/BtnSkip360
@onready var _spin_skip_days: SpinBox = $SkipPopupPanel/Margin/VBox/CustomRow/SpinSkipDays
@onready var _chk_stop_major: CheckBox = $SkipPopupPanel/Margin/VBox/ChkStopOnMajor
@onready var _btn_confirm_skip: Button = $SkipPopupPanel/Margin/VBox/BtnConfirmSkip

@onready var _btn_build_tab: Button = $Dock/BottomBar/HBox/BtnBuildTab
@onready var _btn_cards_tab: Button = $Dock/BottomBar/HBox/BtnCardsTab
@onready var _btn_disciples_tab: Button = $Dock/BottomBar/HBox/BtnDisciplesTab
@onready var _btn_alchemy_tab: Button = $Dock/BottomBar/HBox/BtnAlchemyTab
@onready var _btn_diplomacy_tab: Button = $Dock/BottomBar/HBox/BtnDiplomacyTab
@onready var _btn_evo_tab: Button = $Dock/BottomBar/HBox/BtnEvoTab
@onready var _btn_combat_tab: Button = $Dock/BottomBar/HBox/BtnCombatTab
@onready var _btn_chronicle_tab: Button = $Dock/BottomBar/HBox/BtnChronicleTab
@onready var _btn_data_tab: Button = $Dock/BottomBar/HBox/BtnDataTab

@onready var _panel_build: PanelContainer = $Panels/PanelBuild
@onready var _panel_cards: PanelContainer = $Panels/PanelCards
@onready var _panel_disciples: PanelContainer = $Panels/PanelDisciples
@onready var _panel_alchemy: PanelContainer = $Panels/PanelAlchemyFlame
@onready var _panel_diplomacy: PanelContainer = $Panels/PanelDiplomacy
@onready var _panel_evolution: PanelContainer = $Panels/PanelEvolution
@onready var _panel_combat: PanelContainer = $Panels/PanelCombat
@onready var _panel_data: PanelContainer = $Panels/PanelData
var _panel_world_atlas: PanelContainer = null
var _btn_world_atlas_tab: Button = null

@onready var _modal_ascension: Control = $Modals/ModalAscension
@onready var _modal_cataclysm: Control = $Modals/ModalCataclysm
@onready var _modal_encounter: Control = $Modals/ModalEncounter
@onready var _modal_chronicle: Control = $Modals/ModalChronicle
@onready var _modal_settings: Control = $Modals/ModalSettings
@onready var _modal_skip_summary: Control = $Modals/ModalSkipSummary
@onready var _modal_gm: Control = $Modals/ModalGM
@onready var _modal_saveload: Control = $Modals/ModalSaveLoad
@onready var _cult_sel_panel: PanelContainer = $CultSelectedPanel
@onready var _cult_sel_vbox: VBoxContainer = $CultSelectedPanel/Margin/VBox/Scroll/CultSelectedVBox
@onready var _quick_dispatch_bar: PanelContainer = $QuickDispatchBar
@onready var _btn_auto_balanced: Button = $QuickDispatchBar/HBox/BtnAutoBalanced
@onready var _btn_auto_wood: Button = $QuickDispatchBar/HBox/BtnAutoWood
@onready var _btn_auto_stone: Button = $QuickDispatchBar/HBox/BtnAutoStone
@onready var _btn_auto_grain: Button = $QuickDispatchBar/HBox/BtnAutoGrain
@onready var _btn_auto_coal: Button = $QuickDispatchBar/HBox/BtnAutoCoal
@onready var _btn_auto_iron: Button = $QuickDispatchBar/HBox/BtnAutoIron
@onready var _btn_auto_herb: Button = $QuickDispatchBar/HBox/BtnAutoHerb

var _last_num_key: int = -1
var _last_num_key_ms: int = 0
var _space_hold_active: bool = false
var _space_press_ms: int = 0
var _space_prev_speed: int = 4
var _space_temp_pause_timer: float = 0.0
var _btn_cult_heal: Button = null
var _btn_heat_overlay: Button = null
var _bldg_climate_box: VBoxContainer = null

var _log_lines: Array[Dictionary] = []
var _log_history: Array[Dictionary] = []
var _log_unread: int = 0
var _log_fade_timer: float = LOG_FADE_DURATION
var _btn_log_history: Button = null
var _log_history_panel: PanelContainer = null
var _log_history_vbox: VBoxContainer = null
var _res_group: String = "base"
var _res_group_buttons: Dictionary = {}
var _chip_groups: Dictionary = {}
var _nav_group_buttons: Dictionary = {}
var _nav_member_buttons: Dictionary = {}
var _nav_member_hbox: HBoxContainer = null
var _btn_obj_more: Button = null
var _obj_show_all: bool = false
# 施工、入库和月结会在同一帧发出多组信号。只在绘制前读取一次最终状态。
var _resources_dirty := false
var _objectives_dirty := false
var _activity_dirty := false
var _detail_dirty := false
var _selection_dirty := false
var _last_resources: Dictionary = {}
var _last_storage_caps: Dictionary = {}
var _last_resource_era := -1
var _last_objectives: Array = []
var _last_activity: Dictionary = {}
var _cataclysm_style := ""
var _inspected_uid: int = -1
var _selected_resident_uid: int = -1
var _selected_units_cache: Array = []
var _selection_mode: String = "mortal"
var _world_map: Node = null
var _objectives_collapsed: bool = false
var _minimap_collapsed: bool = false
var _minimap_mode: String = "local"
var _hud_minimal: bool = false
var _hud_scale_mode: float = 1.0
var _idle_poll_accum: float = 0.0
var _bldg_actions_flow: HFlowContainer = null
var _exp_report_modal: Control = null
var _exp_report_title: Label = null
var _exp_report_body: RichTextLabel = null


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	_apply_hud_styles()
	_ensure_resource_groups()
	_ensure_bottom_nav_groups()
	_ensure_log_history_ui()
	_ensure_objectives_ui()
	_connect_controls()
	_connect_game_state()
	_sync_all_from_state()


func _apply_hud_styles() -> void:
	var top := XianxiaTheme.make_box(XianxiaTheme.BG_DEEP, Color.TRANSPARENT, 0, 0, 0, 4)
	top.content_margin_bottom = 1
	_top_bar.add_theme_stylebox_override("panel", top)
	var ledger := XianxiaTheme.make_box(XianxiaTheme.BG_PANEL, XianxiaTheme.BRASS, 0, 0, 12, 4)
	ledger.border_width_top = 1
	$TopBar/Margin/VBox/Ledger.add_theme_stylebox_override("panel", ledger)
	_bottom_bar.add_theme_stylebox_override("panel", XianxiaTheme.make_box(XianxiaTheme.BG_DEEP, XianxiaTheme.BRASS, 1, 5, 8, 5))
	var log_sb := XianxiaTheme.make_box(Color("#f5efdeef"), XianxiaTheme.BRASS, 1, 4, 6, 3)
	_log_banner.add_theme_stylebox_override("panel", log_sb)
	XianxiaTheme.apply_panel_variant(_objective_card, "banner")
	XianxiaTheme.apply_panel_variant(_blueprint_banner, "card")
	XianxiaTheme.apply_panel_variant(_detail_card, "lacquer")
	XianxiaTheme.apply_panel_variant(_selection_panel, "card")
	XianxiaTheme.apply_panel_variant(_minimap_panel, "minimap")
	XianxiaTheme.apply_panel_variant(_skip_popup, "lacquer")
	XianxiaTheme.apply_bar_variant(_cataclysm_bar, "gold")

	XianxiaTheme.apply_compact_button_variant(_btn_fast_forward, "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_settings, "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_fengshui, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_hud_minimal, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_hud_scale, "slate")
	if _btn_gm:
		XianxiaTheme.apply_compact_button_variant(_btn_gm, "slate")
	if _btn_save_load:
		XianxiaTheme.apply_compact_button_variant(_btn_save_load, "jade")

	_btn_pause.tooltip_text = "暂停，按空格键可暂停或继续"
	_btn_settings.tooltip_text = "画面与托管设置"

	XianxiaTheme.apply_compact_button_variant(_btn_close_skip, "cinnabar")
	for sp_btn in [_btn_skip7, _btn_skip15, _btn_skip30, _btn_skip90, _btn_skip180, _btn_skip360]:
		XianxiaTheme.apply_compact_button_variant(sp_btn, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_confirm_skip, "gold")
	XianxiaTheme.set_btn_icon(_btn_confirm_skip, "ui_icon_skip")
	if _btn_confirm_skip:
		_btn_confirm_skip.expand_icon = true

	XianxiaTheme.apply_compact_button_variant(_btn_mini_obj, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_idle_workers, "slate")
	XianxiaTheme.set_btn_icon(_btn_idle_workers, "ui_icon_idle")
	_btn_idle_workers.expand_icon = true
	XianxiaTheme.apply_compact_button_variant(_btn_activity_toggle, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_toggle_objectives, "slate")
	XianxiaTheme.apply_bar_variant(_build_progress_bar, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_assign_idle_worker, "jade")
	XianxiaTheme.apply_compact_button_variant(_btn_unassign_worker, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_demolish_bldg, "cinnabar")
	XianxiaTheme.set_btn_icon(_btn_demolish_bldg, "ui_icon_demolish")
	if _btn_demolish_bldg:
		_btn_demolish_bldg.expand_icon = true

	XianxiaTheme.apply_compact_button_variant(_btn_mode_mortals, "gold")
	XianxiaTheme.apply_compact_button_variant(_btn_mode_cultivators, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_inspect_resident, "gold")
	XianxiaTheme.set_btn_icon(_btn_inspect_resident, "ui_tab_family")
	_btn_inspect_resident.expand_icon = true

	XianxiaTheme.apply_compact_button_variant(_btn_order_chop, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_chop, "ui_act_chop")
	XianxiaTheme.apply_compact_button_variant(_btn_order_mine, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_mine, "ui_act_mine")
	XianxiaTheme.apply_compact_button_variant(_btn_order_coal, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_coal, "ui_act_coal")
	XianxiaTheme.apply_compact_button_variant(_btn_order_iron, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_iron, "ui_act_iron")
	XianxiaTheme.apply_compact_button_variant(_btn_order_farm, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_farm, "ui_act_farm")
	XianxiaTheme.apply_compact_button_variant(_btn_order_herb, "slate")
	XianxiaTheme.set_btn_icon(_btn_order_herb, "ui_act_herb")
	XianxiaTheme.apply_compact_button_variant(_btn_order_spirit, "jade")
	XianxiaTheme.set_btn_icon(_btn_order_spirit, "ui_act_spirit")
	XianxiaTheme.apply_compact_button_variant(_btn_order_stop, "cinnabar")
	XianxiaTheme.set_btn_icon(_btn_order_stop, "ui_act_stop")

	XianxiaTheme.apply_compact_button_variant(_btn_cult_meditate, "jade")
	XianxiaTheme.set_btn_icon(_btn_cult_meditate, "ui_icon_meditate")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_seclude, "gold")
	XianxiaTheme.set_btn_icon(_btn_cult_seclude, "ui_icon_seclude")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_study, "slate")
	XianxiaTheme.set_btn_icon(_btn_cult_study, "ui_icon_study")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_brew, "slate")
	XianxiaTheme.set_btn_icon(_btn_cult_brew, "ui_icon_brew")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_craft, "slate")
	XianxiaTheme.set_btn_icon(_btn_cult_craft, "ui_icon_craft")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_sword, "gold")
	XianxiaTheme.set_btn_icon(_btn_cult_sword, "ui_icon_sword_patrol")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_build, "gold")
	XianxiaTheme.set_btn_icon(_btn_cult_build, "ui_icon_build_hammer")
	XianxiaTheme.apply_compact_button_variant(_btn_cult_stop, "cinnabar")
	XianxiaTheme.set_btn_icon(_btn_cult_stop, "ui_act_stop")
	_btn_order_chop.tooltip_text = "凡人指令：前往林木持续伐木"
	_btn_order_mine.tooltip_text = "凡人指令：前往石料点开采石料"
	_btn_order_coal.tooltip_text = "凡人指令：前往煤矿开采煤炭"
	_btn_order_iron.tooltip_text = "凡人指令：前往寒铁矿开采寒铁"
	_btn_order_farm.tooltip_text = "凡人指令：前往农田耕作"
	_btn_order_herb.tooltip_text = "凡人指令：前往灵草地采集灵草"
	_btn_order_spirit.tooltip_text = "凡人指令：前往灵矿开采灵石"
	_btn_order_stop.tooltip_text = "凡人指令：停止当前行动并待命"
	_btn_cult_meditate.tooltip_text = "修士指令：打坐吐纳，恢复状态并积累修为"
	_btn_cult_seclude.tooltip_text = "修士指令：闭关冲关，冲击更高境界"
	_btn_cult_study.tooltip_text = "修士指令：参悟功法，提升熟练度"
	_btn_cult_brew.tooltip_text = "修士指令：驻炉炼丹"
	_btn_cult_craft.tooltip_text = "修士指令：画符温器"
	_btn_cult_sword.tooltip_text = "修士指令：御剑巡山，提升防卫"
	_btn_cult_build.tooltip_text = "修士指令：协助营建，极速施工"
	_btn_cult_stop.tooltip_text = "修士指令：停止当前行动并待命"
	_btn_mode_mortals.tooltip_text = "只看凡人并切换为凡人指令"
	_btn_mode_cultivators.tooltip_text = "只看修士并切换为修士指令"
	_btn_inspect_resident.tooltip_text = "查看选中修士的命格与详情"

	if _btn_cult_sword and _btn_cult_sword.get_parent():
		_btn_cult_heal = Button.new()
		_btn_cult_heal.name = "BtnCultHeal"
		_btn_cult_heal.text = "医疗"
		_btn_cult_heal.tooltip_text = "指派修士悬壶行医，自动救治受寒/染疾罢工的凡人"
		_btn_cult_heal.custom_minimum_size = Vector2(54, 26)
		_btn_cult_heal.add_theme_font_size_override("font_size", 11)
		XianxiaTheme.apply_compact_button_variant(_btn_cult_heal, "jade")
		_btn_cult_sword.get_parent().add_child(_btn_cult_heal)

	if _btn_fengshui and _btn_fengshui.get_parent():
		_btn_heat_overlay = Button.new()
		_btn_heat_overlay.name = "BtnHeatOverlay"
		_btn_heat_overlay.text = "温度 T"
		_btn_heat_overlay.toggle_mode = true
		_btn_heat_overlay.tooltip_text = "显示取暖热力图与防冻灵阵覆盖范围 (快捷键 T)"
		_btn_heat_overlay.custom_minimum_size = Vector2(64, 24)
		_btn_heat_overlay.add_theme_font_size_override("font_size", 12)
		XianxiaTheme.apply_compact_button_variant(_btn_heat_overlay, "slate")
		_btn_fengshui.get_parent().add_child(_btn_heat_overlay)

	for act_btn in [
		_btn_order_chop, _btn_order_mine, _btn_order_coal, _btn_order_iron,
		_btn_order_farm, _btn_order_herb, _btn_order_spirit, _btn_order_stop,
		_btn_cult_meditate, _btn_cult_seclude, _btn_cult_study, _btn_cult_brew,
		_btn_cult_craft, _btn_cult_sword, _btn_cult_build, _btn_cult_stop,
	]:
		if act_btn:
			act_btn.expand_icon = true

	XianxiaTheme.apply_compact_button_variant(_btn_minimap_mode, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_toggle_minimap, "slate")
	XianxiaTheme.apply_compact_button_variant(_btn_close_detail, "cinnabar")
	XianxiaTheme.apply_button_variant(_btn_upgrade_bldg, "jade")
	XianxiaTheme.set_btn_icon(_btn_upgrade_bldg, "ui_icon_upgrade_build")
	if _btn_upgrade_bldg:
		_btn_upgrade_bldg.expand_icon = true

	XianxiaTheme.set_btn_icon(_btn_build_tab, "ui_tab_build")
	XianxiaTheme.set_btn_icon(_btn_cards_tab, "ui_tab_cards")
	XianxiaTheme.set_btn_icon(_btn_disciples_tab, "ui_tab_family")
	XianxiaTheme.set_btn_icon(_btn_alchemy_tab, "ui_tab_alchemy")
	XianxiaTheme.set_btn_icon(_btn_diplomacy_tab, "ui_icon_diplomacy")
	XianxiaTheme.set_btn_icon(_btn_evo_tab, "ui_tab_evo")
	XianxiaTheme.set_btn_icon(_btn_combat_tab, "ui_tab_combat")
	XianxiaTheme.set_btn_icon(_btn_chronicle_tab, "ui_tab_chronicle")
	for tab_btn in [_btn_build_tab, _btn_cards_tab, _btn_disciples_tab, _btn_alchemy_tab, _btn_diplomacy_tab, _btn_evo_tab, _btn_combat_tab, _btn_chronicle_tab]:
		if tab_btn:
			tab_btn.expand_icon = true
	_refresh_tab_highlights()


func _process(delta: float) -> void:
	_idle_poll_accum += delta
	if _space_temp_pause_timer > 0.0:
		_space_temp_pause_timer -= delta
		if _space_temp_pause_timer <= 0.0:
			_space_temp_pause_timer = 0.0
			if GameState.sim_speed == 0:
				GameState.set_speed(_space_prev_speed)

	if _idle_poll_accum >= 0.4:
		_idle_poll_accum = 0.0
		_refresh_idle_worker_button()
		_activity_dirty = true

	_flush_hud_updates()

	if _log_fade_timer > 0.0:
		_log_fade_timer -= delta
		if _log_banner:
			if _log_fade_timer <= 0.0:
				_log_banner.modulate.a = LOG_FADE_MIN_ALPHA
			elif _log_fade_timer < 1.0 and not _hud_minimal:
				_log_banner.modulate.a = clampf(_log_fade_timer, LOG_FADE_MIN_ALPHA, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev: InputEventKey = event
		var focus := get_viewport().gui_get_focus_owner()
		if focus is LineEdit or focus is TextEdit or focus is SpinBox:
			return
		if kev.keycode == KEY_SPACE:
			if kev.pressed and not kev.echo:
				AudioManager.play_sfx("ui_click")
				_space_temp_pause_timer = 0.0
				if GameState.sim_speed >= 4:
					_space_hold_active = true
					_space_press_ms = Time.get_ticks_msec()
					_space_prev_speed = GameState.sim_speed
					GameState.set_speed(0)
				else:
					_space_hold_active = false
					if GameState.sim_speed > 0:
						GameState.set_speed(0)
					else:
						GameState.set_speed(_last_nonzero_speed)
				get_viewport().set_input_as_handled()
			elif not kev.pressed and _space_hold_active:
				_space_hold_active = false
				var held_ms := Time.get_ticks_msec() - _space_press_ms
				if held_ms >= 260:
					if GameState.sim_speed == 0:
						GameState.set_speed(_space_prev_speed)
				else:
					_space_temp_pause_timer = 1.0
				get_viewport().set_input_as_handled()
			return
		if not kev.pressed or kev.echo:
			return
		if kev.keycode == KEY_H and not _is_any_modal_visible():
			_set_hud_minimal(not _hud_minimal)
			get_viewport().set_input_as_handled()
		elif kev.keycode in [KEY_1, KEY_2, KEY_3, KEY_4] and not _is_any_modal_visible():
			var sq_idx := int(kev.keycode - KEY_1)
			if kev.ctrl_pressed:
				if _world_map and _world_map.has_method("bind_selected_units_to_squad"):
					_world_map.call("bind_selected_units_to_squad", sq_idx)
					_render_selection_panel()
				get_viewport().set_input_as_handled()
			else:
				var now_ms := Time.get_ticks_msec()
				if _last_num_key == sq_idx and (now_ms - _last_num_key_ms) <= 380:
					_last_num_key = -1
					if _world_map and _world_map.has_method("select_squad_units"):
						_world_map.call("select_squad_units", sq_idx)
					get_viewport().set_input_as_handled()
				else:
					_last_num_key = sq_idx
					_last_num_key_ms = now_ms


func _is_any_modal_visible() -> bool:
	for m in [_modal_ascension, _modal_cataclysm, _modal_encounter, _modal_chronicle, _modal_settings, _modal_skip_summary, _modal_gm, _modal_saveload]:
		if m and m.visible:
			return true
	return false


func _all_bottom_panels() -> Array[PanelContainer]:
	var panels: Array[PanelContainer] = []
	for p in [_panel_build, _panel_cards, _panel_disciples, _panel_alchemy, _panel_diplomacy, _panel_evolution, _panel_combat, _panel_data]:
		if p != null:
			panels.append(p)
	return panels


func _is_any_bottom_panel_visible() -> bool:
	for p in _all_bottom_panels():
		if p.visible:
			return true
	return false


func _connect_controls() -> void:
	_btn_pause.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_speed(0)
	)
	_btn_speed1.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_speed(1)
	)
	_btn_speed2.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_speed(2)
	)
	_btn_speed4.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_speed(4)
	)
	_btn_speed8.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_speed(8)
	)
	_btn_fast_forward.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		if _skip_popup:
			_skip_popup.visible = not _skip_popup.visible
	)
	_btn_settings.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		if _modal_settings and _modal_settings.has_method("open_modal"):
			_modal_settings.call("open_modal")
	)
	_btn_fengshui.toggled.connect(func(pressed: bool) -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_fengshui_overlay(pressed)
	)
	_btn_hud_minimal.toggled.connect(func(pressed: bool) -> void:
		AudioManager.play_sfx("ui_click")
		_set_hud_minimal(pressed)
	)
	_btn_hud_scale.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_toggle_hud_scale()
	)
	if _quick_dispatch_bar:
		XianxiaTheme.apply_panel_variant(_quick_dispatch_bar, "card")
	if _cult_sel_panel:
		XianxiaTheme.apply_panel_variant(_cult_sel_panel, "lacquer")
	var dispatch_pairs := [
		[_btn_auto_balanced, "balanced"], [_btn_auto_wood, "wood"], [_btn_auto_stone, "stone"],
		[_btn_auto_grain, "grain"], [_btn_auto_coal, "coal"], [_btn_auto_iron, "iron"], [_btn_auto_herb, "herb"],
	]
	for dp in dispatch_pairs:
		var db: Button = dp[0]
		var dkey: String = dp[1]
		if db:
			XianxiaTheme.apply_compact_button_variant(db, "gold" if dkey == "balanced" else "slate")
			var dk_copy := dkey
			db.pressed.connect(func() -> void:
				AudioManager.play_sfx("order_ack")
				var target_uids := _get_selected_labor_uids()
				if not target_uids.is_empty() and _world_map and _world_map.has_method("dispatch_units_to_job"):
					_world_map.call("dispatch_units_to_job", dk_copy, target_uids)
				_refresh_quick_dispatch_styles()
			)

	if _btn_gm:
		_btn_gm.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _modal_gm and _modal_gm.has_method("open_modal"):
				_modal_gm.call("open_modal")
		)
	if _btn_save_load:
		_btn_save_load.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _modal_saveload and _modal_saveload.has_method("open_modal"):
				_modal_saveload.call("open_modal", "ingame")
		)
	if _modal_saveload and _modal_saveload.has_signal("save_loaded_in_game"):
		_modal_saveload.connect("save_loaded_in_game", func() -> void:
			if _world_map and _world_map.has_method("rebuild_world"):
				_world_map.call("rebuild_world", GameState.world_seed, GameState.map_size)
			_refresh_activity_list()
		)

	if _btn_close_skip:
		_btn_close_skip.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_skip_popup.visible = false
		)
	var skip_presets := [
		[_btn_skip7, 7], [_btn_skip15, 15], [_btn_skip30, 30],
		[_btn_skip90, 90], [_btn_skip180, 180], [_btn_skip360, 360],
	]
	for pair in skip_presets:
		var sbtn: Button = pair[0]
		var sdays: int = pair[1]
		if sbtn:
			sbtn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				if _spin_skip_days:
					_spin_skip_days.value = sdays
			)
	if _btn_confirm_skip:
		_btn_confirm_skip.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var req_d := clampi(int(_spin_skip_days.value) if _spin_skip_days else 30, 1, 360)
			var stop_m := _chk_stop_major == null or _chk_stop_major.button_pressed
			_skip_popup.visible = false
			GameState.fast_forward_days(req_d, stop_m)
		)

	_btn_idle_workers.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		if _world_map and _world_map.has_method("select_idle_workers"):
			_world_map.call("select_idle_workers")
	)
	if _btn_activity_toggle:
		_btn_activity_toggle.toggled.connect(func(pressed: bool) -> void:
			AudioManager.play_sfx("ui_click")
			if _activity_section:
				_activity_section.visible = pressed
			XianxiaTheme.apply_compact_button_variant(_btn_activity_toggle, "jade" if pressed else "slate")
			if pressed:
				_refresh_activity_list()
		)
	_btn_toggle_objectives.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_objectives_collapsed = not _objectives_collapsed
		_obj_body.visible = not _objectives_collapsed
		_btn_toggle_objectives.text = "展开" if _objectives_collapsed else "收起"
	)
	_btn_mini_obj.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		for p in _all_bottom_panels():
			p.visible = false
		_refresh_panel_overlays()
	)

	_btn_inspect_resident.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		open_resident_inspector(_selected_resident_uid)
	)
	var sel_header := $SelectionPanel/SelMargin/SelVBox/SelHeader
	if sel_header:
		_btn_cult_page = Button.new()
		_btn_cult_page.name = "BtnCultPageToggle"
		_btn_cult_page.custom_minimum_size = Vector2(88, 22)
		_btn_cult_page.add_theme_font_size_override("font_size", 10)
		_btn_cult_page.visible = false
		XianxiaTheme.apply_compact_button_variant(_btn_cult_page, "gold")
		_btn_cult_page.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_cult_page = 1 if _cult_page == 0 else 0
			_render_selection_panel()
		)
		sel_header.add_child(_btn_cult_page)
	_btn_mode_mortals.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_selection_mode = "mortal"
		_render_selection_panel()
	)
	_btn_mode_cultivators.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_selection_mode = "cultivator"
		_render_selection_panel()
	)

	_btn_order_chop.pressed.connect(func() -> void: _send_unit_order("wood"))
	_btn_order_mine.pressed.connect(func() -> void: _send_unit_order("stone"))
	_btn_order_coal.pressed.connect(func() -> void: _send_unit_order("coal"))
	_btn_order_iron.pressed.connect(func() -> void: _send_unit_order("iron"))
	_btn_order_farm.pressed.connect(func() -> void: _send_unit_order("farm"))
	_btn_order_herb.pressed.connect(func() -> void: _send_unit_order("herb"))
	_btn_order_spirit.pressed.connect(func() -> void: _send_unit_order("spirit_stone"))
	_btn_order_stop.pressed.connect(func() -> void: _send_unit_order("stop"))

	_btn_cult_meditate.pressed.connect(func() -> void: _send_unit_order("meditate"))
	_btn_cult_seclude.pressed.connect(func() -> void: _send_unit_order("seclude"))
	_btn_cult_study.pressed.connect(func() -> void: _send_unit_order("study"))
	_btn_cult_brew.pressed.connect(func() -> void: _send_unit_order("brew"))
	_btn_cult_craft.pressed.connect(func() -> void: _send_unit_order("craft"))
	_btn_cult_sword.pressed.connect(func() -> void: _send_unit_order("sword_patrol"))
	_btn_cult_build.pressed.connect(func() -> void: _send_unit_order("build"))
	_btn_cult_stop.pressed.connect(func() -> void: _send_unit_order("stop"))
	if _btn_cult_heal:
		_btn_cult_heal.pressed.connect(func() -> void: _send_unit_order("heal_patients"))
	if _btn_heat_overlay:
		_btn_heat_overlay.toggled.connect(func(on: bool) -> void:
			if _world_map and _world_map.has_method("set_heat_overlay_enabled"):
				_world_map.call("set_heat_overlay_enabled", on)
		)

	if _btn_minimap_home:
		_btn_minimap_home.pressed.connect(_on_minimap_home_pressed)
		XianxiaTheme.apply_compact_button_variant(_btn_minimap_home, "jade")
	if _btn_minimap_mode:
		_btn_minimap_mode.pressed.connect(_on_minimap_mode_pressed)
	if _btn_toggle_minimap:
		_btn_toggle_minimap.pressed.connect(_on_toggle_minimap_pressed)
	if _btn_pin_base:
		_btn_pin_base.pressed.connect(_on_pin_base_pressed)
		XianxiaTheme.apply_compact_button_variant(_btn_pin_base, "gold")
	if _opt_saved_bases:
		_opt_saved_bases.item_selected.connect(_on_saved_base_selected)

	_btn_build_tab.pressed.connect(func() -> void: _toggle_panel(_panel_build))
	_btn_cards_tab.pressed.connect(func() -> void: _toggle_panel(_panel_cards))
	_btn_disciples_tab.pressed.connect(func() -> void: _toggle_panel(_panel_disciples))
	_btn_alchemy_tab.pressed.connect(func() -> void: _toggle_panel(_panel_alchemy))
	if _btn_diplomacy_tab:
		_btn_diplomacy_tab.pressed.connect(func() -> void: _toggle_panel(_panel_diplomacy))
	_btn_evo_tab.pressed.connect(func() -> void: _toggle_panel(_panel_evolution))
	_btn_combat_tab.pressed.connect(func() -> void: _toggle_panel(_panel_combat))
	if _btn_data_tab:
		_btn_data_tab.pressed.connect(func() -> void: _toggle_panel(_panel_data))
		XianxiaTheme.apply_compact_button_variant(_btn_data_tab, "slate")
	_btn_chronicle_tab.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		if _modal_chronicle and _modal_chronicle.has_method("open_modal"):
			_modal_chronicle.call("open_modal")
	)
	var atlas_script := preload("res://scripts/ui/panel_world_atlas.gd")
	_panel_world_atlas = atlas_script.new()
	_panel_world_atlas.name = "PanelWorldAtlas"
	_panel_world_atlas.visible = false
	$Panels.add_child(_panel_world_atlas)
	_panel_world_atlas.visibility_changed.connect(_refresh_panel_overlays)
	_btn_world_atlas_tab = Button.new()
	_btn_world_atlas_tab.custom_minimum_size = Vector2(136, 34)
	_btn_world_atlas_tab.icon = preload("res://assets/icons/jade_atlas.svg")
	_btn_world_atlas_tab.expand_icon = true
	_btn_world_atlas_tab.add_theme_font_size_override("font_size", 14)
	XianxiaTheme.apply_compact_button_variant(_btn_world_atlas_tab, "ink")
	$Dock/BottomBar/HBox.add_theme_constant_override("separation", 6)
	$Dock/BottomBar/HBox.add_child(_btn_world_atlas_tab)
	$Dock/BottomBar/HBox.move_child(_nav_member_hbox, -1)
	var sync_atlas_btn := func() -> void:
		if not is_instance_valid(_btn_world_atlas_tab):
			return
		var era_ok: bool = WorldTravelSystem.is_world_unlocked(GameState)
		_btn_world_atlas_tab.text = "九州舆图" if era_ok else "🔒 九州舆图"
		_btn_world_atlas_tab.modulate = Color(1, 1, 1, 1) if era_ok else Color(0.68, 0.70, 0.75, 0.85)
	sync_atlas_btn.call()
	GameState.era_changed.connect(func(_e: int, _info: Dictionary) -> void:
		sync_atlas_btn.call()
	)
	GameState.world_atlas_changed.connect(func() -> void:
		sync_atlas_btn.call()
	)
	GameState.fog_updated.connect(func() -> void:
		sync_atlas_btn.call()
	)
	_btn_world_atlas_tab.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		if _panel_world_atlas:
			_panel_world_atlas.visible = not _panel_world_atlas.visible
			if _panel_world_atlas.visible and _panel_world_atlas.has_method("refresh"):
				_panel_world_atlas.call("refresh")
	)
	for p in _all_bottom_panels():
		p.visibility_changed.connect(_refresh_panel_overlays)

	_btn_close_detail.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_inspected_uid = -1
		_detail_card.visible = false
	)
	_btn_upgrade_bldg.pressed.connect(func() -> void:
		if _inspected_uid > 0:
			GameState.upgrade_building(_inspected_uid)
	)
	if _btn_assign_idle_worker:
		_btn_assign_idle_worker.pressed.connect(_on_assign_idle_worker_pressed)
	if _btn_unassign_worker:
		_btn_unassign_worker.pressed.connect(_on_unassign_worker_pressed)
	if _btn_demolish_bldg:
		_btn_demolish_bldg.pressed.connect(_on_demolish_building_pressed)


func _connect_game_state() -> void:
	GameState.resources_changed.connect(_on_resources_changed)
	# day_changed 在当日气候和跨月结算完成后发出，日期栏不显示帧级进度。
	GameState.day_changed.connect(_on_day_changed)
	if GameState.has_signal("skip_summary_ready"):
		GameState.connect("skip_summary_ready", func(summary: Dictionary) -> void:
			if _modal_skip_summary and _modal_skip_summary.has_method("open_modal"):
				_modal_skip_summary.call("open_modal", summary)
		)
	GameState.era_changed.connect(_on_era_changed)
	GameState.dao_evolution_changed.connect(_on_dao_changed)
	if GameState.has_signal("story_state_changed"):
		GameState.connect("story_state_changed", func() -> void:
			_refresh_progression_locks()
			_refresh_sect_badge()
		)
	if GameState.has_signal("inventory_changed"):
		GameState.connect("inventory_changed", func() -> void:
			_refresh_progression_locks()
		)
	GameState.residents_changed.connect(func(_r: Array) -> void:
		_refresh_progression_locks()
	)
	GameState.affiliation_changed.connect(_on_affiliation_changed)
	if GameState.has_signal("affiliations_changed"):
		GameState.connect("affiliations_changed", func(_sects: Array) -> void:
			_refresh_sect_badge()
		)
	GameState.speed_changed.connect(_on_speed_changed)
	GameState.fengshui_overlay_toggled.connect(func(enabled: bool) -> void:
		if _btn_fengshui:
			_btn_fengshui.set_pressed_no_signal(enabled)
			XianxiaTheme.apply_compact_button_variant(_btn_fengshui, "jade" if enabled else "slate")
	)
	GameState.cataclysm_countdown_changed.connect(_on_cataclysm_countdown)
	GameState.cataclysm_triggered.connect(func(cid: String, cdata: Dictionary) -> void:
		if _modal_cataclysm and _modal_cataclysm.has_method("open_modal"):
			_modal_cataclysm.call("open_modal", cid, cdata)
	)
	GameState.encounter_prompted.connect(func(enc: Dictionary) -> void:
		if _modal_encounter and _modal_encounter.has_method("open_modal"):
			_modal_encounter.call("open_modal", enc)
	)
	if GameState.has_signal("random_event_triggered"):
		GameState.connect("random_event_triggered", func(enc: Dictionary) -> void:
			if _modal_encounter and not _modal_encounter.visible and _modal_encounter.has_method("open_modal"):
				_modal_encounter.call("open_modal", enc)
		)
	if GameState.has_signal("expedition_finished"):
		GameState.connect("expedition_finished", func(report: Dictionary) -> void:
			_show_expedition_report(report)
		)
	GameState.ascension_triggered.connect(func(paths: Array) -> void:
		if _modal_ascension and _modal_ascension.has_method("open_modal"):
			_modal_ascension.call("open_modal", paths)
	)
	GameState.building_selected.connect(func(b: Dictionary) -> void:
		_show_building_detail(b)
	)
	GameState.building_placed.connect(func(_b: Dictionary) -> void:
		_on_resources_changed(GameState.resources)
		_refresh_progression_locks()
		if _minimap_canvas:
			_minimap_canvas.call("request_refresh")
	)
	GameState.building_updated.connect(func(b: Dictionary) -> void:
		if int(b.get("uid", -1)) == _inspected_uid and _detail_card.visible:
			_detail_dirty = true
		# 工程进度只影响详情。开工、竣工、人员变化各自有对应的信号。
		if not bool(b.get("under_construction", false)) or float(b.get("build_progress", 0.0)) <= 0.0:
			_on_resources_changed(GameState.resources)
			_activity_dirty = true
	)
	if GameState.has_signal("building_removed"):
		GameState.connect("building_removed", func(uid: int, _pos: Vector2i) -> void:
			if uid == _inspected_uid:
				_inspected_uid = -1
				if _detail_card:
					_detail_card.visible = false
			_on_resources_changed(GameState.resources)
			_activity_dirty = true
		)
	if GameState.has_signal("roads_changed"):
		GameState.road_progress_changed.connect(func() -> void:
			_activity_dirty = true
		)
		GameState.connect("roads_changed", func() -> void:
			_activity_dirty = true
		)
	GameState.fengshui_updated.connect(func(_fs: Dictionary) -> void:
		_detail_dirty = true
	)
	GameState.build_blueprint_selected.connect(_on_blueprint_selected)
	GameState.log_message.connect(_on_log_message)

	if GameState.has_signal("resident_order_changed"):
		GameState.connect("resident_order_changed", func(_uid: int, _order: String) -> void:
			_selection_dirty = true
		)
	GameState.squads_changed.connect(func(_squads: Array) -> void:
		_selection_dirty = true
	)
	if GameState.has_signal("harvest_delivered"):
		GameState.connect("harvest_delivered", func(_rt: String, _amt: float, _gp: Vector2i) -> void:
			_objectives_dirty = true
		)
	GameState.ascension_chosen.connect(func(_p: String, _d: Dictionary) -> void:
		_objectives_dirty = true
	)
	GameState.deck_changed.connect(func(_o: Array, _e: Array, _s: Dictionary) -> void:
		_objectives_dirty = true
	)
	GameState.residents_changed.connect(func(_r: Array) -> void:
		_on_resources_changed(GameState.resources)
		_detail_dirty = true
		_activity_dirty = true
		_selection_dirty = true
	)
	GameState.disciples_changed.connect(func(_d: Array) -> void:
		_objectives_dirty = true
	)
	GameState.combat_finished.connect(func(_sid: String, _vic: bool, _rew: Dictionary) -> void:
		_objectives_dirty = true
	)
	GameState.cave_world_entered.connect(func(_w: Dictionary) -> void:
		_objectives_dirty = true
	)
	GameState.cave_world_exited.connect(func(_wid: String) -> void:
		_objectives_dirty = true
	)
	if GameState.has_signal("saved_bases_changed"):
		GameState.connect("saved_bases_changed", func(_b: Array) -> void:
			_refresh_saved_bases_dropdown()
		)


func _flush_hud_updates() -> void:
	if _resources_dirty:
		_resources_dirty = false
		_refresh_resources()
	if _objectives_dirty:
		_objectives_dirty = false
		_refresh_objectives()
	if _activity_dirty and _activity_section.is_visible_in_tree():
		_refresh_activity_list()
	if _detail_dirty:
		_detail_dirty = false
		if _inspected_uid > 0 and _detail_card.visible:
			_show_building_detail(GameState.get_building_by_uid(_inspected_uid))
	if _selection_dirty:
		_selection_dirty = false
		if not _selected_units_cache.is_empty() and _world_map:
			var units: Array = _world_map.call("get_selected_units_info")
			if units != _selected_units_cache:
				_on_selection_changed(units)
			else:
				# 同一组单位的战力、战营和纪元权限也可能改变。
				_render_selection_panel()
				_refresh_selection_visibility()


func _sync_all_from_state() -> void:
	var d_val := int(GameState.get("day")) if GameState.get("day") != null else 1
	_on_day_changed(GameState.year, GameState.month, d_val, GameState.get_season())
	_on_era_changed(GameState.current_era, GameData.get_era(GameState.current_era))
	_on_dao_changed(GameState.dao_evolution)
	_refresh_sect_badge()
	_on_speed_changed(GameState.sim_speed)
	_on_blueprint_selected(GameState.selected_build_id)
	_btn_fengshui.set_pressed_no_signal(GameState.fengshui_overlay_enabled)
	XianxiaTheme.apply_compact_button_variant(_btn_fengshui, "jade" if GameState.fengshui_overlay_enabled else "slate")
	_refresh_minimap_header()
	_refresh_saved_bases_dropdown()
	_flush_hud_updates()
	_refresh_idle_worker_button()
	_refresh_panel_overlays()
	if GameState.ascension_pending and _modal_ascension and _modal_ascension.has_method("open_modal"):
		_modal_ascension.call("open_modal", ["vassal", "vein", "hermit", "abyss"])
	if not GameState.pending_encounter.is_empty() and _modal_encounter and _modal_encounter.has_method("open_modal"):
		_modal_encounter.call("open_modal", GameState.pending_encounter)


func _set_hud_minimal(enabled: bool) -> void:
	_hud_minimal = enabled
	if _btn_hud_minimal:
		_btn_hud_minimal.set_pressed_no_signal(enabled)
		XianxiaTheme.apply_compact_button_variant(_btn_hud_minimal, "jade" if enabled else "slate")
	if _log_banner:
		_log_banner.visible = (not enabled) and (not _log_lines.is_empty())
	if _log_history_panel and enabled:
		_log_history_panel.visible = false
	_refresh_panel_overlays()


func _toggle_hud_scale() -> void:
	_hud_scale_mode = 0.85 if is_equal_approx(_hud_scale_mode, 1.0) else 1.0
	if _btn_hud_scale:
		_btn_hud_scale.text = "85%" if is_equal_approx(_hud_scale_mode, 0.85) else "100%"
		XianxiaTheme.apply_compact_button_variant(_btn_hud_scale, "gold" if is_equal_approx(_hud_scale_mode, 0.85) else "slate")
	var s := Vector2(_hud_scale_mode, _hud_scale_mode)
	if _top_left_col:
		_top_left_col.pivot_offset = Vector2.ZERO
		_top_left_col.scale = s
	if _minimap_panel:
		_minimap_panel.pivot_offset = _minimap_panel.size
		_minimap_panel.scale = s
	if _detail_card:
		_detail_card.pivot_offset = Vector2(_detail_card.size.x, 0.0)
		_detail_card.scale = s
	if _selection_panel:
		_selection_panel.pivot_offset = Vector2(0.0, _selection_panel.size.y)
		_selection_panel.scale = s
	if _bottom_bar:
		_bottom_bar.pivot_offset = Vector2(_bottom_bar.size.x * 0.5, _bottom_bar.size.y)
		_bottom_bar.scale = s


func open_resident_inspector(uid: int) -> void:
	for p in _all_bottom_panels():
		p.visible = false
	_panel_disciples.visible = true
	if uid > 0 and _panel_disciples.has_method("focus_resident"):
		_panel_disciples.call("focus_resident", uid)
	elif _panel_disciples.has_method("refresh"):
		_panel_disciples.call("refresh")
	_refresh_panel_overlays()


func open_diplomacy_panel(tab_key: String = "sects", focus_uid: int = -1) -> void:
	for p in _all_bottom_panels():
		p.visible = false
	if _panel_diplomacy:
		_panel_diplomacy.visible = true
		if _panel_diplomacy.has_method("open_tab"):
			_panel_diplomacy.call("open_tab", tab_key, focus_uid)
		elif _panel_diplomacy.has_method("refresh"):
			_panel_diplomacy.call("refresh")
	_refresh_panel_overlays()


func open_visitors_panel() -> void:
	open_diplomacy_panel("visitors", -1)


func _toggle_panel(target: PanelContainer) -> void:
	if target == null:
		return
	var lock_reason := _get_panel_lock_reason(target)
	if not lock_reason.is_empty():
		AudioManager.play_sfx("ui_click")
		GameState.log_message.emit(lock_reason, "warn")
		return
	AudioManager.play_sfx("ui_click")
	var will_show := not target.visible
	for p in _all_bottom_panels():
		p.visible = false
	target.visible = will_show
	if will_show and target.has_method("refresh"):
		target.call("refresh")
	_refresh_panel_overlays()


func _get_panel_lock_reason(target: PanelContainer) -> String:
	if target == _panel_alchemy and not GameState.is_mortal_forge_unlocked() and not GameState.is_alchemy_unlocked():
		return "🔒 部落阶段尚未解锁百工锻造与丹火炼器（建造铁匠铺或晋升纪元1解锁凡武锻造）"
	if target == _panel_evolution and not GameState.is_evolution_unlocked():
		return "🔒 荒野初村尚无灵气道统（探荒开启灵气时代或晋升纪元2解锁道统演化）"
	if target == _panel_combat and not GameState.is_combat_expedition_unlocked():
		return "🔒 部落初期尚无力远征秘境（晋升纪元1或开启灵气时代解锁秘境出征）"
	return ""


func _refresh_progression_locks() -> void:
	if _nav_group_buttons.is_empty():
		return
	var is_mortal: bool = GameState.is_mortal_stage()
	var forge_ok: bool = GameState.is_mortal_forge_unlocked() or GameState.is_alchemy_unlocked()
	var evo_ok: bool = GameState.is_evolution_unlocked()
	var combat_ok: bool = GameState.is_combat_expedition_unlocked()
	var cult_any_ok: bool = forge_ok or evo_ok or combat_ok

	if _nav_group_buttons.has("sect"):
		var sb: Button = _nav_group_buttons["sect"]
		sb.text = "村落" if is_mortal else ("外事" if GameState.current_era == 1 and not GameState.is_cultivation_visible() else "宗门")
	if _nav_group_buttons.has("cultivate"):
		var cb: Button = _nav_group_buttons["cultivate"]
		if not cult_any_ok:
			cb.text = "🔒 修行"
		elif not GameState.is_cultivation_visible():
			cb.text = "百工"
		else:
			cb.text = "修行"
		cb.modulate = Color.WHITE if cult_any_ok else Color(0.68, 0.70, 0.76, 0.85)

	if _btn_alchemy_tab:
		_btn_alchemy_tab.text = ("丹火炼器" if GameState.is_alchemy_unlocked() else "百工锻造") if forge_ok else "🔒 锻造/丹炉"
		_btn_alchemy_tab.modulate = Color.WHITE if forge_ok else Color(0.68, 0.70, 0.76, 0.82)
	if _btn_evo_tab:
		_btn_evo_tab.text = "道统演化" if evo_ok else "🔒 道统演化"
		_btn_evo_tab.modulate = Color.WHITE if evo_ok else Color(0.68, 0.70, 0.76, 0.82)
	if _btn_combat_tab:
		_btn_combat_tab.text = "秘境出征" if combat_ok else "🔒 秘境出征"
		_btn_combat_tab.modulate = Color.WHITE if combat_ok else Color(0.68, 0.70, 0.76, 0.82)
	if _res_group_buttons.has("spirit"):
		var show_spirit: bool = GameState.is_cultivation_visible()
		var sp_btn: Button = _res_group_buttons["spirit"]
		if sp_btn:
			sp_btn.visible = show_spirit
		if not show_spirit and _res_group == "spirit":
			_res_group = "all"
			_refresh_res_group_buttons()
			_apply_resource_group_visibility()
	_refresh_saved_bases_dropdown()


func _refresh_panel_overlays() -> void:
	_refresh_tab_highlights()
	var any_panel := _is_any_bottom_panel_visible()
	var map_visible := not any_panel or _panel_build.visible
	_top_left_col.visible = map_visible
	_minimap_panel.visible = map_visible and not _hud_minimal
	if _objective_card:
		_objective_card.visible = (not _hud_minimal) and (not any_panel)
	if _btn_mini_obj:
		_btn_mini_obj.visible = (not _hud_minimal) and any_panel
	_refresh_selection_visibility()
	_sync_nav_group_state()


func _get_selected_labor_uids() -> Array:
	var uids: Array = []
	var allow_cult := GameState.current_era >= 2
	for u in _selected_units_cache:
		var ruid := int(u.get("resident_uid", -1))
		if ruid < 0 or int(u.get("visitor_uid", -1)) >= 0 or int(u.get("ai_settlement_uid", -1)) >= 0:
			continue
		if bool(u.get("is_cultivator", false)) and not allow_cult:
			continue
		if not uids.has(ruid):
			uids.append(ruid)
	return uids


func _refresh_selection_visibility() -> void:
	if _selection_panel == null:
		return
	var any_panel := _is_any_bottom_panel_visible()
	_selection_panel.visible = (not _selected_units_cache.is_empty()) and (not any_panel)
	if _quick_dispatch_bar:
		_quick_dispatch_bar.visible = (not _hud_minimal) and (not any_panel) and (_get_selected_labor_uids().size() >= 2)
	if _cult_sel_panel:
		var has_cult := false
		for u in _selected_units_cache:
			if bool(u.get("is_cultivator", false)):
				has_cult = true
				break
		_cult_sel_panel.visible = has_cult and (not any_panel) and (not _hud_minimal)

func _refresh_quick_dispatch_styles() -> void:
	var cur := String(GameState.get("auto_job_priority") if GameState.get("auto_job_priority") != null else "balanced")
	var pairs := [
		[_btn_auto_balanced, "balanced"], [_btn_auto_wood, "wood"], [_btn_auto_stone, "stone"],
		[_btn_auto_grain, "grain"], [_btn_auto_coal, "coal"], [_btn_auto_iron, "iron"], [_btn_auto_herb, "herb"],
	]
	for p in pairs:
		if p[0]:
			XianxiaTheme.apply_compact_button_variant(p[0], "gold" if cur == String(p[1]) else "slate")


func _refresh_tab_highlights() -> void:
	var pairs := [
		[_btn_build_tab, _panel_build],
		[_btn_cards_tab, _panel_cards],
		[_btn_disciples_tab, _panel_disciples],
		[_btn_alchemy_tab, _panel_alchemy],
		[_btn_diplomacy_tab, _panel_diplomacy],
		[_btn_evo_tab, _panel_evolution],
		[_btn_combat_tab, _panel_combat],
		[_btn_data_tab, _panel_data],
	]
	for pair in pairs:
		var btn: Button = pair[0]
		var pnl: PanelContainer = pair[1]
		if btn and pnl:
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if pnl.visible else "slate")
	if _btn_chronicle_tab:
		XianxiaTheme.apply_compact_button_variant(_btn_chronicle_tab, "slate")


func _ensure_bottom_nav_groups() -> void:
	if not _nav_group_buttons.is_empty():
		return
	_nav_member_hbox = HBoxContainer.new()
	_nav_member_hbox.name = "Subnav"
	_nav_member_hbox.visible = false
	_nav_member_hbox.add_theme_constant_override("separation", 4)
	_nav_member_hbox.add_child(VSeparator.new())
	$Dock/BottomBar/HBox.add_child(_nav_member_hbox)

	var member_map := {
		"build": _btn_build_tab, "cards": _btn_cards_tab, "disciples": _btn_disciples_tab,
		"alchemy": _btn_alchemy_tab, "diplomacy": _btn_diplomacy_tab, "evo": _btn_evo_tab,
		"combat": _btn_combat_tab, "chronicle": _btn_chronicle_tab, "data": _btn_data_tab,
	}
	for key in member_map.keys():
		var b: Button = member_map[key]
		if b == null:
			continue
		b.reparent(_nav_member_hbox, false)
		b.custom_minimum_size = Vector2(108, 30)
		b.add_theme_font_size_override("font_size", 13)
		b.visible = false
		_nav_member_buttons[String(key)] = b

	var hbox := $Dock/BottomBar/HBox as HBoxContainer
	if hbox == null:
		return
	for gk in NAV_GROUP_DEFS.keys():
		var info: Dictionary = NAV_GROUP_DEFS[gk]
		var gb := Button.new()
		gb.name = "BtnNavGroup_" + String(gk)
		gb.text = String(info.name)
		gb.custom_minimum_size = Vector2(110, 34)
		gb.add_theme_font_size_override("font_size", 15)
		var names := PackedStringArray()
		for key in info.members:
			names.append(member_map[key].text)
		gb.tooltip_text = " / ".join(names)
		XianxiaTheme.apply_compact_button_variant(gb, "ink")
		gb.icon = XianxiaTheme.load_tex("res://assets/icons/jade_%s.svg" % gk)
		gb.expand_icon = true
		gb.add_theme_constant_override("h_separation", 7)
		var group_key := String(gk)
		gb.pressed.connect(func() -> void: _on_nav_group_pressed(group_key))
		hbox.add_child(gb)
		_nav_group_buttons[group_key] = gb


func _nav_panel_for(key: String) -> PanelContainer:
	match key:
		"build": return _panel_build
		"cards": return _panel_cards
		"disciples": return _panel_disciples
		"alchemy": return _panel_alchemy
		"diplomacy": return _panel_diplomacy
		"evo": return _panel_evolution
		"combat": return _panel_combat
		"data": return _panel_data
	return null


func _nav_group_of_member(key: String) -> String:
	for gk in NAV_GROUP_DEFS.keys():
		var members: Array = NAV_GROUP_DEFS[gk].get("members", [])
		if key in members:
			return String(gk)
	return ""


func _on_nav_group_pressed(group_key: String) -> void:
	AudioManager.play_sfx("ui_click")
	var info: Dictionary = NAV_GROUP_DEFS.get(group_key, {})
	var members: Array = info.get("members", [])
	for member_key in members:
		var pnl := _nav_panel_for(String(member_key))
		if pnl and pnl.visible:
			_toggle_panel(pnl)
			return
	if members.is_empty():
		return
	var chosen_target: PanelContainer = null
	for member_key in members:
		var mk := String(member_key)
		if mk == "chronicle":
			if chosen_target == null:
				if _modal_chronicle and _modal_chronicle.has_method("open_modal"):
					_modal_chronicle.call("open_modal")
				return
		var cand := _nav_panel_for(mk)
		if cand and _get_panel_lock_reason(cand).is_empty():
			chosen_target = cand
			break
	if chosen_target == null:
		chosen_target = _nav_panel_for(String(members[0]))
	_toggle_panel(chosen_target)


func _sync_nav_group_state() -> void:
	var visible_key := ""
	for key in _nav_member_buttons.keys():
		var pnl := _nav_panel_for(String(key))
		if pnl and pnl.visible:
			visible_key = String(key)
			break
	if visible_key.is_empty() or _hud_minimal:
		for key in _nav_member_buttons.keys():
			_nav_member_buttons[key].visible = false
		_nav_member_hbox.visible = false
		for gk in _nav_group_buttons.keys():
			XianxiaTheme.apply_compact_button_variant(_nav_group_buttons[gk], "ink")
		return
	var group_key := _nav_group_of_member(visible_key)
	var group_info: Dictionary = NAV_GROUP_DEFS.get(group_key, {})
	var members: Array = group_info.get("members", [])
	for key in _nav_member_buttons.keys():
		_nav_member_buttons[key].visible = String(key) in members
	_nav_member_hbox.visible = true
	for gk in _nav_group_buttons.keys():
		XianxiaTheme.apply_compact_button_variant(_nav_group_buttons[gk], "gold" if String(gk) == group_key else "ink")


func _on_day_changed(yr: int, mon: int, d: int, season: String) -> void:
	if _lbl_year:
		var wid := String(GameState.get("current_weather")) if GameState.get("current_weather") != null else "clear"
		var winfo: Dictionary = GameData.SeasonClimateData.get_weather_info(wid)
		var temp_v: float = float(GameState.get("ambient_temp")) if GameState.get("ambient_temp") != null else 15.0
		_lbl_year.text = "第%d年·%d月%d日·%s · %s %.0f°C" % [yr, mon, d, season, String(winfo.get("name", "晴朗")), temp_v]
		if temp_v <= 4.0:
			_lbl_year.add_theme_color_override("font_color", Color("#7dd3fc"))
		elif temp_v >= 29.0:
			_lbl_year.add_theme_color_override("font_color", Color("#fb923c"))
		else:
			_lbl_year.add_theme_color_override("font_color", XianxiaTheme.BG_CARD)


func _on_affiliation_changed(_sect: Dictionary) -> void:
	_refresh_sect_badge()


func _refresh_sect_badge() -> void:
	if _lbl_sect_badge == null:
		return
	var sects: Array[Dictionary] = GameState.affiliated_sects
	if sects.is_empty() and GameState.is_mortal_stage():
		_lbl_sect_badge.visible = false
		return
	_lbl_sect_badge.visible = true
	var max_s: int = GameState.MAX_AFFILIATED_SECTS
	if sects.is_empty():
		_lbl_sect_badge.text = "[附属 0/%d]" % max_s
		_lbl_sect_badge.add_theme_color_override("font_color", XianxiaTheme.BG_PANEL)
		_lbl_sect_badge.tooltip_text = "未附属任何上宗（最多可附属 2 宗）"
	else:
		var lines: Array[String] = []
		var names: Array[String] = []
		for s in sects:
			names.append(String(s.get("name", "上宗")))
			lines.append("【%s】%s · 贡献%d · 好感%d/100" % [
				String(s.get("name", "")), String(s.get("grade_label", "")),
				int(s.get("contribution", 0)), int(s.get("favor", 30))
			])
		var first_name := names[0] if sects.size() == 1 else ("%s等" % names[0])
		_lbl_sect_badge.text = "[附属 %d/%d·%s]" % [sects.size(), max_s, first_name]
		_lbl_sect_badge.add_theme_color_override("font_color", XianxiaTheme.MAP_GOLD)
		_lbl_sect_badge.tooltip_text = "\n".join(lines)


func _on_resources_changed(_r: Dictionary) -> void:
	_resources_dirty = true
	_objectives_dirty = true


func _refresh_resources() -> void:
	var r: Dictionary = GameState.resources
	var caps: Dictionary = GameState.storage_caps
	if _last_resource_era == GameState.current_era and _last_resources == r and _last_storage_caps == caps:
		return
	_last_resource_era = GameState.current_era
	_last_resources = r.duplicate()
	_last_storage_caps = caps.duplicate()
	_val_pop.text = "人口 %d/%d · 民心 %.0f" % [int(r.get("population", 0)), int(r.get("pop_cap", 0)), float(r.get("morale", 0.0))]

	_set_capped_res_label(_val_grain, "粮", "grain", r, caps)
	_val_grain.text = "%s · 水%.0f" % [_val_grain.text, float(r.get("water", 40.0))]
	_set_capped_res_label(_val_wood, "木", "wood", r, caps)
	_set_capped_res_label(_val_stone, "石", "stone", r, caps)
	_set_capped_res_label(_val_coal, "煤", "coal", r, caps)
	_set_capped_res_label(_val_silver, "银", "silver", r, caps)

	var iron_v := float(r.get("iron", 0.0))
	var herb_v := float(r.get("herb", 0.0))
	var ss_v := float(r.get("spirit_stone", 0.0))
	var jade_v := float(r.get("spirit_jade", 0.0))
	var pill_v := int(r.get("pill", 0))
	var tg := int(r.get("talisman_guard", 0))
	var tt := int(r.get("talisman_thunder", 0))
	var t_extra := int(r.get("talisman_swift", 0)) + int(r.get("talisman_spirit", 0)) + int(r.get("talisman_breach", 0)) + int(r.get("talisman_heal", 0)) + int(r.get("talisman_soul", 0))
	var d_cores := int(r.get("demon_core_1", 0)) + int(r.get("demon_core_2", 0)) + int(r.get("demon_core_3", 0))
	var bb_v := int(r.get("beast_blood", 0))

	_set_capped_res_label(_val_iron, "铁", "iron", r, caps)
	_set_capped_res_label(_val_herb, "药", "herb", r, caps)
	_set_capped_res_label(_val_spirit_stone, "灵", "spirit_stone", r, caps, Color(0.24, 0.42, 0.54, 1))
	_set_capped_res_label(_val_spirit_jade, "玉", "spirit_jade", r, caps, Color(0.20, 0.44, 0.32, 1))

	_val_pill.text = "丹 %d" % pill_v
	_val_talisman.text = ("符 %d/%d+%d" % [tg, tt, t_extra]) if t_extra > 0 else ("符 %d/%d" % [tg, tt])
	_val_demon_core.text = "妖丹 %d" % d_cores
	_val_beast_blood.text = "妖血 %d" % bb_v
	_val_aura.text = "灵气 %.0f" % float(r.get("aura", 0.0))

	var era_unlocked := GameState.current_era >= 1
	var spirit_seen := GameState.is_cultivation_visible() or float(r.get("aura", 0.0)) > 0.0
	_set_chip_eligible(_chip_aura, spirit_seen)
	_set_chip_eligible(_chip_iron, era_unlocked or iron_v > 0.0)
	_set_chip_eligible(_chip_herb, era_unlocked or herb_v > 0.0)
	_set_chip_eligible(_chip_spirit, spirit_seen or ss_v > 0.0)
	_set_chip_eligible(_chip_jade, spirit_seen or jade_v > 0.0)
	_set_chip_eligible(_chip_pill, GameState.is_alchemy_unlocked() or pill_v > 0)
	_set_chip_eligible(_chip_talisman, GameState.is_talisman_unlocked() or (tg + tt + t_extra) > 0)
	_set_chip_eligible(_chip_demon_core, era_unlocked or d_cores > 0)
	_set_chip_eligible(_chip_beast_blood, era_unlocked or bb_v > 0)
	_refresh_progression_locks()
	_apply_resource_group_visibility()

	var cap_lines: Array[String] = []
	for ck in ["grain", "wood", "stone", "coal", "silver", "iron", "herb", "spirit_stone", "spirit_jade"]:
		var cv := float(r.get(ck, 0.0))
		var cp := float(caps.get(ck, 999.0))
		var full_tag := " [已满]" if cv >= cp * 0.99 else ""
		cap_lines.append("%s %.0f/%.0f%s" % [String(CAP_LABELS.get(ck, ck)), cv, cp, full_tag])
	var full_tip := "【宗门库容明细】\n%s\n丹 %d · 符 %d/%d · 妖丹 %d · 妖血 %d · 灵气 %.0f" % [
		" | ".join(cap_lines), pill_v, tg, tt, d_cores, bb_v, float(r.get("aura", 0.0))
	]
	if _resource_row:
		_resource_row.tooltip_text = full_tip
	if _icon_storage:
		_icon_storage.tooltip_text = full_tip


func _ensure_resource_groups() -> void:
	if not _res_group_buttons.is_empty():
		return
	var group_map := {
		"base": [_chip_pop, _chip_grain, _chip_wood, _chip_stone, _chip_coal, _chip_silver, _chip_iron, _chip_herb, _chip_spirit, _chip_aura],
		"spirit": [_chip_jade, _chip_pill],
		"war": [_chip_talisman, _chip_demon_core, _chip_beast_blood],
	}
	for gk in group_map.keys():
		for chip in group_map[gk]:
			if chip == null:
				continue
			chip.set_meta("res_group", gk)
			chip.set_meta("eligible", true)
			_chip_groups[chip] = gk
	if _resource_row == null:
		return
	var tabs := HBoxContainer.new()
	tabs.name = "ResGroupTabs"
	tabs.add_theme_constant_override("separation", 2)
	for def in RES_GROUP_DEFS:
		var key := String(def[0])
		var label := String(def[1])
		var b := Button.new()
		b.name = "BtnResGroup_" + key
		b.text = label
		b.custom_minimum_size = Vector2(44, 22)
		b.add_theme_font_size_override("font_size", 12)
		b.tooltip_text = "按类别筛选顶部资源显示"
		b.pressed.connect(func() -> void: _set_res_group(key))
		XianxiaTheme.apply_compact_button_variant(b, "slate")
		tabs.add_child(b)
		_res_group_buttons[key] = b
	_resource_row.add_child(tabs)
	_resource_row.move_child(tabs, 1)
	_refresh_res_group_buttons()


func _set_res_group(key: String) -> void:
	AudioManager.play_sfx("ui_click")
	_res_group = key
	_refresh_res_group_buttons()
	_apply_resource_group_visibility()


func _refresh_res_group_buttons() -> void:
	for key in _res_group_buttons.keys():
		var btn: Button = _res_group_buttons[key]
		if btn:
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if String(key) == _res_group else "slate")


func _set_chip_eligible(chip: Control, eligible: bool) -> void:
	if chip:
		chip.set_meta("eligible", eligible)


func _apply_resource_group_visibility() -> void:
	for chip in _chip_groups.keys():
		var c := chip as Control
		if c == null:
			continue
		var eligible := bool(c.get_meta("eligible", true))
		var grp := String(_chip_groups[chip])
		c.visible = eligible and (_res_group == "all" or grp == _res_group)


func _set_capped_res_label(lbl: Label, short_name: String, key: String, r: Dictionary, caps: Dictionary, base_col: Color = XianxiaTheme.TEXT_PRIMARY) -> void:
	if lbl == null:
		return
	var v := float(r.get(key, 0.0))
	var cp := float(caps.get(key, 999999.0))
	var full := cp < 99999.0 and v >= cp * 0.99
	lbl.text = "%s %.0f%s" % [short_name, v, "[满]" if full else ""]
	lbl.add_theme_color_override("font_color", XianxiaTheme.DEMON_ORANGE if full else base_col)
	lbl.tooltip_text = "%s：%.0f / %.0f" % [String(CAP_LABELS.get(key, short_name)), v, cp]


func _on_minimap_mode_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_minimap_mode = "global" if _minimap_mode == "local" else "local"
	if _world_map and _world_map.has_method("set_minimap_mode"):
		_world_map.call("set_minimap_mode", _minimap_mode)
	_refresh_minimap_header()
	_refresh_saved_bases_dropdown()
	if _minimap_canvas and _minimap_canvas.has_method("mark_dirty"):
		_minimap_canvas.call("mark_dirty")


func _on_toggle_minimap_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	_minimap_collapsed = not _minimap_collapsed
	if _minimap_canvas:
		_minimap_canvas.visible = not _minimap_collapsed
	if _btn_toggle_minimap:
		_btn_toggle_minimap.text = "+" if _minimap_collapsed else "-"
	if _minimap_panel:
		_minimap_panel.offset_top = -104.0 if _minimap_collapsed else -226.0


func _on_minimap_home_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var target_g := GameState.valley_center
	var bases: Array = GameState.get("saved_bases") if GameState.get("saved_bases") != null else []
	if _opt_saved_bases and _opt_saved_bases.selected >= 0 and _opt_saved_bases.selected < bases.size():
		target_g = Vector2i(bases[_opt_saved_bases.selected].get("grid_pos", GameState.valley_center))
	if _world_map and _world_map.has_method("focus_grid"):
		_world_map.call("focus_grid", target_g)


func _on_pin_base_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var pos := GameState.valley_center
	if _inspected_uid > 0:
		var b := GameState.get_building_by_uid(_inspected_uid)
		if not b.is_empty():
			pos = Vector2i(b.get("grid_pos", pos))
			if GameState.has_method("add_saved_base"):
				GameState.call("add_saved_base", String(b.get("name", "分坛")), pos)
			return
	if _world_map and _world_map.get("camera") != null and _world_map.has_method("world_to_grid"):
		pos = _world_map.call("world_to_grid", _world_map.camera.position)
	var bases_cnt: int = GameState.saved_bases.size() if GameState.get("saved_bases") != null else 1
	if GameState.has_method("add_saved_base"):
		GameState.call("add_saved_base", "分坛·%d" % bases_cnt, pos)


func _on_saved_base_selected(idx: int) -> void:
	var bases: Array = GameState.get("saved_bases") if GameState.get("saved_bases") != null else []
	if idx < 0 or idx >= bases.size():
		return
	AudioManager.play_sfx("ui_click")
	var gp := Vector2i(bases[idx].get("grid_pos", GameState.valley_center))
	if _world_map and _world_map.has_method("focus_grid"):
		_world_map.call("focus_grid", gp)


func _refresh_saved_bases_dropdown() -> void:
	if _opt_saved_bases == null:
		return
	var prev := _opt_saved_bases.selected
	_opt_saved_bases.clear()
	var bases: Array = GameState.get("saved_bases") if GameState.get("saved_bases") != null else []
	for i in range(bases.size()):
		var b: Dictionary = bases[i]
		var gp := Vector2i(b.get("grid_pos", GameState.valley_center))
		var bname := String(b.get("name", "据点"))
		if i == 0 and bname == "主山门":
			bname = GameState.get_settlement_title()
		_opt_saved_bases.add_item("%s (%d,%d)" % [bname, gp.x, gp.y])
	if _opt_saved_bases.item_count > 0:
		_opt_saved_bases.selected = clampi(prev if prev >= 0 else 0, 0, _opt_saved_bases.item_count - 1)


var _last_nonzero_speed: int = 1


func _refresh_minimap_header() -> void:
	if _lbl_minimap:
		_lbl_minimap.text = "堪舆 %d" % GameState.map_size
		_lbl_minimap.tooltip_text = "框选门人右键迷雾探索开图；驱散迷雾后方可修路营建与寻访邻邦。"
	if _btn_minimap_mode:
		_btn_minimap_mode.text = "全域" if _minimap_mode == "global" else "近域"
		XianxiaTheme.apply_compact_button_variant(_btn_minimap_mode, "gold" if _minimap_mode == "global" else "slate")


func _on_era_changed(new_era: int, era_info: Dictionary) -> void:
	_refresh_minimap_header()
	_selection_dirty = true
	if _lbl_era_badge:
		_lbl_era_badge.text = String(era_info.get("badge", "纪元 %d" % new_era))
		if new_era < 4:
			var nxt := GameData.get_era(new_era + 1)
			_lbl_era_badge.tooltip_text = "下纪元【%s】要求：人口>=%d、建筑>=%d、灵石>=%d" % [
				nxt.get("name", ""), int(nxt.get("req_pop", 0)), int(nxt.get("req_buildings", 0)), int(nxt.get("req_spirit_stones", 0))
			]
		else:
			_lbl_era_badge.tooltip_text = "已达万古道统终极纪元！"
	if new_era < 3:
		_on_cataclysm_countdown(0.0, "peaceful", -1.0)
	_on_resources_changed(GameState.resources)


func _on_dao_changed(dao_info: Dictionary) -> void:
	if _lbl_dao_title:
		_lbl_dao_title.text = String(dao_info.get("title", "尚未入仙道的凡俗小镇"))


func _on_speed_changed(speed: int) -> void:
	if speed > 0:
		_last_nonzero_speed = speed
	_btn_pause.set_pressed_no_signal(speed == 0)
	_btn_speed1.set_pressed_no_signal(speed == 1)
	_btn_speed2.set_pressed_no_signal(speed == 2)
	_btn_speed4.set_pressed_no_signal(speed == 4)
	_btn_speed8.set_pressed_no_signal(speed == 8)
	XianxiaTheme.apply_compact_button_variant(_btn_pause, "cinnabar" if speed == 0 else "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_speed1, "gold" if speed == 1 else "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_speed2, "gold" if speed == 2 else "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_speed4, "gold" if speed == 4 else "ink")
	XianxiaTheme.apply_compact_button_variant(_btn_speed8, "gold" if speed == 8 else "ink")


func _on_cataclysm_countdown(progress: float, next_id: String, seconds_left: float) -> void:
	if seconds_left < 0.0 or next_id == "peaceful" or GameState.current_era < 3:
		if _cataclysm_style == "peaceful":
			return
		_cataclysm_style = "peaceful"
		if _peace_icon:
			_peace_icon.visible = true
		if _cataclysm_bar:
			_cataclysm_bar.visible = false
			_cataclysm_bar.value = 0.0
		if _lbl_cataclysm_warn:
			_lbl_cataclysm_warn.text = "凡俗安宁"
			_lbl_cataclysm_warn.add_theme_color_override("font_color", Color("#a6e4c7"))
		return

	if _peace_icon:
		_peace_icon.visible = false
	var cdata := GameData.get_cataclysm(next_id)
	var cname: String = cdata.get("name", next_id)
	var style := "cinnabar" if progress >= 0.75 else "gold"
	if _cataclysm_bar:
		_cataclysm_bar.visible = true
		_cataclysm_bar.value = progress * 100.0
	if _lbl_cataclysm_warn:
		_lbl_cataclysm_warn.text = "%s %.0fs" % [cname, seconds_left]
	if style != _cataclysm_style:
		_cataclysm_style = style
		XianxiaTheme.apply_bar_variant(_cataclysm_bar, style)
		if _lbl_cataclysm_warn:
			_lbl_cataclysm_warn.add_theme_color_override("font_color", Color("#ffa68e") if progress >= 0.75 else XianxiaTheme.MAP_GOLD)


func _on_blueprint_selected(bid: String) -> void:
	if _blueprint_banner == null:
		return
	if bid.is_empty():
		_blueprint_banner.visible = false
	else:
		var cfg := GameData.get_building(bid)
		var cost_txt := _format_cost_short(cfg.get("cost", {}))
		_lbl_blueprint.text = "建造蓝图：【%s】· %s行\n造价 %s　左键绿格落成 / 右键取消 [按 R 旋转朝向]" % [
			cfg.get("name", bid), cfg.get("elem", "无"), cost_txt
		]
		if _blueprint_preview:
			_blueprint_preview.texture = _building_preview_texture(cfg)
		_blueprint_banner.visible = true


func _on_log_message(text: String, tone: String) -> void:
	_log_lines.append({"text": text, "tone": tone})
	if _log_lines.size() > 2:
		_log_lines.pop_front()
	_log_history.append({
		"text": text,
		"tone": tone,
		"time": "第%d年%d月" % [GameState.year, GameState.month],
	})
	if _log_history.size() > MAX_LOG_HISTORY:
		_log_history.pop_front()
	_log_fade_timer = LOG_FADE_DURATION
	if _log_history_panel and _log_history_panel.visible:
		_refresh_log_history()
	else:
		_log_unread += 1
		_update_log_history_button()
	if _log_banner and not _hud_minimal:
		_log_banner.visible = true
		_log_banner.modulate.a = 1.0
	_refresh_logs()


func _ensure_objectives_ui() -> void:
	if _btn_obj_more != null:
		return
	var header := _obj_title.get_parent()
	_obj_title.add_theme_font_size_override("font_size", 14)
	_obj_title.add_theme_color_override("font_color", XianxiaTheme.JADE)
	_objectives_list.add_theme_constant_override("separation", 5)
	# 局势和洞府数量不限，给下方的门人列表和指令栏留出空间。
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	_obj_body.add_child(scroll)
	_obj_body.move_child(scroll, 0)
	_objectives_list.reparent(scroll, false)
	_objectives_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_objectives_list.minimum_size_changed.connect(func() -> void:
		scroll.custom_minimum_size.y = minf(_objectives_list.get_combined_minimum_size().y, 242.0)
	)
	_btn_obj_more = Button.new()
	_btn_obj_more.name = "BtnObjMore"
	_btn_obj_more.text = "更多"
	_btn_obj_more.custom_minimum_size = Vector2(38, 22)
	for btn in [_btn_idle_workers, _btn_activity_toggle, _btn_obj_more, _btn_toggle_objectives]:
		btn.add_theme_font_size_override("font_size", 12)
	_btn_obj_more.tooltip_text = "切换简略目标与全部目标、核心设施、局势和洞府"
	_btn_obj_more.visible = false
	XianxiaTheme.apply_compact_button_variant(_btn_obj_more, "slate")
	_obj_body.visibility_changed.connect(func() -> void:
		_btn_obj_more.disabled = not _obj_body.visible
	)
	_btn_obj_more.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		_obj_show_all = not _obj_show_all
		_refresh_objectives()
	)
	header.add_child(_btn_obj_more)
	header.move_child(_btn_obj_more, _btn_toggle_objectives.get_index())


func _refresh_logs() -> void:
	var labels := [_lbl_log1, _lbl_log2]
	for i in range(labels.size()):
		var lbl: Label = labels[i]
		if lbl == null:
			continue
		if i < _log_lines.size():
			var item: Dictionary = _log_lines[i]
			lbl.text = String(item.text)
			lbl.add_theme_color_override("font_color", _tone_color(String(item.tone)))
			lbl.visible = true
		else:
			lbl.visible = false


func _ensure_log_history_ui() -> void:
	if _btn_log_history != null:
		return
	var log_vbox := get_node_or_null("TopLeftColumn/LogBanner/LogMargin/LogVBox") as VBoxContainer
	if log_vbox:
		var header := HBoxContainer.new()
		header.name = "LogHeader"
		header.add_theme_constant_override("separation", 4)
		header.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var title := Label.new()
		title.text = "山门纪事"
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title.add_theme_font_size_override("font_size", 12)
		title.add_theme_color_override("font_color", XianxiaTheme.GOLD_DIM)
		header.add_child(title)

		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		header.add_child(spacer)

		_btn_log_history = Button.new()
		_btn_log_history.name = "BtnLogHistory"
		_btn_log_history.text = "记录"
		_btn_log_history.custom_minimum_size = Vector2(54, 18)
		_btn_log_history.add_theme_font_size_override("font_size", 12)
		_btn_log_history.tooltip_text = "展开最近的游戏消息记录"
		XianxiaTheme.apply_compact_button_variant(_btn_log_history, "slate")
		_btn_log_history.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_toggle_log_history()
		)
		header.add_child(_btn_log_history)
		log_vbox.add_child(header)
		log_vbox.move_child(header, 0)

	var panel := PanelContainer.new()
	panel.name = "LogHistoryPanel"
	panel.visible = false
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.offset_left = 10.0
	panel.offset_top = 148.0
	panel.offset_right = 390.0
	panel.offset_bottom = 508.0
	XianxiaTheme.apply_panel_variant(panel, "lacquer")

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_bottom", 6)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	margin.add_child(vb)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	var head_title := Label.new()
	head_title.text = "消息记录"
	head_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_title.add_theme_font_size_override("font_size", 13)
	head_title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	head.add_child(head_title)
	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(32, 22)
	close.add_theme_font_size_override("font_size", 12)
	XianxiaTheme.apply_compact_button_variant(close, "cinnabar")
	close.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		panel.visible = false
	)
	head.add_child(close)
	vb.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)

	_log_history_vbox = VBoxContainer.new()
	_log_history_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_history_vbox.add_theme_constant_override("separation", 3)
	scroll.add_child(_log_history_vbox)

	_log_history_panel = panel
	add_child(panel)
	var modals := get_node_or_null("Modals")
	if modals:
		move_child(panel, modals.get_index())
	_update_log_history_button()


func _toggle_log_history() -> void:
	if _log_history_panel == null:
		return
	var will_show := not _log_history_panel.visible
	_log_history_panel.visible = will_show
	if will_show:
		_log_unread = 0
		_refresh_log_history()
		_update_log_history_button()


func _refresh_log_history() -> void:
	if _log_history_vbox == null:
		return
	for c in _log_history_vbox.get_children():
		_log_history_vbox.remove_child(c)
		c.queue_free()
	if _log_history.is_empty():
		var empty := Label.new()
		empty.text = "暂无消息。"
		empty.add_theme_font_size_override("font_size", 11)
		empty.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
		_log_history_vbox.add_child(empty)
		return
	for i in range(_log_history.size() - 1, -1, -1):
		var item: Dictionary = _log_history[i]
		var lbl := Label.new()
		lbl.text = "[%s] %s" % [String(item.get("time", "")), String(item.get("text", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", _tone_color(String(item.get("tone", ""))))
		_log_history_vbox.add_child(lbl)


func _update_log_history_button() -> void:
	if _btn_log_history == null:
		return
	_btn_log_history.text = ("记录(%d)" % _log_unread) if _log_unread > 0 else "记录"
	XianxiaTheme.apply_compact_button_variant(_btn_log_history, "gold" if _log_unread > 0 else "slate")


func _building_preview_texture(cfg: Dictionary) -> Texture2D:
	var sprite_key := String(cfg.get("sprite", ""))
	if not sprite_key.is_empty():
		var tex := XianxiaTheme.load_tex("res://assets/sprites/%s.png" % sprite_key)
		if tex:
			return tex
	return XianxiaTheme.load_ui_icon("ui_tab_build")


func _format_cost_short(cost: Dictionary) -> String:
	const NAMES := {
		"grain": "粮", "wood": "木", "stone": "石",
		"silver": "银", "iron": "铁", "herb": "药",
		"coal": "煤", "spirit_jade": "玉",
		"spirit_stone": "灵", "pill": "丹",
	}
	var parts: Array[String] = []
	for k in cost.keys():
		parts.append("%s%d" % [NAMES.get(k, k), int(cost[k])])
	return " ".join(parts) if not parts.is_empty() else "免费"


func _era_progress_text() -> String:
	if GameState.current_era >= 4:
		return ""
	var rep := GameState.get_era_progress_report()
	var progress := "晋升%s  ·  年份 %d/%d  ·  核心 %d/%d 类\n完工 %d/%d 栋  ·  人口 %d/%d" % [
		GameData.get_era(rep.next_era).name, rep.year, rep.eff_min_year,
		rep.tech_done, ceili(rep.tech_total * rep.req_tech_ratio),
		rep.buildings, rep.req_buildings, rep.pop, rep.req_pop,
	]
	if rep.req_spirit_stones > 0:
		progress += "  ·  灵石 %d/%d" % [rep.spirit_stone, rep.req_spirit_stones]
	if _obj_show_all:
		progress += "\n核心设施覆盖率 %d%%（%d/%d）" % [roundi(rep.tech_ratio * 100), rep.tech_done, rep.tech_total]
		if rep.milestone_years > 0:
			progress += "  ·  破壁缩短 %d 年" % rep.milestone_years
	return progress


func _refresh_objectives() -> void:
	if _objectives_list == null:
		return
	# 只比较显示内容和按钮目标，避免引用原地变化的局势、洞府字典。
	var objs := GameState.get_current_objectives()
	var report := _era_progress_text()
	var situations: Array[Dictionary] = []
	for sit in GameState.active_situations:
		var title := String(sit.get("title", "未知局势"))
		var stage := String(sit.get("stage", ""))
		var ready := bool(sit.get("ready_prompt", false))
		var desc := "%s · %s" % [title, stage]
		if not ready:
			desc += "（%d月）" % int(sit.get("months_left", 0))
		situations.append({"id": String(sit.get("id", "")), "text": desc, "ready": ready})
	var caves: Array[Dictionary] = []
	for id in GameState.cave_outposts:
		var op: Variant = GameState.cave_outposts[id]
		if op is Dictionary:
			var desc := "%s · 灵气 %.0f" % [String(op.get("name", "洞府")), float(op.get("aura_current", op.get("aura_base", 30.0)))]
			caves.append({"id": int(id), "text": desc})
	var content := [objs, report, situations, caves, _obj_show_all]
	if content == _last_objectives:
		return
	_last_objectives = content
	for c in _objectives_list.get_children():
		_objectives_list.remove_child(c)
		c.queue_free()

	var done_count := 0
	var shown := 0
	for item in objs:
		var done := bool(item.get("done", false))
		if done:
			done_count += 1
		if not _obj_show_all and (done or shown >= 3):
			continue
		shown += 1
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s  %s" % ["已完成" if done else "◇", String(item.get("text", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED if done else XianxiaTheme.TEXT_PRIMARY)
		lbl.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl)
		var act := String(item.get("action", ""))
		if not done and not act.is_empty():
			var act_btn := Button.new()
			act_btn.text = String(item.get("action_label", "前往"))
			act_btn.custom_minimum_size = Vector2(56, 24)
			act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			act_btn.add_theme_font_size_override("font_size", 12)
			XianxiaTheme.apply_compact_button_variant(act_btn, "jade")
			var act_copy := act
			act_btn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				_on_objective_action(act_copy)
			)
			row.add_child(act_btn)
		_objectives_list.add_child(row)
	_obj_title.text = "目标 %d/%d" % [done_count, objs.size()]
	if _btn_mini_obj:
		_btn_mini_obj.text = _obj_title.text
	if not report.is_empty():
		var rep_lbl := Label.new()
		rep_lbl.name = "LblEraProgressReport"
		rep_lbl.text = report
		rep_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rep_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rep_lbl.add_theme_stylebox_override("normal", XianxiaTheme.make_box(XianxiaTheme.JADE, XianxiaTheme.BRASS, 1, 3, 5, 4))
		rep_lbl.add_theme_color_override("font_color", XianxiaTheme.BG_CARD)
		rep_lbl.add_theme_font_size_override("font_size", 12)
		_objectives_list.add_child(rep_lbl)

	var has_details := not report.is_empty() or not situations.is_empty() or not caves.is_empty()
	_apply_objectives_fold(objs.size() > 3 or done_count > 0 or has_details)
	if not _obj_show_all:
		return
	var extra := VBoxContainer.new()
	extra.name = "ObjExtra"
	extra.add_theme_constant_override("separation", 3)
	_objectives_list.add_child(extra)
	if not report.is_empty():
		var names := PackedStringArray()
		for bid in GameData.get_era(GameState.current_era).core_buildings:
			names.append(GameData.get_building(bid).name)
		var facilities := Label.new()
		facilities.text = "核心设施  ·  " + "、".join(names)
		facilities.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		facilities.add_theme_font_size_override("font_size", 12)
		facilities.add_theme_color_override("font_color", XianxiaTheme.JADE)
		extra.add_child(facilities)
	if not situations.is_empty():
		var sit_hdr := Label.new()
		sit_hdr.text = "「大世局势」"
		sit_hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		sit_hdr.add_theme_font_size_override("font_size", 13)
		extra.add_child(sit_hdr)
		for sit in situations:
			var ready: bool = sit.ready
			var srow := HBoxContainer.new()
			srow.add_theme_constant_override("separation", 4)
			var slbl := Label.new()
			slbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slbl.text = sit.text
			slbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			slbl.add_theme_color_override("font_color", XianxiaTheme.JADE if ready else XianxiaTheme.TEXT_MUTED)
			slbl.add_theme_font_size_override("font_size", 12)
			srow.add_child(slbl)
			if ready:
				var sbtn := Button.new()
				sbtn.text = "待抉择"
				sbtn.custom_minimum_size = Vector2(58, 20)
				sbtn.add_theme_font_size_override("font_size", 12)
				XianxiaTheme.apply_compact_button_variant(sbtn, "gold")
				var sid_copy: String = sit.id
				sbtn.pressed.connect(func() -> void:
					AudioManager.play_sfx("ui_click")
					GameState.open_situation(sid_copy)
				)
				srow.add_child(sbtn)
			extra.add_child(srow)

	if not caves.is_empty():
		var cave_hdr := Label.new()
		cave_hdr.text = "「洞府世界」"
		cave_hdr.add_theme_color_override("font_color", XianxiaTheme.JADE)
		cave_hdr.add_theme_font_size_override("font_size", 13)
		extra.add_child(cave_hdr)
		for cave in caves:
			var crow := HBoxContainer.new()
			crow.add_theme_constant_override("separation", 4)
			var clbl := Label.new()
			clbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			clbl.text = cave.text
			clbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			clbl.add_theme_color_override("font_color", XianxiaTheme.AZURE)
			clbl.add_theme_font_size_override("font_size", 12)
			crow.add_child(clbl)
			var cbtn := Button.new()
			cbtn.text = "进入"
			cbtn.custom_minimum_size = Vector2(54, 20)
			cbtn.add_theme_font_size_override("font_size", 12)
			XianxiaTheme.apply_compact_button_variant(cbtn, "jade")
			var cuid_copy: int = cave.id
			cbtn.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				GameState.enter_cave_world(cuid_copy, [])
			)
			crow.add_child(cbtn)
			extra.add_child(crow)


func _apply_objectives_fold(has_more: bool) -> void:
	_btn_obj_more.visible = has_more
	_btn_obj_more.text = "精简" if _obj_show_all else "更多"
	XianxiaTheme.apply_compact_button_variant(_btn_obj_more, "gold" if _obj_show_all else "slate")


func _on_objective_action(action: String) -> void:
	match action:
		"build":
			if not _panel_build.visible:
				_toggle_panel(_panel_build)
		"cards":
			if not _panel_cards.visible:
				_toggle_panel(_panel_cards)
		"disciples":
			if not _panel_disciples.visible:
				_toggle_panel(_panel_disciples)
		"diplomacy":
			if not _panel_diplomacy.visible:
				_toggle_panel(_panel_diplomacy)
			if _panel_diplomacy.has_method("_switch_tab"):
				_panel_diplomacy.call("_switch_tab", "visitors")
		"combat":
			if not _panel_combat.visible:
				_toggle_panel(_panel_combat)
		"evolution":
			if not _panel_evolution.visible:
				_toggle_panel(_panel_evolution)


func _refresh_idle_worker_button() -> void:
	if _btn_idle_workers == null:
		return
	var cnt := 0
	if _world_map and _world_map.has_method("get_idle_worker_count"):
		cnt = int(_world_map.call("get_idle_worker_count"))
	elif GameState.has_method("get_residents_activity_summary"):
		var summ: Dictionary = GameState.call("get_residents_activity_summary")
		cnt = int(summ.get("idle_count", 0))
	_btn_idle_workers.text = "空闲: %d" % cnt
	XianxiaTheme.apply_compact_button_variant(_btn_idle_workers, "gold" if cnt > 0 else "slate")


func _refresh_activity_list() -> void:
	_activity_dirty = false
	if _activity_vbox == null or not GameState.has_method("get_residents_activity_summary"):
		return
	var summ: Dictionary = GameState.call("get_residents_activity_summary")
	if _last_activity == summ:
		return
	_last_activity = summ
	if _lbl_activity_summary:
		_lbl_activity_summary.text = "门人去向 · 空闲 %d · 忙碌 %d" % [
			int(summ.get("idle_count", 0)), int(summ.get("working_count", 0))
		]
	for c in _activity_vbox.get_children():
		c.queue_free()
	var items: Array = summ.get("items", [])
	for it in items:
		var lbl := Label.new()
		lbl.text = "%s(%s) · %s" % [
			String(it.get("name", "无名")), String(it.get("realm_name", "凡人")), String(it.get("activity_text", "待命"))
		]
		lbl.clip_text = true
		lbl.add_theme_font_size_override("font_size", 10)
		var tag := String(it.get("state_tag", "idle"))
		var col := XianxiaTheme.GOLD_BRIGHT if tag == "idle" else (XianxiaTheme.CINNABAR if tag == "sick" else (XianxiaTheme.AZURE if tag == "away" else XianxiaTheme.JADE))
		lbl.add_theme_color_override("font_color", col)
		_activity_vbox.add_child(lbl)


func _send_unit_order(order_type: String) -> void:
	AudioManager.play_sfx("ui_click")
	if _world_map and _world_map.has_method("command_selected_units"):
		_world_map.call("command_selected_units", order_type)
		if _world_map.has_method("get_selected_units_info"):
			_selected_units_cache = _world_map.call("get_selected_units_info")
		_render_selection_panel()


func _on_selection_changed(units_info: Array) -> void:
	if units_info == _selected_units_cache:
		return
	_selected_units_cache = units_info.duplicate()
	if units_info.is_empty():
		_selected_resident_uid = -1
		_refresh_selection_visibility()
		return

	var has_cult := false
	var has_mortal := false
	for u in units_info:
		if bool(u.get("is_cultivator", false)):
			has_cult = true
		else:
			has_mortal = true
	if has_cult and not has_mortal:
		_selection_mode = "cultivator"
	elif has_mortal and not has_cult:
		_selection_mode = "mortal"
	elif has_cult and _selection_mode != "mortal" and _selection_mode != "cultivator":
		_selection_mode = "cultivator"

	_render_selection_panel()
	_refresh_selection_visibility()


func _render_selection_panel() -> void:
	_selection_dirty = false
	if _selection_panel == null or _selected_units_cache.is_empty():
		return

	var mortals: Array[Dictionary] = []
	var cultivators: Array[Dictionary] = []
	for u in _selected_units_cache:
		if bool(u.get("is_cultivator", false)):
			cultivators.append(u)
		else:
			mortals.append(u)

	var mixed := (not mortals.is_empty()) and (not cultivators.is_empty())
	if _btn_mode_mortals:
		_btn_mode_mortals.visible = mixed
		_btn_mode_mortals.text = "凡人(%d)" % mortals.size()
	if _btn_mode_cultivators:
		_btn_mode_cultivators.visible = mixed
		_btn_mode_cultivators.text = "修士(%d)" % cultivators.size()

	if _selection_mode == "cultivator" and cultivators.is_empty():
		_selection_mode = "mortal"
	elif _selection_mode == "mortal" and mortals.is_empty():
		_selection_mode = "cultivator"

	if mixed:
		XianxiaTheme.apply_compact_button_variant(_btn_mode_mortals, "gold" if _selection_mode == "mortal" else "slate")
		XianxiaTheme.apply_compact_button_variant(_btn_mode_cultivators, "gold" if _selection_mode == "cultivator" else "slate")

	var show_cult := _selection_mode == "cultivator" and not cultivators.is_empty()
	var cult_labor_unlocked := show_cult and GameState.current_era >= 2
	if not cult_labor_unlocked:
		_cult_page = 0
	if _btn_cult_page:
		_btn_cult_page.visible = cult_labor_unlocked
		if cult_labor_unlocked:
			_btn_cult_page.text = "劳作页 1/2 ↓" if _cult_page == 0 else "仙修页 2/2 ↑"
			XianxiaTheme.apply_compact_button_variant(_btn_cult_page, "jade" if _cult_page == 1 else "gold")
	var show_labor_row := (not show_cult) or (cult_labor_unlocked and _cult_page == 1)
	if _orders_mortal_row:
		_orders_mortal_row.visible = show_labor_row
	if _orders_cult_row:
		_orders_cult_row.visible = show_cult and not show_labor_row

	var active_group: Array[Dictionary] = cultivators if show_cult else mortals
	var first: Dictionary = active_group[0] if not active_group.is_empty() else _selected_units_cache[0]
	_selected_resident_uid = int(first.get("resident_uid", first.get("uid", -1)))
	if _btn_inspect_resident:
		_btn_inspect_resident.visible = _selected_resident_uid > 0

	if show_cult:
		var rname := String(first.get("name", "修士"))
		var realm_key := String(first.get("realm", "yinqi"))
		var realm_label := String(GameData.get_realm(realm_key).get("name", realm_key))
		var dao_heart := float(first.get("dao_heart", 80.0))
		var mastery := float(first.get("manual_mastery", 0.0))
		var cur_ord := String(first.get("cultivator_order", "idle"))
		var ord_label := String(GameState.CULTIVATOR_ORDER_LABELS.get(cur_ord, String(first.get("state_text", "待命"))))
		if cultivators.size() == 1:
			_lbl_selection_summary.text = "%s·%s | 道心%.0f 熟%.0f%% | %s" % [rname, realm_label, dao_heart, mastery, ord_label]
		else:
			_lbl_selection_summary.text = "修士%d名(%s·%s 道心%.0f 熟%.0f%%) %s" % [cultivators.size(), rname, realm_label, dao_heart, mastery, ord_label]
		_lbl_selection_summary.add_theme_color_override("font_color", XianxiaTheme.JADE if dao_heart >= 60.0 else XianxiaTheme.CINNABAR)
		_highlight_cultivator_order(cur_ord, bool(first.get("auto_assist_build", false)))
	else:
		var parts: Array[String] = []
		for i in range(mini(3, active_group.size())):
			var u: Dictionary = active_group[i]
			var carry: String = String(u.get("carry_text", ""))
			var state_txt: String = String(u.get("state_text", "待命"))
			var suffix := state_txt if carry.is_empty() else "%s·%s" % [state_txt, carry]
			parts.append("%s[%s]" % [String(u.get("name", "村民")), suffix])
		var extra := (" 等%d人" % active_group.size()) if active_group.size() > 3 else ""
		_lbl_selection_summary.text = "凡人%d名：%s%s" % [active_group.size(), "、".join(parts), extra]
		_lbl_selection_summary.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	_refresh_selected_cult_list(cultivators)

func _refresh_selected_cult_list(cultivators: Array[Dictionary]) -> void:
	if _cult_sel_vbox == null:
		return
	for c in _cult_sel_vbox.get_children():
		_cult_sel_vbox.remove_child(c)
		c.queue_free()
	for u in cultivators:
		var ruid := int(u.get("resident_uid", -1))
		var res := GameState.get_resident(ruid) if ruid >= 0 else {}
		var pwr := int(res.get("evaluation", {}).get("power", 35))
		var realm_name := String(GameData.get_realm(String(u.get("realm", "yinqi"))).get("name", "修士"))
		var sq_tag := ""
		for sq in GameState.military_squads:
			if (sq.get("member_uids", []) as Array).has(ruid):
				sq_tag = " [%d营]" % (int(sq.get("id", 0)) + 1)
				break
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 22)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 10)
		btn.text = "%s · %s · 战%d%s" % [String(u.get("name", "修士")), realm_name, pwr, sq_tag]
		XianxiaTheme.apply_compact_button_variant(btn, "jade")
		var uid_copy := int(u.get("uid", -1))
		btn.pressed.connect(func() -> void:
			if _world_map and _world_map.has_method("focus_unit_uid"):
				_world_map.call("focus_unit_uid", uid_copy)
		)
		btn.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT and (ev as InputEventMouseButton).pressed:
				AudioManager.play_sfx("ui_click")
				if _world_map and _world_map.has_method("deselect_unit"):
					_world_map.call("deselect_unit", uid_copy)
				get_viewport().set_input_as_handled()
		)
		_cult_sel_vbox.add_child(btn)


func _highlight_cultivator_order(cur_order: String, assist_on: bool = false) -> void:
	if _btn_cult_build:
		_btn_cult_build.text = "协助营建:开" if assist_on else "协助营建:关"
		XianxiaTheme.apply_compact_button_variant(_btn_cult_build, "jade" if assist_on else "slate")
	var map := [
		[_btn_cult_meditate, "meditate", "jade"],
		[_btn_cult_seclude, "seclude", "gold"],
		[_btn_cult_study, "study", "slate"],
		[_btn_cult_brew, "brew", "slate"],
		[_btn_cult_craft, "craft", "slate"],
		[_btn_cult_sword, "sword_patrol", "gold"],
		[_btn_cult_heal, "heal_patients", "jade"],
		[_btn_cult_stop, "idle", "cinnabar"],
	]
	for pair in map:
		var btn: Button = pair[0]
		var ord_key: String = pair[1]
		var def_var: String = pair[2]
		if btn:
			XianxiaTheme.apply_compact_button_variant(btn, "gold" if cur_order == ord_key else def_var)


func _tone_color(tone: String) -> Color:
	match tone:
		"gold": return XianxiaTheme.GOLD_BRIGHT
		"jade": return XianxiaTheme.JADE
		"warn": return XianxiaTheme.DEMON_ORANGE
		"danger": return XianxiaTheme.CINNABAR
		_: return XianxiaTheme.TEXT_PRIMARY


func _show_building_detail(b: Dictionary) -> void:
	_detail_dirty = false
	if b.is_empty():
		_inspected_uid = -1
		_detail_card.visible = false
		return

	if _skip_popup and _skip_popup.visible:
		_skip_popup.visible = false

	_inspected_uid = int(b.get("uid", -1))
	var cfg := GameData.get_building(b.get("id", ""))
	var lvl := int(b.get("level", 1))
	var is_uc := bool(b.get("under_construction", false))
	var is_upg := bool(b.get("upgrade_in_progress", false))
	var tgt_lvl := int(b.get("upgrade_target_level", lvl + 1))
	var state_tag := ("升星中→%d星" % tgt_lvl) if is_upg else ("施工中" if is_uc else ("%d星" % lvl))
	_lbl_detail_name.text = "%s [%s]" % [b.get("name", ""), state_tag]
	if _detail_preview:
		_detail_preview.texture = _building_preview_texture(cfg)
		_detail_preview.modulate = Color(1, 1, 1, 0.55) if is_uc else Color.WHITE

	var fs_pct := int(round(float(b.get("fengshui_bonus", 0.0)) * 100.0))
	_lbl_detail_meta.text = "层级：%s | 五行：%s | 聚灵：+%d%%" % [
		cfg.get("tier_label", ""), b.get("elem", "无"), fs_pct
	]

	if _build_progress_box:
		_build_progress_box.visible = is_uc or is_upg
		if is_uc or is_upg:
			var prog := float(b.get("build_progress", 0.0))
			var tot := maxf(1.0, float(b.get("build_total", cfg.get("build_work", 15.0))))
			if _lbl_build_progress:
				if is_upg:
					_lbl_build_progress.text = "升星施工中 → %d星　进度 %.0f / %.0f" % [tgt_lvl, prog, tot]
				else:
					_lbl_build_progress.text = "施工中　进度 %.0f / %.0f" % [prog, tot]
				_lbl_build_progress.tooltip_text = "点选凡人/修士右键施工；修士可极速营建。"
			if _build_progress_bar:
				_build_progress_bar.value = clampf(prog / tot * 100.0, 0.0, 100.0)

	var req_workers := bool(cfg.get("requires_workers", false))
	var cap := GameState.get_building_worker_capacity(b)
	var assigned: Array = b.get("assigned_worker_uids", [])
	if _workers_box:
		_workers_box.visible = GameState.is_building_operational(b) and req_workers and cap > 0
		if _workers_box.visible:
			var w_names: Array[String] = []
			for wuid in assigned:
				var wr := GameState.get_resident(int(wuid))
				if not wr.is_empty():
					w_names.append(String(wr.get("name", "")))
			var list_txt := ("（%s）" % "、".join(w_names)) if not w_names.is_empty() else "（空缺停产中）"
			if _lbl_workers_status:
				_lbl_workers_status.text = "驻守劳工：%d / %d 人 %s" % [assigned.size(), cap, list_txt]
			if _btn_assign_idle_worker:
				_btn_assign_idle_worker.disabled = assigned.size() >= cap
			if _btn_unassign_worker:
				_btn_unassign_worker.disabled = assigned.is_empty()

	var links: Array = b.get("active_links", [])
	var sp_tags: Array = GameState.fengshui_summary.get("spatial_tags", {}).get(b.uid, [])
	var link_names: Array[String] = []
	for l in links:
		link_names.append(String(l.get("label", "")))
	for st in sp_tags:
		link_names.append(String(st))
	if link_names.is_empty():
		_lbl_detail_links.text = "联动：暂无（近道路或相生建筑可提速）"
	else:
		_lbl_detail_links.text = "联动：" + "；".join(link_names)

	_lbl_detail_desc.text = String(cfg.get("description", ""))

	var can_show_upg := (not is_uc) and (not is_upg)
	if _lbl_upgrade_preview:
		if can_show_upg and lvl < 3:
			var prev: Dictionary = GameState.get_building_upgrade_preview(_inspected_uid)
			if bool(prev.get("ok", false)) and not bool(prev.get("maxed", false)):
				var parts: Array[String] = [
					"产出 %d→%d%%" % [int(round(float(prev.get("prod_mult_cur", 1.0)) * 100.0)), int(round(float(prev.get("prod_mult_next", 1.0)) * 100.0))]
				]
				if int(prev.get("worker_slots_next", 0)) > 0:
					parts.append("定员 %d→%d" % [int(prev.get("worker_slots_cur", 0)), int(prev.get("worker_slots_next", 0))])
				if not cfg.get("storage_cap", {}).is_empty():
					parts.append("库容 %.1f→%.1fx" % [float(prev.get("storage_mult_cur", 1.0)), float(prev.get("storage_mult_next", 1.0))])
				if float(prev.get("defense_next", 0.0)) > 0.0:
					parts.append("防卫 %.0f→%.0f" % [float(prev.get("defense_cur", 0.0)), float(prev.get("defense_next", 0.0))])
				var tier_style := "鎏金" if int(prev.get("next_level", lvl + 1)) == 2 else "青玉"
				parts.append("%d星%s·工期%.0f" % [int(prev.get("next_level", lvl + 1)), tier_style, float(prev.get("build_work", 16.0))])
				_lbl_upgrade_preview.text = "升星预览：" + " · ".join(parts)
				_lbl_upgrade_preview.visible = true
			else:
				_lbl_upgrade_preview.visible = false
		else:
			_lbl_upgrade_preview.visible = false

	_btn_upgrade_bldg.visible = can_show_upg
	if can_show_upg:
		if lvl >= 3:
			_btn_upgrade_bldg.text = "已达三星圆满"
			_btn_upgrade_bldg.disabled = true
		else:
			var ss_need := 35 * lvl if GameState.current_era >= 2 else 0
			_btn_upgrade_bldg.text = "升至 %d 星 (木%d 石%d%s)" % [
				lvl + 1, 30 * lvl, 30 * lvl, (" 灵石%d" % ss_need) if ss_need > 0 else ""
			]
			_btn_upgrade_bldg.disabled = false

	for c in _transmute_vbox.get_children():
		_transmute_vbox.remove_child(c)
		c.queue_free()

	_refresh_building_interactive_actions(b, cfg)

	if can_show_upg:
		var targets: Array = cfg.get("transmute_to", [])
		for tid in targets:
			var dst := GameData.get_building(tid)
			if dst.is_empty():
				continue
			var btn := Button.new()
			btn.name = "BtnTransmute_" + tid
			btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			btn.text = "点化改建 → %s\n灵石65 · 寒铁20 · 保留星级" % dst.get("name", tid)
			XianxiaTheme.apply_button_variant(btn, "gold")
			var target_key: String = tid
			var uid_copy := _inspected_uid
			btn.pressed.connect(func() -> void:
				GameState.transmute_building(uid_copy, target_key)
			)
			_transmute_vbox.add_child(btn)

	_detail_card.visible = true


func _on_assign_idle_worker_pressed() -> void:
	if _inspected_uid <= 0:
		return
	AudioManager.play_sfx("ui_click")
	var candidate_uid := -1
	for r in GameState.residents:
		if int(r.get("away_months", 0)) > 0:
			continue
		if String(r.get("health_state", "healthy")) in ["sick", "elderly_frail"]:
			continue
		if int(r.get("assigned_building_uid", -1)) >= 0:
			continue
		candidate_uid = int(r.get("uid", -1))
		if String(r.get("realm", "mortal")) == "mortal":
			break
	if candidate_uid < 0:
		GameState.log_message.emit("当前暂无空闲未驻守的门人可调派。", "warn")
		return
	GameState.assign_worker_to_building(candidate_uid, _inspected_uid)


func _on_unassign_worker_pressed() -> void:
	if _inspected_uid <= 0:
		return
	AudioManager.play_sfx("ui_click")
	var b := GameState.get_building_by_uid(_inspected_uid)
	var workers: Array = b.get("assigned_worker_uids", [])
	if workers.is_empty():
		return
	GameState.unassign_worker(int(workers[workers.size() - 1]))


func _on_demolish_building_pressed() -> void:
	if _inspected_uid <= 0:
		return
	AudioManager.play_sfx("ui_click")
	var ratio := 1.0
	if _opt_refund_ratio:
		match _opt_refund_ratio.selected:
			1: ratio = 0.75
			2: ratio = 0.50
			_: ratio = 1.0
	var uid_del := _inspected_uid
	_inspected_uid = -1
	_detail_card.visible = false
	GameState.demolish_building(uid_del, ratio)


func bind_world(world_map: Node, combat_ctrl: Node) -> void:
	_world_map = world_map
	if _minimap_canvas and _minimap_canvas.has_method("set_world_map"):
		_minimap_canvas.call("set_world_map", world_map)
	if _panel_build and _panel_build.has_method("set_world_map"):
		_panel_build.call("set_world_map", world_map)
	if _panel_alchemy and _panel_alchemy.has_method("set_world_map"):
		_panel_alchemy.call("set_world_map", world_map)
	if _panel_diplomacy and _panel_diplomacy.has_method("set_world_map"):
		_panel_diplomacy.call("set_world_map", world_map)
	if _panel_data and _panel_data.has_method("set_world_map"):
		_panel_data.call("set_world_map", world_map)
	if _panel_disciples and _panel_disciples.has_method("set_world_map"):
		_panel_disciples.call("set_world_map", world_map)
	if world_map:
		if world_map.has_signal("selection_changed"):
			var sel_cb := Callable(self, "_on_selection_changed")
			if not world_map.is_connected("selection_changed", sel_cb):
				world_map.connect("selection_changed", sel_cb)
		if world_map.has_signal("visitor_clicked"):
			var vis_cb := Callable(self, "_on_visitor_clicked")
			if not world_map.is_connected("visitor_clicked", vis_cb):
				world_map.connect("visitor_clicked", vis_cb)
		if world_map.has_signal("npc_settlement_clicked"):
			var npc_cb := Callable(self, "_on_npc_settlement_clicked")
			if not world_map.is_connected("npc_settlement_clicked", npc_cb):
				world_map.connect("npc_settlement_clicked", npc_cb)
		if world_map.has_signal("minimap_updated") and _minimap_canvas:
			var map_cb := Callable(_minimap_canvas, "request_refresh")
			if not world_map.is_connected("minimap_updated", map_cb):
				world_map.connect("minimap_updated", map_cb)
		if world_map.has_method("get_selected_units_info"):
			_on_selection_changed(world_map.call("get_selected_units_info"))
		_refresh_idle_worker_button()

	if combat_ctrl and combat_ctrl.has_signal("combat_state_updated"):
		combat_ctrl.connect("combat_state_updated", func(snap: Dictionary) -> void:
			set_live_battle_state(
				float(snap.get("prodigy_hp_pct", 100.0)),
				float(snap.get("squad_hp_pct", 100.0)),
				float(snap.get("enemy_hp_pct", 0.0)),
				String(snap.get("site_name", "秘境")),
				String(snap.get("status_text", ""))
			)
		)


func _on_visitor_clicked(_visitor: Dictionary) -> void:
	open_diplomacy_panel("visitors", -1)


func _on_npc_settlement_clicked(settlement: Variant) -> void:
	var uid := -1
	if settlement is Dictionary:
		uid = int(settlement.get("uid", -1))
	elif typeof(settlement) == TYPE_INT:
		uid = int(settlement)
	open_diplomacy_panel("neighbors", uid)


func set_live_battle_state(prodigy_hp_pct: float, squad_hp_pct: float, enemy_hp_pct: float, site_name: String, status_text: String) -> void:
	if _panel_combat and _panel_combat.has_method("set_live_battle_state"):
		_panel_combat.call("set_live_battle_state", prodigy_hp_pct, squad_hp_pct, enemy_hp_pct, site_name, status_text)


func _refresh_building_interactive_actions(b: Dictionary, cfg: Dictionary) -> void:
	if _bldg_actions_flow == null and _transmute_vbox:
		var box_parent := _transmute_vbox.get_parent()
		if box_parent:
			_bldg_actions_flow = HFlowContainer.new()
			_bldg_actions_flow.name = "BldgActionsFlow"
			_bldg_actions_flow.add_theme_constant_override("h_separation", 4)
			_bldg_actions_flow.add_theme_constant_override("v_separation", 4)
			box_parent.add_child(_bldg_actions_flow)
			box_parent.move_child(_bldg_actions_flow, _transmute_vbox.get_index())
	if _bldg_actions_flow == null:
		return
	for c in _bldg_actions_flow.get_children():
		_bldg_actions_flow.remove_child(c)
		c.queue_free()

	var actions: Array = cfg.get("interactive_actions", [])
	var is_op := GameState.is_building_operational(b)
	_refresh_building_climate_panel(b, cfg, is_op)
	_bldg_actions_flow.visible = is_op and not actions.is_empty()
	if not _bldg_actions_flow.visible:
		return

	const ACTION_LABELS := {
		"body_temper": "药浴淬体",
		"refine_blood": "妖血锻骨",
		"ancestral_worship": "祭祖祈福",
		"test_spirit_root": "宗族测灵",
		"genealogy": "续修族谱",
		"gather_rumors": "打探传闻",
		"recruit_visitor": "广发帖募",
		"open_market": "开市行商",
		"seasonal_trade": "四季大集",
		"dispatch_caravan": "派遣商队",
		"trade_route": "通商互利",
		"spar_duel": "弟子演武",
		"sect_tournament": "外门大比",
		"teach_manual": "开坛授法",
		"comprehend_dao": "参悟大道",
		"impart_mastery": "传功灌顶",
		"breakthrough_assist": "破境点拨",
		"tame_beast": "驯养灵兽",
		"collect_blood": "采集妖血",
		"comprehend_sword_intent": "参悟剑意",
		"refine_soul": "炼魂养魄",
		"pacify_dao_heart": "安抚道心",
	}
	var abs_day := GameState.year * 360 + GameState.month * 30 + GameState.day
	var cd_map: Dictionary = b.get("action_cooldowns", {})
	var buid := int(b.get("uid", -1))

	for aid_v in actions:
		var aid := String(aid_v)
		var cd_left := maxi(0, int(cd_map.get(aid, 0)) - abs_day)
		var btn := Button.new()
		btn.name = "BtnBldgAction_" + aid
		btn.custom_minimum_size = Vector2(92, 24)
		btn.add_theme_font_size_override("font_size", 11)
		var base_txt := String(ACTION_LABELS.get(aid, aid))
		btn.text = base_txt if cd_left <= 0 else ("%s(%d日)" % [base_txt, cd_left])
		btn.disabled = cd_left > 0
		XianxiaTheme.apply_compact_button_variant(btn, "gold" if cd_left <= 0 else "slate")
		var aid_copy := aid
		btn.pressed.connect(func() -> void:
			var res: Dictionary = GameState.trigger_building_action(buid, aid_copy)
			if not bool(res.get("ok", false)):
				GameState.log_message.emit(String(res.get("message", "指令执行受阻")), "warn")
			if _inspected_uid == buid:
				_show_building_detail(GameState.get_building_by_uid(buid))
		)
		_bldg_actions_flow.add_child(btn)

	if String(b.get("id", "")) in ["market", "sect_guild"] and GameState.has_method("get_trade_stall_orders"):
		var stall_hdr := Label.new()
		var road_pct := int(round(GameState.get_trade_road_score(b.get("grid_pos", GameState.valley_center)) * 100.0))
		stall_hdr.text = "【挂单售货】（商道通达 %d%% · 路过行商自动采购）" % road_pct
		stall_hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		stall_hdr.add_theme_font_size_override("font_size", 11)
		_bldg_actions_flow.add_child(stall_hdr)

		var orders: Dictionary = GameState.get_trade_stall_orders()
		var prices: Dictionary = GameState.get_market_prices()
		for rk in ["grain", "wood", "stone", "coal", "iron", "herb", "pill"]:
			var ord: Dictionary = orders.get(rk, {})
			var en := bool(ord.get("enabled", false))
			var resv := int(ord.get("reserve", 50))
			var pinfo: Dictionary = prices.get(rk, {})
			var row_s := HBoxContainer.new()
			row_s.add_theme_constant_override("separation", 4)
			var chk := CheckBox.new()
			chk.add_theme_font_size_override("font_size", 10)
			chk.button_pressed = en
			chk.text = "%s(留%d·%.1f%s)" % [GameData.get_res_cn(rk), resv, float(pinfo.get("sell", 1.0)), String(pinfo.get("trend_tag", ""))]
			var rk_c: String = String(rk)
			var resv_c := resv
			chk.toggled.connect(func(pressed: bool) -> void:
				GameState.set_trade_stall_order(rk_c, pressed, resv_c)
			)
			row_s.add_child(chk)
			var b_m := Button.new()
			b_m.custom_minimum_size = Vector2(28, 20)
			b_m.add_theme_font_size_override("font_size", 10)
			b_m.text = "-50"
			XianxiaTheme.apply_compact_button_variant(b_m, "slate")
			b_m.pressed.connect(func() -> void:
				GameState.set_trade_stall_order(rk_c, en, maxi(0, resv_c - 50))
				if _inspected_uid == buid:
					_show_building_detail(GameState.get_building_by_uid(buid))
			)
			row_s.add_child(b_m)
			var b_p := Button.new()
			b_p.custom_minimum_size = Vector2(28, 20)
			b_p.add_theme_font_size_override("font_size", 10)
			b_p.text = "+50"
			XianxiaTheme.apply_compact_button_variant(b_p, "slate")
			b_p.pressed.connect(func() -> void:
				GameState.set_trade_stall_order(rk_c, en, resv_c + 50)
				if _inspected_uid == buid:
					_show_building_detail(GameState.get_building_by_uid(buid))
			)
			row_s.add_child(b_p)
			_bldg_actions_flow.add_child(row_s)


func _ensure_expedition_report_modal() -> void:
	if _exp_report_modal != null:
		return
	var modals_root := get_node_or_null("Modals")
	if modals_root == null:
		modals_root = self
	var root_ctrl := Control.new()
	root_ctrl.name = "ModalExpeditionReport"
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.visible = false
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.05, 0.03, 0.72)
	root_ctrl.add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	XianxiaTheme.apply_panel_variant(panel, "lacquer")
	center.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	margin.add_child(vb)

	_exp_report_title = Label.new()
	_exp_report_title.name = "LblExpReportTitle"
	_exp_report_title.add_theme_font_size_override("font_size", 17)
	_exp_report_title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	vb.add_child(_exp_report_title)

	var body_card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(body_card, "card")
	vb.add_child(body_card)

	var body_m := MarginContainer.new()
	body_m.add_theme_constant_override("margin_left", 8)
	body_m.add_theme_constant_override("margin_top", 6)
	body_m.add_theme_constant_override("margin_right", 8)
	body_m.add_theme_constant_override("margin_bottom", 6)
	body_card.add_child(body_m)

	_exp_report_body = RichTextLabel.new()
	_exp_report_body.name = "LblExpReportBody"
	_exp_report_body.fit_content = true
	_exp_report_body.scroll_active = false
	_exp_report_body.custom_minimum_size = Vector2(510, 110)
	body_m.add_child(_exp_report_body)

	var btn_ok := Button.new()
	btn_ok.name = "BtnCloseExpReport"
	btn_ok.custom_minimum_size = Vector2(120, 32)
	btn_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn_ok.text = "知晓战报"
	XianxiaTheme.apply_button_variant(btn_ok, "gold")
	btn_ok.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		root_ctrl.visible = false
	)
	vb.add_child(btn_ok)

	modals_root.add_child(root_ctrl)
	_exp_report_modal = root_ctrl


func _show_expedition_report(report: Dictionary) -> void:
	_ensure_expedition_report_modal()
	if _exp_report_modal == null:
		return
	var victory := bool(report.get("victory", false))
	var sname := String(report.get("site_name", "秘境"))
	var sq_name := String(report.get("squad_name", "战营"))
	if _exp_report_title:
		_exp_report_title.text = ("【远征凯旋战报】%s · %s" if victory else "【远征失利战报】%s · %s") % [sname, sq_name]
		_exp_report_title.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if victory else XianxiaTheme.CINNABAR)

	var lines: Array[String] = [String(report.get("message", ""))]
	var injured: Array = report.get("injured", [])
	var casualties: Array = report.get("casualties", [])
	if casualties.is_empty() and injured.is_empty():
		lines.append("参战门人状态：全员无恙归建！")
	else:
		if not injured.is_empty():
			lines.append("轻重伤员：" + "、".join(injured))
		if not casualties.is_empty():
			lines.append("不幸陨落：" + "、".join(casualties))
		if victory:
			lines.append("其余随行弟子皆无恙归建。")

	var rewards: Dictionary = report.get("rewards", {})
	if victory and not rewards.is_empty():
		var r_parts: Array[String] = []
		for rk in rewards.keys():
			if rk in ["race", "draw_card", "victory", "manual_id"]:
				continue
			r_parts.append("%s +%s" % [GameData.get_res_cn(String(rk)), str(rewards[rk])])
		if rewards.has("manual_id"):
			var mid := String(rewards.get("manual_id", ""))
			r_parts.append("功法《%s》" % String(GameData.MANUALS.get(mid, {}).get("name", mid)))
		if not r_parts.is_empty():
			lines.append("战利缴获：" + " | ".join(r_parts))

	var elog: Array = report.get("events_log", [])
	if not elog.is_empty():
		lines.append("征途记事：")
		for el in elog:
			lines.append(" - " + String(el))

	if _exp_report_body:
		_exp_report_body.text = "\n".join(lines)
	_exp_report_modal.visible = true


func _refresh_building_climate_panel(b: Dictionary, cfg: Dictionary, is_op: bool) -> void:
	if _bldg_climate_box == null and _transmute_vbox:
		var pnode := _transmute_vbox.get_parent()
		if pnode:
			_bldg_climate_box = VBoxContainer.new()
			_bldg_climate_box.name = "BldgClimateBox"
			_bldg_climate_box.add_theme_constant_override("separation", 4)
			pnode.add_child(_bldg_climate_box)
			pnode.move_child(_bldg_climate_box, _transmute_vbox.get_index())
	if _bldg_climate_box == null:
		return
	for ch in _bldg_climate_box.get_children():
		_bldg_climate_box.remove_child(ch)
		ch.queue_free()

	var bid := String(b.get("id", ""))
	var buid := int(b.get("uid", -1))
	var is_crop: bool = is_op and GameData.CropData.is_crop_building(bid)
	var heat_r: int = int(cfg.get("heat_radius", 0))
	var is_heater: bool = is_op and heat_r > 0
	_bldg_climate_box.visible = is_crop or is_heater
	if not _bldg_climate_box.visible:
		return

	var gp: Vector2i = b.get("grid_pos", GameState.valley_center)
	var tile_t: float = GameState.get_tile_temperature(gp)
	var f_prot: bool = GameState.is_tile_frost_protected(gp)

	if is_crop:
		var cid := String(b.get("crop_id", ""))
		if cid.is_empty():
			cid = GameData.CropData.get_default_crop_for_building(bid)
		var ccfg: Dictionary = GameData.CropData.get_crop(cid)
		var mult_now: float = GameData.CropData.get_effective_yield_mult(cid, GameState.get_season(), f_prot, GameState.current_weather)
		var info_lbl := Label.new()
		info_lbl.add_theme_font_size_override("font_size", 11)
		info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var prot_txt := " · 聚温灵阵护田" if f_prot else ""
		info_lbl.text = "当前作物【%s】· 地温 %.0f°C%s · 本季产率 %.0f%%" % [String(ccfg.get("name", cid)), tile_t, prot_txt, mult_now * 100.0]
		info_lbl.add_theme_color_override("font_color", XianxiaTheme.CINNABAR if mult_now <= 0.0 else XianxiaTheme.JADE)
		_bldg_climate_box.add_child(info_lbl)

		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 4)
		flow.add_theme_constant_override("v_separation", 4)
		for cand in GameData.CropData.get_crops_for_building(bid, GameState.current_era):
			var c_id := String(cand.get("id", ""))
			var cbtn := Button.new()
			cbtn.custom_minimum_size = Vector2(78, 24)
			cbtn.add_theme_font_size_override("font_size", 11)
			cbtn.text = String(cand.get("name", c_id))
			cbtn.tooltip_text = String(cand.get("desc", ""))
			XianxiaTheme.apply_compact_button_variant(cbtn, "gold" if c_id == cid else "slate")
			cbtn.pressed.connect(func() -> void:
				GameState.set_building_crop(buid, c_id)
				_refresh_building_climate_panel(GameState.get_building_by_uid(buid), cfg, true)
			)
			flow.add_child(cbtn)
		_bldg_climate_box.add_child(flow)

	if is_heater:
		var lit := bool(b.get("heating_active", false))
		var forced := bool(b.get("force_heat", false))
		var h_lbl := Label.new()
		h_lbl.add_theme_font_size_override("font_size", 11)
		h_lbl.text = "供暖半径 %d 格 (+%.0f°C) · %s" % [heat_r, float(cfg.get("heat_power", 0.0)), "燃烧供暖中" if lit else "春夏休眠/待燃"]
		h_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if lit else XianxiaTheme.TEXT_MUTED)
		_bldg_climate_box.add_child(h_lbl)

		var fbtn := Button.new()
		fbtn.custom_minimum_size = Vector2(110, 24)
		fbtn.add_theme_font_size_override("font_size", 11)
		fbtn.text = "常燃: 开" if forced else "常燃: 关(入冬自动)"
		XianxiaTheme.apply_compact_button_variant(fbtn, "gold" if forced else "slate")
		fbtn.pressed.connect(func() -> void:
			GameState.toggle_building_force_heat(buid)
			_refresh_building_climate_panel(GameState.get_building_by_uid(buid), cfg, true)
		)
		_bldg_climate_box.add_child(fbtn)
