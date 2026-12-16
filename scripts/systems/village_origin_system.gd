extends RefCounted
## Village Origin & Story Progression System (Pillars 1-6):
## Water survival + sickly/strong mortal trait upkeep, wild cave Qi-era awakening,
## talent emergence, wandering cultivator inflow, sect patronage tribute,
## immortal empowerment, underground ancient tomb excavation, beast bloodline fusion,
## and mortal-town vs immortal-sect vs bloodline-clan divergence.

const GeneticsSystem := preload("res://scripts/systems/genetics_system.gd")
const RealmData := preload("res://scripts/data/realm_data.gd")
const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const BloodlineData := preload("res://scripts/data/bloodline_data.gd")

const UNDERGROUND_TOMB_TEMPLATES: Array[Dictionary] = [
	{
		"id": "tomb_zhulong",
		"name": "烛龙古神陨落墓",
		"beast_name": "太古烛龙",
		"bloodline_type": "dragon",
		"secret_art_id": "art_dragon_scale",
		"desc": "村落地下百丈发现太古烛龙骸骨残墓，石棺封存着温热龙血精魄与《烛龙焚血秘法》骨简。",
	},
	{
		"id": "tomb_kunpeng",
		"name": "北冥鲲鹏遗冢",
		"beast_name": "苍穹鲲鹏",
		"bloodline_type": "yao",
		"secret_art_id": "art_kunpeng_devour",
		"desc": "地脉深处露出残破羽纹石殿，供奉一滴鲲鹏真灵精血，附带《鲲鹏吞天秘术》传承壁刻。",
	},
	{
		"id": "tomb_ancient_god",
		"name": "九星古神残墓",
		"beast_name": "太古星神",
		"bloodline_type": "demon",
		"secret_art_id": "art_ancient_god_body",
		"desc": "塌陷古井之下沉睡着九星古神战躯遗骸，残留星髓精血与《古神镇狱血诀》石碑。",
	},
	{
		"id": "tomb_phoenix",
		"name": "梧桐凰巢古陵",
		"beast_name": "九天真凰",
		"bloodline_type": "phoenix",
		"secret_art_id": "art_phoenix_rebirth",
		"desc": "地底灰烬中藏有一枚未冷的天凰火卵化石，可提炼涅槃凰血并悟出《天凰浴火秘法》。",
	},
	{
		"id": "tomb_witch",
		"name": "蛮荒祖巫石冢",
		"beast_name": "十二祖巫",
		"bloodline_type": "witch",
		"secret_art_id": "art_witch_totem",
		"desc": "祖先埋骨地更深处竟是太古祖巫秘冢，图腾石柱涌动滚烫蛮荒祖血与《祖巫血图腾秘法》。",
	},
]

const VILLAGE_ROUTES: Dictionary = {
	"undecided": {
		"id": "undecided",
		"label": "未定路线 · 原始村落",
		"short": "原始村落",
		"desc": "尚在开荒立村，未来可自由走向凡俗重镇、灵气宗门或异兽血脉古族。",
	},
	"mortal_town": {
		"id": "mortal_town",
		"label": "普通凡俗重镇（商道军阵）",
		"short": "普通重镇",
		"desc": "专走凡人城池重镇之路：粮银产出 +35%、自卫队防卫与攻城战力 +40%，纪元晋升免灵石门槛。",
	},
	"immortal_sect": {
		"id": "immortal_sect",
		"label": "灵气修仙宗门（仙法飞升）",
		"short": "修仙宗门",
		"desc": "聚灵引修入主仙途：江湖散修慕名概率提升，全员灵气吐纳 +20%，更易获上宗赏识与灌顶机缘。",
	},
	"bloodline_clan": {
		"id": "bloodline_clan",
		"label": "异兽血脉古族（返祖融合）",
		"short": "血脉古族",
		"desc": "深挖古墓传承异兽真血：门人攻城战力 +30%，融合异兽血脉后纯度额外 +1成并擅长血脉秘法。",
	},
}


static func default_sect_patronage() -> Dictionary:
	return {
		"active": false,
		"offered": false,
		"declined": false,
		"sect_id": "",
		"sect_name": "",
		"school": "",
		"tribute_interval_months": 6,
		"months_until_due": 6,
		"tribute_res": "grain",
		"tribute_amt": 35,
		"protection_power": 35.0,
		"trust": 0,
	}


