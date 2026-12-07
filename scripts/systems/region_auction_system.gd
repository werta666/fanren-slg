extends RefCounted
class_name RegionAuctionSystem
## Seasonal regional auction lots: rare manuals (tier 6..14), manual fragments, artifacts, and breakthrough pills.

const WorldAtlasDataScript := preload("res://scripts/data/world_atlas_data.gd")
const ManualRegistryScript := preload("res://scripts/systems/manual_registry.gd")
const ProdigyDataScript := preload("res://scripts/data/prodigy_data.gd")
const RegionTradeSystemScript := preload("res://scripts/systems/region_trade_system.gd")

const BREAKTHROUGH_PILLS: Array[Dictionary] = [
	{"id": "pill_juqi", "name": "聚气丹", "desc": "稳固炼气修为，破境良药", "cost": {"silver": 140}},
	{"id": "pill_zhuji", "name": "筑基丹", "desc": "筑基破境核心灵丹", "cost": {"spirit_stone": 95}},
	{"id": "pill_jiejin", "name": "结金丹", "desc": "凝结金丹必备灵丹", "cost": {"spirit_stone": 240}},
	{"id": "pill_huaying", "name": "化婴丹", "desc": "突破元婴期珍稀灵丹", "cost": {"spirit_stone": 520}},
]


static func _get_season_key(gs: Node) -> int:
	if gs == null:
		return 0
	var yr := int(gs.get("year"))
	var mo := int(gs.get("month"))
	return yr * 4 + int((mo - 1) / 3)


static func _sold_state_key(region_id: String, lot_id: String) -> String:
	return "auc_%s_%s" % [region_id, lot_id]


static func get_or_refresh_auction(gs: Node, region_id: String) -> Array[Dictionary]:
	var reg := WorldAtlasDataScript.get_region(region_id)
	if reg.is_empty():
		return []

	var season_key := _get_season_key(gs)
	var world_seed := int(gs.get("world_seed")) if gs != null else 0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("region_auction_%s_%d_%d" % [region_id, season_key, world_seed])

	var mkt_states: Dictionary = {}
	if gs != null:
		var ms_v: Variant = gs.get("region_market_states")
		if ms_v is Dictionary:
			mkt_states = ms_v

	var lots: Array[Dictionary] = []
	var target_count := rng.randi_range(3, 4)

	# Lot 1: Rare manual (tier 6..14)
	var manuals := ManualRegistryScript.get_manuals_by_tier_range(6, 14, world_seed)
	if not manuals.is_empty():
		var m: Dictionary = manuals[rng.randi() % manuals.size()]
		var mid := String(m.get("id", ""))
		var m_price: Dictionary = ManualRegistryScript.get_manual_price(mid, world_seed)
		if m_price.is_empty():
			m_price = {"spirit_stone": 450}
		var lot_id := "s%d_manual_%s" % [season_key, mid]
		lots.append({
			"lot_id": lot_id,
			"kind": "manual",
			"item_id": mid,
			"name": String(m.get("name", mid)),
			"desc": "%s · %s" % [String(m.get("grade", "玄阶")), String(m.get("dao", "道法"))],
			"qty": 1,
			"cost": m_price.duplicate(true),
			"sold": bool(mkt_states.get(_sold_state_key(region_id, lot_id), false)),
		})

	# Lot 2: Manual fragment bundle
	if not manuals.is_empty():
		var fm: Dictionary = manuals[rng.randi() % manuals.size()]
		var fmid := String(fm.get("id", ""))
		var frag_qty := rng.randi_range(2, 4)
		var tier := int(fm.get("grade_tier", 6))
		var frag_ss := maxi(45, tier * 18 * frag_qty)
		var lot_id := "s%d_frag_%s" % [season_key, fmid]
		lots.append({
			"lot_id": lot_id,
			"kind": "manual_fragment",
			"item_id": fmid,
			"name": "%s残页 ×%d" % [String(fm.get("name", fmid)), frag_qty],
			"desc": "集齐残页可参悟完整功法",
			"qty": frag_qty,
			"cost": {"spirit_stone": frag_ss},
			"sold": bool(mkt_states.get(_sold_state_key(region_id, lot_id), false)),
		})

	# Lot 3: Artifact from ProdigyData.ARTIFACTS
	var art_ids := ProdigyDataScript.ORDERED_ARTIFACT_IDS
	if not art_ids.is_empty():
		var aid := String(art_ids[rng.randi() % art_ids.size()])
		var acfg: Dictionary = ProdigyDataScript.ARTIFACTS.get(aid, {})
		var base_cost: Dictionary = acfg.get("craft_cost", {})
		var art_ss := maxi(80, int(base_cost.get("spirit_stone", 60)) * 2 + int(base_cost.get("iron", 20)) * 2)
		var lot_id := "s%d_art_%s" % [season_key, aid]
		lots.append({
			"lot_id": lot_id,
			"kind": "artifact",
			"item_id": aid,
			"name": String(acfg.get("name", aid)),
			"desc": "%s法宝 · %s" % [String(acfg.get("grade", "灵阶")), String(acfg.get("tag", ""))],
			"qty": 1,
			"cost": {"spirit_stone": art_ss},
			"sold": bool(mkt_states.get(_sold_state_key(region_id, lot_id), false)),
		})

	# Lot 4 (optional): Breakthrough pill
	if lots.size() < target_count:
		var pcfg: Dictionary = BREAKTHROUGH_PILLS[rng.randi() % BREAKTHROUGH_PILLS.size()]
		var pid := String(pcfg.get("id", "pill_zhuji"))
		var pqty := rng.randi_range(1, 2)
		var pcost: Dictionary = {}
		var raw_pcost: Dictionary = pcfg.get("cost", {"spirit_stone": 95})
		for k in raw_pcost.keys():
			pcost[k] = int(raw_pcost[k]) * pqty
		var lot_id := "s%d_pill_%s" % [season_key, pid]
		lots.append({
			"lot_id": lot_id,
			"kind": "pill",
			"item_id": pid,
			"name": "%s ×%d" % [String(pcfg.get("name", pid)), pqty],
			"desc": String(pcfg.get("desc", "破境灵丹")),
			"qty": pqty,
			"cost": pcost,
			"sold": bool(mkt_states.get(_sold_state_key(region_id, lot_id), false)),
		})

	return lots


