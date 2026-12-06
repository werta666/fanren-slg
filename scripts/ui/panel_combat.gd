extends PanelContainer

## 斗法与宗门绝学面板 (PanelCombat) - 4+1秘境出征、实时双层战况条、可释放宗门绝学

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")
const CombatTraitsDataScript := preload("res://scripts/data/combat_traits_data.gd")
const ManualVfxData := preload("res://scripts/data/manual_vfx_data.gd")

@onready var _upper_box: PanelContainer = $Margin/VBox/BodySplit/BattlePane/UpperBox
@onready var _lower_box: PanelContainer = $Margin/VBox/BodySplit/BattlePane/LowerBox
@onready var _skills_box: PanelContainer = $Margin/VBox/BodySplit/BattlePane/SkillsBox
@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseCombat
@onready var _lbl_power_summary: Label = $Margin/VBox/Header/LblPowerSummary
@onready var _opt_squad: OptionButton = $Margin/VBox/SquadBar/OptActiveSquad
@onready var _btn_select_squad: Button = $Margin/VBox/SquadBar/BtnSelectSquadMap
@onready var _btn_bind_squad: Button = $Margin/VBox/SquadBar/BtnBindSquadMap
@onready var _lbl_squad_members: Label = $Margin/VBox/SquadBar/LblSquadMembers
@onready var _sites_vbox: VBoxContainer = $Margin/VBox/BodySplit/SitesScroll/SitesVBox

@onready var _lbl_battle_title: Label = $Margin/VBox/BodySplit/BattlePane/LblBattleTitle
@onready var _prodigy_hp_bar: ProgressBar = $Margin/VBox/BodySplit/BattlePane/UpperBox/UpperVBox/ProdigyHpBar
@onready var _lbl_prodigy_info: Label = $Margin/VBox/BodySplit/BattlePane/UpperBox/UpperVBox/LblProdigyInfo
@onready var _lbl_prodigy_hp: Label = $Margin/VBox/BodySplit/BattlePane/UpperBox/UpperVBox/LblProdigyHp
@onready var _lbl_enemy_hp: Label = $Margin/VBox/BodySplit/BattlePane/UpperBox/UpperVBox/LblEnemyHp
@onready var _enemy_hp_bar: ProgressBar = $Margin/VBox/BodySplit/BattlePane/UpperBox/UpperVBox/EnemyHpBar
@onready var _squad_morale_bar: ProgressBar = $Margin/VBox/BodySplit/BattlePane/LowerBox/LowerVBox/SquadMoraleBar
@onready var _lbl_supply_status: Label = $Margin/VBox/BodySplit/BattlePane/LowerBox/LowerVBox/LblSupplyStatus
@onready var _lbl_no_skills: Label = $Margin/VBox/BodySplit/BattlePane/SkillsBox/SkillsVBox/LblNoSkills
@onready var _skills_flow: HFlowContainer = $Margin/VBox/BodySplit/BattlePane/SkillsBox/SkillsVBox/SkillsFlow

