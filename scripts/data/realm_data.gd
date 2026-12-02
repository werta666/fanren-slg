extends RefCounted
## Complete 16 cultivation realms + mortal base with sub-stages, lifespans,
## power baselines, and breakthrough requirements.

const REALMS: Dictionary = {
	"mortal": {
		"id": "mortal", "order": 0, "name": "凡人", "role": "凡俗黎民",
		"sub_stages": ["凡胎"], "lifespan": 75, "power": 25,
		"qi_base": 0.0, "next": "yinqi", "break_cost": 10, "break_pills": 0,
		"immortal": false, "ascends": false,
	},
	"yinqi": {
		"id": "yinqi", "order": 1, "name": "引气境", "role": "初入仙途",
		"sub_stages": ["初感", "聚息", "气稳"], "lifespan": 95, "power": 65,
		"qi_base": 80.0, "next": "lianqi", "break_cost": 20, "break_pills": 1,
		"immortal": false, "ascends": false,
	},
	"lianqi": {
		"id": "lianqi", "order": 2, "name": "炼气境", "role": "外门弟子",
		"sub_stages": ["一层·入门", "二层", "三层", "四层·纯熟", "五层", "六层", "七层", "八层", "九层·圆满"],
		"lifespan": 125, "power": 130,
		"qi_base": 120.0, "next": "zhuji", "break_cost": 45, "break_pills": 3,
		"immortal": false, "ascends": false,
	},
	"zhuji": {
		"id": "zhuji", "order": 3, "name": "筑基境", "role": "内门骨干",
		"sub_stages": ["初基", "凝基", "固基", "圆满"], "lifespan": 240, "power": 380,
		"qi_base": 320.0, "next": "jindan", "break_cost": 110, "break_pills": 8,
		"immortal": false, "ascends": false,
	},
	"jindan": {
		"id": "jindan", "order": 4, "name": "金丹境", "role": "一宗顶梁",
		"sub_stages": ["结丹", "丹成", "丹固", "丹婴前兆"], "lifespan": 550, "power": 1100,
		"qi_base": 750.0, "next": "yuanying", "break_cost": 260, "break_pills": 16,
		"immortal": false, "ascends": false,
	},
	"yuanying": {
		"id": "yuanying", "order": 5, "name": "元婴境", "role": "护宗老祖",
		"sub_stages": ["婴出", "婴稳", "婴显", "婴化"], "lifespan": 1200, "power": 3200,
		"qi_base": 1600.0, "next": "huashen", "break_cost": 560, "break_pills": 30,
		"immortal": false, "ascends": false,
	},
	"huashen": {
		"id": "huashen", "order": 6, "name": "化神境", "role": "镇国大能",
		"sub_stages": ["神凝", "神游", "神融", "神变"], "lifespan": 2800, "power": 9200,
		"qi_base": 3400.0, "next": "lianxu", "break_cost": 1100, "break_pills": 45,
		"immortal": false, "ascends": false,
	},
	"lianxu": {
		"id": "lianxu", "order": 7, "name": "炼虚境", "role": "古宗太上",
		"sub_stages": ["虚识", "虚合", "虚寂", "虚通"], "lifespan": 6000, "power": 24000,
		"qi_base": 7000.0, "next": "heti", "break_cost": 2000, "break_pills": 65,
		"immortal": false, "ascends": false,
	},
	"heti": {
		"id": "heti", "order": 8, "name": "合体境", "role": "合道尊者",
		"sub_stages": ["人合", "地合", "天合", "道合"], "lifespan": 12000, "power": 62000,
		"qi_base": 14000.0, "next": "dacheng", "break_cost": 3500, "break_pills": 90,
		"immortal": false, "ascends": false,
	},
	"dacheng": {
		"id": "dacheng", "order": 9, "name": "大乘境", "role": "半步真仙",
		"sub_stages": ["渡厄", "明理", "临劫", "待飞升"], "lifespan": 25000, "power": 150000,
		"qi_base": 28000.0, "next": "dujie", "break_cost": 6000, "break_pills": 120,
		"immortal": false, "ascends": false,
	},
	"dujie": {
		"id": "dujie", "order": 10, "name": "渡劫境", "role": "人间极巅",
		"sub_stages": ["雷劫", "心劫", "道劫", "劫成"], "lifespan": 50000, "power": 380000,
		"qi_base": 55000.0, "next": "dixian", "break_cost": 10000, "break_pills": 180,
		"immortal": false, "ascends": true,
	},
	"dixian": {
		"id": "dixian", "order": 11, "name": "地仙", "role": "初入仙界",
		"sub_stages": ["初仙", "仙固", "仙华"], "lifespan": 150000, "power": 900000,
		"qi_base": 110000.0, "next": "tianxian", "break_cost": 18000, "break_pills": 250,
		"immortal": true, "ascends": false,
	},
	"tianxian": {
		"id": "tianxian", "order": 12, "name": "天仙", "role": "天庭真君",
		"sub_stages": ["仙凝", "仙辉", "仙尊"], "lifespan": 500000, "power": 2200000,
		"qi_base": 220000.0, "next": "jinxian", "break_cost": 32000, "break_pills": 360,
		"immortal": true, "ascends": false,
	},
	"jinxian": {
		"id": "jinxian", "order": 13, "name": "金仙", "role": "不朽金身",
		"sub_stages": ["金始", "金纯", "金不朽"], "lifespan": 2000000, "power": 5600000,
		"qi_base": 450000.0, "next": "taiyi", "break_cost": 55000, "break_pills": 500,
		"immortal": true, "ascends": false,
	},
	"taiyi": {
		"id": "taiyi", "order": 14, "name": "太乙金仙", "role": "一方仙祖",
		"sub_stages": ["初太乙", "证道太乙", "太乙圆满"], "lifespan": 10000000, "power": 14000000,
		"qi_base": 900000.0, "next": "daluo", "break_cost": 90000, "break_pills": 700,
		"immortal": true, "ascends": false,
	},
	"daluo": {
		"id": "daluo", "order": 15, "name": "大罗金仙", "role": "万劫不磨",
		"sub_stages": ["大罗初成", "大罗自在", "大罗永恒"], "lifespan": 99999999, "power": 36000000,
		"qi_base": 1800000.0, "next": "xianwang", "break_cost": 150000, "break_pills": 1000,
		"immortal": true, "ascends": false,
	},
	"xianwang": {
		"id": "xianwang", "order": 16, "name": "仙王 / 仙帝 / 道祖", "role": "万古独尊",
		"sub_stages": ["初", "中", "后", "圆满"], "lifespan": 999999999, "power": 100000000,
		"qi_base": 3600000.0, "next": "", "break_cost": 0, "break_pills": 0,
		"immortal": true, "ascends": false,
	},
}

