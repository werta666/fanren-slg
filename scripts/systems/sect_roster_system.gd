extends RefCounted
class_name SectRosterSystem
## Builds, enriches, queries, and converts Sect Masters, Elders, and Sect Prodigies
## across all 121 sects (81 fixed + 40 procedural minor sects).

const SectRosterData := preload("res://scripts/data/sect_roster_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const CombatTraitsData := preload("res://scripts/data/combat_traits_data.gd")
const ProdigySystem := preload("res://scripts/systems/prodigy_system.gd")
const RealmStatsSystem := preload("res://scripts/systems/realm_stats_system.gd")
const ManualRegistry := preload("res://scripts/systems/manual_registry.gd")


static func _make_rng(seed_val: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absi(seed_val)) + 7919
	return rng


static func _personality_label(pers_id: String) -> String:
	for p in ProdigyData.PERSONALITIES:
		if String(p.get("id", "")) == pers_id:
			return String(p.get("label", pers_id))
	return "沉稳内敛"


static func _collect_sect_manual_ids(sect: Dictionary, all_manuals: Dictionary) -> Array[String]:
	var sid := String(sect.get("id", ""))
	var out: Array[String] = []
	var seen: Dictionary = {}
	# 1) Direct sect_id bound signature manuals (highest tier first)
	var direct: Array[Dictionary] = []
	for mid_v in all_manuals.keys():
		var m: Dictionary = all_manuals[mid_v]
		if String(m.get("sect_id", "")) == sid:
			direct.append(m)
	direct.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("grade_tier", 0)) > int(b.get("grade_tier", 0))
	)
	for dm in direct:
		var did := String(dm.get("id", ""))
		if not did.is_empty() and not seen.has(did):
			seen[did] = true
			out.append(did)

	# 2) Sect's 6-rank manual_library (grand -> initiate)
	var lib: Dictionary = sect.get("manual_library", {})
	var ranks_desc := ["grand", "core", "inner", "outer", "advanced", "initiate"]
	for rk in ranks_desc:
		var arr: Variant = lib.get(rk, [])
		if typeof(arr) == TYPE_ARRAY:
			for m in arr:
				if typeof(m) == TYPE_DICTIONARY:
					var mid := String(m.get("id", ""))
					if not mid.is_empty() and not seen.has(mid) and all_manuals.has(mid):
						seen[mid] = true
						out.append(mid)
	if out.is_empty():
		out.append("basic_breath")
	return out


static func _pick_manual_for_role(sect_manuals: Array[String], role: String, idx: int) -> String:
	if sect_manuals.is_empty():
		return "basic_breath"
	var n := sect_manuals.size()
	match role:
		"sect_master":
			return sect_manuals[0]
		"grand_elder":
			return sect_manuals[mini(1, n - 1)]
		"elder":
			return sect_manuals[mini(1 + (idx % maxi(1, mini(2, n))), n - 1)]
		_:
			# Prodigies train high/core or inner sect manuals
			return sect_manuals[mini(idx % maxi(1, mini(3, n)), n - 1)]


static func _pick_secondary_manuals(sect_manuals: Array[String], primary_id: String, max_count: int) -> Array[String]:
	var out: Array[String] = []
	for mid in sect_manuals:
		if mid != primary_id and not out.has(mid):
			out.append(mid)
			if out.size() >= max_count:
				break
	return out


static func _pick_race_for_school(school: String, rng: RandomNumberGenerator) -> String:
	match school:
		"shadow":
			return "ghost" if rng.randf() < 0.55 else ("demon" if rng.randf() < 0.35 else "human")
		"body":
			return "demon" if rng.randf() < 0.30 else "human"
		"wood":
			return "yao" if rng.randf() < 0.40 else "human"
		_:
			return "human" if rng.randf() < 0.84 else ("yao" if rng.randf() < 0.5 else "demon")


