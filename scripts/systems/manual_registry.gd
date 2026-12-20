class_name ManualRegistry
extends RefCounted
## 统一功法注册表：合并 33 部传承功法 + 42 部盘古/祖巫功法 + 210 部精选目录 + 150 部各宗镇宗绝学/奇门孤本 + 按 world_seed 确定性生成的 72 部小宗功法（总计 507+ 部）。

const ProdigyData := preload("res://scripts/data/prodigy_data.gd")
const PanguWitchManualsData := preload("res://scripts/data/pangu_witch_manuals_data.gd")
const ManualCatalogData := preload("res://scripts/data/manual_catalog_data.gd")
const SectSignatureManualsData := preload("res://scripts/data/sect_signature_manuals_data.gd")

const PROC_MANUAL_COUNT: int = 72
const PROC_SCHOOLS: Array[String] = ["sword", "body", "fire", "ice", "thunder", "wood", "shadow", "holy", "alchemy", "array", "arcane"]
const PROC_PREFIXES: Array[String] = [
	"青溪", "赤岩", "白露", "黑风", "翠竹", "紫云", "金石", "寒潭", "飞瀑", "落霞", "松涛", "幽兰",
	"惊雷", "烈阳", "清霜", "灵泉", "古藤", "玄月", "星火", "厚土", "流风", "碧落", "残月", "苍梧",
]
const PROC_CORES: Array[String] = [
	"吐纳", "引气", "御剑", "锻骨", "焚心", "凝霜", "奔雷", "长青", "潜影", "净灵", "蕴丹", "布阵",
	"化虹", "镇岳", "听风", "观星", "聚灵", "养神",
]
const PROC_SUFFIXES: Array[String] = ["诀", "功", "篇", "录", "术", "经"]
const PROC_RANKS: Array[String] = ["initiate", "advanced", "outer", "inner", "core", "grand"]

static var _curated_cache: Dictionary = {}
static var _seed_cache: Dictionary = {}

const TIER_CAPS: Array[Array] = [
	[2, 1.35, 1.15, 1.20, 1.15],
	[5, 1.75, 1.30, 1.38, 1.30],
	[8, 2.35, 1.50, 1.65, 1.55],
	[11, 3.20, 1.80, 2.05, 1.90],
	[14, 4.60, 2.20, 2.60, 2.40],
	[99, 7.20, 2.80, 3.40, 3.20],
]

static func _enforce_caps(m: Dictionary) -> Dictionary:
	var out := m.duplicate(true)
	var tier := int(out.get("grade_tier", 0))
	var caps: Array = TIER_CAPS[TIER_CAPS.size() - 1]
	for row in TIER_CAPS:
		if tier <= int(row[0]):
			caps = row
			break
	var qi_floor: float = 1.0
	var atk_floor: float = 1.0
	if tier >= 15:
		qi_floor = 5.00
		atk_floor = 2.55
	elif tier >= 12:
		qi_floor = 3.40
		atk_floor = 1.95
	elif tier >= 9:
		qi_floor = 2.40
		atk_floor = 1.55
	out["qi_mult"] = clampf(maxf(float(out.get("qi_mult", 1.0)), qi_floor), 0.5, float(caps[1]))
	out["hp_mult"] = minf(float(out.get("hp_mult", 1.0)), float(caps[2]))
	out["mp_mult"] = minf(float(out.get("mp_mult", 1.0)), float(caps[3]))
	out["atk_mult"] = clampf(maxf(float(out.get("atk_mult", 1.0)), atk_floor), 0.5, float(caps[4]))
	return out

static func get_curated_manuals() -> Dictionary:
	if not _curated_cache.is_empty():
		return _curated_cache
	var merged: Dictionary = {}
	for mid in ProdigyData.MANUALS.keys():
		merged[mid] = _enforce_caps(ProdigyData.MANUALS[mid])
	var pw := PanguWitchManualsData.get_manuals()
	for mid in pw.keys():
		merged[mid] = _enforce_caps(pw[mid])
	var cat := ManualCatalogData.get_manuals()
	for mid in cat.keys():
		merged[mid] = _enforce_caps(cat[mid])
	var sig := SectSignatureManualsData.get_manuals()
	for mid in sig.keys():
		merged[mid] = _enforce_caps(sig[mid])
	_curated_cache = merged
	return _curated_cache