var _live_prodigy_hp: float = 100.0
var _live_prodigy_mp: float = 100.0
var _live_squad_hp: float = 100.0
var _live_enemy_hp: float = 0.0
var _live_site_name: String = "宗门待命"
var _live_status_text: String = "选择左侧秘境即可点将出征"
var _supply_warning: bool = false
var _active_exp_box: PanelContainer = null
var _active_exp_vbox: VBoxContainer = null
var _live_snap: Dictionary = {}
var _lbl_trait_badge: Label = null
var _lbl_prodigy_mp: Label = null
var _prodigy_mp_bar: ProgressBar = null
var _lbl_manual_vfx: Label = null
var _charge_box: HBoxContainer = null
var _lbl_charge_warn: Label = null
var _charge_bar: ProgressBar = null
var _btn_interrupt: Button = null


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "scroll")
	XianxiaTheme.apply_panel_variant(_upper_box, "card")
	XianxiaTheme.apply_panel_variant(_lower_box, "card")
	XianxiaTheme.apply_panel_variant(_skills_box, "card")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	XianxiaTheme.apply_bar_variant(_prodigy_hp_bar, "jade")
	XianxiaTheme.apply_bar_variant(_enemy_hp_bar, "cinnabar")
	XianxiaTheme.apply_bar_variant(_squad_morale_bar, "gold")
	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			visible = false
		)
	GameState.resources_changed.connect(func(_r: Dictionary) -> void:
		if visible:
			_refresh_battle_bars()
	)
	if _opt_squad:
		_opt_squad.item_selected.connect(func(idx: int) -> void:
			GameState.active_squad_id = _opt_squad.get_item_id(idx)
			_refresh_squad_bar()
		)
	if _btn_select_squad:
		XianxiaTheme.apply_compact_button_variant(_btn_select_squad, "jade")
		_btn_select_squad.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var wm := get_tree().root.find_child("WorldScene", true, false)
			if wm and wm.has_method("select_squad_units") and GameState.active_squad_id >= 0:
				var cnt := int(wm.call("select_squad_units", GameState.active_squad_id))
				if cnt > 0:
					visible = false
		)
	if _btn_bind_squad:
		XianxiaTheme.apply_compact_button_variant(_btn_bind_squad, "gold")
		_btn_bind_squad.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var wm := get_tree().root.find_child("WorldScene", true, false)
			if wm and wm.has_method("bind_selected_units_to_squad") and GameState.active_squad_id >= 0:
				wm.call("bind_selected_units_to_squad", GameState.active_squad_id)
				_refresh_squad_bar()
		)
	GameState.squads_changed.connect(func(_sq: Array) -> void:
		if visible:
			_refresh_squad_bar()
	)
	GameState.deck_changed.connect(func(_o: Array, _e: Array, _s: Dictionary) -> void:
		if visible:
			_refresh_skills()
	)
	GameState.combat_requested.connect(func(_sid: String, site_data: Dictionary) -> void:
		_live_site_name = site_data.get("name", _sid)
		_live_prodigy_hp = 100.0
		_live_squad_hp = float(GameState.resources.get("morale", 80.0))
		_live_enemy_hp = 100.0
		_live_status_text = "正在激战【%s】！" % _live_site_name
		_supply_warning = false
		if visible:
			_refresh_battle_bars()
	)
	GameState.combat_supply_tick.connect(func(ok: bool, _consumed: Dictionary) -> void:
		_supply_warning = not ok
		if not ok:
			_live_status_text = "[警告] 断丹缺符！下层战阵士气动摇！"
		if visible:
			_refresh_battle_bars()
	)
	GameState.combat_finished.connect(func(site_id: String, victory: bool, _rewards: Dictionary) -> void:
		var s := GameData.get_wild_site(site_id)
		_live_site_name = s.get("name", site_id)
		_live_enemy_hp = 0.0 if victory else 35.0
		_live_status_text = ("凯旋大捷！攻克【%s】" if victory else "撤军休整：【%s】失利") % _live_site_name
		if visible:
			refresh()
	)
	_build_active_expeditions_box()
	_build_trait_and_charge_ui()
	if GameState.has_signal("expeditions_changed"):
		GameState.connect("expeditions_changed", func(_list: Array) -> void:
			if visible:
				_refresh_active_expeditions()
		)
	refresh()


func _process(_delta: float) -> void:
	if not visible:
		return
	var ctrl := get_tree().get_first_node_in_group("combat_controller")
	if ctrl and ctrl.has_method("get_combat_snapshot"):
		var snap: Dictionary = ctrl.call("get_combat_snapshot")
		if bool(snap.get("active", false)):
			_live_snap = snap
			_live_prodigy_hp = float(snap.get("prodigy_hp_pct", _live_prodigy_hp))
			_live_prodigy_mp = float(snap.get("prodigy_mp_pct", _live_prodigy_mp))
			_live_squad_hp = float(snap.get("squad_hp_pct", _live_squad_hp))
			_live_enemy_hp = float(snap.get("enemy_hp_pct", _live_enemy_hp))
			_live_site_name = String(snap.get("site_name", _live_site_name))
			_live_status_text = String(snap.get("status_text", _live_status_text))
			_refresh_battle_bars()
		elif not _live_snap.is_empty():
			_live_snap = {}
			_refresh_battle_bars()


func set_live_battle_state(prodigy_hp_pct: float, squad_hp_pct: float, enemy_hp_pct: float, site_name: String, status_text: String) -> void:
	_live_prodigy_hp = clampf(prodigy_hp_pct, 0.0, 100.0)
	_live_squad_hp = clampf(squad_hp_pct, 0.0, 100.0)
	_live_enemy_hp = clampf(enemy_hp_pct, 0.0, 100.0)
	_live_site_name = site_name
	_live_status_text = status_text
	if visible:
		_refresh_battle_bars()