static func pick_manual_from_registry(gs: Node, min_tier: int, max_tier: int, sect_id: String = "", school: String = "", fallback_id: String = "") -> String:
	var all_manuals: Dictionary = gs.get_all_manuals()
	var exact_sect: Array[String] = []
	var school_match: Array[String] = []
	var tier_match: Array[String] = []
	for mid_v in all_manuals.keys():
		var mid := String(mid_v)
		if gs.owned_manuals.has(mid):
			continue
		var m: Dictionary = all_manuals[mid]
		var tier := int(m.get("grade_tier", 0))
		if tier < min_tier or tier > max_tier:
			continue
		tier_match.append(mid)
		if not sect_id.is_empty() and String(m.get("sect_id", "")) == sect_id:
			exact_sect.append(mid)
		elif not school.is_empty() and String(m.get("school", "")) == school:
			school_match.append(mid)
	for pool in [exact_sect, school_match, tier_match]:
		if not pool.is_empty():
			return pool[gs.rng.randi_range(0, pool.size() - 1)]
	return fallback_id


static func _pick_patron_sect(gs: Node) -> Dictionary:
	var univ: Array = gs.get_sects_universe()
	var preferred: Array[Dictionary] = []
	var fallback: Array[Dictionary] = []
	for s_v in univ:
		if not (s_v is Dictionary):
			continue
		var s: Dictionary = s_v
		var sid := String(s.get("id", ""))
		if bool(s.get("conquered", false)) or gs.conquered_targets.has("rival_sect:" + sid):
			continue
		var already_aff := false
		for af in gs.affiliated_sects:
			if String(af.get("id", "")) == sid:
				already_aff = true
				break
		if already_aff:
			continue
		fallback.append(s)
		if String(s.get("tier", "")) in ["minor", "downstream", "mid"]:
			preferred.append(s)
	var pool := preferred if not preferred.is_empty() else fallback
	if pool.is_empty():
		return {}
	return pool[gs.rng.randi_range(0, pool.size() - 1)]


static func default_underground_tomb(seed_val: int) -> Dictionary:
	var tmpl: Dictionary = UNDERGROUND_TOMB_TEMPLATES[absi(seed_val) % UNDERGROUND_TOMB_TEMPLATES.size()]
	return {
		"id": String(tmpl.id),
		"name": String(tmpl.name),
		"beast_name": String(tmpl.beast_name),
		"bloodline_type": String(tmpl.bloodline_type),
		"secret_art_id": String(tmpl.secret_art_id),
		"desc": String(tmpl.desc),
		"discovered": false,
		"depth_stage": 0,
		"essence_stock": 0,
	}


static func tick_monthly_water_and_traits(gs: Node) -> void:
	var pop := maxi(1, gs.residents.size())
	var water_supply := 1.0 # natural rainwater base
	for b in gs.buildings:
		if not gs.is_building_operational(b):
			continue
		match String(b.get("id", "")):
			"village_well":
				water_supply += 12.0
			"village_dock":
				water_supply += 8.0
			"waterwheel_farm":
				water_supply += 6.0
	for r in gs.residents:
		if String(r.get("job", "")) == "water_carrier":
			water_supply += 9.0

	var water_use := float(pop) * 0.65
	var cur_w := float(gs.resources.get("water", 40.0))
	var next_w := clampf(cur_w + water_supply - water_use, 0.0, 160.0)
	gs.resources["water"] = snappedf(next_w, 0.1)

	var has_clinic := false
	for b in gs.buildings:
		if gs.is_building_operational(b) and String(b.get("id", "")) in ["village_clinic", "town_clinic"]:
			has_clinic = true
			break

	var changed := false
	for i in range(gs.residents.size()):
		var r: Dictionary = gs.residents[i]
		var dirty := false
		if next_w <= 0.1:
			r["mood"] = maxf(15.0, float(r.get("mood", 75.0)) - 4.0)
			dirty = true
		var t_info := GeneticsSystem.get_mortal_trait_info(r)
		var ill_risk := float(t_info.get("illness_risk", 0.0))
		if ill_risk > 0.0 and String(r.get("health_state", "healthy")) == "healthy":
			if not has_clinic and gs.rng.randf() < ill_risk:
				if float(gs.resources.get("herb", 0.0)) >= 2.0:
					gs.resources["herb"] = float(gs.resources["herb"]) - 2.0
				else:
					r["health_state"] = "sick"
					var def_ill := String(t_info.get("default_illness", ""))
					r["illness_name"] = def_ill if not def_ill.is_empty() else "先天旧疾复发"
					r["fatigue"] = minf(100.0, float(r.get("fatigue", 10.0)) + 15.0)
					dirty = true
		if dirty:
			gs.residents[i] = r
			changed = true

	if next_w <= 0.1 and gs.month % 3 == 0:
		gs.log_message.emit("【饮水告急】村中清水见底！请派村民右键点击河畔取水，或建造【甘泉青石井台】。", "warn")
	if changed:
		gs._sync_disciples_projection()
		gs.residents_changed.emit(gs.residents)


