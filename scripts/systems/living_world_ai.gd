extends RefCounted
class_name LivingWorldAI
## Living world AI: preserves neighbor settlement growth & adds multi-lateral diplomacy, annexation, raids, and aid.

const BloodlineData := preload("res://scripts/data/bloodline_data.gd")


static func _pair_key(uid_a: int, uid_b: int) -> String:
	var lo: int = mini(uid_a, uid_b)
	var hi: int = maxi(uid_a, uid_b)
	return "%d_%d" % [lo, hi]


static func init_relations(settlements: Array) -> Dictionary:
	var relations: Dictionary = {}
	for i in range(settlements.size()):
		var a: Dictionary = settlements[i]
		var uid_a: int = int(a.get("uid", -1))
		if uid_a < 0 or String(a.get("stance", "neutral")) == "annexed":
			continue
		for j in range(i + 1, settlements.size()):
			var b: Dictionary = settlements[j]
			var uid_b: int = int(b.get("uid", -1))
			if uid_b < 0 or String(b.get("stance", "neutral")) == "annexed":
				continue
			var key: String = _pair_key(uid_a, uid_b)
			var init_favor: int = 0
			if String(a.get("bloodline_type", "human")) == String(b.get("bloodline_type", "human")):
				init_favor += 10
			relations[key] = {
				"favor": init_favor,
				"stance": "neutral",
			}
	return relations


static func _ensure_relations(relations: Dictionary, settlements: Array) -> void:
	for i in range(settlements.size()):
		var a: Dictionary = settlements[i]
		var uid_a: int = int(a.get("uid", -1))
		if uid_a < 0 or String(a.get("stance", "neutral")) == "annexed":
			continue
		for j in range(i + 1, settlements.size()):
			var b: Dictionary = settlements[j]
			var uid_b: int = int(b.get("uid", -1))
			if uid_b < 0 or String(b.get("stance", "neutral")) == "annexed":
				continue
			var key: String = _pair_key(uid_a, uid_b)
			if not relations.has(key):
				relations[key] = {"favor": 0, "stance": "neutral"}


static func _promote_tier_if_ready(n: Dictionary, pop: int, cult_cnt: int, logs: Array[Dictionary]) -> Array:
	var tier: String = String(n.get("tier", "village"))
	var next_cult: int = cult_cnt
	if tier == "village" and pop >= 18:
		tier = "town"
		n["sprite"] = "bldg_npc_town"
		next_cult = maxi(next_cult, 2)
		var sm: Array = n.get("sale_manuals", [])
		if not sm.has("hundred_beast_body"):
			sm.append("hundred_beast_body")
			n["sale_manuals"] = sm
		logs.append({"msg": "【邻村兴盛】%s 人口日繁，扩建晋升为中立城镇！" % String(n.get("name", "邻村")), "tone": "info"})
	elif tier == "town" and pop >= 35:
		tier = "city"
		n["sprite"] = "bldg_npc_town"
		next_cult = maxi(next_cult, 4)
		logs.append({"msg": "【群雄并立】%s 气象大成，已化作方圆百里的中立雄城！" % String(n.get("name", "邻镇")), "tone": "info"})
	n["tier"] = tier
	n["cultivator_count"] = next_cult
	return [tier, next_cult]