func refresh() -> void:
	_refresh_squad_bar()
	_refresh_sites()
	_refresh_active_expeditions()
	_refresh_battle_bars()
	_refresh_skills()


func _build_trait_and_charge_ui() -> void:
	var upper_vbox: VBoxContainer = _upper_box.get_node_or_null("UpperVBox") as VBoxContainer if _upper_box else null
	if upper_vbox == null:
		return
	_lbl_trait_badge = Label.new()
	_lbl_trait_badge.name = "LblProdigyTrait"
	_lbl_trait_badge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_trait_badge.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	_lbl_trait_badge.add_theme_font_size_override("font_size", 11)
	upper_vbox.add_child(_lbl_trait_badge)
	if _lbl_prodigy_info and _lbl_prodigy_info.get_parent() == upper_vbox:
		upper_vbox.move_child(_lbl_trait_badge, _lbl_prodigy_info.get_index() + 1)

	_lbl_manual_vfx = Label.new()
	_lbl_manual_vfx.name = "LblManualVfxStatus"
	_lbl_manual_vfx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_manual_vfx.add_theme_color_override("font_color", XianxiaTheme.AZURE)
	_lbl_manual_vfx.add_theme_font_size_override("font_size", 11)
	upper_vbox.add_child(_lbl_manual_vfx)
	upper_vbox.move_child(_lbl_manual_vfx, _lbl_trait_badge.get_index() + 1)

	_lbl_prodigy_mp = Label.new()
	_lbl_prodigy_mp.name = "LblProdigyMp"
	_lbl_prodigy_mp.text = "天骄灵力：100%"
	_lbl_prodigy_mp.add_theme_color_override("font_color", XianxiaTheme.AZURE)
	_lbl_prodigy_mp.add_theme_font_size_override("font_size", 11)
	upper_vbox.add_child(_lbl_prodigy_mp)

	_prodigy_mp_bar = ProgressBar.new()
	_prodigy_mp_bar.name = "ProdigyMpBar"
	_prodigy_mp_bar.custom_minimum_size = Vector2(0, 10)
	_prodigy_mp_bar.show_percentage = false
	_prodigy_mp_bar.value = 100.0
	XianxiaTheme.apply_bar_variant(_prodigy_mp_bar, "jade")
	upper_vbox.add_child(_prodigy_mp_bar)
	if _prodigy_hp_bar and _prodigy_hp_bar.get_parent() == upper_vbox:
		upper_vbox.move_child(_lbl_prodigy_mp, _prodigy_hp_bar.get_index() + 1)
		upper_vbox.move_child(_prodigy_mp_bar, _lbl_prodigy_mp.get_index() + 1)

	_charge_box = HBoxContainer.new()
	_charge_box.name = "BossChargeBox"
	_charge_box.visible = false
	_charge_box.add_theme_constant_override("separation", 6)

	_lbl_charge_warn = Label.new()
	_lbl_charge_warn.text = "⚠ 首领蓄力中"
	_lbl_charge_warn.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
	_lbl_charge_warn.add_theme_font_size_override("font_size", 11)
	_charge_box.add_child(_lbl_charge_warn)

	_charge_bar = ProgressBar.new()
	_charge_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_charge_bar.custom_minimum_size = Vector2(80, 12)
	_charge_bar.show_percentage = false
	XianxiaTheme.apply_bar_variant(_charge_bar, "cinnabar")
	_charge_box.add_child(_charge_bar)

	_btn_interrupt = Button.new()
	_btn_interrupt.name = "BtnInterruptBoss"
	_btn_interrupt.text = "破招切入"
	_btn_interrupt.custom_minimum_size = Vector2(78, 24)
	XianxiaTheme.apply_compact_button_variant(_btn_interrupt, "gold")
	_btn_interrupt.pressed.connect(func() -> void:
		var ctrl := get_tree().get_first_node_in_group("combat_controller")
		if ctrl and ctrl.has_method("set_prodigy_snipe_boss"):
			ctrl.call("set_prodigy_snipe_boss", true)
	)
	_charge_box.add_child(_btn_interrupt)
	upper_vbox.add_child(_charge_box)


