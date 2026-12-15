extends SceneTree

var test_path := "user://inventory_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 3)
	legacy.set_value("progress", "bank_logs", 4)
	legacy.set_value("progress", "woodcutting_xp", 25)
	legacy.set_value("progress", "firemaking_xp", 0)
	if not _check(legacy.save(test_path) == OK, "Could not create legacy save"):
		return
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)

	await _drag(player.inventory_buttons[0], player.inventory_buttons[10])
	if not _check(player.inventory_slots[10] == "tinderbox" and player.inventory_slots[0] == "", "Dragging to an empty slot should move the tinderbox"):
		return
	await _drag(player.inventory_buttons[1], player.inventory_buttons[0])
	if not _check(player.inventory_slots[0] == "log" and player.inventory_slots[1] == "", "Dragging a log should move it without compacting"):
		return
	await _drag(player.inventory_buttons[10], player.inventory_buttons[2])
	if not _check(player.inventory_slots[2] == "tinderbox" and player.inventory_slots[10] == "log", "Dropping on an occupied slot should swap items"):
		return
	if not _check(player.logs == 3 and player.firemaking_xp == 0, "Dragging must not consume or use items"):
		return
	await _drag(player.inventory_buttons[1], player.inventory_buttons[2])
	if not _check(player.inventory_slots[1] == "" and player.inventory_slots[2] == "tinderbox", "Dragging an empty slot must not move an item"):
		return
	world.queue_free()
	await process_frame

	var reloaded := preload("res://scenes/main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	await _frames(15)
	if not _check(restored.inventory_slots[0] == "log" and restored.inventory_slots[1] == "" and restored.inventory_slots[2] == "tinderbox" and restored.inventory_slots[10] == "log", "Slot positions should survive reload"):
		return
	_click(restored.inventory_buttons[2])
	_click(restored.inventory_buttons[10])
	if not _check(restored.inventory_slots[10] == "" and restored.inventory_slots[0] == "log" and restored.logs == 2 and restored.firemaking_xp == 40, "Using a moved tinderbox on a specific log should consume that slot"):
		return
	restored._drop_logs()
	if not _check(restored.inventory_slots[2] == "tinderbox" and restored.inventory_slots.count("log") == 0, "Dropping logs should preserve the moved tinderbox"):
		return
	restored.global_position = Vector3(-5, 0.05, -2.5)
	restored.velocity = Vector3.ZERO
	await _frames(15)
	restored.inventory_slots[1] = "axe"
	restored.start_chopping(reloaded.get_node("Tree"))
	restored.chop_time = 0.0
	await _frames(2)
	if not _check(restored.inventory_slots[0] == "log" and restored.inventory_slots[2] == "tinderbox", "Harvesting should fill an empty slot without moving other items"):
		return
	restored.global_position = Vector3(-10.8, 0.05, -2)
	restored.velocity = Vector3.ZERO
	await _frames(15)
	restored._open_bank()
	restored._deposit_logs()
	restored._withdraw_logs()
	if not _check(restored.inventory_slots[2] == "tinderbox" and restored.inventory_slots.count("log") == 5, "Withdrawals should fill empty slots without moving the tinderbox"):
		return
	restored._deposit_logs()
	if not _check(restored.inventory_slots[2] == "tinderbox" and restored.inventory_slots.count("log") == 0, "Depositing should preserve the moved tinderbox"):
		return
	reloaded.queue_free()
	await process_frame

	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read save"):
		return
	invalid.set_value("progress", "inventory_slots", PackedStringArray(["invalid"]))
	if not _check(invalid.save(test_path) == OK, "Could not create invalid save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Invalid saved slots should block saving"):
		return
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "inventory_slots") == PackedStringArray(["invalid"]), "Invalid inventory saves should not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Inventory tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _motion(position: Vector2, mask: int = 0, relative: Vector2 = Vector2.ZERO) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.relative = relative
	event.button_mask = mask
	root.push_input(event, true)


func _mouse_button(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = position
	event.global_position = position
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(event, true)


func _click(button: Button) -> void:
	var position := button.get_global_rect().get_center()
	_motion(position)
	_mouse_button(position, true)
	_mouse_button(position, false)


func _drag(source: Button, target: Button) -> void:
	var from := source.get_global_rect().get_center()
	var to := target.get_global_rect().get_center()
	_motion(from)
	_mouse_button(from, true)
	_motion(from + Vector2(12, 0), MOUSE_BUTTON_MASK_LEFT, Vector2(12, 0))
	await process_frame
	_motion(to, MOUSE_BUTTON_MASK_LEFT, to - from)
	await process_frame
	_mouse_button(to, false)
	await process_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
