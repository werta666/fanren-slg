extends RefCounted
## v7「九宗百派·万法诸天」Sect Universe Data:
## 9 Supreme + 18 Upstream + 27 Midstream + 27 Downstream = 81 fixed sects,
## plus 6-rank manual unlock matrix and procedural minor-sect templates.

const RANK_ORDER: Array[String] = ["initiate", "advanced", "outer", "inner", "core", "grand"]

const RANK_LABELS: Dictionary = {
	"initiate": "记名弟子",
	"advanced": "进阶弟子",
	"outer": "外门弟子",
	"inner": "内门弟子",
	"core": "真传弟子",
	"grand": "太上嫡传",
}

const RANK_CONTRIB_THRESHOLDS: Dictionary = {
	"initiate": 0,
	"advanced": 40,
	"outer": 100,
	"inner": 220,
	"core": 420,
	"grand": 750,
}

## 6-rank unlock matrix: grade_tier [min, max] per sect tier
const RANK_UNLOCK_MATRIX: Dictionary = {
	"supreme": {
		"initiate": [6, 7],
		"advanced": [7, 8],
		"outer": [8, 9],
		"inner": [10, 12],
		"core": [12, 14],
		"grand": [15, 17],
	},
	"upstream": {
		"initiate": [3, 4],
		"advanced": [4, 5],
		"outer": [5, 6],
		"inner": [7, 9],
		"core": [9, 11],
		"grand": [12, 14],
	},
	"midstream": {
		"initiate": [1, 2],
		"advanced": [2, 3],
		"outer": [4, 5],
		"inner": [5, 7],
		"core": [7, 9],
		"grand": [9, 11],
	},
	"downstream": {
		"initiate": [0, 1],
		"advanced": [1, 2],
		"outer": [2, 3],
		"inner": [3, 5],
		"core": [5, 6],
		"grand": [6, 8],
	},
	"minor": {
		"initiate": [0, 1],
		"advanced": [1, 2],
		"outer": [2, 3],
		"inner": [3, 5],
		"core": [5, 6],
		"grand": [6, 8],
	},
}

const TIER_DEFAULTS: Dictionary = {
	"supreme": {
		"rank_tier": "绝世",
		"grade_label": "一品绝世宗门",
		"min_era": 3,
		"tribute_silver": 220,
		"tribute_spirit": 120,
		"yearly_gift": {"spirit_stone": 200, "pill_huaying": 1},
		"guard_realm_order": 6,
		"empower_max_order": 5,
		"recruitable": false,
	},
	"upstream": {
		"rank_tier": "上流",
		"grade_label": "上流仙宗",
		"min_era": 2,
		"tribute_silver": 150,
		"tribute_spirit": 65,
		"yearly_gift": {"spirit_stone": 120, "pill_jiejin": 1},
		"guard_realm_order": 5,
		"empower_max_order": 4,
		"recruitable": false,
	},
	"midstream": {
		"rank_tier": "中流",
		"grade_label": "中流名派",
		"min_era": 2,
		"tribute_silver": 95,
		"tribute_spirit": 28,
		"yearly_gift": {"spirit_stone": 70, "pill_zhuji": 1},
		"guard_realm_order": 4,
		"empower_max_order": 3,
		"recruitable": false,
	},
	"downstream": {
		"rank_tier": "下流",
		"grade_label": "下流宗门",
		"min_era": 1,
		"tribute_silver": 50,
		"tribute_spirit": 8,
		"yearly_gift": {"spirit_stone": 32, "pill_juqi": 1},
		"guard_realm_order": 2,
		"empower_max_order": 1,
		"recruitable": false,
	},
	"minor": {
		"rank_tier": "末流",
		"grade_label": "地方小派",
		"min_era": 1,
		"tribute_silver": 35,
		"tribute_spirit": 0,
		"yearly_gift": {"spirit_stone": 24, "herb": 10},
		"guard_realm_order": 2,
		"empower_max_order": 1,
		"recruitable": true,
	},
}

