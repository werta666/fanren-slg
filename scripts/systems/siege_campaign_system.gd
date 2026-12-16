extends RefCounted
## Expeditionary Siege & Sect-Conquest System (Pillar 7: 攻城 / 打宗门).
## Supports multi-stage tactical siege campaigns against Neighbor Cities,
## Kyushu Atlas Towns, and Rival Cultivation Sects with monthly conquered tributes.

const WorldAtlasData := preload("res://scripts/data/world_atlas_data.gd")
const VillageOriginSystem := preload("res://scripts/systems/village_origin_system.gd")
const MortalMilitaryData := preload("res://scripts/data/mortal_military_data.gd")


static func build_target_info(gs: Node, target_kind: String, target_id: String) -> Dictionary:
	match target_kind:
		"neighbor_city":
			var uid := int(target_id)
			for n in gs.npc_settlements:
				if int(n.get("uid", -1)) == uid:
					var base_pow := maxf(80.0, float(n.get("military_power", 90.0)) + float(n.get("pop", 12)) * 4.0)
					return {
						"target_kind": "neighbor_city",
						"target_id": target_id,
						"key": "neighbor_city:" + target_id,
						"target_name": String(n.get("name", "邻邦重镇")),
						"wall_hp": roundf(base_pow * 1.4),
						"garrison_power": base_pow,
						"formation_power": 0.0,
						"tax_reward": {"silver": 18, "grain": 22},
						"loot_rewards": {"silver": 160, "grain": 120, "iron": 40, "spirit_stone": 35},
						"sect_manual_reward": "",
					}
		"atlas_town":
			var reg := WorldAtlasData.get_region(target_id)
			if not reg.is_empty():
				var danger := maxi(1, int(reg.get("danger_tier", 1)))
				var base_pow := 140.0 + float(danger) * 110.0
				return {
					"target_kind": "atlas_town",
					"target_id": target_id,
					"key": "atlas_town:" + target_id,
					"target_name": String(reg.get("name", target_id)),
					"wall_hp": roundf(base_pow * 1.6),
					"garrison_power": base_pow,
					"formation_power": float(danger) * 45.0,
					"tax_reward": {"silver": 28 + danger * 10, "spirit_stone": 12 + danger * 8},
					"loot_rewards": {"silver": 240 + danger * 80, "grain": 140, "spirit_stone": 60 + danger * 35},
					"sect_manual_reward": "",
				}
		"rival_sect":
			for s in gs.sects_universe:
				if String(s.get("id", "")) == target_id:
					var grade := maxi(1, int(s.get("grade", 1)))
					var inv_g := maxi(1, 6 - grade)
					var base_pow := 180.0 + float(inv_g) * 130.0
					var min_t := 9 if grade <= 2 else (6 if grade <= 5 else 3)
					var max_t := 14 if grade <= 2 else (11 if grade <= 5 else 8)
					var m_pick := VillageOriginSystem.pick_manual_from_registry(gs, min_t, max_t, target_id, String(s.get("school", "")), "qingming_sword_sutra")
					return {
						"target_kind": "rival_sect",
						"target_id": target_id,
						"key": "rival_sect:" + target_id,
						"target_name": String(s.get("name", "敌对宗门")),
						"wall_hp": roundf(base_pow * 1.3),
						"garrison_power": base_pow,
						"formation_power": 110.0 + float(inv_g) * 70.0,
						"tax_reward": {"spirit_stone": 25 + inv_g * 12, "silver": 20},
						"loot_rewards": {"spirit_stone": 140 + inv_g * 55, "spirit_jade": 4 + inv_g * 2, "pill_zhuji": 2},
						"sect_manual_reward": m_pick,
					}
	return {}


