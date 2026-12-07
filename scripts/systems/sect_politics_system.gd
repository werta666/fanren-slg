extends RefCounted
class_name SectPoliticsSystem
## Cultivator monthly salaries, loyalty, sect factions, and poaching/defection encounters.

const RealmDataScript := preload("res://scripts/data/realm_data.gd")
const CharacterDramaScript := preload("res://scripts/systems/character_drama_system.gd")

const REALM_SALARY := {0: 0, 1: 2, 2: 5, 3: 14, 4: 35, 5: 80, 6: 160}


static func get_monthly_salary(resident: Dictionary) -> int:
	var ord := int(RealmDataScript.get_realm(String(resident.get("realm", "mortal"))).get("order", 0))
	if ord <= 0:
		return 0
	return int(REALM_SALARY.get(mini(ord, 6), 160))


static func resolve_faction(resident: Dictionary, manuals_catalog: Dictionary) -> String:
	var mid := String(resident.get("manual", ""))
	if not mid.is_empty() and manuals_catalog.has(mid):
		var m: Dictionary = manuals_catalog[mid]
		var sch := String(m.get("school", ""))
		if sch in ["sword", "wind", "thunder"]:
			return "剑脉"
		if sch in ["alchemy", "wood", "holy"]:
			return "丹鼎"
		if sch in ["body", "witch", "pangu", "fire"]:
			return "炼体"
		if sch in ["array", "arcane", "ice", "shadow"]:
			return "玄阵"
	var dao := String(resident.get("dao", ""))
	if not dao.is_empty():
		return dao
	return "剑脉"


static func pacify_resident_with_stone(gs: Node, uid: int, amount: int = 20) -> Dictionary:
	if gs == null:
		return {"ok": false, "message": "状态未就绪"}
	if not gs.can_afford({"spirit_stone": amount}):
		return {"ok": false, "message": "灵石不足 %d，无法赏赐安抚" % amount}
	for i in range(gs.residents.size()):
		if int(gs.residents[i].get("uid", -1)) == uid:
			gs.spend_resources({"spirit_stone": amount})
			var r: Dictionary = gs.residents[i]
			r["loyalty"] = clampf(float(r.get("loyalty", 75.0)) + 16.0, 0.0, 100.0)
			r["mood"] = clampf(float(r.get("mood", 75.0)) + 12.0, 0.0, 100.0)
			CharacterDramaScript.add_memory(r, "获宗门赐下 %d 灵石安抚，归心向道。" % amount, int(gs.year), int(gs.month))
			gs.residents[i] = r
			gs._sync_disciples_projection()
			gs.residents_changed.emit(gs.residents)
			return {"ok": true, "message": "【赏赐安抚】向 %s 赐下 %d 灵石，忠诚度 +16！" % [String(r.get("name", "门人")), amount]}
	return {"ok": false, "message": "未找到该门人"}


