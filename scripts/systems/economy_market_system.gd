extends RefCounted
class_name EconomyMarketSystem
## Dynamic market pricing, supply/demand pressure, trade stalls, and caravan rewards.

const TRADE_STALL_KEYS: Array[String] = [
	"grain", "wood", "stone", "coal", "iron", "herb",
	"spirit_stone", "pill", "talisman_guard", "talisman_thunder",
]

const STORAGE_CLAMP_KEYS: Array[String] = [
	"grain", "wood", "stone", "coal", "iron", "herb", "silver", "spirit_stone", "spirit_jade"
]


static func get_market_prices(season: String, active_cataclysm_id: String, market_price_pressure: Dictionary) -> Dictionary:
	var base := {
		"grain": 1.2, "wood": 1.5, "stone": 1.8, "coal": 2.4,
		"iron": 3.2, "herb": 3.5, "spirit_stone": 45.0,
		"pill": 16.0, "talisman_guard": 14.0, "talisman_thunder": 20.0,
	}
	var mults := {}
	for k in base.keys():
		mults[k] = 1.0
	match season:
		"春":
			mults["grain"] = 1.20
		"夏":
			mults["herb"] = 0.85
		"秋":
			mults["wood"] = 1.25
			mults["iron"] = 1.25
		"冬":
			mults["coal"] = 1.45
	if not active_cataclysm_id.is_empty():
		mults["pill"] = 1.60
		mults["talisman_guard"] = 1.60
		mults["talisman_thunder"] = 1.60

	var result := {}
	for k in base.keys():
		var pressure := clampf(float(market_price_pressure.get(k, 1.0)), 0.30, 2.20)
		var eff_mult := float(mults[k]) * pressure
		var sell_p := snappedf(float(base[k]) * eff_mult, 0.1)
		var buy_p := snappedf(sell_p * 1.25, 0.1)
		var trend := "紧缺↑" if eff_mult >= 1.15 else ("饱和↓" if eff_mult <= 0.85 else "平稳")
		result[k] = {"sell": sell_p, "buy": buy_p, "mult": eff_mult, "pressure": pressure, "trend_tag": trend}
	return result


static func apply_market_pressure(market_price_pressure: Dictionary, res_key: String, delta_qty: int, is_sell: bool) -> void:
	var cur := clampf(float(market_price_pressure.get(res_key, 1.0)), 0.30, 2.20)
	var steps := float(maxi(1, absi(delta_qty))) / 10.0
	if is_sell:
		cur *= pow(0.92, steps)
	else:
		cur *= pow(1.07, steps)
	market_price_pressure[res_key] = clampf(cur, 0.30, 2.20)


static func build_default_trade_stall_orders() -> Dictionary:
	var out: Dictionary = {}
	for rk in TRADE_STALL_KEYS:
		var def_res := 150 if rk in ["grain", "wood", "stone"] else (60 if rk in ["coal", "iron", "herb", "spirit_stone"] else 10)
		out[rk] = {"enabled": false, "reserve": def_res}
	return out


static func get_trade_road_score(roads: Dictionary, b_pos: Vector2i) -> float:
	var score := 0.0
	for dy in range(-5, 6):
		for dx in range(-5, 6):
			var gp := b_pos + Vector2i(dx, dy)
			if roads.has(gp):
				var rd: Variant = roads[gp]
				if rd is Dictionary and not bool((rd as Dictionary).get("under_construction", false)):
					var rtype := String((rd as Dictionary).get("type", "mud"))
					score += (1.8 if rtype in ["stone", "spirit"] else (1.3 if rtype == "brick" else 0.8))
	return clampf(score / 22.0, 0.0, 1.0)