static func _compute_squad_power(gs: Node, squad_uids: Array) -> Dictionary:
	var picked: Array[int] = []
	for u_v in squad_uids:
		var uid := int(u_v)
		if not gs.get_resident(uid).is_empty() and not picked.has(uid):
			picked.append(uid)
	if picked.is_empty():
		var candidates: Array[Dictionary] = []
		for r in gs.residents:
			if int(r.get("age", 18)) >= 14 and int(r.get("away_months", 0)) <= 0:
				candidates.append(r)
		candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var am := 1 if String(a.get("job", "")) == "militia" else 0
			var bm := 1 if String(b.get("job", "")) == "militia" else 0
			if am != bm:
				return am > bm
			return int(a.get("evaluation", {}).get("power", 40)) > int(b.get("evaluation", {}).get("power", 40))
		)
		for i in range(mini(6, candidates.size())):
			picked.append(int(candidates[i].uid))

	var atk := 0.0
	var names: Array[String] = []
	for uid in picked:
		var r: Dictionary = gs.get_resident(uid)
		if r.is_empty():
			continue
		names.append(String(r.get("name", "门人")))
		var p := float(r.get("evaluation", {}).get("power", 45))
		var troop_id := String(r.get("mortal_troop", "none"))
		var wall_bonus := float(MortalMilitaryData.get_troop(troop_id).get("wall_mult", 1.0))
		if String(r.get("job", "")) == "militia":
			p *= 1.25
			if gs.village_route == "mortal_town":
				p *= 1.40
				if bool(gs.unlocked_techs.get("tech_grand_charter", false)):
					p *= 1.35
		if gs.village_route == "bloodline_clan":
			p *= 1.30
		if wall_bonus > 1.01:
			p *= (1.0 + (wall_bonus - 1.0) * 0.35)
		atk += p
	if bool(gs.sect_patronage.get("active", false)):
		atk += float(gs.sect_patronage.get("protection_power", 35.0)) * 0.8
	return {"uids": picked, "names": names, "power": maxf(40.0, atk)}


static func launch_campaign(gs: Node, target_kind: String, target_id: String, squad_uids: Array = []) -> Dictionary:
	if not gs.active_siege.is_empty():
		return {"ok": false, "message": "已有攻城/伐宗战役正在进行中"}
	var info := build_target_info(gs, target_kind, target_id)
	if info.is_empty():
		return {"ok": false, "message": "未找到目标城池或宗门"}
	if gs.conquered_targets.has(String(info.key)):
		return {"ok": false, "message": "【%s】已被攻占并纳入治下进贡" % String(info.target_name)}
	var sq := _compute_squad_power(gs, squad_uids)
	if (sq.uids as Array).is_empty():
		return {"ok": false, "message": "村中暂无可出征青壮"}

	var def_hp := float(info.wall_hp) + float(info.garrison_power) + float(info.formation_power)
	var atk_hp := float(sq.power) * 2.2
	gs.active_siege = {
		"target_kind": target_kind,
		"target_id": target_id,
		"key": String(info.key),
		"target_name": String(info.target_name),
		"stage": 1,
		"max_stages": 3,
		"squad_uids": sq.uids,
		"squad_names": sq.names,
		"attacker_power": snappedf(float(sq.power), 0.1),
		"attacker_hp": snappedf(atk_hp, 0.1),
		"attacker_max_hp": snappedf(atk_hp, 0.1),
		"defender_hp": snappedf(def_hp, 0.1),
		"defender_max_hp": snappedf(def_hp, 0.1),
		"wall_hp": float(info.wall_hp),
		"formation_hp": float(info.formation_power),
		"loot_rewards": info.loot_rewards,
		"tax_reward": info.tax_reward,
		"sect_manual_reward": String(info.sect_manual_reward),
		"battle_log": ["大军开拔至【%s】外围（我方战力 %.0f vs 守备/阵基 %.0f）。" % [String(info.target_name), float(sq.power), def_hp]],
	}
	gs.siege_updated.emit(gs.active_siege)
	_prompt_siege_modal(gs)
	return {"ok": true, "siege": gs.active_siege}


