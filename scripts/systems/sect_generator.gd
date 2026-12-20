extends RefCounted
## v7「九宗百派·万法诸天」Procedural Minor Sect Generator,
## 6-Rank Manual Library Builder, and Subordinate Sect Command Helpers.

const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const SectRosterSystem := preload("res://scripts/systems/sect_roster_system.gd")

const MANUAL_REGISTRY_PATH := "res://scripts/systems/manual_registry.gd"

static func _make_rng(seed_val: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absi(seed_val)) + 1337
	return rng

static func _resolve_manual_pool(manual_pool: Variant = null) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(manual_pool) == TYPE_ARRAY and not (manual_pool as Array).is_empty():
		for item in manual_pool:
			if typeof(item) == TYPE_DICTIONARY and not item.is_empty():
				out.append(item)
		return out
	if typeof(manual_pool) == TYPE_DICTIONARY and not (manual_pool as Dictionary).is_empty():
		for k in (manual_pool as Dictionary):
			var item: Variant = manual_pool[k]
			if typeof(item) == TYPE_DICTIONARY and not item.is_empty():
				var d: Dictionary = (item as Dictionary).duplicate(true)
				if not d.has("id"):
					d["id"] = String(k)
				out.append(d)
		return out

	if ResourceLoader.exists(MANUAL_REGISTRY_PATH):
		var reg_script: Variant = load(MANUAL_REGISTRY_PATH)
		if reg_script != null:
			if reg_script.has_method("get_all_manuals"):
				var reg_all: Variant = reg_script.call("get_all_manuals")
				if typeof(reg_all) == TYPE_DICTIONARY and not (reg_all as Dictionary).is_empty():
					return _resolve_manual_pool(reg_all)
				if typeof(reg_all) == TYPE_ARRAY:
					for item in reg_all:
						if typeof(item) == TYPE_DICTIONARY:
							out.append(item)
					if not out.is_empty():
						return out
			if reg_script.has_method("get_manuals_dict"):
				var reg_dict: Variant = reg_script.call("get_manuals_dict")
				if typeof(reg_dict) == TYPE_DICTIONARY:
					return _resolve_manual_pool(reg_dict)

	for mid in ProdigyData.MANUALS:
		var m: Dictionary = (ProdigyData.MANUALS[mid] as Dictionary).duplicate(true)
		if not m.has("id"):
			m["id"] = String(mid)
		out.append(m)
	return out

## Generates 40 procedural minor sects (tier: "minor", grade: 7..9, recruitable: true) per world_seed.
static func generate_minor_sects(world_seed: int, count: int = 40) -> Array[Dictionary]:
	var rng := _make_rng(world_seed ^ 0x5E71)
	var prefixes := SectUniverseData.MINOR_PREFIXES
	var suffixes := SectUniverseData.MINOR_SUFFIXES
	var schools := SectUniverseData.MINOR_SCHOOLS
	var traits := SectUniverseData.MINOR_TRAITS
	var used_names: Dictionary = {}
	var result: Array[Dictionary] = []

	for i in range(count):
		var s_name := ""
		for _attempt in range(64):
			var p: String = prefixes[rng.randi_range(0, prefixes.size() - 1)]
			var s: String = suffixes[rng.randi_range(0, suffixes.size() - 1)]
			var cand := p + s
			if not used_names.has(cand):
				s_name = cand
				used_names[cand] = true
				break
		if s_name.is_empty():
			s_name = "散修灵坊%d" % (i + 1)

		var grade := rng.randi_range(7, 9)
		var school: String = schools[rng.randi_range(0, schools.size() - 1)]
		var sect_trait: Dictionary = (traits[rng.randi_range(0, traits.size() - 1)] as Dictionary).duplicate(true)
		var grade_label := "七品地方小派" if grade == 7 else ("八品边陲小派" if grade == 8 else "九品末流门派")
		var tribute_stone := 24 + (10 - grade) * 8
		var sect := {
			"id": "minor_%02d" % (i + 1),
			"name": s_name,
			"tier": "minor",
			"grade": grade,
			"rank_tier": "末流",
			"grade_label": grade_label,
			"school": school,
			"trait": sect_trait,
			"recruitable": true,
			"min_era": 1,
			"tribute_silver": 30 + (10 - grade) * 6,
			"tribute_spirit": 0 if grade >= 9 else 6,
			"yearly_gift": {"spirit_stone": tribute_stone, "herb": 8 + (10 - grade) * 3},
			"guard_realm_order": 2,
			"empower_max_order": 1,
			"desc": "立宗于灵脉末梢的%s，特性【%s】：%s" % [grade_label, String(sect_trait.get("name", "")), String(sect_trait.get("desc", ""))],
		}
		result.append(sect)
	return result

