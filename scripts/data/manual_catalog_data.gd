extends RefCounted
## 210部策划精选功法目录（150部宗门功法 + 60部上古遗迹失传功法，覆盖凡下~帝上 / grade_tier 0..17）

const PanguWitchManualsData := preload("res://scripts/data/pangu_witch_manuals_data.gd")

const SCHOOL_DAO: Dictionary = {
	"sword": "剑道", "body": "炼体", "fire": "丹鼎", "ice": "阵道",
	"thunder": "剑道", "wood": "驭兽", "shadow": "魂道", "holy": "阵道",
	"alchemy": "丹鼎", "array": "阵道", "arcane": "阵道",
}

const SCHOOL_TINT: Dictionary = {
	"sword": "#7dd3fc", "body": "#fbbf24", "fire": "#fb7185", "ice": "#67e8f9",
	"thunder": "#a78bfa", "wood": "#4ade80", "shadow": "#c084fc", "holy": "#fde047",
	"alchemy": "#34d399", "array": "#818cf8", "arcane": "#38bdf8",
}

const SCHOOL_TPL_VFX: Dictionary = {
	"sword": ["tpl_sword_slash", "tpl_blade_arc", "tpl_jianqi_thrust", "tpl_sword_rain"],
	"body": ["tpl_body_quake", "tpl_fist_shock"],
	"fire": ["tpl_fire_burst", "tpl_flame_wave"],
	"ice": ["tpl_ice_lance", "tpl_frost_nova", "tpl_water_surge", "tpl_mist_coil"],
	"thunder": ["tpl_thunder_strike", "tpl_lightning_arc", "tpl_wind_gale", "tpl_tempest_ring"],
	"wood": ["tpl_wood_vine", "tpl_venom_cloud", "tpl_lotus_bloom"],
	"shadow": ["tpl_shadow_claw", "tpl_blood_slash", "tpl_soul_wisp", "tpl_void_rift"],
	"holy": ["tpl_holy_beam", "tpl_qi_pulse"],
	"alchemy": ["tpl_pill_aura", "tpl_lotus_bloom"],
	"array": ["tpl_array_seal", "tpl_star_bolt"],
	"arcane": ["tpl_qi_pulse", "tpl_star_bolt", "tpl_wind_gale"],
}

const SCHOOL_MAN_VFX: Dictionary = {
	"sword": ["man_taixu_void", "man_tianjian_nine_swords", "man_qingyun_jade_sword"],
	"body": ["man_xuanhuang_bell", "man_zhenwu_tortoise", "man_wuliang_buddha"],
	"fire": ["man_danxia_sun", "man_hunyuan_chaos"],
	"ice": ["man_kunlun_frost", "man_longmen_tide", "man_xuanyin_moon"],
	"thunder": ["man_zixiao_tribulation", "man_qingming_wind"],
	"wood": ["man_yaochi_lotus", "man_butian_five_color"],
	"shadow": ["man_jiuyou_abyss", "man_tianmo_blood", "man_xuanyin_moon"],
	"holy": ["man_tiandao_seal", "man_wuliang_buddha", "man_xuanhuang_bell"],
	"alchemy": ["man_yaochi_lotus", "man_hunyuan_chaos"],
	"array": ["man_wanxiang_array", "man_taiyi_star", "man_butian_five_color"],
	"arcane": ["man_taixu_void", "man_taiyi_star", "man_tiandao_seal"],
}

