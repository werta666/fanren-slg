extends RefCounted
## Static definitions for all 100 buildings across 5 tiers (20 per tier):
## village -> town -> city -> cave_mansion -> sect.
## Includes category, storage_cap, mood_bonus, heal_power, tech_req,
## gather_speed_mult, yield_bonus, depot_for, and transmutation targets.

static func _b(
	p_id: String, p_name: String, p_tier: String, p_tier_label: String, p_cat: String,
	p_elem: String, p_race: String, p_era: int, p_sprite: String,
	p_cost: Dictionary, p_prod: Dictionary, p_desc: String,
	p_extra: Dictionary = {}
) -> Dictionary:
	var cost_score := 0.0
	for ck in p_cost.keys():
		var mult := 1.5 if String(ck) == "spirit_stone" else (4.0 if String(ck) == "spirit_jade" else 1.0)
		cost_score += float(p_cost[ck]) * mult
	var default_work := 15.0
	match p_tier:
		"village":
			default_work = clampf(snappedf(12.0 + cost_score * 0.14, 1.0), 12.0, 22.0)
		"town":
			default_work = clampf(snappedf(28.0 + cost_score * 0.10, 1.0), 28.0, 45.0)
		"city":
			default_work = clampf(snappedf(55.0 + cost_score * 0.08, 1.0), 55.0, 85.0)
		"cave_mansion":
			default_work = clampf(snappedf(100.0 + cost_score * 0.09, 1.0), 100.0, 150.0)
		"sect":
			default_work = clampf(snappedf(180.0 + cost_score * 0.11, 1.0), 180.0, 280.0)
	var build_work: float = float(p_extra.get("build_work", default_work))
	var req_workers: bool = p_cat in ["gather", "workshop"] or (p_cat == "civic" and (not p_prod.is_empty() or float(p_extra.get("heal_power", 0.0)) > 0.0 or float(p_extra.get("mood_bonus", 0.0)) > 0.0))
	if p_extra.has("requires_workers"):
		req_workers = bool(p_extra.get("requires_workers"))
	var worker_slots: int = int(p_extra.get("worker_slots", 2 if req_workers else 0))

	var def_power := float(p_extra.get("defense_power", float(p_prod.get("array_power", 0.0)) + float(p_prod.get("sword_power", 0.0))))
	var tower_range := float(p_extra.get("tower_range", 0.0))
	var tower_dmg := float(p_extra.get("tower_dmg", 0.0))
	# Ranged defensive structures can serve as wall anchors.  Keeping this
	# derived from the category and range lets future arrow towers connect
	# without having to duplicate the rule in the map renderer.
	var wall_connector := bool(p_extra.get("wall_connector", p_cat == "defense" and tower_range > 0.0))

	return {
		"id": p_id, "name": p_name, "tier": p_tier, "tier_label": p_tier_label,
		"category": p_cat, "elem": p_elem, "race": p_race, "unlock_era": p_era,
		"sprite": p_sprite, "cost": p_cost, "produces": p_prod,
		"build_work": build_work,
		"requires_workers": req_workers,
		"worker_slots": worker_slots,
		"defense_power": def_power,
		"tower_range": tower_range,
		"tower_dmg": tower_dmg,
		"is_wall": bool(p_extra.get("is_wall", false)),
		"wall_connector": wall_connector,
		"storage_cap": p_extra.get("storage_cap", {}),
		"mood_bonus": float(p_extra.get("mood_bonus", 0.0)),
		"heal_power": float(p_extra.get("heal_power", 0.0)),
		"tech_req": String(p_extra.get("tech_req", "")),
		"route_req": String(p_extra.get("route_req", "")),
		"trade_bonus": float(p_extra.get("trade_bonus", 0.0)),
		"gather_speed_mult": float(p_extra.get("gather_speed_mult", 1.0)),
		"yield_bonus": float(p_extra.get("yield_bonus", 0.0)),
		"depot_for": p_extra.get("depot_for", []),
		"dao": p_extra.get("dao", []),
		"transmute_to": p_extra.get("transmute_to", []),
		"interactive_actions": p_extra.get("interactive_actions", []),
		"heat_radius": int(p_extra.get("heat_radius", 0)),
		"heat_power": float(p_extra.get("heat_power", 0.0)),
		"heat_fuel": p_extra.get("heat_fuel", {}),
		"frost_protect": bool(p_extra.get("frost_protect", false)),
		"insulation": float(p_extra.get("insulation", 8.0 if p_cat == "housing" else 0.0)),
		"description": p_desc,
	}

