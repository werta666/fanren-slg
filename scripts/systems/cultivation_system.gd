extends RefCounted
## Transparent monthly Qi absorption and breakthrough probability breakdown system.

const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const ProdigySystem := preload("res://scripts/systems/prodigy_system.gd")
const AuraFieldSystem := preload("res://scripts/systems/aura_field_system.gd")
const CharacterDramaSystem := preload("res://scripts/systems/character_drama_system.gd")
const ManualRegistryScript := preload("res://scripts/systems/manual_registry.gd")

static func calculate_monthly_qi_gain(res: Dictionary, sect_aura: float, season: String, buildings: Array, equipped_cards: Array, has_sect_camp: bool = false, lecture_aura: bool = false) -> Dictionary:
	var root_id: String = res.get("root_id", res.get("root", "mortal_none"))
	var realm_id: String = RealmData.normalize_realm_id(res.get("realm", "mortal"))
	var body_id: String = res.get("physique", res.get("body", "mortal_body"))
	var artifact_id: String = res.get("artifact", "iron_gear")
	var flame_id: String = res.get("bound_flame_id", "")
	var empowered: bool = bool(res.get("empowered", false))

	if root_id == "mortal_none" and not empowered and realm_id == "mortal":
		return {
			"total": 0.0,
			"lines": ["无灵根凡胎：无法主动吸纳天地灵气（须靠妖血淬体入道或高人灌顶开脉）。"],
			"insight_chance": 0.0,
		}

	var rm: Dictionary = ProdigyData.SPIRIT_ROOTS.get(root_id, ProdigyData.SPIRIT_ROOTS["mortal_none"])
	var bm: Dictionary = ProdigyData.PHYSIQUES.get(body_id, ProdigyData.PHYSIQUES["mortal_body"])
	var art: Dictionary = ProdigyData.ARTIFACTS.get(artifact_id, {"name": "未佩法宝", "qi_bonus": 0.0, "break_save": 0.0})
	var manual_id: String = String(res.get("manual", ""))
	var all_manuals: Dictionary = ManualRegistryScript.get_all_manuals(0)
	var manual_cfg: Dictionary = all_manuals.get(manual_id, ProdigyData.MANUALS.get(manual_id, {}))
	var manual_mult: float = float(manual_cfg.get("qi_mult", 0.65 if manual_id.is_empty() else 1.0))
	var eval: Dictionary = res.get("evaluation", ProdigySystem.evaluate(res))

	var root_speed := maxf(0.35 if (empowered or realm_id != "mortal") else 0.0, float(rm.get("speed", 0.0)))
	var body_mult := float(bm.get("qi_mult", 1.0))
	var fit_mult := clampf(float(eval.get("fit", 65)) / 72.0, 0.35, 1.45) * manual_mult
	var art_mult := 1.0 + float(art.get("qi_bonus", 0.0))

	var aura_mult := 1.0 + clampf(sect_aura / 120.0, 0.0, 1.5)
	var bldg_bonus := 0.0
	for b in buildings:
		if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
			continue
		if b.id in ["spirit_array", "scripture_tower", "yao_tree", "immortal_palace"]:
			bldg_bonus += 0.08 * float(int(b.get("level", 1)))
	var bldg_mult := 1.0 + minf(bldg_bonus, 0.8)

	var season_mult := 1.0
	var season_note := "四季平和 (+0%)"
	match season:
		"春":
			if root_id in ["dual", "five"] or res.get("manual", "") == "wood_elixir":
				season_mult = 1.15
				season_note = "春木生发 (+15%)"
		"夏":
			if not flame_id.is_empty() or body_id == "flame_affinity":
				season_mult = 1.20
				season_note = "夏火炽盛 (+20%)"
		"秋":
			if res.get("manual", "") == "sword_void" or root_id == "mutant":
				season_mult = 1.15
				season_note = "秋金肃杀 (+15%)"
		"冬":
			season_mult = 1.15
			season_note = "冬水闭关稳心境 (+15%)"

	var flame_mult := 1.0
	var flame_name := "无"
	if not flame_id.is_empty() and AlchemyFlameData.HEAVENLY_FLAMES.has(flame_id):
		var fcfg: Dictionary = AlchemyFlameData.HEAVENLY_FLAMES[flame_id]
		flame_mult = 1.0 + float(fcfg.get("qi_bonus_pct", 0.0)) / 100.0
		flame_name = fcfg.name

	var card_mult := 1.0
	if equipped_cards.has("c6"):
		card_mult += 0.40
	if equipped_cards.has("c26"):
		card_mult += 0.25

	var injury_mult := 0.4 if int(res.get("injury_months", 0)) > 0 else 1.0
	var order_name: String = res.get("cultivator_order", "idle")
	var order_mult := 1.0
	var order_note := ""
	match order_name:
		"meditate":
			order_mult = 1.45
			var has_array_or_abode := false
			for b in buildings:
				if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
					continue
				if b.id in ["spirit_array", "immortal_abode"]:
					has_array_or_abode = true
					break
			if has_array_or_abode:
				order_mult += 0.35
			if has_sect_camp:
				order_mult += 0.25
			order_note = "打坐吐纳 (×%.2f)" % order_mult
		"seclude":
			order_mult = 1.80
			order_note = "闭关冲关 (×1.80)"
		"study":
			order_mult = 1.25
			order_note = "参悟功法 (×1.25 · 熟练度成长)"
		"sword_patrol":
			order_mult = 1.15
			order_note = "御剑巡山 (×1.15)"

	var realm_order := int(RealmData.get_realm(realm_id).get("order", 0))
	var lecture_mult := 1.25 if (lecture_aura and realm_order in [1, 2]) else 1.0
	var dao_heart_val := float(res.get("dao_heart", 80.0))
	var dao_heart_mult := clampf(0.85 + (dao_heart_val - 50.0) * 0.004, 0.70, 1.12)
	var vitality_mult := 1.0
	var hstate := String(res.get("health_state", "healthy"))
	if hstate == "sick" or hstate == "elderly_frail":
		vitality_mult *= 0.55
	if float(res.get("fatigue", 10.0)) >= 80.0:
		vitality_mult *= 0.80
	if float(res.get("mood", 75.0)) < 35.0:
		vitality_mult *= 0.85

	var bstats := BloodlineData.get_bloodline_stats(res)
	var blood_qi_mult := float(bstats.get("qi_mult", 1.0))

	var grade_tier := int(manual_cfg.get("grade_tier", 0))
	var comprehension_mult := 1.0
	var comprehension_note := ""
	if grade_tier >= 12 and realm_order < 3:
		comprehension_mult = 0.65
		comprehension_note = "境界未至筑基，强修天/帝阶功法晦涩难懂 (×0.65)"
	elif grade_tier >= 9 and realm_order < 2:
		comprehension_mult = 0.75
		comprehension_note = "境界未至炼气，研习地阶功法颇为吃力 (×0.75)"

	var mastery_val := clampf(float(res.get("manual_mastery", 0.0)), 0.0, 100.0)
	var mastery_layer := mini(9, 1 + int(mastery_val / 12.0))
	var mastery_mult := 1.0
	if mastery_layer >= 9:
		mastery_mult = 1.30
	elif mastery_layer >= 6:
		mastery_mult = 1.18
	elif mastery_layer >= 3:
		mastery_mult = 1.10

	var toxicity := clampf(float(res.get("pill_toxicity", 0.0)), 0.0, 100.0)
	var toxicity_mult := 1.0
	if toxicity > 40.0:
		toxicity_mult = 1.0 - clampf((toxicity - 40.0) * 0.008, 0.0, 0.45)

	var base_monthly := 18.0
	var total := snappedf(base_monthly * root_speed * body_mult * fit_mult * art_mult * aura_mult * bldg_mult * season_mult * flame_mult * card_mult * injury_mult * order_mult * lecture_mult * dao_heart_mult * vitality_mult * blood_qi_mult * comprehension_mult * mastery_mult * toxicity_mult, 0.1)

	var lines: Array[String] = [
		"灵根【%s】吸收倍率: ×%.2f" % [rm.label, root_speed],
		"体质【%s】亲和: ×%.2f" % [bm.label, body_mult],
		"血脉【%s·%d成%s】: 吐纳 ×%.2f" % [String(bstats.short), int(bstats.tenths), String(bstats.tier_name), blood_qi_mult],
		"功法契合(%d%%): ×%.2f · 法宝聚灵: ×%.2f" % [int(eval.get("fit", 65)), fit_mult, art_mult],
		"宗门灵气/洞府: ×%.2f · %s" % [aura_mult * bldg_mult, season_note],
	]
	if not order_note.is_empty():
		lines.append("当前仙道指令: %s" % order_note)
	if lecture_mult > 1.0:
		lines.append("高阶讲道光环: 灵气与顿悟 +25%")
	if not is_equal_approx(dao_heart_mult, 1.0):
		lines.append("道心(%d): ×%.2f · 功法熟练度 %.0f%%" % [int(dao_heart_val), dao_heart_mult, float(res.get("manual_mastery", 0.0))])
	if flame_mult > 1.0:
		lines.append("异火【%s】淬炼加速: ×%.2f" % [flame_name, flame_mult])
	if card_mult > 1.0:
		lines.append("天道卡牌阵图加持: ×%.2f" % card_mult)
	if injury_mult < 1.0:
		lines.append("道伤未愈减效: ×0.40（需回元丹疗伤）")
	if not comprehension_note.is_empty():
		lines.append(comprehension_note)
	if mastery_mult > 1.0:
		lines.append("功法熟练度【第%d重%s】: 吐纳 +%.0f%%" % [mastery_layer, "·圆满" if mastery_layer >= 9 else "", (mastery_mult - 1.0) * 100.0])
	if toxicity_mult < 1.0:
		lines.append("丹毒淤积(%.0f%%): 灵气吸收 -%.0f%%（需清毒丹或闭关化毒）" % [toxicity, (1.0 - toxicity_mult) * 100.0])

	var insight_chance := clampf(0.015 + float(res.get("wuxing", 60)) * 0.0004 + float(res.get("luck", 60)) * 0.0003, 0.01, 0.12)
	if lecture_mult > 1.0:
		insight_chance *= 1.25
	return {
		"total": total,
		"lines": lines,
		"insight_chance": insight_chance,
	}