static func _pick_bloodline_for_npc(race: String, school: String, physique: String) -> String:
	if physique == "ten_fiend":
		return "dragon"
	if physique == "flame_affinity" or school == "fire":
		return "phoenix" if race != "ghost" else "ghost"
	if physique == "ancient_sacred" or physique == "god_star":
		return "demon" if race == "demon" else "human"
	if race == "ghost" or school == "shadow":
		return "ghost"
	if race == "yao":
		return "yao"
	if race == "demon":
		return "demon"
	return "human"


static func _pick_physique_for_role(tier: String, role: String, school: String, rng: RandomNumberGenerator) -> String:
	var chance := 0.10
	match tier:
		"supreme":
			chance = 0.90 if role != "elder" else 0.55
		"upstream":
			chance = 0.72 if role in ["sect_master", "prodigy"] else 0.30
		"midstream":
			chance = 0.42 if role == "prodigy" else (0.30 if role == "sect_master" else 0.12)
		"downstream":
			chance = 0.22 if role == "prodigy" else 0.08
		_:
			chance = 0.14 if role == "prodigy" else 0.04
	if rng.randf() > chance:
		return "mortal_body"
	var school_pool: Dictionary = {
		"sword": ["supreme_bone", "dao_embryo", "double_pupil", "tianni_luck"],
		"body": ["ancient_sacred", "god_star", "god_remnant_resist", "supreme_bone"],
		"fire": ["flame_affinity", "ten_fiend", "tianni_luck"],
		"ice": ["yin_curse", "dao_embryo", "god_remnant_resist"],
		"thunder": ["supreme_bone", "god_remnant_resist", "tianni_luck"],
		"wood": ["dao_embryo", "ten_fiend", "tianni_luck"],
		"shadow": ["yin_curse", "double_pupil", "supreme_bone"],
		"holy": ["dao_embryo", "tianni_luck", "god_remnant_resist"],
		"alchemy": ["flame_affinity", "dao_embryo", "tianni_luck"],
		"array": ["double_pupil", "dao_embryo", "tianni_luck"],
		"arcane": ["dao_embryo", "double_pupil", "tianni_luck"],
	}
	var pool: Array = school_pool.get(school, ["dao_embryo", "supreme_bone", "tianni_luck"])
	return String(pool[rng.randi_range(0, pool.size() - 1)])


static func _pick_root_for_role(tier: String, role: String, school: String, rng: RandomNumberGenerator) -> String:
	if school == "body" and rng.randf() < 0.45:
		return "none_body"
	match tier:
		"supreme":
			return "mutant" if (school in ["sword", "thunder", "shadow"] and rng.randf() < 0.55) else "heaven"
		"upstream":
			if role in ["sect_master", "prodigy"]:
				return "mutant" if (school in ["sword", "thunder"] and rng.randf() < 0.45) else "heaven"
			return "heaven" if rng.randf() < 0.45 else "dual"
		"midstream":
			if role == "prodigy":
				return "heaven" if rng.randf() < 0.50 else ("mutant" if rng.randf() < 0.35 else "dual")
			return "dual" if rng.randf() < 0.70 else "heaven"
		"downstream":
			if role == "prodigy":
				return "dual" if rng.randf() < 0.65 else "heaven"
			return "dual" if rng.randf() < 0.55 else "five"
		_:
			if role == "prodigy":
				return "dual" if rng.randf() < 0.60 else "five"
			return "five" if rng.randf() < 0.65 else "dual"