static func tick_month(gs: Node) -> void:
	if gs == null:
		return
	var settlements: Array = gs.npc_settlements
	if settlements.is_empty():
		return

	var rng: RandomNumberGenerator = gs.rng
	var snap_era: int = int(gs.current_era)
	var sect_names: Array[String] = []
	for sc in GameData.SECT_CATALOG:
		sect_names.append(String(sc.name))
	var bnames: Dictionary = {}
	for bid_k in ["brick_house", "market", "town_clinic", "town_constable", "smithy", "immortal_abode"]:
		bnames[bid_k] = String(GameData.get_building(bid_k).get("name", bid_k))

	var res_deltas: Dictionary = {"silver": 0.0, "grain": 0.0, "spirit_stone": 0.0, "morale": 0.0, "pill_juqi": 0.0}
	var logs: Array[Dictionary] = []
	var expand_plan: Array[Dictionary] = [
		{"id": "brick_house", "goal": "扩建民居", "offset": Vector2i(-4, -2), "power_gain": 25},
		{"id": "market", "goal": "兴建坊市", "offset": Vector2i(4, -2), "power_gain": 20},
		{"id": "town_clinic", "goal": "兴建医馆", "offset": Vector2i(-2, 3), "power_gain": 15},
		{"id": "town_constable", "goal": "修筑箭楼", "offset": Vector2i(2, 3), "power_gain": 65},
		{"id": "smithy", "goal": "铸器锻兵", "offset": Vector2i(-5, 0), "power_gain": 55},
		{"id": "immortal_abode", "goal": "招募修士", "offset": Vector2i(5, 0), "power_gain": 90},
	]

	for i in range(settlements.size()):
		var n: Dictionary = settlements[i]
		if String(n.get("stance", "neutral")) == "annexed":
			continue

		var tier: String = String(n.get("tier", "village"))
		var pop: int = int(n.get("population", 10))
		var pw: int = int(n.get("power", 300))
		var sil: float = float(n.get("silver", 200.0))
		var raw_ai_res: Dictionary = n.get("ai_resources", {"grain": 90.0, "wood": 70.0, "stone": 50.0, "silver": sil})
		var ai_res: Dictionary = raw_ai_res.duplicate(true)
		var raw_b_list: Array = n.get("buildings", [])
		var b_list: Array = raw_b_list.duplicate(true)
		var cult_cnt: int = int(n.get("cultivator_count", 0))

		var grain_prod: float = 3.5 + float(pop) * 0.25
		var wood_prod: float = 5.0
		var stone_prod: float = 3.5
		var sil_prod: float = 14.0
		var has_ids: Array[String] = []
		for b_item in b_list:
			var bid: String = String(b_item.get("id", ""))
			has_ids.append(bid)
			match bid:
				"farm":
					grain_prod += 6.0
				"lumber":
					wood_prod += 7.0
				"market":
					sil_prod += 18.0
				"brick_house", "hut":
					sil_prod += 3.0
				"smithy":
					stone_prod += 3.0
					pw += 4
				"immortal_abode":
					pw += 12

		ai_res["grain"] = maxf(0.0, float(ai_res.get("grain", 90.0)) + grain_prod - float(pop) * 0.35)
		ai_res["wood"] = float(ai_res.get("wood", 70.0)) + wood_prod
		ai_res["stone"] = float(ai_res.get("stone", 50.0)) + stone_prod
		ai_res["silver"] = float(ai_res.get("silver", sil)) + sil_prod

		if float(ai_res.get("grain", 0.0)) >= 30.0 and rng.randf() < 0.50:
			pop += 1

		var has_sp_blood: bool = bool(n.get("has_special_bloodline", float(n.get("bloodline_purity", 0.0)) > 0.05))
		var ai_bt: String = String(n.get("bloodline_type", "human"))
		var ai_bp: float = float(n.get("bloodline_purity", 0.0))
		if has_sp_blood and rng.randf() < 0.22 and ai_bp < 0.95:
			ai_bp = clampf(ai_bp + 0.04, 0.10, 1.00)
			n["bloodline_purity"] = snappedf(ai_bp, 0.01)
		var ai_bstats: Dictionary = BloodlineData.get_bloodline_stats({"bloodline_type": ai_bt, "bloodline_purity": ai_bp})
		var ai_tenths: int = int(ai_bstats.get("tenths", 1)) if has_sp_blood else 0
		pw += int(round(float(rng.randi_range(12, 30) + cult_cnt * 6) * float(ai_bstats.get("atk_mult", 1.0))))
		var sm_cur: Array = n.get("sale_manuals", [])
		if has_sp_blood and ai_tenths >= 6 and cult_cnt >= 2:
			var race_unlock: String = ""
			if ai_bt == "dragon":
				race_unlock = "dragon_king_sutra"
			elif ai_bt == "demon" and ai_tenths >= 7:
				race_unlock = "demon_nine_star_edict"
			elif ai_bt == "ghost" and ai_tenths >= 7:
				race_unlock = "ghost_six_paths_sutra"
			if not race_unlock.is_empty() and not sm_cur.has(race_unlock):
				sm_cur.append(race_unlock)
				n["sale_manuals"] = sm_cur
		elif cult_cnt >= 1 and sm_cur.size() < 4 and rng.randf() < 0.08:
			var tier_pool: Array[String] = ["qingshi_qi", "bull_bone", "houtu_qi", "wood_elixir"]
			if tier == "town":
				tier_pool = ["hundred_beast_body", "soul_banner", "flame_palm", "qingfeng_step"]
			elif tier == "city":
				tier_pool = ["qingyun_sword_scroll", "dragon_scale_art", "ziwei_array_canon"]
			elif tier == "sect":
				tier_pool = ["wanshou_taming_script", "qingyun_sword_scroll", "ziwei_array_canon"]
			var cand_m := tier_pool[rng.randi_range(0, tier_pool.size() - 1)]
			if not sm_cur.has(cand_m):
				sm_cur.append(cand_m)
				n["sale_manuals"] = sm_cur

		var next_plan: Dictionary = {}
		for pl in expand_plan:
			if not has_ids.has(String(pl["id"])):
				next_plan = pl
				break
		var goal: String = "积蓄破境"
		if not next_plan.is_empty():
			goal = String(next_plan["goal"])
			if b_list.size() < 8 and float(ai_res.get("wood", 0.0)) >= 75.0 and float(ai_res.get("stone", 0.0)) >= 55.0 and float(ai_res.get("silver", 0.0)) >= 120.0:
				ai_res["wood"] = float(ai_res["wood"]) - 65.0
				ai_res["stone"] = float(ai_res["stone"]) - 45.0
				ai_res["silver"] = float(ai_res["silver"]) - 100.0
				var built_id: String = String(next_plan["id"])
				var used_offs: Dictionary = {Vector2i(0, 0): true, Vector2i(1, 0): true, Vector2i(0, 1): true, Vector2i(1, 1): true}
				for ex_b in b_list:
					if ex_b is Dictionary:
						used_offs[ex_b.get("offset", Vector2i.ZERO)] = true
				var cand_off: Vector2i = next_plan["offset"]
				if used_offs.has(cand_off):
					for alt_off in [Vector2i(-4, -3), Vector2i(4, -3), Vector2i(-4, 3), Vector2i(4, 3), Vector2i(0, -4), Vector2i(0, 4)]:
						if not used_offs.has(alt_off):
							cand_off = alt_off
							break
				b_list.append({"id": built_id, "offset": cand_off})
				pw += int(next_plan["power_gain"])
				if built_id == "immortal_abode":
					cult_cnt += 1
				var raw_sres: Dictionary = n.get("sale_resources", {})
				var sres_n: Dictionary = raw_sres.duplicate(true)
				sres_n["wood"] = int(sres_n.get("wood", 40)) + 10
				sres_n["grain"] = int(sres_n.get("grain", 60)) + 15
				n["sale_resources"] = sres_n
				logs.append({"msg": "【邻村扩建】%s 耗资筑起【%s】！" % [String(n.get("name", "邻村")), String(bnames.get(built_id, built_id))], "tone": "info"})
		elif cult_cnt < 5 and float(ai_res.get("silver", 0.0)) >= 220.0:
			goal = "招募修士"
			ai_res["silver"] = float(ai_res["silver"]) - 140.0
			cult_cnt += 1
			pw += 45

		var tier_res: Array = _promote_tier_if_ready(n, pop, cult_cnt, logs)
		tier = String(tier_res[0])
		cult_cnt = int(tier_res[1])

		if String(n.get("affiliated_sect_name", "")).is_empty() and snap_era >= 2 and not sect_names.is_empty() and rng.randf() < 0.04:
			n["affiliated_sect_name"] = sect_names[rng.randi_range(0, sect_names.size() - 1)]

		if bool(n.get("trade_active", false)) and String(n.get("stance", "neutral")) != "hostile":
			res_deltas["silver"] = float(res_deltas["silver"]) + 12.0
			if snap_era >= 2:
				res_deltas["spirit_stone"] = float(res_deltas["spirit_stone"]) + 3.0
			ai_res["silver"] = float(ai_res["silver"]) + 15.0
			if cult_cnt < 5 and rng.randf() < 0.12:
				cult_cnt += 1

		var stance: String = String(n.get("stance", "neutral"))
		if stance == "vassal":
			res_deltas["silver"] = float(res_deltas["silver"]) + 15.0
			res_deltas["grain"] = float(res_deltas["grain"]) + 10.0
			if tier != "village":
				res_deltas["spirit_stone"] = float(res_deltas["spirit_stone"]) + 4.0
		elif stance == "hostile" and pw >= 350 and rng.randf() < 0.08:
			res_deltas["morale"] = float(res_deltas["morale"]) - 2.0
			logs.append({"msg": "【邻村挑衅】敌对势力【%s】遣巡山小队袭扰边境，民心 -2！" % String(n.get("name", "敌邻")), "tone": "warn"})

		n["tier"] = tier
		n["population"] = pop
		n["power"] = pw
		n["silver"] = snappedf(float(ai_res["silver"]), 0.1)
		n["buildings"] = b_list
		n["ai_resources"] = ai_res
		n["ai_goal"] = goal
		n["cultivator_count"] = cult_cnt
		settlements[i] = n

	_tick_multilateral_relations(gs, settlements, res_deltas, logs)
	_tick_player_interactions(gs, settlements, res_deltas, logs)

	var non_zero: Dictionary = {}
	for k in res_deltas.keys():
		var val: float = float(res_deltas[k])
		if absf(val) > 0.001:
			non_zero[k] = val
	if not non_zero.is_empty():
		gs.add_resources(non_zero)
	for lg in logs:
		gs.log_message.emit(String(lg.get("msg", "")), String(lg.get("tone", "info")))
	gs.npc_settlements_changed.emit(settlements)