static func _prompt_siege_modal(gs: Node) -> void:
	if gs.active_siege.is_empty() or not gs.pending_encounter.is_empty() or gs.get("_fast_forwarding"):
		return
	var sg: Dictionary = gs.active_siege
	var st := int(sg.get("stage", 1))
	var st_title := "第一阶段 · 破城门/摧山门" if st == 1 else ("第二阶段 · 巷战/破护山大阵" if st == 2 else "第三阶段 · 决战中枢/夺旗立威")
	var logs_arr: Array = sg.get("battle_log", [])
	var last_line := String(logs_arr[logs_arr.size() - 1]) if not logs_arr.is_empty() else ""
	var enc := {
		"id": "siege_%s_%d" % [String(sg.get("target_id", "x")), st],
		"kind": "siege_battle",
		"title": "%s · %s" % [String(sg.get("target_name", "敌城")), st_title],
		"story": "%s\n出征队：%s\n我军士气兵力：%.0f / %.0f  |  敌方城防/守军：%.0f / %.0f" % [
			last_line, "、".join(sg.get("squad_names", [])),
			float(sg.get("attacker_hp", 100.0)), float(sg.get("attacker_max_hp", 100.0)),
			float(sg.get("defender_hp", 100.0)), float(sg.get("defender_max_hp", 100.0))
		],
		"choices": [
			{"id": "assault", "label": "全军强攻（均衡突击城门/山门）"},
			{"id": "bombard", "label": "符阵齐射（消耗引雷符重创城墙大阵，若无符则普通强攻）"},
			{"id": "duel", "label": "强者斗将（主将阵前破敌，战损更低但极重单体战力）"},
			{"id": "retreat", "label": "鸣金收兵（暂且撤回本村休整）"},
		],
	}
	gs.pending_encounter = enc
	gs.encounter_prompted.emit(enc)


static func advance_stage(gs: Node, tactic: String = "assault") -> Dictionary:
	if gs.active_siege.is_empty():
		return {"ok": false, "message": "当前无进行中的攻城战役"}
	var sg: Dictionary = gs.active_siege
	if tactic == "retreat":
		var tname_r := String(sg.get("target_name", "敌方"))
		gs.active_siege = {}
		gs.siege_updated.emit({})
		return {"ok": true, "finished": true, "victory": false, "message": "已从【%s】鸣金退回，保存了有生力量。" % tname_r}

	var atk_pow := float(sg.get("attacker_power", 100.0))
	var dmg_to_def := atk_pow * 0.95
	var dmg_to_atk := float(sg.get("defender_max_hp", 200.0)) * 0.14
	var tactic_note := "全军强攻推进"
	if tactic == "bombard":
		if int(gs.resources.get("talisman_breach", 0)) >= 1:
			gs.resources["talisman_breach"] = int(gs.resources["talisman_breach"]) - 1
			gs.resources_changed.emit(gs.resources)
			dmg_to_def *= 1.85
			dmg_to_atk *= 0.68
			tactic_note = "破阵穿城符直碎城墙阵基"
		elif int(gs.resources.get("talisman_thunder", 0)) >= 1:
			gs.resources["talisman_thunder"] = int(gs.resources["talisman_thunder"]) - 1
			gs.resources_changed.emit(gs.resources)
			dmg_to_def *= 1.55
			dmg_to_atk *= 0.75
			tactic_note = "引雷符齐轰炸裂城门/大阵"
		else:
			dmg_to_def *= 1.05
			tactic_note = "箭雨火攻掩护推进"
	elif tactic == "duel":
		dmg_to_def *= 1.18
		dmg_to_atk *= 0.65
		tactic_note = "悍将单骑破阵"

	var cur_def := maxf(0.0, float(sg.get("defender_hp", 0.0)) - dmg_to_def)
	var cur_atk := maxf(0.0, float(sg.get("attacker_hp", 0.0)) - dmg_to_atk)
	sg["defender_hp"] = snappedf(cur_def, 0.1)
	sg["attacker_hp"] = snappedf(cur_atk, 0.1)

	var st := int(sg.get("stage", 1))
	var logs: Array = sg.get("battle_log", [])
	logs.append("第 %d 阶段【%s】：击溃敌防 %.0f，我方折损 %.0f。" % [st, tactic_note, dmg_to_def, dmg_to_atk])
	sg["battle_log"] = logs

	var finished := (cur_def <= 0.0) or (cur_atk <= 0.0) or (st >= int(sg.get("max_stages", 3)))
	if not finished:
		sg["stage"] = st + 1
		gs.active_siege = sg
		gs.siege_updated.emit(gs.active_siege)
		_prompt_siege_modal(gs)
		return {"ok": true, "finished": false, "stage": int(sg.stage), "message": String(logs[logs.size() - 1])}

	var victory := (cur_def <= 0.0) or (cur_def <= cur_atk * 1.15 and cur_atk > 0.0)
	var tname := String(sg.get("target_name", "敌城"))
	gs.active_siege = {}

	if victory:
		return complete_live_siege_victory(gs, sg)

	gs.siege_updated.emit({})
	var lose_msg := "攻打【%s】受挫退回，需养精蓄锐提升自卫队与修士战力再战。" % tname
	gs.log_message.emit(lose_msg, "warn")
	return {"ok": true, "finished": true, "victory": false, "message": lose_msg}


