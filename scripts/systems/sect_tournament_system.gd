extends RefCounted
class_name SectTournamentSystem
## Triennial (36-month cooldown) sect grand tournament for disciples at realm_order >= 1.

const RealmDataScript := preload("res://scripts/data/realm_data.gd")
const CharacterDramaSystemScript := preload("res://scripts/systems/character_drama_system.gd")

const COOLDOWN_MONTHS: int = 36


static func _get_total_months(gs: Node) -> int:
	if gs == null:
		return 0
	return int(gs.get("year")) * 12 + int(gs.get("month"))


static func _get_last_tournament_months(gs: Node) -> int:
	if gs == null:
		return -999
	var v: Variant = gs.get("last_tournament_total_months")
	if v != null:
		return int(v)
	if gs.has_meta("last_tournament_total_months"):
		return int(gs.get_meta("last_tournament_total_months"))
	return -999


static func _set_last_tournament_months(gs: Node, total_m: int) -> void:
	if gs == null:
		return
	if "last_tournament_total_months" in gs:
		gs.set("last_tournament_total_months", total_m)
	else:
		gs.set_meta("last_tournament_total_months", total_m)


static func _get_eligible_disciples(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if gs == null:
		return out
	var res_v: Variant = gs.get("residents")
	if not (res_v is Array):
		return out
	for r in res_v:
		if not (r is Dictionary):
			continue
		if int(r.get("away_months", 0)) > 0 or bool(r.get("away_on_region", false)):
			continue
		var ord := int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		if ord >= 1:
			out.append(r)
	return out


static func can_hold_tournament(gs: Node) -> bool:
	if gs == null:
		return false
	if _get_eligible_disciples(gs).size() < 3:
		return false
	return (_get_total_months(gs) - _get_last_tournament_months(gs)) >= COOLDOWN_MONTHS


static func run_sect_tournament(gs: Node) -> Dictionary:
	if not can_hold_tournament(gs):
		return {"ok": false, "message": "未满足宗门大比条件（需至少 3 名未外出的引气期以上弟子，且冷却满 36 个月）"}

	var eligible := _get_eligible_disciples(gs)
	var rng_v: Variant = gs.get("rng")
	var rng: RandomNumberGenerator = rng_v if rng_v is RandomNumberGenerator else RandomNumberGenerator.new()

	var scored: Array[Dictionary] = []
	for r in eligible:
		var ord := int(RealmDataScript.get_realm(String(r.get("realm", "mortal"))).get("order", 0))
		var qi := float(r.get("qi_exp", 0.0))
		var mastery := float(r.get("manual_mastery", 0.0))
		var score := float(ord) * 120.0 + qi * 0.08 + mastery * 1.6 + rng.randf_range(0.0, 40.0)
		scored.append({
			"uid": int(r.get("uid", -1)),
			"name": String(r.get("name", "弟子")),
			"score": score,
		})

	scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("score", 0.0)) > float(b.get("score", 0.0))
	)

	var top3: Array[Dictionary] = []
	for i in range(mini(3, scored.size())):
		top3.append(scored[i])

	var yr := int(gs.get("year"))
	var mo := int(gs.get("month"))
	var residents: Array = gs.get("residents")
	var rank_labels := ["魁首", "榜眼", "探花"]
	var top_names: Array[String] = []

	for rank_idx in range(top3.size()):
		var w: Dictionary = top3[rank_idx]
		var w_uid := int(w.get("uid", -1))
		top_names.append("%s（%s）" % [String(w.get("name", "")), rank_labels[rank_idx]])
		for ri in range(residents.size()):
			if int(residents[ri].get("uid", -1)) == w_uid:
				var res: Dictionary = residents[ri]
				res["loyalty"] = minf(100.0, float(res.get("loyalty", 75.0)) + 15.0)
				res["mood"] = minf(100.0, float(res.get("mood", 75.0)) + 12.0)
				CharacterDramaSystemScript.add_memory(res, "在宗门大比中力压群雄，夺得%s" % rank_labels[rank_idx], yr, mo)
				residents[ri] = res
				break

	if gs.has_method("add_resources"):
		gs.add_resources({"spirit_stone": 45.0})
	if gs.has_method("add_sect_contribution"):
		gs.add_sect_contribution("", 15)

	_set_last_tournament_months(gs, _get_total_months(gs))

	var summary := "【宗门大比】本届大比圆满落幕！前三甲：%s，全宗士气大振（灵石 +45、宗门贡献 +15、胜者忠诚 +15）！" % "、".join(top_names)
	if gs.has_method("record_chronicle"):
		gs.record_chronicle("宗门大比 · 群英荟萃", summary, false)
	gs.log_message.emit(summary, "gold")
	if gs.has_method("_sync_disciples_projection"):
		gs._sync_disciples_projection()
	if gs.has_signal("residents_changed"):
		gs.residents_changed.emit(residents)

	return {"ok": true, "winners": top3, "message": summary}
