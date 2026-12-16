extends RefCounted
## 44 diverse Chinese xianxia random events across 4 categories:
## 天象异变, 宗门奇遇, 江湖因果, 商道暗流.

const EVENTS: Array[Dictionary] = [
	# ==================== 1. 天象异变 (11) ====================
	{
		"id": "evt_weather_01",
		"category": "天象异变",
		"min_era": 1, "max_era": 4, "req_building": "", "req_qi": true, "weight": 1.2,
		"title": "九天灵雨降临",
		"desc_tpl": "天际忽现五色祥云，甘霖般的灵雨洒落山门。{resident}仰望天穹，只觉经脉灵气欢呼雀跃。",
		"choices": [
			{"label": "引全宗门人沐雨吐纳", "cost": {}, "effects": {"resident_qi": 28, "morale": 8, "resources": {"herb": 18, "grain": 25}}, "karma_followup": "天地灵气润泽万物，门人身心俱畅。"},
			{"label": "以玉瓶收集灵露入库", "cost": {"silver": 20}, "effects": {"resources": {"herb": 32, "spirit_stone": 18}}, "karma_followup": "灵露封存妥当，日后炼丹大有裨益。"},
		],
	},
	{
		"id": "evt_weather_02",
		"category": "天象异变",
		"min_era": 0, "max_era": 2, "req_building": "farm", "weight": 1.0,
		"title": "霜风骤寒护青苗",
		"desc_tpl": "深秋突降寒霜，田垄谷苗眼看就要冻伤。{resident}急忙赶来禀报，请求调拨炭火救田。",
		"choices": [
			{"label": "燃煤生烟护田保苗", "cost": {"coal": 15}, "effects": {"resources": {"grain": 35}, "morale": 5}, "karma_followup": "烟火彻夜不熄，灵谷安然渡过霜劫。"},
			{"label": "抢收青穗减少损失", "cost": {}, "effects": {"resources": {"grain": 10}, "resident_mood": -5}, "karma_followup": "勉强保住三成收成，众人略显疲惫。"},
		],
	},
	{
		"id": "evt_weather_03",
		"category": "天象异变",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "星陨碎金落荒坡",
		"desc_tpl": "夜半赤星划破长空，坠落在外门后山。{resident}带队探查，发现尚有余温的星铁矿石。",
		"choices": [
			{"label": "即刻组织矿工开采", "cost": {"grain": 20}, "effects": {"resources": {"iron": 35, "stone": 30, "spirit_stone": 20}}, "karma_followup": "天外陨铁入库，锻造法器品质大增。"},
			{"label": "设阵封存待日后参悟", "cost": {"spirit_stone": 15}, "effects": {"resident_wuxing": 2, "resident_qi": 35}, "karma_followup": "{resident}观摩星痕道韵，悟性悄然精进。"},
		],
	},
	{
		"id": "evt_weather_04",
		"category": "天象异变",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "赤旱连月山泉枯",
		"desc_tpl": "烈日炙烤月余，溪涧水位骤降。{resident}提议开凿深井或请动水行符阵引水。",
		"choices": [
			{"label": "开凿深井赈济百姓", "cost": {"stone": 25, "silver": 30}, "effects": {"morale": 10, "karma": 6}, "karma_followup": "清泉喷涌而出，全村感恩戴德。"},
			{"label": "限量配给勉强维持", "cost": {}, "effects": {"morale": -6, "resources": {"grain": -15}}, "karma_followup": "旱情虽过，众人心头仍有怨言。"},
		],
	},
	{
		"id": "evt_weather_05",
		"category": "天象异变",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.95,
		"title": "地脉灵潮喷涌",
		"desc_tpl": "地下灵脉震动，一股精纯灵雾自山门裂隙升腾而起，{resident}感应到突破契机。",
		"choices": [
			{"label": "令{resident}独坐泉眼闭关", "cost": {"spirit_stone": 25}, "effects": {"resident_qi": 65, "resident_mood": 10}, "karma_followup": "灵潮灌体，{resident}修为一日千里。"},
			{"label": "引灵雾散入全宗共享", "cost": {}, "effects": {"aura": 12, "morale": 8, "resident_qi": 25}, "karma_followup": "全宗弟子齐受惠泽，士气大振。"},
		],
	},
	{
		"id": "evt_weather_06",
		"category": "天象异变",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.85,
		"title": "阴风鬼啸煞气涌",
		"desc_tpl": "朔风卷着阴寒煞气掠过山门，凡人不禁打了个寒颤，唯有{resident}神色凝重地持器戒备。",
		"choices": [
			{"label": "燃符驱煞护佑凡俗", "cost": {"talisman_guard": 1}, "effects": {"morale": 8, "karma": 4}, "karma_followup": "金光驱散阴霾，山门重归安宁。"},
			{"label": "顺势采集阴煞炼魂", "cost": {}, "effects": {"resources": {"spirit_stone": 30}, "morale": -4, "karma": -5}, "karma_followup": "煞气被强行收拢，凡人却惊惧数日。"},
		],
	},
	{
		"id": "evt_weather_07",
		"category": "天象异变",
		"min_era": 3, "max_era": 4, "req_building": "", "weight": 0.8,
		"title": "紫微星辉照洞府",
		"desc_tpl": "午夜紫微帝星大放光明，星辉垂落如练。{resident}与{resident2}在崖畔论道，隐有大道共鸣。",
		"choices": [
			{"label": "设香案祭星悟道", "cost": {"spirit_stone": 40}, "effects": {"resident_wuxing": 3, "resident_qi": 70}, "karma_followup": "星辉入眉心，二人对天道运转别有所悟。"},
			{"label": "以星辉温养宗门法阵", "cost": {}, "effects": {"aura": 18, "resources": {"spirit_jade": 2}}, "karma_followup": "护山大阵灵光流转，底蕴再厚一分。"},
		],
	},
	{
		"id": "evt_weather_08",
		"category": "天象异变",
		"min_era": 0, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "瑞雪兆丰年",
		"desc_tpl": "鹅毛大雪连下三日，山林银装素裹，竟冻死不少潜伏山野的毒虫疫瘴。",
		"choices": [
			{"label": "开仓煮粥暖人心", "cost": {"grain": 25, "coal": 10}, "effects": {"morale": 12, "karma": 5}, "karma_followup": "热粥驱散严寒，阖宗其乐融融。"},
			{"label": "趁雪踏山采冬参", "cost": {}, "effects": {"resources": {"herb": 24, "beast_blood": 2}}, "karma_followup": "雪地寻踪收获颇丰。"},
		],
	},
	{
		"id": "evt_weather_09",
		"category": "天象异变",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "雷云压顶惊百兽",
		"desc_tpl": "乌云低垂、电蛇乱窜，山外兽群受惊四散奔逃，{resident}建议趁乱截杀几头落单妖兽。",
		"choices": [
			{"label": "率队出击猎杀妖兽", "cost": {}, "effects": {"resources": {"beast_blood": 4, "demon_core_1": 1, "grain": 20}}, "karma_followup": "满载妖血兽肉而归。"},
			{"label": "闭门避雷静观天象", "cost": {}, "effects": {"resident_qi": 20, "morale": 3}, "karma_followup": "雷声隆隆中，{resident}道心越发沉稳。"},
		],
	},
	{
		"id": "evt_weather_10",
		"category": "天象异变",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.85,
		"title": "彩虹贯日现蜃楼",
		"desc_tpl": "雨后初霁，双虹贯日之际天边浮现仙宫虚影，{resident}痴望良久似有所触。",
		"choices": [
			{"label": "临摹仙宫阵纹", "cost": {"spirit_stone": 30}, "effects": {"resident_wuxing": 2, "aura": 10}, "karma_followup": "仙宫虚影虽散，阵道妙理已记于玉简。"},
			{"label": "击鼓庆贺振奋宗心", "cost": {"silver": 25}, "effects": {"morale": 12, "resident_mood": 12}, "karma_followup": "全宗上下皆感仙缘浩荡。"},
		],
	},
	{
		"id": "evt_weather_11",
		"category": "天象异变",
		"min_era": 3, "max_era": 4, "req_building": "", "weight": 0.75,
		"title": "天地灵气潮汐回落",
		"desc_tpl": "近月天地灵气忽呈潮汐退散之象，山门聚灵阵运转吃力，{resident}请示应对之策。",
		"choices": [
			{"label": "镶嵌灵石稳固阵眼", "cost": {"spirit_stone": 60}, "effects": {"aura": 15, "resident_qi": 40}, "karma_followup": "灵石燃烧维系阵法，宗门修炼未受丝毫影响。"},
			{"label": "暂停外门大阵节省消耗", "cost": {}, "effects": {"resident_mood": -5, "resources": {"spirit_stone": 20}}, "karma_followup": "省下灵石，但弟子修炼进度略缓。"},
		],
	},

	# ==================== 2. 宗门奇遇 (11) ====================
	{
		"id": "evt_sect_01",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "", "req_qi": true, "weight": 1.2,
		"title": "古井掘出前人藏匣",
		"desc_tpl": "{resident}修缮旧井时，铁镐磕到一块青铜匣，匣上符箓早已斑驳。",
		"choices": [
			{"label": "小心启封取出遗宝", "cost": {}, "effects": {"resources": {"silver": 60, "spirit_stone": 25, "pill": 2}}, "karma_followup": "匣中竟有前朝散修留下的丹药与灵石！"},
			{"label": "重埋立碑敬畏因果", "cost": {}, "effects": {"morale": 6, "karma": 8}, "karma_followup": "心存敬畏，冥冥中道运微增。"},
		],
	},
	{
		"id": "evt_sect_02",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "ancestral_hall", "weight": 1.1,
		"title": "祠堂牌位自鸣",
		"desc_tpl": "夜深人静，宗族祠堂内祖宗牌位忽然轻颤嗡鸣，一道微弱金光落向{resident}眉心。",
		"choices": [
			{"label": "焚香叩拜承接祖荫", "cost": {"silver": 30}, "effects": {"resident_qi": 45, "morale": 10, "karma": 5}, "karma_followup": "祖灵庇佑，{resident}神识清明。"},
			{"label": "请长老查验祖脉血纹", "cost": {"spirit_stone": 20}, "effects": {"bloodline_purity": 0.05, "resident_wuxing": 1}, "karma_followup": "{resident}体内潜藏血脉竟被微微唤醒！"},
		],
	},
	{
		"id": "evt_sect_03",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "alchemy_pavilion", "weight": 1.0,
		"title": "丹炉异动成丹纹",
		"desc_tpl": "{resident}守炉炼丹至三更，炉盖竟自行鸣响，浓郁丹香飘出三里之外！",
		"choices": [
			{"label": "全力催动真火收丹", "cost": {"herb": 15, "coal": 10}, "effects": {"resources": {"flame_pills": 1, "pill": 3}}, "karma_followup": "开炉一刻霞光四射，竟得一枚丹纹极品丹！"},
			{"label": "稳妥熄火保住底药", "cost": {}, "effects": {"resources": {"pill": 2}, "resident_qi": 20}, "karma_followup": "虽未成丹纹，亦得两枚上品回元丹。"},
		],
	},
	{
		"id": "evt_sect_04",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "smithy", "weight": 1.0,
		"title": "炉火纯青现剑鸣",
		"desc_tpl": "铸剑台百锻寒铁之际，剑胚突然发出清越龙吟，{resident}汗流浃背却眼神灼灼。",
		"choices": [
			{"label": "投入灵石淬炼剑锋", "cost": {"spirit_stone": 30, "iron": 15}, "effects": {"resources": {"spirit_stone": 10}, "resident_qi": 40, "morale": 8}, "karma_followup": "剑成之日寒光照雪，全宗剑修无不振奋。"},
			{"label": "顺其自然按常法锻成", "cost": {}, "effects": {"resources": {"iron": 15, "silver": 40}}, "karma_followup": "法器稳妥出炉，颇受外门弟子欢迎。"},
		],
	},
	{
		"id": "evt_sect_05",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "", "req_qi": true, "weight": 1.1,
		"title": "灵鹤衔芝落檐前",
		"desc_tpl": "一只羽翼如雪的野鹤盘旋山门，口衔一株百年赤灵芝落在{resident}肩头。",
		"choices": [
			{"label": "以灵谷款待灵鹤结善缘", "cost": {"grain": 15}, "effects": {"resources": {"herb": 28}, "karma": 6, "resident_mood": 10}, "karma_followup": "灵鹤长鸣一声振翅而去，留下灵芝作礼。"},
			{"label": "悄悄收下灵芝入药房", "cost": {}, "effects": {"resources": {"herb": 20}}, "karma_followup": "灵芝入库，充实药房储备。"},
		],
	},
	{
		"id": "evt_sect_06",
		"category": "宗门奇遇",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.95,
		"title": "切磋顿悟破小关",
		"desc_tpl": "{resident}与{resident2}在演武场对拆百招，剑气交击间，{resident}忽然滞步闭目。",
		"choices": [
			{"label": "全宗护法助其顿悟", "cost": {"spirit_stone": 20}, "effects": {"resident_qi": 80, "resident_wuxing": 2}, "karma_followup": "一朝顿悟，{resident}境界壁垒大为松动！"},
			{"label": "记下招式分享众人", "cost": {}, "effects": {"resident_qi": 35, "morale": 6}, "karma_followup": "二人对练心得令外门弟子受益匪浅。"},
		],
	},
	{
		"id": "evt_sect_07",
		"category": "宗门奇遇",
		"min_era": 2, "max_era": 4, "req_building": "scripture_pavilion", "weight": 0.9,
		"title": "藏经阁夹层秘简",
		"desc_tpl": "{resident}整理旧书架时，从梁柱暗格中摸出一卷泛黄兽皮残篇。",
		"choices": [
			{"label": "译解残篇归入秘藏", "cost": {"spirit_stone": 35}, "effects": {"resident_wuxing": 3, "resident_qi": 50}, "karma_followup": "残篇记载诸多前人行气妙诀。"},
			{"label": "抄录副本赏赐有功弟子", "cost": {"silver": 30}, "effects": {"morale": 10, "resident_mood": 12}, "karma_followup": "众弟子争相传抄，研学风气大盛。"},
		],
	},
	{
		"id": "evt_sect_08",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "山涧惊现寒玉髓",
		"desc_tpl": "山后瀑布冲刷出一段晶莹寒玉，寒气逼人却能清心明目。",
		"choices": [
			{"label": "撬取寒玉充作修炼灵材", "cost": {}, "effects": {"resources": {"spirit_jade": 2, "spirit_stone": 25}}, "karma_followup": "寒玉灵髓入库，价值连城。"},
			{"label": "留作宗门洗心潭泉眼", "cost": {"stone": 20}, "effects": {"morale": 8, "resident_mood": 10, "aura": 8}, "karma_followup": "寒潭建成，弟子闭关走火入魔大减。"},
		],
	},
	{
		"id": "evt_sect_09",
		"category": "宗门奇遇",
		"min_era": 3, "max_era": 4, "req_building": "", "weight": 0.8,
		"title": "太古残碑现道痕",
		"desc_tpl": "后山雷击崩塌处露出一截古碑，上面刻着一道深邃剑痕，看久了竟似有剑意扑面。",
		"choices": [
			{"label": "派{resident}临碑参悟三日", "cost": {"pill": 1}, "effects": {"resident_qi": 90, "resident_wuxing": 3}, "karma_followup": "{resident}双眸闪过剑芒，修为大进。"},
			{"label": "拓印碑文供奉主殿", "cost": {"spirit_stone": 40}, "effects": {"morale": 10, "aura": 12}, "karma_followup": "古碑道韵留存宗门，泽被后辈。"},
		],
	},
	{
		"id": "evt_sect_10",
		"category": "宗门奇遇",
		"min_era": 1, "max_era": 3, "req_building": "", "req_qi": true, "weight": 1.1,
		"title": "幼兽舔伤闯入山门",
		"desc_tpl": "一只毛色斑斓的小灵狐瘸着腿躲在柴垛旁，怯生生地望着{resident}。",
		"choices": [
			{"label": "敷药喂食收留灵狐", "cost": {"herb": 10, "grain": 10}, "effects": {"morale": 6, "karma": 7, "resident_mood": 10}, "karma_followup": "灵狐伤愈后常衔野果灵草回报。"},
			{"label": "治好伤势放归山林", "cost": {"herb": 5}, "effects": {"karma": 10, "resources": {"herb": 12}}, "karma_followup": "灵狐回头三叩而去，因果善缘已结。"},
		],
	},
	{
		"id": "evt_sect_11",
		"category": "宗门奇遇",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.85,
		"title": "梦游太虚遇前辈",
		"desc_tpl": "{resident}打坐入定之际，神魂仿佛踏入一片云海仙阶，隐约听到一位白衣剑仙讲经。",
		"choices": [
			{"label": "凝神倾听默记真言", "cost": {}, "effects": {"resident_qi": 60, "resident_wuxing": 2}, "karma_followup": "醒来时天光已亮，{resident}对功法运转豁然开朗。"},
			{"label": "叩问宗门未来吉凶", "cost": {"spirit_stone": 25}, "effects": {"aura": 10, "karma": 4, "morale": 6}, "karma_followup": "白衣剑仙微笑颔首，一道清气散入山门。"},
		],
	},

	# ==================== 3. 江湖因果 (11) ====================
	{
		"id": "evt_jianghu_01",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "", "req_qi": true, "weight": 1.15,
		"title": "重伤散修叩门求医",
		"desc_tpl": "一名衣衫染血的游方散修倒在山门外，怀中紧捂着一只乾坤袋，气若游丝。",
		"choices": [
			{"label": "倾力施药救治其性命", "cost": {"herb": 15, "pill": 1}, "effects": {"karma": 12, "morale": 8, "resources": {"spirit_stone": 35}}, "karma_followup": "散修伤愈后感激涕零，献上积蓄灵石并传下江湖善名。"},
			{"label": "施以薄粥送其下山", "cost": {"grain": 10}, "effects": {"karma": 2}, "karma_followup": "散修勉强稳住伤势，抱拳谢过而去。"},
			{"label": "趁危搜刮乾坤袋驱离", "cost": {}, "effects": {"resources": {"spirit_stone": 65, "silver": 50}, "karma": -18, "morale": -6}, "karma_followup": "虽得横财，然此人临死怨毒诅咒恐成日后劫数。"},
		],
	},
	{
		"id": "evt_jianghu_02",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "{neighbor}遣使求援",
		"desc_tpl": "{neighbor}近期遭山匪妖兽侵扰，特派使者星夜求援，愿以重礼相谢。",
		"choices": [
			{"label": "派{resident}率众驰援", "cost": {"grain": 25}, "effects": {"neighbor_favor": 18, "karma": 8, "resources": {"silver": 80, "spirit_stone": 25}}, "karma_followup": "{neighbor}对本宗仗义相助铭感五内，邦交大进。"},
			{"label": "赠予一批符箓丹药", "cost": {"pill": 2}, "effects": {"neighbor_favor": 10, "karma": 4}, "karma_followup": "使者收下物资千恩万谢而归。"},
			{"label": "闭门自守婉言谢绝", "cost": {}, "effects": {"neighbor_favor": -12}, "karma_followup": "{neighbor}使者失望而返，双方关系转冷。"},
		],
	},
	{
		"id": "evt_jianghu_03",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "town_inn", "weight": 1.0,
		"title": "醉剑客客栈论剑",
		"desc_tpl": "云来客栈来了位腰悬葫芦的邋遢剑客，连饮三坛烈酒后笑问山门可有敢接三剑之人。",
		"choices": [
			{"label": "请{resident}登台领教三剑", "cost": {"silver": 20}, "effects": {"resident_qi": 55, "resident_wuxing": 2, "morale": 8}, "karma_followup": "三剑过招虽险，{resident}却从中窥得剑道真意！"},
			{"label": "好酒好菜款待送别", "cost": {"silver": 35, "grain": 15}, "effects": {"karma": 5, "resources": {"spirit_stone": 20}}, "karma_followup": "剑客大笑而去，留下一袋灵石作酒资。"},
		],
	},
	{
		"id": "evt_jianghu_04",
		"category": "部落日常",
		"min_era": 0, "max_era": 4, "req_building": "", "weight": 1.05,
		"title": "流民携孤跪求收留",
		"desc_tpl": "荒野灾年，十余名衣衫褴褛的流民逃至村口，恳求给一口饭吃愿替村里砍柴耕作。",
		"choices": [
			{"label": "开粥棚接纳安置", "cost": {"grain": 35, "silver": 20}, "effects": {"morale": 10, "karma": 10, "recruit_mortal": 1}, "karma_followup": "一名青壮感激涕零，自愿留村效力。"},
			{"label": "赠路费干粮劝往他处", "cost": {"grain": 15, "silver": 15}, "effects": {"karma": 3}, "karma_followup": "流民叩谢后继续南行。"},
		],
	},
	{
		"id": "evt_jianghu_05",
		"category": "江湖因果",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "魔道探子夜探山门",
		"desc_tpl": "巡夜弟子擒获一名鬼鬼祟祟的探子，搜出一枚刻有骷髅纹的黑铁令牌。",
		"choices": [
			{"label": "严审套取情报后处决", "cost": {}, "effects": {"resources": {"spirit_stone": 30}, "morale": 6, "karma": -3}, "karma_followup": "得知周边劫匪动向，宗门戒备森严。"},
			{"label": "废去修为逐出百里", "cost": {}, "effects": {"karma": 5, "morale": 3}, "karma_followup": "探子抱头鼠窜，短期内不敢再犯。"},
		],
	},
	{
		"id": "evt_jianghu_06",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 0.95,
		"title": "同门意气之争",
		"desc_tpl": "{resident}与{resident2}因争夺灵泉修炼时辰大打出手，险些伤及同门和气。",
		"choices": [
			{"label": "公正裁决各打五十大板", "cost": {}, "effects": {"morale": 4, "resident_mood": -3}, "karma_followup": "宗规严明，二人虽有不甘却也服气。"},
			{"label": "出面调解共饮和解酒", "cost": {"silver": 25}, "effects": {"resident_mood": 8, "morale": 6, "karma": 4}, "karma_followup": "杯酒释前嫌，二人反而成了切磋挚友。"},
		],
	},
	{
		"id": "evt_jianghu_07",
		"category": "江湖因果",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.85,
		"title": "名门使者慕名拜山",
		"desc_tpl": "一位气度不凡的青衫修士递上拜帖，言称途径此地特来拜会宗门。",
		"choices": [
			{"label": "设宴隆重款待结交", "cost": {"silver": 60, "spirit_stone": 20}, "effects": {"morale": 10, "karma": 6, "resources": {"pill": 2}}, "karma_followup": "宾主尽欢，使者回赠两枚上品丹药。"},
			{"label": "茶室简礼相迎", "cost": {"silver": 15}, "effects": {"morale": 4}, "karma_followup": "淡然处之，彼此留下一段客套交情。"},
		],
	},
	{
		"id": "evt_jianghu_08",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "{neighbor}弟子越界采药",
		"desc_tpl": "巡山弟子撞见{neighbor}的采药人跨过界碑采走了几株灵草。",
		"choices": [
			{"label": "以礼相待归还灵草交好", "cost": {}, "effects": {"neighbor_favor": 12, "karma": 6}, "karma_followup": "{neighbor}领情致谢，边境纠纷消弭。"},
			{"label": "扣下灵草严正交涉", "cost": {}, "effects": {"resources": {"herb": 16}, "neighbor_favor": -10}, "karma_followup": "拿回了灵草，但{neighbor}心怀芥蒂。"},
		],
	},
	{
		"id": "evt_jianghu_09",
		"category": "江湖因果",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.8,
		"title": "旧仇寻上门来",
		"desc_tpl": "一名独眼刀客堵在山门口叫阵，声称当年曾被{resident}族人夺去机缘，今日特来讨个公道。",
		"choices": [
			{"label": "赔付灵石化解这段因果", "cost": {"spirit_stone": 45}, "effects": {"karma": 10, "morale": 3}, "karma_followup": "刀客收下灵石冷哼一声离去，因果就此了结。"},
			{"label": "擂台决斗凭本事说话", "cost": {}, "effects": {"resident_qi": 40, "morale": 8, "karma": -2}, "karma_followup": "三招败敌，刀客灰溜溜逃下山去。"},
		],
	},
	{
		"id": "evt_jianghu_10",
		"category": "江湖因果",
		"min_era": 3, "max_era": 4, "req_building": "", "weight": 0.75,
		"title": "游方老道算天机",
		"desc_tpl": "盲眼老道拄竹杖走过山门，忽然停步叹道：贵宗气运如虹，然盛极必有一劫。",
		"choices": [
			{"label": "重金请教破劫之法", "cost": {"spirit_stone": 50}, "effects": {"aura": 15, "karma": 8, "resident_wuxing": 2}, "karma_followup": "老道指点迷津后飘然远去，山门阵眼似更稳固。"},
			{"label": "笑谢老道赠一碗清茶", "cost": {}, "effects": {"karma": 4, "morale": 4}, "karma_followup": "老道饮茶含笑而去，留下一声道号。"},
		],
	},
	{
		"id": "evt_jianghu_11",
		"category": "江湖因果",
		"min_era": 1, "max_era": 4, "req_building": "", "req_qi": true, "weight": 1.0,
		"title": "猎户误入古墓得玉佩",
		"desc_tpl": "{resident}打猎追兔时跌入一处塌方古冢，拾得一枚温润古玉。",
		"choices": [
			{"label": "上交宗门公库", "cost": {}, "effects": {"resources": {"spirit_stone": 30, "spirit_jade": 1}, "morale": 6}, "karma_followup": "宗门嘉奖{resident}忠义，全宗风气清正。"},
			{"label": "留给{resident}贴身温养", "cost": {}, "effects": {"resident_qi": 35, "resident_mood": 15}, "karma_followup": "{resident}感念宗门厚待，修行愈发勤勉。"},
		],
	},

	# ==================== 4. 商道暗流 (11) ====================
	{
		"id": "evt_trade_01",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "market", "weight": 1.2,
		"title": "黑市流出神秘残卷",
		"desc_tpl": "坊市角落一名蒙面行商压低声音，向{resident}兜售一卷来历不明的古玉简。",
		"choices": [
			{"label": "出价买下以观后效", "cost": {"spirit_stone": 45}, "effects": {"resident_wuxing": 3, "resident_qi": 45, "resources": {"spirit_jade": 1}}, "karma_followup": "玉简中竟真有玄妙行气法门，血赚一笔！"},
			{"label": "谨防赝品直接赶走", "cost": {}, "effects": {"morale": 3}, "karma_followup": "稳妥为上，不贪偏门之利。"},
		],
	},
	{
		"id": "evt_trade_02",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.1,
		"title": "西域行商高价收灵草",
		"desc_tpl": "一支驼铃叮当的远途商队途径山门，急需一批干制灵草救急，愿以高价收购。",
		"choices": [
			{"label": "出售灵草换取灵石银两", "cost": {"herb": 25}, "effects": {"resources": {"silver": 110, "spirit_stone": 35}}, "karma_followup": "双方各取所需，商队赞誉本宗货真价实。"},
			{"label": "婉拒交易留草自用", "cost": {}, "effects": {"morale": 2}, "karma_followup": "灵草留作炼丹储备，以备不时之需。"},
		],
	},
	{
		"id": "evt_trade_03",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "邻邦铁矿减产价飙升",
		"desc_tpl": "{neighbor}矿洞塌方导致周边铁价暴涨，坊市铁匠铺门庭若市。",
		"choices": [
			{"label": "趁高价抛售库存寒铁", "cost": {"iron": 30}, "effects": {"resources": {"silver": 120, "spirit_stone": 28}}, "karma_followup": "大赚一笔差价，府库充盈。"},
			{"label": "平价支援{neighbor}修矿", "cost": {"iron": 20}, "effects": {"neighbor_favor": 16, "karma": 8, "resources": {"silver": 50}}, "karma_followup": "雪中送炭之举令{neighbor}感激不尽。"},
		],
	},
	{
		"id": "evt_trade_04",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "market", "weight": 0.95,
		"title": "假丹骗子现身坊市",
		"desc_tpl": "坊市出现一名兜售劣质假丹的江湖骗子，已被{resident}当场识破扭送过来。",
		"choices": [
			{"label": "当众销毁假丹重罚立威", "cost": {}, "effects": {"morale": 10, "karma": 5, "resources": {"silver": 40}}, "karma_followup": "坊市信誉大涨，四方商旅更愿前来交易。"},
			{"label": "没收货财悄然逐出", "cost": {}, "effects": {"resources": {"silver": 65, "herb": 10}, "karma": -3}, "karma_followup": "虽得罚没银两，但街坊略微议论执法不严。"},
		],
	},
	{
		"id": "evt_trade_05",
		"category": "商道暗流",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "劫匪觊觎商道货车",
		"desc_tpl": "探子回报，一伙黑风寨匪修正在官道峡口窥伺过往商旅。",
		"choices": [
			{"label": "派战卫出击清剿护路", "cost": {}, "effects": {"resources": {"silver": 90, "spirit_stone": 30, "iron": 15}, "morale": 8, "karma": 6}, "karma_followup": "商道恢复畅通，过往商队纷纷送上谢礼。"},
			{"label": "通知商旅绕道而行", "cost": {}, "effects": {"karma": 2}, "karma_followup": "虽保一时平安，匪患却未根除。"},
		],
	},
	{
		"id": "evt_trade_06",
		"category": "商道暗流",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.9,
		"title": "大宗师寄售极品材料",
		"desc_tpl": "一名路过的炼器老匠急需灵石赶路，愿低价转让一批寒铁与焦煤。",
		"choices": [
			{"label": "果断吃进这批好料", "cost": {"spirit_stone": 40}, "effects": {"resources": {"iron": 60, "coal": 45}}, "karma_followup": "物超所值，炉坊数月不愁材料。"},
			{"label": "囊中羞涩只得作罢", "cost": {}, "effects": {}, "karma_followup": "老匠叹息一声，转往他处兜售。"},
		],
	},
	{
		"id": "evt_trade_07",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.1,
		"title": "粮商囤积居奇",
		"desc_tpl": "青黄不接之际，外地粮商抬高粮价，镇上百姓买粮困难，{resident}请示平抑物价。",
		"choices": [
			{"label": "开仓平价售粮稳民心", "cost": {"grain": 30}, "effects": {"resources": {"silver": 60}, "morale": 12, "karma": 8}, "karma_followup": "奸商无计可施灰溜溜撤走，民心大定。"},
			{"label": "随行就市不加干预", "cost": {}, "effects": {"morale": -8}, "karma_followup": "物价虽高，府库省下粮食。"},
		],
	},
	{
		"id": "evt_trade_08",
		"category": "商道暗流",
		"min_era": 2, "max_era": 4, "req_building": "", "weight": 0.85,
		"title": "灵玉行市暴跌抄底",
		"desc_tpl": "远域新现一座灵玉矿，消息传来导致近郊灵玉价格一时腰斩。",
		"choices": [
			{"label": "动用灵石低价抄底灵玉", "cost": {"spirit_stone": 90}, "effects": {"resources": {"spirit_jade": 4}}, "karma_followup": "四枚晶莹灵玉入库，日后升阶大阵稳赚不赔。"},
			{"label": "静观其变保存现金", "cost": {}, "effects": {"resources": {"silver": 30}}, "karma_followup": "稳健持重，丝毫不冒风险。"},
		],
	},
	{
		"id": "evt_trade_09",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "town_inn", "weight": 0.95,
		"title": "酒肆老板献秘酿方",
		"desc_tpl": "云来客栈掌柜偶得一门「灵谷百花酿」配方，愿与宗门合伙经营。",
		"choices": [
			{"label": "入股三成供应灵谷", "cost": {"grain": 30, "silver": 30}, "effects": {"resources": {"silver": 110}, "morale": 8}, "karma_followup": "灵酒大卖，客栈日进斗金！"},
			{"label": "婉拒合伙只收常规税银", "cost": {}, "effects": {"resources": {"silver": 35}}, "karma_followup": "旱涝保收，稳妥进账。"},
		],
	},
	{
		"id": "evt_trade_10",
		"category": "商道暗流",
		"min_era": 3, "max_era": 4, "req_building": "sect_guild", "weight": 0.8,
		"title": "九州商会邀约分红",
		"desc_tpl": "宗门商行声名远播，九州商会遣大掌柜前来商议联合开辟跨州商路。",
		"choices": [
			{"label": "出资参股开辟仙路", "cost": {"spirit_stone": 100, "silver": 150}, "effects": {"resources": {"spirit_stone": 180, "spirit_jade": 3}, "morale": 10}, "karma_followup": "跨州商路大通，宗门财源滚滚！"},
			{"label": "先签互市协议试行", "cost": {}, "effects": {"resources": {"silver": 80, "spirit_stone": 30}}, "karma_followup": "双方互留商契，稳步推进往来。"},
		],
	},
	{
		"id": "evt_trade_11",
		"category": "商道暗流",
		"min_era": 1, "max_era": 4, "req_building": "", "weight": 1.0,
		"title": "失主重金寻回灵兽袋",
		"desc_tpl": "{resident}在山门石阶拾到一只遗落的锦囊，内有几枚灵石与半张商契。",
		"choices": [
			{"label": "张贴告示原物奉还", "cost": {}, "effects": {"karma": 10, "morale": 8, "resources": {"silver": 50}}, "karma_followup": "失主乃富商之后，感激之余厚礼相酬并广传美名。"},
			{"label": "充入公库暂代保管", "cost": {}, "effects": {"resources": {"spirit_stone": 30, "silver": 40}, "karma": -4}, "karma_followup": "无人认领后便并入了宗门账目。"},
		],
	},
	{
		"id": "evt_tribe_01",
		"category": "部落日常",
		"min_era": 0, "max_era": 1, "req_building": "", "req_qi": false, "weight": 1.4,
		"title": "林间野果熟透挂枝",
		"desc_tpl": "连日晴好，村外林中一片野果枝头红透。{resident}招呼大伙趁早背篓去摘，以免遭山雀啄食。",
		"choices": [
			{"label": "全员歇工采摘果子入库", "cost": {}, "effects": {"resources": {"grain": 26, "herb": 10}, "morale": 5}, "karma_followup": "满篓甜果分作干粮，众人喜气洋洋。"},
			{"label": "只留两人兼摘顺便拾柴", "cost": {}, "effects": {"resources": {"grain": 14, "wood": 18}}, "karma_followup": "既添果腹食粮，又囤了半垛干柴。"},
		],
	},
	{
		"id": "evt_tribe_02",
		"category": "部落日常",
		"min_era": 0, "max_era": 1, "req_building": "", "req_qi": false, "weight": 1.3,
		"title": "骤雨倾盆茅顶漏水",
		"desc_tpl": "昨夜山雨如注，几间草房檐角被风吹松。{resident}一早抱来新茅草与石块请大家协力修补。",
		"choices": [
			{"label": "砍竹补顶并挖排水沟", "cost": {"wood": 12}, "effects": {"morale": 8, "resources": {"water": 20}}, "karma_followup": "雨水引蓄入缸，屋舍也牢固了许多。"},
			{"label": "垫石堵缝暂避风寒", "cost": {"stone": 8}, "effects": {"morale": 4}, "karma_followup": "草房安稳扛过秋雨。"},
		],
	},
	{
		"id": "evt_tribe_03",
		"category": "部落日常",
		"min_era": 0, "max_era": 1, "req_building": "", "req_qi": false, "weight": 1.25,
		"title": "溪涧鱼群洄游浅滩",
		"desc_tpl": "{resident}清晨到溪边挑水，惊喜发现浅石滩聚了不少肥美溪鱼，拿木叉便可捕捞。",
		"choices": [
			{"label": "合力围网捞鱼晒作鱼干", "cost": {}, "effects": {"resources": {"grain": 28, "water": 12}}, "karma_followup": "一串串咸鱼挂满屋檐，越冬粮肉更稳。"},
			{"label": "现熬一锅鲜鱼汤暖身", "cost": {"wood": 6}, "effects": {"morale": 10, "resident_mood": 14}, "karma_followup": "热汤下肚，全村干活精神十足。"},
		],
	},
	{
		"id": "evt_tribe_04",
		"category": "部落日常",
		"min_era": 0, "max_era": 1, "req_building": "", "req_qi": false, "weight": 1.2,
		"title": "孤狼夜探晒场篱笆",
		"desc_tpl": "深更半夜几头饿狼凑近村边草垛嗅探，守夜的{resident}抄起木叉大声呼喝。",
		"choices": [
			{"label": "点起火把敲锣合围驱逐", "cost": {"wood": 8}, "effects": {"morale": 7, "resources": {"silver": 15}}, "karma_followup": "饿狼闻火退去，还留下半张狼皮可换盐银。"},
			{"label": "加固木栅严防死守", "cost": {"wood": 14, "stone": 6}, "effects": {"morale": 5}, "karma_followup": "外围栅栏扎紧后，野兽再难靠近。"},
		],
	},
]