static func _tick_multilateral_relations(gs: Node, settlements: Array, _res_deltas: Dictionary, logs: Array[Dictionary]) -> void:
	var rng: RandomNumberGenerator = gs.rng
	var relations: Dictionary = gs.neighbor_relations
	_ensure_relations(relations, settlements)

	for i in range(settlements.size()):
		var a: Dictionary = settlements[i]
		if String(a.get("stance", "neutral")) == "annexed":
			continue
		var uid_a: int = int(a.get("uid", -1))
		for j in range(i + 1, settlements.size()):
			var b: Dictionary = settlements[j]
			if String(b.get("stance", "neutral")) == "annexed":
				continue
			var uid_b: int = int(b.get("uid", -1))
			var key: String = _pair_key(uid_a, uid_b)
			var rel: Dictionary = relations.get(key, {"favor": 0, "stance": "neutral"})
			var favor: int = int(rel.get("favor", 0))
			var pair_stance: String = String(rel.get("stance", "neutral"))

			var drift: int = rng.randi_range(-6, 6)
			if String(a.get("bloodline_type", "human")) == String(b.get("bloodline_type", "human")):
				drift += 2
			favor = clampi(favor + drift, -100, 100)

			if pair_stance != "ally" and favor >= 45:
				pair_stance = "ally"
				logs.append({"msg": "【邻邦结盟】%s 与 %s 互结攻守同盟！" % [String(a.get("name", "邻村")), String(b.get("name", "邻村"))], "tone": "info"})
			elif pair_stance != "hostile" and favor <= -45:
				pair_stance = "hostile"
				logs.append({"msg": "【邻邦交恶】%s 与 %s 因地界争端公开交恶！" % [String(a.get("name", "邻村")), String(b.get("name", "邻村"))], "tone": "warn"})
			elif pair_stance == "ally" and favor < 20:
				pair_stance = "neutral"
			elif pair_stance == "hostile" and favor > -15:
				pair_stance = "neutral"

			rel["favor"] = favor
			rel["stance"] = pair_stance
			relations[key] = rel

			var pw_a: int = int(a.get("power", 300))
			var pw_b: int = int(b.get("power", 300))
			if pair_stance == "ally" and rng.randf() < 0.15:
				a["silver"] = snappedf(float(a.get("silver", 0.0)) + 8.0, 0.1)
				b["silver"] = snappedf(float(b.get("silver", 0.0)) + 8.0, 0.1)
			elif pair_stance == "hostile":
				if pw_a >= pw_b * 2.2 and pw_a >= 600 and rng.randf() < 0.20:
					_annex_settlement(a, b, logs)
					settlements[i] = a
					settlements[j] = b
					break
				elif pw_b >= pw_a * 2.2 and pw_b >= 600 and rng.randf() < 0.20:
					_annex_settlement(b, a, logs)
					settlements[i] = a
					settlements[j] = b
					break
				elif rng.randf() < 0.18:
					a["power"] = maxi(100, pw_a - rng.randi_range(8, 22))
					b["power"] = maxi(100, pw_b - rng.randi_range(8, 22))
					settlements[i] = a
					settlements[j] = b


