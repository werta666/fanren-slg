extends RefCounted
## Static definitions for the 4 heavenly cataclysms (Frostpunk-style codex dilemmas)
## and the 4 wild spirit-vein guardian expedition sites.

const CATACLYSMS: Dictionary = {
	"dearth": {
		"id": "dearth",
		"order": 1,
		"tag": "天地大劫 ① · 末法灵潮枯竭",
		"name": "末法灵潮枯竭",
		"title": "灵脉骤降 60%，外门聚灵大阵发出悲鸣！",
		"story": "天地灵气陷入周期性枯竭，山脚药田枯黄，半数外门炼气弟子修为倒退，凡人镇民惶恐不安。此时宗门丹药库存只够维持内门天骄一人冲击元婴。",
		"atmosphere": {"blood_intensity": 0.0, "dearth_intensity": 0.85},
		"aura_mult": 0.4,
		"choices": [
			{
				"id": "dearth_a",
				"label": "抉择 A：颁布《绝境聚灵令》— 强抽凡镇灵石全保天骄破境（守纯血人族）",
				"outcome": "凡人民心 -20、但成功保住真传天骄冲击更高境界，捍卫纯血人族 T5 飞升资格！",
				"effects": {"morale": -20, "spirit_stone": 90, "prodigy_exp": 80, "race": {"human": 15}},
			},
			{
				"id": "dearth_b",
				"label": "抉择 B：开古魔血池点化丹阁 — 转修不靠灵气的炼体之道（转仙魔同修）",
				"outcome": "无需拆建筑！耗 100 灵石开启炼体奇观：全宗抗末法韧性暴涨，古魔占比 +25%，迈向仙魔双修 T3！",
				"effects": {"spirit_stone": -100, "pill": 15, "race": {"demon": 25}, "transmute": ["alchemy_pavilion", "demon_pool"]},
			},
			{
				"id": "dearth_c",
				"label": "抉择 C：开仓散丹稳凡俗 — 暂停老祖渡劫，护住下层庄园供应链",
				"outcome": "凡人镇民死心塌地，民心 +20、坊市银两与矿石库存暴涨，厚积薄发。",
				"effects": {"pill": -10, "morale": 20, "silver": 120, "iron": 50, "grain": 80},
			},
		],
	},
	"bloodmoon": {
		"id": "bloodmoon",
		"order": 2,
		"tag": "天地大劫 ② · 血月太古妖潮",
		"name": "血月太古妖潮",
		"title": "猩红妖月升起，山外未清凶兽巢正冲向凡人小镇！",
		"story": "山外尚未讨伐的凶兽巢穴彻底狂暴，百头妖兽围攻山脚护镇木栅。太古妖族的古老祭灵传音表示可以收编它们——代价是全宗改奉祭灵。",
		"atmosphere": {"blood_intensity": 0.90, "dearth_intensity": 0.10},
		"aura_mult": 1.0,
		"choices": [
			{
				"id": "bloodmoon_a",
				"label": "抉择 A：献祭百牲迎祭灵入山 — 原地点化宗门转向「御妖仙门」",
				"outcome": "妖潮化为己用！收编凶兽战阵并点化古树为祭灵，妖族占比 +25%，省下巨额守城损耗。",
				"effects": {"grain": -60, "race": {"yao": 25}, "transmute": ["herb_garden", "yao_tree"]},
			},
			{
				"id": "bloodmoon_b",
				"label": "抉择 B：出动天骄与满仓雷符强行剿巢（死守纯血）",
				"outcome": "消耗天雷符 ×15 与回元丹 ×15，天骄道心大涨并从妖巢缴获灵石与秘境残卷！",
				"effects": {"talisman_thunder": -15, "pill": -15, "spirit_stone": 180, "draw_free_card": true, "race": {"human": 12}},
			},
		],
	},
	"karma": {
		"id": "karma",
		"order": 3,
		"tag": "天地大劫 ③ · 天魔业火与心魔劫",
		"name": "天魔业火劫",
		"title": "天魔业火阻断修真商路，凡俗动摇与弟子心魔并发！",
		"story": "连年征战耗尽山脚凡人青壮，加上天魔业火焚烧外域商道，凡俗坊市罢工抗税，内门弟子心境动摇。",
		"atmosphere": {"blood_intensity": 0.45, "dearth_intensity": 0.45},
		"aura_mult": 0.85,
		"choices": [
			{
				"id": "karma_a",
				"label": "抉择 A：立《仙凡共生法典》— 减免凡赋，凡镇永久反哺灵苗",
				"outcome": "消耗 120 灵石安抚凡镇，民心 +30、立即招募一名新弟子并巩固正道人族底蕴！",
				"effects": {"spirit_stone": -120, "morale": 30, "recruit_free": true, "race": {"human": 15}},
			},
			{
				"id": "karma_b",
				"label": "抉择 B：铁腕祭魂炼阵 — 强征精魂充入尊魂幡（极道魔/魂路）",
				"outcome": "瞬间暴涨大量阴兵与灵石战备，魂族占比 +25%、古魔 +10%，民心大幅下降。",
				"effects": {"morale": -25, "spirit_stone": 220, "talisman_guard": 15, "race": {"ghost": 25, "demon": 10}},
			},
		],
	},
	"immortal_road": {
		"id": "immortal_road",
		"order": 4,
		"tag": "天地大劫 ④ · 九天成仙路降世",
		"name": "九天成仙路",
		"title": "地图中央撕裂仙界通道，百宗争渡终局降临！",
		"story": "九天仙门洞开，降下万古仙源祖气！各路大敌倾巢而出争夺成仙果位，唯有道统大成、天骄绝世且后勤充足的宗门可踏碎成仙路！",
		"atmosphere": {"blood_intensity": 0.30, "dearth_intensity": 0.0},
		"aura_mult": 1.5,
		"choices": [
			{
				"id": "road_a",
				"label": "抉择 A：举宗倾力冲关 — 消耗底蕴丹符发起终局成仙路征伐！",
				"outcome": "全宗战意拉满！补充决战符箓并开启九天成仙路终局秘境征讨！",
				"effects": {"spirit_stone": 250, "pill": 20, "talisman_thunder": 15, "trigger_immortal_road": true},
			},
			{
				"id": "road_b",
				"label": "抉择 B：聚灵固本守山 — 稳固当前道统气运，择机再战",
				"outcome": "全宗防御与民心回稳，积蓄更多灵石后再行讨伐成仙路。",
				"effects": {"morale": 15, "spirit_stone": 160, "talisman_guard": 20},
			},
		],
	},
}

