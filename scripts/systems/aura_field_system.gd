extends RefCounted
class_name AuraFieldSystem
## Sparse tile aura field calculation, gathering-eye suction, and core grade evaluation.

const GATHERING_EYES: Array[String] = [
	"spirit_array",
	"cave_meditation_room",
	"immortal_abode",
]

const AURA_BUILDINGS: Dictionary = {
	"herb_garden": {"aura": 25.0, "elem": "wood", "tag": "灵药园圃"},
	"yao_tree": {"aura": 35.0, "elem": "wood", "tag": "古妖灵树"},
	"immortal_herb_terrace": {"aura": 40.0, "elem": "wood", "tag": "仙草灵台"},
	"spirit_vein_mine": {"aura": 45.0, "elem": "earth", "tag": "灵脉矿脉"},
}

const TERRAIN_AURA: Dictionary = {
	"vein": {"aura": 85.0, "elem": "earth", "tag": "灵脉泉眼"},
	"water": {"aura": 30.0, "elem": "water", "tag": "灵泉水脉"},
	"peak": {"aura": 40.0, "elem": "metal", "tag": "峻峰罡气"},
	"blood": {"aura": 25.0, "elem": "fire", "tag": "血煞余韵"},
	"ghost": {"aura": 25.0, "elem": "water", "tag": "幽冥阴气"},
}

const CORE_GRADES: Array[Dictionary] = [
	{"min_score": 90.0, "grade": 1, "label": "一品混沌金丹", "power_mult": 1.60},
	{"min_score": 80.0, "grade": 2, "label": "二品紫府金丹", "power_mult": 1.50},
	{"min_score": 70.0, "grade": 3, "label": "三品无瑕金丹", "power_mult": 1.42},
	{"min_score": 60.0, "grade": 4, "label": "四品玄灵金丹", "power_mult": 1.34},
	{"min_score": 50.0, "grade": 5, "label": "五品中正金丹", "power_mult": 1.26},
	{"min_score": 40.0, "grade": 6, "label": "六品青元金丹", "power_mult": 1.18},
	{"min_score": 30.0, "grade": 7, "label": "七品凡品金丹", "power_mult": 1.12},
	{"min_score": 20.0, "grade": 8, "label": "八品驳杂金丹", "power_mult": 1.06},
	{"min_score": 0.0, "grade": 9, "label": "九品杂丹", "power_mult": 1.00},
]

static func _add_cell_aura(field: Dictionary, pos: Vector2i, delta: float, elem: String, tag: String) -> void:
	if delta <= 0.0:
		return
	var cell: Dictionary = field.get(pos, {"aura": 0.0, "elem": "", "source_tag": ""})
	var cur_aura: float = float(cell.get("aura", 0.0))
	cell["aura"] = minf(300.0, cur_aura + delta)
	if String(cell.get("elem", "")).is_empty() and not elem.is_empty():
		cell["elem"] = elem
	if String(cell.get("source_tag", "")).is_empty() and not tag.is_empty():
		cell["source_tag"] = tag
	field[pos] = cell

static func rebuild_field(buildings: Array, tile_sampler: Callable, roads: Dictionary) -> Dictionary:
	var field: Dictionary = {}
	var seeded_terrain: Dictionary = {}
	var eye_positions: Dictionary = {}
	var sampler_ok: bool = tile_sampler.is_valid()

	for b_raw in buildings:
		if not (b_raw is Dictionary):
			continue
		var b: Dictionary = b_raw
		if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
			continue
		var bid: String = String(b.get("id", ""))
		var bpos: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var belem: String = String(b.get("elem", "earth"))

		if bid in GATHERING_EYES:
			eye_positions[bpos] = b
			if not field.has(bpos):
				field[bpos] = {"aura": 10.0, "elem": belem, "source_tag": "聚灵阵眼"}

		if AURA_BUILDINGS.has(bid):
			var bcfg: Dictionary = AURA_BUILDINGS[bid]
			var lvl: int = maxi(1, int(b.get("level", 1)))
			var b_aura: float = float(bcfg.get("aura", 25.0)) + float(lvl - 1) * 4.0
			_add_cell_aura(field, bpos, b_aura, String(bcfg.get("elem", belem)), String(bcfg.get("tag", "灵气建筑")))

		for dy in range(-4, 5):
			for dx in range(-4, 5):
				if dx * dx + dy * dy > 16:
					continue
				var tp: Vector2i = bpos + Vector2i(dx, dy)
				if not seeded_terrain.has(tp):
					seeded_terrain[tp] = true
					if sampler_ok:
						var tid: String = String(tile_sampler.call(tp))
						if TERRAIN_AURA.has(tid):
							var tcfg: Dictionary = TERRAIN_AURA[tid]
							_add_cell_aura(field, tp, float(tcfg.get("aura", 0.0)), String(tcfg.get("elem", "")), String(tcfg.get("tag", "")))
					if roads.has(tp):
						var rd_raw: Variant = roads[tp]
						if rd_raw is Dictionary and not bool((rd_raw as Dictionary).get("under_construction", false)):
							_add_cell_aura(field, tp, 4.0, "", "灵路导引")

	for epos_v in eye_positions.keys():
		var epos: Vector2i = epos_v
		var gathered: float = 0.0
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				if dx == 0 and dy == 0:
					continue
				if dx * dx + dy * dy > 16:
					continue
				var np: Vector2i = epos + Vector2i(dx, dy)
				if eye_positions.has(np) or not field.has(np):
					continue
				var ncell: Dictionary = field[np]
				var cur_a: float = float(ncell.get("aura", 0.0))
				if cur_a <= 0.0:
					continue
				var drawn: float = cur_a * 0.15
				ncell["aura"] = maxf(0.0, cur_a - drawn)
				field[np] = ncell
				gathered += drawn

		var ecell: Dictionary = field.get(epos, {"aura": 0.0, "elem": "earth", "source_tag": "聚灵阵眼"})
		var eye_aura: float = float(ecell.get("aura", 0.0)) + gathered * 1.30
		ecell["aura"] = minf(300.0, eye_aura)
		ecell["source_tag"] = "聚灵阵眼"
		field[epos] = ecell

	return field

static func sample_aura(field: Dictionary, pos: Vector2i) -> Dictionary:
	if field.has(pos):
		var cell: Variant = field[pos]
		if cell is Dictionary:
			return (cell as Dictionary).duplicate()
	return {"aura": 0.0, "elem": "", "source_tag": "荒芜之地"}

static func evaluate_core_grade(aura_val: float, dao_heart: float, root_id: String) -> Dictionary:
	var aura_score: float = clampf(aura_val / 3.0, 0.0, 100.0) * 0.50
	var heart_score: float = clampf(dao_heart, 0.0, 100.0) * 0.30
	var root_score: float = 0.0
	match root_id:
		"heaven", "mutant":
			root_score = 20.0
		"dual", "none_body":
			root_score = 14.0
		"five":
			root_score = 8.0
		"hidden_wisp":
			root_score = 4.0
		_:
			root_score = 0.0

	var total_score: float = aura_score + heart_score + root_score
	for cfg in CORE_GRADES:
		if total_score >= float(cfg.get("min_score", 0.0)):
			return {
				"grade": int(cfg.get("grade", 9)),
				"label": String(cfg.get("label", "九品杂丹")),
				"power_mult": float(cfg.get("power_mult", 1.00)),
			}
	return {"grade": 9, "label": "九品杂丹", "power_mult": 1.00}