static func calculate_breakthrough_breakdown(res: Dictionary, pill_id: String, sect_aura: float, use_flame_pill: bool = false, extra_card_bonus: float = 0.0) -> Dictionary:
	var realm_id := RealmData.normalize_realm_id(res.get("realm", "mortal"))
	var sub_idx := int(res.get("sub_stage", 0))
	var realm_cfg := RealmData.get_realm(realm_id)
	var subs: Array = realm_cfg.get("sub_stages", ["初"])
	var is_major := sub_idx >= subs.size() - 1

	var next_realm_id := realm_id
	var next_sub_idx := sub_idx + 1
	if is_major:
		next_realm_id = String(realm_cfg.get("next", ""))
		next_sub_idx = 0

	if next_realm_id.is_empty():
		return {
			"chance_pct": 0.0,
			"items": [],
			"is_major": true,
			"next_realm_id": "",
			"next_realm_name": "道祖极巅",
			"next_sub_name": "圆满",
			"warning": "已臻仙界极巅，无可再破！",
		}

	var next_cfg := RealmData.get_realm(next_realm_id)
	var next_sub_name := RealmData.get_sub_stage_name(next_realm_id, next_sub_idx)
	var order := int(realm_cfg.get("order", 0))

	var base_pct := 76.0 - float(order) * 3.5 if not is_major else clampf(56.0 - float(order) * 4.2, 12.0, 68.0)
	var root_id: String = res.get("root_id", res.get("root", "mortal_none"))
	var rm: Dictionary = ProdigyData.SPIRIT_ROOTS.get(root_id, ProdigyData.SPIRIT_ROOTS["mortal_none"])
	var root_pct := float(rm.get("bonus", 0)) * 0.6

	var body_id: String = res.get("physique", res.get("body", "mortal_body"))
	var bm: Dictionary = ProdigyData.PHYSIQUES.get(body_id, ProdigyData.PHYSIQUES["mortal_body"])
	var body_pct := float(bm.get("break_bonus", 0.0))

	var eval: Dictionary = res.get("evaluation", ProdigySystem.evaluate(res))
	var fit := float(eval.get("fit", 65))
	var fit_pct := (fit - 65.0) * 0.45

	var pill_pct := 0.0
	var pill_label := "丹药辅助(未服用)"
	if not pill_id.is_empty() and AlchemyFlameData.ALCHEMY_RECIPES.has(pill_id):
		var rcfg: Dictionary = AlchemyFlameData.ALCHEMY_RECIPES[pill_id]
		pill_pct = float(rcfg.get("break_bonus", 10.0))
		pill_label = "丹药【%s】" % rcfg.name
		if use_flame_pill:
			pill_pct += 12.0
			pill_label += "·丹纹极品(+12%)"

	var art_id: String = String(res.get("artifact", ""))
	var art_cfg: Dictionary = ProdigyData.ARTIFACTS.get(art_id, {"name": "未佩法宝", "qi_bonus": 0.0, "break_save": 0.0})
	var art_pct := float(art_cfg.get("break_save", 0.0)) * 0.8

	var luck_pct := (float(res.get("luck", 60)) - 50.0) * 0.18
	var aura_xinjing_pct := clampf(sect_aura * 0.08 + (float(res.get("xinjing", 60)) - 55.0) * 0.18, -5.0, 18.0)

	var flame_pct := 0.0
	var flame_id: String = res.get("bound_flame_id", "")
	if not flame_id.is_empty() and AlchemyFlameData.HEAVENLY_FLAMES.has(flame_id):
		flame_pct = float(AlchemyFlameData.HEAVENLY_FLAMES[flame_id].get("breakthrough_bonus_pct", 0.0))

	var injury_pen := -18.0 if int(res.get("injury_months", 0)) > 0 else 0.0
	var seclude_pct := 10.0 if String(res.get("cultivator_order", "idle")) == "seclude" else 0.0
	var mastery_pct := clampf(float(res.get("manual_mastery", 0.0)) * 0.12, 0.0, 12.0)
	var dao_heart_pct := clampf((float(res.get("dao_heart", 80.0)) - 75.0) * 0.15, -6.0, 5.0)
	var bstats_bt := BloodlineData.get_bloodline_stats(res)
	var blood_bt_pct := float(bstats_bt.get("break_bonus", 0.0))

	var items: Array[Dictionary] = [
		{"label": "基础阶位概率(%s)" % ("大境破关" if is_major else "小阶破境"), "value": snappedf(base_pct, 0.1)},
		{"label": "灵根资质(%s)" % rm.label, "value": snappedf(root_pct, 0.1)},
		{"label": "体质护脉(%s)" % bm.label, "value": snappedf(body_pct, 0.1)},
		{"label": "功法契合(%d%%)" % int(fit), "value": snappedf(fit_pct, 0.1)},
		{"label": pill_label, "value": snappedf(pill_pct, 0.1)},
		{"label": "法宝镇魂(%s)" % art_cfg.name, "value": snappedf(art_pct, 0.1)},
		{"label": "机缘气运(%d)" % int(res.get("luck", 60)), "value": snappedf(luck_pct, 0.1)},
		{"label": "宗门灵气与心境", "value": snappedf(aura_xinjing_pct, 0.1)},
	]
	if seclude_pct > 0.0:
		items.append({"label": "闭关冲关潜修", "value": seclude_pct})
	if mastery_pct > 0.0:
		items.append({"label": "功法熟练度(%.0f%%)" % float(res.get("manual_mastery", 0.0)), "value": snappedf(mastery_pct, 0.1)})
	if not is_zero_approx(dao_heart_pct):
		items.append({"label": "道心澄澈(%d)" % int(res.get("dao_heart", 80.0)), "value": snappedf(dao_heart_pct, 0.1)})
	if flame_pct > 0.0:
		items.append({"label": "异火护道", "value": snappedf(flame_pct, 0.1)})
	if blood_bt_pct > 0.0:
		items.append({"label": "血脉护道(%s·%d成)" % [String(bstats_bt.short), int(bstats_bt.tenths)], "value": snappedf(blood_bt_pct, 0.1)})
	if extra_card_bonus > 0.0:
		items.append({"label": "护道卡牌/祠堂加持", "value": snappedf(extra_card_bonus, 0.1)})
	if injury_pen < 0.0:
		items.append({"label": "道伤隐患惩罚", "value": injury_pen})

	var total := base_pct + root_pct + body_pct + fit_pct + pill_pct + art_pct + luck_pct + aura_xinjing_pct + seclude_pct + mastery_pct + dao_heart_pct + flame_pct + blood_bt_pct + extra_card_bonus + injury_pen
	total = clampf(snappedf(total, 0.1), 5.0, 98.0)

	var warning := ""
	if not String(eval.get("clash_alert", "")).is_empty():
		warning = eval.clash_alert
	elif total < 45.0:
		warning = "破境概率偏低，强行冲关极易引发心魔反噬或天劫重创！"

	return {
		"chance_pct": total,
		"items": items,
		"is_major": is_major,
		"next_realm_id": next_realm_id,
		"next_realm_name": next_cfg.name,
		"next_sub_name": next_sub_name,
		"next_sub_idx": next_sub_idx,
		"warning": warning,
	}