static func _add_manual_fragment(gs: Node, manual_id: String, qty: int) -> void:
	var frags_v: Variant = gs.get("manual_fragments")
	if frags_v is Dictionary:
		var frags: Dictionary = frags_v
		frags[manual_id] = int(frags.get(manual_id, 0)) + qty
		return
	var meta_frags: Dictionary = gs.get_meta("manual_fragments", {}) if gs.has_meta("manual_fragments") else {}
	meta_frags[manual_id] = int(meta_frags.get(manual_id, 0)) + qty
	gs.set_meta("manual_fragments", meta_frags)


static func bid_auction_item(gs: Node, region_id: String, lot_id: String) -> Dictionary:
	if gs == null:
		return {"ok": false, "message": "状态未就绪"}

	var rstate: Dictionary = gs.unlocked_regions.get(region_id, {})
	if not bool(rstate.get("entered", false)):
		return {"ok": false, "message": "尚未获得入城通行资格"}
	if not RegionTradeSystemScript.has_arrived_merchant_at(gs, region_id) and not bool(rstate.get("teleport_active", false)):
		return {"ok": false, "message": "需有商队驻城或激活【光阴古传阵】方可参与坊市拍卖"}

	var lots := get_or_refresh_auction(gs, region_id)
	var chosen: Dictionary = {}
	for lot in lots:
		if String(lot.get("lot_id", "")) == lot_id:
			chosen = lot
			break
	if chosen.is_empty():
		return {"ok": false, "message": "拍品不存在或已流拍"}

	var skey := _sold_state_key(region_id, lot_id)
	if bool(chosen.get("sold", false)) or bool(gs.region_market_states.get(skey, false)):
		return {"ok": false, "message": "该拍品已被拍走"}

	var cost: Dictionary = chosen.get("cost", {})
	if not gs.can_afford(cost):
		return {"ok": false, "message": "灵石或银两不足，无法拍下此物"}

	gs.spend_resources(cost)

	var kind := String(chosen.get("kind", ""))
	var item_id := String(chosen.get("item_id", ""))
	var qty := int(chosen.get("qty", 1))
	var item_name := String(chosen.get("name", item_id))

	match kind:
		"manual":
			if not gs.owned_manuals.has(item_id):
				gs.owned_manuals.append(item_id)
			else:
				_add_manual_fragment(gs, item_id, 2)
		"manual_fragment":
			_add_manual_fragment(gs, item_id, qty)
		"artifact":
			gs.artifact_inventory[item_id] = int(gs.artifact_inventory.get(item_id, 0)) + qty
		"pill":
			gs.add_resources({item_id: float(qty)})

	gs.region_market_states[skey] = true
	var msg := "【坊市竞拍】成功拍得【%s】！" % item_name
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "message": msg, "lot": chosen}