static func on_wild_cave_cleared(gs: Node, cave: Dictionary, explorer: Dictionary) -> void:
	if gs.starter_manual_found:
		return
	gs.starter_manual_found = true
	gs.qi_era_awakened = true
	gs.immortal_unlocked = true
	gs.grant_manual("basic_breath")
	var starter_mid := pick_manual_from_registry(gs, 0, 2, "", "", "qingshi_qi")
	gs.grant_manual(starter_mid)
	var all_manuals: Dictionary = gs.get_all_manuals()
	var starter_mname := String(all_manuals.get(starter_mid, {}).get("name", "《引气入门诀》"))
	gs.add_resources({"spirit_stone": 30})
	var exp_name := String(explorer.get("name", "自卫队探子")) if not explorer.is_empty() else "探荒先民"
	gs.log_message.emit("【古洞得法·灵气初开】%s 在野生洞府【%s】内发现古修骷髅、30 灵石与 %s！村子正式踏入灵气时代！" % [
		exp_name, String(cave.get("name", "野生石洞")), starter_mname
	], "gold")
	gs.story_state_changed.emit()

	if gs.pending_encounter.is_empty() and not gs.get("_fast_forwarding"):
		var enc := {
			"id": "story_cave_awakening_%d" % int(cave.get("uid", 1)),
			"kind": "cave_awakening",
			"cave_name": String(cave.get("name", "散修石洞")),
			"explorer_name": exp_name,
			"title": "野生洞府奇遇 · 枯骨留经",
			"story": "【%s】拨开荒林藤蔓走入【%s】，石室正中端坐一具风化多年的修仙者骷髅，面前摆着《修仙入门书 · %s》与三十块微光灵石。\n村中凡人从此见识到仙途玄妙——只要人口兴旺，便会逐渐涌现一学就懂的天骄苗子，并引来四方散修入驻！" % [
				exp_name, String(cave.get("name", "散修石洞")), starter_mname
			],
			"choices": [
				{"id": "bring_home", "label": "捧回村中研读（开启灵气时代·获 %s 与灵石）" % starter_mname},
			],
		}
		gs.pending_encounter = enc
		gs.encounter_prompted.emit(enc)