static func _build_catalog() -> Dictionary:
	var m: Dictionary = {}
	var add := func(d: Dictionary) -> void:
		m[d.id] = d

	# ==================== TIER 0: VILLAGE (20, era 0) ====================
	add.call(_b("hut", "开荒茅舍", "village", "村子", "housing", "土", "mortal", 0, "bldg_hut", {"wood": 20, "stone": 10}, {"pop_cap": 4, "morale": 0.2}, "凡人栖身之所，每座增加 4 人口上限。"))
	add.call(_b("farm", "开荒梯田", "village", "村子", "gather", "木", "mortal", 0, "bldg_farm", {"wood": 25, "silver": 15}, {"grain": 4.5}, "一阶凡俗梯田，村民耕作交粮享 +20% 增产。", {"gather_speed_mult": 1.0, "yield_bonus": 0.20, "depot_for": ["grain"], "dao": ["丹鼎"]}))
	add.call(_b("lumber", "林边伐木棚", "village", "村子", "gather", "木", "mortal", 0, "bldg_lumber", {"grain": 15, "stone": 10}, {"wood": 4.0}, "一阶木料集散棚，砍树交木享 +25% 增产。", {"gather_speed_mult": 1.0, "yield_bonus": 0.25, "depot_for": ["wood"]}))
	add.call(_b("coal_pit", "露天煤矿坑", "village", "村子", "gather", "火", "mortal", 0, "bldg_coal_pit", {"wood": 25, "stone": 15}, {"coal": 3.0}, "一阶浅层煤矿坑，采煤交货享 +25% 增产。", {"gather_speed_mult": 1.0, "yield_bonus": 0.25, "depot_for": ["coal"], "dao": ["炼体"]}))
	add.call(_b("mine", "深井寒铁矿硐", "village", "村子", "gather", "土", "mortal", 0, "bldg_mine", {"wood": 30, "silver": 20}, {"stone": 3.0, "iron": 2.2}, "一阶石铁矿硐，采石挖铁交货 +30%。", {"gather_speed_mult": 1.0, "yield_bonus": 0.30, "depot_for": ["stone", "iron"], "dao": ["炼体", "剑道"]}))
	add.call(_b("village_granary", "村落草顶粮仓", "village", "村子", "storage", "土", "mortal", 0, "bldg_village_granary", {"wood": 30, "stone": 15}, {}, "防潮草顶粮仓，扩充粮食上限 +120。", {"storage_cap": {"grain": 120}}))
	add.call(_b("village_warehouse", "竹篱木石棚仓", "village", "村子", "storage", "土", "mortal", 0, "bldg_village_warehouse", {"wood": 25, "stone": 20}, {}, "堆放木石煤铁的村落棚仓，扩充基础建材上限。", {"storage_cap": {"wood": 100, "stone": 100, "coal": 80, "iron": 60}}))
	add.call(_b("village_teahouse", "村口竹棚茶肆", "village", "村子", "civic", "木", "mortal", 0, "bldg_village_teahouse", {"wood": 25, "grain": 15}, {"morale": 0.5}, "供村民歇脚饮茶的竹棚，大幅恢复心情与缓解疲劳。", {"mood_bonus": 3.5}))
	add.call(_b("village_clinic", "草药晒架医庐", "village", "村子", "civic", "木", "mortal", 0, "bldg_village_clinic", {"wood": 30, "silver": 20}, {"herb": 0.5}, "初级乡村医庐，提升草药救治病痛疗效。", {"heal_power": 1.0, "dao": ["丹鼎"]}))
	add.call(_b("village_shrine", "土地古碑神龛", "village", "村子", "civic", "土", "mortal", 0, "bldg_village_shrine", {"stone": 25, "wood": 15}, {"morale": 0.6}, "祈求五谷丰登、风调雨顺的村口神龛。", {"mood_bonus": 2.0}))
	add.call(_b("village_smithy", "风箱打铁作坊", "village", "村子", "workshop", "火", "mortal", 0, "bldg_village_smithy", {"wood": 30, "stone": 25, "coal": 5}, {"iron": 1.0}, "打造农具与铁镐的村落铁匠铺。", {"dao": ["炼体"]}))
	add.call(_b("village_watchtower", "竹木警戒哨塔", "village", "村子", "defense", "木", "mortal", 0, "bldg_village_watchtower", {"wood": 35, "stone": 15}, {"array_power": 5.0}, "村口望哨塔，预警并射杀靠近的山林妖兽。", {"defense_power": 10.0, "tower_range": 4.5, "tower_dmg": 14.0}))
	add.call(_b("village_dock", "溪畔渔猎木码头", "village", "村子", "gather", "水", "mortal", 0, "bldg_village_dock", {"wood": 35, "stone": 10}, {"grain": 2.5}, "水岸捕鱼打猎码头，拓宽凡村食物来源。", {"gather_speed_mult": 1.15, "yield_bonus": 0.25, "depot_for": ["grain"]}))
	add.call(_b("village_herb_shed", "采药晾晒棚", "village", "村子", "gather", "木", "mortal", 0, "bldg_village_clinic", {"wood": 25, "silver": 15}, {"herb": 1.2}, "晾晒山林野草药的简陋药棚。", {"gather_speed_mult": 1.1, "yield_bonus": 0.20, "depot_for": ["herb"]}))
	add.call(_b("village_kiln", "青灰土陶炭窑", "village", "村子", "workshop", "火", "mortal", 0, "bldg_village_smithy", {"stone": 25, "wood": 20}, {"coal": 1.2}, "焖烧木炭陶瓦的村落土窑。"))
	add.call(_b("village_well", "甘泉青石井台", "village", "村子", "civic", "水", "mortal", 0, "bldg_village_shrine", {"stone": 30}, {"morale": 0.4}, "清冽井水减少村落疫病，安稳人心。", {"mood_bonus": 1.5, "heal_power": 0.4}))
	add.call(_b("village_militia_yard", "木栅围墙与乡勇哨台", "village", "村子", "defense", "金", "mortal", 0, "bldg_village_palisade", {"wood": 30, "stone": 25}, {"array_power": 8.0}, "村落木栅矮墙与土石防卫台，协同守御妖狼突袭。", {"defense_power": 14.0, "tower_range": 4.0, "tower_dmg": 10.0}))
	add.call(_b("village_sheepfold", "山坡牧畜圈舍", "village", "村子", "gather", "土", "mortal", 0, "bldg_sheepfold", {"wood": 30, "grain": 10}, {"grain": 2.0}, "圈养山羊家畜，提供肉食与毛皮。"))
	add.call(_b("village_charcoal_camp", "林边烧炭营", "village", "村子", "gather", "火", "mortal", 0, "bldg_coal_pit", {"wood": 20, "stone": 10}, {"coal": 1.5}, "伐木顺带烧制木炭的林间营地。", {"gather_speed_mult": 1.1, "yield_bonus": 0.20, "depot_for": ["coal"]}))
	add.call(_b("village_cellar", "地窖储藏室", "village", "村子", "storage", "土", "mortal", 0, "bldg_village_granary", {"wood": 20, "stone": 25}, {}, "深挖避寒地窖，扩充粮食与药草存储。", {"storage_cap": {"grain": 90, "herb": 60}}))

	# ==================== TIER 1: TOWN (20, era 1) ====================
	add.call(_b("brick_house", "青砖黛瓦民居", "town", "城镇", "housing", "土", "mortal", 1, "bldg_brick_house", {"wood": 35, "stone": 40, "silver": 20}, {"pop_cap": 6, "morale": 0.4}, "整洁青砖瓦房，增加 6 人口上限与镇落繁荣度。"))
	add.call(_b("gentry_manor", "大户人家宅院", "town", "城镇", "housing", "土", "mortal", 1, "bldg_gentry_manor", {"wood": 60, "stone": 65, "silver": 80}, {"pop_cap": 8, "silver": 3.0, "morale": 0.6}, "殷实乡绅大宅！子弟入塾读书，明显提升后代灵根觉醒概率。", {"dao": ["丹鼎"]}))
	add.call(_b("ancestral_hall", "宗族祠堂", "town", "城镇", "civic", "木", "mortal", 1, "bldg_ancestral_hall", {"wood": 70, "stone": 60, "silver": 60}, {"morale": 1.0, "insight_bonus": 8.0}, "家族血脉与谱系祭祀核心！每年自动主持宗族测灵根。", {"dao": ["阵道", "丹鼎"], "interactive_actions": ["test_spirit_root", "ancestral_worship", "genealogy"]}))
	add.call(_b("town_inn", "云来客栈商行", "town", "城镇", "civic", "金", "mortal", 1, "bldg_town_inn", {"wood": 55, "stone": 45, "silver": 50}, {"silver": 4.5, "morale": 0.5}, "行脚商与游方散修落脚处，带来银两与洞府/高人传闻！", {"mood_bonus": 2.0, "interactive_actions": ["recruit_visitor", "gather_rumors"]}))
	add.call(_b("market", "仙凡坊市", "town", "城镇", "civic", "金", "mortal", 1, "bldg_market", {"wood": 45, "stone": 35}, {"silver": 8.0}, "汇聚商旅与散修，开启四季行情买卖。", {"dao": ["丹鼎"], "interactive_actions": ["open_market", "seasonal_trade"]}))
	add.call(_b("lumber_mill", "水力锯木坊", "town", "城镇", "gather", "水", "mortal", 1, "bldg_lumber_mill", {"wood": 55, "stone": 45, "coal": 10}, {"wood": 7.0}, "二阶水车锯木工坊！伐木效率 1.6x、产量 +60%。", {"gather_speed_mult": 1.6, "yield_bonus": 0.60, "depot_for": ["wood"], "tech_req": "tech_hydraulics", "dao": ["阵道"]}))
	add.call(_b("waterwheel_farm", "水车灵谷庄", "town", "城镇", "gather", "木", "mortal", 1, "bldg_waterwheel_farm", {"wood": 60, "stone": 50, "silver": 40}, {"grain": 8.0}, "二阶灌溉灵谷庄！耕作效率 1.7x、产粮 +65%。", {"gather_speed_mult": 1.7, "yield_bonus": 0.65, "depot_for": ["grain"], "tech_req": "tech_hydraulics", "dao": ["丹鼎"]}))
	add.call(_b("body_dojo", "淬体武馆", "town", "城镇", "cultivation", "火", "mortal", 1, "bldg_body_dojo", {"wood": 50, "stone": 65, "iron": 25, "coal": 10}, {"body_power": 15.0, "array_power": 8.0}, "凡人炼体锻骨起点！一阶妖丹淬体必须拥有淬体武馆。", {"dao": ["炼体"], "transmute_to": ["demon_pool"], "interactive_actions": ["body_temper", "refine_blood"]}))
	add.call(_b("ancient_tree", "村口枯槐古树", "town", "城镇", "cultivation", "木", "mortal", 1, "site_hermit_temple", {"wood": 30, "grain": 30, "silver": 40}, {"morale": 0.8, "herb": 1.0}, "百年古槐树，后期可原地点化为「祭灵问道古树」。", {"dao": ["驭兽"], "transmute_to": ["yao_tree"]}))
	add.call(_b("town_granary", "青砖大粮仓", "town", "城镇", "storage", "土", "mortal", 1, "bldg_town_granary", {"wood": 50, "stone": 60, "silver": 40}, {}, "青砖瓦顶防鼠大粮仓，扩充粮食上限 +260。", {"storage_cap": {"grain": 260}}))
	add.call(_b("town_warehouse", "镇市百货货栈", "town", "城镇", "storage", "土", "mortal", 1, "bldg_town_warehouse", {"wood": 55, "stone": 55, "silver": 45}, {}, "城镇物资转运货栈，大幅扩充木石煤铁库容。", {"storage_cap": {"wood": 220, "stone": 220, "coal": 180, "iron": 160}}))
	add.call(_b("town_vault", "汇通银庄金库", "town", "城镇", "storage", "金", "mortal", 1, "bldg_town_vault", {"stone": 70, "iron": 25, "silver": 60}, {}, "铁门石砌银庄库房，扩充银两与灵石库容。", {"storage_cap": {"silver": 500, "spirit_stone": 150}}))
	add.call(_b("town_theater", "雕花梨园戏台", "town", "城镇", "civic", "木", "mortal", 1, "bldg_town_theater", {"wood": 65, "stone": 45, "silver": 70}, {"morale": 1.2}, "城镇演戏听曲之地，显著提升居民心情与促成姻缘！", {"mood_bonus": 6.0}))
	add.call(_b("town_academy", "青衿启蒙书院", "town", "城镇", "civic", "木", "mortal", 1, "bldg_town_academy", {"wood": 55, "stone": 50, "silver": 65}, {"insight_bonus": 6.0}, "教书育人之所，提升镇民悟性与识字率。", {"mood_bonus": 2.0}))
	add.call(_b("town_clinic", "回春堂医馆", "town", "城镇", "civic", "木", "mortal", 1, "bldg_town_clinic", {"wood": 50, "stone": 45, "silver": 55}, {}, "坐堂郎中配药房，大幅提高城镇病痛治愈率。", {"heal_power": 2.0, "dao": ["丹鼎"]}))
	add.call(_b("town_wood_yard", "原木集散木行", "town", "城镇", "storage", "木", "mortal", 1, "bldg_town_warehouse", {"wood": 40, "stone": 30, "silver": 35}, {}, "专司原木锯材储存的镇市木行。", {"storage_cap": {"wood": 280}}))
	add.call(_b("town_coal_depot", "石炭煤栈", "town", "城镇", "storage", "火", "mortal", 1, "bldg_town_warehouse", {"stone": 45, "wood": 35}, {}, "防雨石炭煤栈，储备过冬煤炭。", {"storage_cap": {"coal": 240}}))
	add.call(_b("town_herb_house", "百草生药铺", "town", "城镇", "storage", "木", "mortal", 1, "bldg_town_clinic", {"wood": 45, "silver": 40}, {}, "保存药材干草的药柜铺面。", {"storage_cap": {"herb": 180}}))
	add.call(_b("town_constable", "青砖女墙箭楼", "town", "城镇", "defense", "金", "mortal", 1, "bldg_town_wall_tower", {"stone": 60, "iron": 20, "silver": 40}, {"array_power": 14.0}, "城镇青砖女墙与镇防木箭楼，远程射杀来犯妖兽。", {"defense_power": 22.0, "tower_range": 5.5, "tower_dmg": 22.0}))
	add.call(_b("town_winehouse", "醉仙酒肆", "town", "城镇", "civic", "水", "mortal", 1, "bldg_town_inn", {"wood": 50, "grain": 40, "silver": 45}, {"silver": 2.5}, "灵谷酿酒消愁，恢复心情并促进交往。", {"mood_bonus": 4.5}))

	# ==================== TIER 2: CITY (20, era 2) ====================
	add.call(_b("city_wall_gate", "青石城门箭楼", "city", "城池", "defense", "土", "human", 2, "bldg_city_wall_gate", {"stone": 120, "iron": 40, "wood": 60}, {"array_power": 22.0, "morale": 1.2}, "巍峨青石城关箭楼，稳固城防战阵并射杀妖潮。", {"defense_power": 35.0, "tower_range": 6.0, "tower_dmg": 28.0, "dao": ["阵道"]}))
	add.call(_b("city_yamen", "域主城主府", "city", "城池", "civic", "金", "human", 2, "bldg_city_yamen", {"wood": 110, "stone": 120, "silver": 140}, {"pop_cap": 12, "silver": 8.0, "morale": 1.5}, "统摄百里城镇的城池中枢，大幅扩充人口容量与税收。", {"dao": ["阵道", "丹鼎"]}))
	add.call(_b("city_granary", "城池大粮仓", "city", "城池", "gather", "木", "human", 2, "bldg_city_granary", {"wood": 90, "stone": 85, "silver": 70}, {"grain": 10.0}, "三阶大型储粮枢纽！耕作效率 1.8x、交粮 +80%、粮仓容 +420。", {"gather_speed_mult": 1.8, "yield_bonus": 0.80, "depot_for": ["grain"], "storage_cap": {"grain": 420}, "dao": ["丹鼎"]}))
	add.call(_b("deep_coal_mine", "深井焦炭矿场", "city", "城池", "gather", "火", "human", 2, "bldg_deep_coal_mine", {"wood": 80, "stone": 90, "iron": 35}, {"coal": 8.0}, "三阶轨道矿井与炼焦炉！采煤效率 1.8x、产量 +70%。", {"gather_speed_mult": 1.8, "yield_bonus": 0.70, "depot_for": ["coal"], "tech_req": "tech_coking", "dao": ["炼体"]}))
	add.call(_b("iron_foundry_mine", "官营精铁矿务局", "city", "城池", "gather", "金", "human", 2, "bldg_iron_foundry_mine", {"stone": 100, "iron": 40, "coal": 25}, {"stone": 6.0, "iron": 5.0}, "三阶精铁矿冶中心！采石挖铁效率 1.8x、产量 +75%。", {"gather_speed_mult": 1.8, "yield_bonus": 0.75, "depot_for": ["stone", "iron"], "tech_req": "tech_coking", "dao": ["剑道", "炼体"]}))
	add.call(_b("herb_garden", "百草灵药园", "city", "城池", "gather", "木", "human", 2, "bldg_herb_garden", {"wood": 55, "grain": 35, "spirit_stone": 30}, {"herb": 4.0}, "栽种灵草玄参，采药效率 1.5x、产量 +45%。", {"gather_speed_mult": 1.5, "yield_bonus": 0.45, "depot_for": ["herb"], "dao": ["丹鼎"], "transmute_to": ["yao_tree"]}))
	add.call(_b("training", "青云外门演武坪", "city", "城池", "cultivation", "金", "human", 2, "bldg_training", {"wood": 50, "stone": 50, "spirit_stone": 25}, {"array_power": 14.0}, "外门炼气弟子操练青云小剑阵之所。", {"dao": ["剑道", "阵道"]}))
	add.call(_b("city_warehouse", "城池官营大仓", "city", "城池", "storage", "土", "human", 2, "bldg_city_warehouse", {"wood": 95, "stone": 105, "iron": 30}, {}, "城池级大型物资仓，木石煤铁库容大幅跃升。", {"storage_cap": {"wood": 450, "stone": 450, "coal": 400, "iron": 360}}))
	add.call(_b("city_treasury", "府库银库", "city", "城池", "storage", "金", "human", 2, "bldg_city_treasury", {"stone": 110, "iron": 45, "silver": 100}, {}, "铜墙铁壁城池金库，大幅扩充银两库容。", {"storage_cap": {"silver": 1200}}))
	add.call(_b("city_spirit_vault", "城池聚灵玉库", "city", "城池", "storage", "水", "human", 2, "bldg_city_spirit_vault", {"stone": 100, "iron": 35, "spirit_stone": 60}, {}, "镶嵌聚灵纹的城池玉库，保藏灵石与灵玉。", {"storage_cap": {"spirit_stone": 450, "spirit_jade": 80}}))
	add.call(_b("city_bathhouse", "云雾温泉汤池阁", "city", "城池", "civic", "水", "human", 2, "bldg_city_bathhouse", {"stone": 90, "wood": 70, "coal": 25}, {"morale": 1.5}, "蒸汽袅袅汤池阁，极速消除居民疲劳、提升心情！", {"mood_bonus": 8.5}))
	add.call(_b("city_tavern", "飞檐听曲酒楼", "city", "城池", "civic", "木", "human", 2, "bldg_city_tavern", {"wood": 85, "stone": 65, "silver": 90}, {"silver": 4.0}, "繁华听曲酒楼，聚集俊彦才女。", {"mood_bonus": 7.0}))
	add.call(_b("city_hospital", "朱漆太医济世堂", "city", "城池", "civic", "木", "human", 2, "bldg_city_hospital", {"wood": 80, "stone": 75, "herb": 25}, {}, "城池大型医署，高效诊治疑难杂症与外伤。", {"heal_power": 3.5, "dao": ["丹鼎"]}))
	add.call(_b("city_imperial_college", "青州太学府", "city", "城池", "cultivation", "木", "human", 2, "bldg_city_imperial_college", {"wood": 110, "stone": 110, "silver": 120}, {"insight_bonus": 12.0}, "州城最高学府，培育俊杰提升悟性。", {"mood_bonus": 3.0}))
	add.call(_b("city_artifact_workshop", "百工炼器炉坊", "city", "城池", "workshop", "火", "human", 2, "bldg_city_artifact_workshop", {"stone": 95, "iron": 50, "coal": 30}, {"sword_power": 12.0}, "解锁制式法器锻造！锻造实体法器须有炉坊或铸剑台。", {"tech_req": "tech_metallurgy", "dao": ["剑道", "炼体"]}))
	add.call(_b("city_cultivator_inn", "悬旗散修客舍", "city", "城池", "housing", "金", "human", 2, "bldg_city_cultivator_inn", {"wood": 80, "stone": 70, "spirit_stone": 40}, {"pop_cap": 10}, "专供外来散修与游方修士投宿的客舍，大幅提高散修来访几率。"))
	add.call(_b("city_mansion_block", "内城官邸府第", "city", "城池", "housing", "土", "human", 2, "bldg_gentry_manor", {"wood": 90, "stone": 95, "silver": 120}, {"pop_cap": 10, "silver": 3.5}, "内城士族官邸，容纳更多名门子弟。"))
	add.call(_b("city_tower_wall", "箭垛瓮城炮台", "city", "城池", "defense", "土", "human", 2, "bldg_city_wall_gate", {"stone": 130, "iron": 55}, {"array_power": 24.0}, "护城瓮城要塞，远程炮矢震慑妖兽潮。", {"defense_power": 42.0, "tower_range": 6.5, "tower_dmg": 32.0}))
	add.call(_b("city_silkworm_yard", "桑麻药坊", "city", "城池", "workshop", "木", "human", 2, "bldg_herb_garden", {"wood": 65, "silver": 60}, {"herb": 2.5, "silver": 2.0}, "精细炮制灵草并织造法袍布料。"))
	add.call(_b("city_guild_hall", "九州商会总舵", "city", "城池", "civic", "金", "human", 2, "bldg_market", {"wood": 95, "stone": 85, "silver": 130}, {"silver": 9.0}, "贯通八方商路，扩充坊市银两收益。"))

	# ==================== TIER 3: CAVE MANSION (20, era 3) ====================
	add.call(_b("immortal_abode", "青云仙家洞府", "cave_mansion", "仙家洞府", "housing", "水", "human", 3, "bldg_immortal_abode", {"stone": 120, "spirit_stone": 140, "spirit_jade": 10}, {"pop_cap": 10, "aura": 32.0}, "灵泉石洞修仙洞府，汇聚山川清气，显著提升修士月度吐纳。", {"dao": ["阵道"]}))
	add.call(_b("spirit_vein_mine", "灵脉采晶殿", "cave_mansion", "仙家洞府", "gather", "金", "human", 3, "bldg_spirit_vein_mine", {"stone": 130, "iron": 60, "spirit_stone": 150}, {"spirit_stone": 4.5, "spirit_jade": 0.6}, "四阶仙阵采矿圣殿！宗门核心灵石灵玉来源，采集效率暴增至 2.5x、产量 +110%。", {"gather_speed_mult": 2.5, "yield_bonus": 1.10, "depot_for": ["spirit_stone", "spirit_jade", "stone", "iron"], "dao": ["阵道", "剑道"]}))
	add.call(_b("spirit_timber_yard", "灵木灵伐阁", "cave_mansion", "仙家洞府", "gather", "木", "human", 3, "bldg_spirit_timber_yard", {"wood": 90, "iron": 40, "spirit_stone": 120}, {"wood": 12.0}, "四阶飞剑御木仙阁！砍树效率 2.4x、产量 +100%。", {"gather_speed_mult": 2.4, "yield_bonus": 1.00, "depot_for": ["wood"], "dao": ["剑道"]}))
	add.call(_b("alchemy_pavilion", "九转紫烟丹阁", "cave_mansion", "仙家洞府", "workshop", "火", "human", 3, "bldg_alchemy_pavilion", {"stone": 70, "iron": 25, "coal": 20, "herb": 25, "spirit_stone": 70}, {"pill": 1.6, "herb": -0.8, "coal": -0.3}, "炼制回元丹与破境神丹；可原地点化为「战血锻骨炉」。", {"dao": ["丹鼎"], "transmute_to": ["demon_pool"]}))
	add.call(_b("smithy", "青云铸剑台", "cave_mansion", "仙家洞府", "workshop", "金", "human", 3, "bldg_smithy", {"stone": 75, "iron": 50, "coal": 25, "spirit_stone": 75}, {"sword_power": 18.0, "iron": -0.8, "coal": -0.3}, "锻造高阶本命法器！可原地点化为「古神战剑炉」或「黄泉淬剑台」。", {"dao": ["剑道"], "transmute_to": ["demon_forge", "yellow_spring_forge"]}))
	add.call(_b("talisman_hall", "朱砂画符轩", "cave_mansion", "仙家洞府", "workshop", "火", "human", 3, "bldg_talisman_hall", {"wood": 60, "herb": 25, "spirit_stone": 65}, {"talisman_guard": 1.0, "talisman_thunder": 0.7}, "绘制金刚符与天雷符，保障外门战阵出征耗材。", {"dao": ["阵道"]}))
	add.call(_b("beast_pen", "十凶驯兽苑", "cave_mansion", "仙家洞府", "cultivation", "水", "yao", 3, "bldg_beast_pen", {"wood": 70, "grain": 50, "spirit_stone": 90}, {"beast_power": 20.0}, "驯养太古凶兽幼崽，增加妖族道统底蕴。", {"dao": ["驭兽", "炼体"]}))
	add.call(_b("demon_pool", "战血锻骨炉", "cave_mansion", "仙家洞府", "cultivation", "火", "demon", 3, "bldg_demon_pool", {"stone": 85, "iron": 45, "coal": 25, "spirit_stone": 95}, {"body_power": 24.0, "pill": 0.6}, "古神炼体奇观炉！二/三阶妖丹淬体必须拥有战血锻骨炉。", {"dao": ["炼体"]}))
	add.call(_b("demon_forge", "古神战剑炉", "cave_mansion", "仙家洞府", "workshop", "火", "demon", 3, "bldg_demon_forge", {"stone": 95, "iron": 60, "coal": 30, "spirit_stone": 120}, {"sword_power": 28.0, "body_power": 18.0}, "人魔双道合流核心建筑！实现仙魔剑道同修。", {"dao": ["剑道", "炼体"]}))
	add.call(_b("yellow_spring_forge", "黄泉淬剑台", "cave_mansion", "仙家洞府", "workshop", "阴煞", "ghost", 3, "bldg_soul_altar", {"stone": 90, "iron": 50, "spirit_stone": 120}, {"sword_power": 26.0, "soul_power": 20.0}, "人魂双道合流核心建筑！剑气附带黄泉拘魂咒杀。", {"dao": ["剑道", "魂道"]}))
	add.call(_b("cave_storage_hall", "洞府储藏大殿", "cave_mansion", "仙家洞府", "storage", "土", "human", 3, "bldg_cave_storage_hall", {"stone": 140, "iron": 60, "spirit_stone": 120}, {}, "须弥阵法加护的洞府大仓，极大扩充木石铁煤容量。", {"storage_cap": {"wood": 900, "stone": 900, "iron": 800, "coal": 800}, "tech_req": "tech_spatial_storage"}))
	add.call(_b("cave_herb_cellar", "千年灵药玉窖", "cave_mansion", "仙家洞府", "storage", "木", "human", 3, "bldg_cave_herb_cellar", {"stone": 100, "wood": 80, "spirit_stone": 100}, {}, "寒玉锁灵地窖，大幅扩充灵草与灵谷储量。", {"storage_cap": {"herb": 650, "grain": 650}}))
	add.call(_b("cave_dao_pavilion", "问道仙亭石案", "cave_mansion", "仙家洞府", "civic", "木", "human", 3, "bldg_cave_dao_pavilion", {"wood": 100, "stone": 90, "spirit_stone": 110}, {"aura": 16.0}, "仙山云海问道石亭，修士对弈论道，极大回复心情与道心！", {"mood_bonus": 11.0}))
	add.call(_b("cave_meditation_room", "灵石静室闭关洞", "cave_mansion", "仙家洞府", "cultivation", "水", "human", 3, "bldg_cave_meditation_room", {"stone": 110, "spirit_stone": 130}, {"aura": 26.0}, "密闭灵石静室，助修士闭关冲关。", {"dao": ["阵道"]}))
	add.call(_b("cave_weapon_hall", "神兵藏剑阁", "cave_mansion", "仙家洞府", "storage", "金", "human", 3, "bldg_cave_weapon_hall", {"wood": 100, "iron": 60, "spirit_stone": 120}, {"sword_power": 14.0}, "陈列神兵法器的剑阁，扩充铁与灵石储量。", {"storage_cap": {"iron": 600, "spirit_stone": 800}}))
	add.call(_b("cave_spirit_pool", "寒玉洗髓灵池", "cave_mansion", "仙家洞府", "cultivation", "水", "human", 3, "bldg_immortal_abode", {"stone": 115, "spirit_stone": 140}, {"aura": 20.0}, "灵泉洗髓净脉，高效治愈道伤与疾患。", {"heal_power": 4.0}))
	add.call(_b("cave_flame_chamber", "地火炼丹偏殿", "cave_mansion", "仙家洞府", "workshop", "火", "human", 3, "bldg_alchemy_pavilion", {"stone": 95, "coal": 30, "spirit_stone": 110}, {"pill": 1.2}, "引地火温养丹鼎，辅助吞噬兽火/地火。"))
	add.call(_b("cave_guard_formation", "聚灵御妖玉塔", "cave_mansion", "仙家洞府", "defense", "土", "human", 3, "bldg_cave_spirit_tower", {"stone": 125, "iron": 40, "spirit_stone": 130}, {"array_power": 36.0}, "镶嵌灵石阵眼的御妖玉塔，释放青金灵矢击退高阶妖潮。", {"defense_power": 55.0, "tower_range": 7.5, "tower_dmg": 42.0}))
	add.call(_b("cave_guest_cliff", "迎仙崖居", "cave_mansion", "仙家洞府", "housing", "木", "human", 3, "bldg_immortal_abode", {"wood": 95, "stone": 95, "spirit_stone": 90}, {"pop_cap": 12}, "悬浮崖壁仙居，接纳更多客卿与外门俊彦。"))
	add.call(_b("cave_jade_vault", "翠玉灵髓库", "cave_mansion", "仙家洞府", "storage", "金", "human", 3, "bldg_cave_storage_hall", {"stone": 125, "spirit_stone": 120}, {}, "专司灵石与灵玉密封保存的玉库。", {"storage_cap": {"spirit_stone": 1000, "spirit_jade": 220}}))

	# ==================== TIER 4: SECT (20, era 4) ====================
	add.call(_b("sect_main_hall", "万古宗门主殿", "sect", "宗门", "cultivation", "金", "human", 4, "bldg_sect_main_hall", {"stone": 200, "iron": 100, "spirit_stone": 300, "spirit_jade": 25}, {"pop_cap": 16, "aura": 48.0, "insight_bonus": 20.0}, "九重飞檐金顶宗门正殿！统御全宗气运，极大拔高门人悟性。", {"dao": ["剑道", "阵道"]}))
	add.call(_b("spirit_array", "周天聚灵阵台", "sect", "宗门", "cultivation", "水", "human", 4, "bldg_spirit_array", {"stone": 110, "spirit_stone": 140, "spirit_jade": 15}, {"aura": 32.0, "spirit_stone": 2.5}, "以灵玉为阵眼汇聚百里灵脉，大幅提高内门天骄破境率。", {"dao": ["阵道"]}))
	add.call(_b("scripture_tower", "万古藏经阁", "sect", "宗门", "cultivation", "木", "human", 4, "bldg_scripture_tower", {"wood": 110, "stone": 90, "spirit_stone": 160}, {"aura": 22.0, "insight_bonus": 18.0}, "收藏诸天帝经残卷，提升天骄功法悟性与授法契合度。", {"dao": ["剑道", "丹鼎"]}))
	add.call(_b("immortal_herb_terrace", "九品灵药仙圃", "sect", "宗门", "gather", "木", "human", 4, "bldg_immortal_herb_terrace", {"wood": 100, "spirit_stone": 180, "spirit_jade": 15}, {"herb": 10.0, "aura": 18.0}, "五阶灵玉培育仙药台！采药效率 2.5x、灵草产出 +120%。", {"gather_speed_mult": 2.5, "yield_bonus": 1.20, "depot_for": ["herb"], "dao": ["丹鼎"]}))
	add.call(_b("yao_tree", "祭灵问道古树", "sect", "宗门", "cultivation", "木", "yao", 4, "bldg_yao_tree", {"wood": 100, "herb": 45, "spirit_stone": 160}, {"aura": 28.0, "herb": 3.0, "beast_power": 18.0}, "太古祭灵柳神树冠遮天，人妖双道合流核心。", {"dao": ["驭兽", "丹鼎"]}))
	add.call(_b("soul_altar", "十亿尊魂祭坛", "sect", "宗门", "cultivation", "阴煞", "ghost", 4, "bldg_soul_altar", {"stone": 120, "spirit_stone": 180, "spirit_jade": 20}, {"soul_power": 34.0, "aura": 18.0}, "幽冥魂族根基，收纳战死游魂化为尊魂阴兵海。", {"dao": ["魂道"]}))
	add.call(_b("immortal_palace", "九霄剑仙宫", "sect", "宗门", "cultivation", "金", "human", 4, "bldg_immortal_palace", {"stone": 200, "iron": 140, "spirit_stone": 400, "spirit_jade": 40}, {"aura": 65.0, "sword_power": 50.0}, "纯血极道 T5 仙宗奇观！解锁全图飞剑支援。", {"dao": ["剑道"]}))
	add.call(_b("sect_qiankun_vault", "乾坤须弥大库", "sect", "宗门", "storage", "土", "human", 4, "bldg_sect_qiankun_vault", {"stone": 180, "iron": 90, "spirit_stone": 260, "spirit_jade": 20}, {}, "仙门空间储藏总库，木石煤铁粮上限海纳百川！", {"storage_cap": {"wood": 2500, "stone": 2500, "coal": 2000, "iron": 2000, "grain": 2500}, "tech_req": "tech_spatial_storage"}))
	add.call(_b("sect_treasure_pavilion", "万宝仙藏阁", "sect", "宗门", "storage", "金", "human", 4, "bldg_sect_treasure_pavilion", {"wood": 160, "stone": 160, "spirit_stone": 280, "spirit_jade": 25}, {}, "收藏天地奇珍与灵玉灵石的仙门总藏阁。", {"storage_cap": {"silver": 5000, "spirit_stone": 3500, "spirit_jade": 800}}))
	add.call(_b("sect_spirit_spring", "瑶池灵泉莲台", "sect", "宗门", "civic", "水", "human", 4, "bldg_sect_spirit_spring", {"stone": 150, "spirit_stone": 240, "spirit_jade": 18}, {"aura": 30.0}, "仙气缭绕瑶池莲台，极致抚慰心境、治愈百病！", {"mood_bonus": 15.0, "heal_power": 6.0}))
	add.call(_b("sect_stargaze_tower", "观星天机高台", "sect", "宗门", "cultivation", "金", "human", 4, "bldg_sect_stargaze_tower", {"stone": 170, "iron": 80, "spirit_stone": 260, "spirit_jade": 20}, {"aura": 34.0, "insight_bonus": 16.0}, "推演天机劫数与星辰灵气的观星高台。", {"tech_req": "tech_airship_dao", "dao": ["阵道"]}))
	add.call(_b("sect_inheritance_hall", "传功问道金殿", "sect", "宗门", "cultivation", "木", "human", 4, "bldg_sect_inheritance_hall", {"wood": 160, "stone": 150, "spirit_stone": 250}, {"aura": 28.0, "insight_bonus": 22.0}, "长老开坛讲道圣殿，极大加速弟子功法熟练度成长。", {"dao": ["剑道", "丹鼎"]}))
	add.call(_b("sect_elder_peak", "太上长老洞峰", "sect", "宗门", "housing", "土", "human", 4, "bldg_sect_elder_peak", {"stone": 160, "spirit_stone": 220, "spirit_jade": 15}, {"pop_cap": 18, "aura": 35.0}, "太上长老与真传天骄专属灵峰洞府。"))
	add.call(_b("sect_airship_dock", "飞舟停泊仙坪", "sect", "宗门", "civic", "金", "human", 4, "bldg_sect_airship_dock", {"wood": 180, "iron": 120, "spirit_stone": 300, "spirit_jade": 25}, {"silver": 15.0, "spirit_stone": 3.0}, "九州跨界飞舟仙港，连通诸天商会与远域秘境。", {"tech_req": "tech_airship_dao"}))
	add.call(_b("sect_pill_sanctuary", "九转天丹圣殿", "sect", "宗门", "workshop", "火", "human", 4, "bldg_alchemy_pavilion", {"stone": 160, "coal": 40, "spirit_stone": 260, "spirit_jade": 18}, {"pill": 2.4, "herb": -1.0}, "九转圣丹殿堂，丹道大师坐镇出极品丹纹。"))
	add.call(_b("sect_sword_terrace", "九霄天雷镇山塔", "sect", "宗门", "defense", "金", "human", 4, "bldg_sect_thunder_tower", {"stone": 180, "iron": 120, "spirit_stone": 280}, {"sword_power": 42.0, "array_power": 36.0}, "金顶盘龙引雷镇山高塔！千里雷光轰杀进犯妖王与强敌。", {"defense_power": 90.0, "tower_range": 9.0, "tower_dmg": 65.0}))
	add.call(_b("sect_herb_vault", "仙草封灵宝库", "sect", "宗门", "storage", "木", "human", 4, "bldg_cave_herb_cellar", {"wood": 130, "stone": 120, "spirit_stone": 180}, {}, "专司万年仙草不腐封存的灵库。", {"storage_cap": {"herb": 2000}}))
	add.call(_b("sect_outer_quarters", "内门真传峰舍", "sect", "宗门", "housing", "木", "human", 4, "bldg_sect_elder_peak", {"wood": 140, "stone": 140, "spirit_stone": 180}, {"pop_cap": 20}, "百座内门精英阁楼，扩充宗门修仙人才池。"))
	add.call(_b("sect_tribulation_altar", "渡劫护道仙台", "sect", "宗门", "defense", "水", "human", 4, "bldg_sect_stargaze_tower", {"stone": 190, "spirit_stone": 320, "spirit_jade": 30}, {"aura": 40.0, "array_power": 40.0}, "护佑大乘/渡劫大能抗过九重天劫的护道仙台。", {"defense_power": 80.0, "tower_range": 8.5, "tower_dmg": 55.0, "tech_req": "tech_tribulation_seal"}))
	add.call(_b("sect_beast_peak", "太古神兽峰", "sect", "宗门", "cultivation", "水", "yao", 4, "bldg_yao_tree", {"wood": 150, "spirit_stone": 240, "spirit_jade": 15}, {"beast_power": 38.0, "aura": 22.0}, "豢养太古神兽真血的护山妖峰。"))
	# v10: 5 Bloodline & Totem buildings
	add.call(_b("dragon_blood_pool", "真龙血脉洗礼池", "town", "城镇", "cultivation", "火", "yao", 1, "bldg_demon_pool", {"wood": 55, "stone": 75, "silver": 50}, {"body_power": 18.0, "aura": 10.0}, "注入太古龙血与妖丹淬炼真血，可将族人换血/提纯至高成数真龙或百族血脉。", {"tech_req": "tech_bloodline_pool", "dao": ["炼体", "驭兽"]}))
	add.call(_b("totem_war_pillar", "蛮荒战魂图腾柱", "town", "城镇", "defense", "土", "yao", 1, "bldg_village_watchtower", {"wood": 45, "stone": 65, "iron": 20}, {"array_power": 18.0, "body_power": 16.0}, "刻画太古血脉纹路的镇山图腾柱！自动轰杀来犯妖兽并激化族人血脉天赋。", {"defense_power": 42.0, "tower_range": 7.5, "tower_dmg": 34.0, "tech_req": "tech_war_totem", "dao": ["炼体", "阵道"]}))
	add.call(_b("totem_ancestral_altar", "万族图腾祖坛", "city", "城池", "cultivation", "木", "yao", 2, "bldg_yao_tree", {"wood": 95, "stone": 110, "spirit_stone": 90}, {"aura": 24.0, "beast_power": 22.0}, "供奉诸天万族祖灵图腾！每月共鸣提升后代血脉浓度并有几率自动提纯族人血脉。", {"tech_req": "tech_blood_totem", "dao": ["驭兽", "阵道"]}))
	add.call(_b("dao_origin_stele", "祖脉悟道石碑", "cave_mansion", "仙家洞府", "cultivation", "金", "human", 3, "bldg_scripture_tower", {"stone": 120, "iron": 45, "spirit_stone": 150}, {"aura": 26.0, "insight_bonus": 20.0}, "铭刻大帝道痕的太古悟道石碑，破除种族顶级功法熟练瓶颈。", {"tech_req": "tech_origin_stele", "dao": ["剑道", "丹鼎"]}))
	add.call(_b("dragon_sanctuary", "祖龙归宗圣殿", "sect", "宗门", "cultivation", "金", "yao", 3, "bldg_immortal_palace", {"stone": 150, "iron": 80, "spirit_stone": 240, "spirit_jade": 18}, {"aura": 45.0, "body_power": 42.0, "sword_power": 30.0}, "真龙一族归宗圣殿！助力真龙血脉直破9成归宗、10成本源纯血极限！", {"tech_req": "tech_dragon_sanctuary", "dao": ["炼体", "驭兽"]}))

	# v11: 8 mid/late-game economic, cultivation, and defense buildings
	add.call(_b("spirit_stone_pit", "灵石矿坑", "city", "城池", "gather", "土", "human", 2, "bldg_spirit_vein_mine", {"wood": 70, "stone": 95, "iron": 40}, {"spirit_stone": 2.5, "stone": 2.0}, "中期核心灵石采掘矿坑！稳定产出下品灵石并作灵石集散库。", {"gather_speed_mult": 1.6, "yield_bonus": 0.55, "depot_for": ["spirit_stone"], "dao": ["阵道", "炼体"]}))
	add.call(_b("duel_arena", "演武擂台", "city", "城池", "cultivation", "金", "human", 2, "bldg_training", {"wood": 75, "stone": 90, "iron": 35, "silver": 80}, {"sword_power": 16.0, "morale": 1.0}, "城池论剑比武擂台，弟子切磋实战磨砺剑心并鼓舞士气。", {"mood_bonus": 3.0, "dao": ["剑道", "炼体"], "interactive_actions": ["spar_duel", "sect_tournament"]}))
	add.call(_b("scripture_pavilion", "藏经阁", "cave_mansion", "仙家洞府", "cultivation", "木", "human", 3, "bldg_scripture_tower", {"wood": 120, "stone": 100, "spirit_stone": 120}, {"aura": 18.0, "insight_bonus": 14.0}, "洞府典籍秘阁，研习高阶功法与提升全宗悟性底蕴。", {"dao": ["剑道", "丹鼎"], "interactive_actions": ["teach_manual", "comprehend_dao"]}))
	add.call(_b("transmission_tower", "传功塔", "cave_mansion", "仙家洞府", "cultivation", "金", "human", 3, "bldg_sect_inheritance_hall", {"stone": 115, "iron": 45, "spirit_stone": 135}, {"aura": 22.0, "insight_bonus": 16.0}, "长老灌顶授艺之塔，加速功法熟练度与破境瓶颈突破。", {"dao": ["剑道", "阵道"], "interactive_actions": ["impart_mastery", "breakthrough_assist"]}))
	add.call(_b("sect_guild", "宗门商行", "cave_mansion", "仙家洞府", "civic", "金", "human", 3, "bldg_market", {"wood": 100, "stone": 90, "silver": 150, "spirit_stone": 90}, {"silver": 12.0, "spirit_stone": 2.5}, "宗门直属仙凡大商行，派遣商队联通邻邦贸易并统筹大宗灵材买卖。", {"dao": ["丹鼎"], "interactive_actions": ["open_market", "dispatch_caravan", "trade_route"]}))
	add.call(_b("beast_garden", "万兽园", "cave_mansion", "仙家洞府", "cultivation", "木", "yao", 3, "bldg_beast_pen", {"wood": 95, "grain": 65, "spirit_stone": 115}, {"beast_power": 24.0, "beast_blood": 1.2}, "圈养驯化灵兽异种，稳定产出妖兽精血并壮大驭兽战阵。", {"dao": ["驭兽", "炼体"], "interactive_actions": ["tame_beast", "collect_blood"]}))
	add.call(_b("sword_stele", "护山剑碑", "sect", "宗门", "defense", "金", "human", 4, "bldg_sect_thunder_tower", {"stone": 160, "iron": 110, "spirit_stone": 240, "spirit_jade": 15}, {"sword_power": 36.0, "array_power": 28.0}, "蕴含太古剑意之护山石碑，自动斩杀来犯强敌并供剑修参悟剑意。", {"defense_power": 75.0, "tower_range": 8.0, "tower_dmg": 58.0, "dao": ["剑道"], "interactive_actions": ["comprehend_sword_intent"]}))
	add.call(_b("soul_pagoda", "镇魂塔", "sect", "宗门", "defense", "阴煞", "ghost", 4, "bldg_soul_altar", {"stone": 155, "spirit_stone": 230, "spirit_jade": 16}, {"soul_power": 32.0, "array_power": 26.0}, "镇压八方怨煞、护持门人心魔不侵的九层镇魂宝塔。", {"defense_power": 70.0, "tower_range": 8.0, "tower_dmg": 52.0, "dao": ["魂道", "阵道"], "interactive_actions": ["refine_soul", "pacify_dao_heart"]}))

	# v8: 3 Seasonal Heating Buildings
	add.call(_b("village_bonfire", "暖冬篝火堆", "village", "村子", "civic", "火", "mortal", 0, "bldg_bonfire", {"wood": 15, "stone": 10}, {"morale": 0.4}, "冬日御寒篝火堆，入冬自动烧木供暖（半径4格 +14°C），防止凡人受寒罢工。", {"heat_radius": 4, "heat_power": 14.0, "heat_fuel": {"wood": 1.5}, "mood_bonus": 1.5, "requires_workers": false}))
	add.call(_b("hearth_furnace", "石砌烘炭熔炉", "town", "城镇", "workshop", "火", "mortal", 1, "bldg_hearth_furnace", {"stone": 45, "iron": 15, "coal": 10}, {"coal": 0.5}, "石砌高效烘炭大熔炉，烧煤（缺煤自动烧木）供暖半径6格 +22°C，温暖工坊。", {"heat_radius": 6, "heat_power": 22.0, "heat_fuel": {"coal": 1.2}, "requires_workers": false}))
	add.call(_b("spirit_heat_array", "地火聚温灵阵", "city", "城池", "cultivation", "火", "human", 2, "bldg_spirit_heat_array", {"stone": 75, "spirit_stone": 55, "coal": 15}, {"aura": 10.0}, "引动地脉火气的护田聚温灵阵！耗灵石维持半径9格 +30°C 并保护农田药园免受冬季霜冻。", {"heat_radius": 9, "heat_power": 30.0, "heat_fuel": {"spirit_stone": 1.0}, "frost_protect": true, "requires_workers": false}))

	# v10: 6 Aesthetic Town & World-Travel Buildings
	add.call(_b("teleport_pillar", "光阴古传阵柱", "city", "城池", "cultivation", "空间", "human", 2, "bldg_teleport_pillar", {"stone": 90, "iron": 40, "spirit_stone": 120}, {"aura": 14.0}, "铭刻《光阴之外》空间符文的古老传送石柱，点亮各地传阵后可一日千里。", {"mood_bonus": 2.0, "teleport_beacon": true, "requires_workers": false}))
	add.call(_b("town_archway", "古镇牌坊", "town", "城镇", "civic", "土", "mortal", 1, "bldg_town_archway", {"stone": 45, "wood": 25}, {"morale": 1.2, "silver": 0.4}, "宋明石雕飞檐牌坊，立于坊市要道，彰显宗门/城镇气象并提升行商声望。", {"mood_bonus": 2.5, "requires_workers": false}))
	add.call(_b("street_shops", "百货商铺群", "town", "城镇", "civic", "金", "mortal", 1, "bldg_street_shops", {"wood": 50, "stone": 30, "silver": 40}, {"silver": 1.8}, "连栋青瓦商铺、布庄、茶摊与货栈，汇聚过往行商，稳定产出银两与百货。", {"mood_bonus": 2.0, "trade_bonus": 0.08}))
	add.call(_b("city_bell_tower", "城市钟鼓楼", "city", "城池", "civic", "金", "mortal", 2, "bldg_city_bell_tower", {"stone": 120, "wood": 90, "iron": 45}, {"morale": 2.4, "silver": 1.2}, "2x2宏伟高台重檐钟鼓楼，晨钟暮鼓报时巡防，大幅提升城防与治安。", {"defense_power": 18.0, "mood_bonus": 4.0, "requires_workers": false}))
	add.call(_b("river_pavilion", "临水画舫阁", "town", "城镇", "civic", "水", "mortal", 1, "bldg_river_pavilion", {"wood": 80, "stone": 55, "silver": 60}, {"morale": 2.2, "silver": 1.4}, "2x2水榭飞檐酒楼画舫阁，文人墨客与行商雅集之所，大幅提升心境与商税。", {"mood_bonus": 4.5, "trade_bonus": 0.12}))
	add.call(_b("sect_embassy", "外事商馆驿站", "town", "城镇", "civic", "土", "mortal", 1, "bldg_sect_embassy", {"wood": 75, "stone": 65, "silver": 80}, {"silver": 1.6, "morale": 1.5}, "2x2宗门外事商馆，统筹九州行商队、降低各地贸易税率并提升走商议价收益。", {"trade_bonus": 0.15, "mood_bonus": 3.0}))

	# v12: 5 tiered pure-defense wall segments (1x1, no workers, no tower)
	add.call(_b("village_wall", "木桩篱笆墙", "village", "村子", "defense", "木", "mortal", 0, "bldg_village_wall", {"wood": 12, "stone": 6}, {}, "削尖木桩编成的篱笆矮墙，可连续拖拽铺设；单段防御力 8。", {"defense_power": 8.0, "is_wall": true}))
	add.call(_b("town_wall", "青砖院墙", "town", "城镇", "defense", "土", "mortal", 1, "bldg_town_wall", {"stone": 22, "wood": 8}, {}, "青砖砌筑的院墙，可连续拖拽铺设；单段防御力 16。", {"defense_power": 16.0, "is_wall": true}))
	add.call(_b("city_wall", "青石城墙", "city", "城池", "defense", "土", "human", 2, "bldg_city_wall", {"stone": 45, "iron": 10}, {}, "厚重青石城墙，可连续铺成城防外廓；单段防御力 28。", {"defense_power": 28.0, "is_wall": true}))
	add.call(_b("cave_wall", "灵纹护山墙", "cave_mansion", "仙家洞府", "defense", "土", "human", 3, "bldg_cave_wall", {"stone": 60, "iron": 20, "spirit_stone": 45}, {}, "刻满御妖灵纹的护山石墙，可连续铺设并形成转角；单段防御力 44。", {"defense_power": 44.0, "is_wall": true}))
	add.call(_b("sect_wall", "仙阵护山墙", "sect", "宗门", "defense", "金", "human", 4, "bldg_sect_wall", {"stone": 90, "iron": 40, "spirit_stone": 110, "spirit_jade": 6}, {}, "白玉嵌金的护山大阵墙，可连续铺设并自动连接转角；单段防御力 64。", {"defense_power": 64.0, "is_wall": true}))

	# v14: 8 Mortal Town Exclusive Buildings (凡俗重镇专属建筑线)
	add.call(_b("mortal_escort_agency", "九州总镖局", "town", "城镇", "civic", "土", "mortal", 1, "bldg_sect_embassy", {"wood": 65, "stone": 55, "silver": 75}, {"silver": 3.5, "morale": 1.4}, "2x2 凡俗重镇专属总镖局！大幅降低行商损耗并强力提升押镖防盗战力。", {"route_req": "mortal_town", "tech_req": "tech_mortal_guild", "trade_bonus": 0.22, "defense_power": 24.0, "mood_bonus": 2.5}))
	add.call(_b("mortal_martial_yard", "演武点将校场", "town", "城镇", "defense", "金", "mortal", 1, "bldg_training", {"wood": 60, "stone": 65, "iron": 25}, {"morale": 1.8}, "凡俗重镇军营校场！全镇乡勇战力 +25%，可操练重甲弩手与攻城战阵。", {"route_req": "mortal_town", "defense_power": 32.0, "mood_bonus": 2.0}))
	add.call(_b("mortal_crossbow_tower", "神臂连弩箭楼", "town", "城镇", "defense", "木", "mortal", 1, "bldg_village_watchtower", {"wood": 55, "iron": 30, "silver": 45}, {}, "装设八牛连弩的凡俗重防箭楼，无需灵石驱使即可密集射杀进犯妖兽。", {"route_req": "mortal_town", "defense_power": 46.0, "tower_range": 7.5, "tower_dmg": 38.0, "requires_workers": false}))
	add.call(_b("mortal_armory", "玄铁重甲坊", "city", "城池", "workshop", "金", "mortal", 2, "bldg_city_artifact_workshop", {"stone": 85, "iron": 60, "coal": 30}, {"iron": 1.2}, "凡俗重镇百炼甲胄坊！打造【刀盾重甲兵】与【精钢破甲长戟】【龟甲重盾】。", {"route_req": "mortal_town", "tech_req": "tech_heavy_armor", "defense_power": 22.0}))
	add.call(_b("mortal_gunpowder_mill", "神机火药局", "city", "城池", "workshop", "火", "mortal", 2, "bldg_hearth_furnace", {"stone": 80, "coal": 45, "iron": 35}, {"coal": 1.5, "silver": 2.0}, "凡俗火器秘局！配制黑火药霹雳弹，武装【霹雳火器手】轰杀敌阵。", {"route_req": "mortal_town", "tech_req": "tech_blackpowder", "defense_power": 28.0}))
	add.call(_b("mortal_mechanism_hall", "鲁班机关营", "city", "城池", "workshop", "木", "mortal", 2, "bldg_city_bell_tower", {"wood": 110, "stone": 85, "iron": 60}, {"morale": 2.0}, "2x2 墨家奇巧机关大营！组装【破城机关车】，攻城破墙造成 2.6 倍摧毁！", {"route_req": "mortal_town", "tech_req": "tech_siege_engines", "defense_power": 42.0, "tower_range": 8.0, "tower_dmg": 48.0}))
	add.call(_b("mortal_river_dock", "九州漕运大码头", "city", "城池", "civic", "水", "mortal", 2, "bldg_river_pavilion", {"wood": 100, "stone": 90, "silver": 95}, {"silver": 6.5, "grain": 6.0}, "2x2 千帆竞发的凡俗漕运巨港，银两与灵谷产出翻倍并扩充巨额商队库容。", {"route_req": "mortal_town", "tech_req": "tech_mortal_guild", "trade_bonus": 0.25, "storage_cap": {"silver": 2000, "grain": 900}}))
	add.call(_b("mortal_customs_hall", "天下市舶司", "cave_mansion", "仙家洞府", "civic", "金", "mortal", 3, "bldg_city_yamen", {"stone": 140, "iron": 80, "silver": 220}, {"silver": 14.0, "morale": 4.0}, "2x2 凡俗帝国级中枢督署！总领四海行会税课，全镇重甲战力与银税收入再度飞跃。", {"route_req": "mortal_town", "tech_req": "tech_grand_charter", "trade_bonus": 0.35, "defense_power": 65.0, "storage_cap": {"silver": 4500}}))

	return m

