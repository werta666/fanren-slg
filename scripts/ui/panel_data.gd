extends PanelContainer

## 文明6式全局数据总览面板 (PanelData) - 以城镇为中心展示建筑、兵力编组与人员资源调动

const XianxiaTheme := preload("res://assets/themes/xianxia_theme.gd")

@onready var _btn_close: Button = $Margin/VBox/Header/BtnCloseData
@onready var _lbl_summary: Label = $Margin/VBox/Header/LblDataSummary
@onready var _btn_tab_towns: Button = $Margin/VBox/SubTabs/BtnTabTowns
@onready var _btn_tab_army: Button = $Margin/VBox/SubTabs/BtnTabArmy
@onready var _btn_tab_labor: Button = $Margin/VBox/SubTabs/BtnTabLabor
@onready var _body_vbox: VBoxContainer = $Margin/VBox/Scroll/BodyVBox

var _cur_tab: String = "towns"
var _world_map: Node = null
var _refresh_queued: bool = false
var _selected_labor_uids: Dictionary = {}


func _ready() -> void:
	theme = XianxiaTheme.create_theme()
	XianxiaTheme.apply_panel_variant(self, "lacquer")
	XianxiaTheme.apply_button_variant(_btn_close, "cinnabar")
	if _btn_close:
		_btn_close.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			call_deferred("set_visible", false)
		)
	if _btn_tab_towns:
		_btn_tab_towns.pressed.connect(func() -> void: _switch_tab("towns"))
	if _btn_tab_army:
		_btn_tab_army.pressed.connect(func() -> void: _switch_tab("army"))
	if _btn_tab_labor:
		_btn_tab_labor.pressed.connect(func() -> void: _switch_tab("labor"))

	for sig in ["buildings_changed", "residents_changed", "resources_changed", "squads_changed"]:
		if GameState.has_signal(sig):
			GameState.connect(sig, func(_a = null) -> void:
				if visible:
					_queue_refresh()
			)
	visible = false


func set_world_map(world_map: Node) -> void:
	_world_map = world_map


func _switch_tab(tab: String) -> void:
	AudioManager.play_sfx("ui_click")
	_cur_tab = tab
	refresh()


func _queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	call_deferred("_flush_refresh")


func _flush_refresh() -> void:
	while visible and is_inside_tree() and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		await get_tree().process_frame
	if not visible or not is_inside_tree():
		_refresh_queued = false
		return
	_refresh_queued = false
	refresh()


func refresh() -> void:
	var pwr := GameState.get_world_combat_power()
	if _lbl_summary:
		_lbl_summary.text = "城镇 %d 座 | 建筑 %d 栋 | 人口 %d/%d | 修士 %d | 总战力 %.0f" % [
			maxi(1, GameState.saved_bases.size()), GameState.buildings.size(),
			GameState.residents.size(), int(GameState.resources.get("pop_cap", 8)),
			GameState.disciples.size(), float(pwr.get("total_power", 0.0))
		]

	var tmap := {"towns": _btn_tab_towns, "army": _btn_tab_army, "labor": _btn_tab_labor}
	for k in tmap.keys():
		var b: Button = tmap[k]
		if b:
			XianxiaTheme.apply_compact_button_variant(b, "gold" if k == _cur_tab else "slate")

	if _body_vbox == null:
		return
	for c in _body_vbox.get_children():
		_body_vbox.remove_child(c)
		c.queue_free()

	match _cur_tab:
		"towns":
			_build_towns_view()
		"army":
			_build_army_view(pwr)
		"labor":
			_build_labor_view()