static func tick_monthly_story(gs: Node) -> void:
	# 1. Mortal talent emergence after starter manual is brought back
	if gs.starter_manual_found and gs.residents.size() >= 6:
		var awakened := false
		for i in range(gs.residents.size()):
			var r: Dictionary = gs.residents[i]
			if String(r.get("realm", "mortal")) != "mortal":
				continue
			if String(r.get("root_id", "mortal_none")) != "mortal_none":
				continue
			var chance := 0.06
			if int(r.get("wuxing", 50)) >= 60:
				chance += 0.05
			var aw_t := GeneticsSystem.get_mortal_trait_info(r)
			chance += float(aw_t.get("awakening_bonus", 0.0))
			if gs.village_route == "immortal_sect":
				chance += 0.04
			if gs.rng.randf() < chance:
				r["root_id"] = "dual" if gs.rng.randf() < 0.35 else "five"
				r["root"] = r["root_id"]
				r["wuxing"] = mini(99, int(r.get("wuxing", 50)) + 6)
				r["manual"] = "qingshi_qi" if gs.owned_manuals.has("qingshi_qi") else "basic_breath"
				GeneticsSystem.induct_cultivator(r)
				gs.residents[i] = r
				awakened = true
				gs.log_message.emit("【一学就懂·灵苗觉醒】村中人丁兴旺，【%s】读通野生洞府带回的入门仙书，自行引气入体迈入炼气一途！" % String(r.get("name", "村民")), "gold")
				break
		if awakened:
			gs._sync_disciples_projection()
			gs.residents_changed.emit(gs.residents)

	# 1.5 Low-morale villagers leave on their own (unless loyalty-locked or <=3 pop)
	if gs.residents.size() > 3:
		for r_dep in gs.residents:
			if float(r_dep.get("mood", 75.0)) <= 12.0 and not bool(r_dep.get("loyalty_locked", false)) and int(r_dep.get("away_months", 0)) <= 0:
				if gs.rng.randf() < 0.18:
					gs.banish_resident(int(r_dep.uid), "心灰意冷·自行离村")
					break

	# 2. Expanded idle/roaming NPC inflow (mortal wanderers pre-Qi-era + cultivators post-Qi-era, cap 6)
	if gs.pending_visitors.size() < 6:
		if gs.qi_era_awakened:
			var inflow_p := 0.24 if gs.village_route == "immortal_sect" else 0.16
			if gs.rng.randf() < inflow_p:
				var vc := GeneticsSystem.create_disciple_candidate(gs._next_uid, gs.rng, "human", maxi(1, gs.current_era))
				gs._next_uid += 1
				vc["origin"] = "慕名入驻散修"
				vc["realm"] = "lianqi" if gs.rng.randf() < 0.35 else "yinqi"
				var rcfg := RealmData.get_realm(String(vc.realm))
				vc["max_lifespan"] = int(rcfg.lifespan)
				vc["shouyuan"] = int(rcfg.lifespan)
				GeneticsSystem.refresh_aptitude_labels(vc)
				gs.pending_visitors.append(vc)
				gs.visitors_changed.emit(gs.pending_visitors)
				gs.log_message.emit("【散修慕名来投】游方散修【%s】（%s）听闻村中有灵气传承，特来叩门求留！" % [
					String(vc.get("name", "散修")), String(rcfg.get("name", "引气境"))
				], "jade")
		elif gs.rng.randf() < 0.20:
			var surname: String = ProdigyData.SURNAMES[gs.rng.randi_range(0, ProdigyData.SURNAMES.size() - 1)]
			var gender := "男" if gs.rng.randf() < 0.55 else "女"
			var gp_pool: Array[String] = ProdigyData.GIVEN_NAMES_M if gender == "男" else ProdigyData.GIVEN_NAMES_F
			var m_trait := GeneticsSystem.roll_mortal_trait(gs.rng)
			var m_pers := String(ProdigyData.PERSONALITIES[gs.rng.randi_range(0, ProdigyData.PERSONALITIES.size() - 1)].get("id", "diligent"))
			var m_origins := ["山野猎户", "避祸流民", "采药游医", "求医行旅"]
			var mv := GeneticsSystem._make_resident({
				"uid": gs._next_uid,
				"name": surname + gp_pool[gs.rng.randi_range(0, gp_pool.size() - 1)],
				"surname": surname,
				"gender": gender,
				"age": gs.rng.randi_range(16, 40),
				"generation": 1,
				"job": "farmer",
				"race": "human",
				"realm": "mortal",
				"root_id": "hidden_wisp" if gs.rng.randf() < 0.18 else "mortal_none",
				"physique": "mortal_body",
				"bloodline_purity": 0.08,
				"personality": m_pers,
				"mortal_trait": m_trait,
				"origin": m_origins[gs.rng.randi_range(0, m_origins.size() - 1)],
				"wuxing": gs.rng.randi_range(38, 72),
				"gengu": gs.rng.randi_range(38, 70),
				"luck": gs.rng.randi_range(35, 78),
			})
			gs._next_uid += 1
			gs.pending_visitors.append(mv)
			gs.visitors_changed.emit(gs.pending_visitors)
			gs.log_message.emit("【流民投奔】%s【%s】（先天：%s）行经村口，愿入村效力！" % [
				String(mv.get("origin", "流民")), String(mv.get("name", "旅人")), String(mv.get("mortal_trait_label", "平实凡胎"))
			], "jade")

	# 3. Early sect patronage offer (ties into existing affiliated_sects / sects_universe) & periodic tribute
	var pat: Dictionary = gs.sect_patronage
	if gs.qi_era_awakened and gs.affiliated_sects.is_empty() and not bool(pat.get("offered", false)) and (gs.residents.size() >= 7 or gs.buildings.size() >= 4):
		if gs.pending_encounter.is_empty():
			var patron_sect := _pick_patron_sect(gs)
			if not patron_sect.is_empty():
				pat["offered"] = true
				pat["sect_id"] = String(patron_sect.get("id", ""))
				pat["sect_name"] = String(patron_sect.get("name", "附近宗门"))
				pat["school"] = String(patron_sect.get("school", ""))
				gs.sect_patronage = pat
				var pname := String(patron_sect.get("name", "附近宗门"))
				var pgrade := String(patron_sect.get("grade_label", "外门宗派"))
				var enc_pat := {
					"id": "story_sect_patronage",
					"kind": "sect_patronage_offer",
					"sect_data": patron_sect,
					"title": "宗门扶持 · %s执事到访" % pname,
					"story": "附近的【%s】（%s）外事执事途经此处，见你这小村落竟已有灵气气象与防御自卫雏形，主动抛出扶持之意。\n「若愿每半年定期纳贡 35 份灵谷并成为本宗附属，本宗可派人庇护此村（护村战力 +35），并赐下本宗典籍！」" % [pname, pgrade],
					"choices": [
						{"id": "accept_patronage", "label": "应允纳贡附属（归附【%s】· 每6月贡35灵谷换庇护与功法）" % pname},
						{"id": "decline_patronage", "label": "婉拒扶持（自立更生，不作附庸）"},
					],
				}
				gs.pending_encounter = enc_pat
				gs.encounter_prompted.emit(enc_pat)

	if bool(pat.get("active", false)):
		var pat_sname := String(pat.get("sect_name", ""))
		if pat_sname.is_empty() and not gs.affiliated_sects.is_empty():
			pat_sname = String(gs.affiliated_sects[0].get("name", "扶持宗门"))
		var left := int(pat.get("months_until_due", 6)) - 1
		if left <= 0:
			var t_res := String(pat.get("tribute_res", "grain"))
			var t_amt := float(pat.get("tribute_amt", 35))
			if float(gs.resources.get(t_res, 0.0)) >= t_amt:
				gs.resources[t_res] = float(gs.resources[t_res]) - t_amt
				pat["trust"] = int(pat.get("trust", 0)) + 1
				var tr := int(pat["trust"])
				var bonus_mid := pick_manual_from_registry(gs, 3, 7, String(pat.get("sect_id", "")), String(pat.get("school", ""))) if tr >= 2 else ""
				if not bonus_mid.is_empty():
					gs.grant_manual(bonus_mid)
					var bm_name := String(gs.get_all_manuals().get(bonus_mid, {}).get("name", bonus_mid))
					gs.log_message.emit("【宗门回馈】【%s】感念村落按期进贡，赐下秘传典籍 %s！" % [pat_sname, bm_name], "gold")
				else:
					gs.add_resources({"spirit_stone": 12, "pill_juqi": 1})
					gs.log_message.emit("【宗门纳贡】已向【%s】缴纳定期 %s %.0f，获回赐 12 灵石与聚气丹。" % [pat_sname, GameData.get_res_cn(t_res), t_amt], "jade")
			else:
				gs.log_message.emit("【宗门催贡】本季未凑足 %s %.0f 供奉，【%s】暂缓赐法。" % [GameData.get_res_cn(t_res), t_amt, pat_sname], "warn")
			pat["months_until_due"] = int(pat.get("tribute_interval_months", 6))
		else:
			pat["months_until_due"] = left
		gs.sect_patronage = pat

	# 4. Immortal Empowerment (仙人灌顶) for extraordinary villagers
	if gs.qi_era_awakened and int(gs.empower_cooldown_months) <= 0 and gs.pending_encounter.is_empty():
		var emp_p := 0.06 if gs.village_route == "immortal_sect" else 0.035
		if gs.rng.randf() < emp_p:
			var best_cand := _pick_prodigy_for_empowerment(gs)
			if not best_cand.is_empty():
				var cname := String(best_cand.get("name", "天骄"))
				var enc_emp := {
					"id": "story_immortal_empower_%d_%d" % [gs.year, int(best_cand.uid)],
					"kind": "immortal_empowerment",
					"resident_uid": int(best_cand.uid),
					"title": "机缘骤降 · 仙人灌顶",
					"story": "天际忽落青霞长虹！一名游历云游的大能恰好路过村口，一眼看中了天赋迥异的【%s】（悟性 %d · %s）：\n「此子合该承我半道衣钵，你村若愿以 25 灵石燃香摆坛，我便为他当场仙人灌顶、连破桎梏！」" % [
						cname, int(best_cand.get("wuxing", 50)), String(best_cand.get("mortal_trait_label", "非凡"))
					],
					"choices": [
						{"id": "accept_empower", "label": "燃香摆坛（消耗 25 灵石，为【%s】仙人灌顶传功）" % cname},
						{"id": "decline_empower", "label": "不敢惊扰真仙，谢礼目送"},
					],
				}
				gs.pending_encounter = enc_emp
				gs.encounter_prompted.emit(enc_emp)

	# 5. Underground ancient tomb discovery below village
	var tomb: Dictionary = gs.underground_tomb
	if not bool(tomb.get("discovered", false)) and (gs.buildings.size() >= 5 or gs.current_era >= 1) and gs.pending_encounter.is_empty():
		tomb["discovered"] = true
		tomb["depth_stage"] = 1
		tomb["essence_stock"] = int(tomb.get("essence_stock", 0)) + 1
		gs.underground_tomb = tomb
		gs.story_state_changed.emit()
		var enc_tomb := {
			"id": "story_underground_tomb",
			"kind": "underground_tomb_discovery",
			"title": "地底异变 · 发现【%s】" % String(tomb.name),
			"story": "%s\n已随挖掘取得第一滴【%s精血原液】！可在「门人名录 -> 炼体与血脉」深挖古墓并令后辈融合异兽血脉、修习血脉秘法。" % [
				String(tomb.desc), String(tomb.beast_name)
			],
			"choices": [
				{"id": "open_tomb", "label": "封存墓口并取用真血（开启地下古墓深挖与血脉融合）"},
			],
		}
		gs.pending_encounter = enc_tomb
		gs.encounter_prompted.emit(enc_tomb)

	# 6. Branching route choice (普通城镇 vs 灵气宗门 vs 血脉古族)
	if gs.village_route == "undecided" and (gs.residents.size() >= 7 or gs.current_era >= 1) and gs.pending_encounter.is_empty():
		var enc_route := {
			"id": "story_village_route_choice",
			"kind": "village_route_choice",
			"title": "立村定鼎 · 发展道路抉择",
			"story": "部落渐成村镇规模，村中长老聚议未来千秋之路：\n• 【普通凡俗重镇】：不强求修仙灵脉，靠商旅银粮与钢铁自卫军镇压四方，后期亦能出征攻城。\n• 【灵气修仙宗门】：全力求仙问道，广招散修共抗兽潮邪修。\n• 【异兽血脉古族】：依托古墓真血融血返祖，一力破万法！",
			"choices": [
				{"id": "route_mortal_town", "label": "走普通凡俗重镇（商税银粮+35% · 自卫战力+40% · 免灵石晋升）"},
				{"id": "route_immortal_sect", "label": "立灵气修仙宗门（广纳散修 · 灵气效率+20%）"},
				{"id": "route_bloodline_clan", "label": "建异兽血脉古族（血脉融合+1成纯度 · 攻城战力+30%）"},
			],
		}
		gs.pending_encounter = enc_route
		gs.encounter_prompted.emit(enc_route)


