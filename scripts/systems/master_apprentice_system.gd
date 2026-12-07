extends RefCounted
class_name MasterApprenticeSystem
## Master-Apprentice lineage, training bonus, and passing/revenge inheritance.

const CharacterDramaScript := preload("res://scripts/systems/character_drama_system.gd")
const RealmDataScript := preload("res://scripts/data/realm_data.gd")


static func get_max_apprentices(master: Dictionary) -> int:
	var ord := int(RealmDataScript.get_realm(String(master.get("realm", "mortal"))).get("order", 0))
	if ord >= 6:
		return 4
	if ord >= 4:
		return 3
	if ord == 3:
		return 2
	if ord == 2:
		return 1
	return 0


static func can_take_apprentice(master: Dictionary, apprentice: Dictionary) -> Dictionary:
	if master.is_empty() or apprentice.is_empty():
		return {"ok": false, "reason": "角色不存在"}
	var m_uid := int(master.get("uid", -1))
	var a_uid := int(apprentice.get("uid", -1))
	if m_uid < 0 or a_uid < 0 or m_uid == a_uid:
		return {"ok": false, "reason": "不可拜自己为师"}
	var m_ord := int(RealmDataScript.get_realm(String(master.get("realm", "mortal"))).get("order", 0))
	var a_ord := int(RealmDataScript.get_realm(String(apprentice.get("realm", "mortal"))).get("order", 0))
	if m_ord < 2:
		return {"ok": false, "reason": "师父境界需达炼气境以上方可收徒"}
	if a_ord >= m_ord:
		return {"ok": false, "reason": "徒弟境界不可高于或等同师父"}
	if int(apprentice.get("master_uid", -1)) >= 0:
		return {"ok": false, "reason": "该弟子已有师承"}
	if int(master.get("master_uid", -1)) == a_uid:
		return {"ok": false, "reason": "不可逆伦收师父为徒"}
	var apps: Array = master.get("apprentice_uids", [])
	var max_a := get_max_apprentices(master)
	if apps.size() >= max_a:
		return {"ok": false, "reason": "名下徒弟已达上限 (%d/%d)" % [apps.size(), max_a]}
	return {"ok": true, "reason": ""}


static func bind_master_apprentice(residents: Array, master_uid: int, apprentice_uid: int, year: int, month: int) -> Dictionary:
	var m_idx := -1
	var a_idx := -1
	for i in range(residents.size()):
		var uid := int(residents[i].get("uid", -1))
		if uid == master_uid:
			m_idx = i
		elif uid == apprentice_uid:
			a_idx = i
	if m_idx < 0 or a_idx < 0:
		return {"ok": false, "message": "未找到对应门人"}

	var master: Dictionary = residents[m_idx]
	var app: Dictionary = residents[a_idx]
	var chk := can_take_apprentice(master, app)
	if not bool(chk.get("ok", false)):
		return {"ok": false, "message": String(chk.get("reason", "拜师失败"))}

	var apps: Array = (master.get("apprentice_uids", []) as Array).duplicate()
	if not apps.has(apprentice_uid):
		apps.append(apprentice_uid)
	master["apprentice_uids"] = apps
	app["master_uid"] = master_uid
	app["lineage_gen"] = int(master.get("lineage_gen", 1)) + 1
	app["loyalty"] = clampf(float(app.get("loyalty", 75.0)) + 10.0, 0.0, 100.0)
	master["loyalty"] = clampf(float(master.get("loyalty", 75.0)) + 5.0, 0.0, 100.0)

	CharacterDramaScript.add_memory(master, "收入【%s】为门下弟子，传授道统。" % String(app.get("name", "弟子")), year, month)
	CharacterDramaScript.add_memory(app, "拜入【%s】门下修行，尊为师尊。" % String(master.get("name", "师尊")), year, month)
	residents[m_idx] = master
	residents[a_idx] = app

	return {
		"ok": true,
		"message": "【收徒传道】%s 正式拜入 %s 门下（第 %d 代传人）！" % [String(app.get("name", "弟子")), String(master.get("name", "师尊")), int(app.get("lineage_gen", 2))],
	}


static func get_master_training_bonus(resident: Dictionary, residents: Array) -> Dictionary:
	var m_uid := int(resident.get("master_uid", -1))
	if m_uid < 0:
		return {"mastery_mult": 1.0, "break_bonus": 0.0, "master_name": ""}
	for r in residents:
		if int(r.get("uid", -1)) == m_uid:
			if int(r.get("away_months", 0)) > 0 or String(r.get("health_state", "healthy")) == "sick":
				return {"mastery_mult": 1.0, "break_bonus": 0.0, "master_name": String(r.get("name", ""))}
			return {"mastery_mult": 1.35, "break_bonus": 0.08, "master_name": String(r.get("name", ""))}
	return {"mastery_mult": 1.0, "break_bonus": 0.0, "master_name": ""}


static func handle_master_passing(residents: Array, dead_master: Dictionary, cause: String, year: int, month: int) -> Dictionary:
	var m_uid := int(dead_master.get("uid", -1))
	var m_name := String(dead_master.get("name", "先师"))
	var m_manual := String(dead_master.get("manual", ""))
	var inherited_names: Array[String] = []

	for i in range(residents.size()):
		var r: Dictionary = residents[i]
		if int(r.get("master_uid", -1)) == m_uid:
			r["master_uid"] = -1
			if inherited_names.is_empty():
				# Eldest apprentice inherits master's manual & boosted mastery
				if not m_manual.is_empty() and String(r.get("manual", "")).is_empty():
					r["manual"] = m_manual
				r["manual_mastery"] = minf(100.0, float(r.get("manual_mastery", 0.0)) + 20.0)
				r["dao_heart"] = minf(100.0, float(r.get("dao_heart", 80.0)) + 8.0)
				if cause == "slain":
					r["inner_demon"] = minf(100.0, float(r.get("inner_demon", 0.0)) + 15.0)
					CharacterDramaScript.add_memory(r, "恩师【%s】惨遭陨落，立誓苦修为师雪恨！" % m_name, year, month)
				else:
					CharacterDramaScript.add_memory(r, "恭送恩师【%s】坐化归道，继承衣钵遗志。" % m_name, year, month)
			else:
				CharacterDramaScript.add_memory(r, "悼念恩师【%s】仙逝，同门砥砺前行。" % m_name, year, month)
			inherited_names.append(String(r.get("name", "弟子")))
			residents[i] = r

		# Also scrub dead apprentice UID if any
		var apps: Array = r.get("apprentice_uids", [])
		if apps.has(m_uid):
			var naps := apps.duplicate()
			naps.erase(m_uid)
			r["apprentice_uids"] = naps
			residents[i] = r

	return {
		"inherited_count": inherited_names.size(),
		"inheritors": inherited_names,
	}