static func attempt_resident_breakthrough(res: Dictionary, pill_id: String, sect_aura: float, rng: RandomNumberGenerator, use_flame_pill: bool = false, extra_card_bonus: float = 0.0, local_aura: float = -1.0) -> Dictionary:
	var bd := calculate_breakthrough_breakdown(res, pill_id, sect_aura, use_flame_pill, extra_card_bonus)
	if String(bd.next_realm_id).is_empty():
		return {"ok": false, "outcome": "maxed", "message": bd.warning, "breakdown": bd, "ascended": false}

	var chance := float(bd.chance_pct)
	var roll := rng.randf() * 100.0
	var old_realm := RealmData.normalize_realm_id(res.get("realm", "mortal"))
	var old_cfg := RealmData.get_realm(old_realm)
	var ascended := false

	if roll <= chance:
		var is_perfect := roll <= chance * 0.22
		res["realm"] = bd.next_realm_id
		res["sub_stage"] = int(bd.next_sub_idx)
		res["qi_exp"] = 0.0
		res["qi_req"] = RealmData.get_qi_requirement(bd.next_realm_id, int(bd.next_sub_idx))
		var new_cfg := RealmData.get_realm(bd.next_realm_id)
		res["max_lifespan"] = int(new_cfg.lifespan)
		res["shouyuan"] = int(new_cfg.lifespan)

		var core_note := ""
		var next_id := String(bd.next_realm_id)
		if next_id in ["zhuji", "jindan", "foundation", "core"]:
			var used_aura: float = local_aura if local_aura >= 0.0 else sect_aura
			var dao_h: float = float(res.get("dao_heart", 80.0))
			var r_id: String = String(res.get("root_id", res.get("root", "mortal_none")))
			var grade_info: Dictionary = AuraFieldSystem.evaluate_core_grade(used_aura, dao_h, r_id)
			var g_label: String = String(grade_info.get("label", "九品杂丹"))
			res["core_grade"] = int(grade_info.get("grade", 9))
			res["core_grade_label"] = g_label
			res["core_power_mult"] = float(grade_info.get("power_mult", 1.0))
			CharacterDramaSystem.add_memory(res, "破入%s，凝成【%s】" % [String(bd.next_realm_name), g_label], int(GameState.year), int(GameState.month))
			core_note = " 凝成【%s】！" % g_label

		if bool(old_cfg.get("ascends", false)) and bool(new_cfg.get("immortal", false)):
			ascended = true

		if is_perfect:
			res["shenshi"] = mini(99, int(res.get("shenshi", 60)) + 4)
			res["xinjing"] = mini(99, int(res.get("xinjing", 60)) + 3)
			var awakened := ""
			var rec: Array = res.get("recessive_genes", [])
			if res.get("physique", "mortal_body") == "mortal_body" and not rec.is_empty():
				awakened = String(rec[0])
				res["physique"] = awakened
				res["body"] = awakened
			var msg := "【大道顿悟·完美破境】%s 破入 %s·%s！神识与心境同步蜕变%s" % [res.name, bd.next_realm_name, bd.next_sub_name, core_note]
			if not awakened.is_empty():
				msg += "，并觉醒隐性体质【%s】！" % ProdigyData.PHYSIQUES.get(awakened, {}).get("label", awakened)
			return {"ok": true, "outcome": "perfect_epiphany", "message": msg, "breakdown": bd, "ascended": ascended}

		var ok_msg := "【水到渠成·破境成功】%s 顺利晋升 %s·%s！%s" % [res.name, bd.next_realm_name, bd.next_sub_name, core_note]
		return {"ok": true, "outcome": "success", "message": ok_msg, "breakdown": bd, "ascended": ascended}
	else:
		# Failure: either qi deviation (3 months injury, softened by high manual_mastery) or tribulation heavy/artifact save
		var art_id: String = res.get("artifact", "iron_gear")
		var art_save := float(ProdigyData.ARTIFACTS.get(art_id, {}).get("break_save", 0.0))
		var mastery := float(res.get("manual_mastery", 0.0))
		res["qi_exp"] = float(res.get("qi_exp", 0.0)) * (0.65 if mastery >= 50.0 else 0.45)
		if bool(bd.is_major) and rng.randf() * 100.0 > art_save * 4.0:
			res["injury_months"] = 4 if mastery >= 50.0 else 6
			res["xinjing"] = maxi(20, int(res.get("xinjing", 60)) - 6)
			return {
				"ok": false,
				"outcome": "tribulation_hurt",
				"message": "【天劫重创】%s 冲关失利遭天劫震伤（道伤 %d 月，修为跌落）！" % [res.name, int(res.injury_months)],
				"breakdown": bd,
				"ascended": false,
			}
		elif bool(bd.is_major) and not art_id.is_empty() and art_id != "iron_gear":
			res["injury_months"] = 1 if mastery >= 50.0 else 2
			return {
				"ok": false,
				"outcome": "artifact_saved",
				"message": "【法宝替劫保命】%s 突破遇阻，幸得本命法宝硬抗劫雷护住道基（轻伤 %d 月）！" % [res.name, int(res.injury_months)],
				"breakdown": bd,
				"ascended": false,
			}
		else:
			res["injury_months"] = 1 if mastery >= 50.0 else 3
			return {
				"ok": false,
				"outcome": "qi_deviation",
				"message": "【心魔反噬】%s 灵气逆流导致道伤 %d 月，可用回元丹疗伤后重整旗鼓。" % [res.name, int(res.injury_months)],
				"breakdown": bd,
				"ascended": false,
			}