func _build_towns_view() -> void:
	var bases: Array = GameState.saved_bases if not GameState.saved_bases.is_empty() else [{"name": "主山门", "grid_pos": GameState.valley_center}]
	var groups: Dictionary = {}
	for i in range(bases.size()):
		groups[i] = []

	for b in GameState.buildings:
		var bgp: Vector2i = b.get("grid_pos", GameState.valley_center)
		var best_idx := 0
		var best_d := 999999.0
		for i in range(bases.size()):
			var d := bgp.distance_to(Vector2(bases[i].get("grid_pos", GameState.valley_center)))
			if d < best_d:
				best_d = d
				best_idx = i
		(groups[best_idx] as Array).append(b)

	for i in range(bases.size()):
		var base_d: Dictionary = bases[i]
		var blist: Array = groups[i]
		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 5)

		var head := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var gp: Vector2i = base_d.get("grid_pos", GameState.valley_center)
		lbl.text = "【城镇 · %s】[%d,%d] · 辖区建筑 %d 栋" % [String(base_d.get("name", "主山门")), gp.x, gp.y, blist.size()]
		lbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
		lbl.add_theme_font_size_override("font_size", 14)
		head.add_child(lbl)

		var btn_loc := Button.new()
		btn_loc.custom_minimum_size = Vector2(64, 24)
		btn_loc.text = "定位"
		XianxiaTheme.apply_compact_button_variant(btn_loc, "jade")
		var gp_copy := gp
		btn_loc.pressed.connect(func() -> void:
			if _world_map and _world_map.has_method("focus_grid"):
				_world_map.call("focus_grid", gp_copy)
				visible = false
		)
		head.add_child(btn_loc)
		vb.add_child(head)

		if blist.is_empty():
			var empty_l := Label.new()
			empty_l.text = "该城镇辖区暂未建造建筑。"
			empty_l.add_theme_color_override("font_color", XianxiaTheme.TEXT_MUTED)
			empty_l.add_theme_font_size_override("font_size", 11)
			vb.add_child(empty_l)
		else:
			var bgrid := GridContainer.new()
			bgrid.columns = 2
			bgrid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bgrid.add_theme_constant_override("h_separation", 8)
			bgrid.add_theme_constant_override("v_separation", 6)
			for b in blist:
				var buid := int(b.get("uid", -1))
				var bcard := PanelContainer.new()
				bcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				XianxiaTheme.apply_panel_variant(bcard, "card")
				var row := HBoxContainer.new()
				row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_theme_constant_override("separation", 6)
				var blbl := Label.new()
				blbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				blbl.clip_text = true
				var lvl := int(b.get("level", 1))
				var st_txt := "施工中" if bool(b.get("under_construction", false)) else "运转中"
				var cap := GameState.get_building_worker_capacity(b)
				var wcnt := (b.get("assigned_worker_uids", []) as Array).size()
				var w_txt := ("劳工 %d/%d" % [wcnt, cap]) if cap > 0 else "无需劳工"
				blbl.text = "%s (%d星·%s) | %s" % [String(b.get("name", "")), lvl, st_txt, w_txt]
				blbl.add_theme_font_size_override("font_size", 11)
				blbl.add_theme_color_override("font_color", XianxiaTheme.JADE if st_txt == "运转中" else XianxiaTheme.DEMON_ORANGE)
				row.add_child(blbl)

				if cap > 0 and wcnt < cap:
					var ba := Button.new()
					ba.custom_minimum_size = Vector2(52, 22)
					ba.add_theme_font_size_override("font_size", 10)
					ba.text = "+派工"
					XianxiaTheme.apply_compact_button_variant(ba, "jade")
					var buid_a := buid
					ba.pressed.connect(func() -> void:
						for r in GameState.residents:
							if int(r.get("assigned_building_uid", -1)) < 0 and String(r.get("realm", "mortal")) == "mortal" and String(r.get("health_state", "healthy")) == "healthy":
								GameState.assign_worker_to_building(int(r.get("uid", -1)), buid_a)
								break
						_queue_refresh()
					)
					row.add_child(ba)

				var bu := Button.new()
				bu.custom_minimum_size = Vector2(46, 22)
				bu.add_theme_font_size_override("font_size", 10)
				bu.text = "升星"
				bu.disabled = lvl >= 3 or bool(b.get("under_construction", false))
				XianxiaTheme.apply_compact_button_variant(bu, "gold" if not bu.disabled else "slate")
				var buid_u := buid
				bu.pressed.connect(func() -> void:
					GameState.upgrade_building(buid_u)
					_queue_refresh()
				)
				row.add_child(bu)

				var bf := Button.new()
				bf.custom_minimum_size = Vector2(46, 22)
				bf.add_theme_font_size_override("font_size", 10)
				bf.text = "定位"
				XianxiaTheme.apply_compact_button_variant(bf, "slate")
				var bpos: Vector2i = b.get("grid_pos", gp)
				bf.pressed.connect(func() -> void:
					if _world_map and _world_map.has_method("focus_grid"):
						_world_map.call("focus_grid", bpos)
						visible = false
				)
				row.add_child(bf)
				bcard.add_child(row)
				bgrid.add_child(bcard)
			vb.add_child(bgrid)

		card.add_child(vb)
		_body_vbox.add_child(card)