static func _annex_settlement(strong: Dictionary, weak: Dictionary, logs: Array[Dictionary]) -> void:
	var weak_pop: int = int(weak.get("population", 8))
	var weak_pw: int = int(weak.get("power", 150))
	var weak_sil: float = float(weak.get("silver", 50.0))
	weak["stance"] = "annexed"
	weak["population"] = 0
	weak["power"] = 0

	var new_pop: int = int(strong.get("population", 10)) + maxi(3, int(round(float(weak_pop) * 0.6)))
	var new_pw: int = int(strong.get("power", 300)) + int(round(float(weak_pw) * 0.45))
	var new_sil: float = float(strong.get("silver", 100.0)) + weak_sil * 0.5
	strong["population"] = new_pop
	strong["power"] = new_pw
	strong["silver"] = snappedf(new_sil, 0.1)
	var strong_res: Dictionary = strong.get("ai_resources", {})
	strong_res["silver"] = new_sil
	strong["ai_resources"] = strong_res

	logs.append({"msg": "【邻邦兼并】%s 兵临城下，一举吞并了弱邻【%s】！" % [String(strong.get("name", "强邻")), String(weak.get("name", "弱邻"))], "tone": "warn"})
	_promote_tier_if_ready(strong, new_pop, int(strong.get("cultivator_count", 0)), logs)