static func _pick_prodigy_for_empowerment(gs: Node) -> Dictionary:
	var best := {}
	var best_score := -1
	for r in gs.residents:
		if int(r.get("age", 18)) < 12 or int(r.get("away_months", 0)) > 0:
			continue
		var score := int(r.get("wuxing", 50)) + int(r.get("luck", 50))
		var emp_t := GeneticsSystem.get_mortal_trait_info(r)
		score += maxi(0, int(emp_t.get("wuxing_delta", 0)) + int(emp_t.get("luck_delta", 0)))
		if String(r.get("physique", "mortal_body")) != "mortal_body":
			score += 25
		if score > best_score and score >= 112:
			best_score = score
			best = r
	return best


static func excavate_underground_tomb(gs: Node) -> Dictionary:
	var tomb: Dictionary = gs.underground_tomb
	if not bool(tomb.get("discovered", false)):
		return {"ok": false, "message": "村落地下尚未发现远古墓地（扩建村镇至 5 座建筑后触发）"}
	var stage := int(tomb.get("depth_stage", 1))
	if stage >= 3:
		return {"ok": false, "message": "【%s】主墓已掘至尽头，可随时耗用精血或妖兽精血融合血脉" % String(tomb.name)}
	var cost := {"stone": 30 + stage * 25, "wood": 20 + stage * 15, "silver": 25 + stage * 20}
	if not gs.can_afford(cost):
		return {"ok": false, "message": "深挖古墓需青石 %d、灵木 %d、银两 %d" % [cost.stone, cost.wood, cost.silver]}
	gs.spend_resources(cost)
	stage += 1
	tomb["depth_stage"] = stage
	tomb["essence_stock"] = int(tomb.get("essence_stock", 0)) + 1
	gs.underground_tomb = tomb
	gs.add_resources({"beast_blood": 3, "spirit_stone": 18})
	var art_id := String(tomb.get("secret_art_id", ""))
	if stage >= 2 and not art_id.is_empty():
		gs.grant_manual(art_id)
	gs.story_state_changed.emit()
	gs.log_message.emit("【深挖古墓】掘开【%s】第 %d 层墓室，获异兽真血原液 ×1、妖兽精血 +3 并参悟血脉秘法！" % [String(tomb.name), stage], "gold")
	return {"ok": true, "depth_stage": stage, "essence_stock": int(tomb.essence_stock)}