static func check_body_temper_eligibility(res: Dictionary, core_tier: int, buildings: Array) -> Dictionary:
	var req_gengu: int = 55 if core_tier <= 1 else (68 if core_tier == 2 else 80)
	var reasons: Array[String] = []

	# Gate 1: Health, fortitude, and mind state
	var gengu_val: int = int(res.get("gengu", 0))
	var hstate: String = String(res.get("health_state", "healthy"))
	var inj_months: int = int(res.get("injury_months", 0))
	var mood_val: float = float(res.get("mood", 75.0))
	var g1 := true
	if gengu_val < req_gengu:
		g1 = false
		reasons.append("根骨不足（当前 %d，%d阶妖丹需 ≥ %d；可服淬体洗髓丹提升）" % [gengu_val, core_tier, req_gengu])
	if hstate == "elderly_frail":
		g1 = false
		reasons.append("年迈体衰，难以承受妖丹霸道血气")
	if hstate == "sick":
		g1 = false
		reasons.append("身患疾病，须先治愈方能淬体")
	if inj_months > 0:
		g1 = false
		reasons.append("道伤未愈（剩余 %d 月），强行淬体恐爆体而亡" % inj_months)
	if mood_val < 40.0:
		g1 = false
		reasons.append("情绪低落（当前 %.0f，需 ≥ 40）" % mood_val)

	# Gate 2: Body-tempering vessel
	var root_id: String = String(res.get("root_id", "mortal_none"))
	var body_id: String = String(res.get("physique", "mortal_body"))
	var vessel_bodies := ["ancient_sacred", "god_star", "ten_fiend", "supreme_bone", "god_remnant_resist", "flame_affinity"]
	var g2: bool = (root_id == "none_body") or (body_id in vessel_bodies) or bool(res.get("tempered_vessel", false))
	if not g2:
		reasons.append("肉身未启灵胚（需先服【淬体洗髓丹】洗骨，或具先天体魄/纯体脉）")

	# Gate 3: Body-tempering manual + facility
	var manual_id: String = String(res.get("manual", ""))
	var all_manuals_bt: Dictionary = ManualRegistryScript.get_all_manuals(0)
	var manual_cfg: Dictionary = all_manuals_bt.get(manual_id, ProdigyData.MANUALS.get(manual_id, {}))
	var has_body_manual: bool = bool(manual_cfg.get("is_body_temper", false))
	var has_facility := false
	for b in buildings:
		if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
			continue
		var bid := String(b.get("id", ""))
		if core_tier <= 1 and bid in ["body_dojo", "demon_pool"]:
			has_facility = true
			break
		elif core_tier >= 2 and bid == "demon_pool":
			has_facility = true
			break
	var g3: bool = has_body_manual and has_facility
	if not has_body_manual:
		reasons.append("未修习炼体功法（需授《蛮牛锻骨功》《百兽炼体诀》《万兽化丹淬体经》或《古神九星炼体诀》）")
	if not has_facility:
		var fac_name := "【武道体修馆】或【妖血炼体池】" if core_tier <= 1 else "【妖血炼体池】"
		reasons.append("缺少淬体阵坛设施（需建造%s）" % fac_name)

	return {
		"ok": g1 and g2 and g3,
		"reasons": reasons,
		"gate_health": g1,
		"gate_vessel": g2,
		"gate_facility": g3,
		"req_gengu": req_gengu,
	}

static func add_pill_toxicity(res: Dictionary, amount: float) -> void:
	res["pill_toxicity"] = clampf(float(res.get("pill_toxicity", 0.0)) + maxf(0.0, amount), 0.0, 100.0)

static func cleanse_pill_toxicity(res: Dictionary, amount: float) -> void:
	res["pill_toxicity"] = clampf(float(res.get("pill_toxicity", 0.0)) - maxf(0.0, amount), 0.0, 100.0)