# [id, name, grade_tier, school, sect_id, unlock_rank]
const SECT_SPECS: Array[Array] = [
	# Tier 0 凡下 (9)
	["man_fan_xia_01", "《松风引气诀》", 0, "sword", "sect_qingshi", "initiate"],
	["man_fan_xia_02", "《石磐筑基功》", 0, "body", "", "initiate"],
	["man_fan_xia_03", "《赤炭温鼎录》", 0, "fire", "", "initiate"],
	["man_fan_xia_04", "《寒泉吐纳术》", 0, "ice", "", "initiate"],
	["man_fan_xia_05", "《疾风导引篇》", 0, "thunder", "", "initiate"],
	["man_fan_xia_06", "《灵草培元诀》", 0, "wood", "sect_baicao", "initiate"],
	["man_fan_xia_07", "《夜影潜行功》", 0, "shadow", "sect_heishui", "initiate"],
	["man_fan_xia_08", "《净心诵经篇》", 0, "holy", "", "initiate"],
	["man_fan_xia_09", "《四象微阵诀》", 0, "array", "", "initiate"],

	# Tier 1 凡中 (9)
	["man_fan_zhong_01", "《青竹剑气篇》", 1, "sword", "sect_qingshi", "initiate"],
	["man_fan_zhong_02", "《铁衣硬气功》", 1, "body", "", "initiate"],
	["man_fan_zhong_03", "《微焰炼气诀》", 1, "fire", "", "initiate"],
	["man_fan_zhong_04", "《玉露凝霜术》", 1, "ice", "", "initiate"],
	["man_fan_zhong_05", "《惊蛰掌心雷》", 1, "thunder", "", "initiate"],
	["man_fan_zhong_06", "《青藤缠身功》", 1, "wood", "sect_baicao", "advanced"],
	["man_fan_zhong_07", "《幽烛养魂诀》", 1, "shadow", "sect_heishui", "advanced"],
	["man_fan_zhong_08", "《采药识百草》", 1, "alchemy", "sect_baicao", "initiate"],
	["man_fan_zhong_09", "《八卦小周天》", 1, "array", "", "advanced"],

	# Tier 2 凡上 (9)
	["man_fan_shang_01", "《流云十三剑》", 2, "sword", "sect_feiyan", "advanced"],
	["man_fan_shang_02", "《伏虎撼山拳》", 2, "body", "", "advanced"],
	["man_fan_shang_03", "《火鸦吐息法》", 2, "fire", "", "advanced"],
	["man_fan_shang_04", "《碧波踏浪诀》", 2, "ice", "", "advanced"],
	["man_fan_shang_05", "《追风逐电步》", 2, "thunder", "sect_feiyan", "outer"],
	["man_fan_shang_06", "《百花聚灵功》", 2, "wood", "sect_baicao", "outer"],
	["man_fan_shang_07", "《黑水玄阴指》", 2, "shadow", "sect_heishui", "outer"],
	["man_fan_shang_08", "《文火温丹诀》", 2, "alchemy", "sect_baicao", "outer"],
	["man_fan_shang_09", "《玄元归气篇》", 2, "arcane", "", "outer"],

	# Tier 3 黄下 (9)
	["man_huang_xia_01", "《断水快剑诀》", 3, "sword", "sect_qingshi", "outer"],
	["man_huang_xia_02", "《铜皮铁骨功》", 3, "body", "", "outer"],
	["man_huang_xia_03", "《赤阳掌烈诀》", 3, "fire", "", "outer"],
	["man_huang_xia_04", "《玄冰护脉术》", 3, "ice", "", "outer"],
	["man_huang_xia_05", "《五雷正法初解》", 3, "thunder", "", "outer"],
	["man_huang_xia_06", "《枯荣蕴灵诀》", 3, "wood", "sect_baicao", "inner"],
	["man_huang_xia_07", "《鬼影迷踪步》", 3, "shadow", "sect_heishui", "inner"],
	["man_huang_xia_08", "《慈光普照功》", 3, "holy", "", "outer"],
	["man_huang_xia_09", "《九宫聚灵阵》", 3, "array", "", "inner"],

	# Tier 4 黄中 (9)
	["man_huang_zhong_01", "《青冥七星剑》", 4, "sword", "sect_qingyun", "outer"],
	["man_huang_zhong_02", "《玄铁重锤功》", 4, "body", "", "inner"],
	["man_huang_zhong_03", "《焚风赤焰诀》", 4, "fire", "", "inner"],
	["man_huang_zhong_04", "《寒潭映月功》", 4, "ice", "", "inner"],
	["man_huang_zhong_05", "《奔雷裂空斩》", 4, "thunder", "", "inner"],
	["man_huang_zhong_06", "《灵木生息诀》", 4, "wood", "sect_baicao", "inner"],
	["man_huang_zhong_07", "《化血幽冥爪》", 4, "shadow", "sect_heishui", "inner"],
	["man_huang_zhong_08", "《聚宝凝丹录》", 4, "alchemy", "sect_baicao", "inner"],
	["man_huang_zhong_09", "《星辰引气诀》", 4, "arcane", "", "inner"],

	# Tier 5 黄上 (9)
	["man_huang_shang_01", "《飞燕回风剑》", 5, "sword", "sect_feiyan", "core"],
	["man_huang_shang_02", "《金刚罗汉身》", 5, "body", "", "core"],
	["man_huang_shang_03", "《炎阳锻魂诀》", 5, "fire", "", "core"],
	["man_huang_shang_04", "《沧海潮汐经》", 5, "ice", "", "core"],
	["man_huang_shang_05", "《天雷破邪录》", 5, "thunder", "", "core"],
	["man_huang_shang_06", "《万兽通灵诀》", 5, "wood", "sect_feiyan", "core"],
	["man_huang_shang_07", "《蚀骨冥风功》", 5, "shadow", "sect_heishui", "core"],
	["man_huang_shang_08", "《明王不动咒》", 5, "holy", "", "core"],
	["man_huang_shang_09", "《天罡北斗阵》", 5, "array", "", "core"],

	# Tier 6 玄下 (9)
	["man_xuan_xia_01", "《青云御剑真诀》", 6, "sword", "sect_qingyun", "initiate"],
	["man_xuan_xia_02", "《龙象镇狱体》", 6, "body", "sect_hunyuan", "initiate"],
	["man_xuan_xia_03", "《丹霞赤霄功》", 6, "fire", "", "initiate"],
	["man_xuan_xia_04", "《昆仑凝冰诀》", 6, "ice", "", "initiate"],
	["man_xuan_xia_05", "《紫霄神雷引》", 6, "thunder", "sect_zixiao", "initiate"],
	["man_xuan_xia_06", "《青帝长生经》", 6, "wood", "sect_baicao", "grand"],
	["man_xuan_xia_07", "《九幽摄魂大法》", 6, "shadow", "sect_heishui", "grand"],
	["man_xuan_xia_08", "《九品莲台诀》", 6, "alchemy", "sect_baicao", "grand"],
	["man_xuan_xia_09", "《太虚观星术》", 6, "arcane", "sect_taixu", "initiate"],

	# Tier 7 玄中 (9)
	["man_xuan_zhong_01", "《天剑问心录》", 7, "sword", "sect_tianjian", "advanced"],
	["man_xuan_zhong_02", "《真武玄龟甲》", 7, "body", "", "advanced"],
	["man_xuan_zhong_03", "《离火炼神诀》", 7, "fire", "", "advanced"],
	["man_xuan_zhong_04", "《太阴月华经》", 7, "ice", "", "advanced"],
	["man_xuan_zhong_05", "《风雷双翼功》", 7, "thunder", "sect_zixiao", "advanced"],
	["man_xuan_zhong_06", "《森罗万象诀》", 7, "wood", "", "advanced"],
	["man_xuan_zhong_07", "《天魔血煞经》", 7, "shadow", "", "advanced"],
	["man_xuan_zhong_08", "《玄黄镇气诀》", 7, "holy", "sect_hunyuan", "advanced"],
	["man_xuan_zhong_09", "《补天灵纹录》", 7, "array", "sect_butian", "advanced"],

	# Tier 8 玄上 (9)
	["man_xuan_shang_01", "《斩仙飞剑术》", 8, "sword", "sect_tianjian", "outer"],
	["man_xuan_shang_02", "《不灭金身诀》", 8, "body", "sect_hunyuan", "outer"],
	["man_xuan_shang_03", "《大日焚空经》", 8, "fire", "", "outer"],
	["man_xuan_shang_04", "《玄冥冻天诀》", 8, "ice", "", "outer"],
	["man_xuan_shang_05", "《九霄惊雷剑》", 8, "thunder", "sect_zixiao", "outer"],
	["man_xuan_shang_06", "《瑶池青莲诀》", 8, "alchemy", "sect_baicao", "outer"],
	["man_xuan_shang_07", "《万鬼朝宗录》", 8, "shadow", "sect_heishui", "outer"],
	["man_xuan_shang_08", "《无量光明经》", 8, "holy", "", "outer"],
	["man_xuan_shang_09", "《周天星斗阵》", 8, "array", "sect_butian", "outer"],

	# Tier 9 地下 (9)
	["man_di_xia_01", "《青云九剑图》", 9, "sword", "sect_qingyun", "outer"],
	["man_di_xia_02", "《玄武镇海功》", 9, "body", "", "outer"],
	["man_di_xia_03", "《朱雀浴火诀》", 9, "fire", "", "outer"],
	["man_di_xia_04", "《冰魄寒渊经》", 9, "ice", "", "outer"],
	["man_di_xia_05", "《神霄天雷典》", 9, "thunder", "sect_zixiao", "outer"],
	["man_di_xia_06", "《太乙青木经》", 9, "wood", "", "outer"],
	["man_di_xia_07", "《幽冥渡魂书》", 9, "shadow", "sect_heishui", "outer"],
	["man_di_xia_08", "《五色补天诀》", 9, "array", "sect_butian", "outer"],
	["man_di_xia_09", "《太虚隐遁录》", 9, "arcane", "sect_taixu", "outer"],

	# Tier 10 地中 (8)
	["man_di_zhong_01", "《太虚流光剑》", 10, "sword", "sect_taixu", "inner"],
	["man_di_zhong_02", "《混元一气身》", 10, "body", "sect_hunyuan", "inner"],
	["man_di_zhong_03", "《赤帝焚天诀》", 10, "fire", "", "inner"],
	["man_di_zhong_04", "《弱水三千经》", 10, "ice", "", "inner"],
	["man_di_zhong_05", "《太清御风录》", 10, "thunder", "", "inner"],
	["man_di_zhong_06", "《九转金丹经》", 10, "alchemy", "", "inner"],
	["man_di_zhong_07", "《修罗血海诀》", 10, "shadow", "", "inner"],
	["man_di_zhong_08", "《万象灵枢阵》", 10, "array", "sect_butian", "inner"],

	# Tier 11 地上 (8)
	["man_di_shang_01", "《天剑归元诀》", 11, "sword", "sect_tianjian", "inner"],
	["man_di_shang_02", "《古圣战体经》", 11, "body", "sect_hunyuan", "inner"],
	["man_di_shang_03", "《九阳真火典》", 11, "fire", "", "inner"],
	["man_di_shang_04", "《昆仑玉虚冰经》", 11, "ice", "", "inner"],
	["man_di_shang_05", "《紫霄劫雷录》", 11, "thunder", "sect_zixiao", "inner"],
	["man_di_shang_06", "《太上忘情诀》", 11, "holy", "", "inner"],
	["man_di_shang_07", "《天魔解体真经》", 11, "shadow", "", "inner"],
	["man_di_shang_08", "《太一星穹书》", 11, "arcane", "sect_taixu", "inner"],

	# Tier 12 天下 (8)
	["man_tian_xia_01", "《诛仙剑阵初解》", 12, "sword", "sect_tianjian", "core"],
	["man_tian_xia_02", "《玄黄母气锻身》", 12, "body", "sect_hunyuan", "core"],
	["man_tian_xia_03", "《太阳真火经》", 12, "fire", "", "core"],
	["man_tian_xia_04", "《北冥鲲海诀》", 12, "ice", "", "core"],
	["man_tian_xia_05", "《九天应元雷经》", 12, "thunder", "sect_zixiao", "core"],
	["man_tian_xia_06", "《瑶池玉露神丹》", 12, "alchemy", "", "core"],
	["man_tian_xia_07", "《阿鼻道三刀》", 12, "shadow", "", "core"],
	["man_tian_xia_08", "《混沌补天经》", 12, "array", "sect_butian", "core"],

	# Tier 13 天中 (8)
	["man_tian_zhong_01", "《九天剑意真解》", 13, "sword", "sect_tianjian", "core"],
	["man_tian_zhong_02", "《真武荡魔体》", 13, "body", "", "core"],
	["man_tian_zhong_03", "《丹霞破晓经》", 13, "fire", "", "core"],
	["man_tian_zhong_04", "《太阴素女经》", 13, "ice", "", "core"],
	["man_tian_zhong_05", "《青冥御风仙诀》", 13, "thunder", "", "core"],
	["man_tian_zhong_06", "《无量寿佛经》", 13, "holy", "", "core"],
	["man_tian_zhong_07", "《九幽冥帝录》", 13, "shadow", "", "core"],
	["man_tian_zhong_08", "《太虚演道图》", 13, "arcane", "sect_taixu", "core"],

	# Tier 14 天上 (8)
	["man_tian_shang_01", "《青云仙剑极意》", 14, "sword", "sect_qingyun", "core"],
	["man_tian_shang_02", "《龙门跃海圣体》", 14, "body", "", "core"],
	["man_tian_shang_03", "《炎帝焚天录》", 14, "fire", "", "core"],
	["man_tian_shang_04", "《广寒冰心玉经》", 14, "ice", "", "core"],
	["man_tian_shang_05", "《紫霄都天神雷》", 14, "thunder", "sect_zixiao", "core"],
	["man_tian_shang_06", "《造化青莲宝经》", 14, "wood", "", "core"],
	["man_tian_shang_07", "《天魔万象书》", 14, "shadow", "", "core"],
	["man_tian_shang_08", "《周天万象星阵》", 14, "array", "sect_butian", "core"],

	# Tier 15 帝下 (7)
	["man_di_p_xia_01", "《天剑九重天》", 15, "sword", "sect_tianjian", "grand"],
	["man_di_p_xia_02", "《玄黄帝钟经》", 15, "body", "sect_hunyuan", "grand"],
	["man_di_p_xia_03", "《大日如来炎经》", 15, "fire", "", "grand"],
	["man_di_p_xia_04", "《昆仑冰帝圣典》", 15, "ice", "", "grand"],
	["man_di_p_xia_05", "《紫霄帝劫雷书》", 15, "thunder", "sect_zixiao", "grand"],
	["man_di_p_xia_06", "《天道九封印》", 15, "holy", "", "grand"],
	["man_di_p_xia_07", "《太虚混沌剑典》", 15, "arcane", "sect_taixu", "grand"],

	# Tier 16 帝中 (7)
	["man_di_p_zhong_01", "《太虚无极剑经》", 16, "sword", "sect_taixu", "grand"],
	["man_di_p_zhong_02", "《真武大帝圣躯》", 16, "body", "", "grand"],
	["man_di_p_zhong_03", "《混沌造化丹经》", 16, "alchemy", "sect_hunyuan", "grand"],
	["man_di_p_zhong_04", "《太阴星母帝经》", 16, "ice", "", "grand"],
	["man_di_p_zhong_05", "《五色补天帝经》", 16, "array", "sect_butian", "grand"],
	["man_di_p_zhong_06", "《九幽天魔皇经》", 16, "shadow", "", "grand"],
	["man_di_p_zhong_07", "《无量禅宗帝典》", 16, "holy", "", "grand"],

	# Tier 17 帝上 (6)
	["man_di_p_shang_01", "《太虚天道剑经》", 17, "sword", "sect_taixu", "grand"],
	["man_di_p_shang_02", "《天剑万劫不灭》", 17, "sword", "sect_tianjian", "grand"],
	["man_di_p_shang_03", "《混元无极帝经》", 17, "arcane", "sect_hunyuan", "grand"],
	["man_di_p_shang_04", "《补天造化仙经》", 17, "array", "sect_butian", "grand"],
	["man_di_p_shang_05", "《紫霄太清雷帝经》", 17, "thunder", "sect_zixiao", "grand"],
	["man_di_p_shang_06", "《玄黄万法归宗经》", 17, "holy", "", "grand"],
]