static func fuse_beast_bloodline(gs: Node, resident_uid: int, bloodline_override: String = "") -> Dictionary:
	var idx: int = gs._find_resident_idx(resident_uid)
	if idx < 0:
		return {"ok": false, "message": "未找到目标门人"}
	var tomb: Dictionary = gs.underground_tomb
	var btype := bloodline_override if BloodlineData.BLOODLINE_TYPES.has(bloodline_override) else String(tomb.get("bloodline_type", "dragon"))
	var used_tomb_essence := int(tomb.get("essence_stock", 0)) > 0
	if used_tomb_essence:
		tomb["essence_stock"] = int(tomb.essence_stock) - 1
		gs.underground_tomb = tomb
	else:
		var cost := {"beast_blood": 3, "spirit_stone": 15}
		if not gs.can_afford(cost):
			return {"ok": false, "message": "缺乏古墓真血原液（或妖兽精血 ×3 与 灵石 ×15）"}
		gs.spend_resources(cost)

	var r: Dictionary = gs.residents[idx]
	var purity_gain := 0.28 + (0.10 if gs.village_route == "bloodline_clan" else 0.0)
	r["bloodline_type"] = btype
	r["bloodline_purity"] = clampf(maxf(0.40, float(r.get("bloodline_purity", 0.1)) + purity_gain), 0.10, 1.0)
	if String(r.get("realm", "mortal")) == "mortal":
		GeneticsSystem.induct_cultivator(r)
	var art_id := String(tomb.get("secret_art_id", ""))
	if art_id.is_empty() or not bloodline_override.is_empty():
		for tmpl in UNDERGROUND_TOMB_TEMPLATES:
			if String(tmpl.bloodline_type) == btype:
				art_id = String(tmpl.secret_art_id)
				break
	var all_manuals: Dictionary = gs.get_all_manuals()
	if not art_id.is_empty() and all_manuals.has(art_id):
		gs.grant_manual(art_id)
		r["manual"] = art_id
		r["manual_mastery"] = maxf(float(r.get("manual_mastery", 0.0)), 20.0)
	GeneticsSystem.refresh_aptitude_labels(r)
	gs.residents[idx] = r
	gs._sync_disciples_projection()
	gs.residents_changed.emit(gs.residents)
	gs.story_state_changed.emit()

	var binfo: Dictionary = BloodlineData.BLOODLINE_TYPES.get(btype, {})
	var msg := "【异兽血脉融合】%s 融合【%s】成功，血脉纯度提升至 %d 成并掌握秘法！" % [
		String(r.get("name", "门人")), String(binfo.get("name", btype)), int(r.get("bloodline_tenths", 4))
	]
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "message": msg, "bloodline_type": btype, "bloodline_tenths": int(r.get("bloodline_tenths", 4))}