static func _s(id: String, name: String, tier: String, grade: int, school: String, desc: String, overrides: Dictionary = {}) -> Dictionary:
	var def_cfg: Dictionary = TIER_DEFAULTS.get(tier, TIER_DEFAULTS["downstream"])
	var grade_labels := {
		1: "一品绝世宗门",
		2: "二品上宗圣地",
		3: "三品上流仙门",
		4: "四品名门大派",
		5: "五品中流道统",
		6: "六品一方仙宗",
		7: "七品地方仙宗",
		8: "八品边陲宗门",
		9: "九品外围宗门",
	}
	var d := {
		"id": id,
		"name": name,
		"tier": tier,
		"grade": grade,
		"rank_tier": String(def_cfg.get("rank_tier", "下流")),
		"grade_label": String(grade_labels.get(grade, def_cfg.get("grade_label", "修仙宗门"))),
		"school": school,
		"min_era": int(def_cfg.get("min_era", 1)),
		"tribute_silver": int(def_cfg.get("tribute_silver", 50)),
		"tribute_spirit": int(def_cfg.get("tribute_spirit", 0)),
		"yearly_gift": (def_cfg.get("yearly_gift", {}) as Dictionary).duplicate(true),
		"guard_realm_order": int(def_cfg.get("guard_realm_order", 2)),
		"empower_max_order": int(def_cfg.get("empower_max_order", 1)),
		"recruitable": bool(def_cfg.get("recruitable", false)),
		"desc": desc,
	}
	for k in overrides:
		d[k] = overrides[k]
	return d

## 9 Supreme Peerless Sects (绝世九大宗门)
static func get_supreme_sects() -> Array[Dictionary]:
	return [
		_s("sect_qingyun", "青云上宗", "supreme", 1, "sword", "青云直上九万里，以青冥玉剑诀镇压一域剑道。", {"min_era": 2, "yearly_gift": {"spirit_stone": 190, "pill_zhuji": 2}}),
		_s("sect_tianjian", "天剑玄宗", "supreme", 1, "sword", "九剑齐鸣破苍穹，万剑朝宗之绝世剑派。", {"min_era": 2, "yearly_gift": {"spirit_stone": 195, "talisman_guard": 4, "pill_zhuji": 1}}),
		_s("sect_zixiao", "紫霄丹鼎阁", "supreme", 1, "alchemy", "执掌九转紫金神鼎，引紫霄神雷炼制无上仙丹。", {"yearly_gift": {"spirit_stone": 210, "pill_jiejin": 1}}),
		_s("sect_hunyuan", "混元道宫", "supreme", 1, "arcane", "演化混元太初之道，五行归元、万法不侵。", {"yearly_gift": {"spirit_stone": 215, "pill_xisui": 1}}),
		_s("sect_butian", "补天古教", "supreme", 1, "holy", "太古补天遗脉，五色神光洗练天地万物。", {"yearly_gift": {"spirit_stone": 220, "pill_huaying": 1}}),
		_s("sect_taixu", "太虚隐剑阁", "supreme", 1, "sword", "隐于太虚云海深处，一剑斩破虚空界壁。", {"yearly_gift": {"spirit_stone": 230, "pill_dujie": 1}}),
		_s("sect_yaochi", "瑶池圣地", "supreme", 1, "ice", "昆仑瑶池仙宫，冰心莲华照彻古今。", {"yearly_gift": {"spirit_stone": 225, "pill_huaying": 1}}),
		_s("sect_wuliang", "无量佛国", "supreme", 1, "body", "西漠无量禅林，金刚不坏法身渡尽魔劫。", {"yearly_gift": {"spirit_stone": 220, "pill_xisui": 2}}),
		_s("sect_jiuyou", "九幽魔宗", "supreme", 1, "shadow", "幽冥深渊至高魔道，万魂噬天、威震八荒。", {"yearly_gift": {"spirit_stone": 225, "spirit_jade": 10}}),
	]