## Builds a seeded 6-rank manual library strictly following RANK_UNLOCK_MATRIX.
static func build_sect_manual_library(sect: Dictionary, world_seed: int, manual_pool: Variant = null) -> Dictionary:
	var pool := _resolve_manual_pool(manual_pool)
	var sid := String(sect.get("id", "sect"))
	var tier := String(sect.get("tier", "downstream"))
	var school := String(sect.get("school", "sword"))
	var matrix: Dictionary = SectUniverseData.RANK_UNLOCK_MATRIX.get(tier, SectUniverseData.RANK_UNLOCK_MATRIX["downstream"])
	var rng := _make_rng(world_seed ^ sid.hash())
	var library: Dictionary = {}
	var used_ids: Dictionary = {}

	for rank in SectUniverseData.RANK_ORDER:
		var bounds: Array = matrix.get(rank, [0, 1])
		var min_gt := int(bounds[0])
		var max_gt := int(bounds[1])

		var exact_sect: Array[Dictionary] = []
		var school_match: Array[Dictionary] = []
		var tier_match: Array[Dictionary] = []
		for m in pool:
			var mid := String(m.get("id", ""))
			if mid.is_empty() or used_ids.has(mid):
				continue
			var gt := int(m.get("grade_tier", -1))
			if gt < min_gt or gt > max_gt:
				continue
			if String(m.get("sect_id", "")) == sid:
				exact_sect.append(m)
			elif String(m.get("school", "")) == school:
				school_match.append(m)
			else:
				tier_match.append(m)

		var picked: Array[Dictionary] = []
		var target_count := 2 if (tier in ["supreme", "upstream"] or rank in ["initiate", "outer", "inner"]) else 1
		# Always guarantee exact sect signature manuals for this rank first!
		exact_sect.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a.get("grade_tier", 0)) > int(b.get("grade_tier", 0))
		)
		for em in exact_sect:
			var eid := String(em.get("id", ""))
			if used_ids.has(eid):
				continue
			used_ids[eid] = true
			var chosen_e: Dictionary = em.duplicate(true)
			chosen_e["unlock_rank"] = rank
			picked.append(chosen_e)
		target_count = maxi(target_count, picked.size())

		var candidates: Array[Dictionary] = []
		candidates.append_array(school_match)
		if candidates.is_empty():
			candidates.append_array(tier_match)

		while picked.size() < target_count and not candidates.is_empty():
			var idx := rng.randi_range(0, candidates.size() - 1)
			var chosen: Dictionary = (candidates[idx] as Dictionary).duplicate(true)
			candidates.remove_at(idx)
			var cid := String(chosen.get("id", ""))
			if used_ids.has(cid):
				continue
			used_ids[cid] = true
			chosen["unlock_rank"] = rank
			picked.append(chosen)
			if picked.size() < target_count and candidates.is_empty() and not tier_match.is_empty():
				candidates.append_array(tier_match)

		library[rank] = picked
	return library