static var BUILDINGS: Dictionary = _build_catalog()

const ORDERED_IDS: Array[String] = [
	# village (20)
	"hut", "farm", "lumber", "coal_pit", "mine",
	"village_granary", "village_warehouse", "village_teahouse", "village_clinic", "village_shrine",
	"village_smithy", "village_watchtower", "village_dock", "village_herb_shed", "village_kiln",
	"village_well", "village_militia_yard", "village_sheepfold", "village_charcoal_camp", "village_cellar", "village_bonfire",
	"village_wall",
	# town (20)
	"brick_house", "gentry_manor", "ancestral_hall", "town_inn", "market",
	"lumber_mill", "waterwheel_farm", "body_dojo", "ancient_tree", "town_granary",
	"town_warehouse", "town_vault", "town_theater", "town_academy", "town_clinic",
	"town_wood_yard", "town_coal_depot", "town_herb_house", "town_constable", "town_winehouse", "hearth_furnace",
	"town_archway", "street_shops", "river_pavilion", "sect_embassy",
	"town_wall", "mortal_escort_agency", "mortal_martial_yard", "mortal_crossbow_tower",
	# city (20)
	"city_wall_gate", "city_yamen", "city_granary", "deep_coal_mine", "iron_foundry_mine",
	"herb_garden", "training", "city_warehouse", "city_treasury", "city_spirit_vault",
	"city_bathhouse", "city_tavern", "city_hospital", "city_imperial_college", "city_artifact_workshop",
	"city_cultivator_inn", "city_mansion_block", "city_tower_wall", "city_silkworm_yard", "city_guild_hall", "spirit_stone_pit", "duel_arena", "spirit_heat_array",
	"teleport_pillar", "city_bell_tower",
	"city_wall", "mortal_armory", "mortal_gunpowder_mill", "mortal_mechanism_hall", "mortal_river_dock",
	# cave_mansion (24)
	"immortal_abode", "spirit_vein_mine", "spirit_timber_yard", "alchemy_pavilion", "smithy",
	"talisman_hall", "beast_pen", "demon_pool", "demon_forge", "yellow_spring_forge",
	"cave_storage_hall", "cave_herb_cellar", "cave_dao_pavilion", "cave_meditation_room", "cave_weapon_hall",
	"cave_spirit_pool", "cave_flame_chamber", "cave_guard_formation", "cave_guest_cliff", "cave_jade_vault",
	"scripture_pavilion", "transmission_tower", "sect_guild", "beast_garden",
	"cave_wall", "mortal_customs_hall",
	# sect (27)
	"sect_main_hall", "spirit_array", "scripture_tower", "immortal_herb_terrace", "yao_tree",
	"soul_altar", "immortal_palace", "sect_qiankun_vault", "sect_treasure_pavilion", "sect_spirit_spring",
	"sect_stargaze_tower", "sect_inheritance_hall", "sect_elder_peak", "sect_airship_dock", "sect_pill_sanctuary",
	"sect_sword_terrace", "sect_herb_vault", "sect_outer_quarters", "sect_tribulation_altar", "sect_beast_peak",
	"dragon_blood_pool", "totem_war_pillar", "totem_ancestral_altar", "dao_origin_stele", "dragon_sanctuary",
	"sword_stele", "soul_pagoda",
	"sect_wall",
]