func _build_army_view(pwr: Dictionary) -> void:
	var sum_card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(sum_card, "card")
	var slbl := Label.new()
	slbl.text = "【宗门总兵力】战阵战力 %.0f + 天骄战力 %.0f = 总战力 %.0f" % [
		float(pwr.get("squad_power", 0.0)), float(pwr.get("prodigy_power", 0.0)), float(pwr.get("total_power", 0.0))
	]
	slbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	slbl.add_theme_font_size_override("font_size", 13)
	sum_card.add_child(slbl)
	_body_vbox.add_child(sum_card)

	for sq in GameState.military_squads:
		var sid := int(sq.get("id", 0))
		var info := GameState.get_squad_summary(sid)
		var card := PanelContainer.new()
		XianxiaTheme.apply_panel_variant(card, "card")
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var names: Array[String] = []
		for m_uid in info.get("member_uids", []):
			var r := GameState.get_resident(int(m_uid))
			if not r.is_empty():
				names.append(String(r.get("name", "无名")))
		lbl.text = "%s | 人数 %d | 战力 %.0f | 成员：%s" % [
			String(info.get("name", "战营")), int(info.get("count", 0)), float(info.get("power", 0.0)),
			"、".join(names) if not names.is_empty() else "暂无成员"
		]
		lbl.add_theme_font_size_override("font_size", 12)
		hb.add_child(lbl)

		var bsel := Button.new()
		bsel.custom_minimum_size = Vector2(88, 24)
		bsel.text = "大地图选中"
		bsel.disabled = int(info.get("count", 0)) <= 0
		XianxiaTheme.apply_compact_button_variant(bsel, "jade" if not bsel.disabled else "slate")
		var sid_c := sid
		bsel.pressed.connect(func() -> void:
			if _world_map and _world_map.has_method("select_squad_units"):
				_world_map.call("select_squad_units", sid_c)
				visible = false
		)
		hb.add_child(bsel)
		card.add_child(hb)
		_body_vbox.add_child(card)

	var cult_card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(cult_card, "card")
	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 4)
	var ch := Label.new()
	ch.text = "【全宗修士与炼体战力列表】"
	ch.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	ch.add_theme_font_size_override("font_size", 13)
	cvb.add_child(ch)

	for r in GameState.residents:
		var bt := int(r.get("body_tier", 0))
		if String(r.get("realm", "mortal")) == "mortal" and bt <= 0:
			continue
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var rname := String(GameData.get_realm(String(r.get("realm", "mortal"))).get("name", "凡人"))
		var r_eval: Dictionary = r.get("evaluation", {}) if r.get("evaluation") is Dictionary else {}
		var rpwr := int(r_eval.get("power", 25))
		var rl := Label.new()
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.add_theme_font_size_override("font_size", 11)
		rl.text = "%s (%s · 炼体T%d) | 战力 %d" % [String(r.get("name", "无名")), rname, bt, rpwr]
		row.add_child(rl)

		var ruid := int(r.get("uid", -1))
		for sq_i in range(GameState.military_squads.size()):
			var sq_d: Dictionary = GameState.military_squads[sq_i]
			var sq_id := int(sq_d.get("id", sq_i))
			var sb := Button.new()
			sb.custom_minimum_size = Vector2(44, 22)
			sb.add_theme_font_size_override("font_size", 10)
			sb.text = "%d营" % (sq_id + 1)
			var members_raw = sq_d.get("member_uids", [])
			var in_sq := (members_raw is Array) and (members_raw as Array).has(ruid)
			XianxiaTheme.apply_compact_button_variant(sb, "gold" if in_sq else "slate")
			var sq_copy := sq_id
			sb.pressed.connect(func() -> void:
				GameState.assign_resident_to_squad(ruid, sq_copy)
				_queue_refresh()
			)
			row.add_child(sb)
		cvb.add_child(row)
	cult_card.add_child(cvb)
	_body_vbox.add_child(cult_card)


