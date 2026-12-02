extends RefCounted
## Computes 3-dimensional Heavenly Dao deck synergies (Dao tags 2/4 tiers,
## Five-Element generating pairs, and Race pure/hybrid trend).

const CardData := preload("res://scripts/data/card_data.gd")

static func evaluate(deck_ids: Array) -> Dictionary:
	var cards_by_id: Dictionary = {}
	for c in CardData.CARDS:
		cards_by_id[c.id] = c

	var picked: Array[Dictionary] = []
	var dao_counts: Dictionary = {}
	var camp_counts: Dictionary = {}
	var elem_set: Dictionary = {}
	var total_power := 0

	for cid in deck_ids:
		if not cards_by_id.has(cid):
			continue
		var c: Dictionary = cards_by_id[cid]
		picked.append(c)
		total_power += int(c.get("power_bonus", 0))
		for d in c.get("dao", []):
			dao_counts[d] = int(dao_counts.get(d, 0)) + 1
		var camp: String = c.get("camp", "凡俗")
		camp_counts[camp] = int(camp_counts.get(camp, 0)) + 1
		elem_set[c.get("elem", "")] = true

	var dao_tiers: Array[Dictionary] = []
	var active_skills: Array[Dictionary] = []
	var dao_multipliers: Dictionary = {}

	for dao_name in dao_counts.keys():
		var cnt: int = int(dao_counts[dao_name])
		var rule: Dictionary = CardData.DAO_BONUS_RULES.get(dao_name, {})
		var tier := 0
		var note := "再配 1 张同道统牌即可激活加成"
		var mult := 1.0
		if cnt >= 4:
			tier = 4
			note = rule.get("t4", "大道圆满")
			mult = float(rule.get("t4_mult", 1.4))
			active_skills.append({
				"skill_id": rule.get("skill_id", ""),
				"skill_name": rule.get("skill_name", dao_name + "绝学"),
				"dao": dao_name,
				"tier": 4,
				"desc": note,
			})
		elif cnt >= 2:
			tier = 2
			note = rule.get("t2", "道统共鸣")
			mult = float(rule.get("t2_mult", 1.2))
			if cnt >= 2:
				active_skills.append({
					"skill_id": rule.get("skill_id", ""),
					"skill_name": rule.get("skill_name", dao_name + "秘术"),
					"dao": dao_name,
					"tier": 2,
					"desc": note,
				})
		dao_multipliers[dao_name] = mult
		dao_tiers.append({
			"dao": dao_name,
			"count": cnt,
			"tier": tier,
			"note": note,
			"mult": mult,
		})

	dao_tiers.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.count) > int(b.count)
	)

	var elem_synergies: Array[Dictionary] = []
	for es in CardData.ELEMENT_SYNERGIES:
		var pair: Array = es.pair
		if elem_set.has(pair[0]) and elem_set.has(pair[1]):
			elem_synergies.append(es)

	var races_only: Array[Dictionary] = []
	for camp in camp_counts.keys():
		if camp != "凡俗":
			races_only.append({"camp": camp, "count": int(camp_counts[camp])})
	races_only.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.count) > int(b.count)
	)

	var race_trend := "凡俗启蒙未定型（自由选择未来仙途）"
	if races_only.size() == 1 and int(races_only[0].count) >= 2:
		race_trend = "纯血深耕倾向：【%s】正统极道" % races_only[0].camp
	elif races_only.size() >= 2:
		race_trend = "双道合流萌芽：【%s × %s】跨道混修流" % [races_only[0].camp, races_only[1].camp]

	return {
		"deck_size": picked.size(),
		"dao_counts": dao_counts,
		"dao_tiers": dao_tiers,
		"dao_multipliers": dao_multipliers,
		"elem_synergies": elem_synergies,
		"race_trend": race_trend,
		"active_skills": active_skills,
		"total_power_bonus": total_power,
	}