func _build_active_expeditions_box() -> void:
	var battle_pane := _upper_box.get_parent() if _upper_box else null
	if battle_pane == null:
		return
	_active_exp_box = PanelContainer.new()
	_active_exp_box.name = "ActiveExpeditionsBox"
	_active_exp_box.visible = false
	XianxiaTheme.apply_panel_variant(_active_exp_box, "card")
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_bottom", 4)
	_active_exp_vbox = VBoxContainer.new()
	_active_exp_vbox.name = "ActiveExpeditionsVBox"
	_active_exp_vbox.add_theme_constant_override("separation", 4)
	margin.add_child(_active_exp_vbox)
	_active_exp_box.add_child(margin)
	battle_pane.add_child(_active_exp_box)
	if _lbl_battle_title and _lbl_battle_title.get_parent() == battle_pane:
		battle_pane.move_child(_active_exp_box, _lbl_battle_title.get_index() + 1)


func _refresh_active_expeditions() -> void:
	if _active_exp_box == null or _active_exp_vbox == null:
		return
	for c in _active_exp_vbox.get_children():
		_active_exp_vbox.remove_child(c)
		c.queue_free()

	var exps: Array = GameState.get("active_expeditions") if GameState.get("active_expeditions") != null else []
	_active_exp_box.visible = not exps.is_empty()
	if exps.is_empty():
		return

	var hdr := Label.new()
	hdr.text = "【正在远征队列 (%d)】" % exps.size()
	hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	hdr.add_theme_font_size_override("font_size", 12)
	_active_exp_vbox.add_child(hdr)

	for ex_v in exps:
		var ex: Dictionary = ex_v
		var total_d := maxi(1, int(ex.get("total_days", 30)))
		var left_d := maxi(0, int(ex.get("days_left", 0)))
		var pct := clampf(float(total_d - left_d) / float(total_d) * 100.0, 0.0, 100.0)
		var m_names: Array[String] = []
		for muid in ex.get("member_uids", []):
			var r := GameState.get_resident(int(muid))
			if not r.is_empty():
				m_names.append(String(r.get("name", "")))
		var row_vb := VBoxContainer.new()
		row_vb.add_theme_constant_override("separation", 2)

		var top_lbl := Label.new()
		top_lbl.text = "%s [%s] · 剩余 %d / %d 日 · 出征(%s)" % [
			String(ex.get("site_name", "秘境")), String(ex.get("squad_name", "战营")),
			left_d, total_d, "、".join(m_names) if not m_names.is_empty() else "散修义从"
		]
		top_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top_lbl.add_theme_color_override("font_color", XianxiaTheme.TEXT_PRIMARY)
		top_lbl.add_theme_font_size_override("font_size", 11)
		row_vb.add_child(top_lbl)

		var bar := ProgressBar.new()
		bar.custom_minimum_size = Vector2(0, 8)
		bar.show_percentage = false
		bar.value = pct
		XianxiaTheme.apply_bar_variant(bar, "gold")
		row_vb.add_child(bar)

		var elog: Array = ex.get("events_log", [])
		if not elog.is_empty():
			var log_lbl := Label.new()
			log_lbl.text = "途中最新：" + String(elog[elog.size() - 1])
			log_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			log_lbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
			log_lbl.add_theme_font_size_override("font_size", 10)
			row_vb.add_child(log_lbl)

		_active_exp_vbox.add_child(row_vb)

func _refresh_squad_bar() -> void:
	if _opt_squad == null:
		return
	_opt_squad.clear()
	_opt_squad.add_item("全军出击（全宗战阵）", -1)
	var sel_idx := 0
	for sq in GameState.military_squads:
		var sid := int(sq.get("id", -1))
		var sinfo := GameState.get_squad_summary(sid)
		_opt_squad.add_item("%s (%d人 · %.0f)" % [String(sinfo.get("name", "战营")), int(sinfo.get("count", 0)), float(sinfo.get("power", 0.0))], sid)
		if sid == GameState.active_squad_id:
			sel_idx = _opt_squad.item_count - 1
	_opt_squad.select(sel_idx)
	var cur_id := GameState.active_squad_id
	if _btn_select_squad:
		_btn_select_squad.disabled = cur_id < 0
	if _btn_bind_squad:
		_btn_bind_squad.disabled = cur_id < 0
	if _lbl_squad_members:
		if cur_id < 0:
			_lbl_squad_members.text = "当前：全军出击模式（可切至第1~4营后在大地图框选修士编入）"
		else:
			var info := GameState.get_squad_summary(cur_id)
			var names: Array[String] = []
			for m_uid in info.get("member_uids", []):
				var r := GameState.get_resident(int(m_uid))
				if not r.is_empty():
					names.append(String(r.name))
			_lbl_squad_members.text = "成员(%d · 战力%.0f)：%s" % [int(info.get("count", 0)), float(info.get("power", 0.0)), "、".join(names) if not names.is_empty() else "暂无绑定（请先在大地图选中修士点左钮编入）"]


