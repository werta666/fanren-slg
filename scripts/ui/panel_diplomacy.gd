extends PanelContainer

## 交涉互动总面板 (PanelDiplomacy) - 上宗交涉 / 邻邦外交 / 散修传闻 / 四季坊市

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")
const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const SectGenerator := preload("res://scripts/systems/sect_generator.gd")

const MARKET_ORDER := [
	"grain", "wood", "stone", "coal", "iron", "herb",
	"spirit_stone", "pill", "talisman_guard", "talisman_thunder",
]
const RES_NAMES := {
	"grain": "灵谷", "wood": "灵木", "stone": "青石", "coal": "焦煤",
	"iron": "寒铁", "herb": "灵草", "spirit_stone": "灵石",
	"spirit_jade": "灵玉", "silver": "银两",
	"pill": "回元丹", "talisman_guard": "护体符", "talisman_thunder": "引雷符",
	"talisman_swift": "神行甲马符", "talisman_spirit": "聚灵引气符",
	"talisman_breach": "破阵穿城符", "talisman_heal": "回春净秽符", "talisman_soul": "镇魂伏魔符",
}
const STANCE_LABELS := {
	"neutral": "中立观望",
	"friendly": "友好往来",
	"trade": "互市通商",
	"vassal": "纳贡附庸",
	"hostile": "交恶敌对",
	"annexed": "已并入本宗",
}

@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseDip
@onready var _lbl_summary: Label = $Margin/VBox/Header/LblDipSummary

@onready var _btn_tab_sects: Button = $Margin/VBox/SubTabs/BtnDipTabSects
@onready var _btn_tab_neighbors: Button = $Margin/VBox/SubTabs/BtnDipTabNeighbors
@onready var _btn_tab_visitors: Button = $Margin/VBox/SubTabs/BtnDipTabVisitors
@onready var _btn_tab_market: Button = $Margin/VBox/SubTabs/BtnDipTabMarket

@onready var _feedback_bar: PanelContainer = $Margin/VBox/FeedbackBar
@onready var _lbl_dip_feedback: Label = $Margin/VBox/FeedbackBar/Margin/LblDipFeedback

@onready var _body_scroll: ScrollContainer = $Margin/VBox/BodyScroll
@onready var _tab_sects: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabSects
@onready var _sects_grid: GridContainer = $Margin/VBox/BodyScroll/TabStack/TabSects/SectsGrid

@onready var _tab_neighbors: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabNeighbors
@onready var _lbl_neighbor_header: Label = $Margin/VBox/BodyScroll/TabStack/TabNeighbors/LblNeighborHeader
@onready var _neighbors_grid: GridContainer = $Margin/VBox/BodyScroll/TabStack/TabNeighbors/NeighborsGrid

@onready var _tab_visitors: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabVisitors
@onready var _btn_scout_cave: Button = $Margin/VBox/BodyScroll/TabStack/TabVisitors/VisitorTopRow/BtnScoutCave
@onready var _visitors_vbox: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabVisitors/VisitorsSplit/VisitorsVBox
@onready var _caves_vbox: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabVisitors/VisitorsSplit/CavesVBox

@onready var _tab_market: VBoxContainer = $Margin/VBox/BodyScroll/TabStack/TabMarket
@onready var _lbl_market_title: Label = $Margin/VBox/BodyScroll/TabStack/TabMarket/MarketHeader/LblMarketTitle
@onready var _lbl_market_silver: Label = $Margin/VBox/BodyScroll/TabStack/TabMarket/MarketHeader/LblMarketSilver
@onready var _market_grid: GridContainer = $Margin/VBox/BodyScroll/TabStack/TabMarket/MarketGrid