const CATACLYSM_SEQUENCE: Array[String] = ["dearth", "bloodmoon", "karma", "immortal_road"]

const WILD_SITES: Dictionary = {
	"sword_tomb": {
		"id": "sword_tomb",
		"name": "上古剑冢灵脉",
		"sprite": "site_sword_tomb",
		"guardian": "无主剑灵 / 剑奴傀儡",
		"enemy_realm": "foundation",
		"recommended_power": 420,
		"terrain": "spirit_peak",
		"rewards": {"iron": 60, "spirit_stone": 120, "draw_card": true},
		"desc": "高纯寒铁灵矿 + 剑道残卷；放任则剑煞外泄伤及山脚采矿队。",
	},
	"beast_pool": {
		"id": "beast_pool",
		"name": "万兽灵潭",
		"sprite": "site_beast_pool",
		"guardian": "太古凶兽幼崽 / 暴走妖王",
		"enemy_realm": "core",
		"recommended_power": 1100,
		"terrain": "blood_ruin",
		"rewards": {"herb": 50, "spirit_stone": 180, "race": {"yao": 10}, "draw_card": true},
		"desc": "十凶精血 + 灵药园；放任则血月妖潮期暴走围攻城镇。",
	},
	"blood_ruin": {
		"id": "blood_ruin",
		"name": "古魔血煞禁地",
		"sprite": "site_blood_ruin",
		"guardian": "沉睡古魔尸骸 / 血煞魔卫",
		"enemy_realm": "core",
		"recommended_power": 1450,
		"terrain": "blood_ruin",
		"rewards": {"iron": 80, "spirit_stone": 240, "race": {"demon": 12}, "draw_card": true},
		"desc": "极品炼体星石 + 魔道残卷；放任则持续腐化周围灵田。",
	},
	"ghost_field": {
		"id": "ghost_field",
		"name": "阴冥古战场",
		"sprite": "site_ghost_field",
		"guardian": "百年鬼将 / 百鬼夜行",
		"enemy_realm": "nascent",
		"recommended_power": 2800,
		"terrain": "ghost_marsh",
		"rewards": {"spirit_stone": 320, "talisman_thunder": 12, "race": {"ghost": 12}, "draw_card": true},
		"desc": "高阶阴晶 + 尊魂幡炼魂材料；放任则截断宗门商队夜路。",
	},
	"immortal_road_gate": {
		"id": "immortal_road_gate",
		"name": "九天成仙路 · 散仙阻道",
		"sprite": "site_sword_tomb",
		"guardian": "化神散仙护道阵",
		"enemy_realm": "spirit",
		"recommended_power": 6500,
		"terrain": "spirit_peak",
		"rewards": {"spirit_stone": 800, "victory": true},
		"desc": "终局决战！攻破护道散仙即可登临绝巅，名刻《万古仙门编年史》。",
	},
}
