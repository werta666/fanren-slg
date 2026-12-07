extends RefCounted
class_name RegionTradeSystem
## Regional merchant pricing & buy/sell trading across unlocked cities/towns.

const WorldAtlasScript := preload("res://scripts/data/world_atlas_data.gd")

const BASE_PRICES: Dictionary = {
	"grain": 3.0,
	"wood": 4.0,
	"stone": 5.0,
	"coal": 7.0,
	"iron": 9.0,
	"herb": 10.0,
	"pill": 32.0,
	"talisman_guard": 28.0,
	"talisman_thunder": 34.0,
	"spirit_stone": 110.0,
	"spirit_jade": 680.0,
}

const SEASONAL_BUY_QUOTA: Dictionary = {
	"spirit_stone": 20,
	"spirit_jade": 3,
}

const GOOD_LABELS: Dictionary = {
	"grain": "灵谷", "wood": "灵木", "stone": "青石", "coal": "焦煤",
	"iron": "寒铁", "herb": "灵草", "pill": "回元丹",
	"talisman_guard": "金刚符", "talisman_thunder": "天雷符",
	"spirit_stone": "灵石", "spirit_jade": "灵玉",
}


static func get_region_market(gs: Node, region_id: String) -> Dictionary:
	var reg := WorldAtlasScript.get_region(region_id)
	if reg.is_empty():
		return {}
	var spec: Array = reg.get("specialty", [])
	var dem: Array = reg.get("demand", [])
	var has_embassy := gs != null and gs.has_method("_has_building") and bool(gs.call("_has_building", "sect_embassy"))
	var season: String = str(gs.get_season()) if gs != null else "春"

	var prices: Dictionary = {}
	for gid in BASE_PRICES.keys():
		var base_p := float(BASE_PRICES[gid])
		var buy_mult := 1.05
		var sell_mult := 0.92
		if gid in spec:
			buy_mult = 0.68
			sell_mult = 0.62
		elif gid in dem:
			buy_mult = 1.38
			sell_mult = 1.48
		if season == "冬" and gid in ["coal", "grain"]:
			buy_mult *= 1.18
			sell_mult *= 1.22
		if has_embassy:
			sell_mult *= 1.15
			buy_mult *= 0.94
		prices[gid] = {
			"id": gid,
			"name": String(GOOD_LABELS.get(gid, gid)),
			"buy_silver": maxi(1, int(round(base_p * buy_mult))),
			"sell_silver": maxi(1, int(round(base_p * sell_mult))),
			"is_specialty": gid in spec,
			"is_demand": gid in dem,
		}
	return prices


static func has_arrived_merchant_at(gs: Node, region_id: String) -> bool:
	if gs == null:
		return false
	for t in gs.active_travels:
		if String(t.get("region_id", "")) == region_id and String(t.get("status", "")) == "arrived":
			return true
	return false


static func trade_with_region(gs: Node, region_id: String, good_id: String, qty: int, is_buy: bool) -> Dictionary:
	if gs == null or qty <= 0:
		return {"ok": false, "message": "无效交易数量"}
	var rstate: Dictionary = gs.unlocked_regions.get(region_id, {})
	if not bool(rstate.get("entered", false)):
		return {"ok": false, "message": "尚未获得入城通商资格"}
	if not has_arrived_merchant_at(gs, region_id) and not bool(rstate.get("teleport_active", false)):
		return {"ok": false, "message": "需有商队驻城或激活【光阴古传阵】方可远程走商"}

	var mkt := get_region_market(gs, region_id)
	if not mkt.has(good_id):
		return {"ok": false, "message": "本地坊市不流通此物"}
	var pinfo: Dictionary = mkt[good_id]
	var gname := String(pinfo.name)

	if is_buy:
		var q_key := ""
		var q_bought := 0
		if SEASONAL_BUY_QUOTA.has(good_id):
			var q_max := int(SEASONAL_BUY_QUOTA[good_id])
			q_key = "quota_%s_%s_%d_%d" % [region_id, good_id, gs.year, int((gs.month - 1) / 3)]
			q_bought = int(gs.region_market_states.get(q_key, 0))
			if q_bought + qty > q_max:
				var remain := maxi(0, q_max - q_bought)
				return {"ok": false, "message": "本季%s在本城坊市配额已限（余 %d/%d），下季再行采买" % [gname, remain, q_max]}
		var total_silver := float(int(pinfo.buy_silver) * qty)
		if not gs.can_afford({"silver": total_silver}):
			return {"ok": false, "message": "银两不足 %.0f，无法购入 %d %s" % [total_silver, qty, gname]}
		gs.spend_resources({"silver": total_silver})
		gs.add_resources({good_id: float(qty)})
		if not q_key.is_empty():
			gs.region_market_states[q_key] = q_bought + qty
		return {"ok": true, "message": "【走商购入】在坊市购得 %d %s（耗银 %.0f）" % [qty, gname, total_silver]}
	else:
		if float(gs.resources.get(good_id, 0.0)) < float(qty):
			return {"ok": false, "message": "宗门库存 %s 不足 %d" % [gname, qty]}
		var gain_silver := float(int(pinfo.sell_silver) * qty)
		gs.spend_resources({good_id: float(qty)})
		gs.add_resources({"silver": gain_silver})
		return {"ok": true, "message": "【走商售出】售出 %d %s，获利银两 +%.0f！" % [qty, gname, gain_silver]}