# 60 Lost Ancient-Sect Manuals (source_type = "ancient_cave")
# [id, name, grade_tier, school, unlock_rank, ancient_sect_tag]
const ANCIENT_CAVE_SPECS: Array[Array] = [
	["man_cave_01", "《古剑门·残虹剑诀》", 4, "sword", "outer", "古剑门"],
	["man_cave_02", "《古剑门·断岳七剑》", 7, "sword", "inner", "古剑门"],
	["man_cave_03", "《古剑门·太古斩龙剑》", 10, "sword", "core", "古剑门"],
	["man_cave_04", "《古剑门·剑域万象经》", 13, "sword", "core", "古剑门"],
	["man_cave_05", "《古剑门·无上剑胎帝经》", 16, "sword", "grand", "古剑门"],
	["man_cave_06", "《古剑门·天外飞仙诀》", 14, "sword", "grand", "古剑门"],

	["man_cave_07", "《焚天谷·地火引气篇》", 4, "fire", "outer", "焚天谷"],
	["man_cave_08", "《焚天谷·赤莲焚身诀》", 7, "fire", "inner", "焚天谷"],
	["man_cave_09", "《焚天谷·九幽炎狱经》", 10, "fire", "core", "焚天谷"],
	["man_cave_10", "《焚天谷·金乌大日典》", 13, "fire", "core", "焚天谷"],
	["man_cave_11", "《焚天谷·红莲业火帝经》", 16, "fire", "grand", "焚天谷"],
	["man_cave_12", "《焚天谷·涅槃火凤诀》", 11, "fire", "core", "焚天谷"],

	["man_cave_13", "《玄冥殿·寒霜刺骨功》", 5, "ice", "outer", "玄冥殿"],
	["man_cave_14", "《玄冥殿·冰心照雪诀》", 8, "ice", "inner", "玄冥殿"],
	["man_cave_15", "《玄冥殿·万里冰川经》", 11, "ice", "core", "玄冥殿"],
	["man_cave_16", "《玄冥殿·太阴玄冰典》", 14, "ice", "grand", "玄冥殿"],
	["man_cave_17", "《玄冥殿·永冻归墟帝经》", 17, "ice", "grand", "玄冥殿"],
	["man_cave_18", "《玄冥殿·寒渊重水诀》", 9, "ice", "inner", "玄冥殿"],

	["man_cave_19", "《神霄宗·引雷筑基诀》", 5, "thunder", "outer", "神霄宗"],
	["man_cave_20", "《神霄宗·青霄雷剑录》", 8, "thunder", "inner", "神霄宗"],
	["man_cave_21", "《神霄宗·五雷正法天书》", 11, "thunder", "core", "神霄宗"],
	["man_cave_22", "《神霄宗·太乙神雷仙经》", 14, "thunder", "grand", "神霄宗"],
	["man_cave_23", "《神霄宗·混沌劫雷帝经》", 17, "thunder", "grand", "神霄宗"],
	["man_cave_24", "《神霄宗·风雷翼动诀》", 9, "thunder", "inner", "神霄宗"],

	["man_cave_25", "《百草仙宗·青木吐纳录》", 4, "alchemy", "outer", "百草仙宗"],
	["man_cave_26", "《百草仙宗·九品药王诀》", 7, "alchemy", "inner", "百草仙宗"],
	["man_cave_27", "《百草仙宗·长生神木经》", 10, "wood", "core", "百草仙宗"],
	["man_cave_28", "《百草仙宗·瑶池仙丹典》", 13, "alchemy", "core", "百草仙宗"],
	["man_cave_29", "《百草仙宗·造化神农帝经》", 16, "alchemy", "grand", "百草仙宗"],
	["man_cave_30", "《百草仙宗·万毒化灵诀》", 11, "wood", "core", "百草仙宗"],

	["man_cave_31", "《太古体宗·霸王举鼎功》", 5, "body", "outer", "太古体宗"],
	["man_cave_32", "《太古体宗·象甲金刚诀》", 8, "body", "inner", "太古体宗"],
	["man_cave_33", "《太古体宗·九转玄功初篇》", 11, "body", "core", "太古体宗"],
	["man_cave_34", "《太古体宗·不灭战皇经》", 14, "body", "grand", "太古体宗"],
	["man_cave_35", "《太古体宗·太古神魔躯》", 17, "body", "grand", "太古体宗"],
	["man_cave_36", "《太古体宗·搬山填海诀》", 9, "body", "inner", "太古体宗"],

	["man_cave_37", "《万象阵宗·奇门遁甲录》", 5, "array", "outer", "万象阵宗"],
	["man_cave_38", "《万象阵宗·两仪微尘阵》", 8, "array", "inner", "万象阵宗"],
	["man_cave_39", "《万象阵宗·河图洛书阵经》", 11, "array", "core", "万象阵宗"],
	["man_cave_40", "《万象阵宗·十绝诛仙阵典》", 14, "array", "grand", "万象阵宗"],
	["man_cave_41", "《万象阵宗·天地万象帝图》", 16, "array", "grand", "万象阵宗"],
	["man_cave_42", "《万象阵宗·缩地成寸阵》", 9, "array", "inner", "万象阵宗"],

	["man_cave_43", "《幽冥鬼宗·聚阴养魂诀》", 5, "shadow", "outer", "幽冥鬼宗"],
	["man_cave_44", "《幽冥鬼宗·黄泉引渡经》", 8, "shadow", "inner", "幽冥鬼宗"],
	["man_cave_45", "《幽冥鬼宗·百鬼夜行图》", 11, "shadow", "core", "幽冥鬼宗"],
	["man_cave_46", "《幽冥鬼宗·修罗灭魂典》", 14, "shadow", "grand", "幽冥鬼宗"],
	["man_cave_47", "《幽冥鬼宗·酆都帝君经》", 17, "shadow", "grand", "幽冥鬼宗"],
	["man_cave_48", "《幽冥鬼宗·血煞凝兵诀》", 9, "shadow", "inner", "幽冥鬼宗"],

	["man_cave_49", "《紫微星宫·星辉引气诀》", 6, "arcane", "outer", "紫微星宫"],
	["man_cave_50", "《紫微星宫·七星剑阵录》", 9, "arcane", "inner", "紫微星宫"],
	["man_cave_51", "《紫微星宫·周天星辰经》", 12, "arcane", "core", "紫微星宫"],
	["man_cave_52", "《紫微星宫·紫微帝星典》", 15, "arcane", "grand", "紫微星宫"],
	["man_cave_53", "《紫微星宫·诸天星斗帝经》", 17, "arcane", "grand", "紫微星宫"],
	["man_cave_54", "《紫微星宫·星河遁空术》", 10, "arcane", "core", "紫微星宫"],

	["man_cave_55", "《长生道院·太上感应篇》", 6, "holy", "outer", "长生道院"],
	["man_cave_56", "《长生道院·大日光明经》", 9, "holy", "inner", "长生道院"],
	["man_cave_57", "《长生道院·无上功德典》", 12, "holy", "core", "长生道院"],
	["man_cave_58", "《长生道院·天道敕令书》", 15, "holy", "grand", "长生道院"],
	["man_cave_59", "《长生道院·仙道长生帝经》", 17, "holy", "grand", "长生道院"],
	["man_cave_60", "《长生道院·净世莲华诀》", 10, "holy", "core", "长生道院"],
]