static func tick_monthly_salaries_and_loyalty(gs: Node) -> Dictionary:
	if gs == null:
		return {"paid": 0, "shortfall": false, "encounter": {}}
	var total_sal := 0
	for r in gs.residents:
		if int(r.get("away_months", 0)) <= 0:
			total_sal += get_monthly_salary(r)

	var paid_ok := true
	if total_sal > 0:
		if gs.can_afford({"spirit_stone": total_sal}):
			gs.spend_resources({"spirit_stone": total_sal})
		else:
			paid_ok = false
			var avail := float(gs.resources.get("spirit_stone", 0.0))
			if avail > 0.0:
				gs.spend_resources({"spirit_stone": avail})
			gs.log_message.emit("【月俸欠发】本月修士月俸需灵石 %d，灵库告急未能发足，门人忠诚动摇！" % total_sal, "warn")

	var low_loy_candidates: Array[int] = []
	for i in range(gs.residents.size()):
		var r: Dictionary = gs.residents[i]
		var ord := int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if ord <= 0:
			continue
		var loy := float(r.get("loyalty", 75.0))
		if paid_ok:
			loy += 2.0
		else:
			loy -= 10.0
		if float(r.get("mood", 75.0)) < 35.0:
			loy -= 3.0
		elif float(r.get("mood", 75.0)) >= 80.0:
			loy += 1.0
		if int(r.get("master_uid", -1)) >= 0:
			loy += 1.0
		loy = clampf(loy, 0.0, 100.0)
		r["loyalty"] = snappedf(loy, 0.1)
		gs.residents[i] = r
		if loy < 35.0 and int(r.get("away_months", 0)) <= 0:
			var apt := String(r.get("aptitude_grade", "C"))
			if ord >= 3 or (apt in ["S", "SS", "SSS"]):
				low_loy_candidates.append(int(r.get("uid", -1)))

	var enc: Dictionary = {}
	if not low_loy_candidates.is_empty() and gs.pending_encounter.is_empty() and gs.rng.randf() < 0.45:
		var target_uid := low_loy_candidates[gs.rng.randi_range(0, low_loy_candidates.size() - 1)]
		for r in gs.residents:
			if int(r.get("uid", -1)) == target_uid:
				var rname := String(r.get("name", "弟子"))
				var r_sal := maxi(30, get_monthly_salary(r) * 4)
				enc = {
					"kind": "sect_politics_defect",
					"title": "人心动摇 · 弟子萌生去意",
					"desc": "门下【%s】（忠诚仅 %.0f）近期因宗门供养与待遇颇有微词，传闻已有上宗遣使高薪暗中接洽！如何处置？" % [rname, float(r.get("loyalty", 30.0))],
					"target_uid": target_uid,
					"raise_cost": r_sal,
					"choices": [
						{"id": "raise_pay", "label": "重赏加俸挽留（耗灵石 %d，忠诚 +35）" % r_sal},
						{"id": "let_go", "label": "念旧放其下山（好聚好散，宗门清名微增）"},
						{"id": "strip_manual", "label": "废功逐出师门（保留功法，但重伤该徒并激怒同门）"},
					],
				}
				break

	return {"paid": total_sal if paid_ok else 0, "shortfall": not paid_ok, "encounter": enc}


static func resolve_politics_choice(gs: Node, enc: Dictionary, choice_id: String) -> String:
	var uid := int(enc.get("target_uid", -1))
	var idx := -1
	for i in range(gs.residents.size()):
		if int(gs.residents[i].get("uid", -1)) == uid:
			idx = i
			break
	if idx < 0:
		return "当事弟子已不在山门之中。"
	var r: Dictionary = gs.residents[idx]
	var rname := String(r.get("name", "弟子"))

	match choice_id:
		"raise_pay":
			var cost := int(enc.get("raise_cost", 40))
			if gs.can_afford({"spirit_stone": cost}):
				gs.spend_resources({"spirit_stone": cost})
				r["loyalty"] = clampf(float(r.get("loyalty", 30.0)) + 35.0, 0.0, 100.0)
				r["mood"] = clampf(float(r.get("mood", 50.0)) + 20.0, 0.0, 100.0)
				CharacterDramaScript.add_memory(r, "萌生去意时获掌门重赏 %d 灵石挽留，决定留下效力。" % cost, int(gs.year), int(gs.month))
				gs.residents[idx] = r
				gs._sync_disciples_projection()
				gs.residents_changed.emit(gs.residents)
				return "赐下 %d 灵石安抚，【%s】感念宗门厚待，打消离去念头（忠诚 +35）！" % [cost, rname]
			return "灵石不足 %d，未能挽留住【%s】！" % [cost, rname]
		"let_go":
			gs.unassign_worker(uid)
			gs.residents.remove_at(idx)
			gs.resources["population"] = gs.residents.size()
			gs.add_resources({"morale": 2.0})
			gs._sync_disciples_projection()
			gs.residents_changed.emit(gs.residents)
			gs.disciples_changed.emit(gs.disciples)
			return "顺应天意好聚好散，【%s】拜别山门远游四方。" % rname
		"strip_manual":
			r["manual"] = ""
			r["manual_mastery"] = 0.0
			r["injury_months"] = int(r.get("injury_months", 0)) + 6
			r["loyalty"] = 5.0
			r["mood"] = 10.0
			CharacterDramaScript.add_memory(r, "遭宗门强行废去所修功法，心生怨怼。", int(gs.year), int(gs.month))
			gs.residents[idx] = r
			for j in range(gs.residents.size()):
				if j != idx:
					gs.residents[j]["loyalty"] = clampf(float(gs.residents[j].get("loyalty", 75.0)) - 6.0, 0.0, 100.0)
			gs._sync_disciples_projection()
			gs.residents_changed.emit(gs.residents)
			return "强行收回【%s】所修功法并施加重惩，门下众人闻之微寒（全宗忠诚 -6）。" % rname
	return "风波暂息。"