func _build_labor_view() -> void:
	var res_card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(res_card, "card")
	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 4)
	var rh := Label.new()
	rh.text = "【全宗资源库容与定向人员调动】"
	rh.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	rh.add_theme_font_size_override("font_size", 13)
	rvb.add_child(rh)

	var cap_parts: Array[String] = []
	for rk in ["grain", "wood", "stone", "coal", "iron", "herb", "silver", "spirit_stone"]:
		cap_parts.append("%s %.0f/%.0f" % [GameData.get_res_cn(rk), float(GameState.resources.get(rk, 0.0)), float(GameState.storage_caps.get(rk, 999.0))])
	var clbl := Label.new()
	clbl.text = " | ".join(cap_parts)
	clbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	clbl.add_theme_color_override("font_color", XianxiaTheme.JADE)
	clbl.add_theme_font_size_override("font_size", 11)
	rvb.add_child(clbl)

	var picked_uids: Array = []
	for uid_k in _selected_labor_uids.keys():
		if bool(_selected_labor_uids[uid_k]):
			picked_uids.append(int(uid_k))
	var slbl := Label.new()
	slbl.text = "已选 %d 人（点击下方按钮只调动勾选门人）" % picked_uids.size() if not picked_uids.is_empty() else "未勾选人员：点击下方按钮将调动全体凡人"
	slbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if not picked_uids.is_empty() else XianxiaTheme.TEXT_MUTED)
	slbl.add_theme_font_size_override("font_size", 11)
	rvb.add_child(slbl)

	var qrow := HBoxContainer.new()
	qrow.add_theme_constant_override("separation", 4)
	for pair in [["balanced", "均衡自配"], ["wood", "调去伐木"], ["stone", "调去采石"], ["grain", "调去耕作"], ["coal", "调去采煤"], ["iron", "调去采铁"], ["herb", "调去采药"], ["stop", "停工待命"]]:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 24)
		b.add_theme_font_size_override("font_size", 10)
		b.text = String(pair[1])
		XianxiaTheme.apply_compact_button_variant(b, "cinnabar" if String(pair[0]) == "stop" else ("gold" if GameState.auto_job_priority == String(pair[0]) and picked_uids.is_empty() else "slate"))
		var pk := String(pair[0])
		b.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			var targets: Array = []
			for uk in _selected_labor_uids.keys():
				if bool(_selected_labor_uids[uk]):
					targets.append(int(uk))
			if _world_map and _world_map.has_method("dispatch_units_to_job"):
				_world_map.call("dispatch_units_to_job", pk, targets)
			elif _world_map and _world_map.has_method("quick_dispatch_mortals"):
				_world_map.call("quick_dispatch_mortals", pk)
			call_deferred("refresh")
		)
		qrow.add_child(b)
	rvb.add_child(qrow)
	res_card.add_child(rvb)
	_body_vbox.add_child(res_card)

	var act_card := PanelContainer.new()
	XianxiaTheme.apply_panel_variant(act_card, "card")
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 4)
	var summ := GameState.get_residents_activity_summary()
	var raw_items: Array = summ.get("items", [])
	var live_map: Dictionary = _world_map.call("get_unit_live_activity_map") if (_world_map and _world_map.has_method("get_unit_live_activity_map")) else {}
	var items: Array = []
	var live_idle := 0
	var live_work := 0
	for it_raw in raw_items:
		var it_copy: Dictionary = (it_raw as Dictionary).duplicate()
		var r_uid := int(it_copy.get("uid", -1))
		var stag := String(it_copy.get("state_tag", "idle"))
		if live_map.has(r_uid) and stag in ["idle", "working"]:
			var lm: Dictionary = live_map[r_uid]
			var u_idle := bool(lm.get("is_idle", true))
			var st_txt := String(lm.get("state_text", "待命"))
			if not u_idle:
				it_copy["state_tag"] = "working"
				it_copy["activity_text"] = st_txt
			elif stag == "idle":
				it_copy["activity_text"] = st_txt if st_txt != "待命" else "空闲待命"
		if String(it_copy.get("state_tag", "")) == "idle":
			live_idle += 1
		elif String(it_copy.get("state_tag", "")) == "working":
			live_work += 1
		items.append(it_copy)

	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 4)
	var ah := Label.new()
	ah.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ah.text = "【门人点选调动】空闲 %d · 忙碌 %d" % [live_idle, live_work]
	ah.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT)
	ah.add_theme_font_size_override("font_size", 13)
	head_row.add_child(ah)

	var filters: Array = [["all", "全选"], ["none", "清空"], ["idle", "选空闲"], ["mortal", "选凡人"]]
	if GameState.current_era >= 2:
		filters.append(["cult", "选修士"])
	for fpair in filters:
		var fb := Button.new()
		fb.custom_minimum_size = Vector2(54, 22)
		fb.add_theme_font_size_override("font_size", 10)
		fb.text = String(fpair[1])
		XianxiaTheme.apply_compact_button_variant(fb, "jade" if String(fpair[0]) != "none" else "slate")
		var fk := String(fpair[0])
		fb.pressed.connect(func() -> void:
			AudioManager.play_sfx("ui_click")
			_selected_labor_uids.clear()
			if fk != "none":
				for it_d in items:
					var r_uid := int(it_d.get("uid", -1))
					if r_uid < 0:
						continue
					var r_obj := GameState.get_resident(r_uid)
					var is_cult := String(r_obj.get("realm", "mortal")) != "mortal"
					if is_cult and GameState.current_era < 2:
						continue
					var is_idle := String(it_d.get("state_tag", "")) == "idle"
					if fk == "all" or (fk == "idle" and is_idle) or (fk == "mortal" and not is_cult) or (fk == "cult" and is_cult):
						_selected_labor_uids[r_uid] = true
			_queue_refresh()
		)
		head_row.add_child(fb)
	avb.add_child(head_row)

	for it in items:
		var r_uid := int(it.get("uid", -1))
		var chk := CheckBox.new()
		chk.add_theme_font_size_override("font_size", 11)
		chk.text = "%s (%s) — %s" % [String(it.get("name", "")), String(it.get("realm_name", "凡人")), String(it.get("activity_text", "待命"))]
		chk.button_pressed = bool(_selected_labor_uids.get(r_uid, false))
		chk.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if String(it.get("state_tag", "")) == "idle" else XianxiaTheme.JADE)
		var uid_c := r_uid
		chk.toggled.connect(func(pressed: bool) -> void:
			if pressed:
				_selected_labor_uids[uid_c] = true
			else:
				_selected_labor_uids.erase(uid_c)
			var cnt := 0
			for k in _selected_labor_uids.keys():
				if bool(_selected_labor_uids[k]):
					cnt += 1
			if is_instance_valid(slbl):
				slbl.text = "已选 %d 人（点击下方按钮只调动勾选门人）" % cnt if cnt > 0 else "未勾选人员：点击下方按钮将调动全体凡人"
				slbl.add_theme_color_override("font_color", XianxiaTheme.GOLD_BRIGHT if cnt > 0 else XianxiaTheme.TEXT_MUTED)
		)
		avb.add_child(chk)
	act_card.add_child(avb)
	_body_vbox.add_child(act_card)