## 18 Upstream Sects (上流十八宗, grade 2..3)
static func get_upstream_sects() -> Array[Dictionary]:
	return [
		_s("sect_xuanhuang", "玄黄古宗", "upstream", 2, "body", "以玄黄神钟镇山门，炼体与御器并重。"),
		_s("sect_taiyi", "太乙星宫", "upstream", 2, "arcane", "观周天星斗运转，精擅星辰法术与推演。"),
		_s("sect_longmen", "龙门仙阁", "upstream", 2, "ice", "临沧海龙门而建，驭水兴浪、潮汐连天。"),
		_s("sect_danxia", "丹霞赤阳宗", "upstream", 2, "fire", "大日丹霞映长空，火法与炼丹俱臻化境。"),
		_s("sect_xuanyin", "玄阴月宫", "upstream", 2, "ice", "太阴月华凝寒魄，冰霜神通冠绝北境。"),
		_s("sect_wanxiang", "万象天机阁", "upstream", 2, "array", "万象阵图笼山河，机关傀儡与大阵无双。"),
		_s("sect_tianmo", "天魔血刹殿", "upstream", 2, "shadow", "血海修罗真传，以战养战、杀伐果断。"),
		_s("sect_zhenwu", "真武玄龟殿", "upstream", 2, "body", "北极真武道统，龟蛇合击、防御举世无双。"),
		_s("sect_kunlun", "昆仑雪宫", "upstream", 2, "ice", "万山之祖雪域圣宗，寒渊剑意冻结神魂。"),
		_s("sect_qingming", "青冥御风谷", "upstream", 3, "thunder", "御风乘云万里行，风雷身法天下莫及。"),
		_s("sect_tiandao", "天道书院", "upstream", 3, "holy", "以文入道、以儒证仙，浩然正气镇压邪魔。"),
		_s("sect_shenxiao", "神霄雷府", "upstream", 3, "thunder", "执掌五雷正法，天劫之下雷威尤盛。"),
		_s("sect_yaowang", "药王神谷", "upstream", 3, "alchemy", "百草千药皆入鼎，起死回生妙手回春。"),
		_s("sect_wanshou", "万兽山庄", "upstream", 3, "wood", "驯养太古异兽，百兽奔腾踏碎山岳。"),
		_s("sect_xinghe", "星河剑派", "upstream", 3, "sword", "剑气如星河垂落，连绵不绝斩断因果。"),
		_s("sect_fentian", "焚天炎狱宗", "upstream", 3, "fire", "地火熔炉淬真身，烈焰焚天炼化万物。"),
		_s("sect_youming", "幽冥鬼宗", "upstream", 3, "shadow", "百鬼夜行、炼魂成幡，令正道修士闻风丧胆。"),
		_s("sect_lingmu", "灵木长生殿", "upstream", 3, "wood", "太古建木枝叶遗脉，生机绵长寿元悠远。"),
	]

## 27 Midstream Sects (中流二十七派, grade 4..6)
static func get_midstream_sects() -> Array[Dictionary]:
	return [
		_s("sect_canglan", "沧澜剑阁", "midstream", 4, "sword", "沧澜江畔剑鸣不绝，剑势如怒涛拍岸。"),
		_s("sect_chiyang", "赤阳火宗", "midstream", 4, "fire", "赤阳烈焰诀威震一州，攻伐凌厉无比。"),
		_s("sect_bingshuang", "冰霜圣殿", "midstream", 4, "ice", "寒冰灵脉孕育千年，精擅冰封千里之术。"),
		_s("sect_fenglei", "风雷堡", "midstream", 4, "thunder", "风助雷势、雷借风威，迅捷如电。"),
		_s("sect_qingmu", "青木灵宗", "midstream", 4, "wood", "林海深处木灵道统，灵植与木法并修。"),
		_s("sect_jingang", "金刚寺", "midstream", 4, "body", "铜皮铁骨金刚禅，肉身硬撼法宝飞剑。"),
		_s("sect_tianji", "天机阵门", "midstream", 4, "array", "奇门遁甲八卦阵，十步一杀阵法森严。"),
		_s("sect_lianhua", "红莲丹宗", "midstream", 4, "alchemy", "红莲业火炼丹砂，成丹率冠绝周边数州。"),
		_s("sect_yingyue", "影月刺客盟", "midstream", 4, "shadow", "隐匿暗影一击必杀，情报网络遍布诸州。"),
		_s("sect_feihong", "飞虹剑派", "midstream", 5, "sword", "剑光如长虹贯日，以轻灵剑法闻名。"),
		_s("sect_lieyan", "烈焰谷", "midstream", 5, "fire", "火山口内立宗门，火系弟子层出不穷。"),
		_s("sect_hanbing", "寒冰门", "midstream", 5, "ice", "冰髓淬体、寒气逼人，专克火道修士。"),
		_s("sect_zidian", "紫电宗", "midstream", 5, "thunder", "紫电青霜双绝技，雷弧跳跃群伤敌阵。"),
		_s("sect_wanmu", "万木林", "midstream", 5, "wood", "古木参天灵气浓郁，擅使缠绕与毒雾。"),
		_s("sect_tiegu", "铁骨武宗", "midstream", 5, "body", "外门横练入内劲，百炼成钢体魄强横。"),
		_s("sect_bagua", "八卦道观", "midstream", 5, "array", "先天八卦推吉凶，护山大阵坚不可摧。"),
		_s("sect_lingdan", "灵丹阁", "midstream", 5, "alchemy", "广收天下灵草炼丹，与诸宗交易频繁。"),
		_s("sect_xueying", "血影教", "midstream", 5, "shadow", "血遁秘法逃生无双，行事诡谲莫测。"),
		_s("sect_qixing", "七星剑庄", "midstream", 6, "sword", "七星连珠剑阵威力不俗，门下弟子颇多。"),
		_s("sect_zhurong_branch", "祝融火院", "midstream", 6, "fire", "自称南明火脉分支，擅御火符与火阵。"),
		_s("sect_xueyu", "雪域寒宗", "midstream", 6, "ice", "极北冰原小有名气之宗门，耐寒抗冻。"),
		_s("sect_xunfeng", "巽风堂", "midstream", 6, "thunder", "御风传讯千里之外，擅长侦查与游斗。"),
		_s("sect_baigu", "百蛊山", "midstream", 6, "wood", "驱虫炼蛊之术令人忌惮，毒功独步一方。"),
		_s("sect_manli", "蛮力宗", "midstream", 6, "body", "崇尚绝对力量，巨斧重锤开山裂石。"),
		_s("sect_luopan", "罗盘风水门", "midstream", 6, "array", "寻龙点穴看风水，极擅寻觅古修遗府。"),
		_s("sect_cuiwei", "翠微药堂", "midstream", 6, "alchemy", "救死扶伤口碑甚佳，低阶丹药供应充足。"),
		_s("sect_guiying", "鬼影门", "midstream", 6, "shadow", "夜行鬼影身法诡异，专接暗中护卫买卖。"),
	]

