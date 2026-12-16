extends RefCounted
class_name WorldTravelSystem
## Era-1 world gate, real travel duration (li/day), Beyond-Time teleport waypoints, and daily ticks.

const WorldAtlasScript := preload("res://scripts/data/world_atlas_data.gd")
const RealmDataScript := preload("res://scripts/data/realm_data.gd")


static func is_world_unlocked(gs: Node) -> bool:
	return gs != null and (int(gs.current_era) >= 1 or bool(gs.get("gm_full_map_unlocked")))


static func get_team_speed_li_per_day(members: Array[Dictionary]) -> float:
	if members.is_empty():
		return 12.0
	var min_spd := 999.0
	for r in members:
		var ord := int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		var spd := 12.0
		if ord >= 4:
			spd = 90.0
		elif ord == 3:
			spd = 52.0
		elif ord == 2:
			spd = 32.0
		elif ord == 1:
			spd = 20.0
		if String(r.get("artifact", "")) == "wind_boots":
			spd *= 1.30
		min_spd = minf(min_spd, spd)
	return maxf(10.0, min_spd)


static func estimate_travel_days(region: Dictionary, members: Array[Dictionary], use_teleport: bool, teleport_active: bool) -> int:
	if use_teleport and teleport_active:
		return 1
	var dist := float(region.get("distance_li", 120.0))
	var spd := get_team_speed_li_per_day(members)
	return maxi(2, int(ceil(dist / spd)))


static func get_teleport_travel_fee(member_count: int) -> Dictionary:
	return {"spirit_stone": maxi(10, member_count * 12)}


static func has_home_teleport_pillar(gs: Node) -> bool:
	if gs == null:
		return false
	var blds: Variant = gs.get("buildings")
	if not (blds is Array):
		return false
	for b in blds:
		if b is Dictionary and String(b.get("id", "")) == "teleport_pillar":
			if not bool(b.get("under_construction", false)) or float(b.get("progress", 0.0)) >= 1.0:
				return true
	return false


static func get_effective_teleport_use_fee(gs: Node, member_count: int) -> Dictionary:
	var base := get_teleport_travel_fee(member_count)
	if has_home_teleport_pillar(gs):
		return {"spirit_stone": maxi(5, int(ceil(float(base.get("spirit_stone", 10)) * 0.5)))}
	return base


static func dispatch_expedition(gs: Node, region_id: String, member_uids: Array, use_teleport: bool = false) -> Dictionary:
	if gs == null:
		return {"ok": false, "message": "状态未就绪"}
	if not is_world_unlocked(gs):
		return {"ok": false, "message": "纪元 0 仍困于凡村群山瘴雾之中，需迈入【纪元 1 · 城镇时代】方可派人走出山谷！"}

	var reg := WorldAtlasScript.get_region(region_id)
	if reg.is_empty():
		return {"ok": false, "message": "未知区域"}
	if int(reg.get("unlock_era", 1)) > int(gs.current_era):
		return {"ok": false, "message": "需先迈入纪元 %d 方可前往【%s】" % [int(reg.unlock_era), String(reg.name)]}

	var rstate: Dictionary = gs.unlocked_regions.get(region_id, {})
	var tp_active := bool(rstate.get("teleport_active", false))
	if use_teleport and not tp_active:
		return {"ok": false, "message": "【%s】光阴古传阵尚未激活，初次必须真实行脚前往并激活阵台！" % String(reg.name)}

	var members: Array[Dictionary] = []
	for uid_v in member_uids:
		var uid := int(uid_v)
		var r: Dictionary = gs.get_resident(uid)
		if r.is_empty():
			continue
		if int(r.get("away_months", 0)) > 0 or bool(r.get("away_on_region", false)):
			continue
		if String(r.get("health_state", "healthy")) == "sick":
			continue
		members.append(r)

	if members.is_empty():
		return {"ok": false, "message": "请至少指派 1 名健康的空闲门人或修士出发！"}

	if use_teleport and tp_active:
		var tp_fee := get_effective_teleport_use_fee(gs, members.size())
		if not gs.can_afford(tp_fee):
			return {"ok": false, "message": "传送阵开启需灵石 %d，灵库不足！" % int(tp_fee.spirit_stone)}
		gs.spend_resources(tp_fee)

	var days := estimate_travel_days(reg, members, use_teleport, tp_active)
	var uids_clean: Array[int] = []
	var names: Array[String] = []
	for m in members:
		var muid := int(m.uid)
		uids_clean.append(muid)
		names.append(String(m.name))
		gs.unassign_worker(muid)
		for ri in range(gs.residents.size()):
			if int(gs.residents[ri].uid) == muid:
				gs.residents[ri]["away_on_region"] = true
				gs.residents[ri]["away_region_id"] = region_id
				break

	var travel := {
		"uid": int(gs._next_uid),
		"region_id": region_id,
		"region_name": String(reg.name),
		"member_uids": uids_clean,
		"member_names": names,
		"days_left": days,
		"total_days": days,
		"direction": "outbound",
		"via_teleport": use_teleport and tp_active,
		"used_teleport": use_teleport and tp_active,
		"ambush_rolled": false,
		"status": "traveling",
	}
	gs._next_uid += 1
	gs.active_travels.append(travel)
	gs._sync_disciples_projection()
	gs.residents_changed.emit(gs.residents)
	var mode_txt := "经【光阴古传阵】直抵" if travel.via_teleport else ("长途跋涉（预计 %d 日）前往" % days)
	var msg := "【九州启程】%s %s【%s】！" % ["、".join(names), mode_txt, String(reg.name)]
	gs.log_message.emit(msg, "jade")
	return {"ok": true, "travel": travel, "message": msg}