func _refresh_sites() -> void:
	if _sites_vbox == null:
		return
	for c in _sites_vbox.get_children():
		c.queue_free()

	var site_ids: Array[String] = ["sword_tomb", "beast_pool", "blood_ruin", "ghost_field", "immortal_road_gate"]
	for sid in site_ids:
		var site := GameData.get_wild_site(sid)
		if site.is_empty():
			continue
		var cleared: bool = GameState.cleared_sites.has(sid)
		var is_final: bool = (sid == "immortal_road_gate")
		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)

		var top := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = ("%s%s" % [site.get("name", ""), " [已清剿]" if cleared else ""])
		lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if is_final else (XianxiaTheme.JADE if cleared else XianxiaTheme.TEXT_PRIMARY))
		lbl.add_theme_font_size_override("font_size", 14)
		top.add_child(lbl)

		var rec := Label.new()
		rec.text = "推荐战力 %d" % int(site.get("recommended_power", 0))
		rec.add_theme_color_override("font_color", XianxiaTheme.DEMON_ORANGE)
		rec.add_theme_font_size_override("font_size", 12)
		top.add_child(rec)
		vb.add_child(top)

		var desc := Label.new()
		desc.text = "守敌：%s\n%s" % [site.get("guardian", ""), site.get("desc", "")]
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
		desc.add_theme_font_size_override("font_size", 11)
		vb.add_child(desc)

		var btn := Button.new()
		btn.name = "BtnExpedition_" + sid
		btn.custom_minimum_size = Vector2(0, 32)
		btn.text = "再次清剿" if cleared else ("终局出征成仙路" if is_final else "秘境点将出征")
		XianxiaTheme.apply_button_variant(btn, "gold" if is_final else ("jade" if cleared else "slate"))
		XianxiaTheme.set_btn_icon(btn, "ui_tab_combat")
		btn.pressed.connect(func() -> void:
			GameState.request_expedition(sid, GameState.active_squad_id)
		)
		vb.add_child(btn)

		card.add_child(vb)
		_sites_vbox.add_child(card)

	# Ancient Lost Sect Caves (v7)
	var ancient_caves := GameData.get_ancient_cave_biomes()
	if not ancient_caves.is_empty():
		var hdr := Label.new()
		hdr.text = "【远古失落宗门遗址】"
		hdr.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		hdr.add_theme_font_size_override("font_size", 13)
		_sites_vbox.add_child(hdr)

		var team_uids: Array = []
		if GameState.active_squad_id >= 0:
			var sq_info: Dictionary = GameState.get_squad_info(GameState.active_squad_id)
			team_uids = sq_info.get("member_uids", []).duplicate()
		if team_uids.is_empty():
			var best_p := GameState.get_best_prodigy()
			if not best_p.is_empty():
				team_uids.append(int(best_p.get("uid", -1)))
		var all_manuals := GameState.get_all_manuals()

		for ac in ancient_caves:
			var bid := String(ac.get("id", ""))
			var min_order := int(ac.get("min_realm_order", 4))
			var min_team := int(ac.get("min_team_size", 2))
			var sect_name := String(ac.get("ancient_sect_name", ac.get("name", "远古遗址")))
			var gate := GameState.check_ancient_cave_entry(ac, team_uids)
			var gate_ok := bool(gate.get("ok", false))

			var req_realm_name := "高阶"
			for rid in GameData.REALM_ORDER:
				var rcfg := GameData.get_realm(rid)
				if int(rcfg.get("order", 0)) == min_order:
					req_realm_name = String(rcfg.get("name", rid))
					break

			var pool_names: Array[String] = []
			for raw_mid in ac.get("reward_manual_pool", []):
				var mid := String(raw_mid)
				var md: Dictionary = all_manuals.get(mid, {})
				if not md.is_empty():
					pool_names.append("[%s]%s" % [String(md.get("grade", "")), String(md.get("name", mid))])
				else:
					pool_names.append(mid)
				if pool_names.size() >= 3:
					break

			var acard := PanelContainer.new()
			XianxiaTheme.apply_panel_variant(acard, "card")
			var avb := VBoxContainer.new()
			avb.add_theme_constant_override("separation", 3)

			var atop := HBoxContainer.new()
			var albl := Label.new()
			albl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			albl.text = "%s · %s" % [String(ac.get("name", bid)), sect_name]
			albl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
			albl.add_theme_font_size_override("font_size", 13)
			atop.add_child(albl)

			var agl := Label.new()
			agl.text = "准入达标" if gate_ok else "禁制未达"
			agl.add_theme_color_override("font_color", XianxiaTheme.JADE if gate_ok else XianxiaTheme.CINNABAR)
			agl.add_theme_font_size_override("font_size", 11)
			atop.add_child(agl)
			avb.add_child(atop)

			var adesc := Label.new()
			adesc.text = "门槛：%s以上 · 至少%d人结阵（当前%d人）\n秘藏功法预览：%s" % [
				req_realm_name, min_team, team_uids.size(), "、".join(pool_names) if not pool_names.is_empty() else "失传古经"
			]
			adesc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			adesc.add_theme_color_override("font_color", XianxiaTheme.TEXT_SECONDARY)
			adesc.add_theme_font_size_override("font_size", 11)
			avb.add_child(adesc)

			if not gate_ok:
				var areason := Label.new()
				areason.text = String(gate.get("reason", ""))
				areason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				areason.add_theme_color_override("font_color", XianxiaTheme.CINNABAR)
				areason.add_theme_font_size_override("font_size", 10)
				avb.add_child(areason)

			acard.add_child(avb)
			_sites_vbox.add_child(acard)