static func trade_market_resource(gs: Node, res_key: String, amount: int) -> Dictionary:
	if amount == 0 or not gs.resources.has(res_key):
		return {"ok": false, "message": "无效交易数量"}
	if amount < 0 and res_key in ["spirit_stone", "spirit_jade"]:
		return {"ok": false, "message": "凡俗坊市灵气稀薄，无法以凡银购入灵石/灵玉，请通过灵脉开采、探洞或外域仙市换取！"}
	var prices: Dictionary = gs.get_market_prices()
	if not prices.has(res_key):
		return {"ok": false, "message": "该物资暂不入坊市流通"}
	var pinfo: Dictionary = prices[res_key]
	var rname := GameData.get_res_cn(res_key)
	if amount > 0:
		if float(gs.resources.get(res_key, 0.0)) < float(amount):
			return {"ok": false, "message": "库存不足（%s 不足 %d），无法抛售" % [rname, amount]}
		var sil_cur := float(gs.resources.get("silver", 0.0))
		var sil_cap := float(gs.storage_caps.get("silver", 2000.0))
		if sil_cur >= sil_cap:
			return {"ok": false, "message": "银两已达金库上限（%.0f），请先消耗或扩建钱庄金库！" % sil_cap}
		var gain := snappedf(float(amount) * float(pinfo.sell), 0.1)
		gs.spend_resources({res_key: amount})
		gs.add_resources({"silver": gain})
		apply_market_pressure(gs.market_price_pressure, res_key, amount, true)
		var msg := "坊市成交：售出 %s ×%d，得银两 +%.1f（市价 %.1f）" % [rname, amount, gain, float(pinfo.sell)]
		AudioManager.play_sfx("ui_click")
		gs.log_message.emit(msg, "jade")
		return {"ok": true, "qty": amount, "silver_delta": gain, "unit_price": pinfo.sell, "message": msg}
	else:
		var qty := absi(amount)
		if res_key in STORAGE_CLAMP_KEYS:
			var cur_res := float(gs.resources.get(res_key, 0.0))
			var cap_res := float(gs.storage_caps.get(res_key, 999999.0))
			if cur_res >= cap_res:
				return {"ok": false, "message": "【%s】已达库容上限（%d/%d），请先建/升星仓库再购入！" % [rname, int(round(cur_res)), int(round(cap_res))]}
			var room := int(floor(cap_res - cur_res))
			if room <= 0:
				return {"ok": false, "message": "【%s】已达库容上限（%d/%d），请先建/升星仓库再购入！" % [rname, int(round(cur_res)), int(round(cap_res))]}
			qty = mini(qty, room)
		var cost := snappedf(float(qty) * float(pinfo.buy), 0.1)
		if not gs.spend_resources({"silver": cost}):
			return {"ok": false, "message": "银两不足（需 %.1f 银）" % cost}
		gs.add_resources({res_key: qty})
		apply_market_pressure(gs.market_price_pressure, res_key, qty, false)
		var msg := "坊市购入：%s ×%d，耗银两 %.1f" % [rname, qty, cost]
		AudioManager.play_sfx("ui_click")
		gs.log_message.emit(msg, "info")
		return {"ok": true, "qty": qty, "silver_delta": -cost, "unit_price": pinfo.buy, "message": msg}


static func process_passing_merchant_purchase(gs: Node, building_uid: int) -> Dictionary:
	var b: Dictionary = gs.get_building_by_uid(building_uid)
	if b.is_empty() or not gs.is_building_operational(b):
		return {"ok": false, "message": "商铺未就绪"}
	var orders: Dictionary = gs.get_trade_stall_orders()
	var prices: Dictionary = gs.get_market_prices()
	var b_pos: Vector2i = b.get("grid_pos", gs.valley_center)
	var road_score := get_trade_road_score(gs.roads, b_pos)
	# Fengshui road-link synergy (+25% trade bonus when directly adjacent to road)
	var adj_road := false
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if gs.roads.has(b_pos + d):
			adj_road = true
			break
	var lvl := maxi(1, int(b.get("level", 1)))
	var b_bonus := 1.0 + road_score * 0.22 + (0.25 if adj_road else 0.0) + float(lvl - 1) * 0.08
	var total_silver := 0.0
	var total_ss := 0.0
	var bought_parts: Array[String] = []
	var max_batch := 20 + lvl * 10

	for rk in TRADE_STALL_KEYS:
		var ord: Dictionary = orders.get(rk, {})
		if not bool(ord.get("enabled", false)):
			continue
		var reserve := maxi(0, int(ord.get("reserve", 50)))
		var avail := int(floor(float(gs.resources.get(rk, 0.0)))) - reserve
		if avail <= 0:
			continue
		var batch_cap := 6 if rk in ["pill", "talisman_guard", "talisman_thunder"] else max_batch
		var qty := mini(avail, gs.rng.randi_range(maxi(1, batch_cap / 2), batch_cap))
		if qty <= 0:
			continue
		var unit_p := float((prices.get(rk, {}) as Dictionary).get("sell", 2.0)) * b_bonus
		if not gs.spend_resources({rk: qty}):
			continue
		apply_market_pressure(gs.market_price_pressure, rk, qty, true)
		if rk in ["pill", "talisman_guard", "talisman_thunder"]:
			var ss_gain := maxi(1, int(round(float(qty) * unit_p * 0.15)))
			total_ss += float(ss_gain)
		else:
			total_silver += snappedf(float(qty) * unit_p, 0.1)
		bought_parts.append("%s×%d" % [GameData.get_res_cn(rk), qty])
		if bought_parts.size() >= 3:
			break

	if bought_parts.is_empty():
		return {"ok": false, "message": "暂无超出保留线的上架货物"}
	var rew := {}
	if total_silver > 0.0:
		rew["silver"] = snappedf(total_silver, 0.1)
	if total_ss > 0.0:
		rew["spirit_stone"] = total_ss
	if not rew.is_empty():
		gs.add_resources(rew)
	var gain_txt := ""
	if total_silver > 0.0:
		gain_txt += "银两+%.0f " % total_silver
	if total_ss > 0.0:
		gain_txt += "灵石+%.0f" % total_ss
	var msg := "【行商采购】路过商队于【%s】购走 %s，入账 %s" % [String(b.get("name", "坊市")), "、".join(bought_parts), gain_txt.strip_edges()]
	gs.log_message.emit(msg, "gold")
	return {"ok": true, "silver": total_silver, "spirit_stone": total_ss, "items": bought_parts, "popup": "%s %s" % [bought_parts[0], gain_txt.strip_edges()], "message": msg}
