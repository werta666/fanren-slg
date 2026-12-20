extends RefCounted
## Stage-gated random caves, tiered sect envoys, and roaming masters.

const WorldEncountersData := preload("res://scripts/data/world_encounters_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")
const SectUniverseData := preload("res://scripts/data/sect_universe_data.gd")
const SectGenerator := preload("res://scripts/systems/sect_generator.gd")
const SectRosterSystem := preload("res://scripts/systems/sect_roster_system.gd")

static func filter_eligible_caves(era: int, highest_realm_order: int, immortal_unlocked: bool, equipped_cards: Array) -> Array[Dictionary]:
	var eligible: Array[Dictionary] = []
	for tmpl in WorldEncountersData.CAVE_TEMPLATES:
		if era < int(tmpl.min_era) or era > int(tmpl.max_era):
			continue
		if highest_realm_order < int(tmpl.min_realm_order):
			continue
		if bool(tmpl.get("requires_immortal", false)) and not immortal_unlocked:
			continue
		if tmpl.id == "cave_earth_flame" and era < 3 and not equipped_cards.has("c22"):
			continue
		eligible.append(tmpl)
	return eligible

static func spawn_cave(uid: int, era: int, highest_realm_order: int, immortal_unlocked: bool, equipped_cards: Array, rng: RandomNumberGenerator, center: Vector2i = Vector2i(512, 512), map_size: int = 1024) -> Dictionary:
	var pool := filter_eligible_caves(era, highest_realm_order, immortal_unlocked, equipped_cards)
	if pool.is_empty():
		return {}
	var tmpl: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
	var dx := rng.randi_range(-32, 32)
	var dy := rng.randi_range(-32, 32)
	if absi(dx) + absi(dy) < 10:
		dx = 14 if dx >= 0 else -14
	var pos := Vector2i(clampi(center.x + dx, 4, map_size - 5), clampi(center.y + dy, 4, map_size - 5))
	return {
		"uid": uid,
		"template_id": tmpl.id,
		"name": tmpl.name,
		"tier_label": tmpl.tier_label,
		"sprite": tmpl.sprite,
		"grid_pos": pos,
		"danger": int(tmpl.danger),
		"rewards": tmpl.rewards.duplicate(true),
		"desc": tmpl.desc,
		"explored": false,
	}

