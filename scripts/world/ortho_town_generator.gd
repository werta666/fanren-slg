extends RefCounted
class_name OrthoTownGenerator
## Tang-Song ward-block orthogonal 3/4 town planner.
## Ensures distinct archetype showcases inside the initial viewport, zero overlap with central intersection/gates,
## avenue-aligned diegetic plaques clear of top HUD, lush bamboo/peach/pine landscaping, and non-clipping NPC lanes.

const SPRITE_DIMS: Dictionary = {
	"hall_celadon_large": Vector2(340.0, 228.0),
	"hall_celadon_small": Vector2(220.0, 180.0),
	"palace_gold_roof": Vector2(380.0, 303.0),
	"shop_street_row": Vector2(320.0, 170.0),
	"inn_courtyard": Vector2(330.0, 278.0),
	"alchemy_smithy_hall": Vector2(290.0, 247.0),
	"residence_courtyard": Vector2(270.0, 170.0),
	"archway_gate": Vector2(248.0, 195.0),
	"teleport_altar": Vector2(240.0, 198.0),
	"tree_peach_blossom": Vector2(210.0, 175.0),
	"tree_pine_round": Vector2(200.0, 187.0),
	"bamboo_clump": Vector2(190.0, 249.0),
}

const TREE_KEYS: Dictionary = {
	"peach": "tree_peach_blossom",
	"pine": "tree_pine_round",
	"bamboo": "bamboo_clump",
}