static func _tick_player_interactions(gs: Node, settlements: Array, res_deltas: Dictionary, logs: Array[Dictionary]) -> void:
	var rng: RandomNumberGenerator = gs.rng
	var in_cataclysm: bool = not String(gs.active_cataclysm_id).is_empty()
	var combat_info: Dictionary = gs.get_world_combat_power()
	var player_power: float = float(combat_info.get("total_power", 300.0))
	var player_silver: float = float(gs.resources.get("silver", 0.0))
	var player_morale: float = float(gs.resources.get("morale", 50.0))

	for i in range(settlements.size()):
		var n: Dictionary = settlements[i]
		var stance: String = String(n.get("stance", "neutral"))
		if stance == "annexed":
			continue
		var pw: float = float(n.get("power", 300))
		var name_str: String = String(n.get("name", "邻村"))

		if (stance == "hostile" or (stance == "neutral" and player_power < pw * 0.65)) and (in_cataclysm or player_power < pw * 0.75):
			if rng.randf() < (0.14 if stance == "hostile" else 0.06):
				var loss_silver: float = float(rng.randi_range(12, 28))
				var loss_grain: float = float(rng.randi_range(10, 24))
				res_deltas["silver"] = float(res_deltas["silver"]) - loss_silver
				res_deltas["grain"] = float(res_deltas["grain"]) - loss_grain
				res_deltas["morale"] = float(res_deltas["morale"]) - 3.0
				logs.append({"msg": "【趁火打劫】%s 趁本宗外患/虚弱之际越境劫掠（银两 -%d、粮食 -%d、民心 -3）！" % [name_str, int(loss_silver), int(loss_grain)], "tone": "danger"})
		elif stance in ["friendly", "vassal"] and (in_cataclysm or player_silver < 40.0 or player_morale < 45.0):
			var n_sil: float = float(n.get("silver", 0.0))
			if n_sil >= 80.0 and rng.randf() < 0.22:
				var aid_sil: float = float(rng.randi_range(18, 35))
				n["silver"] = snappedf(n_sil - aid_sil, 0.1)
				settlements[i] = n
				res_deltas["silver"] = float(res_deltas["silver"]) + aid_sil
				res_deltas["pill_juqi"] = float(res_deltas["pill_juqi"]) + 1.0
				logs.append({"msg": "【邻邦驰援】友善势力【%s】雪中送炭，遣使送来银两 %d 与聚气丹 1 枚！" % [name_str, int(aid_sil)], "tone": "jade"})