static func resolve_cave_exploration(cave: Dictionary, explorer: Dictionary, equipped_cards: Array, rng: RandomNumberGenerator, owned_manuals: Array = [], owned_recipes: Array = [], owned_blueprints: Array = []) -> Dictionary:
	var power := int(explorer.get("evaluation", {}).get("power", 45))
	var danger := int(cave.get("danger", 30))
	var ratio := float(power) / maxf(1.0, float(danger))
	var success_chance := clampf(0.45 + ratio * 0.40 + (0.15 if equipped_cards.has("c19") else 0.0), 0.20, 0.96)
	var ok := rng.randf() <= success_chance
	var rewards: Dictionary = cave.get("rewards", {}).duplicate(true)
	var loot_lines: Array[String] = []
	var granted_manual := ""
	var granted_recipe := ""
	var granted_blueprint := ""
	var granted_artifact := ""
	var duplicate_notes: Array[String] = []

	if ok:
		if equipped_cards.has("c19") and rewards.has("spirit_stone"):
			rewards["spirit_stone"] = int(round(float(rewards.spirit_stone) * 1.25))
		var tier_idx := 1
		if danger >= 1500:
			tier_idx = 4
		elif danger >= 500:
			tier_idx = 3
		elif danger >= 100:
			tier_idx = 2

		var card_bonus := 0.12 if equipped_cards.has("c19") else 0.0
		var manual_pool: Array[String] = ["qingshi_qi", "houtu_qi", "bull_bone"]
		var recipe_pool: Array[String] = ["pill_huiyuan", "pill_juqi"]
		var bp_pool: Array[String] = ProdigyData.get_artifacts_by_tier(1, 1)
		match tier_idx:
			2:
				manual_pool = ["wood_elixir", "hundred_beast_body", "soul_banner", "qingshi_qi"]
				recipe_pool = ["pill_zhuji", "pill_xisui", "pill_juqi"]
				bp_pool = ProdigyData.get_artifacts_by_tier(1, 2)
			3:
				manual_pool = ["chaos_five", "wan_shou_body", "wood_elixir", "hundred_beast_body"]
				recipe_pool = ["pill_jiejin", "pill_huaying", "pill_xisui"]
				bp_pool = ProdigyData.get_artifacts_by_tier(2, 3)
			4:
				manual_pool = ["sword_void", "god_nine", "kunpeng", "chaos_five"]
				recipe_pool = ["pill_dujie", "pill_huaying"]
				bp_pool = ProdigyData.get_artifacts_by_tier(3, 5)
		if bp_pool.is_empty():
			bp_pool = ["iron_gear"]

		if rng.randf() < (0.35 + float(tier_idx) * 0.06 + card_bonus):
			var mid: String = manual_pool[rng.randi_range(0, manual_pool.size() - 1)]
			var m_name: String = String(ProdigyData.MANUALS.get(mid, {}).get("name", mid))
			if owned_manuals.has(mid):
				duplicate_notes.append("重复功法玉简【%s】化为前人手札（悟性 +4、熟练度 +18）" % m_name)
			else:
				granted_manual = mid
				loot_lines.append("功法玉简：%s" % m_name)

		if rng.randf() < (0.30 + float(tier_idx) * 0.05 + card_bonus):
			var rid: String = recipe_pool[rng.randi_range(0, recipe_pool.size() - 1)]
			var r_name: String = String(AlchemyFlameData.ALCHEMY_RECIPES.get(rid, {}).get("name", rid))
			if owned_recipes.has(rid):
				duplicate_notes.append("重复丹方残页【%s】化为丹道心得" % r_name)
			else:
				granted_recipe = rid
				loot_lines.append("丹道丹方：%s" % r_name)

		if rng.randf() < (0.25 + float(tier_idx) * 0.05 + card_bonus):
			var bpid: String = bp_pool[rng.randi_range(0, bp_pool.size() - 1)]
			var bp_name: String = String(ProdigyData.ARTIFACTS.get(bpid, {}).get("name", bpid))
			if owned_blueprints.has(bpid):
				duplicate_notes.append("重复器谱【%s】化为炼器心得" % bp_name)
			else:
				granted_blueprint = bpid
				loot_lines.append("法宝图谱：%s" % bp_name)

		if tier_idx >= 2 and rng.randf() < (0.14 + card_bonus * 0.5):
			granted_artifact = bp_pool[rng.randi_range(0, bp_pool.size() - 1)]
			var ga_name: String = String(ProdigyData.ARTIFACTS.get(granted_artifact, {}).get("name", granted_artifact))
			loot_lines.append("遗落法宝实物：%s" % ga_name)

	return {
		"ok": ok,
		"chance_pct": int(round(success_chance * 100.0)),
		"rewards": rewards if ok else {},
		"cave_name": cave.get("name", "神秘洞府"),
		"loot_lines": loot_lines,
		"manual_id": granted_manual,
		"recipe_id": granted_recipe,
		"blueprint_id": granted_blueprint,
		"artifact_id": granted_artifact,
		"duplicate_notes": duplicate_notes,
	}

static func _build_rank_vault_manuals(sect: Dictionary) -> Array[Dictionary]:
	var lib: Dictionary = sect.get("manual_library", {})
	if lib.is_empty():
		var sid := String(sect.get("id", ""))
		var base_sect := SectUniverseData.get_sect_by_id(sid)
		var merged: Dictionary = base_sect.duplicate(true) if not base_sect.is_empty() else sect.duplicate(true)
		for k in sect:
			merged[k] = sect[k]
		lib = SectGenerator.build_sect_manual_library(merged, int(sect.get("world_seed", 1)))
	var has_contrib := sect.has("contribution")
	var contrib := int(sect.get("contribution", 0))
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for rank in SectUniverseData.RANK_ORDER:
		var req_contrib := int(SectUniverseData.RANK_CONTRIB_THRESHOLDS.get(rank, 0))
		var rank_label := String(SectUniverseData.RANK_LABELS.get(rank, rank))
		var entries: Variant = lib.get(rank, [])
		if typeof(entries) != TYPE_ARRAY:
			continue
		for m in entries:
			if typeof(m) != TYPE_DICTIONARY:
				continue
			var mid := String(m.get("id", ""))
			if mid.is_empty() or seen.has(mid):
				continue
			seen[mid] = true
			var gt := int(m.get("grade_tier", 0))
			var cost_c := maxi(25, req_contrib / 2 + gt * 8)
			var m_name := String(m.get("name", mid))
			var m_grade := String(m.get("grade", ""))
			out.append({
				"id": "v_rank_%s_%s" % [rank, mid],
				"kind": "manual",
				"item_id": mid,
				"name": "《%s》[%s]" % [m_name, rank_label],
				"cost_contrib": cost_c,
				"unlock_rank": rank,
				"unlock_rank_label": rank_label,
				"required_contrib": req_contrib,
				"locked": has_contrib and contrib < req_contrib,
				"grade_tier": gt,
				"desc": "[%s · %s] %s" % [rank_label, m_grade, String(m.get("desc", "宗门秘传功法。"))],
			})
	return out