var _current_tab: String = "sects"
var _focus_neighbor_uid: int = -1
var _world_map: Node = null
var _vault_expanded: Dictionary = {}
var _universe_vault_expanded: Dictionary = {}
var _universe_roster_expanded: Dictionary = {}
var _universe_filter: String = "supreme"
var _universe_section: VBoxContainer = null
var _universe_grid: GridContainer = null
var _universe_filter_btns: Dictionary = {}
var _refresh_queued: bool = false
var _cave_live_timer: float = 0.0
var _cave_status_nodes: Dictionary = {}


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "scroll")
	if _feedback_bar:
		XianxiaTheme.apply_panel_variant(_feedback_bar, "card")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_compact_button_variant(_btn_scout_cave, "jade")
	XianxiaTheme.set_btn_icon(_btn_tab_sects, "ui_icon_sect_camp")
	XianxiaTheme.set_btn_icon(_btn_tab_neighbors, "ui_icon_diplomacy")
	XianxiaTheme.set_btn_icon(_btn_tab_visitors, "ui_icon_explore_cave")
	XianxiaTheme.set_btn_icon(_btn_tab_market, "ui_icon_trade")
	for tb in [_btn_tab_sects, _btn_tab_neighbors, _btn_tab_visitors, _btn_tab_market]:
		if tb:
			tb.expand_icon = true

	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_refresh_queued = false
			call_deferred("set_visible", false)
		)
	_btn_tab_sects.pressed.connect(func() -> void: _switch_tab("sects"))
	_btn_tab_neighbors.pressed.connect(func() -> void: _switch_tab("neighbors"))
	_btn_tab_visitors.pressed.connect(func() -> void: _switch_tab("visitors"))
	_btn_tab_market.pressed.connect(func() -> void: _switch_tab("market"))

	if _btn_scout_cave:
		_btn_scout_cave.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var res: Variant = null
			if GameState.has_method("inquire_world_rumors"):
				res = GameState.call("inquire_world_rumors")
			else:
				GameState.trigger_cave_spawn(false)
			_handle_action_result(res, "已放出弟子四方打探修真界传闻与秘境动向。", "暂未打探到新传闻。")
			_queue_refresh()
		)

	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		if visible:
			_queue_refresh()
	)
	GameState.affiliation_changed.connect(func(_s: Dictionary) -> void:
		if visible:
			_queue_refresh()
	)
	if GameState.has_signal("affiliations_changed"):
		GameState.connect("affiliations_changed", func(_s: Array) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("subordinate_sects_changed"):
		GameState.connect("subordinate_sects_changed", func(_s: Array) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("npc_settlements_changed"):
		GameState.connect("npc_settlements_changed", func(_n: Array) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("neighbor_discovered"):
		GameState.connect("neighbor_discovered", func(_s: Dictionary) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("neighbor_contact_established"):
		GameState.connect("neighbor_contact_established", func(_s: Dictionary) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("visitors_changed"):
		GameState.connect("visitors_changed", func(_v: Array) -> void:
			if visible:
				_queue_refresh()
		)
	GameState.caves_changed.connect(func(_c: Array) -> void:
		if visible:
			_queue_refresh()
	)
	if GameState.has_signal("cave_dispatch_requested"):
		GameState.cave_dispatch_requested.connect(func(_cuid: int, _euid: int) -> void:
			if visible:
				_queue_refresh()
		)
	if GameState.has_signal("inventory_changed"):
		GameState.connect("inventory_changed", func() -> void:
			if visible:
				_queue_refresh()
		)
	GameState.day_changed.connect(func(_y: int, _m: int, _d: int, _s: String) -> void:
		if visible:
			_refresh_header_only()
	)
	GameState.month_passed.connect(func(_y: int, _m: int) -> void:
		if visible:
			_queue_refresh()
	)
	refresh()


func _process(delta: float) -> void:
	if not visible:
		return
	if _current_tab == "neighbors":
		var has_envoy := false
		for s in GameState.npc_settlements:
			if bool(s.get("envoy_dispatched", false)):
				has_envoy = true
				break
		if has_envoy:
			_cave_live_timer += delta
			if _cave_live_timer >= 0.45:
				_cave_live_timer = 0.0
				_refresh_neighbors()
		return
	if _current_tab != "visitors" or GameState.active_cave_dispatches.is_empty():
		return
	_cave_live_timer += delta
	if _cave_live_timer < 0.35:
		return
	_cave_live_timer = 0.0
	for cuid in _cave_status_nodes.keys():
		var info: Dictionary = _cave_status_nodes[cuid]
		var disp: Dictionary = GameState.active_cave_dispatches.get(cuid, {})
		if disp.is_empty():
			continue
		var dist_m := int(disp.get("dist_m", 0))
		var exp_name := String(disp.get("explorer_name", "弟子"))
		var st_lbl: Label = info.get("label")
		var act_btn: Button = info.get("btn")
		if is_instance_valid(st_lbl):
			st_lbl.text = "状态：【%s】正在前往探秘 · 距目标 %d 米" % [exp_name, dist_m]
		if is_instance_valid(act_btn):
			act_btn.text = "前往中 %d米" % dist_m


func _refresh_header_only() -> void:
	var sects_n := GameState.affiliated_sects.size()
	var neigh_arr: Array = GameState.npc_settlements if GameState.get("npc_settlements") != null else []
	var neigh_n := neigh_arr.size()
	var known_n := 0
	for n_it in neigh_arr:
		if String(n_it.get("contact_stage", "undiscovered")) != "undiscovered":
			known_n += 1
	var vis_n := GameState.pending_visitors.size()
	var silver := float(GameState.resources.get("silver", 0.0))
	var route_short := String(GameState.VillageOriginSystem.VILLAGE_ROUTES.get(String(GameState.village_route), {}).get("short", "原始村落"))
	var pat_str := _format_patron_status()
	if _lbl_summary:
		_lbl_summary.text = "附属 %d/%d | 邻邦 %d/%d | 银 %.0f | %s · %s" % [
			sects_n, GameState.MAX_AFFILIATED_SECTS, known_n, neigh_n, silver, route_short, pat_str
		]
	if _lbl_market_silver:
		_lbl_market_silver.text = "可用银两：%.1f" % silver


func _format_patron_status() -> String:
	if GameState.sect_patronage is Dictionary and bool(GameState.sect_patronage.get("active", false)):
		var pn := String(GameState.sect_patronage.get("sect_name", ""))
		if not pn.is_empty():
			return pn + "庇护"
		return "上宗庇护"
	if not GameState.affiliated_sects.is_empty():
		return String(GameState.affiliated_sects[0].get("name", "上宗")) + "附属"
	return "独立自主"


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


func _set_feedback(msg: String, tone: String = "jade") -> void:
	if _lbl_dip_feedback == null or msg.is_empty():
		return
	_lbl_dip_feedback.text = msg
	var col := XianxiaTheme.JADE
	match tone:
		"gold": col = XianxiaTheme.GOLD_BRIGHT
		"warn": col = XianxiaTheme.DEMON_ORANGE
		"danger": col = XianxiaTheme.CINNABAR
		"muted": col = XianxiaTheme.TEXT_SECONDARY
	_lbl_dip_feedback.add_theme_color_override("font_color", col)


func _handle_action_result(res: Variant, fallback_ok: String = "", fallback_fail: String = "") -> void:
	if res is Dictionary:
		var ok := bool(res.get("ok", false))
		var msg := String(res.get("message", fallback_ok if ok else fallback_fail))
		_set_feedback(msg, "jade" if ok else "warn")
	elif res is bool:
		if bool(res):
			_set_feedback(fallback_ok, "jade")
		else:
			_set_feedback(fallback_fail, "warn")
	elif not fallback_ok.is_empty():
		_set_feedback(fallback_ok, "jade")


func set_world_map(world_map: Node) -> void:
	_world_map = world_map


func open_tab(tab_key: String, focus_uid: int = -1) -> void:
	_current_tab = tab_key
	_focus_neighbor_uid = focus_uid
	refresh()
	visible = true
	if _body_scroll:
		_body_scroll.scroll_vertical = 0


func _switch_tab(tab_key: String) -> void:
	AudioManager.play_sfx("ui_click")
	_current_tab = tab_key
	_update_tab_visibility()
	refresh()


func _update_tab_visibility() -> void:
	var hide_sects: bool = GameState.is_mortal_stage() and GameState.affiliated_sects.is_empty()
	if hide_sects and _current_tab == "sects":
		_current_tab = "neighbors"
	if _btn_tab_sects:
		_btn_tab_sects.visible = not hide_sects
	if _tab_sects: _tab_sects.visible = (_current_tab == "sects")
	if _tab_neighbors: _tab_neighbors.visible = (_current_tab == "neighbors")
	if _tab_visitors: _tab_visitors.visible = (_current_tab == "visitors")
	if _tab_market: _tab_market.visible = (_current_tab == "market")

	var tmap := {
		"sects": _btn_tab_sects,
		"neighbors": _btn_tab_neighbors,
		"visitors": _btn_tab_visitors,
		"market": _btn_tab_market,
	}
	for k in tmap.keys():
		var b: Button = tmap[k]
		if b:
			XianxiaTheme.apply_compact_button_variant(b, "gold" if k == _current_tab else "slate")


func refresh() -> void:
	_update_tab_visibility()
	var sects_n := GameState.affiliated_sects.size()
	var neigh_arr: Array = GameState.npc_settlements if GameState.get("npc_settlements") != null else []
	var neigh_n := neigh_arr.size()
	var known_n := 0
	for n_it in neigh_arr:
		if String(n_it.get("contact_stage", "undiscovered")) != "undiscovered":
			known_n += 1
	var vis_n := GameState.pending_visitors.size()
	if _lbl_summary:
		var route_s := String(GameState.VillageOriginSystem.VILLAGE_ROUTES.get(String(GameState.village_route), {}).get("short", "原始村落"))
		var pat_s := _format_patron_status()
		_lbl_summary.text = "附属 %d/%d | 邻邦 %d/%d | 待接 %d | %s·%s" % [
			sects_n, GameState.MAX_AFFILIATED_SECTS, known_n, neigh_n, vis_n, route_s, pat_s
		]
	if _btn_tab_sects:
		_btn_tab_sects.text = "上宗交涉 (%d/%d)" % [sects_n, GameState.MAX_AFFILIATED_SECTS]
	if _btn_tab_neighbors:
		_btn_tab_neighbors.text = "邻邦外交 (%d/%d)" % [known_n, neigh_n]
	if _btn_tab_visitors:
		_btn_tab_visitors.text = ("来客传闻 (%d)" if GameState.is_mortal_stage() else "散修传闻 (%d)") % vis_n

	_refresh_sects()
	_refresh_neighbors()
	_refresh_visitors_and_caves()
	_refresh_market()


func _refresh_sects() -> void:
	if _sects_grid == null:
		return
	for c in _sects_grid.get_children():
		_sects_grid.remove_child(c)
		c.queue_free()

	var sects: Array[Dictionary] = GameState.affiliated_sects
	if sects.is_empty():
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		XianxiaTheme.apply_panel_variant(card, "card")
		var lbl := Label.new()
		lbl.text = "当前独立自主（0/%d）：月度巡游中隐世上宗将遣使拜山，可选择纳贡附属换取上宗驻寨、宝库典籍、护法传道留任与举荐进修。" % GameState.MAX_AFFILIATED_SECTS
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		lbl.add_theme_font_size_override("font_size", 12)
		card.add_child(lbl)
		_sects_grid.add_child(card)
		_refresh_sect_universe()
		return

	for sect in sects:
		var sid := String(sect.get("id", ""))
		var sname := String(sect.get("name", "上宗"))
		var opts: Dictionary = GameState.get_leave_sect_options(sid)
		var years_aff := int(opts.get("years_affiliated", 0))
		var favor := int(sect.get("favor", 30))
		var contrib := int(sect.get("contribution", 0))
		var guard_bond := int(sect.get("guard_bond", 0))
		var guard_retained := bool(sect.get("guard_retained", false))
		var camp_grid: Vector2i = sect.get("camp_grid", Vector2i(-1, -1))
		var trib_s := int(sect.get("tribute_silver", 0))
		var trib_sp := int(sect.get("tribute_spirit", 0))
		var cur_s := float(GameState.resources.get("silver", 0.0))
		var cur_sp := float(GameState.resources.get("spirit_stone", 0.0))
		var trib_ok := cur_s >= float(trib_s) and cur_sp >= float(trib_sp)

		var errand_req: Dictionary = sect.get("errand_req", {"grain": 10})
		var errand_ok := GameState.can_afford(errand_req)
		var errand_str := _format_dict_cost(errand_req)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(490, 0)
		XianxiaTheme.apply_panel_variant(card, "card")
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 5)

		var head := HBoxContainer.new()
		var title_lbl := Label.new()
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_lbl.text = "【%s】%s · 附属 %d 年" % [sname, String(sect.get("grade_label", "")), years_aff]
		title_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		title_lbl.add_theme_font_size_override("font_size", 14)
		head.add_child(title_lbl)

		var stat_lbl := Label.new()
		stat_lbl.text = "贡献:%d · 好感:%d/100" % [contrib, favor]
		stat_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if favor >= 55 else XianxiaTheme.AZURE)
		stat_lbl.add_theme_font_size_override("font_size", 12)
		head.add_child(stat_lbl)
		vb.add_child(head)

		var u_aff := GameState.find_universe_sect(sid)
		var aff_summary := String(u_aff.get("roster_summary", ""))
		if not aff_summary.is_empty():
			var aff_rlbl := Label.new()
			aff_rlbl.text = "门中名宿：%s" % aff_summary
			aff_rlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			aff_rlbl.add_theme_color_override("font_color", XianxiaTheme.GOLD)
			aff_rlbl.add_theme_font_size_override("font_size", 11)
			vb.add_child(aff_rlbl)

		var trib_lbl := Label.new()
		var status_extra := String(sect.get("tribute_status_text", ""))
		trib_lbl.text = "年贡需求：银两 %d（余%.0f）· 灵石 %d（余%.0f）[%s] | 年赐灵石 %d%s" % [
			trib_s, cur_s, trib_sp, cur_sp,
			"余量充足" if trib_ok else "余量待补",
			int(sect.get("yearly_gift", {}).get("spirit_stone", 0)),
			(" · " + status_extra) if not status_extra.is_empty() else ""
		]
		trib_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		trib_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE if trib_ok else XianxiaTheme.CINNABAR)
		trib_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(trib_lbl)

		var err_lbl := Label.new()
		err_lbl.text = "当前差事需求：%s -> 奖励 +40贡献 / +8好感 / +12灵石 [%s]" % [errand_str, "可立即交办" if errand_ok else "物资不足"]
		err_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		err_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY if errand_ok else XianxiaTheme.DEMON_ORANGE)
		err_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(err_lbl)

		# Guard bond & retention
		var guard_row := HBoxContainer.new()
		guard_row.add_theme_constant_override("separation", 6)
		var guard_lbl := Label.new()
		guard_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if guard_retained:
			guard_lbl.text = "护法长老：【已礼聘留任为本宗永久高阶修士】"
			guard_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		elif years_aff < 2:
			guard_lbl.text = "驻寨护法：已驻守%d年 · 羁绊%d（驻守满2年后开放互动）" % [years_aff, guard_bond]
			guard_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
		else:
			guard_lbl.text = "驻寨护法：已驻守%d年 · 羁绊%d/100（留任需>=3年·羁绊60·好感80）" % [years_aff, guard_bond]
			guard_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
		guard_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		guard_lbl.add_theme_font_size_override("font_size", 11)
		guard_row.add_child(guard_lbl)

		if not guard_retained:
			var can_teach := years_aff >= 2 and favor >= 55
			var btn_teach := Button.new()
			btn_teach.name = "BtnGuardTeach_" + sid
			btn_teach.custom_minimum_size = Vector2(78, 24)
			btn_teach.add_theme_font_size_override("font_size", 11)
			btn_teach.text = "护法指点"
			btn_teach.disabled = not can_teach
			btn_teach.tooltip_text = "满2年且好感>=55：门人熟练度+14%、修为+120、羁绊+25并概率私授功法"
			XianxiaTheme.apply_compact_button_variant(btn_teach, "jade" if can_teach else "slate")
			var sid_t := sid
			btn_teach.pressed.connect(func() -> void:
				var res := GameState.interact_suzerain_guard(sid_t, "teach")
				_handle_action_result(res, "护法长老指点门人修行，羁绊提升！", "护法指点条件不足。")
				_queue_refresh()
			)
			guard_row.add_child(btn_teach)

			var can_retain := years_aff >= 3 and guard_bond >= 60 and favor >= 80
			var btn_ret := Button.new()
			btn_ret.name = "BtnGuardRetain_" + sid
			btn_ret.custom_minimum_size = Vector2(78, 24)
			btn_ret.add_theme_font_size_override("font_size", 11)
			btn_ret.text = "礼聘留任"
			btn_ret.disabled = not can_retain
			btn_ret.tooltip_text = "满3年、羁绊>=60且好感>=80：驻寨筑基/金丹护法长老永久加入本宗！"
			XianxiaTheme.apply_compact_button_variant(btn_ret, "gold" if can_retain else "slate")
			var sid_ret := sid
			btn_ret.pressed.connect(func() -> void:
				var res := GameState.interact_suzerain_guard(sid_ret, "retain")
				_handle_action_result(res, "护法长老礼聘留任成功！", "暂未满足留任条件。")
				_queue_refresh()
			)
			guard_row.add_child(btn_ret)
		vb.add_child(guard_row)

		# Action row
		var act_row := HBoxContainer.new()
		act_row.add_theme_constant_override("separation", 5)

		var btn_loc := Button.new()
		btn_loc.name = "BtnLocateCamp_" + sid
		btn_loc.custom_minimum_size = Vector2(88, 24)
		btn_loc.add_theme_font_size_override("font_size", 11)
		btn_loc.text = "定位驻寨" if camp_grid.x >= 0 else "未设驻寨"
		btn_loc.disabled = camp_grid.x < 0
		XianxiaTheme.set_btn_icon(btn_loc, "ui_icon_sect_camp")
		btn_loc.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_loc, "jade" if camp_grid.x >= 0 else "slate")
		var cg := camp_grid
		btn_loc.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if cg.x >= 0 and _world_map and _world_map.has_method("focus_grid"):
				_world_map.call("focus_grid", cg)
				visible = false
		)
		act_row.add_child(btn_loc)

		var btn_cons := Button.new()
		btn_cons.name = "BtnConsultElder_" + sid
		btn_cons.custom_minimum_size = Vector2(88, 24)
		btn_cons.add_theme_font_size_override("font_size", 11)
		var can_cons := favor >= 20 or cur_sp >= 20.0
		btn_cons.text = "请教长老"
		btn_cons.disabled = not can_cons
		XianxiaTheme.apply_compact_button_variant(btn_cons, "gold" if can_cons else "slate")
		var sid_c := sid
		btn_cons.pressed.connect(func() -> void:
			var res := GameState.consult_sect_elder(sid_c)
			_handle_action_result(res, "已向长老请教修行要点。", "请教条件不足。")
			_queue_refresh()
		)
		act_row.add_child(btn_cons)

		var btn_err := Button.new()
		btn_err.name = "BtnSectErrand_" + sid
		btn_err.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_err.custom_minimum_size = Vector2(0, 24)
		btn_err.add_theme_font_size_override("font_size", 11)
		btn_err.text = "交纳差事 (%s)" % errand_str
		btn_err.disabled = not errand_ok
		XianxiaTheme.apply_compact_button_variant(btn_err, "jade" if errand_ok else "slate")
		var sid_e := sid
		btn_err.pressed.connect(func() -> void:
			var res := GameState.do_sect_errand(sid_e)
			_handle_action_result(res, "差事已交付，好感与贡献提升！", "差事物资不足。")
			_queue_refresh()
		)
		act_row.add_child(btn_err)
		vb.add_child(act_row)

		# Promote row
		var prom_row := HBoxContainer.new()
		prom_row.add_theme_constant_override("separation", 5)
		var opt_prom := OptionButton.new()
		opt_prom.name = "OptPromote_" + sid
		opt_prom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opt_prom.custom_minimum_size = Vector2(0, 24)
		opt_prom.add_theme_font_size_override("font_size", 11)
		var prom_uids: Array[int] = []
		for res in GameState.residents:
			if int(res.get("age", 18)) >= 14 and int(res.get("away_months", 0)) <= 0:
				prom_uids.append(int(res.uid))
				var r_lbl := String(GameData.SPIRIT_ROOTS.get(String(res.get("root_id", "mortal_none")), {}).get("label", "无根")).left(3)
				opt_prom.add_item("%s (%s)" % [String(res.name), r_lbl])
		prom_row.add_child(opt_prom)

		var btn_prom := Button.new()
		btn_prom.name = "BtnPromoteNpc_" + sid
		btn_prom.custom_minimum_size = Vector2(126, 24)
		btn_prom.add_theme_font_size_override("font_size", 11)
		btn_prom.text = "提携赴宗(+25)"
		btn_prom.disabled = prom_uids.is_empty()
		XianxiaTheme.set_btn_icon(btn_prom, "ui_icon_promote")
		btn_prom.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_prom, "gold" if not prom_uids.is_empty() else "slate")
		var sid_p := sid
		btn_prom.pressed.connect(func() -> void:
			if prom_uids.is_empty():
				return
			var sel_i := clampi(opt_prom.selected, 0, prom_uids.size() - 1)
			var res := GameState.promote_resident_to_sect(prom_uids[sel_i], sid_p)
			_handle_action_result(res, "已举荐弟子赴宗门深造。", "举荐未成功。")
			_queue_refresh()
		)
		prom_row.add_child(btn_prom)
		vb.add_child(prom_row)

		# Vault items
		if not _vault_expanded.has(sid):
			_vault_expanded[sid] = true
		var v_open := bool(_vault_expanded[sid])
		var btn_v_tog := Button.new()
		btn_v_tog.name = "BtnToggleVault_" + sid
		btn_v_tog.custom_minimum_size = Vector2(0, 24)
		btn_v_tog.add_theme_font_size_override("font_size", 11)
		btn_v_tog.text = ("收起上宗宝库" if v_open else "展开上宗宝库") + "（当前贡献 %d）" % contrib
		XianxiaTheme.set_btn_icon(btn_v_tog, "ui_icon_vault")
		btn_v_tog.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_v_tog, "gold" if v_open else "slate")
		var sid_vt := sid
		btn_v_tog.pressed.connect(func() -> void:
			_vault_expanded[sid_vt] = not bool(_vault_expanded.get(sid_vt, true))
			_refresh_sects()
		)
		vb.add_child(btn_v_tog)

		if v_open:
			for vit in GameState.get_sect_vault_items(sid):
				var vid := String(vit.get("id", ""))
				var vkind := String(vit.get("kind", "resource"))
				var t_id := String(vit.get("item_id", ""))
				var vcost := int(vit.get("cost_contrib", 30))
				var already := (vkind == "manual" and GameState.owned_manuals.has(t_id)) or (vkind == "recipe" and GameState.owned_pill_recipes.has(t_id)) or (vkind == "blueprint" and GameState.owned_artifact_blueprints.has(t_id))
				var vrow := HBoxContainer.new()
				vrow.add_theme_constant_override("separation", 4)
				var vlbl := Label.new()
				vlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				vlbl.text = "%s (%d贡献)" % [String(vit.get("name", vid)), vcost]
				vlbl.add_theme_font_size_override("font_size", 11)
				vlbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED if already else XianxiaTheme.TEXT_PRIMARY)
				vrow.add_child(vlbl)

				var vbtn := Button.new()
				vbtn.name = "BtnRedeemVault_%s_%s" % [sid, vid]
				vbtn.custom_minimum_size = Vector2(74, 22)
				vbtn.add_theme_font_size_override("font_size", 10)
				var is_locked := bool(vit.get("locked", false))
				if already:
					vbtn.text = "已收录"
					vbtn.disabled = true
					XianxiaTheme.apply_compact_button_variant(vbtn, "slate")
				elif is_locked:
					vbtn.text = "需%s" % String(vit.get("unlock_rank_label", "高阶"))
					vbtn.disabled = true
					vbtn.tooltip_text = "需贡献 %d 解锁" % int(vit.get("required_contrib", 0))
					XianxiaTheme.apply_compact_button_variant(vbtn, "slate")
				elif contrib < vcost:
					vbtn.text = "差%d" % (vcost - contrib)
					vbtn.disabled = true
					XianxiaTheme.apply_compact_button_variant(vbtn, "slate")
				else:
					vbtn.text = "兑换"
					XianxiaTheme.apply_compact_button_variant(vbtn, "jade")
					var sid_rd := sid
					var vid_rd := vid
					vbtn.pressed.connect(func() -> void:
						var res := GameState.redeem_sect_vault_item(sid_rd, vid_rd)
						_handle_action_result(res, "宝库珍品已兑换入库。", "贡献不足或无法兑换。")
						_queue_refresh()
					)
				vrow.add_child(vbtn)
				vb.add_child(vrow)

		# 3 exit buttons
		var exit_row := HBoxContainer.new()
		exit_row.add_theme_constant_override("separation", 5)
		var can_red := bool(opts.get("can_redeem", false))
		var btn_red := Button.new()
		btn_red.name = "BtnLeaveRedeem_" + sid
		btn_red.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_red.custom_minimum_size = Vector2(0, 24)
		btn_red.add_theme_font_size_override("font_size", 11)
		btn_red.text = "和平赎身"
		btn_red.disabled = not can_red
		btn_red.tooltip_text = "备厚礼和平解约" if can_red else String(opts.get("redeem_reason", ""))
		XianxiaTheme.apply_compact_button_variant(btn_red, "jade" if can_red else "slate")
		var sid_r := sid
		btn_red.pressed.connect(func() -> void:
			var res := GameState.leave_affiliated_sect(sid_r, "redeem")
			_handle_action_result(res, "已和平赎身。", "和平赎身条件不足。")
			_queue_refresh()
		)
		exit_row.add_child(btn_red)

		var can_ind := bool(opts.get("can_independent", false))
		var btn_ind := Button.new()
		btn_ind.name = "BtnLeaveIndep_" + sid
		btn_ind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_ind.custom_minimum_size = Vector2(0, 24)
		btn_ind.add_theme_font_size_override("font_size", 11)
		btn_ind.text = "强者自立"
		btn_ind.disabled = not can_ind
		btn_ind.tooltip_text = "压服护法免费自立且士气+10" if can_ind else String(opts.get("independent_reason", ""))
		XianxiaTheme.apply_compact_button_variant(btn_ind, "gold" if can_ind else "slate")
		var sid_i := sid
		btn_ind.pressed.connect(func() -> void:
			var res := GameState.leave_affiliated_sect(sid_i, "independent")
			_handle_action_result(res, "本宗强者自立！", "自立条件未满。")
			_queue_refresh()
		)
		exit_row.add_child(btn_ind)

		var btn_bet := Button.new()
		btn_bet.name = "BtnLeaveBetray_" + sid
		btn_bet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_bet.custom_minimum_size = Vector2(0, 24)
		btn_bet.add_theme_font_size_override("font_size", 11)
		btn_bet.text = "叛宗决裂"
		btn_bet.tooltip_text = "全宗士气-15，3~6月后将遭上宗讨伐！"
		XianxiaTheme.apply_compact_button_variant(btn_bet, "cinnabar")
		var sid_b := sid
		btn_bet.pressed.connect(func() -> void:
			var res := GameState.leave_affiliated_sect(sid_b, "betray")
			_handle_action_result(res, "已与上宗决裂，警惕讨伐！", "决裂失败。")
			_queue_refresh()
		)
		exit_row.add_child(btn_bet)
		vb.add_child(exit_row)

		card.add_child(vb)
		_sects_grid.add_child(card)
	_refresh_sect_universe()


