extends RefCounted
## Evaluates five-element generating cycle (木->火->土->金->水->木) adjacency
## bonuses across placed sect buildings.

const BuildingData := preload("res://scripts/data/building_data.gd")

const GENERATES: Dictionary = {
	"木": "火",
	"火": "土",
	"土": "金",
	"金": "水",
	"水": "木",
}

const LINK_TEXTS: Dictionary = {
	"木->火": "木生火 · 薪火丹炉 (+25%)",
	"火->土": "火生土 · 劫火淬躯 (+20%)",
	"土->金": "土生金 · 厚土蕴剑 (+25%)",
	"金->水": "金生水 · 庚金聚灵 (+25%)",
	"水->木": "水生木 · 灵泉润林 (+30%)",
}

const LINK_BONUSES: Dictionary = {
	"木->火": 0.25,
	"火->土": 0.20,
	"土->金": 0.25,
	"金->水": 0.25,
	"水->木": 0.30,
}

static func evaluate(buildings: Array, radius: int = 2) -> Dictionary:
	var links: Array[Dictionary] = []
	var building_bonuses: Dictionary = {}
	var seen_pairs: Dictionary = {}

	for b in buildings:
		building_bonuses[b.uid] = 0.0

	for i in range(buildings.size()):
		var a: Dictionary = buildings[i]
		if bool(a.get("under_construction", false)) and not bool(a.get("upgrade_in_progress", false)):
			continue
		var elem_a: String = a.get("elem", "")
		if elem_a == "" or elem_a == "阴煞":
			continue
		for j in range(buildings.size()):
			if i == j:
				continue
			var b: Dictionary = buildings[j]
			if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
				continue
			var elem_b: String = b.get("elem", "")
			if GENERATES.get(elem_a, "") != elem_b:
				continue
			var pos_a: Vector2i = a.get("grid_pos", Vector2i.ZERO)
			var pos_b: Vector2i = b.get("grid_pos", Vector2i.ZERO)
			var dist: int = absi(pos_a.x - pos_b.x) + absi(pos_a.y - pos_b.y)
			if dist <= radius:
				var pair_key := "%d->%d" % [a.uid, b.uid]
				if seen_pairs.has(pair_key):
					continue
				seen_pairs[pair_key] = true
				var rel := "%s->%s" % [elem_a, elem_b]
				var pct: float = float(LINK_BONUSES.get(rel, 0.20))
				building_bonuses[b.uid] = float(building_bonuses.get(b.uid, 0.0)) + pct
				building_bonuses[a.uid] = float(building_bonuses.get(a.uid, 0.0)) + pct * 0.5
				links.append({
					"from_uid": a.uid,
					"to_uid": b.uid,
					"from_pos": pos_a,
					"to_pos": pos_b,
					"from_elem": elem_a,
					"to_elem": elem_b,
					"relation": rel,
					"label": LINK_TEXTS.get(rel, "五行相生 (+20%)"),
					"bonus_pct": int(round(pct * 100.0)),
				})

	var total_aura := 0.0
	var bonus_sum := 0.0
	for b in buildings:
		if bool(b.get("under_construction", false)) and not bool(b.get("upgrade_in_progress", false)):
			continue
		var uid: int = b.uid
		var bonus: float = minf(float(building_bonuses.get(uid, 0.0)), 1.0)
		building_bonuses[uid] = bonus
		bonus_sum += bonus
		var cfg: Dictionary = BuildingData.BUILDINGS.get(b.id, {})
		var base_aura: float = float(cfg.get("produces", {}).get("aura", 0.0))
		total_aura += base_aura * (1.0 + bonus) * (1.0 + 0.2 * (int(b.get("level", 1)) - 1))

	var avg_pct := 0.0
	if buildings.size() > 0:
		avg_pct = (bonus_sum / float(buildings.size())) * 100.0

	return {
		"total_aura": total_aura,
		"avg_bonus_pct": avg_pct,
		"links": links,
		"building_bonuses": building_bonuses,
	}

static func preview_at(building_id: String, grid_pos: Vector2i, existing_buildings: Array, radius: int = 2) -> Array[Dictionary]:
	var cfg: Dictionary = BuildingData.BUILDINGS.get(building_id, {})
	if cfg.is_empty():
		return []
	var elem_new: String = cfg.get("elem", "")
	if elem_new == "" or elem_new == "阴煞":
		return []
	var matches: Array[Dictionary] = []
	for b in existing_buildings:
		var elem_b: String = b.get("elem", "")
		var pos_b: Vector2i = b.get("grid_pos", Vector2i.ZERO)
		var dist: int = absi(grid_pos.x - pos_b.x) + absi(grid_pos.y - pos_b.y)
		if dist > radius or dist == 0:
			continue
		if GENERATES.get(elem_new, "") == elem_b:
			var rel := "%s->%s" % [elem_new, elem_b]
			matches.append({"target_pos": pos_b, "target_uid": b.uid, "relation": rel, "label": LINK_TEXTS.get(rel, "")})
		elif GENERATES.get(elem_b, "") == elem_new:
			var rel := "%s->%s" % [elem_b, elem_new]
			matches.append({"target_pos": pos_b, "target_uid": b.uid, "relation": rel, "label": LINK_TEXTS.get(rel, "")})
	return matches