## 27 Downstream Sects (下流二十七派, grade 7..9, includes 4 legacy IDs)
static func get_downstream_sects() -> Array[Dictionary]:
	return [
		_s("sect_baicao", "百草仙堂", "downstream", 7, "alchemy", "统御数镇之地的地方宗门，驻寨长老可传授炼气期精要并按年赐丹。", {"tribute_silver": 65, "tribute_spirit": 12, "yearly_gift": {"spirit_stone": 45, "pill_juqi": 2, "herb": 15}, "guard_realm_order": 3, "empower_max_order": 2}),
		_s("sect_feiyan", "赤焰分舵", "downstream", 7, "fire", "赤焰真传分支，以攻伐火符与炼体著称。", {"tribute_silver": 70, "tribute_spirit": 15, "yearly_gift": {"spirit_stone": 48, "talisman_thunder": 2}, "guard_realm_order": 3, "empower_max_order": 2}),
		_s("sect_shuangye", "霜叶剑派", "downstream", 7, "sword", "秋风落叶剑意萧索，七品剑修小宗。"),
		_s("sect_bingquan", "冰泉小筑", "downstream", 7, "ice", "守着一口寒泉灵眼，专修寒冰吐纳术。"),
		_s("sect_leiming", "雷鸣山庄", "downstream", 7, "thunder", "常年雷云汇聚的山庄，偶得引雷秘法。"),
		_s("sect_qingten", "青藤林院", "downstream", 7, "wood", "以灵藤编织护山篱笆，擅长培育灵木。"),
		_s("sect_shihun", "石魂武馆", "downstream", 7, "body", "从凡俗武馆蜕变而来，炼体根基扎实。"),
		_s("sect_qimen", "奇门小阁", "downstream", 7, "array", "专精迷阵与聚灵小阵，常替商队护阵。"),
		_s("sect_anxiang", "暗香门", "downstream", 7, "shadow", "以迷香与暗器行走江湖的边缘修仙派。"),
		_s("sect_yunhe", "云鹤观", "downstream", 8, "arcane", "山巅清修道观，门人多喜游历采风。"),
		_s("sect_chishi", "赤石火窑", "downstream", 8, "fire", "借地火余温炼铁铸器，与凡俗铁匠往来甚密。"),
		_s("sect_lushui", "露水阁", "downstream", 8, "ice", "采集晨露凝练水元气，性情温和。"),
		_s("sect_qingfeng", "清风武社", "downstream", 8, "thunder", "轻功身法灵动，常替大宗跑腿送信。"),
		_s("sect_yaocao", "药草坞", "downstream", 8, "alchemy", "专种低阶聚气草与止血草的散修联盟。"),
		_s("sect_tiequan", "铁拳门", "downstream", 8, "body", "一双铁拳打遍十里八乡，广收外门粗坯。"),
		_s("sect_yinsha", "阴煞洞", "downstream", 8, "shadow", "盘踞乱葬岗的边缘阴修，实力虽弱却极难缠。"),
		_s("sect_lingfu", "灵符斋", "downstream", 8, "array", "专画一阶镇宅符与神行符的小门派。"),
		_s("sect_zhulin", "竹林剑舍", "downstream", 8, "sword", "隐居翠竹林中的几名剑修结社而成。"),
		_s("sect_qingshi", "青石外院", "downstream", 9, "sword", "立足边陲的小宗门，接纳凡俗镇落为外围附庸。", {"tribute_silver": 40, "tribute_spirit": 0, "yearly_gift": {"spirit_stone": 25, "pill_juqi": 1}}),
		_s("sect_heishui", "黑水剑派", "downstream", 9, "sword", "黑水河畔九品剑派，门规森严却资源匮乏。", {"tribute_silver": 45, "tribute_spirit": 0, "yearly_gift": {"spirit_stone": 28, "pill": 2}}),
		_s("sect_songfeng", "松风观", "downstream", 9, "wood", "老松古观，仅余数名炼气初期修士勉强维系。"),
		_s("sect_huoyan", "火岩寨", "downstream", 9, "fire", "山寨出身的火修小帮，重义气而缺传承。"),
		_s("sect_shuangxi", "霜溪院", "downstream", 9, "ice", "溪畔小院，专收女修习水月吐纳术。"),
		_s("sect_fengsha", "风沙帮", "downstream", 9, "thunder", "荒漠商路上的护镖小宗，精通避风诀。"),
		_s("sect_dashi", "大石坊", "downstream", 9, "body", "采石场起家的炼体门派，力大无穷。"),
		_s("sect_caotang", "草堂门", "downstream", 9, "alchemy", "乡野郎中得半卷残篇所立之医修小派。"),
		_s("sect_yegu", "野狐禅院", "downstream", 9, "shadow", "半仙半鬼的野修小院，偶有奇思妙想。"),
	]