static func get_procedural_manuals(world_seed: int = 0) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("wangu_proc_manuals_%d" % world_seed)
	var out: Dictionary = {}
	var used_names: Dictionary = {}
	var seed_tag := absi(world_seed) % 100000
	for i in range(PROC_MANUAL_COUNT):
		var tier := (9 + ((i - 60) % 6)) if i >= 60 else (i % 9) # 0..8 (凡下..玄上), i>=60 -> 9..14 (地下..天上)
		var school := PROC_SCHOOLS[rng.randi() % PROC_SCHOOLS.size()]
		var rank := PROC_RANKS[clampi(int(tier * 6 / 9), 0, PROC_RANKS.size() - 1)]
		var mname := ""
		for _attempt in range(12):
			var p := PROC_PREFIXES[rng.randi() % PROC_PREFIXES.size()]
			var c := PROC_CORES[rng.randi() % PROC_CORES.size()]
			var s := PROC_SUFFIXES[rng.randi() % PROC_SUFFIXES.size()]
			var cand := "《%s%s%s》" % [p, c, s]
			if not used_names.has(cand):
				mname = cand
				used_names[cand] = true
				break
		if mname.is_empty():
			mname = "《%s%s%s·%d》" % [PROC_PREFIXES[i % PROC_PREFIXES.size()], PROC_CORES[i % PROC_CORES.size()], PROC_SUFFIXES[i % PROC_SUFFIXES.size()], i + 1]
		var b: Dictionary = PanguWitchManualsData.TIER_BOUNDS[tier]
		var qi_m := PanguWitchManualsData._clamp_val(rng.randf_range(float(b["qi"][0]), float(b["qi"][1])), 0.5, 2.15)
		var hp_m := PanguWitchManualsData._clamp_val(rng.randf_range(float(b["hp"][0]), float(b["hp"][1])), 1.0, 1.65)
		var mp_m := PanguWitchManualsData._clamp_val(rng.randf_range(float(b["mp"][0]), float(b["mp"][1])), 1.0, 1.80)
		var atk_m := PanguWitchManualsData._clamp_val(rng.randf_range(float(b["atk"][0]), float(b["atk"][1])), 1.0, 1.55)
		var price_ss := rng.randi_range(int(b["price"][0]), int(b["price"][1]))
		var tpl_pool: Array = ManualCatalogData.SCHOOL_TPL_VFX.get(school, ["tpl_qi_pulse"])
		var vfx_id := String(tpl_pool[rng.randi() % tpl_pool.size()])
		var mid := "man_proc_%d_%03d" % [seed_tag, i]
		out[mid] = _enforce_caps({
			"id": mid,
			"name": mname,
			"grade": PanguWitchManualsData.GRADE_LABELS[tier],
			"grade_tier": tier,
			"grade_rank": int(tier / 3),
			"school": school,
			"witch_id": "",
			"vfx_id": vfx_id,
			"vfx_tint": String(ManualCatalogData.SCHOOL_TINT.get(school, "#7dd3fc")),
			"vfx_scale": snappedf(0.95 + float(tier) * 0.02, 0.05),
			"source_type": "procedural",
			"sect_id": "",
			"unlock_rank": rank,
			"is_body_temper": school == "body",
			"dao": String(ManualCatalogData.SCHOOL_DAO.get(school, "阵道")),
			"desc": "散修小宗门流派传承，位列%s。" % PanguWitchManualsData.GRADE_LABELS[tier],
			"qi_mult": qi_m,
			"hp_mult": hp_m,
			"mp_mult": mp_m,
			"atk_mult": atk_m,
			"price": {"spirit_stone": price_ss},
		})
	return out

static func get_all_manuals(world_seed: int = 0) -> Dictionary:
	if _seed_cache.has(world_seed):
		return _seed_cache[world_seed]
	if _seed_cache.size() > 12:
		_seed_cache.clear()
	var combined := get_curated_manuals().duplicate()
	var proc := get_procedural_manuals(world_seed)
	for mid in proc.keys():
		combined[mid] = proc[mid]
	_seed_cache[world_seed] = combined
	return combined

static func get_manual(id: String, world_seed: int = 0) -> Dictionary:
	var all := get_all_manuals(world_seed)
	return all.get(id, {})

static func get_manuals_by_tier_range(min_t: int, max_t: int, world_seed: int = 0) -> Array[Dictionary]:
	var all := get_all_manuals(world_seed)
	var out: Array[Dictionary] = []
	for mid in all.keys():
		var m: Dictionary = all[mid]
		var t := int(m.get("grade_tier", 0))
		if t >= min_t and t <= max_t:
			out.append(m)
	return out

static func get_ancient_cave_manuals(world_seed: int = 0) -> Array[Dictionary]:
	var all := get_all_manuals(world_seed)
	var out: Array[Dictionary] = []
	for mid in all.keys():
		var m: Dictionary = all[mid]
		if String(m.get("source_type", "")) == "ancient_cave":
			out.append(m)
	return out

static func get_manuals_for_sect(sect_id: String, world_seed: int = 0) -> Array[Dictionary]:
	if sect_id.is_empty():
		return []
	var all := get_all_manuals(world_seed)
	var out: Array[Dictionary] = []
	for mid in all.keys():
		var m: Dictionary = all[mid]
		if String(m.get("sect_id", "")) == sect_id:
			out.append(m)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("grade_tier", 0)) > int(b.get("grade_tier", 0))
	)
	return out

static func get_manual_price(id: String, world_seed: int = 0) -> Dictionary:
	if ProdigyData.MANUALS.has(id):
		return ProdigyData.get_manual_price(id)
	var m := get_manual(id, world_seed)
	if m.is_empty():
		return {}
	return m.get("price", {"spirit_stone": 100})