static func complete_live_siege_victory(gs: Node, sg: Dictionary) -> Dictionary:
	var key := String(sg.get("key", ""))
	if key.is_empty():
		return {"ok": false, "message": "无效战役目标"}
	var tname := String(sg.get("target_name", "敌城"))
	var tkind := String(sg.get("target_kind", "neighbor_city"))
	var tid := String(sg.get("target_id", ""))
	gs.active_siege = {}
	var loot: Dictionary = (sg.get("loot_rewards", {}) as Dictionary).duplicate(true)
	gs.add_resources(loot)
	gs.conquered_targets[key] = {
		"key": key,
		"target_kind": tkind,
		"target_id": tid,
		"target_name": tname,
		"tax": (sg.get("tax_reward", {}) as Dictionary).duplicate(true),
	}
	var m_reward := String(sg.get("sect_manual_reward", ""))
	var all_manuals: Dictionary = gs.get_all_manuals()
	var loot_mname := ""
	if not m_reward.is_empty() and all_manuals.has(m_reward):
		gs.grant_manual(m_reward)
		loot_mname = String(all_manuals[m_reward].get("name", m_reward))
	if tkind == "neighbor_city":
		var nidx: int = gs._find_neighbor_idx(int(tid))
		if nidx >= 0:
			var nb: Dictionary = gs.npc_settlements[nidx]
			nb["stance"] = "vassal"
			nb["trade_active"] = true
			nb["conquered"] = true
			nb["relation"] = 100
			gs.npc_settlements[nidx] = nb
			gs.npc_settlements_changed.emit(gs.npc_settlements)
	elif tkind == "rival_sect":
		for si in range(gs.sects_universe.size()):
			if String(gs.sects_universe[si].get("id", "")) == tid:
				var sd: Dictionary = gs.sects_universe[si]
				sd["conquered"] = true
				gs.sects_universe[si] = sd
				break
	gs.siege_updated.emit({})
	gs.story_state_changed.emit()
	var win_tag := "【踏平宗门】" if tkind == "rival_sect" else "【攻城大捷】"
	var m_note := ("并缴获秘籍 %s，" % loot_mname) if not loot_mname.is_empty() else ""
	var msg := "%s 攻陷【%s】！%s获大批战利品并确立长期每月进贡。" % [win_tag, tname, m_note]
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "finished": true, "victory": true, "message": msg}


static func tick_monthly_conquered_tribute(gs: Node) -> void:
	if gs.conquered_targets.is_empty():
		return
	var total_tax: Dictionary = {}
	for k in gs.conquered_targets.keys():
		var entry: Dictionary = gs.conquered_targets[k]
		var tx: Dictionary = entry.get("tax", {})
		for rk in tx.keys():
			total_tax[rk] = int(total_tax.get(rk, 0)) + int(tx[rk])
	if not total_tax.is_empty():
		gs.add_resources(total_tax)