func _ensure_universe_section() -> void:
	if _tab_sects == null or _universe_section != null:
		return
	_universe_section = VBoxContainer.new()
	_universe_section.name = "SectUniverseSection"
	_universe_section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_universe_section.add_theme_constant_override("separation", 6)

	var header := Label.new()
	header.text = "诸天万宗图鉴（九宗百派 · 宗主长老天骄名录 · 六阶藏经阁 · 收服下宗）"
	header.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	header.add_theme_font_size_override("font_size", 14)
	_universe_section.add_child(header)

	var filter_row := HFlowContainer.new()
	filter_row.add_theme_constant_override("h_separation", 6)
	filter_row.add_theme_constant_override("v_separation", 4)
	var filters := [
		["supreme", "绝世九宗"],
		["upstream", "上游"],
		["midstream", "中游"],
		["downstream", "下游"],
		["minor", "可拉拢小宗"],
		["subordinate", "已收服下宗"],
	]
	for fpair in filters:
		var fkey: String = fpair[0]
		var flabel: String = fpair[1]
		var fbtn := Button.new()
		fbtn.name = "BtnUniverseFilter_" + fkey
		fbtn.text = flabel
		fbtn.custom_minimum_size = Vector2(96, 26)
		fbtn.add_theme_font_size_override("font_size", 11)
		fbtn.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_universe_filter = fkey
			_refresh_sect_universe()
		)
		filter_row.add_child(fbtn)
		_universe_filter_btns[fkey] = fbtn
	_universe_section.add_child(filter_row)

	_universe_grid = GridContainer.new()
	_universe_grid.name = "SectUniverseGrid"
	_universe_grid.columns = 2
	_universe_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_universe_grid.add_theme_constant_override("h_separation", 8)
	_universe_grid.add_theme_constant_override("v_separation", 8)
	_universe_section.add_child(_universe_grid)
	_tab_sects.add_child(_universe_section)


