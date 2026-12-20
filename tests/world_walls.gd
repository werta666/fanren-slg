extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/world_walls.gd

const WALLS = preload("res://scripts/world/wall_sprites.gd")
const TIERS := ["village", "town", "city", "cave", "sect"]
const TOWERS := ["village_militia_yard", "town_constable", "city_wall_gate", "cave_guard_formation", "sect_sword_terrace"]
var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(45.0).timeout.connect(func() -> void: quit(1))


func _check(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		push_error(label)


func _check_textures(key: String) -> void:
	var icon := load("res://assets/sprites/%s.png" % key) as Texture2D
	_check(icon != null and icon.get_size() == Vector2(128, 128), key + " icon")
	for mask in 16:
		var tex := WALLS.get_tex(key, mask)
		if tex == null:
			_check(false, "%s missing mask %d" % [key, mask])
			continue
		var img := tex.get_image()
		var rect := img.get_used_rect()
		_check(img.get_size() == Vector2i(128, 128) and rect.has_point(Vector2i(WALLS.ANCHOR)),
				"%s mask %d wrong size or base" % [key, mask])
		_check(Rect2i(1, 1, 126, 126).encloses(rect), "%s mask %d clipped" % [key, mask])


func _check_drag(world, state, p: Vector2i) -> void:
	var middle := p + Vector2i.RIGHT
	var start := middle + Vector2i.RIGHT
	var obstacle: Dictionary = state.place_building("hut", middle, true)
	var stone: Dictionary = state.place_building("city_wall", p + Vector2i.DOWN, true)
	if obstacle.is_empty() or stone.is_empty():
		_check(false, "Could not set up mixed wall drag")
		return
	var cells: Array = world._wall_line_cells(start, p)
	state.resources.wood = 12
	state.resources.stone = 12
	var planned: Dictionary = world.get_wall_preview_cells("village_wall", cells)
	_check(planned.size() == 1 and planned.has(start), "Reverse drag should spend wood from start")
	state.resources.wood = 24
	planned = world.get_wall_preview_cells("village_wall", cells)
	_check(planned.size() == 2 and not planned.has(middle), "Blocked plot in preview")
	_check(world.get_wall_mask_preview(p, planned) == 4, "Mixed wall preview beside hut")
	world.start_build_mode("village_wall")
	var adjacent: Sprite2D = world._building_nodes[stone.uid].get_node("Sprite")
	world._show_wall_preview(planned)
	_check(adjacent.texture == WALLS.get_tex("bldg_city_wall", 8), "Existing wall preview")
	world._show_wall_preview({})
	_check(adjacent.texture == WALLS.get_tex("bldg_city_wall", 0), "Restore existing wall")
	world._wall_drag_start = start
	world._update_wall_drag(p)
	world._commit_wall_line()
	world.cancel_build_mode()
	_check(world.get_wall_mask_at(p) == 4 and world.get_wall_mask_at(start) == 0, "Drag through hut")
	_check(world.get_wall_mask_at(p + Vector2i.DOWN) == 8, "Mixed wall reciprocal connection")
	_check(state.resources.wood == 0 and state.resources.stone == 0, "Drag cost")
	var sprite: Sprite2D = world._building_nodes[obstacle.uid].get_node("Sprite")
	_check(state.transmute_building(obstacle.uid, "village_watchtower", true), "Convert to tower")
	_check(sprite.has_node("WallJoin_1_0") and sprite.has_node("WallJoin_-1_0"), "Two-sided tower")
	_check(world.get_wall_mask_at(p) == 5, "Mixed corner into tower")
	_check(state.transmute_building(obstacle.uid, "hut", true), "Convert back to hut")
	_check(not sprite.has_node("WallJoin_1_0") and not sprite.has_node("WallJoin_-1_0"), "Old tower joins")


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	var state := root.get_node("GameState")
	state.start_new_game(120314, 512, 0)
	state.set_speed(0)
	var p := Vector2i.ZERO
	# Use an empty plot, including the sides of a 2x2 building.
	for x in range(-8, 7):
		for y in range(-8, 7):
			var candidate: Vector2i = state.valley_center + Vector2i(x, y)
			if state._footprint_block_reason("city_wall_gate", candidate, "bldg_city_wall_gate") != "":
				continue
			if state.plot_block_reason(candidate + Vector2i(2, 0)) == "" and state.plot_block_reason(candidate + Vector2i(0, 2)) == "":
				p = candidate
				break
		if p != Vector2i.ZERO:
			break
	if p == Vector2i.ZERO or change_scene_to_file("res://scenes/world/world_scene.tscn") != OK:
		quit(1)
		return
	await scene_changed
	var world = current_scene
	for i in TIERS.size():
		var bid: String = TIERS[i] + "_wall"
		var key := "bldg_" + bid
		_check_textures(key)
		var large: bool = world._is_building_large(TOWERS[i])
		var q := p + Vector2i.RIGHT * (2 if large else 1)
		var wall: Dictionary = state.place_building(bid, q, true)
		if wall.is_empty():
			_check(false, "Could not place " + bid)
			break
		var sprite: Sprite2D = world._building_nodes[wall.uid].get_node("Sprite")
		_check(sprite.texture == WALLS.get_tex(key, 0), "Isolated " + bid)
		var tower: Dictionary = state.place_building(TOWERS[i], p, true, i % 2 == 0)
		if tower.is_empty():
			_check(false, "Could not place " + TOWERS[i])
			break
		_check(sprite.texture == WALLS.get_tex(key, 2), "Missing join " + bid)
		_check(world.get_wall_mask_preview(q, {q + Vector2i.DOWN: true}) == 6, "Turn preview " + bid)
		var tower_sprite: Sprite2D = world._building_nodes[tower.uid].get_node("Sprite")
		var link := tower_sprite.get_node_or_null("WallJoin_1_0") as Sprite2D
		_check(link != null and link.show_behind_parent and link.texture == WALLS.get_tex(key, 3), "Return " + bid)
		state.demolish_building(wall.uid, 0)
		_check(not tower_sprite.has_node("WallJoin_1_0"), "Stale return " + bid)
		world.start_build_mode(bid)
		world._show_wall_preview({q: true})
		link = tower_sprite.get_node_or_null("WallJoin_1_0") as Sprite2D
		_check(link != null and link.modulate.a < 1.0 and link.texture == WALLS.get_tex(key, 3), "Preview join " + bid)
		world.cancel_build_mode()
		_check(not tower_sprite.has_node("WallJoin_1_0"), "Stale preview " + bid)
		var r := p + Vector2i.DOWN * (2 if large else 1)
		wall = state.place_building(bid, r, true)
		world._sync_all_buildings()
		tower_sprite = world._building_nodes[tower.uid].get_node("Sprite")
		sprite = world._building_nodes[wall.uid].get_node("Sprite")
		_check(tower_sprite.has_node("WallJoin_0_1") and sprite.texture == WALLS.get_tex(key, 8), "Rebuilt join " + bid)
		state.demolish_building(tower.uid, 0)
		_check(sprite.texture == WALLS.get_tex(key, 0), "Stale connection " + bid)
		state.demolish_building(wall.uid, 0)
		await process_frame
	if not failed:
		_check_drag(world, state, p)
	if not failed:
		print("World walls passed: 5 icons, 80 atlas frames, connections, drag, rebuild, conversion and removal.")
	quit(1 if failed else 0)