static func apply_village_route(gs: Node, route_id: String) -> Dictionary:
	if not VILLAGE_ROUTES.has(route_id) or route_id == "undecided":
		return {"ok": false, "message": "未知发展路线"}
	gs.village_route = route_id
	match route_id:
		"mortal_town":
			gs.add_resources({"silver": 120, "grain": 80, "iron": 35, "talisman_guard": 2})
			if gs.has_method("grant_tech"):
				gs.grant_tech("tech_mortal_guild")
			if gs.has_method("grant_artifact_blueprint"):
				gs.grant_artifact_blueprint("heavy_halberd_mortal")
				gs.grant_artifact_blueprint("pavilion_shield")
		"immortal_sect":
			gs.qi_era_awakened = true
			gs.immortal_unlocked = true
			gs.add_resources({"spirit_stone": 60, "pill_juqi": 2})
		"bloodline_clan":
			var tomb: Dictionary = gs.underground_tomb
			tomb["discovered"] = true
			tomb["depth_stage"] = maxi(1, int(tomb.get("depth_stage", 0)))
			tomb["essence_stock"] = int(tomb.get("essence_stock", 0)) + 1
			gs.underground_tomb = tomb
			gs.add_resources({"beast_blood": 4, "spirit_stone": 35})
	gs.story_state_changed.emit()
	var lbl := String(VILLAGE_ROUTES[route_id].get("label", route_id))
	gs.log_message.emit("【定鼎之路】村落择定未来路线：%s！" % lbl, "gold")
	return {"ok": true, "route": route_id, "label": lbl}