## Generates the complete ~121-sect universe for a run (81 fixed + 40 minor),
## each with a 6-rank manual library and full Sect Master / Elder / Prodigy roster.
static func generate_universe(world_seed: int, manual_pool: Variant = null) -> Array[Dictionary]:
	var pool := _resolve_manual_pool(manual_pool)
	var all_manuals_dict: Dictionary = {}
	for m in pool:
		var mid := String(m.get("id", ""))
		if not mid.is_empty():
			all_manuals_dict[mid] = m
	var universe: Array[Dictionary] = []
	for s in SectUniverseData.get_all_fixed_sects():
		var copy: Dictionary = s.duplicate(true)
		copy["manual_library"] = build_sect_manual_library(copy, world_seed, pool)
		SectRosterSystem.attach_roster_to_sect(copy, world_seed, all_manuals_dict)
		universe.append(copy)
	for ms in generate_minor_sects(world_seed, 40):
		var m_copy: Dictionary = ms.duplicate(true)
		m_copy["manual_library"] = build_sect_manual_library(m_copy, world_seed, pool)
		SectRosterSystem.attach_roster_to_sect(m_copy, world_seed, all_manuals_dict)
		universe.append(m_copy)
	return universe

## Rank & Vault Access Helpers
static func get_rank_for_contrib(contrib: int) -> String:
	var best_rank := "initiate"
	for rank in SectUniverseData.RANK_ORDER:
		if contrib >= int(SectUniverseData.RANK_CONTRIB_THRESHOLDS.get(rank, 0)):
			best_rank = rank
	return best_rank

static func get_unlocked_ranks(contrib: int) -> Array[String]:
	var unlocked: Array[String] = []
	for rank in SectUniverseData.RANK_ORDER:
		if contrib >= int(SectUniverseData.RANK_CONTRIB_THRESHOLDS.get(rank, 0)):
			unlocked.append(rank)
	return unlocked

static func can_access_rank(contrib_or_rank: Variant, target_rank: String) -> bool:
	var target_idx := SectUniverseData.RANK_ORDER.find(target_rank)
	if target_idx < 0:
		return false
	if typeof(contrib_or_rank) == TYPE_STRING:
		var cur_idx := SectUniverseData.RANK_ORDER.find(String(contrib_or_rank))
		return cur_idx >= target_idx
	var contrib := int(contrib_or_rank)
	return contrib >= int(SectUniverseData.RANK_CONTRIB_THRESHOLDS.get(target_rank, 0))

static func get_vault_manuals_for_rank(sect: Dictionary, contrib_or_rank: Variant) -> Array[Dictionary]:
	var lib: Dictionary = sect.get("manual_library", {})
	var out: Array[Dictionary] = []
	for rank in SectUniverseData.RANK_ORDER:
		if not can_access_rank(contrib_or_rank, rank):
			continue
		var entries: Variant = lib.get(rank, [])
		if typeof(entries) == TYPE_ARRAY:
			for m in entries:
				if typeof(m) == TYPE_DICTIONARY:
					out.append(m)
	return out

## Subordinate Minor Sect Recruitment & Command Helpers
static func get_recruit_cost(sect: Dictionary) -> Dictionary:
	var g := clampi(int(sect.get("grade", 9)), 7, 9)
	match g:
		7:
			return {"spirit_stone": 260, "silver": 480, "grain": 180}
		8:
			return {"spirit_stone": 180, "silver": 340, "grain": 140}
		_:
			return {"spirit_stone": 120, "silver": 240, "grain": 100}


static func get_subordinate_monthly_upkeep(sect: Dictionary) -> Dictionary:
	var g := clampi(int(sect.get("grade", 9)), 7, 9)
	match g:
		7:
			return {"spirit_stone": 20, "silver": 36}
		8:
			return {"spirit_stone": 14, "silver": 26}
		_:
			return {"spirit_stone": 10, "silver": 18}


static func can_recruit_minor_sect(sect: Dictionary, player_sect_grade: int = 9, subordinate_sects: Array = []) -> Dictionary:
	if not bool(sect.get("recruitable", false)):
		return {"ok": false, "reason": "仅末流小派可收编为附属宗门"}
	var sid := String(sect.get("id", ""))
	for sub in subordinate_sects:
		if typeof(sub) == TYPE_DICTIONARY and String(sub.get("id", "")) == sid:
			return {"ok": false, "reason": "该宗门已是本宗附属下属"}
	if player_sect_grade > 6:
		return {"ok": false, "reason": "仅大宗门可招揽下宗（需本宗达 6 品以上：晋升洞府时代或金丹坐镇）"}
	var target_grade := int(sect.get("grade", 9))
	if player_sect_grade >= target_grade:
		return {"ok": false, "reason": "本宗品阶尚不足以震慑收编（需高于 %d 品）" % target_grade}
	return {"ok": true, "reason": ""}