const ROAD_TYPES: Dictionary = {
	"mud": {
		"id": "mud", "name": "泥土路", "era": 0, "work": 4.0,
		"cost": {}, "speed_mult": 1.15, "sprite": "tile_road_mud",
		"desc": "村人踩踏而成的泥土小径，免费铺设、移速 1.15x。",
	},
	"dirt": {
		"id": "dirt", "name": "夯土路", "era": 0, "work": 6.0,
		"cost": {"stone": 1}, "speed_mult": 1.30, "sprite": "tile_road_dirt",
		"desc": "碎石垫底的夯实黄土路，移速 1.30x。",
	},
	"brick": {
		"id": "brick", "name": "青砖路", "era": 1, "work": 9.0,
		"cost": {"stone": 2, "wood": 1}, "speed_mult": 1.50, "sprite": "tile_road_brick",
		"desc": "工整错缝的青砖镇路，移速 1.50x。",
	},
	"stone": {
		"id": "stone", "name": "青石大道", "era": 2, "work": 13.0,
		"cost": {"stone": 4}, "speed_mult": 1.75, "sprite": "tile_road_stone",
		"desc": "城池雕边青石板大道，移速 1.75x。",
	},
	"spirit": {
		"id": "spirit", "name": "灵石仙路", "era": 3, "work": 18.0,
		"cost": {"stone": 3, "spirit_stone": 3}, "speed_mult": 2.20, "sprite": "tile_road_spirit",
		"desc": "嵌金聚灵玉石仙道，凡人与修士行于其上如御清风（2.20x）。",
	},
}

const ORDERED_ROAD_IDS: Array[String] = ["mud", "dirt", "brick", "stone", "spirit"]
