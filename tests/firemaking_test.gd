extends SceneTree

var test_path := "user://firemaking_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 4)
	legacy.set_value("progress", "bank_logs", 8)
	legacy.set_value("progress", "woodcutting_xp", 125)
	if not _check(legacy.save(test_path) == OK, "Could not create legacy save"):
		return
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)
	if not _check(player.logs == 4 and player.bank_logs == 8 and player.woodcutting_xp == 125 and player.firemaking_xp == 0, "Legacy saves should retain progress and start Firemaking at zero"):
		return
	player.global_position.y = 3.0
	player.velocity = Vector3.ZERO
	await _frames(3)
	player._light_fire()
	if not _check(player.logs == 4 and player.firemaking_xp == 0 and get_nodes_in_group("fires").is_empty(), "A fire cannot be lit in midair"):
		return
	player.global_position = Vector3(-5, 0.05, 0)
	player.velocity = Vector3.ZERO
	await _frames(15)

	var press := InputEventKey.new()
	press.physical_keycode = KEY_F
	press.pressed = true
	player._unhandled_input(press)
	if not _check(player.logs == 4 and player.firemaking_xp == 0, "F should not light a fire"):
		return
	_click(player.inventory_buttons[1])
	if not _check(player.logs == 4 and player.firemaking_xp == 0, "A log alone should not light a fire"):
		return
	_click(player.inventory_buttons[0])
	if not _check(player.tinderbox_selected and player.inventory_buttons[0].button_pressed, "Selecting the tinderbox should visibly select it"):
		return
	_click(player.inventory_buttons[1])
	if not _check(player.logs == 3 and player.firemaking_xp == 40 and get_nodes_in_group("fires").size() == 1 and not player.tinderbox_selected, "Using tinderbox on a log should create a fire and consume only the log"):
		return
	if not _check(get_nodes_in_group("fires")[0].time_left > 29.0, "Fires should last 30 seconds"):
		return
	if not _check(player._level_for_xp(player.firemaking_xp) == 1, "40 XP should remain level 1"):
		return
	player._light_fire()
	if not _check(player.logs == 3 and player.firemaking_xp == 40 and get_nodes_in_group("fires").size() == 1, "A nearby fire should prevent another fire"):
		return

	player.global_position = Vector3(-13, -2, 18)
	player.velocity = Vector3.ZERO
	await _frames(5)
	player._light_fire()
	if not _check(player.logs == 3 and player.firemaking_xp == 40 and get_nodes_in_group("fires").size() == 1, "Swimming must not consume logs or award XP"):
		return
	player.global_position = Vector3(-3, 0.05, 0)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._remove_all_logs()
	player._light_fire()
	if not _check(player.firemaking_xp == 40 and get_nodes_in_group("fires").size() == 1, "Lighting requires an inventory log"):
		return
	player._add_logs(3)
	player._light_fire()
	player.global_position = Vector3(-1, 0.05, 0)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._light_fire()
	if not _check(player.logs == 1 and player.firemaking_xp == 120 and player._level_for_xp(player.firemaking_xp) == 2, "Firemaking XP should gain levels at the shared threshold"):
		return
	if not _check(player.save_label.text == "Progress saved.", "Firemaking should save progress"):
		return

	var fire = get_nodes_in_group("fires")[0]
	fire.time_left = 0.01
	await create_timer(0.1).timeout
	if not _check(not is_instance_valid(fire), "Fires should expire"):
		return
	world.queue_free()
	await process_frame

	var restored_world := preload("res://scenes/main.tscn").instantiate()
	var restored = restored_world.get_node("Player")
	restored.save_path = test_path
	root.add_child(restored_world)
	if not _check(restored.logs == 1 and restored.bank_logs == 8 and restored.woodcutting_xp == 125 and restored.firemaking_xp == 120, "Reload should preserve both skills and inventory"):
		return
	if not _check(get_nodes_in_group("fires").is_empty(), "Temporary fires should not persist"):
		return
	restored_world.queue_free()
	await process_frame

	legacy.set_value("progress", "logs", 28)
	if not _check(legacy.save(test_path) == OK, "Could not create full legacy save"):
		return
	var migrated_world := preload("res://scenes/main.tscn").instantiate()
	var migrated = migrated_world.get_node("Player")
	migrated.save_path = test_path
	root.add_child(migrated_world)
	if not _check(migrated.logs == 27 and migrated.bank_logs == 9 and not migrated.saving_blocked, "Migration should move one log to the bank"):
		return
	var migrated_save := ConfigFile.new()
	if not _check(migrated_save.load(test_path) == OK and migrated_save.get_value("progress", "logs") == 27 and migrated_save.get_value("progress", "bank_logs") == 9, "Migration should be saved immediately"):
		return
	migrated_world.queue_free()
	await process_frame
	var migrated_again := preload("res://scenes/main.tscn").instantiate()
	var migrated_player = migrated_again.get_node("Player")
	migrated_player.save_path = test_path
	root.add_child(migrated_again)
	if not _check(migrated_player.logs == 27 and migrated_player.bank_logs == 9, "Reloading a migrated save must not move another log"):
		return
	migrated_again.queue_free()
	await process_frame

	legacy.set_value("progress", "firemaking_xp", -1)
	if not _check(legacy.save(test_path) == OK, "Could not create invalid save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Invalid Firemaking XP should disable saving"):
		return
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "firemaking_xp") == -1, "Invalid save should not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Firemaking tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _click(button: Button) -> void:
	var position := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion, true)
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = position
	event.global_position = position
	event.pressed = true
	root.push_input(event, true)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