func _refresh_sect_universe() -> void:
	_ensure_universe_section()
	if _universe_grid == null:
		return
	for fkey in _universe_filter_btns.keys():
		var b: Button = _universe_filter_btns[fkey]
		if b:
			XianxiaTheme.apply_compact_button_variant(b, "gold" if String(fkey) == _universe_filter else "slate")

	for c in _universe_grid.get_children():
		_universe_grid.remove_child(c)
		c.queue_free()

	var all_sects: Array[Dictionary] = GameState.get_sects_universe()
	var filtered: Array[Dictionary] = []
	if _universe_filter == "subordinate":
		for sub in GameState.subordinate_sects:
			filtered.append(sub)
	else:
		for s in all_sects:
			if String(s.get("tier", "")) == _universe_filter:
				filtered.append(s)

	if filtered.is_empty():
		var empty_card := PanelContainer.new()
		empty_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		XianxiaTheme.apply_panel_variant(empty_card, "card")
		var elbl := Label.new()
		elbl.text = "当前分类暂无宗门（可先在「可拉拢小宗」中收编末流小派）。" if _universe_filter == "subordinate" else "当前分类暂无宗门记录。"
		elbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		elbl.add_theme_font_size_override("font_size", 12)
		empty_card.add_child(elbl)
		_universe_grid.add_child(empty_card)
		return

	var all_manuals := GameState.get_all_manuals()
	for s in filtered:
		var sid := String(s.get("id", ""))
		var sname := String(s.get("name", "宗门"))
		var tier := String(s.get("tier", "downstream"))
		var grade_label := String(s.get("grade_label", "%d品宗门" % int(s.get("grade", 9))))
		var contrib := GameState.get_sect_contrib(sid)
		var rank_key := GameState.get_sect_rank(sid)
		var rank_label := String(SectUniverseData.RANK_LABELS.get(rank_key, "记名弟子"))
		var is_sub := GameState.is_subordinate_sect(sid)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(460, 0)
		XianxiaTheme.apply_panel_variant(card, "card")
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 4)

		var head := HBoxContainer.new()
		var t_lbl := Label.new()
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		const SCHOOL_CN := {
			"sword": "剑道", "body": "炼体", "fire": "火道", "ice": "冰道",
			"thunder": "雷法", "wood": "木灵", "shadow": "影道", "holy": "圣光",
			"alchemy": "丹鼎", "array": "阵道", "witch": "巫道", "pangu": "盘古", "arcane": "玄法",
		}
		var raw_school := String(s.get("school", ""))
		var school_cn := String(SCHOOL_CN.get(raw_school, raw_school))
		t_lbl.text = "【%s】%s · %s" % [sname, grade_label, school_cn]
		t_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if tier == "supreme" else XianxiaTheme.TEXT_PRIMARY)
		t_lbl.add_theme_font_size_override("font_size", 13)
		head.add_child(t_lbl)

		var r_lbl := Label.new()
		r_lbl.text = "%s · 贡献:%d" % [rank_label, contrib]
		r_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
		r_lbl.add_theme_font_size_override("font_size", 11)
		head.add_child(r_lbl)
		vb.add_child(head)

		var desc_lbl := Label.new()
		var roster_summary := String(s.get("roster_summary", ""))
		if not roster_summary.is_empty():
			var rsum_lbl := Label.new()
			rsum_lbl.text = roster_summary
			rsum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rsum_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD if tier in ["supreme", "upstream"] else XianxiaTheme.AZURE)
			rsum_lbl.add_theme_font_size_override("font_size", 11)
			vb.add_child(rsum_lbl)

		var extra_cost := ""
		if tier == "minor" and not is_sub:
			var rcost_d: Dictionary = SectGenerator.get_recruit_cost(s)
			var up_d: Dictionary = SectGenerator.get_subordinate_monthly_upkeep(s)
			extra_cost = "\n拉拢代价：灵石 %d / 银两 %d / 灵谷 %d · 月供：灵石 %d / 银两 %d" % [
				int(rcost_d.get("spirit_stone", 0)), int(rcost_d.get("silver", 0)), int(rcost_d.get("grain", 0)),
				int(up_d.get("spirit_stone", 0)), int(up_d.get("silver", 0))
			]
		elif is_sub:
			var loy_v := 70
			var up_s: Dictionary = SectGenerator.get_subordinate_monthly_upkeep(s)
			for sub_it in GameState.subordinate_sects:
				if String(sub_it.get("id", "")) == sid:
					loy_v = int(sub_it.get("loyalty", 70))
					up_s = sub_it.get("monthly_upkeep", up_s)
					break
			extra_cost = "\n附属忠诚：%d%% · 每月供养：灵石 %d / 银两 %d" % [loy_v, int(up_s.get("spirit_stone", 0)), int(up_s.get("silver", 0))]
		desc_lbl.text = String(s.get("desc", "")) + extra_cost
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		desc_lbl.add_theme_font_size_override("font_size", 11)
		vb.add_child(desc_lbl)

		var act_row := HFlowContainer.new()
		act_row.add_theme_constant_override("h_separation", 6)
		act_row.add_theme_constant_override("v_separation", 4)

		var roster_list: Array = s.get("roster", [])
		var r_open := bool(_universe_roster_expanded.get(sid, false))
		var btn_roster := Button.new()
		btn_roster.name = "BtnUniverseRoster_" + sid
		btn_roster.custom_minimum_size = Vector2(112, 24)
		btn_roster.add_theme_font_size_override("font_size", 11)
		btn_roster.text = ("收起名录" if r_open else "宗门人物(%d)" % roster_list.size())
		XianxiaTheme.apply_compact_button_variant(btn_roster, "gold" if r_open else "jade")
		var sid_ros := sid
		btn_roster.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_universe_roster_expanded[sid_ros] = not bool(_universe_roster_expanded.get(sid_ros, false))
			_refresh_sect_universe()
		)
		act_row.add_child(btn_roster)

		var v_open := bool(_universe_vault_expanded.get(sid, false))
		var btn_vault := Button.new()
		btn_vault.name = "BtnUniverseVault_" + sid
		btn_vault.custom_minimum_size = Vector2(118, 24)
		btn_vault.add_theme_font_size_override("font_size", 11)
		btn_vault.text = "收起藏经阁" if v_open else "藏经阁(6阶)"
		XianxiaTheme.apply_compact_button_variant(btn_vault, "gold" if v_open else "slate")
		var sid_v := sid
		btn_vault.pressed.connect(func() -> void:
			_universe_vault_expanded[sid_v] = not bool(_universe_vault_expanded.get(sid_v, false))
			_refresh_sect_universe()
		)
		act_row.add_child(btn_vault)

		if tier == "minor" and not is_sub:
			var rec_chk := SectGenerator.can_recruit_minor_sect(s, GameState.get_player_sect_grade(), GameState.subordinate_sects)
			var rcost := SectGenerator.get_recruit_cost(s)
			var afford_rec := GameState.can_afford(rcost)
			var can_rec := bool(rec_chk.get("ok", false)) and afford_rec
			var btn_rec := Button.new()
			btn_rec.name = "BtnRecruitMinor_" + sid
			btn_rec.custom_minimum_size = Vector2(106, 24)
			btn_rec.add_theme_font_size_override("font_size", 11)
			btn_rec.text = "拉拢为下宗"
			btn_rec.disabled = not can_rec
			if can_rec:
				btn_rec.tooltip_text = "耗资灵石%d/银%d/谷%d 收编为下宗，此后每月供养灵石%d/银%d" % [
					int(rcost.get("spirit_stone", 0)), int(rcost.get("silver", 0)), int(rcost.get("grain", 0)),
					int(SectGenerator.get_subordinate_monthly_upkeep(s).get("spirit_stone", 0)),
					int(SectGenerator.get_subordinate_monthly_upkeep(s).get("silver", 0))
				]
			elif not bool(rec_chk.get("ok", false)):
				btn_rec.tooltip_text = String(rec_chk.get("reason", ""))
			else:
				btn_rec.tooltip_text = "资源不足：需灵石 %d / 银两 %d / 灵谷 %d" % [int(rcost.get("spirit_stone", 0)), int(rcost.get("silver", 0)), int(rcost.get("grain", 0))]
			XianxiaTheme.apply_compact_button_variant(btn_rec, "jade" if can_rec else "slate")
			var sid_r := sid
			btn_rec.pressed.connect(func() -> void:
				var res := GameState.recruit_minor_sect(sid_r)
				_handle_action_result(res, "已收服下宗！", "收编失败。")
				_queue_refresh()
			)
			act_row.add_child(btn_rec)

		if is_sub:
			var sub_data := s
			for sub_item in GameState.subordinate_sects:
				if String(sub_item.get("id", "")) == sid:
					sub_data = sub_item
					break
			var cd := int(sub_data.get("errand_cooldown", 0))
			var trib_done := int(sub_data.get("tribute_collected_year", -1)) >= GameState.year

			var btn_err := Button.new()
			btn_err.name = "BtnSubErrand_" + sid
			btn_err.custom_minimum_size = Vector2(96, 24)
			btn_err.add_theme_font_size_override("font_size", 11)
			btn_err.text = ("差事(冷%d)" % cd) if cd > 0 else "派遣差事"
			btn_err.disabled = cd > 0
			XianxiaTheme.apply_compact_button_variant(btn_err, "jade" if cd <= 0 else "slate")
			var sid_e := sid
			btn_err.pressed.connect(func() -> void:
				var res := GameState.dispatch_subordinate_errand(sid_e, "gather")
				_handle_action_result(res, "差事派遣成功！", "差事冷却中。")
				_queue_refresh()
			)
			act_row.add_child(btn_err)

			var btn_trib := Button.new()
			btn_trib.name = "BtnSubTribute_" + sid
			btn_trib.custom_minimum_size = Vector2(96, 24)
			btn_trib.add_theme_font_size_override("font_size", 11)
			btn_trib.text = "今年已收贡" if trib_done else "收取岁贡"
			btn_trib.disabled = trib_done
			XianxiaTheme.apply_compact_button_variant(btn_trib, "gold" if not trib_done else "slate")
			var sid_t := sid
			btn_trib.pressed.connect(func() -> void:
				var res := GameState.collect_subordinate_tribute(sid_t)
				_handle_action_result(res, "岁贡已入库！", "今年岁贡已收取。")
				_queue_refresh()
			)
			act_row.add_child(btn_trib)

		var sect_conquered := GameState.conquered_targets.has("rival_sect:" + sid)
		var btn_siege_sect := Button.new()
		btn_siege_sect.name = "BtnSiegeSect_" + sid
		btn_siege_sect.custom_minimum_size = Vector2(98, 24)
		btn_siege_sect.add_theme_font_size_override("font_size", 11)
		btn_siege_sect.text = "已踏平进贡" if sect_conquered else "发兵打宗门"
		btn_siege_sect.disabled = sect_conquered
		XianxiaTheme.apply_compact_button_variant(btn_siege_sect, "slate" if sect_conquered else "cinnabar")
		var sid_sg := sid
		btn_siege_sect.pressed.connect(func() -> void:
			var res := GameState.launch_siege_campaign("rival_sect", sid_sg)
			_handle_action_result(res, "大军已围困山门，请决断攻势！", "发兵受阻。")
			_queue_refresh()
		)
		act_row.add_child(btn_siege_sect)

		var btn_live_sect := Button.new()
		btn_live_sect.name = "BtnLiveSiegeSect_" + sid
		btn_live_sect.custom_minimum_size = Vector2(96, 24)
		btn_live_sect.add_theme_font_size_override("font_size", 11)
		btn_live_sect.text = "实景伐宗"
		btn_live_sect.disabled = sect_conquered
		XianxiaTheme.apply_compact_button_variant(btn_live_sect, "slate" if sect_conquered else "gold")
		btn_live_sect.pressed.connect(func() -> void:
			var res := GameState.enter_siege_world("rival_sect", sid_sg)
			_handle_action_result(res, "大军已登临实景绝峰战场！", "发兵受阻。")
			if bool(res.get("ok", false)):
				visible = false
		)
		act_row.add_child(btn_live_sect)

		vb.add_child(act_row)

		if r_open and not roster_list.is_empty():
			var roster_box := VBoxContainer.new()
			roster_box.name = "RosterBox_" + sid
			roster_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			roster_box.add_theme_constant_override("separation", 5)
			for npc_v in roster_list:
				if not (npc_v is Dictionary):
					continue
				var npc: Dictionary = npc_v
				var nid := String(npc.get("id", ""))
				var nst := GameState.get_sect_npc_state(nid)
				var n_favor := int(nst.get("favor", 20))
				var n_recruited := bool(nst.get("recruited", false))
				var role_col := Color.from_string(String(npc.get("role_color", "#6dd3a8")), XianxiaTheme.GOLD_BRIGHT)

				var ncard := PanelContainer.new()
				ncard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				XianxiaTheme.apply_panel_variant(ncard, "card")
				var nvb := VBoxContainer.new()
				nvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				nvb.add_theme_constant_override("separation", 2)

				var nhead := HBoxContainer.new()
				var nl_name := Label.new()
				nl_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var epithet := String(npc.get("epithet", ""))
				var ep_str := ("「%s」" % epithet) if not epithet.is_empty() else ""
				nl_name.text = "[%s] %s%s · %s(%s)" % [
					String(npc.get("role_title", "长老")),
					String(npc.get("name", "")),
					ep_str,
					String(npc.get("realm_name", "")),
					String(npc.get("sub_stage_name", "")),
				]
				nl_name.add_theme_color_override("font_color", role_col)
				nl_name.add_theme_font_size_override("font_size", 12)
				nhead.add_child(nl_name)

				var nl_pow := Label.new()
				nl_pow.text = ("【已入本宗】" if n_recruited else "战力:%d · 好感:%d" % [int(npc.get("power", 0)), n_favor])
				nl_pow.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if n_recruited else XianxiaTheme.JADE)
				nl_pow.add_theme_font_size_override("font_size", 11)
				nhead.add_child(nl_pow)
				nvb.add_child(nhead)

				var nl_attr := Label.new()
				nl_attr.text = "灵根:%s · 体质:%s · 血脉:%s · 性格:%s · %d岁" % [
					String(npc.get("root_label", "")),
					String(npc.get("physique_label", "")),
					String(npc.get("bloodline_badge", "")),
					String(npc.get("personality_label", "")),
					int(npc.get("age", 25)),
				]
				nl_attr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				nl_attr.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
				nl_attr.add_theme_font_size_override("font_size", 10)
				nvb.add_child(nl_attr)

				var ctrait: Dictionary = npc.get("combat_trait", {})
				var nl_stats := Label.new()
				nl_stats.text = "悟%d 根%d 运%d 识%d 心%d 魅%d · 气血%.0f / 灵力%.0f · 战技:%s" % [
					int(npc.get("wuxing", 70)), int(npc.get("gengu", 70)), int(npc.get("qiyun", 70)),
					int(npc.get("shenshi", 70)), int(npc.get("xinjing", 70)), int(npc.get("charm", 70)),
					float(npc.get("max_hp", 100.0)), float(npc.get("max_mp", 50.0)),
					String(ctrait.get("name", "剑意叠层")),
				]
				nl_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				nl_stats.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
				nl_stats.add_theme_font_size_override("font_size", 10)
				nvb.add_child(nl_stats)

				var sec_names: Array[String] = []
				for smid in (npc.get("secondary_manuals", []) as Array):
					var smd: Dictionary = all_manuals.get(String(smid), {})
					if not smd.is_empty():
						sec_names.append(String(smd.get("name", String(smid))))
				var flame_nm := String(npc.get("flame_name", ""))
				var nl_gear := Label.new()
				var gear_txt := "主修:[%s]%s(契合%d%%) · 法宝:%s" % [
					String(npc.get("manual_grade", "")),
					String(npc.get("manual_name", "")),
					int(npc.get("fit", 75)),
					String(npc.get("artifact_name", "未佩法宝")),
				]
				if not flame_nm.is_empty():
					gear_txt += " · 异火:%s" % flame_nm
				if not sec_names.is_empty():
					gear_txt += " · 兼修:%s" % "、".join(sec_names)
				nl_gear.text = gear_txt
				nl_gear.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				nl_gear.add_theme_color_override("font_color", XianxiaTheme.GOLD)
				nl_gear.add_theme_font_size_override("font_size", 10)
				nvb.add_child(nl_gear)

				var bio_str := String(npc.get("bio", ""))
				if not bio_str.is_empty():
					var nl_bio := Label.new()
					nl_bio.text = bio_str
					nl_bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					nl_bio.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
					nl_bio.add_theme_font_size_override("font_size", 10)
					nvb.add_child(nl_bio)

				var nact := HBoxContainer.new()
				nact.add_theme_constant_override("separation", 5)

				var btn_nv := Button.new()
				btn_nv.name = "BtnNpcVisit_" + nid
				btn_nv.custom_minimum_size = Vector2(76, 22)
				btn_nv.add_theme_font_size_override("font_size", 10)
				btn_nv.text = "拜访请益"
				btn_nv.disabled = n_recruited
				btn_nv.tooltip_text = "奉上薄礼请教道法：好感+12、宗门贡献+15、门人修为与熟练度大增，高好感可获赠本宗功法"
				XianxiaTheme.apply_compact_button_variant(btn_nv, "slate" if n_recruited else "jade")
				var sid_nv := sid
				var nid_nv := nid
				btn_nv.pressed.connect(func() -> void:
					var res := GameState.interact_sect_npc(sid_nv, nid_nv, "visit")
					_handle_action_result(res, "拜访请益大有收获！", "拜访失败。")
					_queue_refresh()
				)
				nact.add_child(btn_nv)

				var btn_ns := Button.new()
				btn_ns.name = "BtnNpcSpar_" + nid
				btn_ns.custom_minimum_size = Vector2(76, 22)
				btn_ns.add_theme_font_size_override("font_size", 10)
				btn_ns.text = "论道切磋"
				btn_ns.disabled = n_recruited
				btn_ns.tooltip_text = "遣宗门最强修士与其论道切磋（每月1次）：胜则好感+18、贡献+25并概率悟透其主修功法"
				XianxiaTheme.apply_compact_button_variant(btn_ns, "slate" if n_recruited else "gold")
				btn_ns.pressed.connect(func() -> void:
					var res := GameState.interact_sect_npc(sid_nv, nid_nv, "spar")
					_handle_action_result(res, "论道切磋圆满结束！", "切磋受阻。")
					_queue_refresh()
				)
				nact.add_child(btn_ns)

				var rec_n_chk := GameState.can_recruit_sect_npc(sid, nid)
				var can_n_rec := bool(rec_n_chk.get("ok", false))
				var btn_nr := Button.new()
				btn_nr.name = "BtnNpcRecruit_" + nid
				btn_nr.custom_minimum_size = Vector2(82, 22)
				btn_nr.add_theme_font_size_override("font_size", 10)
				btn_nr.text = "已入本宗" if n_recruited else "礼聘招揽"
				btn_nr.disabled = not can_n_rec
				btn_nr.tooltip_text = "礼聘其携本宗传承永久加入我宗！" if can_n_rec else String(rec_n_chk.get("reason", ""))
				XianxiaTheme.apply_compact_button_variant(btn_nr, "gold" if can_n_rec else "slate")
				btn_nr.pressed.connect(func() -> void:
					var res := GameState.interact_sect_npc(sid_nv, nid_nv, "recruit")
					_handle_action_result(res, "名宿归心，已加入本宗！", "招揽条件未满。")
					_queue_refresh()
				)
				nact.add_child(btn_nr)

				nvb.add_child(nact)
				ncard.add_child(nvb)
				roster_box.add_child(ncard)
			vb.add_child(roster_box)

		if v_open:
			var v_items := GameState.get_sect_vault_items_for_sect(s)
			for vit in v_items:
				if String(vit.get("kind", "")) != "manual":
					continue
				var mid := String(vit.get("item_id", ""))
				var mdict: Dictionary = all_manuals.get(mid, {})
				var mgrade := String(mdict.get("grade", "凡下"))
				var urank := String(vit.get("unlock_rank_label", vit.get("unlock_rank", "记名")))
				var req_c := int(vit.get("required_contrib", 0))
				var cost_c := int(vit.get("cost_contrib", 25))
				var locked := bool(vit.get("locked", false))
				var owned := GameState.owned_manuals.has(mid)

				var mrow := HBoxContainer.new()
				mrow.add_theme_constant_override("separation", 4)
				var mlbl := Label.new()
				mlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				mlbl.text = "[%s·%s] %s (%d贡献)" % [urank, mgrade, String(mdict.get("name", vit.get("name", mid))), cost_c]
				mlbl.add_theme_font_size_override("font_size", 11)
				mlbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED if (owned or locked) else XianxiaTheme.TEXT_PRIMARY)
				mrow.add_child(mlbl)

				var mbtn := Button.new()
				mbtn.name = "BtnUnivRedeem_%s_%s" % [sid, mid]
				mbtn.custom_minimum_size = Vector2(72, 22)
				mbtn.add_theme_font_size_override("font_size", 10)
				if owned:
					mbtn.text = "已收录"
					mbtn.disabled = true
					XianxiaTheme.apply_compact_button_variant(mbtn, "slate")
				elif locked:
					mbtn.text = "需%d贡献" % req_c
					mbtn.disabled = true
					XianxiaTheme.apply_compact_button_variant(mbtn, "slate")
				elif contrib < cost_c:
					mbtn.text = "差%d" % (cost_c - contrib)
					mbtn.disabled = true
					XianxiaTheme.apply_compact_button_variant(mbtn, "slate")
				else:
					mbtn.text = "兑换"
					XianxiaTheme.apply_compact_button_variant(mbtn, "jade")
					var sid_m := sid
					var mid_m := mid
					mbtn.pressed.connect(func() -> void:
						var res := GameState.redeem_universe_vault_manual(sid_m, mid_m)
						_handle_action_result(res, "兑换成功！", "兑换失败。")
						_queue_refresh()
					)
				mrow.add_child(mbtn)
				vb.add_child(mrow)

		card.add_child(vb)
		_universe_grid.add_child(card)