const REALM_ORDER: Array[String] = [
	"mortal",
	"yinqi", "lianqi", "zhuji", "jindan", "yuanying",
	"huashen", "lianxu", "heti", "dacheng", "dujie",
	"dixian", "tianxian", "jinxian", "taiyi", "daluo", "xianwang",
]

const LEGACY_MAP: Dictionary = {
	"qi": "lianqi",
	"foundation": "zhuji",
	"core": "jindan",
	"nascent": "yuanying",
	"spirit": "huashen",
	"xiandi": "xianwang",
	"daozu": "xianwang",
}

static func normalize_realm_id(realm_id: String) -> String:
	if REALMS.has(realm_id):
		return realm_id
	return LEGACY_MAP.get(realm_id, "mortal")

static func get_realm(realm_id: String) -> Dictionary:
	return REALMS.get(normalize_realm_id(realm_id), REALMS["mortal"])

static func get_sub_stage_name(realm_id: String, sub_idx: int) -> String:
	var cfg := get_realm(realm_id)
	var subs: Array = cfg.get("sub_stages", ["初"])
	if subs.is_empty():
		return ""
	return String(subs[clampi(sub_idx, 0, subs.size() - 1)])

static func get_qi_requirement(realm_id: String, sub_idx: int) -> float:
	var cfg := get_realm(realm_id)
	var base := float(cfg.get("qi_base", 100.0))
	if base <= 0.0:
		return 100.0
	return round(base * (1.0 + 0.32 * float(maxi(0, sub_idx))))