static func _pick_realm_and_age(tier: String, role: String, grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var realm := "zhuji"
	var sub := 1
	var age := 30
	match tier:
		"supreme":
			match role:
				"sect_master":
					realm = "dujie"
					sub = rng.randi_range(1, 3)
					age = rng.randi_range(1800, 3200)
				"grand_elder":
					realm = "dacheng"
					sub = rng.randi_range(0, 2)
					age = rng.randi_range(2400, 3800)
				"elder":
					realm = "heti" if rng.randf() < 0.6 else "lianxu"
					sub = rng.randi_range(0, 2)
					age = rng.randi_range(680, 1200)
				_:
					realm = "yuanying" if rng.randf() < 0.55 else "jindan"
					sub = rng.randi_range(1, 3)
					age = rng.randi_range(24, 42)
		"upstream":
			match role:
				"sect_master":
					realm = "heti" if grade <= 2 else "lianxu"
					sub = rng.randi_range(1, 3)
					age = rng.randi_range(1100, 1900)
				"elder":
					realm = "huashen"
					sub = rng.randi_range(0, 2)
					age = rng.randi_range(520, 860)
				_:
					realm = "jindan"
					sub = rng.randi_range(1, 3)
					age = rng.randi_range(22, 36)
		"midstream":
			match role:
				"sect_master":
					realm = "huashen" if grade <= 4 else "yuanying"
					sub = rng.randi_range(0, 3) if realm == "yuanying" else rng.randi_range(0, 1)
					age = rng.randi_range(360, 720)
				"elder":
					realm = "jindan"
					sub = rng.randi_range(0, 3)
					age = rng.randi_range(160, 340)
				_:
					realm = "zhuji" if rng.randf() < 0.72 else "jindan"
					sub = rng.randi_range(1, 3) if realm == "zhuji" else 0
					age = rng.randi_range(19, 32)
		"downstream":
			match role:
				"sect_master":
					realm = "jindan" if grade <= 7 else "zhuji"
					sub = rng.randi_range(0, 1) if realm == "jindan" else rng.randi_range(2, 3)
					age = rng.randi_range(140, 280)
				"elder":
					realm = "zhuji" if grade <= 8 else "lianqi"
					sub = rng.randi_range(0, 2) if realm == "zhuji" else rng.randi_range(6, 8)
					age = rng.randi_range(75, 150)
				_:
					realm = "zhuji" if (grade <= 7 and rng.randf() < 0.45) else "lianqi"
					sub = 0 if realm == "zhuji" else rng.randi_range(6, 8)
					age = rng.randi_range(17, 25)
		_:
			# Procedural minor sects
			match role:
				"sect_master":
					realm = "zhuji"
					sub = rng.randi_range(0, 2)
					age = rng.randi_range(95, 195)
				"elder":
					realm = "lianqi" if grade >= 9 else ("zhuji" if rng.randf() < 0.4 else "lianqi")
					sub = 0 if realm == "zhuji" else rng.randi_range(5, 8)
					age = rng.randi_range(60, 115)
				_:
					realm = "lianqi"
					sub = rng.randi_range(4, 8)
					age = rng.randi_range(16, 24)
	return {"realm": realm, "sub_stage": sub, "age": age}


static func _enrich_npc(raw: Dictionary, sect: Dictionary, all_manuals: Dictionary) -> Dictionary:
	var npc := raw.duplicate(true)
	var realm_id := RealmData.normalize_realm_id(String(npc.get("realm", "lianqi")))
	npc["realm"] = realm_id
	var rcfg := RealmData.get_realm(realm_id)
	var sub_idx := clampi(int(npc.get("sub_stage", 0)), 0, maxi(0, (rcfg.get("sub_stages", ["初"]) as Array).size() - 1))
	npc["sub_stage"] = sub_idx
	npc["max_lifespan"] = int(rcfg.get("lifespan", 125))
	npc["shouyuan"] = int(rcfg.get("lifespan", 125))
	npc["qi_req"] = RealmData.get_qi_requirement(realm_id, sub_idx)

	var root_id := String(npc.get("root_id", "dual"))
	if not ProdigyData.SPIRIT_ROOTS.has(root_id):
		root_id = "dual"
	npc["root_id"] = root_id
	npc["root"] = root_id

	var phys := String(npc.get("physique", "mortal_body"))
	if not ProdigyData.PHYSIQUES.has(phys):
		phys = "mortal_body"
	npc["physique"] = phys
	npc["body"] = phys

	var manual_id := String(npc.get("manual", "basic_breath"))
	if not all_manuals.has(manual_id):
		var fallback_list := _collect_sect_manual_ids(sect, all_manuals)
		manual_id = fallback_list[0] if not fallback_list.is_empty() else "basic_breath"
	npc["manual"] = manual_id

	var art_id := String(npc.get("artifact", ""))
	if not art_id.is_empty() and not ProdigyData.ARTIFACTS.has(art_id):
		art_id = ""
	npc["artifact"] = art_id

	var flame_id := String(npc.get("bound_flame_id", ""))
	if not flame_id.is_empty() and not AlchemyFlameData.HEAVENLY_FLAMES.has(flame_id):
		flame_id = ""
	npc["bound_flame_id"] = flame_id

	# Compute live evaluation & unit stats
	var ev := ProdigySystem.evaluate(npc)
	var ustats := RealmStatsSystem.compute_unit_stats(npc, all_manuals)
	var mdict: Dictionary = all_manuals.get(manual_id, {})
	var dao := String(mdict.get("dao", "剑道"))
	var ctrait: Dictionary = CombatTraitsData.DAO_TRAITS.get(dao, CombatTraitsData.DAO_TRAITS["剑道"]).duplicate(true)
	var bstats: Dictionary = ev.get("bloodline", BloodlineData.get_bloodline_stats(npc))
	var role := String(npc.get("role", "elder"))

	npc["sect_id"] = String(sect.get("id", npc.get("sect_id", "")))
	npc["sect_name"] = String(sect.get("name", npc.get("sect_name", "修仙宗门")))
	npc["sect_tier"] = String(sect.get("tier", "downstream"))
	npc["sect_grade"] = int(sect.get("grade", 9))
	npc["role_label"] = String(SectRosterData.ROLE_LABELS.get(role, "长老"))
	npc["role_color"] = String(SectRosterData.ROLE_COLORS.get(role, "#6dd3a8"))
	npc["realm_name"] = String(rcfg.get("name", realm_id))
	npc["sub_stage_name"] = RealmData.get_sub_stage_name(realm_id, sub_idx)
	npc["root_label"] = String(ProdigyData.SPIRIT_ROOTS.get(root_id, {}).get("label", root_id))
	npc["physique_label"] = String(ProdigyData.PHYSIQUES.get(phys, {}).get("label", phys))
	npc["personality_label"] = _personality_label(String(npc.get("personality", "diligent")))
	npc["manual_name"] = String(mdict.get("name", manual_id))
	npc["manual_grade"] = String(mdict.get("grade", "凡品"))
	npc["manual_dao"] = dao
	npc["artifact_name"] = String(ProdigyData.ARTIFACTS.get(art_id, {}).get("name", "未佩法宝")) if not art_id.is_empty() else "未佩法宝"
	npc["flame_name"] = String(AlchemyFlameData.HEAVENLY_FLAMES.get(flame_id, {}).get("name", "")) if not flame_id.is_empty() else ""
	npc["bloodline_badge"] = String(bstats.get("badge_text", ""))
	npc["evaluation"] = ev
	npc["power"] = int(ev.get("power", 100))
	npc["fit"] = int(ev.get("fit", 75))
	npc["fit_grade"] = String(ev.get("fit_grade", ""))
	npc["tier_title"] = String(ev.get("tier_title", ""))
	npc["can_leap"] = bool(ev.get("can_leap", false))
	npc["unit_stats"] = ustats
	npc["max_hp"] = float(ustats.get("max_hp", 100.0))
	npc["max_mp"] = float(ustats.get("max_mp", 50.0))
	npc["atk_bonus"] = float(ustats.get("atk_bonus", 0.0))
	npc["combat_trait"] = ctrait
	return npc


static func _build_curated_npc(row: Array, sect: Dictionary, all_manuals: Dictionary) -> Dictionary:
	var stats: Array = row[20]
	var sec_arr: Array[String] = []
	for sm in (row[16] as Array):
		sec_arr.append(String(sm))
	var raw := {
		"id": String(row[0]),
		"sect_id": String(row[1]),
		"role": String(row[2]),
		"role_title": String(row[3]),
		"name": String(row[4]),
		"epithet": String(row[5]),
		"gender": String(row[6]),
		"age": int(row[7]),
		"race": String(row[8]),
		"realm": String(row[9]),
		"sub_stage": int(row[10]),
		"root_id": String(row[11]),
		"physique": String(row[12]),
		"bloodline_type": String(row[13]),
		"bloodline_purity": float(row[14]),
		"manual": String(row[15]),
		"secondary_manuals": sec_arr,
		"artifact": String(row[17]),
		"bound_flame_id": String(row[18]),
		"personality": String(row[19]),
		"wuxing": int(stats[0]),
		"gengu": int(stats[1]),
		"qiyun": int(stats[2]),
		"luck": int(stats[2]),
		"shenshi": int(stats[3]),
		"xinjing": int(stats[4]),
		"charm": int(stats[5]),
		"dao_heart": float(row[21]),
		"manual_mastery": float(row[22]),
		"bio": String(row[23]),
		"is_curated": true,
	}
	return _enrich_npc(raw, sect, all_manuals)


static func _generate_procedural_npc(sect: Dictionary, role: String, idx: int, rng: RandomNumberGenerator, used_names: Dictionary, sect_manuals: Array[String], all_manuals: Dictionary) -> Dictionary:
	var sid := String(sect.get("id", "sect"))
	var sname := String(sect.get("name", "宗门"))
	var tier := String(sect.get("tier", "downstream"))
	var grade := int(sect.get("grade", 9))
	var school := String(sect.get("school", "sword"))

	var gender := "男" if rng.randf() < 0.56 else "女"
	var full_name := ""
	var surname := "林"
	for _attempt in range(24):
		surname = ProdigyData.SURNAMES[rng.randi_range(0, ProdigyData.SURNAMES.size() - 1)]
		var gpool: Array[String] = ProdigyData.GIVEN_NAMES_M if gender == "男" else ProdigyData.GIVEN_NAMES_F
		var cand := surname + gpool[rng.randi_range(0, gpool.size() - 1)]
		if not used_names.has(cand):
			full_name = cand
			used_names[cand] = true
			break
	if full_name.is_empty():
		full_name = surname + ("玄" if gender == "男" else "霜") + str(idx + 1)

	var title_pool: Array = []
	match role:
		"sect_master":
			title_pool = SectRosterData.SCHOOL_MASTER_TITLES.get(school, ["宗门掌门"])
		"grand_elder":
			title_pool = ["太上大长老", "护山老祖"]
		"elder":
			title_pool = SectRosterData.SCHOOL_ELDER_TITLES.get(school, ["执事长老"])
		_:
			title_pool = SectRosterData.SCHOOL_PRODIGY_TITLES.get(school, ["宗门天骄"])
	var role_title := String(title_pool[idx % title_pool.size()])

	var ra := _pick_realm_and_age(tier, role, grade, rng)
	var race := _pick_race_for_school(school, rng)
	var root_id := _pick_root_for_role(tier, role, school, rng)
	var phys := _pick_physique_for_role(tier, role, school, rng)
	var btype := _pick_bloodline_for_npc(race, school, phys)

	var base_purity := 0.24
	match tier:
		"supreme": base_purity = 0.78
		"upstream": base_purity = 0.65
		"midstream": base_purity = 0.48
		"downstream": base_purity = 0.30
		_: base_purity = 0.22
	if role in ["sect_master", "prodigy"]:
		base_purity += 0.08
	if phys != "mortal_body":
		base_purity += 0.08
	var purity := snappedf(clampf(base_purity + rng.randf_range(-0.06, 0.08), 0.15, 0.92), 0.01)

	var manual_id := _pick_manual_for_role(sect_manuals, role, idx)
	var sec_manuals := _pick_secondary_manuals(sect_manuals, manual_id, 2 if role == "sect_master" else 1)

	var tier_arts: Dictionary = SectRosterData.SCHOOL_ARTIFACTS_BY_TIER.get(tier, SectRosterData.SCHOOL_ARTIFACTS_BY_TIER["minor"])
	var art_id := String(tier_arts.get(school, "iron_gear"))
	if role == "elder" and tier in ["downstream", "minor"] and rng.randf() < 0.35:
		art_id = "iron_gear"

	var pers_idx := rng.randi_range(0, ProdigyData.PERSONALITIES.size() - 1)
	var pers_id := String(ProdigyData.PERSONALITIES[pers_idx].get("id", "diligent"))

	var stat_base := 64
	match tier:
		"supreme": stat_base = 88
		"upstream": stat_base = 82
		"midstream": stat_base = 75
		"downstream": stat_base = 67
		_: stat_base = 62
	if role == "sect_master":
		stat_base += 6
	elif role == "prodigy":
		stat_base += 8
	var wx := clampi(stat_base + rng.randi_range(-4, 10), 55, 99)
	var gg := clampi(stat_base + rng.randi_range(-4, 10), 55, 99)
	var qy := clampi(stat_base + rng.randi_range(-6, 12), 50, 99)
	var ss := clampi(stat_base + rng.randi_range(-4, 10), 55, 99)
	var xj := clampi(stat_base + rng.randi_range(-4, 10), 55, 99)
	var ch := clampi(rng.randi_range(62, 95) if role == "prodigy" else rng.randi_range(58, 88), 45, 98)

	var mastery := 92.0 if role == "sect_master" else (86.0 if role in ["grand_elder", "elder"] else 80.0)
	var dao_heart := 91.0 if role == "sect_master" else (88.0 if role in ["grand_elder", "elder"] else 86.0)
	var mname := String(all_manuals.get(manual_id, {}).get("name", manual_id))
	var epithet := "%s%s" % [sname.left(2), "尊者" if role == "sect_master" else ("长老" if role in ["grand_elder", "elder"] else "天骄")]
	var bio := ""
	match role:
		"sect_master":
			bio = "%s现任%s，凭%s执掌宗门气运与护山大阵。" % [sname, role_title, mname]
		"grand_elder", "elder":
			bio = "%s资历深厚的%s，精修%s，常年主理宗门传功与外事。" % [sname, role_title, mname]
		_:
			bio = "%s年轻一代翘楚%s，主修%s，被视为本宗未来顶梁。" % [sname, role_title, mname]

	var raw := {
		"id": "npc_%s_%s_%d" % [sid, role, idx + 1],
		"sect_id": sid,
		"role": role,
		"role_title": role_title,
		"name": full_name,
		"epithet": epithet,
		"gender": gender,
		"age": int(ra.age),
		"race": race,
		"realm": String(ra.realm),
		"sub_stage": int(ra.sub_stage),
		"root_id": root_id,
		"physique": phys,
		"bloodline_type": btype,
		"bloodline_purity": purity,
		"manual": manual_id,
		"secondary_manuals": sec_manuals,
		"artifact": art_id,
		"bound_flame_id": "",
		"personality": pers_id,
		"wuxing": wx,
		"gengu": gg,
		"qiyun": qy,
		"luck": qy,
		"shenshi": ss,
		"xinjing": xj,
		"charm": ch,
		"dao_heart": dao_heart,
		"manual_mastery": mastery,
		"bio": bio,
		"is_curated": false,
	}
	return _enrich_npc(raw, sect, all_manuals)


static func build_roster_for_sect(sect: Dictionary, world_seed: int = 0, all_manuals_in: Dictionary = {}) -> Array[Dictionary]:
	var all_manuals := all_manuals_in if not all_manuals_in.is_empty() else ManualRegistry.get_all_manuals(world_seed)
	var sid := String(sect.get("id", ""))
	var curated_rows := SectRosterData.get_curated_rows_for_sect(sid)
	var roster: Array[Dictionary] = []
	if not curated_rows.is_empty():
		for row in curated_rows:
			roster.append(_build_curated_npc(row, sect, all_manuals))
	else:
		var rng := _make_rng(world_seed ^ sid.hash() ^ 0x4A1B)
		var used_names: Dictionary = {}
		var sect_manuals := _collect_sect_manual_ids(sect, all_manuals)
		var tier := String(sect.get("tier", "downstream"))
		var plan: Array[Array] = []
		match tier:
			"supreme":
				plan = [["sect_master", 0], ["grand_elder", 0], ["elder", 1], ["prodigy", 0], ["prodigy", 1]]
			"upstream":
				plan = [["sect_master", 0], ["elder", 0], ["prodigy", 0]]
			"midstream":
				plan = [["sect_master", 0], ["elder", 0], ["elder", 1], ["prodigy", 0], ["prodigy", 1]]
			_:
				plan = [["sect_master", 0], ["elder", 0], ["prodigy", 0]]
		for entry in plan:
			roster.append(_generate_procedural_npc(sect, String(entry[0]), int(entry[1]), rng, used_names, sect_manuals, all_manuals))

	# Sort consistently: sect_master -> grand_elder -> elder -> prodigy
	roster.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ia := SectRosterData.ROLE_ORDER.find(String(a.get("role", "elder")))
		var ib := SectRosterData.ROLE_ORDER.find(String(b.get("role", "elder")))
		if ia != ib:
			return ia < ib
		return int(a.get("power", 0)) > int(b.get("power", 0))
	)
	return roster