static func pay_entry_and_unlock(gs: Node, region_id: String) -> Dictionary:
	var reg := WorldAtlasScript.get_region(region_id)
	if reg.is_empty():
		return {"ok": false, "message": "未知区域"}
	var rstate: Dictionary = (gs.unlocked_regions.get(region_id, {}) as Dictionary).duplicate(true)
	if bool(rstate.get("entered", false)):
		return {"ok": true, "message": "已取得入城通行"}
	if not bool(rstate.get("reached", false)):
		return {"ok": false, "message": "须先派人实际抵达【%s】外城方能入城！" % String(reg.name)}
	var cost: Dictionary = reg.get("entry_cost", {"silver": 50})
	if not gs.can_afford(cost):
		return {"ok": false, "message": "入城纳贡资源不足！"}
	gs.spend_resources(cost)
	rstate["entered"] = true
	gs.unlocked_regions[region_id] = rstate
	var msg := "【入城通商】缴纳入城税赋，正式获准进入【%s】坊市行商游历！" % String(reg.name)
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "message": msg}


static func activate_teleport_waypoint(gs: Node, region_id: String) -> Dictionary:
	var reg := WorldAtlasScript.get_region(region_id)
	if reg.is_empty():
		return {"ok": false, "message": "未知区域"}
	var rstate: Dictionary = (gs.unlocked_regions.get(region_id, {}) as Dictionary).duplicate(true)
	if not bool(rstate.get("entered", false)):
		return {"ok": false, "message": "需先抵达并获准入城后方可激活传送阵"}
	if bool(rstate.get("teleport_active", false)):
		return {"ok": true, "message": "传送阵已激活"}
	var raw_cost: Dictionary = reg.get("teleport_cost", {"spirit_stone": 80, "silver": 150})
	var has_pillar := has_home_teleport_pillar(gs)
	var cost: Dictionary = {}
	for k in raw_cost.keys():
		var v := int(raw_cost[k])
		if has_pillar:
			v = maxi(1, int(ceil(float(v) * 0.8)))
		cost[k] = v
	if not gs.can_afford(cost):
		return {"ok": false, "message": "点亮【光阴古传阵】所需灵石或银两不足！"}
	gs.spend_resources(cost)
	rstate["teleport_active"] = true
	gs.unlocked_regions[region_id] = rstate
	var bonus_txt := "（本山门光阴传阵柱加成：激活享 8 折！）" if has_pillar else ""
	var msg := "【光阴传阵】耗资点亮【%s】古传阵台%s！此后往返只需 1 日即可瞬息通达！" % [String(reg.name), bonus_txt]
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "message": msg}