func _refresh_neighbors() -> void:
	var my_pow := float(GameState.get_world_combat_power().get("total_power", 120.0)) if GameState.has_method("get_world_combat_power") else 120.0
	if _lbl_neighbor_header:
		_lbl_neighbor_header.text = "同图修真邻邦外交（我方当前战力：%.0f · 收附庸/兼并需 ≥1.4x 战力）" % my_pow

	if _neighbors_grid == null:
		return
	var fv := get_viewport().gui_get_focus_owner() if get_viewport() else null
	for c in _neighbors_grid.get_children():
		if fv != null and (fv == c or c.is_ancestor_of(fv)):
			fv.release_focus()
		_neighbors_grid.remove_child(c)
		c.queue_free()

	var neighbors: Array = GameState.npc_settlements if GameState.get("npc_settlements") != null else []
	if neighbors.is_empty():
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		XianxiaTheme.apply_panel_variant(card, "card")
		var lbl := Label.new()
		lbl.text = "当前地图开局未生成邻近村落（可在标题页选择 2 个或 3 个邻邦村落体验建交、通商与兼并）。"
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		lbl.add_theme_font_size_override("font_size", 12)
		card.add_child(lbl)
		_neighbors_grid.add_child(card)
		return

	for idx_n in range(neighbors.size()):
		var n: Dictionary = neighbors[idx_n]
		var n_uid := int(n.get("uid", -1))
		var st := String(n.get("stance", "neutral"))
		var stage := String(n.get("contact_stage", "undiscovered"))
		var annexed := (st == "annexed")
		var favor := int(n.get("favor", 0))
		var npow := float(n.get("power", 300))
		var gp: Vector2i = n.get("grid_pos", Vector2i.ZERO)
		var is_focused := (_focus_neighbor_uid == n_uid)

		var card := PanelContainer.new()
		card.name = "NeighborCard_%d" % n_uid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(490, 0)
		XianxiaTheme.apply_panel_variant(card, "card")

		if stage == "undiscovered":
			card.modulate = Color(0.58, 0.60, 0.66, 0.88)
			var vb_u := VBoxContainer.new()
			vb_u.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vb_u.add_theme_constant_override("separation", 6)
			var head_u := Label.new()
			head_u.text = "【未知邻邦 #%d】 · 迷雾未散（未探明）" % (idx_n + 1)
			head_u.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			head_u.add_theme_font_size_override("font_size", 14)
			vb_u.add_child(head_u)
			var desc_u := Label.new()
			desc_u.text = "大雾笼罩山野，尚不知此方势力方位、名号、战力与血脉传承。\n提示：框选门人右键点击迷雾区域外出探索，寻获聚落后即可解锁。"
			desc_u.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_u.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			desc_u.add_theme_font_size_override("font_size", 12)
			vb_u.add_child(desc_u)
			card.add_child(vb_u)
			_neighbors_grid.add_child(card)
			continue

		if stage == "discovered":
			if is_focused:
				card.modulate = Color(1.0, 0.95, 0.84)
			var vb_d := VBoxContainer.new()
			vb_d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vb_d.add_theme_constant_override("separation", 6)

			var head_d := HBoxContainer.new()
			var t_lbl_d := Label.new()
			t_lbl_d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			t_lbl_d.text = "【%s】[%d,%d] · 已探明（尚未建交）" % [String(n.get("name", "邻村")), gp.x, gp.y]
			t_lbl_d.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
			t_lbl_d.add_theme_font_size_override("font_size", 14)
			head_d.add_child(t_lbl_d)

			var btn_loc_d := Button.new()
			btn_loc_d.name = "BtnNeighborFocus_%d" % n_uid
			btn_loc_d.custom_minimum_size = Vector2(56, 22)
			btn_loc_d.add_theme_font_size_override("font_size", 11)
			btn_loc_d.text = "定位"
			XianxiaTheme.apply_compact_button_variant(btn_loc_d, "slate")
			var gp_loc := gp
			btn_loc_d.pressed.connect(func() -> void:
				AudioManager.play_sfx("ui_click")
				if _world_map and _world_map.has_method("focus_grid"):
					_world_map.call("focus_grid", gp_loc)
					_refresh_queued = false
					call_deferred("set_visible", false)
			)
			head_d.add_child(btn_loc_d)
			vb_d.add_child(head_d)

			var bld_cnt_d: int = (n.get("buildings", []) as Array).size()
			var meta_d := Label.new()
			meta_d.text = "估算规模：约 %d 人 · 屋舍 %d 栋\n血脉传承：【尚未建交 · 未知】 | 战力/好感/商货：【需派使者建交后探明】" % [
				int(n.get("population", 0)), bld_cnt_d
			]
			meta_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			meta_d.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
			meta_d.add_theme_font_size_override("font_size", 11)
			vb_d.add_child(meta_d)

			var envoy_row := HBoxContainer.new()
			envoy_row.add_theme_constant_override("separation", 6)
			if bool(n.get("envoy_dispatched", false)):
				var ename := String(n.get("envoy_name", "门人"))
				var edist := int(n.get("envoy_dist_tiles", 0))
				var st_btn := Button.new()
				st_btn.name = "BtnEnvoyTraveling_%d" % n_uid
				st_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				st_btn.custom_minimum_size = Vector2(0, 26)
				st_btn.add_theme_font_size_override("font_size", 11)
				st_btn.text = "使者【%s】正前往建交（距目标 %d 格）" % [ename, edist]
				st_btn.disabled = true
				XianxiaTheme.apply_compact_button_variant(st_btn, "slate")
				envoy_row.add_child(st_btn)

				var btn_track := Button.new()
				btn_track.name = "BtnTrackEnvoy_%d" % n_uid
				btn_track.custom_minimum_size = Vector2(88, 26)
				btn_track.add_theme_font_size_override("font_size", 11)
				btn_track.text = "追踪使者"
				XianxiaTheme.apply_compact_button_variant(btn_track, "jade")
				var uid_tr_e := n_uid
				btn_track.pressed.connect(func() -> void:
					AudioManager.play_sfx("ui_click")
					if _world_map and _world_map.has_method("focus_envoy_for_neighbor"):
						_world_map.call("focus_envoy_for_neighbor", uid_tr_e)
					_refresh_queued = false
					call_deferred("set_visible", false)
				)
				envoy_row.add_child(btn_track)
			else:
				var btn_envoy := Button.new()
				btn_envoy.name = "BtnDispatchEnvoy_%d" % n_uid
				btn_envoy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn_envoy.custom_minimum_size = Vector2(0, 26)
				btn_envoy.add_theme_font_size_override("font_size", 12)
				btn_envoy.text = "派遣使者建交（探明血脉与商路）"
				XianxiaTheme.apply_compact_button_variant(btn_envoy, "gold")
				var uid_env := n_uid
				btn_envoy.pressed.connect(func() -> void:
					var res := GameState.dispatch_neighbor_envoy(uid_env)
					_handle_action_result(res, "使者已启程前往建交。", "当前无法派遣使者。")
					_queue_refresh()
				)
				envoy_row.add_child(btn_envoy)
				var btn_visit_d := Button.new()
				btn_visit_d.name = "BtnVisitNeighborDisc_%d" % n_uid
				btn_visit_d.custom_minimum_size = Vector2(106, 26)
				btn_visit_d.add_theme_font_size_override("font_size", 11)
				btn_visit_d.text = "进入实景村镇"
				XianxiaTheme.apply_compact_button_variant(btn_visit_d, "jade")
				var uid_vd := n_uid
				btn_visit_d.pressed.connect(func() -> void:
					if GameState.enter_neighbor_village(uid_vd):
						_refresh_queued = false
						call_deferred("set_visible", false)
				)
				envoy_row.add_child(btn_visit_d)
			vb_d.add_child(envoy_row)
			card.add_child(vb_d)
			_neighbors_grid.add_child(card)
			continue

		if is_focused:
			card.modulate = Color(1.0, 0.93, 0.78)
		elif annexed:
			card.modulate = Color(0.46, 0.40, 0.32, 0.88)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 5)

		var head := HBoxContainer.new()
		var t_lbl := Label.new()
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_lbl.text = "【%s】[%d,%d] · %s" % [String(n.get("name", "邻村")), gp.x, gp.y, String(STANCE_LABELS.get(st, st))]
		t_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if not annexed else XianxiaTheme.TEXT_MUTED)
		t_lbl.add_theme_font_size_override("font_size", 14)
		head.add_child(t_lbl)

		var btn_focus := Button.new()
		btn_focus.name = "BtnNeighborFocus_%d" % n_uid
		btn_focus.custom_minimum_size = Vector2(56, 22)
		btn_focus.add_theme_font_size_override("font_size", 11)
		btn_focus.text = "定位"
		XianxiaTheme.apply_compact_button_variant(btn_focus, "slate")
		var gp_copy := gp
		btn_focus.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			if _world_map and _world_map.has_method("focus_grid"):
				_world_map.call("focus_grid", gp_copy)
				_refresh_queued = false
				call_deferred("set_visible", false)
		)
		head.add_child(btn_focus)

		var btn_visit_nb := Button.new()
		btn_visit_nb.name = "BtnVisitNeighbor_%d" % n_uid
		btn_visit_nb.custom_minimum_size = Vector2(96, 22)
		btn_visit_nb.add_theme_font_size_override("font_size", 11)
		btn_visit_nb.text = "进入实景村镇"
		btn_visit_nb.disabled = annexed
		XianxiaTheme.apply_compact_button_variant(btn_visit_nb, "jade" if not annexed else "slate")
		var uid_vis := n_uid
		btn_visit_nb.pressed.connect(func() -> void:
			if GameState.enter_neighbor_village(uid_vis):
				_refresh_queued = false
				call_deferred("set_visible", false)
		)
		head.add_child(btn_visit_nb)
		vb.add_child(head)

		var ratio := my_pow / maxf(1.0, npow)
		var aff_sect_str := String(n.get("affiliated_sect_name", ""))
		var cult_n := int(n.get("cultivator_count", 0))
		var n_bs := GameData.BloodlineData.get_bloodline_stats(n)
		var has_sp_blood := bool(n.get("has_special_bloodline", float(n.get("bloodline_purity", 0.0)) > 0.05 or String(n.get("bloodline_type", "human")) != "human"))
		var blood_txt := String(n_bs.badge_text) if has_sp_blood else "凡俗常脉(无传承)"
		var meta := Label.new()
		var sil_cur := float(n.get("silver", 0.0))
		var sil_resv := float(n.get("silver_reserve", 80.0))
		var sil_spendable := maxf(0.0, sil_cur - sil_resv)
		meta.text = "人口:%d | 修士:%d | 战力:%.0f (我方%.2fx) | 好感:%d | 血脉:%s | %s%s\n可用购银:%.0f (保底留存%.0f)" % [
			int(n.get("population", 0)), cult_n, npow, ratio, favor,
			blood_txt,
			"已通商" if bool(n.get("trade_active", false)) else "未通商",
			(" | 宗:%s" % aff_sect_str) if not aff_sect_str.is_empty() else "",
			sil_spendable, sil_resv
		]
		meta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		meta.add_theme_color_override("font_color", XianxiaTheme.JADE if favor >= 20 else (XianxiaTheme.CINNABAR if st == "hostile" else XianxiaTheme.TEXT_SECONDARY))
		meta.add_theme_font_size_override("font_size", 11)
		vb.add_child(meta)

		if not annexed:
			var ai_goal := String(n.get("ai_goal", "休养生息"))
			var bld_cnt: int = (n.get("buildings", []) as Array).size()
			var ai_res: Dictionary = n.get("ai_resources", {})
			var ai_lbl := Label.new()
			ai_lbl.text = "发展动向：%s | 建筑 %d 栋 | 邻邦库藏：粮%.0f 木%.0f 石%.0f 银%.0f" % [
				ai_goal, bld_cnt,
				float(ai_res.get("grain", 0.0)), float(ai_res.get("wood", 0.0)),
				float(ai_res.get("stone", 0.0)), float(ai_res.get("silver", 0.0))
			]
			ai_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ai_lbl.add_theme_color_override("font_color", XianxiaTheme.AZURE)
			ai_lbl.add_theme_font_size_override("font_size", 11)
			vb.add_child(ai_lbl)

		# Diplomacy actions row 1: gift, trade, vassal, annex
		var row1 := HBoxContainer.new()
		row1.add_theme_constant_override("separation", 4)

		var btn_gift := Button.new()
		btn_gift.name = "BtnNeighborGift_%d" % n_uid
		btn_gift.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_gift.custom_minimum_size = Vector2(0, 24)
		btn_gift.add_theme_font_size_override("font_size", 10)
		btn_gift.text = "赠礼建交(25银)"
		btn_gift.disabled = annexed
		XianxiaTheme.apply_compact_button_variant(btn_gift, "jade" if not annexed else "slate")
		var uid_g := n_uid
		btn_gift.pressed.connect(func() -> void:
			var res := GameState.diplomacy_gift_neighbor(uid_g)
			_handle_action_result(res, "已向邻邦赠礼建交。", "赠礼建交失败。")
			_queue_refresh()
		)
		row1.add_child(btn_gift)

		var can_trade := (not annexed) and (st != "hostile") and favor >= 25 and not bool(n.get("trade_active", false))
		var btn_trade := Button.new()
		btn_trade.name = "BtnNeighborTrade_%d" % n_uid
		btn_trade.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_trade.custom_minimum_size = Vector2(0, 24)
		btn_trade.add_theme_font_size_override("font_size", 10)
		btn_trade.text = "已通商" if bool(n.get("trade_active", false)) else "开通商路(好感25)"
		btn_trade.disabled = not can_trade
		XianxiaTheme.set_btn_icon(btn_trade, "ui_icon_trade")
		btn_trade.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_trade, "gold" if can_trade else "slate")
		var uid_tr := n_uid
		btn_trade.pressed.connect(func() -> void:
			var res := GameState.diplomacy_trade_route(uid_tr)
			_handle_action_result(res, "通商商路已开通！", "尚未满足开通商路条件。")
			_queue_refresh()
		)
		row1.add_child(btn_trade)

		var can_sub := (not annexed) and my_pow >= npow * 1.4
		var btn_vassal := Button.new()
		btn_vassal.name = "BtnNeighborVassal_%d" % n_uid
		btn_vassal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_vassal.custom_minimum_size = Vector2(0, 24)
		btn_vassal.add_theme_font_size_override("font_size", 10)
		btn_vassal.text = "收为附庸"
		btn_vassal.disabled = not can_sub or st == "vassal"
		btn_vassal.tooltip_text = "需我方战力 >= 1.4x 对方（需 >= %.0f）" % (npow * 1.4)
		XianxiaTheme.apply_compact_button_variant(btn_vassal, "gold" if (can_sub and st != "vassal") else "slate")
		var uid_v := n_uid
		btn_vassal.pressed.connect(func() -> void:
			var res := GameState.diplomacy_subjugate_neighbor(uid_v, "vassal")
			_handle_action_result(res, "邻邦已归附为附庸！", "战力威压不足，无法收服。")
			_queue_refresh()
		)
		row1.add_child(btn_vassal)

		var btn_annex := Button.new()
		btn_annex.name = "BtnNeighborAnnex_%d" % n_uid
		btn_annex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_annex.custom_minimum_size = Vector2(0, 24)
		btn_annex.add_theme_font_size_override("font_size", 10)
		btn_annex.text = "和平兼并"
		btn_annex.disabled = not can_sub
		btn_annex.tooltip_text = "需我方战力 >= 1.4x（>= %.0f），并入人口、物资与功法！" % (npow * 1.4)
		XianxiaTheme.apply_compact_button_variant(btn_annex, "gold" if can_sub else "slate")
		var uid_ax := n_uid
		btn_annex.pressed.connect(func() -> void:
			var res := GameState.diplomacy_subjugate_neighbor(uid_ax, "annex")
			_handle_action_result(res, "已和平兼并邻邦！", "条件未满，无法兼并。")
			_queue_refresh()
		)
		row1.add_child(btn_annex)
		vb.add_child(row1)

		# War actions row 2
		var row2 := HBoxContainer.new()
		row2.add_theme_constant_override("separation", 5)

		var btn_plunder := Button.new()
		btn_plunder.name = "BtnNeighborPlunder_%d" % n_uid
		btn_plunder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_plunder.custom_minimum_size = Vector2(0, 24)
		btn_plunder.add_theme_font_size_override("font_size", 11)
		btn_plunder.text = "宣战掠夺"
		btn_plunder.disabled = annexed
		XianxiaTheme.set_btn_icon(btn_plunder, "ui_icon_war")
		btn_plunder.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_plunder, "cinnabar" if not annexed else "slate")
		var uid_pl := n_uid
		btn_plunder.pressed.connect(func() -> void:
			var res := GameState.diplomacy_attack_neighbor(uid_pl, "plunder")
			_handle_action_result(res, "出征掠夺奏凯！", "出征受阻。")
			_queue_refresh()
		)
		row2.add_child(btn_plunder)

		var btn_conq := Button.new()
		btn_conq.name = "BtnNeighborConquer_%d" % n_uid
		btn_conq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_conq.custom_minimum_size = Vector2(0, 24)
		btn_conq.add_theme_font_size_override("font_size", 11)
		btn_conq.text = "攻占消灭"
		btn_conq.disabled = annexed
		XianxiaTheme.set_btn_icon(btn_conq, "ui_icon_war")
		btn_conq.expand_icon = true
		XianxiaTheme.apply_compact_button_variant(btn_conq, "cinnabar" if not annexed else "slate")
		var uid_cq := n_uid
		btn_conq.pressed.connect(func() -> void:
			var res := GameState.diplomacy_attack_neighbor(uid_cq, "conquer")
			_handle_action_result(res, "已攻占并消灭该敌对势力！", "攻占受挫。")
			_queue_refresh()
		)
		row2.add_child(btn_conq)

		var n_conquered := GameState.conquered_targets.has("neighbor_city:" + str(n_uid)) or annexed
		var btn_siege_nb := Button.new()
		btn_siege_nb.name = "BtnSiegeNeighbor_%d" % n_uid
		btn_siege_nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_siege_nb.custom_minimum_size = Vector2(0, 24)
		btn_siege_nb.add_theme_font_size_override("font_size", 11)
		btn_siege_nb.text = "已攻占" if n_conquered else "出征攻城"
		btn_siege_nb.disabled = n_conquered
		XianxiaTheme.apply_compact_button_variant(btn_siege_nb, "slate" if n_conquered else "gold")
		var uid_sg := n_uid
		btn_siege_nb.pressed.connect(func() -> void:
			var res := GameState.launch_siege_campaign("neighbor_city", str(uid_sg))
			_handle_action_result(res, "先锋军已压至城下，请择阵攻城！", "出征攻城失败。")
			_queue_refresh()
		)
		row2.add_child(btn_siege_nb)

		var btn_live_nb := Button.new()
		btn_live_nb.name = "BtnLiveSiegeNeighbor_%d" % n_uid
		btn_live_nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_live_nb.custom_minimum_size = Vector2(0, 24)
		btn_live_nb.add_theme_font_size_override("font_size", 11)
		btn_live_nb.text = "实景攻城"
		btn_live_nb.disabled = n_conquered
		XianxiaTheme.apply_compact_button_variant(btn_live_nb, "slate" if n_conquered else "cinnabar")
		btn_live_nb.pressed.connect(func() -> void:
			var res := GameState.enter_siege_world("neighbor_city", str(uid_sg))
			_handle_action_result(res, "先锋军已开赴实景攻城阵前！", "发兵受阻。")
			if bool(res.get("ok", false)):
				visible = false
		)
		row2.add_child(btn_live_nb)
		vb.add_child(row2)

		# Trade / Secret catalog
		if not annexed:
			var shop_flow := HFlowContainer.new()
			shop_flow.add_theme_constant_override("h_separation", 4)
			shop_flow.add_theme_constant_override("v_separation", 4)
			var shop_ok := (st != "hostile") and favor >= 15

			for mid_v in n.get("sale_manuals", []):
				var mid := String(mid_v)
				var mname := String(GameData.MANUALS.get(mid, {}).get("name", mid))
				var m_cost: Dictionary = GameData.get_manual_price(mid)
				var m_cost_str := _format_dict_cost(m_cost)
				var can_buy_m := shop_ok and not GameState.owned_manuals.has(mid) and GameState.can_afford(m_cost)
				var b_m := Button.new()
				b_m.name = "BtnBuyNeighborManual_%d_%s" % [n_uid, mid]
				b_m.custom_minimum_size = Vector2(0, 22)
				b_m.add_theme_font_size_override("font_size", 10)
				b_m.text = ("已藏·%s" % mname) if GameState.owned_manuals.has(mid) else ("购%s(%s)" % [mname, m_cost_str])
				b_m.disabled = not can_buy_m
				XianxiaTheme.apply_compact_button_variant(b_m, "gold" if can_buy_m else "slate")
				var uid_bm := n_uid
				var mid_bm := mid
				b_m.pressed.connect(func() -> void:
					var res := GameState.diplomacy_buy_neighbor_item(uid_bm, "manual", mid_bm)
					_handle_action_result(res, "已从邻邦购得功法。", "购置失败。")
					_queue_refresh()
				)
				shop_flow.add_child(b_m)

			for rid_v in n.get("sale_recipes", []):
				var rid := String(rid_v)
				var rname := String(GameData.get_alchemy_recipe(rid).get("name", rid))
				var r_cost: Dictionary = GameData.get_recipe_price(rid)
				var r_cost_str := _format_dict_cost(r_cost)
				var can_buy_r := shop_ok and not GameState.owned_pill_recipes.has(rid) and GameState.can_afford(r_cost)
				var b_r := Button.new()
				b_r.name = "BtnBuyNeighborRecipe_%d_%s" % [n_uid, rid]
				b_r.custom_minimum_size = Vector2(0, 22)
				b_r.add_theme_font_size_override("font_size", 10)
				b_r.text = ("已藏·%s" % rname) if GameState.owned_pill_recipes.has(rid) else ("购丹方·%s(%s)" % [rname, r_cost_str])
				b_r.disabled = not can_buy_r
				XianxiaTheme.apply_compact_button_variant(b_r, "gold" if can_buy_r else "slate")
				var uid_br := n_uid
				var rid_br := rid
				b_r.pressed.connect(func() -> void:
					var res := GameState.diplomacy_buy_neighbor_item(uid_br, "recipe", rid_br)
					_handle_action_result(res, "已从邻邦购得丹方。", "购置失败。")
					_queue_refresh()
				)
				shop_flow.add_child(b_r)

			var sres: Dictionary = n.get("sale_resources", {})
			for rk in sres.keys():
				var avail := int(sres[rk])
				if avail <= 0:
					continue
				var b_res := Button.new()
				b_res.name = "BtnBuyNeighborRes_%d_%s" % [n_uid, String(rk)]
				b_res.custom_minimum_size = Vector2(0, 22)
				b_res.add_theme_font_size_override("font_size", 10)
				b_res.text = "购%s(余%d)" % [String(RES_NAMES.get(String(rk), String(rk))), avail]
				b_res.disabled = not shop_ok
				XianxiaTheme.apply_compact_button_variant(b_res, "jade" if shop_ok else "slate")
				var uid_bs := n_uid
				var rk_bs := String(rk)
				b_res.pressed.connect(func() -> void:
					var res := GameState.diplomacy_buy_neighbor_item(uid_bs, "resource", rk_bs)
					_handle_action_result(res, "已向邻邦购入物资。", "购置失败。")
					_queue_refresh()
				)
				shop_flow.add_child(b_res)

			if shop_flow.get_child_count() > 0:
				vb.add_child(shop_flow)

			var demands: Dictionary = n.get("demand_resources", {})
			if not demands.is_empty():
				var dem_flow := HFlowContainer.new()
				dem_flow.add_theme_constant_override("h_separation", 4)
				dem_flow.add_theme_constant_override("v_separation", 4)
				var dem_ok := (st != "hostile") and (favor >= 10 or bool(n.get("trade_active", false)))
				var sil_sp := maxf(0.0, float(n.get("silver", 0.0)) - float(n.get("silver_reserve", 80.0)))
				for dk in demands.keys():
					var dinfo: Dictionary = demands[dk]
					var want_q := int(dinfo.get("qty", 0))
					var up := float(dinfo.get("price", 1.5))
					if want_q <= 0:
						continue
					var drk := String(dk)
					var my_has := int(floor(float(GameState.resources.get(drk, 0.0))))
					var can_sell := dem_ok and my_has >= 1 and sil_sp >= up
					var b_sell := Button.new()
					b_sell.name = "BtnSellToNeighbor_%d_%s" % [n_uid, drk]
					b_sell.custom_minimum_size = Vector2(0, 22)
					b_sell.add_theme_font_size_override("font_size", 10)
					b_sell.text = "售%s(缺%d·%.1f银)" % [String(RES_NAMES.get(drk, drk)), want_q, up]
					b_sell.disabled = not can_sell
					if not dem_ok:
						b_sell.tooltip_text = "需好感 ≥ 10 或开通商路"
					elif sil_sp < up:
						b_sell.tooltip_text = "对方已触及保底资金上限（%.0f银），暂拒收购" % float(n.get("silver_reserve", 80.0))
					elif my_has < 1:
						b_sell.tooltip_text = "我方库存不足"
					XianxiaTheme.apply_compact_button_variant(b_sell, "gold" if can_sell else "slate")
					var uid_sn := n_uid
					var rk_sn := drk
					b_sell.pressed.connect(func() -> void:
						var res := GameState.diplomacy_sell_to_neighbor(uid_sn, rk_sn, 10)
						_handle_action_result(res, "已向邻邦供货成交。", "对方暂拒收购。")
						_queue_refresh()
					)
					dem_flow.add_child(b_sell)
				if dem_flow.get_child_count() > 0:
					vb.add_child(dem_flow)

		card.add_child(vb)
		_neighbors_grid.add_child(card)


