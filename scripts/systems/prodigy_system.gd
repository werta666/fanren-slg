extends RefCounted
## Disciple generation, manual/physique compatibility evaluation,
## Qi-deviation clash detection, and leapfrog battle assessment.

const RealmData := preload("res://scripts/data/realm_data.gd")
const DaoData := preload("res://scripts/data/dao_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const BodyCultivationData := preload("res://scripts/data/body_cultivation_data.gd")
const MortalMilitaryData := preload("res://scripts/data/mortal_military_data.gd")
const ManualRegistry := preload("res://scripts/systems/manual_registry.gd")


static func _lookup_manual_cfg(manual_id: String) -> Dictionary:
	if manual_id.is_empty():
		return {}
	if ProdigyData.MANUALS.has(manual_id):
		return ProdigyData.MANUALS[manual_id]
	return ManualRegistry.get_manual(manual_id, 0)

static func generate_disciple(uid: int, rng: RandomNumberGenerator, preferred_race: String = "", era: int = 2) -> Dictionary:
	var race := preferred_race
	if race == "" or not DaoData.RACES.has(race):
		var roll := rng.randf()
		if roll < 0.55:
			race = "human"
		elif roll < 0.72:
			race = "yao"
		elif roll < 0.87:
			race = "demon"
		else:
			race = "ghost"

	var cult_roots := ["five", "dual", "heaven", "mutant", "none_body"]
	var root_id := "five"
	if era <= 1:
		# Early eras (0~1): very rare immortal/heavenly roots, mostly five/hidden_wisp/none_body
		var er := rng.randf()
		if er < 0.02:
			root_id = "heaven"
		elif er < 0.04:
			root_id = "mutant"
		elif er < 0.18:
			root_id = "dual"
		elif er < 0.34:
			root_id = "none_body"
		else:
			root_id = "five"
	elif era == 2:
		var er2 := rng.randf()
		if er2 < 0.07:
			root_id = "heaven"
		elif er2 < 0.13:
			root_id = "mutant"
		elif er2 < 0.40:
			root_id = "dual"
		elif er2 < 0.56:
			root_id = "none_body"
		else:
			root_id = "five"
	else:
		root_id = _weighted_pick_subset(ProdigyData.SPIRIT_ROOTS, cult_roots, rng)
	if race == "demon" and rng.randf() < 0.55:
		root_id = "none_body"

	var body_id := "mortal_body"
	var rare_body_chance := 0.08 if era <= 1 else (0.28 if era == 2 else 0.52)
	if rng.randf() < rare_body_chance:
		body_id = _weighted_pick_subset(ProdigyData.PHYSIQUES, ProdigyData.PHYSIQUES.keys(), rng)

	# Starting/newly recruited disciples arrive with basic breath (or empty) until taught宗门传承
	var default_manual := "basic_breath"
	var default_artifact := ""

	var realm_id := "yinqi" if era == 0 else ("lianqi" if (era < 3 or rng.randf() < 0.72) else "zhuji")
	var realm_cfg := RealmData.get_realm(realm_id)
	var surname: String = ProdigyData.SURNAMES[rng.randi_range(0, ProdigyData.SURNAMES.size() - 1)]
	var gender := "男" if rng.randf() < 0.55 else "女"
	var given_pool: Array[String] = ProdigyData.GIVEN_NAMES_M if gender == "男" else ProdigyData.GIVEN_NAMES_F
	var full_name := surname + given_pool[rng.randi_range(0, given_pool.size() - 1)]
	var luck_val := rng.randi_range(45, 99)
	var pers_idx := rng.randi_range(0, ProdigyData.PERSONALITIES.size() - 1)
	var pers_id := String(ProdigyData.PERSONALITIES[pers_idx].get("id", "diligent"))
	var d := {
		"uid": uid,
		"name": full_name,
		"surname": surname,
		"gender": gender,
		"age": rng.randi_range(16, 26),
		"max_lifespan": int(realm_cfg.lifespan),
		"generation": 1,
		"father_id": -1,
		"mother_id": -1,
		"spouse_id": -1,
		"job": "cultivator",
		"race": race,
		"realm": realm_id,
		"sub_stage": 0,
		"root": root_id,
		"root_id": root_id,
		"body": body_id,
		"physique": body_id,
		"recessive_genes": [] as Array[String],
		"bloodline_type": "dragon" if (race == "yao" and (body_id == "ten_fiend" or rng.randf() < 0.28)) else ("phoenix" if (body_id == "flame_affinity" and rng.randf() < 0.45) else race),
		"bloodline_purity": 0.15 if body_id == "mortal_body" else 0.45,
		"manual": default_manual,
		"artifact": default_artifact,
		"bound_flame_id": "",
		"injury_months": 0,
		"empowered": false,
		"cultivator_order": "idle",
		"manual_mastery": 0.0,
		"dao_heart": 80.0,
		"personality": pers_id,
		"charm": rng.randi_range(35, 95),
		"mood": 75.0,
		"fatigue": 10.0,
		"health_state": "healthy",
		"illness_name": "",
		"tempered_vessel": false,
		"away_months": 0,
		"away_sect_id": "",
		"assigned_building_uid": -1,
		"relationships": {},
		"origin": "募徒入门",
		"wuxing": rng.randi_range(58, 98),
		"gengu": rng.randi_range(55, 98),
		"qiyun": luck_val,
		"luck": luck_val,
		"shenshi": rng.randi_range(50, 97),
		"xinjing": rng.randi_range(52, 96),
		"shouyuan": int(realm_cfg.lifespan),
		"qi_exp": 0.0,
		"qi_req": RealmData.get_qi_requirement(realm_id, 0),
		"exp": 0.0,
	}
	d["evaluation"] = evaluate(d)
	return d

static func evaluate(d: Dictionary, insight_bonus: float = 0.0) -> Dictionary:
	var race: String = d.get("race", "human")
	var root: String = d.get("root_id", d.get("root", "dual"))
	var body: String = d.get("physique", d.get("body", "mortal_body"))
	var realm_raw: String = d.get("realm", "lianqi")
	var realm: String = RealmData.normalize_realm_id(realm_raw)
	var sub_idx: int = int(d.get("sub_stage", 0))
	var manual: String = String(d.get("manual", ""))
	var artifact: String = String(d.get("artifact", ""))
	var flame_id: String = String(d.get("bound_flame_id", ""))

	var fit := 68 + int(round(insight_bonus * 0.25))
	var notes: Array[String] = []
	var clash_alert := ""

	match manual:
		"":
			fit -= 18
			notes.append("尚未修习宗门功法，建议先搜集功法玉简再行授法。")
		"basic_breath":
			if root in ["hidden_wisp", "five", "dual"]:
				fit += 6
			notes.append("《凡品粗浅吐纳诀》中正平和，无反噬之虞，但灵气转化效率偏低。")
		"qingshi_qi":
			if root in ["dual", "heaven", "mutant"]:
				fit += 14
				notes.append("黄阶剑气吐纳与灵根相合，适合筑基前稳步积蓄。")
			elif root in ["none_body", "mortal_none"]:
				fit -= 24
				clash_alert = "【无灵根受阻】《青石炼气诀》需引动天地灵气，纯体脉或凡胎难以驱动。"
		"houtu_qi":
			if root in ["five", "dual", "hidden_wisp"]:
				fit += 15
				notes.append("厚土引气功最擅梳理驳杂灵根，修炼根基极为稳固。")
			elif root == "none_body":
				fit -= 20
		"bull_bone":
			if root == "none_body" or body in ["ancient_sacred", "god_star", "ten_fiend", "supreme_bone"]:
				fit += 18
				notes.append("蛮牛锻骨功专淬气血筋骨，乃是入门炼体叩开大道的扎实法门。")
			elif body == "yin_curse":
				fit -= 24
				clash_alert = "【气血寒冲】太阴绝脉修习阳刚锻骨法门略显吃力。"
		"hundred_beast_body":
			if race == "yao" or root == "none_body" or body in ["ten_fiend", "ancient_sacred", "god_star", "supreme_bone"]:
				fit += 22
				notes.append("百兽精血淬体诀极契妖血与纯体之躯，越战气血越盛。")
			elif body == "yin_curse":
				fit -= 28
				clash_alert = "【阴寒排斥】太阴绝脉难化百兽燥血。"
		"wan_shou_body":
			if race == "yao" or root == "none_body" or body in ["ten_fiend", "ancient_sacred", "god_star", "supreme_bone"]:
				fit += 26
				notes.append("万兽化丹淬体经堪比太古体修宝典，无灵根亦可气血化丹！")
			elif body == "yin_curse":
				fit -= 32
				clash_alert = "【妖丹暴血反噬】太阴绝脉极易被万兽煞气冲伤心脉！"
		"sword_void":
			if root == "mutant" or root == "heaven":
				fit += 24
				notes.append("剑脉/天灵根直通《太虚斩仙剑经》，剑意自生！")
			if body in ["supreme_bone", "dao_embryo", "double_pupil", "tianni_luck"]:
				fit += 10
			if body == "yin_curse":
				fit -= 44
				clash_alert = "【阴阳相冲警告】太阴绝脉强修至刚剑经，经脉随时可能撕裂，极易走火入魔！"
			if root == "none_body" or root == "mortal_none":
				fit -= 46
				clash_alert = "【无灵根绝路】无灵根体脉无法御使灵气飞剑，强练剑经极易反噬！"
			if artifact == "flying_sword":
				fit += 6
				notes.append("本命飞剑共鸣，剑气威能 +25%。")
		"god_nine":
			if race == "demon" or body in ["god_star", "ancient_sacred", "god_remnant_resist"] or root == "none_body":
				fit += 28
				notes.append("无视灵根缺陷！肉身星点或圣体与古神帝经完美契合。")
			elif body == "yin_curse":
				fit -= 32
				clash_alert = "【气血反噬预警】阴寒体脉难以承受古神星力淬炼！"
			if artifact == "star_halberd":
				fit += 6
				notes.append("碎星古神戟完美发挥一力破万法之威。")
		"kunpeng":
			if race == "yao" or body == "ten_fiend":
				fit += 28
				notes.append("十凶遗血返祖！鲲鹏宝术自带跨界极速与爆发。")
			elif root == "none_body":
				fit -= 20
				notes.append("纯古神体修演练妖族宝术略显生涩。")
			if artifact == "demon_tower":
				fit += 6
		"soul_banner":
			if race == "ghost" or body == "yin_curse":
				fit += 30
				notes.append("太阴绝脉或幽冥血脉竟成无上良才！阴煞神识暴涨。")
			elif body == "ancient_sacred":
				fit -= 40
				clash_alert = "【至阳克阴】荒古圣体金色气血震散尊魂阴煞，强修此经道基崩毁！"
			if artifact == "soul_flag":
				fit += 8
				notes.append("尊魂主幡认主，百鬼护体！")
		"chaos_five":
			if root == "five" or root == "hidden_wisp":
				fit = 96
				notes.append("【废柴逆天改命】五行伪灵根与《玄黄混沌归元经》绝配！破除全部修炼枷锁！")
			elif root == "dual" or body == "dao_embryo":
				fit += 18
			elif root == "none_body" or root == "mortal_none":
				fit -= 35
				clash_alert = "【无根难引混沌】无灵根体脉无法流转五行灵气。"
		"wood_elixir":
			if root in ["heaven", "dual"] or body in ["dao_embryo", "flame_affinity"]:
				fit += 20
				notes.append("长生丹道浑厚绵长，大幅延寿并稳固突破心境。")
			if race == "demon" or race == "ghost":
				fit -= 25
				clash_alert = "【道统排异】魔煞/幽冥之躯排斥至纯青木生机，修为停滞。"
			if artifact == "pill_cauldron":
				fit += 8
				notes.append("九转丹炉相得益彰，全宗丹药品质 +1 阶。")
		"dragon_scale_art", "dragon_king_sutra", "ancestral_dragon_immortal":
			fit += 22
			notes.append("太古龙化宝诀直契真龙脉络，肉身攻防随着血脉成数同步攀升！")
		"human_celestial_dao":
			fit += 24
			notes.append("《太初人皇万法书》引动万法通明，道胎无暇！")
		"yao_ten_fiend_canon":
			fit += 24
			notes.append("十凶祖经返祖轰鸣，战意与妖血共振！")
		"demon_nine_star_edict":
			fit += 24
			notes.append("九星古神极躯开天！无视灵脉枯竭！")
		"ghost_six_paths_sutra":
			fit += 24
			notes.append("六道轮回冥尊魂域展开，摄魂养战！")
		"phoenix_nirvana_script":
			fit += 24
			notes.append("真凰涅槃神火缭绕，延寿丹火双成！")
		_:
			var dyn_m: Dictionary = _lookup_manual_cfg(manual)
			if not dyn_m.is_empty():
				var d_school := String(dyn_m.get("school", "arcane"))
				var d_dao := String(dyn_m.get("dao", ""))
				var d_tier := int(dyn_m.get("grade_tier", 0))
				var d_body := bool(dyn_m.get("is_body_temper", false))
				var d_name := String(dyn_m.get("name", manual))
				if d_body or d_school in ["body", "pangu", "witch"]:
					if root == "none_body" or race == "demon" or body in ["ancient_sacred", "god_star", "ten_fiend", "supreme_bone", "god_remnant_resist"]:
						fit += 22
						notes.append("%s直契炼体根骨，气血战意大涨！" % d_name)
					elif body == "yin_curse" and d_school != "witch":
						fit -= 18
						clash_alert = "【气血相冲】太阴绝脉修习刚猛体诀略显吃力。"
					else:
						fit += 8
				elif d_school in ["sword", "thunder"]:
					if root in ["mutant", "heaven"]:
						fit += 22
						notes.append("天灵/雷剑灵根直契%s，攻伐锋芒倍增！" % d_name)
					elif root == "dual":
						fit += 12
					elif root in ["none_body", "mortal_none"]:
						fit -= 26
						clash_alert = "【无灵根受阻】%s需灵气御锋，无灵根难以施展。" % d_name
					if body in ["supreme_bone", "double_pupil", "dao_embryo", "tianni_luck"]:
						fit += 8
				elif d_school in ["fire", "alchemy"]:
					if body in ["flame_affinity", "dao_embryo"] or root in ["heaven", "dual"]:
						fit += 20
						notes.append("%s火元丹道浑厚，与资质相得益彰！" % d_name)
					elif body == "yin_curse":
						fit -= 24
						clash_alert = "【水火相冲】太阴寒脉修习炽火丹道易生反噬。"
					elif root in ["none_body", "mortal_none"]:
						fit -= 20
				elif d_school in ["ice", "shadow"]:
					if body == "yin_curse" or race == "ghost" or root in ["heaven", "mutant", "dual"]:
						fit += 20
						notes.append("%s寒渊幽冥气机与修士血脉契合甚佳！" % d_name)
					elif body == "ancient_sacred" and d_school == "shadow":
						fit -= 24
						clash_alert = "【至阳排阴】荒古圣体刚阳气血排斥幽冥阴煞。"
					elif root in ["none_body", "mortal_none"]:
						fit -= 20
				elif d_school == "wood":
					if race == "yao" or root in ["heaven", "dual"] or body in ["dao_embryo", "ten_fiend"]:
						fit += 18
						notes.append("%s草木生机/驭灵共鸣，吐纳延寿双成！" % d_name)
					elif root in ["none_body", "mortal_none"]:
						fit -= 18
				else:
					# holy / array / arcane
					if body in ["dao_embryo", "double_pupil", "tianni_luck"] or root in ["heaven", "dual", "mutant"]:
						fit += 18
						notes.append("%s玄法阵韵与灵根道胎极为投契！" % d_name)
					elif root in ["none_body", "mortal_none"]:
						fit -= 22
				if d_tier >= 12:
					fit += 6
				elif d_tier >= 6:
					fit += 3
				var art_match_cfg: Dictionary = ProdigyData.ARTIFACTS.get(artifact, {})
				if not d_dao.is_empty() and String(art_match_cfg.get("dao", "")) == d_dao:
					fit += 6
					notes.append("本命法宝【%s】与%s共鸣，战力更进一步。" % [String(art_match_cfg.get("name", artifact)), d_dao])

	var bstats := BloodlineData.get_bloodline_stats(d)
	var manual_cfg_chk: Dictionary = _lookup_manual_cfg(manual)
	if not manual_cfg_chk.is_empty():
		var gate_m := BloodlineData.can_learn_manual(d, manual_cfg_chk)
		if not bool(gate_m.get("ok", true)):
			fit -= 36
			if clash_alert.is_empty():
				clash_alert = "【血脉锁限】" + String(gate_m.get("reason", ""))
		elif int(bstats.get("tenths", 1)) >= 7:
			fit += 6
			notes.append("%s（%d成%s）加持，天赋【%s】增幅 +%.0f%%。" % [
				String(bstats.type_name), int(bstats.tenths), String(bstats.tier_name),
				String(bstats.talent_name), float(bstats.bonus_pct)
			])

	if body == "god_remnant_resist" and not clash_alert.is_empty():
		fit += 16
		notes.append("【净灭抗劫躯】压制部分功法反噬！")

	fit = clampi(fit, 12, 99)
	var fit_grade := "水到渠成（良师益徒）"
	var fit_tone := "jade"
	if fit >= 90:
		fit_grade = "大道天成（功法共鸣）"
		fit_tone = "gold"
	elif fit >= 70:
		fit_grade = "水到渠成（良师益徒）"
		fit_tone = "jade"
	elif fit >= 45:
		fit_grade = "事倍功半（心魔隐患）"
		fit_tone = "demon"
	else:
		fit_grade = "相冲反噬（走火入魔预警！）"
		fit_tone = "cinnabar"

	var rm: Dictionary = ProdigyData.SPIRIT_ROOTS.get(root, ProdigyData.SPIRIT_ROOTS["mortal_none"])
	var bm: Dictionary = ProdigyData.PHYSIQUES.get(body, ProdigyData.PHYSIQUES["mortal_body"])
	var realm_cfg: Dictionary = RealmData.get_realm(realm)
	var manual_cfg: Dictionary = _lookup_manual_cfg(manual)
	var manual_qi_mult: float = float(manual_cfg.get("qi_mult", 0.65 if manual.is_empty() else 1.0))
	var art_cfg: Dictionary = ProdigyData.ARTIFACTS.get(artifact, {"name": "未佩法宝", "bonus_power": 1.0, "qi_bonus": 0.0, "break_save": 0.0})
	var flame_mult := 1.0
	if not flame_id.is_empty() and AlchemyFlameData.HEAVENLY_FLAMES.has(flame_id):
		flame_mult = float(AlchemyFlameData.HEAVENLY_FLAMES[flame_id].get("power_mult", 1.0))

	var base_p: float = float(realm_cfg.get("power", 25)) * (1.0 + 0.12 * float(sub_idx))
	var blood_combat_mult := (float(bstats.get("atk_mult", 1.0)) + float(bstats.get("def_mult", 1.0))) * 0.5
	var body_cult := BodyCultivationData.get_body_power_bonus(d)
	var body_flat := int(body_cult.get("flat_power", 0))
	if body_flat > 0:
		notes.append("盘古炼体【%s】提供 +%d 保底战力（一力破万法）。" % [String(body_cult.get("tier_name", "")), body_flat])
	var qi_power := int(round(base_p * float(bm.get("power", 1.0)) * (0.45 + float(fit) / 110.0) * maxf(0.5, 1.0 + float(rm.get("bonus", 0)) / 100.0) * float(art_cfg.get("bonus_power", 1.0)) * (0.85 + 0.15 * manual_qi_mult) * flame_mult * blood_combat_mult))
	var core_mult: float = clampf(float(d.get("core_power_mult", 1.0)), 1.0, 2.0)
	var core_label: String = String(d.get("core_grade_label", ""))
	if not core_label.is_empty():
		notes.append("结丹品阶【%s】（战力 ×%.2f）。" % [core_label, core_mult])
	var troop_id: String = String(d.get("mortal_troop", "none"))
	var troop_mult: float = 1.0
	if troop_id != "none" and not troop_id.is_empty():
		var tcfg: Dictionary = MortalMilitaryData.get_troop(troop_id)
		troop_mult = float(tcfg.get("power_mult", 1.0))
		notes.append("凡俗重装【%s】（战力 ×%.2f）。" % [String(tcfg.get("name", troop_id)), troop_mult])
	var final_power: int = int(round(float(qi_power + body_flat) * core_mult * troop_mult))
	var train_speed: float = float(rm.get("speed", 0.0)) * float(bm.get("qi_mult", 1.0)) * manual_qi_mult * (float(fit) / 75.0) * float(bstats.get("qi_mult", 1.0))
	var can_leap: bool = (bool(bm.get("leap", false)) and fit >= 78) or (root == "five" and manual == "chaos_five") or int(bstats.get("tenths", 1)) >= 8
	var mastery_cap: float = BloodlineData.get_manual_mastery_cap(d, manual_cfg)

	var tier_title := "寻常凡庸"
	if realm == "mortal":
		tier_title = "凡俗中人"
	elif final_power >= 12000 or (bool(bm.get("leap", false)) and fit >= 90):
		tier_title = "少年大帝之姿（绝世妖孽）"
	elif fit >= 78 and float(bm.get("power", 1.0)) >= 1.45:
		tier_title = "镇宗天骄（同阶无敌）"
	elif fit >= 65:
		tier_title = "人中俊杰（内门脊梁）"
	elif fit < 45:
		tier_title = "道基受损 · 亟待改功重修"

	return {
		"fit": fit,
		"fit_grade": fit_grade,
		"fit_tone": fit_tone,
		"tier_title": tier_title,
		"power": final_power,
		"train_speed": snappedf(train_speed, 0.01),
		"can_leap": can_leap,
		"clash_alert": clash_alert,
		"notes": " ".join(notes) if not notes.is_empty() else "当前配置平稳，建议匹配更契合灵根的功法或本命法宝。",
		"spell": bm.get("spell", "无先天异象"),
		"bloodline": bstats,
		"atk_mult": float(bstats.get("atk_mult", 1.0)),
		"def_mult": float(bstats.get("def_mult", 1.0)),
		"mastery_cap": mastery_cap,
		"core_grade_label": core_label,
	}

static func preview_manual_fit(resident: Dictionary, manual_id: String) -> Dictionary:
	var copy := resident.duplicate(false)
	copy["manual"] = manual_id
	var manual_cfg: Dictionary = _lookup_manual_cfg(manual_id)
	var gate := BloodlineData.can_learn_manual(copy, manual_cfg)
	var allowed := bool(gate.get("ok", true))
	var ev := evaluate(copy)
	var reason := String(gate.get("reason", ""))
	if reason.is_empty():
		reason = String(ev.get("clash_alert", ""))
	return {
		"fit": int(ev.get("fit", 60)),
		"fit_grade": String(ev.get("fit_grade", "")),
		"fit_tone": String(ev.get("fit_tone", "jade")),
		"allowed": allowed,
		"reason": reason,
	}

static func _weighted_pick_subset(table: Dictionary, keys: Array, rng: RandomNumberGenerator) -> String:
	var total := 0.0
	for k in keys:
		if table.has(k):
			total += float(table[k].get("weight", 10))
	if total <= 0.0:
		return String(keys[0])
	var roll := rng.randf() * total
	var acc := 0.0
	for k in keys:
		if not table.has(k):
			continue
		acc += float(table[k].get("weight", 10))
		if roll <= acc:
			return String(k)
	return String(keys[0])