static func resolve_story_encounter(gs: Node, enc: Dictionary, choice_id: String) -> String:
	var kind := String(enc.get("kind", ""))
	match kind:
		"cave_awakening":
			gs.qi_era_awakened = true
			gs.immortal_unlocked = true
			gs.story_state_changed.emit()
			return "枯骨入门经卷已携回村内藏放，灵气时代正式开启！"
		"sect_patronage_offer":
			var pat: Dictionary = gs.sect_patronage
			var sdata: Dictionary = enc.get("sect_data", {})
			if sdata.is_empty():
				sdata = _pick_patron_sect(gs)
			var sid := String(sdata.get("id", pat.get("sect_id", "")))
			var sname := String(sdata.get("name", pat.get("sect_name", "扶持宗门")))
			var s_school := String(sdata.get("school", pat.get("school", "")))
			if choice_id == "accept_patronage":
				pat["active"] = true
				pat["declined"] = false
				pat["sect_id"] = sid
				pat["sect_name"] = sname
				pat["school"] = s_school
				pat["months_until_due"] = 6
				gs.sect_patronage = pat
				if not sdata.is_empty() and gs.affiliated_sects.size() < gs.MAX_AFFILIATED_SECTS:
					gs._affiliate_with_sect(sdata)
				var gift_mid := pick_manual_from_registry(gs, 1, 5, sid, s_school, "wood_elixir")
				if not gift_mid.is_empty():
					gs.grant_manual(gift_mid)
				var gift_mname := String(gs.get_all_manuals().get(gift_mid, {}).get("name", "入门丹诀"))
				gs.add_resources({"pill_juqi": 1})
				gs.story_state_changed.emit()
				return "已归附【%s】并结成前期扶持契约：护村战力 +35，获赠 %s 与聚气丹！" % [sname, gift_mname]
			pat["active"] = false
			pat["declined"] = true
			gs.sect_patronage = pat
			gs.story_state_changed.emit()
			return "婉拒【%s】招揽，决定凭自身村落硬抗兽潮与邪修！" % sname
		"immortal_empowerment":
			var ruid := int(enc.get("resident_uid", -1))
			if choice_id == "accept_empower":
				if float(gs.resources.get("spirit_stone", 0.0)) < 25.0:
					return "灵石不足 25 块，真仙叹息摇头化虹而去。"
				gs.resources["spirit_stone"] = float(gs.resources["spirit_stone"]) - 25.0
				gs.resources_changed.emit(gs.resources)
				var ridx: int = gs._find_resident_idx(ruid)
				if ridx >= 0:
					var res: Dictionary = gs.residents[ridx]
					res["empowered"] = true
					if String(res.get("root_id", "mortal_none")) in ["mortal_none", "hidden_wisp", "five"]:
						res["root_id"] = "dual"
					if String(res.get("realm", "mortal")) == "mortal":
						GeneticsSystem.induct_cultivator(res)
					res["qi_exp"] = float(res.get("qi_exp", 0.0)) + 140.0
					res["wuxing"] = mini(99, int(res.get("wuxing", 50)) + 10)
					res["shouyuan"] = int(res.get("shouyuan", 70)) + 15
					res["max_lifespan"] = int(res.get("max_lifespan", 70)) + 15
					GeneticsSystem.refresh_aptitude_labels(res)
					gs.residents[ridx] = res
					gs._sync_disciples_projection()
					gs.residents_changed.emit(gs.residents)
					gs.empower_cooldown_months = 48
					return "真仙一指点落【%s】眉心！大能灌顶破开瓶颈，悟性与寿元暴涨！" % String(res.get("name", "弟子"))
			return "礼送云游真仙远去。"
		"underground_tomb_discovery":
			var tomb: Dictionary = gs.underground_tomb
			tomb["discovered"] = true
			tomb["depth_stage"] = maxi(1, int(tomb.get("depth_stage", 1)))
			gs.underground_tomb = tomb
			gs.story_state_changed.emit()
			return "已记下地下【%s】入口，可随时于门人名录深挖并融合异兽血脉。" % String(tomb.get("name", "远古墓地"))
		"village_route_choice":
			if choice_id == "route_mortal_town":
				return String(apply_village_route(gs, "mortal_town").get("label", ""))
			elif choice_id == "route_bloodline_clan":
				return String(apply_village_route(gs, "bloodline_clan").get("label", ""))
			return String(apply_village_route(gs, "immortal_sect").get("label", ""))
	return ""