func _refresh_visitors_and_caves() -> void:
	if _visitors_vbox:
		for c in _visitors_vbox.get_children():
			_visitors_vbox.remove_child(c)
			c.queue_free()
		var vh := Label.new()
		vh.text = "【待接访客与野生散修 (%d)】" % GameState.pending_visitors.size()
		vh.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		vh.add_theme_font_size_override("font_size", 13)
		_visitors_vbox.add_child(vh)

		if GameState.pending_visitors.is_empty():
			var el := Label.new()
			el.text = "暂无流民或野生散修拜山（建起客舍或聚落繁盛后将有外客慕名而来）。"
			el.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			el.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			el.add_theme_font_size_override("font_size", 11)
			_visitors_vbox.add_child(el)
		else:
			for vis in GameState.pending_visitors:
				var vuid := int(vis.get("uid", -1))
				var card := PanelContainer.new()
				XianxiaTheme.apply_panel_variant(card, "card")
				var vb := VBoxContainer.new()
				vb.add_theme_constant_override("separation", 3)

				var root_lbl := String(GameData.SPIRIT_ROOTS.get(String(vis.get("root_id", "mortal_none")), {}).get("label", "无根"))
				var realm_lbl := String(GameData.get_realm(String(vis.get("realm", "mortal"))).get("name", "凡人"))
				var head := Label.new()
				head.text = "%s (%d岁 · %s · %s)" % [String(vis.get("name", "来客")), int(vis.get("age", 20)), realm_lbl, root_lbl]
				head.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
				head.add_theme_font_size_override("font_size", 12)
				vb.add_child(head)

				var meta := Label.new()
				meta.text = "出身:%s | 资质:%s | 魅力:%d" % [
					String(vis.get("origin", "四海游方")), String(vis.get("aptitude_grade", "凡庸")), int(vis.get("charm", 50))
				]
				meta.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
				meta.add_theme_font_size_override("font_size", 11)
				vb.add_child(meta)

				var btn_row := HBoxContainer.new()
				btn_row.add_theme_constant_override("separation", 6)
				var btn_acc := Button.new()
				btn_acc.name = "BtnAcceptVisitor_%d" % vuid
				btn_acc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				btn_acc.custom_minimum_size = Vector2(0, 24)
				btn_acc.add_theme_font_size_override("font_size", 11)
				btn_acc.text = "接纳常驻"
				XianxiaTheme.apply_compact_button_variant(btn_acc, "jade")
				var uid_a := vuid
				btn_acc.pressed.connect(func() -> void:
					var res := GameState.accept_visitor(uid_a)
					_handle_action_result(res, "已礼贤纳士接纳常驻。", "房舍已满或来客已离去。")
					_queue_refresh()
				)
				btn_row.add_child(btn_acc)

				var btn_dec := Button.new()
				btn_dec.name = "BtnDeclineVisitor_%d" % vuid
				btn_dec.custom_minimum_size = Vector2(72, 24)
				btn_dec.add_theme_font_size_override("font_size", 11)
				btn_dec.text = "婉拒"
				XianxiaTheme.apply_compact_button_variant(btn_dec, "cinnabar")
				var uid_d := vuid
				btn_dec.pressed.connect(func() -> void:
					GameState.decline_visitor(uid_d)
					_set_feedback("已婉拒来客。", "muted")
					_queue_refresh()
				)
				btn_row.add_child(btn_dec)
				vb.add_child(btn_row)
				card.add_child(vb)
				_visitors_vbox.add_child(card)

	if _caves_vbox:
		for c in _caves_vbox.get_children():
			_caves_vbox.remove_child(c)
			c.queue_free()
		var visible_caves: Array = []
		for cave_it in GameState.active_caves:
			if bool(cave_it.get("discovered", true)):
				visible_caves.append(cave_it)
		var ch := Label.new()
		ch.text = "【已探明野外洞府动向 (%d)】" % visible_caves.size()
		ch.add_theme_color_override("font_color", XianxiaTheme.AZURE)
		ch.add_theme_font_size_override("font_size", 13)
		_caves_vbox.add_child(ch)

		_cave_status_nodes.clear()
		if visible_caves.is_empty():
			var ce := Label.new()
			ce.text = "暂未在迷雾中探明野外洞府（可派人探索四方，或点击右上【打探修真界传闻与洞府】）。"
			ce.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ce.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			ce.add_theme_font_size_override("font_size", 11)
			_caves_vbox.add_child(ce)
		else:
			for cave in visible_caves:
				var cuid := int(cave.uid)
				var disp: Dictionary = GameState.active_cave_dispatches.get(cuid, {})
				var is_dispatched := not disp.is_empty()
				var card := PanelContainer.new()
				XianxiaTheme.apply_panel_variant(card, "card")
				var vb := VBoxContainer.new()
				vb.add_theme_constant_override("separation", 3)

				var top := HBoxContainer.new()
				var lbl := Label.new()
				lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var gp: Vector2i = cave.get("grid_pos", Vector2i.ZERO)
				lbl.text = "%s (%s) [%d,%d]" % [String(cave.name), String(cave.tier_label), gp.x, gp.y]
				lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
				lbl.add_theme_font_size_override("font_size", 12)
				top.add_child(lbl)

				var btn := Button.new()
				btn.name = "BtnExploreCave_%d" % cuid
				btn.custom_minimum_size = Vector2(96, 24)
				btn.add_theme_font_size_override("font_size", 11)
				if is_dispatched:
					var dist_m := int(disp.get("dist_m", 0))
					btn.text = "前往中 %d米" % dist_m
					btn.disabled = true
					XianxiaTheme.apply_compact_button_variant(btn, "slate")
				else:
					btn.text = "派人探索"
					XianxiaTheme.set_btn_icon(btn, "ui_icon_explore_cave")
					btn.expand_icon = true
					XianxiaTheme.apply_compact_button_variant(btn, "gold")
					btn.pressed.connect(func() -> void:
						var res: Variant = GameState.explore_cave(cuid)
						if res is Dictionary and bool(res.get("prompted", false)):
							_set_feedback("请于弹窗中确认派遣弟子前往【%s】。" % String(cave.name), "gold")
						else:
							_handle_action_result(res, "已派遣宗门修士探查未知洞府。", "暂无人手探索洞府。")
						_queue_refresh()
					)
				top.add_child(btn)
				vb.add_child(top)

				var d_lbl := Label.new()
				d_lbl.text = "凶险度:%d | %s" % [int(cave.get("danger", 30)), String(cave.get("desc", ""))]
				d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				d_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
				d_lbl.add_theme_font_size_override("font_size", 11)
				vb.add_child(d_lbl)

				if is_dispatched:
					var st_lbl := Label.new()
					st_lbl.name = "LblCaveStatus_%d" % cuid
					st_lbl.text = "状态：【%s】正在前往探秘 · 距目标 %d 米" % [String(disp.get("explorer_name", "弟子")), int(disp.get("dist_m", 0))]
					st_lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
					st_lbl.add_theme_font_size_override("font_size", 11)
					vb.add_child(st_lbl)
					_cave_status_nodes[cuid] = {"label": st_lbl, "btn": btn}

				card.add_child(vb)
				_caves_vbox.add_child(card)


