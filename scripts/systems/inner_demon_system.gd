extends RefCounted
class_name InnerDemonSystem
## Inner-demon accumulation (manual conflict, low dao heart, grief) & crisis encounters.

const RealmDataScript := preload("res://scripts/data/realm_data.gd")
const CharacterDramaScript := preload("res://scripts/systems/character_drama_system.gd")

const RIGHTEOUS_SCHOOLS := ["holy", "wood", "alchemy", "array", "sword"]
const DEMONIC_SCHOOLS := ["shadow", "witch", "blood", "ghost"]


static func is_conflicting_schools(s1: String, s2: String) -> bool:
	if s1.is_empty() or s2.is_empty():
		return false
	return ((s1 in RIGHTEOUS_SCHOOLS) and (s2 in DEMONIC_SCHOOLS)) or ((s2 in RIGHTEOUS_SCHOOLS) and (s1 in DEMONIC_SCHOOLS))


static func tick_monthly_inner_demons(gs: Node, manuals_catalog: Dictionary) -> Dictionary:
	if gs == null:
		return {"encounter": {}}
	var purify := 1.0
	for b in gs.buildings:
		if not gs.is_building_operational(b):
			continue
		var bid := String(b.get("id", ""))
		if bid in ["soul_pagoda", "cave_dao_pavilion", "sect_spirit_spring"]:
			purify += 2.5

	var crisis_uid := -1
	for i in range(gs.residents.size()):
		var r: Dictionary = gs.residents[i]
		var ord := int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if ord < 2:
			continue
		var demon := float(r.get("inner_demon", 0.0))
		var delta := -purify * 0.45
		if float(r.get("dao_heart", 80.0)) < 45.0:
			delta += 4.5
		var m_main := String(r.get("manual", ""))
		var m_sub := String(r.get("sub_manual", ""))
		if not m_main.is_empty() and not m_sub.is_empty() and manuals_catalog.has(m_main) and manuals_catalog.has(m_sub):
			if is_conflicting_schools(String(manuals_catalog[m_main].get("school", "")), String(manuals_catalog[m_sub].get("school", ""))):
				delta += 6.0
		demon = clampf(demon + delta, 0.0, 100.0)
		r["inner_demon"] = snappedf(demon, 0.1)
		gs.residents[i] = r
		if demon >= 80.0 and crisis_uid < 0 and int(r.get("away_months", 0)) <= 0:
			crisis_uid = int(r.get("uid", -1))

	var enc: Dictionary = {}
	if crisis_uid >= 0 and gs.pending_encounter.is_empty():
		for r in gs.residents:
			if int(r.get("uid", -1)) == crisis_uid:
				enc = {
					"kind": "inner_demon_crisis",
					"title": "心魔劫发 · 走火入魔之危",
					"desc": "【%s】心魔积聚（心魔值 %.0f），闭关吐纳时真元暴走！若不及时护法压制，恐将坠境甚至性情大变！" % [String(r.get("name", "修士")), float(r.get("inner_demon", 80.0))],
					"target_uid": crisis_uid,
					"choices": [
						{"id": "guardian_suppress", "label": "同门师长合力护法（耗灵石 45 + 回元丹 1，稳压心魔并反哺道心）"},
						{"id": "solo_resist", "label": "自行咬牙抗劫（五成化解，五成道伤）"},
						{"id": "embrace_deviation", "label": "任其以魔入道（攻势暴涨，但忠诚 -25、性格偏执）"},
					],
				}
				break
	return {"encounter": enc}


static func resolve_demon_choice(gs: Node, enc: Dictionary, choice_id: String) -> String:
	var uid := int(enc.get("target_uid", -1))
	var idx := -1
	for i in range(gs.residents.size()):
		if int(gs.residents[i].get("uid", -1)) == uid:
			idx = i
			break
	if idx < 0:
		return "当事人已离开山门。"
	var r: Dictionary = gs.residents[idx]
	var rname := String(r.get("name", "修士"))

	match choice_id:
		"guardian_suppress":
			if gs.can_afford({"spirit_stone": 45, "pill": 1}):
				gs.spend_resources({"spirit_stone": 45, "pill": 1})
				r["inner_demon"] = 10.0
				r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 12.0)
				r["loyalty"] = minf(100.0, float(r.get("loyalty", 75.0)) + 10.0)
				CharacterDramaScript.add_memory(r, "心魔爆发之际获宗门同门护法救治，道心通明更进一步。", int(gs.year), int(gs.month))
				gs.residents[idx] = r
				gs._sync_disciples_projection()
				gs.residents_changed.emit(gs.residents)
				return "宗门合力护法成功！【%s】心魔尽散，道心 +12、忠诚 +10！" % rname
			return "灵石或回元丹不足，只能转为自行硬抗心魔！"
		"solo_resist":
			if gs.rng.randf() < 0.50:
				r["inner_demon"] = 25.0
				r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 6.0)
				CharacterDramaScript.add_memory(r, "孤身挺过心魔反噬，道心愈坚。", int(gs.year), int(gs.month))
				gs.residents[idx] = r
				gs._sync_disciples_projection()
				gs.residents_changed.emit(gs.residents)
				return "【%s】凭顽强意志压下心魔，有惊无险！" % rname
			else:
				r["inner_demon"] = 45.0
				r["injury_months"] = int(r.get("injury_months", 0)) + 4
				r["dao_heart"] = maxf(10.0, float(r.get("dao_heart", 80.0)) - 15.0)
				CharacterDramaScript.add_memory(r, "强行抗劫失败，震伤经脉留下道伤。", int(gs.year), int(gs.month))
				gs.residents[idx] = r
				gs._sync_disciples_projection()
				gs.residents_changed.emit(gs.residents)
				return "【%s】抗劫失败走火入魔，经脉受创（道伤 +4月、道心 -15）！" % rname
		"embrace_deviation":
			r["inner_demon"] = 50.0
			r["loyalty"] = maxf(5.0, float(r.get("loyalty", 75.0)) - 25.0)
			r["personality"] = "ambitious"
			r["qi_exp"] = float(r.get("qi_exp", 0.0)) + 120.0
			CharacterDramaScript.add_memory(r, "以魔念入道，修为暴增却性情渐趋偏执冷冽。", int(gs.year), int(gs.month))
			gs.residents[idx] = r
			gs._sync_disciples_projection()
			gs.residents_changed.emit(gs.residents)
			return "【%s】强纳心魔之力，修为精进 +120，但性情大变、忠诚 -25！" % rname
	return "心魔风波已过。"