static func recall_travel(gs: Node, travel_uid: int, use_teleport: bool = false) -> Dictionary:
	for i in range(gs.active_travels.size()):
		var t: Dictionary = gs.active_travels[i]
		if int(t.get("uid", -1)) == travel_uid and String(t.get("status", "")) == "arrived":
			var reg := WorldAtlasScript.get_region(String(t.get("region_id", "")))
			var rstate: Dictionary = gs.unlocked_regions.get(String(t.get("region_id", "")), {})
			var tp_ok := use_teleport and bool(rstate.get("teleport_active", false))
			var members: Array[Dictionary] = []
			for muid in t.get("member_uids", []):
				var mr: Dictionary = gs.get_resident(int(muid))
				if not mr.is_empty():
					members.append(mr)
			if tp_ok:
				var fee := get_effective_teleport_use_fee(gs, maxi(1, members.size()))
				if not gs.can_afford(fee):
					return {"ok": false, "message": "传送归宗灵石不足"}
				gs.spend_resources(fee)
			var days := estimate_travel_days(reg, members, tp_ok, tp_ok)
			t["direction"] = "return"
			t["status"] = "traveling"
			t["days_left"] = days
			t["total_days"] = days
			t["via_teleport"] = tp_ok
			t["used_teleport"] = tp_ok
			t["ambush_rolled"] = false
			gs.active_travels[i] = t
			return {"ok": true, "message": "队伍已启程返回主山门（预计 %d 日）！" % days}
	return {"ok": false, "message": "未找到可返程的驻外队伍"}


static func tick_daily_travels(gs: Node) -> bool:
	if gs == null or gs.active_travels.is_empty():
		return false
	var changed := false
	var kept: Array[Dictionary] = []
	var rng_v: Variant = gs.get("rng")
	var rng: RandomNumberGenerator = rng_v if rng_v is RandomNumberGenerator else RandomNumberGenerator.new()
	for t in gs.active_travels:
		if String(t.get("status", "")) != "traveling":
			kept.append(t)
			continue
		changed = true
		var rid := String(t.get("region_id", ""))
		var is_tp := bool(t.get("used_teleport", t.get("via_teleport", false)))
		if not is_tp and not bool(t.get("ambush_rolled", false)):
			if rng.randf() < 0.15:
				t["ambush_rolled"] = true
				var team_score := 0
				for muid in t.get("member_uids", []):
					var mr: Dictionary = gs.get_resident(int(muid))
					if not mr.is_empty():
						var m_ord := int(RealmDataScript.get_realm(String(mr.get("realm", "mortal"))).get("order", 0))
						team_score += (m_ord + 1) * 15
				var reg := WorldAtlasScript.get_region(rid)
				var danger := int(float(reg.get("distance_li", 120.0)) / 18.0)
				var names_txt := "、".join(t.get("member_names", []))
				if team_score >= danger:
					gs.add_resources({"spirit_stone": 8.0, "silver": 30.0})
					gs.log_message.emit("【路遇劫修】%s 途经【%s】外道遭遇劫修/妖兽拦路，众修齐心击退强敌，缴获灵石 +8、银两 +30！" % [names_txt, String(t.get("region_name", rid))], "gold")
				else:
					t["days_left"] = int(t.get("days_left", 1)) + 1
					var cur_silver := float(gs.resources.get("silver", 0.0))
					var loss := minf(25.0, cur_silver)
					if loss > 0.0:
						gs.spend_resources({"silver": loss})
					gs.log_message.emit("【商队受阻】%s 途经【%s】外道遭劫修/妖兽拦路，苦战脱身导致行程延误 1 日，损失银两 %.0f！" % [names_txt, String(t.get("region_name", rid)), loss], "warn")
		var dl := int(t.get("days_left", 1)) - 1
		t["days_left"] = maxi(0, dl)
		if dl <= 0:
			if String(t.get("direction", "outbound")) == "outbound":
				t["status"] = "arrived"
				var rstate: Dictionary = (gs.unlocked_regions.get(rid, {}) as Dictionary).duplicate(true)
				rstate["reached"] = true
				gs.unlocked_regions[rid] = rstate
				gs.log_message.emit("【抵达外域】%s 已抵达【%s】！请于「九州舆图」办理入城与走商。" % ["、".join(t.get("member_names", [])), String(t.get("region_name", rid))], "gold")
				kept.append(t)
			else:
				for muid in t.get("member_uids", []):
					for ri in range(gs.residents.size()):
						if int(gs.residents[ri].uid) == int(muid):
							gs.residents[ri]["away_on_region"] = false
							gs.residents[ri]["away_region_id"] = ""
							break
				gs.log_message.emit("【商队归宗】%s 已平安返回主山门！" % "、".join(t.get("member_names", [])), "jade")
		else:
			kept.append(t)
	gs.active_travels = kept
	if changed:
		gs._sync_disciples_projection()
		gs.residents_changed.emit(gs.residents)
	return changed