func _refresh_market() -> void:
	var season := GameState.get_season()
	var silver := float(GameState.resources.get("silver", 0.0))
	if _lbl_market_title:
		var surge := " [大劫丹符×1.6]" if not GameState.active_cataclysm_id.is_empty() else ""
		_lbl_market_title.text = "四季坊市行情（当前 %s 季）%s" % [season, surge]
	if _lbl_market_silver:
		_lbl_market_silver.text = "可用银两：%.1f" % silver

	if _market_grid == null:
		return
	for c in _market_grid.get_children():
		_market_grid.remove_child(c)
		c.queue_free()

	var prices: Dictionary = GameState.get_market_prices()
	for rkey in MARKET_ORDER:
		if not prices.has(rkey):
			continue
		var pinfo: Dictionary = prices[rkey]
		var sell_p := float(pinfo.get("sell", 1.0))
		var buy_p := float(pinfo.get("buy", 1.2))
		var mult := float(pinfo.get("mult", 1.0))
		var owned := float(GameState.resources.get(rkey, 0.0))
		var cap := float(GameState.storage_caps.get(rkey, 999999.0))
		var rname := String(RES_NAMES.get(rkey, rkey))
		var at_cap := GameState.storage_caps.has(rkey) and owned >= cap

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		XianxiaTheme.apply_panel_variant(card, "card")

		var m_box := MarginContainer.new()
		m_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_box.add_theme_constant_override("margin_left", 6)
		m_box.add_theme_constant_override("margin_top", 4)
		m_box.add_theme_constant_override("margin_right", 6)
		m_box.add_theme_constant_override("margin_bottom", 4)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 4)

		var lbl_name := Label.new()
		lbl_name.custom_minimum_size = Vector2(90, 0)
		lbl_name.clip_text = true
		lbl_name.text = "%s 余%d" % [rname, int(owned)]
		lbl_name.add_theme_font_size_override("font_size", 11)
		lbl_name.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
		row.add_child(lbl_name)

		var trend := ""
		var pcol := XianxiaTheme.TEXT_SECONDARY
		if mult > 1.05:
			trend = "%.2fx↑" % mult
			pcol = XianxiaTheme.GOLD_BRIGHT
		elif mult < 0.95:
			trend = "%.2fx↓" % mult
			pcol = XianxiaTheme.JADE
		var lbl_price := Label.new()
		lbl_price.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_price.clip_text = true
		lbl_price.text = "%s卖%.1f/买%.1f" % [trend, sell_p, buy_p]
		lbl_price.add_theme_font_size_override("font_size", 11)
		lbl_price.add_theme_color_override("font_color", pcol)
		row.add_child(lbl_price)

		var btn_buy := Button.new()
		btn_buy.name = "BtnMarketBuy1_" + rkey
		btn_buy.custom_minimum_size = Vector2(40, 22)
		btn_buy.add_theme_font_size_override("font_size", 10)
		btn_buy.text = "满仓" if at_cap else "买1"
		btn_buy.disabled = at_cap or (silver < buy_p)
		if at_cap:
			btn_buy.tooltip_text = "【%s】已达库容上限（%d/%d），请先建/升星仓库再购入！" % [rname, int(owned), int(cap)]
		XianxiaTheme.apply_compact_button_variant(btn_buy, "slate")
		var rk_b: String = rkey
		var rname_b: String = rname
		var buy_pb := buy_p
		btn_buy.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var res: Variant = GameState.trade_market_resource(rk_b, -1)
			_handle_action_result(
				res,
				"坊市买入【%s×1】，花费 %.1f 银两。" % [rname_b, buy_pb],
				"买入失败：银两不足或【%s】已满仓。" % rname_b
			)
			_queue_refresh()
		)
		row.add_child(btn_buy)

		var btn_sell1 := Button.new()
		btn_sell1.name = "BtnMarketSell1_" + rkey
		btn_sell1.custom_minimum_size = Vector2(40, 22)
		btn_sell1.add_theme_font_size_override("font_size", 10)
		btn_sell1.text = "卖1"
		btn_sell1.disabled = owned < 1.0
		XianxiaTheme.apply_compact_button_variant(btn_sell1, "gold" if (mult >= 1.2 and owned >= 1.0) else "slate")
		var rk_s1: String = rkey
		var rname_s1: String = rname
		var sell_p1 := sell_p
		btn_sell1.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var res: Variant = GameState.trade_market_resource(rk_s1, 1)
			_handle_action_result(
				res,
				"坊市售出【%s×1】，入账 %.1f 银两（可用银两 %.1f）。" % [rname_s1, sell_p1, float(GameState.resources.get("silver", 0.0))],
				"售出受阻：库存不足或银两已达金库上限。"
			)
			_queue_refresh()
		)
		row.add_child(btn_sell1)

		var btn_sell5 := Button.new()
		btn_sell5.name = "BtnMarketSell5_" + rkey
		btn_sell5.custom_minimum_size = Vector2(40, 22)
		btn_sell5.add_theme_font_size_override("font_size", 10)
		btn_sell5.text = "卖5"
		btn_sell5.disabled = owned < 5.0
		XianxiaTheme.apply_compact_button_variant(btn_sell5, "jade" if (mult >= 1.2 and owned >= 5.0) else "slate")
		var rk_s5: String = rkey
		var rname_s5: String = rname
		var sell_p5 := sell_p * 5.0
		btn_sell5.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var res: Variant = GameState.trade_market_resource(rk_s5, 5)
			_handle_action_result(
				res,
				"坊市售出【%s×5】，入账 %.1f 银两（可用银两 %.1f）。" % [rname_s5, sell_p5, float(GameState.resources.get("silver", 0.0))],
				"售出受阻：库存不足或银两已达金库上限。"
			)
			_queue_refresh()
		)
		row.add_child(btn_sell5)

		m_box.add_child(row)
		card.add_child(m_box)
		_market_grid.add_child(card)


func _format_dict_cost(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for k in cost.keys():
		parts.append("%s×%d" % [String(RES_NAMES.get(String(k), String(k))), int(cost[k])])
	return " ".join(parts)
