extends SceneTree
## godot --headless --fixed-fps 60 --script res://tests/ui_flow.gd

var failed := false


func _initialize() -> void:
	_run.call_deferred()
	create_timer(30.0).timeout.connect(func() -> void:
		push_error("UI test timed out")
		quit(1)
	)


func _check(ok: bool, message: String) -> void:
	if not ok:
		failed = true
		push_error(message)


func _run() -> void:
	root.get_node("AudioManager").set_muted(true)
	var state = root.get_node("GameState")
	change_scene_to_file("res://scenes/ui/title_screen.tscn")
	await scene_changed
	var title = current_scene
	title._btn_load_game.pressed.emit()
	_check(title._modal_saveload.visible, "Load must be accessible from the first menu")
	title._modal_saveload._btn_close.pressed.emit()
	title._btn_new_game.pressed.emit()
	_check(title._setup.visible and not state.game_started, "New game should open setup first")
	title._seed_input.text = "315768"
	title._btn_size_512.pressed.emit()
	title._btn_neighbors_0.pressed.emit()
	title._btn_pace_epic.pressed.emit()
	title._setup.get_node("Actions/BtnBack").pressed.emit()
	_check(title._menu.visible and not title._setup.visible, "Back should restore the menu")
	title._btn_new_game.pressed.emit()
	title._setup.get_node("Actions/BtnStart").pressed.emit()
	title._cinematic_player.skip_transition()
	await scene_changed
	state.set_speed(0)
	_check(state.world_seed == 315768 and state.map_size == 512, "Setup lost seed or map size")
	_check(state.npc_settlements.is_empty() and state.era_pace_mult == 2.0, "Setup lost neighbors or pace")

	var hud = current_scene.hud_node
	state.deliver_harvest("wood", 30.0)
	await process_frame
	await process_frame
	var rows = hud._objectives_list
	_check(rows.get_child(0).get_child(0).text.contains("采石"), "Completed objectives must yield to pending ones")
	_check(rows.get_node("LblEraProgressReport").text.contains("1/30"), "Era report must reflect chosen pace")
	hud._btn_idle_workers.pressed.emit()
	for i in 4:
		await process_frame
	_check(hud._quick_dispatch_bar.visible and not hud._selection_panel.get_global_rect().intersects(hud._quick_dispatch_bar.get_global_rect()), "Dispatch overlaps individual orders")
	hud._nav_group_buttons.build.pressed.emit()
	var build = hud._panel_build
	_check(build.visible and hud._nav_member_hbox.visible, "Build tab should expose secondary navigation")
	build._road_tabs.get_node("BtnRoad_mud").pressed.emit()
	_check(build._active_road_id == "mud" and build._btn_cancel_road.visible, "Road selection not displayed")
	current_scene.world_scene.cancel_road_mode()
	_check(build._active_road_id.is_empty() and not build._btn_cancel_road.visible, "Stale road selection")
	build._road_tabs.get_node("BtnRoad_mud").pressed.emit()
	build._list_vbox.get_child(0).get_meta("action_btn").pressed.emit()
	_check(current_scene.world_scene.build_mode_id == "hut" and build._active_road_id.is_empty(), "Blueprint should replace road mode")
	hud._nav_group_buttons.people.pressed.emit()
	for i in 4:
		await process_frame
	_check(hud._panel_disciples.visible and not build.visible, "Roster switch failed")
	_check(not hud._panel_disciples.get_global_rect().intersects(hud._bottom_bar.get_global_rect()), "Dock overlaps roster")
	if not failed:
		print("UI flow checks passed")
	quit(1 if failed else 0)
