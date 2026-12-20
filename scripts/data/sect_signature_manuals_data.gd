extends RefCounted
## 150部扩充功法典籍：
## - 绝世九宗镇宗绝学 (27部，9宗×3)
## - 上流十八宗专属传承 (54部，18宗×3)
## - 中流二十七派镇派真传 (27部，27派×1)
## - 下流二十七派压箱秘传 (27部，27派×1)
## - 奇门异道与上古孤本 (15部)

const PanguWitchManualsData := preload("res://scripts/data/pangu_witch_manuals_data.gd")
const ManualCatalogData := preload("res://scripts/data/manual_catalog_data.gd")

# [id, name, grade_tier, school, sect_id, unlock_rank, desc]
const SECT_SIGNATURE_SPECS: Array[Array] = [
	# ==================== 绝世九宗镇宗绝学 (27部, 9宗×3) ====================
	# 1. 青云上宗 (sect_qingyun)
	["man_sig_qingyun_01", "《青冥云海御剑录》", 11, "sword", "sect_qingyun", "inner", "青云上宗内门核心剑典，引九天云海化作千重青冥剑幕。"],
	["man_sig_qingyun_02", "《九霄青莲剑意诀》", 14, "sword", "sect_qingyun", "core", "青云真传剑道绝学，剑意凝莲绽放，一剑斩断万法因果。"],
	["man_sig_qingyun_03", "《太上青云斩仙帝经》", 17, "sword", "sect_qingyun", "grand", "青云上宗镇山无上帝经，青云直上九万里，剑鸣震动诸天。"],

	# 2. 天剑玄宗 (sect_tianjian)
	["man_sig_tianjian_01", "《剑冢养剑通玄篇》", 11, "sword", "sect_tianjian", "inner", "天剑玄宗淬炼剑心秘法，以万剑冢煞气养一口无上剑胎。"],
	["man_sig_tianjian_02", "《万剑归宗戮仙诀》", 14, "sword", "sect_tianjian", "core", "天剑玄宗真传大阵剑诀，一念唤动万口飞剑列阵诛邪。"],
	["man_sig_tianjian_03", "《太古天剑开天帝典》", 16, "sword", "sect_tianjian", "grand", "天剑玄宗祖师留世帝经，九剑合一破苍穹，神魔皆避其锋。"],

	# 3. 紫霄丹鼎阁 (sect_zixiao)
	["man_sig_zixiao_01", "《紫金雷火温鼎诀》", 11, "alchemy", "sect_zixiao", "inner", "以紫霄神雷化文武丹火，炼丹破境双效齐增。"],
	["man_sig_zixiao_02", "《九转紫霄神丹经》", 14, "alchemy", "sect_zixiao", "core", "紫霄丹鼎阁真传丹经，吞吐九转丹气涤荡经脉无丹毒。"],
	["man_sig_zixiao_03", "《紫霄天鼎造化帝经》", 17, "alchemy", "sect_zixiao", "grand", "紫霄镇阁无上帝经，以乾坤为炉、雷火为薪，炼天地造化。"],

	# 4. 混元道宫 (sect_hunyuan)
	["man_sig_hunyuan_01", "《五行混元归流篇》", 11, "arcane", "sect_hunyuan", "inner", "混元道宫内门秘法，调和五行灵力周天不息、生生相生。"],
	["man_sig_hunyuan_02", "《太初混元道果经》", 14, "arcane", "sect_hunyuan", "core", "混元道宫真传宝典，凝太初混元一气，万法难近其身。"],
	["man_sig_hunyuan_03", "《混元太初开界帝经》", 17, "arcane", "sect_hunyuan", "grand", "混元道宫至高镇宫帝经，重演太初混沌，统摄诸天万法。"],

	# 5. 补天古教 (sect_butian)
	["man_sig_butian_01", "《五色神石炼灵诀》", 11, "holy", "sect_butian", "inner", "补天古教内门道法，采五色石韵补益残缺道基与灵脉。"],
	["man_sig_butian_02", "《补天圣光净世经》", 14, "holy", "sect_butian", "core", "补天古教真传圣典，五色圣光洗练天地煞气，破妄镇魔。"],
	["man_sig_butian_03", "《太古补天女娲帝经》", 17, "holy", "sect_butian", "grand", "补天古教无上镇教帝经，以五色神光补天裂、重塑乾坤法则。"],

	# 6. 太虚隐剑阁 (sect_taixu)
	["man_sig_taixu_01", "《太虚踏空无影剑》", 11, "sword", "sect_taixu", "inner", "太虚隐剑阁内门秘剑，剑走虚空褶皱，无声无息斩敌神魂。"],
	["man_sig_taixu_02", "《虚空裂界大剑经》", 14, "sword", "sect_taixu", "core", "太虚隐剑阁真传绝学，一剑劈开虚空界壁，吞吐星河剑意。"],
	["man_sig_taixu_03", "《太虚混沌剑界帝经》", 17, "sword", "sect_taixu", "grand", "太虚隐剑阁镇阁帝经，化太虚云海为无尽剑界，万劫不灭。"],

	# 7. 瑶池圣地 (sect_yaochi)
	["man_sig_yaochi_01", "《瑶池玉液凝霜诀》", 10, "ice", "sect_yaochi", "inner", "瑶池圣地内门冰心诀，引昆仑瑶池仙液温养元神、冰肌玉骨。"],
	["man_sig_yaochi_02", "《青莲冰心太阴经》", 14, "ice", "sect_yaochi", "core", "瑶池圣女嫡传绝学，冰心莲华照彻古今，万里雪飘定神魂。"],
	["man_sig_yaochi_03", "《西王瑶池仙帝经》", 17, "ice", "sect_yaochi", "grand", "瑶池圣地无上镇宗帝经，执掌太阴冰魄与长生蟠桃造化道韵。"],

	# 8. 无量佛国 (sect_wuliang)
	["man_sig_wuliang_01", "《金刚伏魔禅体诀》", 10, "body", "sect_wuliang", "inner", "无量佛国内门锻体禅功，佛光护脉、铜浇铁铸不染尘埃。"],
	["man_sig_wuliang_02", "《大日如来金刚经》", 14, "body", "sect_wuliang", "core", "无量佛国真传秘典，修成丈六金身法相，一掌镇压群魔。"],
	["man_sig_wuliang_03", "《无量阿弥陀佛帝经》", 17, "body", "sect_wuliang", "grand", "无量佛国至高佛门帝经，金刚不坏法身渡尽万劫，诸邪退散。"],

	# 9. 九幽魔宗 (sect_jiuyou)
	["man_sig_jiuyou_01", "《黄泉幽冥噬灵诀》", 10, "shadow", "sect_jiuyou", "inner", "九幽魔宗内门魔功，引黄泉阴煞吞噬天地灵气，修行极速。"],
	["man_sig_jiuyou_02", "《万魂灭道天魔经》", 14, "shadow", "sect_jiuyou", "core", "九幽魔宗真传绝典，万魂哀嚎化魔域，摄魂夺魄威慑八荒。"],
	["man_sig_jiuyou_03", "《九幽深渊魔帝经》", 17, "shadow", "sect_jiuyou", "grand", "九幽魔宗无上镇宗帝经，执掌九幽深渊本源，一念魔威吞天。"],

	# ==================== 上流十八宗专属传承 (54部, 18宗×3) ====================
	# 1. 玄黄古宗 (sect_xuanhuang)
	["man_up_xuanhuang_01", "《玄黄重岳锻骨功》", 6, "body", "sect_xuanhuang", "outer", "玄黄古宗外门锻骨真法，引厚土玄黄气淬炼筋骨如岳。"],
	["man_up_xuanhuang_02", "《玄黄神钟护体诀》", 9, "body", "sect_xuanhuang", "inner", "玄黄古宗内门绝学，周身凝结玄黄古钟虚影，万法难破。"],
	["man_up_xuanhuang_03", "《玄黄镇世不朽经》", 13, "body", "sect_xuanhuang", "grand", "玄黄古宗镇宗天阶大经，玄黄母气垂落，炼体御器俱臻化境。"],

	# 2. 太乙星宫 (sect_taiyi)
	["man_up_taiyi_01", "《太乙观星引灵诀》", 6, "arcane", "sect_taiyi", "outer", "太乙星宫入门星诀，夜引北斗星辉入脉，灵气澄澈精纯。"],
	["man_up_taiyi_02", "《周天星枢推演录》", 9, "arcane", "sect_taiyi", "inner", "太乙星宫内门秘典，以星象推演战机，星辰术法连绵不绝。"],
	["man_up_taiyi_03", "《太乙紫微星辰天经》", 13, "arcane", "sect_taiyi", "grand", "太乙星宫镇宫天经，召引诸天星斗垂落，星河倒卷镇乾坤。"],

	# 3. 龙门仙阁 (sect_longmen)
	["man_up_longmen_01", "《沧澜跃浪吐纳诀》", 6, "ice", "sect_longmen", "outer", "龙门仙阁外门水诀，借江海涛声吐纳灵元，气机连绵。"],
	["man_up_longmen_02", "《龙门化蛟潮汐经》", 9, "ice", "sect_longmen", "inner", "龙门仙阁内门核心功法，驭水兴浪化蛟龙虚影破阵摧坚。"],
	["man_up_longmen_03", "《九海龙门腾天真经》", 13, "ice", "sect_longmen", "grand", "龙门仙阁镇阁天阶秘典，鱼跃龙门化真龙，沧海重水压群雄。"],

	# 4. 丹霞赤阳宗 (sect_danxia)
	["man_up_danxia_01", "《赤阳朝霞炼气篇》", 6, "fire", "sect_danxia", "outer", "丹霞赤阳宗外门火诀，朝吞东来紫气赤霞，火元炽烈精纯。"],
	["man_up_danxia_02", "《丹霞九阳焚心经》", 9, "fire", "sect_danxia", "inner", "丹霞赤阳宗内门火法，凝九阳丹霞真火，攻伐炼丹两相宜。"],
	["man_up_danxia_03", "《大日丹霞照空天经》", 13, "fire", "sect_danxia", "grand", "丹霞赤阳宗镇宗大经，大日当空丹霞漫天，烈焰焚尽八荒邪祟。"],

	# 5. 玄阴月宫 (sect_xuanyin)
	["man_up_xuanyin_01", "《月华凝露寒玉功》", 6, "ice", "sect_xuanyin", "outer", "玄阴月宫外门功法，沐太阴清辉凝寒玉灵力，冰心澄明。"],
	["man_up_xuanyin_02", "《玄阴寒魄冰魂诀》", 9, "ice", "sect_xuanyin", "inner", "玄阴月宫内门寒功，凝太阴寒魄冻结敌修灵海与经脉。"],
	["man_up_xuanyin_03", "《太阴玄月凌霜天经》", 13, "ice", "sect_xuanyin", "grand", "玄阴月宫镇宫天阶大典，月落九霄冰封千里，冠绝北境。"],

	# 6. 万象天机阁 (sect_wanxiang)
	["man_up_wanxiang_01", "《奇门傀儡灵枢篇》", 6, "array", "sect_wanxiang", "outer", "万象天机阁入门秘录，以阵纹刻骨驱策机关灵傀助战。"],
	["man_up_wanxiang_02", "《万象八卦笼山阵》", 9, "array", "sect_wanxiang", "inner", "万象天机阁内门阵典，瞬息布下万象困杀大阵锁敌灵脉。"],
	["man_up_wanxiang_03", "《天机万象演世天经》", 13, "array", "sect_wanxiang", "grand", "万象天机阁镇阁天经，山河为棋盘、阵图镇万象，算尽天机。"],

	# 7. 天魔血刹殿 (sect_tianmo)
	["man_up_tianmo_01", "《血煞淬锋战诀》", 6, "shadow", "sect_tianmo", "outer", "天魔血刹殿入门杀法，以战意引血煞淬体，越战越狂。"],
	["man_up_tianmo_02", "《修罗血海斩魂经》", 9, "shadow", "sect_tianmo", "inner", "天魔血刹殿内门秘典，化血海修罗法相，刀剑俱带弑神血煞。"],
	["man_up_tianmo_03", "《天魔血刹灭世天经》", 13, "shadow", "sect_tianmo", "grand", "天魔血刹殿镇殿天阶魔典，以战养战、血海滔天，杀伐无双。"],

	# 8. 真武玄龟殿 (sect_zhenwu)
	["man_up_zhenwu_01", "《玄龟吐息固元功》", 6, "body", "sect_zhenwu", "outer", "真武玄龟殿外门心法，效法玄龟闭息绵长，气血浑厚延寿。"],
	["man_up_zhenwu_02", "《北极龟蛇合击经》", 9, "body", "sect_zhenwu", "inner", "真武玄龟殿内门真传，玄龟御守、腾蛇突袭，攻守一体无破绽。"],
	["man_up_zhenwu_03", "《真武荡魔玄极天经》", 13, "body", "sect_zhenwu", "grand", "真武玄龟殿镇殿天经，北极真武圣威加持，防御举世无双。"],

	# 9. 昆仑雪宫 (sect_kunlun)
	["man_up_kunlun_01", "《昆仑踏雪问剑诀》", 6, "ice", "sect_kunlun", "outer", "昆仑雪宫入门雪剑诀，剑风挟万山积雪寒气，轻灵凛冽。"],
	["man_up_kunlun_02", "《寒渊昆仑玉清经》", 9, "ice", "sect_kunlun", "inner", "昆仑雪宫内门圣典，引寒渊玄冰凝练剑意，冻结神魂识海。"],
	["man_up_kunlun_03", "《万山祖脉昆仑天经》", 13, "ice", "sect_kunlun", "grand", "昆仑雪宫镇宫天阶奇经，御万山雪域祖脉灵威，冰封苍穹。"],

	# 10. 青冥御风谷 (sect_qingming)
	["man_up_qingming_01", "《扶摇青风身法篇》", 5, "thunder", "sect_qingming", "outer", "青冥御风谷外门风诀，御风乘云而行，步法飘逸迅疾。"],
	["man_up_qingming_02", "《青冥风雷裂空诀》", 8, "thunder", "sect_qingming", "inner", "青冥御风谷内门绝学，风助雷势化罡风雷刃，千里瞬至。"],
	["man_up_qingming_03", "《九霄青冥罡风天经》", 12, "thunder", "sect_qingming", "grand", "青冥御风谷镇谷天经，执掌九天青冥罡风，身法天下莫及。"],

	# 11. 天道书院 (sect_tiandao)
	["man_up_tiandao_01", "《浩然养气儒修篇》", 5, "holy", "sect_tiandao", "outer", "天道书院入门儒道心法，诵经典养胸中一口浩然正气。"],
	["man_up_tiandao_02", "《春秋笔意镇魔录》", 8, "holy", "sect_tiandao", "inner", "天道书院内门真传，以文载道、落笔成阵，浩然剑气诛邪。"],
	["man_up_tiandao_03", "《天道圣贤言出法随经》", 12, "holy", "sect_tiandao", "grand", "天道书院镇院天经，以儒证仙、口含天宪，浩然正气压万魔。"],

	# 12. 神霄雷府 (sect_shenxiao)
	["man_up_shenxiao_01", "《神霄掌心五雷诀》", 5, "thunder", "sect_shenxiao", "outer", "神霄雷府外门雷法，掌生青白电弧，专破鬼魅邪障。"],
	["man_up_shenxiao_02", "《九霄玉清神雷经》", 8, "thunder", "sect_shenxiao", "inner", "神霄雷府内门正法，召引九霄劫雷洗脉攻伐，雷威赫赫。"],
	["man_up_shenxiao_03", "《神霄玉枢天雷帝录》", 12, "thunder", "sect_shenxiao", "grand", "神霄雷府镇府天经，执掌五雷正法本源，天劫之下雷威倍增。"],

	# 13. 药王神谷 (sect_yaowang)
	["man_up_yaowang_01", "《神农百草辨药诀》", 5, "alchemy", "sect_yaowang", "outer", "药王神谷入门医丹诀，通晓千草药性，温养脏腑祛百病。"],
	["man_up_yaowang_02", "《药王起死回春经》", 8, "alchemy", "sect_yaowang", "inner", "药王神谷内门丹经，以灵火炼药王神丹，重伤垂死亦可回春。"],
	["man_up_yaowang_03", "《太古药王长生天经》", 12, "alchemy", "sect_yaowang", "grand", "药王神谷镇谷天阶丹典，百草成兵、丹香千里，寿元绵长。"],

	# 14. 万兽山庄 (sect_wanshou)
	["man_up_wanshou_01", "《御灵唤兽通心诀》", 5, "wood", "sect_wanshou", "outer", "万兽山庄入门驭兽术，以神识契约山林异兽并肩作战。"],
	["man_up_wanshou_02", "《百兽啸林战阵经》", 8, "wood", "sect_wanshou", "inner", "万兽山庄内门秘典，引妖兽精魄共鸣，百兽奔腾踏碎敌阵。"],
	["man_up_wanshou_03", "《太古万兽御皇天经》", 12, "wood", "sect_wanshou", "grand", "万兽山庄镇庄天经，号令太古遗种异兽，兽皇威压震慑四野。"],

	# 15. 星河剑派 (sect_xinghe)
	["man_up_xinghe_01", "《银河落影基础剑》", 5, "sword", "sect_xinghe", "outer", "星河剑派外门剑诀，剑光点点如繁星闪烁，绵密难防。"],
	["man_up_xinghe_02", "《星河垂落九天剑》", 8, "sword", "sect_xinghe", "inner", "星河剑派内门绝剑，剑气如银河倒泻，连绵不绝斩断退路。"],
	["man_up_xinghe_03", "《无垠星河斩道天经》", 12, "sword", "sect_xinghe", "grand", "星河剑派镇派天经，以周天星河铸剑意，一剑斩断因果轮回。"],

	# 16. 焚天炎狱宗 (sect_fentian)
	["man_up_fentian_01", "《地火熔身淬骨诀》", 5, "fire", "sect_fentian", "outer", "焚天炎狱宗外门火体法，引火山地火煅烧筋骨，火毒不侵。"],
	["man_up_fentian_02", "《炎狱红莲焚灵经》", 8, "fire", "sect_fentian", "inner", "焚天炎狱宗内门秘法，唤地底炎狱业火灼烧敌修护体灵罡。"],
	["man_up_fentian_03", "《焚天熔炉炼界天经》", 12, "fire", "sect_fentian", "grand", "焚天炎狱宗镇宗天经，化天地为炎狱熔炉，焚山煮海炼化万物。"],

	# 17. 幽冥鬼宗 (sect_youming)
	["man_up_youming_01", "《幽冥引鬼聚阴篇》", 5, "shadow", "sect_youming", "outer", "幽冥鬼宗外门魂诀，夜聚幽冥阴气淬炼神识，御鬼探路。"],
	["man_up_youming_02", "《百鬼夜行炼魂幡经》", 8, "shadow", "sect_youming", "inner", "幽冥鬼宗内门真传，祭炼百鬼阴兵结阵出击，蚀魂夺魄。"],
	["man_up_youming_03", "《幽冥阴司判官天经》", 12, "shadow", "sect_youming", "grand", "幽冥鬼宗镇宗天经，执阴司生死簿道韵，万鬼朝拜威震幽冥。"],

	# 18. 灵木长生殿 (sect_lingmu)
	["man_up_lingmu_01", "《青木建木吐息篇》", 5, "wood", "sect_lingmu", "outer", "灵木长生殿外门木诀，吐纳古林草木精气，生机充沛。"],
	["man_up_lingmu_02", "《建木枯荣轮转经》", 8, "wood", "sect_lingmu", "inner", "灵木长生殿内门绝学，枯荣一念之间，疗伤控场无所不精。"],
	["man_up_lingmu_03", "《太古建木通天长生经》", 12, "wood", "sect_lingmu", "grand", "灵木长生殿镇殿天经，承太古建木遗脉，寿元悠远、木法通神。"],

	# ==================== 中流二十七派镇派真传 (27部, 27派×1) ====================
	["man_mid_canglan", "《沧澜怒涛剑经》", 9, "sword", "sect_canglan", "core", "沧澜剑阁镇阁地阶剑典，剑势如怒涛拍岸、层层叠浪。"],
	["man_mid_chiyang", "《赤阳焚空烈火经》", 9, "fire", "sect_chiyang", "core", "赤阳火宗镇宗地阶火法，赤阳烈焰刚猛暴烈，威震一州。"],
	["man_mid_bingshuang", "《千里冰封雪魄经》", 9, "ice", "sect_bingshuang", "core", "冰霜圣殿镇殿寒经，引千年寒冰灵脉冻结千里方圆。"],
	["man_mid_fenglei", "《风雷疾电破军诀》", 9, "thunder", "sect_fenglei", "core", "风雷堡镇堡真传，风助雷威、迅捷如电，破阵第一。"],
	["man_mid_qingmu", "《青木林海生灵经》", 9, "wood", "sect_qingmu", "core", "青木灵宗镇宗秘典，林海木灵共振，灵植木法相融。"],
	["man_mid_jingang", "《大金刚不动禅身经》", 9, "body", "sect_jingang", "core", "金刚寺镇寺炼体宝典，铜皮铁骨硬撼飞剑法宝不伤分毫。"],
	["man_mid_tianji", "《十步杀机天机阵经》", 9, "array", "sect_tianji", "core", "天机阵门镇门奇书，奇门八卦步步杀阵，阵法森严。"],
	["man_mid_lianhua", "《红莲业火凝丹真经》", 9, "alchemy", "sect_lianhua", "core", "红莲丹宗镇宗丹典，红莲业火提纯药液，成丹极品率大增。"],
	["man_mid_yingyue", "《影月无痕刺杀经》", 9, "shadow", "sect_yingyue", "core", "影月刺客盟核心暗杀秘典，遁入月影一击必杀，来去无踪。"],
	["man_mid_feihong", "《长虹贯日轻灵剑诀》", 8, "sword", "sect_feihong", "core", "飞虹剑派镇派剑诀，剑光化作七彩长虹贯日，轻灵诡变。"],
	["man_mid_lieyan", "《火山炎心爆烈诀》", 8, "fire", "sect_lieyan", "core", "烈焰谷镇谷火法，采火山赤岩精火入丹田，爆发惊人。"],
	["man_mid_hanbing", "《寒髓冰魄玄功》", 8, "ice", "sect_hanbing", "core", "寒冰门镇门秘传，冰髓淬体寒气逼人，专克火道劲敌。"],
	["man_mid_zidian", "《紫电青霜双绝剑录》", 8, "thunder", "sect_zidian", "core", "紫电宗镇宗绝学，紫电雷弧跳跃群伤，青霜剑光封喉。"],
	["man_mid_wanmu", "《万木森罗碧瘴诀》", 8, "wood", "sect_wanmu", "core", "万木林核心传承，催动古藤缠绕与碧灵毒雾困杀来敌。"],
	["man_mid_tiegu", "《百炼铁骨震山功》", 8, "body", "sect_tiegu", "core", "铁骨武宗镇宗横练秘法，外门入内劲，百炼成钢力拔山兮。"],
	["man_mid_bagua", "《先天八卦护山阵录》", 8, "array", "sect_bagua", "core", "八卦道观镇观阵书，推演吉凶八卦互换，护阵固若金汤。"],
	["man_mid_lingdan", "《百草灵鼎成丹录》", 8, "alchemy", "sect_lingdan", "core", "灵丹阁核心丹经，广纳天下灵草妙理，丹气滋养修为。"],
	["man_mid_xueying", "《化血影遁幽煞功》", 8, "shadow", "sect_xueying", "core", "血影教镇教诡法，血遁千里难寻踪迹，出手阴狠毒辣。"],
	["man_mid_qixing", "《七星连珠剑阵图》", 7, "sword", "sect_qixing", "core", "七星剑庄核心剑阵，七剑呼应如北斗连珠，威力倍增。"],
	["man_mid_zhurong", "《南明火符御焰诀》", 7, "fire", "sect_zhurong_branch", "core", "祝融火院镇院火符道法，绘南明离火符箓，焚阵破甲。"],
	["man_mid_xueyu", "《极北冰原雪煞功》", 7, "ice", "sect_xueyu", "core", "雪域寒宗核心传承，耐寒抗冻，召暴风雪刃席卷敌军。"],
	["man_mid_xunfeng", "《巽风万里传讯诀》", 7, "thunder", "sect_xunfeng", "core", "巽风堂核心风系秘术，御风侦查游斗，迅疾难测。"],
	["man_mid_baigu", "《百蛊噬灵秘毒录》", 7, "wood", "sect_baigu", "core", "百蛊山镇山蛊道真传，驱百虫炼金蚕蛊，毒功独步一方。"],
	["man_mid_manli", "《蛮荒开山巨斧诀》", 7, "body", "sect_manli", "core", "蛮力宗镇宗霸道体诀，力破千钧，巨斧重锤开山裂石。"],
	["man_mid_luopan", "《寻龙点穴风水秘图》", 7, "array", "sect_luopan", "core", "罗盘风水门镇门奇术，勘地脉寻古修遗府，阵借地利。"],
	["man_mid_cuiwei", "《翠微济世灵药经》", 7, "alchemy", "sect_cuiwei", "core", "翠微药堂核心医丹秘录，救死扶伤、温脉延年，丹道精纯。"],
	["man_mid_guiying", "《夜行鬼影匿踪诀》", 7, "shadow", "sect_guiying", "core", "鬼影门压箱底身法，夜色之下如鬼魅潜行，护卫奇袭两便。"],

	# ==================== 下流二十七派压箱秘传 (27部, 27派×1) ====================
	["man_down_baicao", "《百草甘露养元经》", 6, "alchemy", "sect_baicao", "inner", "百草仙堂压箱底灵药心法，采百草晨露温养丹田灵气。"],
	["man_down_feiyan", "《赤焰焚锋火符诀》", 6, "fire", "sect_feiyan", "inner", "赤焰分舵真传攻伐火符诀，火符凝锋兼顾炼体爆发。"],
	["man_down_shuangye", "《秋风霜叶萧索剑》", 5, "sword", "sect_shuangye", "inner", "霜叶剑派镇派剑法，剑意如秋霜落叶凋零生机。"],
	["man_down_bingquan", "《寒泉灵眼冰心诀》", 5, "ice", "sect_bingquan", "inner", "冰泉小筑守泉传承，借寒泉灵眼凝霜炼气，心如止水。"],
	["man_down_leiming", "《雷云引煞奔雷掌》", 5, "thunder", "sect_leiming", "inner", "雷鸣山庄镇庄雷法，借山庄雷云淬掌，一击雷鸣震耳。"],
	["man_down_qingten", "《青藤护山灵木诀》", 5, "wood", "sect_qingten", "inner", "青藤林院镇院木功，催生灵藤护山困敌，兼擅灵木培育。"],
	["man_down_shihun", "《磐石镇魂硬体功》", 5, "body", "sect_shihun", "inner", "石魂武馆压箱底炼体法，由武入道，筋骨沉凝如磐石。"],
	["man_down_qimen", "《奇门小迷聚灵阵》", 5, "array", "sect_qimen", "inner", "奇门小阁核心阵法，可布迷踪护商阵与聚灵小阵。"],
	["man_down_anxiang", "《暗香疏影迷魂诀》", 5, "shadow", "sect_anxiang", "inner", "暗香门秘传暗器迷香心法，花香藏锋、令人防不胜防。"],
	["man_down_yunhe", "《云鹤逍遥游仙诀》", 4, "arcane", "sect_yunhe", "inner", "云鹤观镇观清修法门，步履如鹤御云，神识空灵。"],
	["man_down_chishi", "《赤石地火铸器功》", 4, "fire", "sect_chishi", "inner", "赤石火窑镇窑心法，借地火余温炼气打铁，火力沉稳。"],
	["man_down_lushui", "《晨露凝水清心功》", 4, "ice", "sect_lushui", "inner", "露水阁核心水法，采天地晨露凝水元，温润护脉。"],
	["man_down_qingfeng", "《清风逐云轻身诀》", 4, "thunder", "sect_qingfeng", "inner", "清风武社压箱轻功，借清风提纵千里，灵动迅捷。"],
	["man_down_yaocao", "《百草培苗聚气术》", 4, "alchemy", "sect_yaocao", "inner", "药草坞散修合编药诀，育草聚气两不误，稳步筑基。"],
	["man_down_tiequan", "《十里铁拳破石功》", 4, "body", "sect_tiequan", "inner", "铁拳门镇门刚猛拳功，一双铁拳开碑裂石，气血旺盛。"],
	["man_down_yinsha", "《阴煞聚骨养鬼功》", 4, "shadow", "sect_yinsha", "inner", "阴煞洞秘传阴修功法，借荒冢煞气凝阴元，诡谲难缠。"],
	["man_down_lingfu", "《镇宅神行灵符录》", 4, "array", "sect_lingfu", "inner", "灵符斋压箱底制符心诀，精研镇宅、神行与护身灵符。"],
	["man_down_zhulin", "《翠竹听风七剑篇》", 4, "sword", "sect_zhulin", "inner", "竹林剑舍隐士合创剑诀，剑风拂竹潇洒自如，锋芒内敛。"],
	["man_down_qingshi", "《青石破锋外院剑》", 3, "sword", "sect_qingshi", "outer", "青石外院镇院剑诀，剑风刚正稳健，极宜外门弟子打牢根基。"],
	["man_down_heishui", "《黑水寒江断浪剑》", 3, "sword", "sect_heishui", "outer", "黑水剑派核心剑诀，剑势沉重阴冷如黑水暗流。"],
	["man_down_songfeng", "《古松听涛吐纳诀》", 2, "wood", "sect_songfeng", "outer", "松风观老道留世心法，坐看古松吐纳山风，延年益寿。"],
	["man_down_huoyan", "《火岩豪义烈刀诀》", 2, "fire", "sect_huoyan", "outer", "火岩寨镇寨刀火功，大开大合、炽烈刚猛，重义气血性。"],
	["man_down_shuangxi", "《霜溪水月静心诀》", 2, "ice", "sect_shuangxi", "outer", "霜溪院女修清修心法，临溪映月凝练冰水灵力。"],
	["man_down_fengsha", "《大漠避风护镖诀》", 2, "thunder", "sect_fengsha", "outer", "风沙帮压箱商道身法，穿沙避风、步法稳健。"],
	["man_down_dashi", "《采石搬山大力功》", 2, "body", "sect_dashi", "outer", "大石坊力修根基功，日搬青石锻筋骨，力大无穷。"],
	["man_down_caotang", "《草堂残篇悬壶诀》", 2, "alchemy", "sect_caotang", "outer", "草堂门半卷古医残篇，以草木灵气疗伤祛病。"],
	["man_down_yegu", "《野狐幻月诡步功》", 2, "shadow", "sect_yegu", "outer", "野狐禅院野修奇门身法，虚实莫测、奇思妙想。"],

	# ==================== 奇门异道与上古孤本 (15部) ====================
	["man_exotic_01", "《伏羲琴音镇魂曲》", 13, "holy", "", "core", "上古音律仙道孤本，七弦震荡涤尽心魔、崩碎敌修识海。"],
	["man_exotic_02", "《天机墨家神傀经》", 11, "array", "", "core", "失传墨家机关修仙奇书，以灵石核心驱动千丈战傀。"],
	["man_exotic_03", "《南华庄周梦蝶经》", 15, "arcane", "", "grand", "太古道门至高神魂帝经，梦中悟道千年、虚实轮转难测。"],
	["man_exotic_04", "《血神经·化血分身诀》", 14, "shadow", "", "core", "魔道禁忌秘经，滴血重生、化血煞分身袭杀四方。"],
	["man_exotic_05", "《太上丹书·九鼎金身》", 15, "alchemy", "", "grand", "丹体双修奇门帝典，以自身为丹炉熔炼九鼎不朽金身。"],
	["man_exotic_06", "《大荒蛮神战天诀》", 14, "body", "", "core", "蛮荒古部落战神遗篇，无灵根亦可燃血战苍天。"],
	["man_exotic_07", "《轩辕人道龙剑经》", 16, "sword", "", "grand", "上古人皇轩辕剑道遗典，聚九州民心气运化皇道金剑。"],
	["man_exotic_08", "《雷泽华胥御雷典》", 13, "thunder", "", "core", "雷泽古圣地遗落雷经，召九天紫电淬体化雷灵之躯。"],
	["man_exotic_09", "《涂山九尾天狐幻经》", 12, "wood", "", "core", "青丘涂山狐族秘传，魅惑心神、九尾化界，驭灵通玄。"],
	["man_exotic_10", "《归墟沧海吞天经》", 15, "ice", "", "grand", "东海归墟古修遗典，化丹田为归墟漩涡，纳百川灵气入海。"],
	["man_exotic_11", "《离火祝融炼器天书》", 12, "fire", "", "core", "上古炼器宗师遗留火经，以本命真火祭炼仙兵法宝威能暴增。"],
	["man_exotic_12", "《河洛八卦定运星图》", 14, "array", "", "core", "河图洛书推演天命奇经，布阵借星力改写一方风水气运。"],
	["man_exotic_13", "《十殿阎罗镇狱经》", 16, "shadow", "", "grand", "幽冥十殿失传帝经，开十重鬼门关镇压诸天恶灵。"],
	["man_exotic_14", "《青囊神医济世丹经》", 10, "alchemy", "", "inner", "古医圣青囊遗书，专治先天顽疾、丹毒淤积与道基暗伤。"],
	["man_exotic_15", "《太初鸿蒙剑道总纲》", 17, "sword", "", "grand", "鸿蒙初开剑意所化无上总纲，一剑生万法，一剑破万道。"],
]

static var _cached_manuals: Dictionary = {}


static func get_manuals() -> Dictionary:
	if not _cached_manuals.is_empty():
		return _cached_manuals
	var out: Dictionary = {}
	for i in range(SECT_SIGNATURE_SPECS.size()):
		var row: Array = SECT_SIGNATURE_SPECS[i]
		var mid := String(row[0])
		var mname := String(row[1])
		var tier := int(row[2])
		var school := String(row[3])
		var sect_id := String(row[4])
		var rank := String(row[5])
		var desc := String(row[6])
		var source_type := "ancient_cave" if sect_id.is_empty() else "sect"
		out[mid] = ManualCatalogData._build_manual(mid, mname, tier, school, source_type, sect_id, rank, desc, 500 + i)
	_cached_manuals = out
	return _cached_manuals