static func get_all_fixed_sects() -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	all.append_array(get_supreme_sects())
	all.append_array(get_upstream_sects())
	all.append_array(get_midstream_sects())
	all.append_array(get_downstream_sects())
	return all

static func get_sect_by_id(sect_id: String) -> Dictionary:
	for s in get_all_fixed_sects():
		if String(s.get("id", "")) == sect_id:
			return s
	return {}

static func get_sects_by_tier(tier: String) -> Array[Dictionary]:
	match tier:
		"supreme":
			return get_supreme_sects()
		"upstream":
			return get_upstream_sects()
		"midstream":
			return get_midstream_sects()
		"downstream":
			return get_downstream_sects()
		_:
			return []

## Procedural Minor Sect Templates (for 40 seeded minor sects per world)
const MINOR_PREFIXES: Array[String] = [
	"青溪", "云岭", "落霞", "寒泉", "松风", "翠竹", "赤石", "白鹤",
	"灵岩", "幽谷", "清风", "明月", "碧水", "金沙", "紫藤", "苍梧",
	"断崖", "飞瀑", "秋水", "残阳", "玄石", "枯荣", "野狐", "孤峰",
]

const MINOR_SUFFIXES: Array[String] = [
	"剑馆", "丹坊", "武院", "小筑", "道观", "山庄", "外堂", "别院",
	"灵社", "门派", "精舍", "药堂", "阵阁", "书院", "灵坊", "武馆",
]

const MINOR_SCHOOLS: Array[String] = [
	"sword", "body", "fire", "ice", "thunder", "wood", "shadow", "holy", "alchemy", "array", "arcane",
]

const MINOR_TRAITS: Array[Dictionary] = [
	{"id": "diligent_tribute", "name": "勤勉纳贡", "desc": "岁贡灵石额外 +30%。", "tribute_mult": 1.30},
	{"id": "herb_garden", "name": "灵田丰饶", "desc": "岁贡与差事额外产出灵草。", "bonus_resource": "herb", "bonus_qty": 12},
	{"id": "martial_zeal", "name": "剑修尚武", "desc": "助战护山战力 +20%。", "guard_mult": 1.20},
	{"id": "pill_craft", "name": "精擅炼丹", "desc": "岁贡附带聚气丹或回元丹。", "bonus_resource": "pill_juqi", "bonus_qty": 1},
	{"id": "ore_vein", "name": "矿脉丰富", "desc": "差事额外带回玄铁矿石。", "bonus_resource": "iron", "bonus_qty": 15},
	{"id": "array_watch", "name": "善布阵法", "desc": "可协同布设外围预警阵。", "guard_mult": 1.15},
	{"id": "wide_recruit", "name": "广收门徒", "desc": "每年可推荐 1 名良才弟子。", "recruit_bonus": 1},
	{"id": "loyal_vassal", "name": "守望相助", "desc": "忠诚度不易跌落，差事效率 +15%。", "errand_mult": 1.15},
]