static func get_sect_vault_items(sect: Dictionary) -> Array[Dictionary]:
	var sid := String(sect.get("id", ""))
	var grade := int(sect.get("grade", 9))
	var items: Array[Dictionary] = []
	var seen_manuals: Dictionary = {}
	match sid:
		"sect_qingshi":
			items = [
				{"id": "v_qingshi_qi", "kind": "manual", "item_id": "qingshi_qi", "name": "《青石炼气诀》玉简", "cost_contrib": 30, "unlock_rank": "initiate", "required_contrib": 0, "locked": false, "desc": "黄阶剑气吐纳功法。"},
				{"id": "v_bull_bone", "kind": "manual", "item_id": "bull_bone", "name": "《蛮牛锻骨功》玉简", "cost_contrib": 35, "unlock_rank": "initiate", "required_contrib": 0, "locked": false, "desc": "黄阶入门炼体功法，可用于妖血淬体。"},
				{"id": "v_pill_juqi", "kind": "recipe", "item_id": "pill_juqi", "name": "《聚气丹》丹方", "cost_contrib": 35, "desc": "炼制炼气期突破丹药。"},
				{"id": "v_iron_gear", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁制式法器图谱", "cost_contrib": 28, "desc": "外门制式法器锻造谱。"},
			]
		"sect_heishui":
			items = [
				{"id": "v_houtu_qi", "kind": "manual", "item_id": "houtu_qi", "name": "《厚土引气功》玉简", "cost_contrib": 30, "unlock_rank": "initiate", "required_contrib": 0, "locked": false, "desc": "黄阶稳固引气功法。"},
				{"id": "v_bull_bone", "kind": "manual", "item_id": "bull_bone", "name": "《蛮牛锻骨功》玉简", "cost_contrib": 35, "unlock_rank": "initiate", "required_contrib": 0, "locked": false, "desc": "黄阶入门炼体功法。"},
				{"id": "v_pill_huiyuan", "kind": "recipe", "item_id": "pill_huiyuan", "name": "《回元丹》丹方", "cost_contrib": 32, "desc": "常备疗伤与稳固道基丹方。"},
				{"id": "v_iron_gear", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁制式法器图谱", "cost_contrib": 28, "desc": "外门制式法器锻造谱。"},
			]
		"sect_baicao":
			items = [
				{"id": "v_wood_elixir", "kind": "manual", "item_id": "wood_elixir", "name": "《青木九转长生诀》", "cost_contrib": 55, "unlock_rank": "outer", "required_contrib": 100, "locked": false, "desc": "玄阶丹道长生功法。"},
				{"id": "v_pill_xisui", "kind": "recipe", "item_id": "pill_xisui", "name": "《淬体洗髓丹》丹方", "cost_contrib": 60, "desc": "洗骨开启灵胚、破除根骨瓶颈的秘方。"},
				{"id": "v_pill_huiyuan", "kind": "recipe", "item_id": "pill_huiyuan", "name": "《回元丹》丹方", "cost_contrib": 40, "desc": "宗门疗伤宝丹方。"},
				{"id": "v_herb_pack", "kind": "resource", "item_id": "herb", "qty": 30, "name": "百年灵药包 ×30", "cost_contrib": 25, "desc": "上宗药园直供灵草。"},
			]
		"sect_feiyan":
			items = [
				{"id": "v_hundred_beast", "kind": "manual", "item_id": "hundred_beast_body", "name": "《百兽炼体诀》", "cost_contrib": 58, "unlock_rank": "outer", "required_contrib": 100, "locked": false, "desc": "玄阶妖血淬骨秘典。"},
				{"id": "v_flying_sword", "kind": "blueprint", "item_id": "flying_sword", "name": "青云本命飞剑图谱", "cost_contrib": 65, "desc": "灵阶本命飞剑锻造图谱。"},
				{"id": "v_pill_zhuji", "kind": "recipe", "item_id": "pill_zhuji", "name": "《筑基丹》丹方", "cost_contrib": 70, "desc": "筑基破境必需圣药丹方。"},
				{"id": "v_thunder_pack", "kind": "resource", "item_id": "talisman_thunder", "qty": 3, "name": "天雷符 ×3", "cost_contrib": 30, "desc": "赤焰分舵秘制攻伐符篆。"},
			]
		_:
			if grade >= 7:
				items = [
					{"id": "v_gen_juqi", "kind": "recipe", "item_id": "pill_juqi", "name": "《聚气丹》丹方", "cost_contrib": 40, "desc": "炼气丹方。"},
					{"id": "v_gen_iron", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁法器图谱", "cost_contrib": 30, "desc": "基础器谱。"},
				]
			elif grade >= 4:
				items = [
					{"id": "v_r_zhuji", "kind": "recipe", "item_id": "pill_zhuji", "name": "《筑基丹》丹方", "cost_contrib": 75, "desc": "筑基丹方。"},
					{"id": "v_b_halberd", "kind": "blueprint", "item_id": "star_halberd", "name": "碎星古神戟图谱", "cost_contrib": 85, "desc": "宝阶重兵器谱。"},
				]
			elif grade >= 2:
				items = [
					{"id": "v_r_jiejin", "kind": "recipe", "item_id": "pill_jiejin", "name": "《结金丹》丹方", "cost_contrib": 110, "desc": "金丹境突破圣药丹方。"},
					{"id": "v_b_cauldron", "kind": "blueprint", "item_id": "pill_cauldron", "name": "九转紫金丹炉图谱", "cost_contrib": 120, "desc": "道阶丹炉锻造谱。"},
					{"id": "v_jade_pack", "kind": "resource", "item_id": "spirit_jade", "qty": 8, "name": "高阶灵玉 ×8", "cost_contrib": 45, "desc": "圣地灵脉孕育灵玉。"},
				]
			else:
				items = [
					{"id": "v_r_huaying", "kind": "recipe", "item_id": "pill_huaying", "name": "《化婴丹》丹方", "cost_contrib": 145, "desc": "元婴破境宝丹方。"},
					{"id": "v_r_dujie", "kind": "recipe", "item_id": "pill_dujie", "name": "《九转渡劫丹》丹方", "cost_contrib": 180, "desc": "渡劫飞升至高丹方。"},
				]

	for it in items:
		if String(it.get("kind", "")) == "manual":
			seen_manuals[String(it.get("item_id", ""))] = true
	for rm in _build_rank_vault_manuals(sect):
		var mid := String(rm.get("item_id", ""))
		if not seen_manuals.has(mid):
			seen_manuals[mid] = true
			items.append(rm)
	return items

static func get_sect_rank_info(sect: Dictionary) -> Dictionary:
	var contrib := int(sect.get("contribution", 0))
	var rank := SectGenerator.get_rank_for_contrib(contrib)
	var idx := SectUniverseData.RANK_ORDER.find(rank)
	var next_rank := ""
	var next_contrib := 0
	if idx >= 0 and idx + 1 < SectUniverseData.RANK_ORDER.size():
		next_rank = SectUniverseData.RANK_ORDER[idx + 1]
		next_contrib = int(SectUniverseData.RANK_CONTRIB_THRESHOLDS.get(next_rank, 0))
	return {
		"rank": rank,
		"rank_label": String(SectUniverseData.RANK_LABELS.get(rank, rank)),
		"contrib": contrib,
		"next_rank": next_rank,
		"next_rank_label": String(SectUniverseData.RANK_LABELS.get(next_rank, "")) if not next_rank.is_empty() else "已达顶阶",
		"next_contrib": next_contrib,
		"unlocked_ranks": SectGenerator.get_unlocked_ranks(contrib),
	}

static func build_sect_encounter(era: int, affiliated_input: Variant, equipped_cards: Array, rng: RandomNumberGenerator, empower_cooldown_months: int = 0, universe_sects: Array = []) -> Dictionary:
	var affiliated_sects: Array[Dictionary] = []
	if typeof(affiliated_input) == TYPE_ARRAY:
		for s in affiliated_input:
			if typeof(s) == TYPE_DICTIONARY and not s.is_empty():
				affiliated_sects.append(s)
	elif typeof(affiliated_input) == TYPE_DICTIONARY and not affiliated_input.is_empty():
		affiliated_sects.append(affiliated_input)

	var owned_ids: Array[String] = []
	var high_favor_sects: Array[Dictionary] = []
	for s in affiliated_sects:
		var sid := String(s.get("id", s.get("name", "")))
		if not sid.is_empty():
			owned_ids.append(sid)
		if int(s.get("favor", 0)) >= 60 and empower_cooldown_months <= 0:
			high_favor_sects.append(s)

	# Rare inspection visit from an already-affiliated high-favor suzerain offering empowerment
	if not high_favor_sects.is_empty() and rng.randf() < 0.25:
		var s_fav: Dictionary = high_favor_sects[rng.randi_range(0, high_favor_sects.size() - 1)]
		return {
			"id": "sect_inspect_%d" % rng.randi_range(1000, 9999),
			"kind": "sect_envoy",
			"title": "%s巡查使临门 · %s" % [s_fav.grade_label, s_fav.name],
			"story": "上宗【%s】念你连年勤勉纳贡、颇具道缘（好感 %d），使者愿择一名未受过灌顶的门人施展【法力灌顶】！" % [s_fav.name, int(s_fav.get("favor", 60))],
			"sect_data": s_fav.duplicate(true),
			"choices": [
				{"id": "sect_empower", "label": "献灵石恳请上宗使者赐【法力灌顶】（限未灌顶者）"},
				{"id": "consult_visit", "label": "以礼相待交流修行心得（好感 +10）"},
			],
		}

	var pool_source: Array = universe_sects if not universe_sects.is_empty() else WorldEncountersData.SECT_CATALOG
	var candidates: Array[Dictionary] = []
	for cand in pool_source:
		if typeof(cand) != TYPE_DICTIONARY:
			continue
		if bool(cand.get("recruitable", false)):
			continue
		if int(cand.get("min_era", 1)) > era:
			continue
		if owned_ids.has(String(cand.get("id", ""))):
			continue
		candidates.append(cand)

	if candidates.is_empty():
		return {}

	# If already at 2 affiliated sects, ONLY allow strictly stronger sect poaching (smaller grade number = stronger)
	if affiliated_sects.size() >= 2:
		var weakest: Dictionary = affiliated_sects[0]
		for s in affiliated_sects:
			if int(s.get("grade", 9)) > int(weakest.get("grade", 9)):
				weakest = s
		var stronger: Array[Dictionary] = []
		for cand in candidates:
			if int(cand.get("grade", 9)) < int(weakest.get("grade", 9)):
				stronger.append(cand)
		if stronger.is_empty():
			return {}
		var best_cand: Dictionary = stronger[rng.randi_range(0, stronger.size() - 1)]
		var poach_elders := SectRosterSystem.get_sect_elders(best_cand)
		var poach_envoy := ("%s【%s】" % [String(poach_elders[0].get("role_title", "外事长老")), String(poach_elders[0].get("name", ""))]) if not poach_elders.is_empty() else "外事长老"
		return {
			"id": "sect_poach_%d" % rng.randi_range(1000, 9999),
			"kind": "sect_envoy",
			"title": "强者挖角 · %s（%s）" % [best_cand.name, best_cand.grade_label],
			"story": "%s%s观你气象非凡，愿降下更丰厚护道资源，邀你脱离【%s】改换门庭！" % [best_cand.name, poach_envoy, weakest.name],
			"sect_data": best_cand.duplicate(true),
			"replace_sect_id": String(weakest.get("id", "")),
			"choices": [
				{"id": "replace_weakest", "label": "改换门庭：脱离【%s】转投更强上宗【%s】" % [weakest.name, best_cand.name]},
				{"id": "decline", "label": "谨守旧盟，婉拒使者好意"},
			],
		}

	# Prefer stronger tiers when c21 card is equipped
	if equipped_cards.has("c21"):
		var elite: Array[Dictionary] = []
		for cand in candidates:
			if int(cand.get("grade", 9)) <= 5:
				elite.append(cand)
		if not elite.is_empty() and rng.randf() < 0.70:
			candidates = elite

	var chosen: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	var chosen_elders := SectRosterSystem.get_sect_elders(chosen)
	var envoy_tag := ("%s【%s】" % [String(chosen_elders[0].get("role_title", "外事长老")), String(chosen_elders[0].get("name", ""))]) if not chosen_elders.is_empty() else "外事长老"
	var chosen_master := SectRosterSystem.get_sect_master(chosen)
	var master_note := ("（宗主 %s 亲颁法谕）" % String(chosen_master.get("name", ""))) if not chosen_master.is_empty() else ""
	return {
		"id": "sect_envoy_%d" % rng.randi_range(1000, 9999),
		"kind": "sect_envoy",
		"title": "%s使者临门 · %s" % [chosen.grade_label, chosen.name],
		"story": "%s%s踏云而至%s，观你治下颇有气象，愿在域内设外事驻寨收你为附属。" % [chosen.name, envoy_tag, master_note],
		"sect_data": chosen.duplicate(true),
		"choices": [
			{"id": "affiliate", "label": "奉礼成为【%s】附属（驻寨护法 · 年贡换丹药传承）" % chosen.name},
			{"id": "decline", "label": "以礼婉拒，独立修仙不依附他人"},
		],
	}

static func build_roaming_master_encounter(era: int, rng: RandomNumberGenerator) -> Dictionary:
	var titles := ["游方散修剑客", "云游老道", "隐世炼丹古师"]
	var t: String = titles[rng.randi_range(0, titles.size() - 1)]
	return {
		"id": "master_%d" % rng.randi_range(1000, 9999),
		"kind": "roaming_master",
		"title": "奇遇 · %s驻足村口" % t,
		"story": "一位深不可测的%s路过贵地讨水歇脚，见村中风物淳朴，愿点化一名有缘之人或留下一炉灵丹。" % t,
		"empower_max_order": clampi(era + 1, 1, 4),
		"choices": [
			{"id": "empower_best", "label": "敬奉茶食，恳请高人【法力灌顶】为无灵根凡人开脉或助修士破境"},
			{"id": "ask_pills", "label": "虚心求取丹药与修炼心得（得灵石与丹药）"},
		],
	}

static func build_minor_sect_encounter(era: int, player_grade: int, subordinate_sects: Array, minor_pool: Array, rng: RandomNumberGenerator) -> Dictionary:
	var candidates: Array[Dictionary] = []
	for s in minor_pool:
		if typeof(s) != TYPE_DICTIONARY:
			continue
		if int(s.get("min_era", 1)) > era:
			continue
		var chk := SectGenerator.can_recruit_minor_sect(s, player_grade, subordinate_sects)
		if bool(chk.get("ok", false)):
			candidates.append(s)
	if candidates.is_empty():
		return {}
	var chosen: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	var m_master := SectRosterSystem.get_sect_master(chosen)
	var master_str := ("%s【%s】" % [String(m_master.get("role_title", "掌门")), String(m_master.get("name", ""))]) if not m_master.is_empty() else "掌门"
	return {
		"id": "minor_sect_%d" % rng.randi_range(1000, 9999),
		"kind": "minor_sect_envoy",
		"title": "末流小派求附 · %s（%s）" % [String(chosen.get("name", "")), String(chosen.get("grade_label", "地方小派"))],
		"story": "%s%s遣使携礼来访，愿奉贵宗为主，年年纳贡并听候差遣！" % [String(chosen.get("name", "")), master_str],
		"sect_data": chosen.duplicate(true),
		"choices": [
			{"id": "recruit_minor", "label": "准其归附：收编【%s】为下属宗门（岁贡 · 差事）" % String(chosen.get("name", ""))},
			{"id": "decline", "label": "暂不收编，以礼送归"},
		],
	}

static func collect_subordinate_tribute(sub_sect: Dictionary) -> Dictionary:
	return SectGenerator.collect_subordinate_tribute(sub_sect)

static func resolve_subordinate_errand(sub_sect: Dictionary, errand_type: String = "gather", rng: RandomNumberGenerator = null) -> Dictionary:
	return SectGenerator.dispatch_subordinate_errand(sub_sect, errand_type, rng)