static var _cached_manuals: Dictionary = {}

static func _pick_vfx(school: String, tier: int, idx: int) -> String:
	if tier <= 8:
		var pool: Array = SCHOOL_TPL_VFX.get(school, ["tpl_qi_pulse"])
		return String(pool[idx % pool.size()])
	var man_pool: Array = SCHOOL_MAN_VFX.get(school, ["man_tiandao_seal"])
	return String(man_pool[idx % man_pool.size()])

static func _build_manual(mid: String, mname: String, tier: int, school: String, source_type: String, sect_id: String, unlock_rank: String, desc: String, idx: int) -> Dictionary:
	var t := clampi(tier, 0, 17)
	var b: Dictionary = PanguWitchManualsData.TIER_BOUNDS[t]
	var frac := float((idx * 29 + t * 17) % 100) / 99.0
	var qi_m := PanguWitchManualsData._clamp_val(lerpf(float(b["qi"][0]), float(b["qi"][1]), frac), 0.5, 2.15)
	var hp_m := PanguWitchManualsData._clamp_val(lerpf(float(b["hp"][0]), float(b["hp"][1]), frac), 1.0, 1.65)
	var mp_m := PanguWitchManualsData._clamp_val(lerpf(float(b["mp"][0]), float(b["mp"][1]), frac), 1.0, 1.80)
	var atk_m := PanguWitchManualsData._clamp_val(lerpf(float(b["atk"][0]), float(b["atk"][1]), frac), 1.0, 1.55)
	var price_ss := int(lerpf(float(b["price"][0]), float(b["price"][1]), frac))
	var vfx_id := _pick_vfx(school, t, idx)
	var vfx_scale := 0.95 + float(t) * 0.02
	return {
		"id": mid,
		"name": mname,
		"grade": PanguWitchManualsData.GRADE_LABELS[t],
		"grade_tier": t,
		"grade_rank": int(t / 3),
		"school": school,
		"witch_id": "",
		"vfx_id": vfx_id,
		"vfx_tint": String(SCHOOL_TINT.get(school, "#7dd3fc")),
		"vfx_scale": snappedf(vfx_scale, 0.05),
		"source_type": source_type,
		"sect_id": sect_id,
		"unlock_rank": unlock_rank,
		"is_body_temper": school == "body",
		"dao": String(SCHOOL_DAO.get(school, "阵道")),
		"desc": desc,
		"qi_mult": qi_m,
		"hp_mult": hp_m,
		"mp_mult": mp_m,
		"atk_mult": atk_m,
		"price": {"spirit_stone": price_ss},
	}

