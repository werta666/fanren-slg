extends RefCounted
## Stage-gated random caves, tiered sect envoys, and roaming masters.

const WorldEncountersData := preload("res://scripts/data/world_encounters_data.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const AlchemyFlameData := preload("res://scripts/data/alchemy_flame_data.gd")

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
		var bp_pool: Array[String] = ["iron_gear"]
		match tier_idx:
			2:
				manual_pool = ["wood_elixir", "hundred_beast_body", "soul_banner", "qingshi_qi"]
				recipe_pool = ["pill_zhuji", "pill_xisui", "pill_juqi"]
				bp_pool = ["flying_sword", "iron_gear"]
			3:
				manual_pool = ["chaos_five", "wan_shou_body", "wood_elixir", "hundred_beast_body"]
				recipe_pool = ["pill_jiejin", "pill_huaying", "pill_xisui"]
				bp_pool = ["star_halberd", "demon_tower", "soul_flag"]
			4:
				manual_pool = ["sword_void", "god_nine", "kunpeng", "chaos_five"]
				recipe_pool = ["pill_dujie", "pill_huaying"]
				bp_pool = ["pill_cauldron", "flying_sword", "star_halberd"]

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

static func get_sect_vault_items(sect: Dictionary) -> Array[Dictionary]:
	var sid := String(sect.get("id", ""))
	var grade := int(sect.get("grade", 9))
	var items: Array[Dictionary] = []
	match sid:
		"sect_qingshi":
			items = [
				{"id": "v_qingshi_qi", "kind": "manual", "item_id": "qingshi_qi", "name": "《青石炼气诀》玉简", "cost_contrib": 30, "desc": "黄阶剑气吐纳功法。"},
				{"id": "v_bull_bone", "kind": "manual", "item_id": "bull_bone", "name": "《蛮牛锻骨功》玉简", "cost_contrib": 35, "desc": "黄阶入门炼体功法，可用于妖血淬体。"},
				{"id": "v_pill_juqi", "kind": "recipe", "item_id": "pill_juqi", "name": "《聚气丹》丹方", "cost_contrib": 35, "desc": "炼制炼气期突破丹药。"},
				{"id": "v_iron_gear", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁制式法器图谱", "cost_contrib": 28, "desc": "外门制式法器锻造谱。"},
			]
		"sect_heishui":
			items = [
				{"id": "v_houtu_qi", "kind": "manual", "item_id": "houtu_qi", "name": "《厚土引气功》玉简", "cost_contrib": 30, "desc": "黄阶稳固引气功法。"},
				{"id": "v_bull_bone", "kind": "manual", "item_id": "bull_bone", "name": "《蛮牛锻骨功》玉简", "cost_contrib": 35, "desc": "黄阶入门炼体功法。"},
				{"id": "v_pill_huiyuan", "kind": "recipe", "item_id": "pill_huiyuan", "name": "《回元丹》丹方", "cost_contrib": 32, "desc": "常备疗伤与稳固道基丹方。"},
				{"id": "v_iron_gear", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁制式法器图谱", "cost_contrib": 28, "desc": "外门制式法器锻造谱。"},
			]
		"sect_baicao":
			items = [
				{"id": "v_wood_elixir", "kind": "manual", "item_id": "wood_elixir", "name": "《青木九转长生诀》", "cost_contrib": 55, "desc": "玄阶丹道长生功法。"},
				{"id": "v_pill_xisui", "kind": "recipe", "item_id": "pill_xisui", "name": "《淬体洗髓丹》丹方", "cost_contrib": 60, "desc": "洗骨开启灵胚、破除根骨瓶颈的秘方。"},
				{"id": "v_pill_huiyuan", "kind": "recipe", "item_id": "pill_huiyuan", "name": "《回元丹》丹方", "cost_contrib": 40, "desc": "宗门疗伤宝丹方。"},
				{"id": "v_herb_pack", "kind": "resource", "item_id": "herb", "qty": 30, "name": "百年灵药包 ×30", "cost_contrib": 25, "desc": "上宗药园直供灵草。"},
			]
		"sect_feiyan":
			items = [
				{"id": "v_hundred_beast", "kind": "manual", "item_id": "hundred_beast_body", "name": "《百兽炼体诀》", "cost_contrib": 58, "desc": "玄阶妖血淬骨秘典。"},
				{"id": "v_flying_sword", "kind": "blueprint", "item_id": "flying_sword", "name": "青云本命飞剑图谱", "cost_contrib": 65, "desc": "灵阶本命飞剑锻造图谱。"},
				{"id": "v_pill_zhuji", "kind": "recipe", "item_id": "pill_zhuji", "name": "《筑基丹》丹方", "cost_contrib": 70, "desc": "筑基破境必需圣药丹方。"},
				{"id": "v_thunder_pack", "kind": "resource", "item_id": "talisman_thunder", "qty": 3, "name": "天雷符 ×3", "cost_contrib": 30, "desc": "赤焰分舵秘制攻伐符篆。"},
			]
		_:
			if grade >= 7:
				items = [
					{"id": "v_gen_qingshi", "kind": "manual", "item_id": "qingshi_qi", "name": "《青石炼气诀》", "cost_contrib": 35, "desc": "基础修真吐纳法。"},
					{"id": "v_gen_juqi", "kind": "recipe", "item_id": "pill_juqi", "name": "《聚气丹》丹方", "cost_contrib": 40, "desc": "炼气丹方。"},
					{"id": "v_gen_iron", "kind": "blueprint", "item_id": "iron_gear", "name": "玄铁法器图谱", "cost_contrib": 30, "desc": "基础器谱。"},
				]
			elif grade >= 5:
				items = [
					{"id": "v_m_wanshou", "kind": "manual", "item_id": "wan_shou_body", "name": "《万兽化丹淬体经》", "cost_contrib": 95, "desc": "地阶炼体大成法门。"},
					{"id": "v_m_chaos", "kind": "manual", "item_id": "chaos_five", "name": "《玄黄混沌归元经》", "cost_contrib": 95, "desc": "地阶专化五行伪灵根神功。"},
					{"id": "v_r_zhuji", "kind": "recipe", "item_id": "pill_zhuji", "name": "《筑基丹》丹方", "cost_contrib": 75, "desc": "筑基丹方。"},
					{"id": "v_b_halberd", "kind": "blueprint", "item_id": "star_halberd", "name": "碎星古神戟图谱", "cost_contrib": 85, "desc": "宝阶重兵器谱。"},
				]
			elif grade >= 3:
				items = [
					{"id": "v_m_soul", "kind": "manual", "item_id": "soul_banner", "name": "《十亿尊魂真经》", "cost_contrib": 80, "desc": "玄阶神识鬼道秘典。"},
					{"id": "v_r_jiejin", "kind": "recipe", "item_id": "pill_jiejin", "name": "《结金丹》丹方", "cost_contrib": 110, "desc": "金丹境突破圣药丹方。"},
					{"id": "v_b_cauldron", "kind": "blueprint", "item_id": "pill_cauldron", "name": "九转紫金丹炉图谱", "cost_contrib": 120, "desc": "道阶丹炉锻造谱。"},
					{"id": "v_jade_pack", "kind": "resource", "item_id": "spirit_jade", "qty": 8, "name": "高阶灵玉 ×8", "cost_contrib": 45, "desc": "圣地灵脉孕育灵玉。"},
				]
			else:
				items = [
					{"id": "v_m_sword", "kind": "manual", "item_id": "sword_void", "name": "《太虚斩仙剑经》", "cost_contrib": 140, "desc": "天阶至刚剑道帝经。"},
					{"id": "v_m_god", "kind": "manual", "item_id": "god_nine", "name": "《古神九星炼体诀》", "cost_contrib": 140, "desc": "天阶帝经炼体法门。"},
					{"id": "v_m_kunpeng", "kind": "manual", "item_id": "kunpeng", "name": "《太古鲲鹏宝术》", "cost_contrib": 140, "desc": "天阶十凶太古妖法。"},
					{"id": "v_r_huaying", "kind": "recipe", "item_id": "pill_huaying", "name": "《化婴丹》丹方", "cost_contrib": 145, "desc": "元婴破境宝丹方。"},
					{"id": "v_r_dujie", "kind": "recipe", "item_id": "pill_dujie", "name": "《九转渡劫丹》丹方", "cost_contrib": 180, "desc": "渡劫飞升至高丹方。"},
				]
	return items

static func build_sect_encounter(era: int, affiliated_input: Variant, equipped_cards: Array, rng: RandomNumberGenerator, empower_cooldown_months: int = 0) -> Dictionary:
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

	var candidates: Array[Dictionary] = []
	for cand in WorldEncountersData.SECT_CATALOG:
		if int(cand.get("min_era", 1)) > era:
			continue
		if owned_ids.has(String(cand.id)):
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
		return {
			"id": "sect_poach_%d" % rng.randi_range(1000, 9999),
			"kind": "sect_envoy",
			"title": "强者挖角 · %s（%s）" % [best_cand.name, best_cand.grade_label],
			"story": "%s外事长老观你气象非凡，愿降下更丰厚护道资源，邀你脱离【%s】改换门庭！" % [best_cand.name, weakest.name],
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
	return {
		"id": "sect_envoy_%d" % rng.randi_range(1000, 9999),
		"kind": "sect_envoy",
		"title": "%s使者临门 · %s" % [chosen.grade_label, chosen.name],
		"story": "%s外事长老踏云而至，观你治下颇有气象，愿在域内设外事驻寨收你为附属。" % chosen.name,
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