static func recruit_minor_sect(sect: Dictionary, world_year: int = 1) -> Dictionary:
	var sub: Dictionary = sect.duplicate(true)
	sub["is_subordinate"] = true
	sub["loyalty"] = int(sub.get("loyalty", 70))
	sub["joined_year"] = world_year
	sub["errand_cooldown"] = 0
	sub["tribute_collected_year"] = -1
	sub["monthly_upkeep"] = get_subordinate_monthly_upkeep(sect)
	return sub

static func collect_subordinate_tribute(sub_sect: Dictionary) -> Dictionary:
	var updated: Dictionary = sub_sect.duplicate(true)
	var base_gift: Dictionary = (updated.get("yearly_gift", {"spirit_stone": 24, "herb": 10}) as Dictionary).duplicate(true)
	var sect_trait: Dictionary = updated.get("trait", {})
	if sect_trait.has("tribute_mult") and base_gift.has("spirit_stone"):
		base_gift["spirit_stone"] = int(round(float(base_gift["spirit_stone"]) * float(sect_trait["tribute_mult"])))
	if sect_trait.has("bonus_resource"):
		var res_id := String(sect_trait["bonus_resource"])
		var qty := int(sect_trait.get("bonus_qty", 1))
		base_gift[res_id] = int(base_gift.get(res_id, 0)) + qty
	updated["loyalty"] = clampi(int(updated.get("loyalty", 70)) - 2, 0, 100)
	return {
		"ok": true,
		"sub_sect": updated,
		"rewards": base_gift,
		"message": "收取附属宗门【%s】岁贡！" % String(updated.get("name", "小派")),
	}

static func dispatch_subordinate_errand(sub_sect: Dictionary, errand_type: String = "gather", rng: RandomNumberGenerator = null) -> Dictionary:
	var updated: Dictionary = sub_sect.duplicate(true)
	if int(updated.get("errand_cooldown", 0)) > 0:
		return {"ok": false, "sub_sect": updated, "rewards": {}, "message": "该附属宗门差事冷却中"}
	var local_rng := rng if rng != null else _make_rng(String(updated.get("id", "sub")).hash())
	var sect_trait: Dictionary = updated.get("trait", {})
	var mult := float(sect_trait.get("errand_mult", 1.0))
	var rewards: Dictionary = {}
	var desc := ""
	match errand_type:
		"patrol":
			rewards = {"spirit_stone": int(round(18.0 * mult)), "iron": int(round(10.0 * mult))}
			desc = "巡山清剿散修妖兽"
		"trade":
			rewards = {"spirit_stone": int(round(28.0 * mult)), "silver": int(round(45.0 * mult))}
			desc = "押运坊市灵材商队"
		"scout":
			rewards = {"spirit_stone": int(round(14.0 * mult)), "herb": int(round(14.0 * mult))}
			desc = "探查秘境灵脉动向"
		_:
			rewards = {"herb": int(round(18.0 * mult)), "wood": int(round(20.0 * mult)), "spirit_stone": int(round(12.0 * mult))}
			desc = "采集灵草灵木上缴"
	if sect_trait.has("bonus_resource"):
		var res_id := String(sect_trait["bonus_resource"])
		rewards[res_id] = int(rewards.get(res_id, 0)) + maxi(1, int(sect_trait.get("bonus_qty", 1)) / 2)
	if local_rng.randf() < 0.25:
		rewards["pill_juqi"] = int(rewards.get("pill_juqi", 0)) + 1
	updated["errand_cooldown"] = 3
	updated["loyalty"] = mini(100, int(updated.get("loyalty", 70)) + 4)
	return {
		"ok": true,
		"sub_sect": updated,
		"rewards": rewards,
		"message": "派遣【%s】执行「%s」圆满归来！" % [String(updated.get("name", "小派")), desc],
	}