static func get_manuals() -> Dictionary:
	if not _cached_manuals.is_empty():
		return _cached_manuals
	var out: Dictionary = {}
	for i in range(SECT_SPECS.size()):
		var row: Array = SECT_SPECS[i]
		var mid := String(row[0])
		var mname := String(row[1])
		var tier := int(row[2])
		var school := String(row[3])
		var sect_id := String(row[4])
		var rank := String(row[5])
		var desc := "%s秘传功法，位列%s。" % [String(SCHOOL_DAO.get(school, "仙道")), PanguWitchManualsData.GRADE_LABELS[clampi(tier, 0, 17)]]
		out[mid] = _build_manual(mid, mname, tier, school, "sect", sect_id, rank, desc, i)
	for j in range(ANCIENT_CAVE_SPECS.size()):
		var row: Array = ANCIENT_CAVE_SPECS[j]
		var mid := String(row[0])
		var mname := String(row[1])
		var tier := int(row[2])
		var school := String(row[3])
		var rank := String(row[4])
		var ancient_sect := String(row[5])
		var desc := "上古失传宗门【%s】遗落洞府秘典，威力绝伦。" % ancient_sect
		out[mid] = _build_manual(mid, mname, tier, school, "ancient_cave", "", rank, desc, 200 + j)
	_cached_manuals = out
	return _cached_manuals
