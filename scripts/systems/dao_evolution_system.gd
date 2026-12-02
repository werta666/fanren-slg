extends RefCounted
## Evaluates 4-race shares to determine Mortal / Undetermined / Pure T5 / Dual-Dao T3 evolution.

const DaoData := preload("res://scripts/data/dao_data.gd")

static func evaluate(race_weights: Dictionary) -> Dictionary:
	var total := 0.0
	for k in ["human", "yao", "demon", "ghost"]:
		total += maxf(0.0, float(race_weights.get(k, 0.0)))

	if total <= 0.001:
		return {
			"id": "mortal_town",
			"mode": "mortal",
			"badge": "纪元 0～2 · 纯凡俗镇落",
			"title": "尚未入仙道的凡俗小镇",
			"ceiling": "凡俗农耕 / 矿硐 / 坊市",
			"wonder": "村口草棚与青石驿站",
			"army": "持矛乡勇护村队",
			"note": "目前仅有凡人农夫、铁匠与商贩，正静待挖掘灵石矿坑或大能路过开启修仙之路。",
			"percentages": {"human": 0, "yao": 0, "demon": 0, "ghost": 0},
			"primary_race": "",
			"secondary_race": "",
			"primary_pct": 0,
			"secondary_pct": 0,
		}

	var pct: Dictionary = {}
	var ranked: Array[Dictionary] = []
	for k in ["human", "yao", "demon", "ghost"]:
		var val := int(round((maxf(0.0, float(race_weights.get(k, 0.0))) / total) * 100.0))
		pct[k] = val
		ranked.append({"race": k, "pct": val})

	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.pct) > int(b.pct)
	)

	var k1: String = ranked[0].race
	var v1: int = int(ranked[0].pct)
	var k2: String = ranked[1].race
	var v2: int = int(ranked[1].pct)

	var result: Dictionary = {}
	if v1 >= 60:
		var pure: Dictionary = DaoData.PURE_DAO_MAP.get(k1, DaoData.PURE_DAO_MAP["human"])
		result = pure.duplicate(true)
		result["mode"] = "pure_t5"
		result["badge"] = "纯血极道（直指 T5 仙帝奇观）" if v1 >= 75 else "纯血定型（可升 T4/T5 圣地）"
	elif v1 >= 32 and v2 >= 26:
		var pair: Array[String] = [k1, k2]
		pair.sort()
		var pair_key := "%s+%s" % [pair[0], pair[1]]
		var hybrid: Dictionary = DaoData.HYBRID_DAO_MAP.get(pair_key, DaoData.HYBRID_DAO_MAP["demon+human"])
		result = hybrid.duplicate(true)
		result["mode"] = "hybrid_t3"
		result["badge"] = "双道合流（跨道 T3 · 异化奇观）"
	else:
		result = {
			"id": "undetermined",
			"mode": "undetermined",
			"badge": "纪元 3 初立 · 道统萌芽期",
			"title": "散修杂宗 · 道统未定型",
			"ceiling": "通用修仙 T1 ～ T2（炼气 / 筑基杂修）",
			"wonder": "初级山门坊市 + 通用小聚灵阵",
			"army": "外门杂灵根弟子 + 凡俗乡勇协同护山",
			"note": "四族占比分散，保持极高转型弹性，可在天地大劫降临时决定专精纯血或原地点化走双道。",
		}

	result["percentages"] = pct
	result["primary_race"] = k1
	result["secondary_race"] = k2
	result["primary_pct"] = v1
	result["secondary_pct"] = v2
	return result