static func attach_roster_to_sect(sect: Dictionary, world_seed: int = 0, all_manuals_in: Dictionary = {}) -> Dictionary:
	var roster := build_roster_for_sect(sect, world_seed, all_manuals_in)
	sect["roster"] = roster
	var master := get_sect_master(sect)
	var elders := get_sect_elders(sect)
	var prodigies := get_sect_prodigies(sect)
	sect["sect_master_name"] = String(master.get("name", ""))
	sect["sect_master_realm"] = String(master.get("realm_name", ""))
	if not master.is_empty():
		sect["roster_summary"] = "%s：%s（%s） · 长老×%d · 天骄×%d" % [
			String(master.get("role_title", "宗主")),
			String(master.get("name", "")),
			String(master.get("realm_name", "")),
			elders.size(),
			prodigies.size(),
		]
	else:
		sect["roster_summary"] = "长老×%d · 天骄×%d" % [elders.size(), prodigies.size()]
	return sect


static func get_sect_master(sect: Dictionary) -> Dictionary:
	var roster: Variant = sect.get("roster", [])
	if typeof(roster) == TYPE_ARRAY:
		for m in roster:
			if m is Dictionary and String(m.get("role", "")) == "sect_master":
				return m
	return {}


static func get_sect_elders(sect: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var roster: Variant = sect.get("roster", [])
	if typeof(roster) == TYPE_ARRAY:
		for m in roster:
			if m is Dictionary and String(m.get("role", "")) in ["grand_elder", "elder"]:
				out.append(m)
	return out


static func get_sect_prodigies(sect: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var roster: Variant = sect.get("roster", [])
	if typeof(roster) == TYPE_ARRAY:
		for m in roster:
			if m is Dictionary and String(m.get("role", "")) == "prodigy":
				out.append(m)
	return out


static func find_npc_in_sect(sect: Dictionary, npc_id: String) -> Dictionary:
	var roster: Variant = sect.get("roster", [])
	if typeof(roster) == TYPE_ARRAY:
		for m in roster:
			if m is Dictionary and String(m.get("id", "")) == npc_id:
				return m
	return {}


static func convert_npc_to_resident(npc: Dictionary, new_uid: int, all_manuals: Dictionary = {}) -> Dictionary:
	var realm_id := RealmData.normalize_realm_id(String(npc.get("realm", "zhuji")))
	var rcfg := RealmData.get_realm(realm_id)
	var sub_idx := int(npc.get("sub_stage", 0))
	var full_name := String(npc.get("name", "宗门名宿"))
	var surname := full_name.left(2) if (full_name.begins_with("司徒") or full_name.begins_with("独孤") or full_name.begins_with("慕容") or full_name.begins_with("南宫") or full_name.begins_with("涂山") or full_name.begins_with("公输")) else full_name.left(1)
	var res := {
		"uid": new_uid,
		"name": full_name,
		"surname": surname,
		"gender": String(npc.get("gender", "男")),
		"age": int(npc.get("age", 28)),
		"max_lifespan": int(rcfg.get("lifespan", 240)),
		"generation": 1,
		"father_id": -1,
		"mother_id": -1,
		"spouse_id": -1,
		"job": "cultivator",
		"race": String(npc.get("race", "human")),
		"realm": realm_id,
		"sub_stage": sub_idx,
		"root": String(npc.get("root_id", "dual")),
		"root_id": String(npc.get("root_id", "dual")),
		"body": String(npc.get("physique", "mortal_body")),
		"physique": String(npc.get("physique", "mortal_body")),
		"recessive_genes": [] as Array[String],
		"bloodline_type": String(npc.get("bloodline_type", "human")),
		"bloodline_purity": float(npc.get("bloodline_purity", 0.45)),
		"manual": String(npc.get("manual", "basic_breath")),
		"artifact": String(npc.get("artifact", "")),
		"bound_flame_id": String(npc.get("bound_flame_id", "")),
		"injury_months": 0,
		"empowered": false,
		"cultivator_order": "idle",
		"manual_mastery": float(npc.get("manual_mastery", 82.0)),
		"dao_heart": float(npc.get("dao_heart", 88.0)),
		"personality": String(npc.get("personality", "diligent")),
		"charm": int(npc.get("charm", 80)),
		"mood": 82.0,
		"fatigue": 5.0,
		"health_state": "healthy",
		"illness_name": "",
		"tempered_vessel": String(npc.get("physique", "mortal_body")) != "mortal_body" or String(npc.get("root_id", "")) == "none_body",
		"away_months": 0,
		"away_sect_id": "",
		"assigned_building_uid": -1,
		"relationships": {},
		"origin": "%s · %s" % [String(npc.get("sect_name", "诸天宗门")), String(npc.get("role_title", "名宿"))],
		"origin_sect_id": String(npc.get("sect_id", "")),
		"source_sect_npc_id": String(npc.get("id", "")),
		"epithet": String(npc.get("epithet", "")),
		"wuxing": int(npc.get("wuxing", 82)),
		"gengu": int(npc.get("gengu", 82)),
		"qiyun": int(npc.get("qiyun", 82)),
		"luck": int(npc.get("qiyun", 82)),
		"shenshi": int(npc.get("shenshi", 82)),
		"xinjing": int(npc.get("xinjing", 82)),
		"shouyuan": int(rcfg.get("lifespan", 240)),
		"qi_exp": 0.0,
		"qi_req": RealmData.get_qi_requirement(realm_id, sub_idx),
		"exp": 0.0,
	}
	res["evaluation"] = ProdigySystem.evaluate(res)
	if not all_manuals.is_empty():
		res["unit_stats"] = RealmStatsSystem.compute_unit_stats(res, all_manuals)
	return res
