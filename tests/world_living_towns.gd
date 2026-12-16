extends SceneTree

const WorldTravelSystemScript := preload("res://scripts/systems/world_travel_system.gd")
const WorldAtlasDataScript := preload("res://scripts/data/world_atlas_data.gd")
const OrthoTownGeneratorScript := preload("res://scripts/world/ortho_town_generator.gd")
const RegionTownMapScript := preload("res://scripts/world/region_town_map.gd")


func _init() -> void:
	call_deferred("_run")


func _fail(msg: String) -> void:
	push_error("ASSERT FAILED: " + msg)
	printerr("ASSERT FAILED: " + msg)
	quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)


func _run() -> void:
	var gs: Node = root.get_node_or_null("GameState")
	_check(gs != null, "GameState missing")

	gs.start_new_game(20261216, 512, 5)
	_check(int(gs.current_era) == 0, "Should start at Era 0")
	_check(not bool(gs.gm_full_map_unlocked), "gm_full_map_unlocked starts false")
	_check(not WorldTravelSystemScript.is_world_unlocked(gs), "World locked at Era 0 before GM unlock")
	_check(not gs.is_cell_explored(Vector2i(10, 10)), "Corner cell starts under fog")
	_check(gs.npc_settlements.size() == 5, "Should spawn 5 neighbor settlements")
	_check((gs.npc_settlements[0].get("buildings", []) as Array).size() >= 9, "Neighbor settlements should cluster 9+ buildings")

	# GM Unlock Full Map in Era 0
	var res: Dictionary = gs.gm_unlock_full_map()
	_check(bool(res.get("ok", false)), "gm_unlock_full_map returns ok")
	_check(bool(gs.gm_full_map_unlocked), "gm_full_map_unlocked becomes true")
	_check(gs.fog_of_war.all_revealed, "Fog all_revealed becomes true")
	_check(gs.is_cell_explored(Vector2i(10, 10)), "Corner cell explored after unlock")
	_check(gs.is_cell_visible(Vector2i(500, 500)), "Far cell visible after unlock")
	_check(WorldTravelSystemScript.is_world_unlocked(gs), "Atlas unlocked in Era 0 after GM unlock")

	for s in gs.npc_settlements:
		_check(String(s.get("contact_stage", "")) == "established", "Neighbor contact established after GM unlock")
	for rid in WorldAtlasDataScript.ORDERED_REGION_IDS:
		var st: Dictionary = gs.unlocked_regions.get(rid, {})
		_check(bool(st.get("entered", false)) and bool(st.get("teleport_active", false)), "Region unlocked: " + rid)

	# Save/load preserves full reveal
	var payload: Dictionary = gs.export_save_payload()
	_check(gs.import_save_payload(payload), "Save/load roundtrip ok")
	_check(bool(gs.gm_full_map_unlocked) and gs.fog_of_war.all_revealed, "GM full map persists across save/load")

	# Town entry hooks in Era 0 after GM unlock
	_check(gs.enter_region_town("city_wangjiang"), "Can enter city_wangjiang right away")
	gs.exit_region_town()
	var n_uid: int = int(gs.npc_settlements[0].get("uid", -1))
	_check(gs.enter_neighbor_village(n_uid), "Can enter neighbor village right away")
	gs.exit_region_town()

	# Density & bounds assertions across all 4 town tiers
	var td_village: Dictionary = OrthoTownGeneratorScript.generate_town({
		"id": "neighbor_1", "name": "清河古村", "type": "neighbor_village", "neighbor_uid": n_uid
	}, {})
	var cnt_v: int = (td_village.buildings as Array).size() + (td_village.farms as Array).size() + (td_village.yards as Array).size() + (td_village.trees as Array).size()
	_check(cnt_v >= 36, "Neighbor village total placements >= 36, got %d" % cnt_v)
	_check((td_village.npcs as Array).size() >= 24, "Neighbor village NPCs >= 24")

	var td_post: Dictionary = OrthoTownGeneratorScript.generate_town(WorldAtlasDataScript.get_region("post_yunling"), {"teleport_active": true, "entry_paid": true})
	var cnt_p: int = (td_post.buildings as Array).size() + (td_post.farms as Array).size() + (td_post.yards as Array).size() + (td_post.trees as Array).size()
	_check(cnt_p >= 45, "Outpost total placements >= 45, got %d" % cnt_p)
	_check((td_post.npcs as Array).size() >= 28, "Outpost NPCs >= 28")

	var td_town: Dictionary = OrthoTownGeneratorScript.generate_town(WorldAtlasDataScript.get_region("town_qingxi"), {"teleport_active": true, "entry_paid": true})
	var cnt_t: int = (td_town.buildings as Array).size() + (td_town.farms as Array).size() + (td_town.yards as Array).size() + (td_town.trees as Array).size()
	_check(cnt_t >= 70, "Town total placements >= 70, got %d" % cnt_t)
	_check((td_town.npcs as Array).size() >= 38, "Town NPCs >= 38")

	var td_city: Dictionary = OrthoTownGeneratorScript.generate_town(WorldAtlasDataScript.get_region("city_wangjiang"), {"teleport_active": true, "entry_paid": true})
	var cnt_c: int = (td_city.buildings as Array).size() + (td_city.farms as Array).size() + (td_city.yards as Array).size() + (td_city.trees as Array).size()
	_check(cnt_c >= 100, "City total placements >= 100, got %d" % cnt_c)
	_check((td_city.npcs as Array).size() >= 48, "City NPCs >= 48")

	var plaques_found: Array[String] = []
	var wsz: Vector2 = td_city.world_size
	for b in td_city.buildings:
		var wx: float = float(b.get("wx", -1.0))
		var wy: float = float(b.get("wy", -1.0))
		_check(wx > 40.0 and wx < wsz.x - 40.0 and wy > 40.0 and wy < wsz.y - 40.0, "Building in bounds: " + str(b.get("name", "")))
		var pl: String = str(b.get("plaque", ""))
		if not pl.is_empty():
			plaques_found.append(pl)
	_check(plaques_found.has("任务堂") and plaques_found.has("万宝阁"), "Expected diegetic plaques 任务堂 & 万宝阁")

	# Instantiate RegionTownMap cleanly
	var town_map := RegionTownMapScript.new()
	root.add_child(town_map)
	town_map.load_town(WorldAtlasDataScript.get_region("city_wangjiang"), {"teleport_active": true, "entry_paid": true})
	await process_frame
	await process_frame
	town_map.queue_free()
	await process_frame

	print("ALL LIVING TOWNS & GM UNLOCK TESTS PASSED! (village=%d outpost=%d town=%d city=%d)" % [cnt_v, cnt_p, cnt_t, cnt_c])
	quit(0)
