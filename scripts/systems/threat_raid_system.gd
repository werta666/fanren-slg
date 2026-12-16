extends RefCounted
class_name ThreatRaidSystem
## Dynamic early/mid-game raid generator & resolver (bandits, wolf packs, neighbor probes, beast hordes).


static func trigger_raid(gs: Node, force_tier: int = 0) -> Dictionary:
	if gs.current_era == 0 and force_tier <= 0:
		return {}

	var raid_kind := "beast_pack"
	var title := "【山林妖兽侵扰】"
	var is_horde: bool = (int(gs.current_era) >= 2 and (force_tier >= 2 or float(gs.rng.randf()) < 0.50))

	if force_tier <= 0:
		if int(gs.current_era) == 1:
			var has_trade: bool = bool(gs._has_building("market")) or bool(gs._has_building("town_inn")) or gs.roads.size() >= 6
			if has_trade and float(gs.rng.randf()) < 0.55:
				raid_kind = "bandit_road"
				title = "【黑风山贼劫道】"
			else:
				raid_kind = "beast_pack"
				title = "【妖狼月夜袭村】"
		elif int(gs.current_era) == 2:
			var roll: float = float(gs.rng.randf())
			if roll < 0.35:
				raid_kind = "neighbor_probe"
				title = "【邻邦散修试探劫掠】"
			elif roll < 0.65:
				raid_kind = "ore_stalker"
				title = "【妖将窥伺灵矿】"
				is_horde = true
			else:
				raid_kind = "beast_horde"
				title = "【妖兽兽潮袭城】"
				is_horde = true
	elif is_horde:
		raid_kind = "beast_horde"
		title = "【妖兽兽潮袭村】"

	var count: int = int(gs.rng.randi_range(3, 5)) if is_horde else int(gs.rng.randi_range(2, 3))
	var max_t := clampi(force_tier if force_tier > 0 else int(gs.current_era), 1, 3)
	var beasts: Array[Dictionary] = []
	var total_pow := 0
	for _i in range(count):
		var bt: int = int(gs.rng.randi_range(1, max_t))
		var bcfg: Dictionary = GameData.get_beast_tier(bt)
		var pw := int(bcfg.get("power", 110))
		var bname := String(bcfg.get("name", "妖兽"))
		if raid_kind == "bandit_road":
			bname = "山贼悍匪" if bt == 1 else "绿林头目"
			pw = int(round(float(pw) * 0.88))
		elif raid_kind == "neighbor_probe":
			bname = "流窜劫修"
		total_pow += pw
		beasts.append({
			"tier": bt,
			"name": bname,
			"sprite": String(bcfg.get("sprite", "unit_beast_wolf")),
			"power": pw,
			"hp": pw * 2,
		})

	var total_def := get_total_defense_power(gs)
	var def_ratio := clampf(total_def / (total_def + 150.0), 0.0, 0.6)
	if def_ratio > 0.0:
		for b in beasts:
			var hp_base := float(b.get("hp", 100))
			b["hp"] = maxi(int(round(hp_base * (1.0 - def_ratio))), int(float(b.get("power", 50)) * 0.5))

	var raid := {
		"id": "raid_%d_%d" % [gs.year, gs.rng.randi_range(100, 999)],
		"era": gs.current_era,
		"kind": raid_kind,
		"is_horde": is_horde,
		"title": title,
		"beasts": beasts,
		"total_power": total_pow,
	}
	AudioManager.play_sfx("cataclysm_horn")
	gs.beast_raid_triggered.emit(raid)
	var rmsg := "%s %d 股敌踪自荒野逼近山门（总战力 %d）！" % [title, count, total_pow]
	if def_ratio > 0.0:
		rmsg += "城防工事已削弱来敌 %d%% 生命。" % int(round(def_ratio * 100.0))
	gs.log_message.emit(rmsg, "danger")
	gs._note_skip_major("外敌袭扰", rmsg)
	return raid


static func get_total_defense_power(gs: Node) -> float:
	var total := 0.0
	for b in gs.buildings:
		if not gs.is_building_operational(b):
			continue
		var cfg: Dictionary = GameData.get_building(String(b.get("id", "")))
		var base := float(cfg.get("defense_power", 0.0))
		if base <= 0.0:
			continue
		total += base * (1.0 + 0.35 * float(maxi(1, int(b.get("level", 1))) - 1))
	if gs.get("sect_patronage") is Dictionary and bool(gs.sect_patronage.get("active", false)):
		total += float(gs.sect_patronage.get("protection_power", 35.0))
	var militia_bonus := 0.0
	for r in gs.residents:
		if String(r.get("job", "")) == "militia" and int(r.get("away_months", 0)) <= 0:
			militia_bonus += float(r.get("evaluation", {}).get("power", 40)) * 0.35
	if String(gs.get("village_route")) == "mortal_town":
		militia_bonus *= 1.40
	return total + militia_bonus


static func resolve_raid(gs: Node, raid_info: Dictionary, victory: bool) -> Dictionary:
	var is_horde := bool(raid_info.get("is_horde", false))
	var rkind := String(raid_info.get("kind", "beast_pack"))
	if victory:
		var beasts: Array = raid_info.get("beasts", [])
		var gain := {"beast_blood": 0, "spirit_stone": 15 if is_horde else 6}
		if rkind == "bandit_road":
			gain["silver"] = gs.rng.randi_range(35, 70)
			gain["grain"] = gs.rng.randi_range(15, 30)
		elif rkind == "neighbor_probe":
			gain["silver"] = gs.rng.randi_range(50, 90)
			gain["iron"] = gs.rng.randi_range(10, 25)
		for b in beasts:
			var bt := int(b.get("tier", 1))
			var bcfg: Dictionary = GameData.get_beast_tier(bt)
			var drops: Dictionary = bcfg.get("drops", {})
			for dk in drops.keys():
				gain[dk] = int(gain.get(dk, 0)) + int(drops[dk])
		gs.add_resources(gain)
		if not gs.affiliated_sects.is_empty():
			gs.add_sect_contribution("", 20 if is_horde else 10)
		if gs.disciples.size() >= 2:
			gs.record_shared_survival(int(gs.disciples[0].uid), int(gs.disciples[1].uid), "联手抗击外敌")
		gs.add_era_milestone_reduction(3, "击退%s" % String(raid_info.get("title", "外敌")))
		AudioManager.play_sfx("era_gong")
		var vmsg := "【守山大捷】成功击退%s！缴获战利品并加速宗门演化！" % String(raid_info.get("title", "外敌"))
		gs.log_message.emit(vmsg, "gold")
		return {"ok": true, "rewards": gain, "message": vmsg}
	else:
		gs.add_resources({"morale": -10.0, "grain": -15.0})
		AudioManager.play_sfx("cataclysm_horn")
		var fmsg := "【防线失守】%s冲破外围，损毁部分存粮，士气 -10！" % String(raid_info.get("title", "敌军"))
		gs.log_message.emit(fmsg, "danger")
		return {"ok": false, "message": fmsg}