func _refresh_battle_bars() -> void:
	var pwr := GameState.get_world_combat_power()
	if _lbl_power_summary:
		_lbl_power_summary.text = "战阵 %d + 天骄 %d = 宗门总战力 %d" % [
			int(pwr.get("squad_power", 0)),
			int(pwr.get("prodigy_power", 0)),
			int(pwr.get("total_power", 0)),
		]

	if _lbl_battle_title:
		_lbl_battle_title.text = "双层战况：%s · %s" % [_live_site_name, _live_status_text]

	var best := GameState.get_best_prodigy()
	if _lbl_prodigy_info:
		if best.is_empty():
			_lbl_prodigy_info.text = "上层护宗天骄：暂由外门执剑长老代战（建议前往【收徒鉴苗】招募天骄）"
		else:
			var eval: Dictionary = best.get("evaluation", {})
			var realm_name: String = GameData.REALMS.get(best.get("realm", "qi"), {}).get("name", "")
			var leap_txt := " [越阶逆伐]" if bool(eval.get("can_leap", false)) else ""
			_lbl_prodigy_info.text = "上层天骄：%s (%s · 战力 %d%s)" % [best.get("name", ""), realm_name, int(eval.get("power", 0)), leap_txt]

	if _lbl_trait_badge:
		if bool(_live_snap.get("active", false)) and not String(_live_snap.get("trait_name", "")).is_empty():
			var t_name: String = String(_live_snap.get("trait_name", ""))
			var t_stacks: int = int(_live_snap.get("trait_stacks", 0))
			var t_desc: String = String(_live_snap.get("trait_desc", ""))
			var st_txt: String = " · %d层" % t_stacks if t_stacks > 0 else ""
			_lbl_trait_badge.text = "流派特性：【%s%s】%s" % [t_name, st_txt, t_desc]
			_lbl_trait_badge.add_theme_color_override("font_color", XianxiaTheme.ink_safe(Color(String(_live_snap.get("trait_color", "#f0cc7a")))))
		else:
			var t_cfg: Dictionary = CombatTraitsDataScript.get_trait_for_resident(best)
			_lbl_trait_badge.text = "流派特性：【%s】%s" % [String(t_cfg.get("name", "")), String(t_cfg.get("desc", ""))]
			_lbl_trait_badge.add_theme_color_override("font_color", XianxiaTheme.ink_safe(Color(String(t_cfg.get("color", "#f0cc7a")))))

	if _charge_box:
		var is_charging: bool = bool(_live_snap.get("active", false)) and bool(_live_snap.get("boss_charging", false))
		_charge_box.visible = is_charging
		if is_charging:
			if _lbl_charge_warn:
				_lbl_charge_warn.text = "⚠ 蓄力【%s】" % String(_live_snap.get("boss_charge_skill", "绝杀"))
			if _charge_bar:
				_charge_bar.value = float(_live_snap.get("boss_charge_pct", 0.0))

	if _prodigy_hp_bar:
		_prodigy_hp_bar.value = _live_prodigy_hp
	if _lbl_prodigy_hp:
		_lbl_prodigy_hp.text = "上层天骄血量：%.0f%%" % _live_prodigy_hp
	var r_stats := GameState.get_unit_realm_stats(best) if not best.is_empty() else {}
	var max_mp := float(r_stats.get("max_mp", 0.0))
	var mp_regen := float(r_stats.get("mp_regen", 0.0))
	var form_label := String(r_stats.get("form_label", ""))
	if _prodigy_mp_bar:
		_prodigy_mp_bar.value = _live_prodigy_mp if bool(_live_snap.get("active", false)) else (100.0 if max_mp > 0.0 else 0.0)
	if _lbl_prodigy_mp:
		if bool(_live_snap.get("active", false)):
			_lbl_prodigy_mp.text = "天骄灵力：%.0f / %.0f (%.0f%% · +%.1f/s)" % [
				float(_live_snap.get("prodigy_mp", 0.0)),
				float(_live_snap.get("prodigy_max_mp", max_mp)),
				_live_prodigy_mp,
				mp_regen,
			]
		else:
			_lbl_prodigy_mp.text = "天骄灵力上限：%.0f (+%.1f/s)" % [max_mp, mp_regen]
	if _lbl_manual_vfx:
		var m_dict: Dictionary = r_stats.get("manual_dict", {})
		if m_dict.is_empty():
			_lbl_manual_vfx.text = "主修功法特效：未装备功法" + ((" · 法相:%s" % form_label) if not form_label.is_empty() else "")
		else:
			var vfx_res := ManualVfxData.resolve_vfx(m_dict)
			_lbl_manual_vfx.text = "功法特效：[%s]%s · %s (%s)%s" % [
				String(m_dict.get("grade", "")),
				String(m_dict.get("name", "")),
				String(vfx_res.get("vfx_id", "")),
				"定制" if bool(vfx_res.get("is_custom", false)) else "模板",
				(" · 法相:%s" % form_label) if not form_label.is_empty() else "",
			]
	if _enemy_hp_bar:
		_enemy_hp_bar.value = _live_enemy_hp
	if _lbl_enemy_hp:
		_lbl_enemy_hp.text = "敌方首领/阵眼血量：%.0f%%" % _live_enemy_hp
	if _squad_morale_bar:
		_squad_morale_bar.value = _live_squad_hp if _live_enemy_hp > 0.0 else float(GameState.resources.get("morale", 78.0))

	if _lbl_supply_status:
		var r := GameState.resources
		var warn := " [断丹警告!]" if _supply_warning or int(r.get("pill", 0)) < 3 else ""
		_lbl_supply_status.text = "下层后勤：回元丹 %d | 金刚符 %d | 天雷符 %d | 士气 %.0f%%%s" % [
			int(r.get("pill", 0)),
			int(r.get("talisman_guard", 0)),
			int(r.get("talisman_thunder", 0)),
			float(r.get("morale", 0)),
			warn,
		]
		_lbl_supply_status.add_theme_color_override("font_color", XianxiaTheme.CINNABAR if not warn.is_empty() else XianxiaTheme.JADE)


func _refresh_skills() -> void:
	if _skills_flow == null:
		return
	for c in _skills_flow.get_children():
		c.queue_free()

	var skills := GameState.get_active_sect_skills()
	if _lbl_no_skills:
		_lbl_no_skills.visible = skills.is_empty()
	_skills_flow.visible = not skills.is_empty()
	if skills.is_empty():
		return

	for s in skills:
		var sid: String = s.get("skill_id", "")
		var sname: String = s.get("skill_name", "")
		var btn := Button.new()
		btn.name = "BtnSkill_" + sid
		btn.custom_minimum_size = Vector2(200, 34)
		btn.text = "%s (%s %d阶 · 25灵石)" % [sname, s.get("dao", ""), int(s.get("tier", 2))]
		btn.tooltip_text = String(s.get("desc", ""))
		XianxiaTheme.apply_button_variant(btn, "gold")
		XianxiaTheme.set_btn_icon(btn, "ui_icon_fast")
		btn.pressed.connect(func() -> void:
			GameState.cast_sect_skill(sid)
		)
		_skills_flow.add_child(btn)