static func generate_town(region: Dictionary, region_state: Dictionary = {}) -> Dictionary:
	var region_id: String = str(region.get("id", "town_qingxi"))
	var kind: String = str(region.get("type", region.get("kind", "town")))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(region_id.hash())) + 202612

	var world_w: float = 4600.0
	var world_h: float = 3400.0
	var npc_target: int = 38
	if kind == "neighbor_village":
		world_w = 3000.0
		world_h = 2200.0
		npc_target = 24
	elif kind == "outpost":
		world_w = 3400.0
		world_h = 2500.0
		npc_target = 28
	elif kind == "city" or kind == "sect_market":
		world_w = 5800.0
		world_h = 4400.0
		npc_target = 48

	var cx: float = world_w * 0.5
	var cy: float = world_h * 0.5
	var margin: float = 120.0

	# 1. Orthogonal street network (main cross avenues + ward streets -> crisp rectangular blocks)
	var main_w: float = 172.0 if kind in ["city", "sect_market", "town"] else 144.0
	var sub_w: float = 100.0 if kind in ["city", "sect_market", "town"] else 86.0

	var v_roads: Array[Dictionary] = [{"x": cx - main_w * 0.5, "w": main_w, "main": true}]
	var step_x: float = 820.0 if kind != "neighbor_village" else 740.0
	var step_idx: int = 1
	while true:
		var lx: float = cx - float(step_idx) * step_x - sub_w * 0.5
		var rx: float = cx + float(step_idx) * step_x - sub_w * 0.5
		if lx < margin + 160.0 or rx + sub_w > world_w - margin - 160.0:
			break
		v_roads.append({"x": lx, "w": sub_w, "main": false})
		v_roads.append({"x": rx, "w": sub_w, "main": false})
		step_idx += 1
	v_roads.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.x) < float(b.x))

	var h_roads: Array[Dictionary] = [{"y": cy - main_w * 0.5, "h": main_w, "main": true}]
	var step_y: float = 640.0 if kind != "neighbor_village" else 560.0
	var y_idx: int = 1
	while true:
		var ty: float = cy - float(y_idx) * step_y - sub_w * 0.5
		var by: float = cy + float(y_idx) * step_y - sub_w * 0.5
		if ty < margin + 140.0 or by + sub_w > world_h - margin - 140.0:
			break
		h_roads.append({"y": ty, "h": sub_w, "main": false})
		h_roads.append({"y": by, "h": sub_w, "main": false})
		y_idx += 1
	h_roads.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.y) < float(b.y))

	var roads: Array[Rect2] = []
	for vr in v_roads:
		roads.append(Rect2(float(vr.x), margin, float(vr.w), world_h - margin * 2.0))
	for hr in h_roads:
		roads.append(Rect2(margin, float(hr.y), world_w - margin * 2.0, float(hr.h)))

	# Scenic East-West Canal & Stone Arch Bridges
	var canals: Array[Rect2] = []
	var bridges: Array[Rect2] = []
	var canal_y: float = -1.0
	if kind != "neighbor_village":
		canal_y = (cy + 310.0) if kind == "town" else (cy + 365.0)
		var canal_h: float = 88.0
		for hr in h_roads:
			var ry: float = float(hr.y)
			var rh: float = float(hr.h)
			if absf((canal_y + canal_h * 0.5) - (ry + rh * 0.5)) < 96.0:
				canal_y = ry + rh + 40.0
		if canal_y + canal_h < world_h - 80.0:
			canals.append(Rect2(70.0, canal_y, world_w - 140.0, canal_h))
			for vr in v_roads:
				var vx: float = float(vr.x)
				var vw: float = float(vr.w)
				bridges.append(Rect2(vx - 8.0, canal_y - 12.0, vw + 16.0, canal_h + 24.0))

	# Compact central plaza sitting strictly within the cross-avenue hub (never overlapping the 4 ward blocks!)
	var hub_half: float = main_w * 0.5 + 22.0
	var central_plaza := Rect2(cx - hub_half, cy - hub_half, hub_half * 2.0, hub_half * 2.0)
	var plazas: Array[Rect2] = [central_plaza]

	var occupied: Array[Rect2] = []
	for r in roads:
		occupied.append(r.grow(6.0))
	for p in plazas:
		occupied.append(p.grow(4.0))
	for c in canals:
		occupied.append(c.grow(14.0))

	var buildings: Array[Dictionary] = []
	var farms: Array[Dictionary] = []
	var yards: Array[Dictionary] = []
	var trees: Array[Dictionary] = []

	var can_fit := func(rect: Rect2) -> bool:
		if rect.position.x < margin or rect.position.y < margin:
			return false
		if rect.end.x > world_w - margin or rect.end.y > world_h - margin:
			return false
		for o in occupied:
			if o.intersects(rect):
				return false
		return true

	var place_building := func(bid: String, bname: String, plaque: String, sprite_key: String, cx_pos: float, by_pos: float, scale_mul: float = 1.0, flip_h: bool = false, interactive: bool = true) -> bool:
		var dims: Vector2 = SPRITE_DIMS.get(sprite_key, Vector2(260.0, 200.0)) * scale_mul
		var foot_w: float = dims.x * 0.84
		var foot_h: float = dims.y * 0.50
		var f_rect := Rect2(cx_pos - foot_w * 0.5, by_pos - foot_h, foot_w, foot_h)
		if not can_fit.call(f_rect):
			return false
		occupied.append(f_rect.grow(8.0))
		buildings.append({
			"id": bid,
			"name": bname,
			"plaque": plaque,
			"sprite": sprite_key,
			"wx": cx_pos,
			"wy": by_pos,
			"w": dims.x,
			"h": dims.y,
			"foot_rect": f_rect,
			"flip_h": flip_h,
			"interactive": interactive,
		})
		return true

	var try_place_farm := func(f_rect: Rect2, crop_kind: String) -> bool:
		if not can_fit.call(f_rect):
			return false
		occupied.append(f_rect.grow(8.0))
		var cols: int = clampi(int(f_rect.size.x / 104.0), 2, 5)
		var rows: int = clampi(int(f_rect.size.y / 78.0), 2, 4)
		farms.append({
			"rect": f_rect,
			"crop_kind": crop_kind,
			"cols": cols,
			"rows": rows,
		})
		return true

	var try_place_yard := func(y_rect: Rect2, prop_kind: String) -> bool:
		if not can_fit.call(y_rect):
			return false
		occupied.append(y_rect.grow(6.0))
		yards.append({
			"rect": y_rect,
			"prop_kind": prop_kind,
		})
		return true

	var try_place_tree := func(tkind: String, wx: float, wy: float, sc: float = 1.0) -> bool:
		var skey: String = str(TREE_KEYS.get(tkind, "tree_pine_round"))
		var dims: Vector2 = SPRITE_DIMS.get(skey, Vector2(190.0, 180.0)) * sc
		var f_rect := Rect2(wx - dims.x * 0.26, wy - dims.y * 0.22, dims.x * 0.52, dims.y * 0.26)
		if not can_fit.call(f_rect):
			return false
		occupied.append(f_rect.grow(6.0))
		trees.append({
			"kind": tkind,
			"sprite": skey,
			"wx": wx,
			"wy": wy,
			"w": dims.x,
			"h": dims.y,
			"flip_h": rng.randf() < 0.5,
		})
		return true

	# 2. Central Plaza Anchors
	if kind == "neighbor_village":
		var dims_vh: Vector2 = SPRITE_DIMS["hall_celadon_large"] * 0.84
		buildings.append({
			"id": "ancestral_hall",
			"name": "村中祠堂",
			"plaque": "村中祠堂",
			"sprite": "hall_celadon_large",
			"wx": cx,
			"wy": cy + 28.0,
			"w": dims_vh.x,
			"h": dims_vh.y,
			"foot_rect": Rect2(cx - dims_vh.x * 0.40, cy + 28.0 - dims_vh.y * 0.45, dims_vh.x * 0.80, dims_vh.y * 0.45),
			"flip_h": false,
			"interactive": true,
		})
	else:
		var dims_tp: Vector2 = SPRITE_DIMS["teleport_altar"] * 0.88
		buildings.append({
			"id": "teleport_pillar",
			"name": "光阴古传阵",
			"plaque": "光阴传阵",
			"sprite": "teleport_altar",
			"wx": cx,
			"wy": cy + 40.0,
			"w": dims_tp.x,
			"h": dims_tp.y,
			"foot_rect": Rect2(cx - dims_tp.x * 0.40, cy + 40.0 - dims_tp.y * 0.50, dims_tp.x * 0.80, dims_tp.y * 0.50),
			"flip_h": false,
			"interactive": true,
		})

	# Ceremonial Paifang Archways positioned cleanly off intersections & clear of NPC paths
	var arch_d: Vector2 = SPRITE_DIMS["archway_gate"] * 0.84
	var n_gate_y: float = cy - hub_half - 165.0
	var s_gate_y: float = cy + step_y - 110.0
	buildings.append({
		"id": "town_archway",
		"name": "北门牌坊",
		"plaque": "",
		"sprite": "archway_gate",
		"wx": cx,
		"wy": n_gate_y,
		"w": arch_d.x,
		"h": arch_d.y,
		"foot_rect": Rect2(cx - 84.0, n_gate_y - 32.0, 168.0, 32.0),
		"flip_h": false,
		"interactive": false,
	})
	buildings.append({
		"id": "town_archway",
		"name": "南门牌坊",
		"plaque": "",
		"sprite": "archway_gate",
		"wx": cx,
		"wy": s_gate_y,
		"w": arch_d.x,
		"h": arch_d.y,
		"foot_rect": Rect2(cx - 84.0, s_gate_y - 32.0, 168.0, 32.0),
		"flip_h": false,
		"interactive": false,
	})

	# 3. Compute Rectangular Ward Blocks bounded by V/H Roads
	var x_edges: Array[float] = [margin]
	for vr in v_roads:
		x_edges.append(float(vr.x))
		x_edges.append(float(vr.x) + float(vr.w))
	x_edges.append(world_w - margin)

	var y_edges: Array[float] = [margin]
	for hr in h_roads:
		y_edges.append(float(hr.y))
		y_edges.append(float(hr.y) + float(hr.h))
	y_edges.append(world_h - margin)

	var raw_blocks: Array[Rect2] = []
	for xi in range(0, x_edges.size(), 2):
		if xi + 1 >= x_edges.size():
			break
		var x0: float = x_edges[xi]
		var x1: float = x_edges[xi + 1]
		if x1 - x0 < 220.0:
			continue
		for yi in range(0, y_edges.size(), 2):
			if yi + 1 >= y_edges.size():
				break
			var y0: float = y_edges[yi]
			var y1: float = y_edges[yi + 1]
			if y1 - y0 < 180.0:
				continue
			var b_rect := Rect2(x0 + 14.0, y0 + 14.0, (x1 - x0) - 28.0, (y1 - y0) - 28.0)
			if canals.size() > 0 and b_rect.intersects(canals[0]):
				var top_h: float = canals[0].position.y - 18.0 - b_rect.position.y
				if top_h >= 195.0:
					raw_blocks.append(Rect2(b_rect.position.x, b_rect.position.y, b_rect.size.x, top_h))
				var bot_y: float = canals[0].end.y + 18.0
				var bot_h: float = b_rect.end.y - bot_y
				if bot_h >= 180.0:
					raw_blocks.append(Rect2(b_rect.position.x, bot_y, b_rect.size.x, bot_h))
				continue
			raw_blocks.append(b_rect)

	raw_blocks.sort_custom(func(a: Rect2, b: Rect2) -> bool:
		return a.get_center().distance_squared_to(Vector2(cx, cy)) < b.get_center().distance_squared_to(Vector2(cx, cy))
	)

	# Helper to populate the 4 showcase blocks strictly hugging the visible central zone (below top HUD bar!)
	var populate_inner_showcase := func(blk: Rect2, slot_role: String) -> void:
		var bc: Vector2 = blk.get_center()
		var is_north: bool = bc.y < cy
		var ave_y: float = (blk.end.y - 20.0) if is_north else (blk.position.y + 182.0)

		if slot_role == "civic_city":
			# NW/SE civic showcase: 任务堂 + 命牌房 + 桃树 & 松树 (single crisp row along avenue, zero blocking fence/house!)
			place_building.call("sect_embassy", "任务堂 · 宗门驻地", "任务堂", "hall_celadon_large", blk.position.x + blk.size.x * 0.28, ave_y, 0.90, false, true)
			place_building.call("hall_mingpai", "命牌房 · 户籍名录", "命牌房", "hall_celadon_small", blk.position.x + blk.size.x * 0.72, ave_y, 0.94, false, true)
			try_place_tree.call("peach", blk.position.x + blk.size.x * 0.91, ave_y - 4.0, 0.90)
			if is_north:
				try_place_tree.call("pine", blk.position.x + blk.size.x * 0.24, ave_y - 235.0, 0.92)
				try_place_tree.call("pine", blk.position.x + blk.size.x * 0.62, ave_y - 215.0, 0.88)

		elif slot_role == "farm_showcase":
			# Iconic Reference Image 1 right side: Twin picket-fenced planter/tea yards + large irrigated farm beds right inside viewport!
			var farm_h: float = 178.0
			var yard_h: float = 128.0
			var yw: float = minf(218.0, blk.size.x * 0.40)
			if is_north:
				# Place farm RIGHT above central E-W avenue so it's 100% visible below top HUD bar, and twin fenced yards right above farm!
				var fr_y: float = blk.end.y - farm_h - 14.0
				var yd_y: float = fr_y - yard_h - 14.0
				var crop_k: String = "spirit" if kind == "sect_market" else ("herb" if kind == "town" else "grain")
				try_place_farm.call(Rect2(blk.position.x + 20.0, fr_y, blk.size.x - 40.0, farm_h), crop_k)
				try_place_yard.call(Rect2(blk.position.x + 20.0, yd_y, yw, yard_h), "drying_rack")
				try_place_yard.call(Rect2(blk.end.x - yw - 20.0, yd_y, yw, yard_h), "stone_table" if kind != "neighbor_village" else "well")
				try_place_tree.call("bamboo" if kind == "sect_market" else "peach", blk.position.x + blk.size.x * 0.50, yd_y + 92.0, 0.88)
				if kind == "sect_market":
					try_place_tree.call("bamboo", blk.end.x - 48.0, fr_y + 60.0, 0.92)
			else:
				var yd_sy: float = blk.position.y + 14.0
				var fr_sy: float = yd_sy + yard_h + 14.0
				var rem_h: float = maxf(135.0, blk.end.y - fr_sy - 14.0)
				try_place_yard.call(Rect2(blk.position.x + 20.0, yd_sy, yw, yard_h), "well")
				try_place_yard.call(Rect2(blk.end.x - yw - 20.0, yd_sy, yw, yard_h), "stone_table")
				try_place_farm.call(Rect2(blk.position.x + 20.0, fr_sy, blk.size.x - 40.0, minf(165.0, rem_h)), "herb" if kind == "town" else "grain")
				try_place_tree.call("pine", blk.position.x + blk.size.x * 0.50, yd_sy + 96.0, 0.88)

		elif slot_role == "grand_south_west":
			# SW showcase: 望江仙阁 + 万宝阁
			place_building.call("river_pavilion", "望江仙阁 · 总号", "望江仙阁", "palace_gold_roof", blk.position.x + blk.size.x * 0.27, ave_y + 28.0, 0.84, false, true)
			place_building.call("street_shops", "万宝阁 · 坊市拍卖", "万宝阁", "shop_street_row", blk.position.x + blk.size.x * 0.76, ave_y + 6.0, 0.88, false, true)
			try_place_tree.call("peach", blk.position.x + 48.0, ave_y + 38.0, 0.86)

		elif slot_role == "inn_craft_south_east":
			# SE showcase: 云来客栈 + 百草丹坊 + bamboo/peach
			place_building.call("town_inn", "云来客栈 · 打听招募", "云来客栈", "inn_courtyard", blk.position.x + blk.size.x * 0.27, ave_y + 18.0, 0.86, false, true)
			place_building.call("alchemy_pavilion", "百草丹坊", "百草丹坊", "alchemy_smithy_hall", blk.position.x + blk.size.x * 0.74, ave_y + 14.0, 0.86, false, true)
			try_place_tree.call("bamboo", blk.end.x - 54.0, ave_y + 20.0, 0.90)
			try_place_tree.call("peach", blk.position.x + 48.0, ave_y + 20.0, 0.84)

		elif slot_role == "town_market_ne":
			# 青溪集镇 NE: 万宝阁 + 云来客栈 + stone_table fenced yard visible cleanly below top HUD bar
			place_building.call("street_shops", "万宝阁 · 坊市拍卖", "万宝阁", "shop_street_row", blk.position.x + blk.size.x * 0.27, ave_y, 0.88, false, true)
			place_building.call("town_inn", "云来客栈 · 打听招募", "云来客栈", "inn_courtyard", blk.position.x + blk.size.x * 0.75, ave_y + 6.0, 0.86, false, true)
			try_place_yard.call(Rect2(blk.position.x + 24.0, ave_y - 260.0, 210.0, 120.0), "stone_table")
			try_place_tree.call("pine", blk.end.x - 95.0, ave_y - 165.0, 0.88)

		elif slot_role == "town_craft_se":
			# 青溪集镇 SE (unique landmarks, ZERO duplicate 云来客栈!): 炼器铁坊 + 百货货栈 + 翠竹
			place_building.call("smithy", "南街铁坊 · 百工炼器", "炼器坊", "alchemy_smithy_hall", blk.position.x + blk.size.x * 0.27, ave_y + 16.0, 0.86, false, true)
			place_building.call("market", "水岸百货集", "水岸百货", "shop_street_row", blk.position.x + blk.size.x * 0.75, ave_y + 6.0, 0.88, true, true)
			try_place_tree.call("bamboo", blk.position.x + blk.size.x * 0.50, ave_y + 20.0, 0.86)

		elif slot_role == "village_nw":
			# 邻邦村镇 NW: 村中货集 + 打铁铺 + 松树
			place_building.call("market", "村集货棚", "村中货集", "shop_street_row", blk.position.x + blk.size.x * 0.27, ave_y, 0.88, false, true)
			place_building.call("smithy", "村口铁匠坊", "打铁铺", "alchemy_smithy_hall", blk.position.x + blk.size.x * 0.75, ave_y + 6.0, 0.86, false, true)
			try_place_tree.call("pine", blk.position.x + 70.0, ave_y - 180.0, 0.86)

		elif slot_role == "village_sw":
			# 邻邦村镇 SW: 迎客茶舍 + 里正亭 + 桃树
			place_building.call("town_inn", "迎客茶舍", "迎客茶舍", "inn_courtyard", blk.position.x + blk.size.x * 0.27, ave_y + 14.0, 0.86, false, true)
			place_building.call("hall_village_elders", "乡老议事亭", "里正亭", "hall_celadon_small", blk.position.x + blk.size.x * 0.74, ave_y + 6.0, 0.90, false, true)
			try_place_tree.call("peach", bc.x, ave_y + 18.0, 0.88)

		elif slot_role == "sect_nw":
			# 宗门仙坊 NW: 太虚仙阁 + 百草丹坊 + 成片翠竹
			place_building.call("river_pavilion", "太虚仙阁 · 仙坊", "太虚仙阁", "palace_gold_roof", blk.position.x + blk.size.x * 0.27, ave_y + 14.0, 0.84, false, true)
			place_building.call("alchemy_pavilion", "百草丹坊", "百草丹坊", "alchemy_smithy_hall", blk.position.x + blk.size.x * 0.75, ave_y + 8.0, 0.86, false, true)
			try_place_tree.call("bamboo", blk.position.x + 48.0, ave_y + 12.0, 0.92)
			try_place_tree.call("bamboo", blk.end.x - 52.0, ave_y - 155.0, 0.90)
			try_place_tree.call("bamboo", blk.position.x + blk.size.x * 0.50, ave_y - 180.0, 0.90)

		elif slot_role == "sect_sw":
			# 宗门仙坊 SW: 万宝阁 + 云来客栈 + 翠竹 (zero duplicate 百草丹坊!)
			place_building.call("street_shops", "万宝阁 · 坊市拍卖", "万宝阁", "shop_street_row", blk.position.x + blk.size.x * 0.27, ave_y + 10.0, 0.88, false, true)
			place_building.call("town_inn", "云来客栈 · 打听招募", "云来客栈", "inn_courtyard", blk.position.x + blk.size.x * 0.75, ave_y + 18.0, 0.86, false, true)
			try_place_tree.call("bamboo", blk.position.x + 48.0, ave_y + 22.0, 0.88)
			try_place_tree.call("peach", blk.end.x - 52.0, ave_y + 22.0, 0.86)

	var extra_roles: Array[String] = ["market", "farm", "craft", "residential", "garden"]
	var hash_off: int = int(abs(region_id.hash())) % extra_roles.size()

	for bi in range(raw_blocks.size()):
		var blk: Rect2 = raw_blocks[bi]
		var bc: Vector2 = blk.get_center()
		if bi < 4:
			var is_n: bool = bc.y < cy
			var is_w: bool = bc.x < cx
			if kind == "neighbor_village":
				if is_n and is_w:
					populate_inner_showcase.call(blk, "village_nw")
				elif is_n and not is_w:
					populate_inner_showcase.call(blk, "farm_showcase")
				elif not is_n and is_w:
					populate_inner_showcase.call(blk, "village_sw")
				else:
					populate_inner_showcase.call(blk, "farm_showcase")
			elif kind == "town":
				if is_n and is_w:
					populate_inner_showcase.call(blk, "civic_city")
				elif is_n and not is_w:
					populate_inner_showcase.call(blk, "town_market_ne")
				elif not is_n and is_w:
					populate_inner_showcase.call(blk, "farm_showcase")
				else:
					populate_inner_showcase.call(blk, "town_craft_se")
			elif kind == "sect_market":
				if is_n and is_w:
					populate_inner_showcase.call(blk, "sect_nw")
				elif is_n and not is_w:
					populate_inner_showcase.call(blk, "farm_showcase")
				elif not is_n and is_w:
					populate_inner_showcase.call(blk, "sect_sw")
				else:
					populate_inner_showcase.call(blk, "civic_city")
			else:
				if is_n and is_w:
					populate_inner_showcase.call(blk, "civic_city")
				elif is_n and not is_w:
					populate_inner_showcase.call(blk, "farm_showcase")
				elif not is_n and is_w:
					populate_inner_showcase.call(blk, "grand_south_west")
				else:
					populate_inner_showcase.call(blk, "inn_craft_south_east")
			continue

		# Outer ward blocks
		var role: String = extra_roles[(bi + hash_off) % extra_roles.size()]
		if role == "market":
			var cols: int = 2 if blk.size.x >= 560.0 else 1
			for sci in range(cols):
				var sx: float = blk.position.x + 175.0 + float(sci) * 330.0
				place_building.call("street_shops", "临街商铺", "百货铺" if rng.randf() < 0.30 else "", "shop_street_row", sx, blk.position.y + 188.0, 0.92, rng.randf() < 0.5, true)
			place_building.call("residence_courtyard", "街坊瓦舍", "", "residence_courtyard", blk.position.x + 175.0, blk.end.y - 22.0, 0.90, false, false)
			place_building.call("residence_courtyard", "东市院落", "", "residence_courtyard", blk.end.x - 165.0, blk.end.y - 22.0, 0.90, true, false)
			try_place_tree.call("peach", bc.x, bc.y + 18.0, 0.90)
		elif role == "farm":
			var yw: float = minf(216.0, blk.size.x * 0.40)
			try_place_yard.call(Rect2(blk.position.x + 22.0, blk.position.y + 20.0, yw, 136.0), "drying_rack")
			if blk.size.x > yw * 2.0 + 50.0:
				try_place_yard.call(Rect2(blk.end.x - yw - 22.0, blk.position.y + 20.0, yw, 136.0), "stone_table")
			var crop_k: String = "spirit" if kind == "sect_market" else ("herb" if rng.randf() < 0.4 else "grain")
			var fr := Rect2(blk.position.x + 22.0, blk.position.y + 172.0, blk.size.x - 44.0, maxf(145.0, blk.size.y - 192.0))
			if not try_place_farm.call(fr, crop_k):
				try_place_farm.call(Rect2(blk.position.x + 22.0, blk.position.y + 20.0, blk.size.x - 44.0, blk.size.y - 40.0), crop_k)
		elif role == "craft":
			place_building.call("smithy", "百工锻造坊", "炼器坊" if kind != "neighbor_village" else "", "alchemy_smithy_hall", blk.position.x + 175.0, blk.position.y + 230.0, 0.90, false, true)
			place_building.call("hall_celadon_small", "货栈账房", "", "hall_celadon_small", blk.end.x - 138.0, blk.position.y + 195.0, 0.90, true, false)
			try_place_yard.call(Rect2(blk.position.x + 26.0, blk.end.y - 156.0, 215.0, 134.0), "well")
			place_building.call("residence_courtyard", "工匠居所", "", "residence_courtyard", blk.end.x - 160.0, blk.end.y - 22.0, 0.90, true, false)
			try_place_tree.call("pine", blk.end.x - 86.0, bc.y, 0.90)
		elif role == "garden":
			place_building.call("hall_celadon_small", "听风茶亭", "听风亭" if rng.randf() < 0.4 else "", "hall_celadon_small", bc.x - 90.0, bc.y + 10.0, 0.88, false, false)
			try_place_farm.call(Rect2(blk.end.x - 250.0, blk.end.y - 180.0, 225.0, 156.0), "herb")
			for gi in range(5):
				var gx: float = blk.position.x + 70.0 + float(gi % 3) * 185.0 + rng.randf_range(-16.0, 16.0)
				var gy: float = blk.position.y + 120.0 + float(gi / 3) * 185.0 + rng.randf_range(-14.0, 14.0)
				var tk: String = "bamboo" if (kind == "sect_market" or gi % 3 == 2) else ("peach" if gi % 2 == 0 else "pine")
				try_place_tree.call(tk, gx, gy, rng.randf_range(0.86, 1.0))
		else:
			var cols_r: int = 2 if blk.size.x >= 540.0 else 1
			var rows_r: int = 2 if blk.size.y >= 420.0 else 1
			for rr in range(rows_r):
				for cc in range(cols_r):
					var rx: float = blk.position.x + 158.0 + float(cc) * (blk.size.x * 0.48)
					var ry: float = blk.position.y + 188.0 + float(rr) * (blk.size.y * 0.48)
					if rr == 0 and cc == 1 and rng.randf() < 0.42:
						try_place_yard.call(Rect2(rx - 102.0, ry - 138.0, 204.0, 134.0), "stone_table")
					else:
						var sk_r: String = "residence_courtyard" if rng.randf() < 0.72 else "shop_street_row"
						place_building.call("brick_house", "民居院落", "", sk_r, rx, ry, rng.randf_range(0.88, 0.94), rng.randf() < 0.5, false)
			try_place_tree.call("peach" if rng.randf() < 0.5 else "pine", bc.x, bc.y + 8.0, 0.88)
			try_place_tree.call("bamboo" if rng.randf() < 0.5 else "pine", blk.end.x - 84.0, blk.position.y + 120.0, 0.86)

	for _ti in range(40 if kind in ["city", "sect_market"] else 26):
		var tx: float = rng.randf_range(margin + 40.0, world_w - margin - 40.0)
		var ty: float = rng.randf_range(margin + 60.0, world_h - margin - 40.0)
		var tkind: String = ["peach", "pine", "bamboo"][rng.randi() % 3]
		try_place_tree.call(tkind, tx, ty, rng.randf_range(0.84, 1.02))

	# 4. Tucked Bottom-Left Foreground Blurred Eaves (corner depth accent without covering any central stairs or yards)
	var fg_roofs: Array[Dictionary] = []
	var fg_main_key: String = "palace_gold_roof" if kind in ["city", "sect_market", "town"] else "hall_celadon_large"
	var fg_sub_key: String = "hall_celadon_small" if kind in ["neighbor_village", "outpost"] else "palace_gold_roof"
	fg_roofs.append({"sprite": fg_main_key, "wx": cx - 640.0, "wy": cy + 445.0, "scale": 0.86})
	fg_roofs.append({"sprite": fg_sub_key, "wx": cx - 485.0, "wy": cy + 475.0, "scale": 0.72})

	# 5. Living Pedestrian NPCs (kept completely clear of gate pillars and central altar!)
	var npcs: Array[Dictionary] = []
	var roles: Array[String] = ["行商", "百姓", "游方修士", "镇卫护院", "采买伙计", "茶客", "押镖武师"]
	if kind == "neighbor_village":
		roles = ["村民", "农夫", "织娘", "村卫", "货郎", "长老"]
	var outer_v_roads: Array[Dictionary] = []
	for vr in v_roads:
		if not bool(vr.main):
			outer_v_roads.append(vr)

	for i in range(npc_target):
		var role: String = roles[i % roles.size()]
		var mode: String = "walk_x"
		var n_wx: float = cx
		var n_wy: float = cy
		var min_p: float = margin + 40.0
		var max_p: float = world_w - margin - 40.0
		if farms.size() > 0 and i % 5 == 0:
			var fm: Rect2 = farms[i % farms.size()].get("rect", Rect2())
			mode = "farm"
			n_wx = rng.randf_range(fm.position.x + 36.0, fm.end.x - 36.0)
			n_wy = rng.randf_range(fm.position.y + 36.0, fm.end.y - 36.0)
			min_p = fm.position.x + 28.0
			max_p = fm.end.x - 28.0
			role = "药农" if kind == "sect_market" else "农夫"
		elif i % 3 == 0 and outer_v_roads.size() > 0:
			var vr: Dictionary = outer_v_roads[i % outer_v_roads.size()]
			mode = "walk_y"
			n_wx = float(vr.x) + float(vr.w) * 0.5 + rng.randf_range(-20.0, 20.0)
			n_wy = rng.randf_range(margin + 60.0, world_h - margin - 60.0)
			min_p = margin + 40.0
			max_p = world_h - margin - 40.0
		elif h_roads.size() > 0:
			var hr: Dictionary = h_roads[i % h_roads.size()]
			mode = "walk_x"
			var curb_y: float = -54.0 if (i % 2 == 0) else 54.0
			n_wy = float(hr.y) + float(hr.h) * 0.5 + (curb_y if bool(hr.main) else rng.randf_range(-18.0, 18.0))
			# Keep main E-W walkers either West or East of central plaza so nobody walks through altar!
			if bool(hr.main):
				if i % 2 == 0:
					min_p = margin + 40.0
					max_p = cx - hub_half - 24.0
					n_wx = rng.randf_range(maxf(min_p, cx - 580.0), max_p)
				else:
					min_p = cx + hub_half + 24.0
					max_p = world_w - margin - 40.0
					n_wx = rng.randf_range(min_p, minf(max_p, cx + 580.0))
			else:
				n_wx = rng.randf_range(margin + 60.0, world_w - margin - 60.0)
				min_p = margin + 40.0
				max_p = world_w - margin - 40.0
		npcs.append({
			"id": i,
			"role": role,
			"wx": n_wx,
			"wy": n_wy,
			"mode": mode,
			"min_pos": min_p,
			"max_pos": max_p,
			"dir": 1.0 if (i % 3 != 0) else -1.0,
			"speed": rng.randf_range(40.0, 68.0) if mode != "farm" else rng.randf_range(16.0, 28.0),
		})

	return {
		"region_id": region_id,
		"region_name": str(region.get("name", region_id)),
		"kind": kind,
		"neighbor_uid": int(region.get("neighbor_uid", -1)),
		"world_size": Vector2(world_w, world_h),
		"center_pos": Vector2(cx, cy),
		"roads": roads,
		"plazas": plazas,
		"canals": canals,
		"bridges": bridges,
		"farms": farms,
		"yards": yards,
		"buildings": buildings,
		"trees": trees,
		"foreground_roofs": fg_roofs,
		"npcs": npcs,
		"teleport_active": bool(region_state.get("teleport_active", false)),
		"entry_paid": bool(region_state.get("entry_paid", false)),
	}
