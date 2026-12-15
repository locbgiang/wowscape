extends SceneTree

var test_path := "user://banking_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)

	player._open_bank()
	if not _check(not player.bank_panel.visible, "Bank must not open from a distance"):
		return
	player.global_position = Vector3(-10.8, 0.05, -2)
	player.camera_pivot.rotation.y = PI/2
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.camera.look_at(world.get_node("BankChest").global_position + Vector3(0, 0.55, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(world.get_node("BankChest").global_position + Vector3(0, 0.55, 0)))
	if not _check(player.bank_panel.visible, "Aiming at a nearby chest should open the bank"):
		return
	if not _check(player.inventory_buttons[0].disabled, "Inventory interactions should be disabled while the bank is open"):
		return

	player._add_logs(25)
	player.woodcutting_xp = 125
	player._deposit_logs()
	if not _check(player.logs == 0 and player.bank_logs == 25, "Deposit should transfer all logs"):
		return
	player._add_logs(20)
	player._withdraw_logs()
	if not _check(player.logs == 27 and player.bank_logs == 18, "Withdrawal must respect available inventory slots"):
		return
	player._withdraw_logs()
	if not _check(player.logs == 27 and player.bank_logs == 18, "A full inventory must not withdraw logs"):
		return
	if not _check(player.save_label.text == "Progress saved.", "Transfer should save successfully"):
		return
	player.global_position = Vector3(-5, 0.05, 0)
	await _frames(3)
	if not _check(not player.bank_panel.visible, "Bank should close when leaving its range"):
		return
	if not _check(not player.inventory_buttons[0].disabled, "Inventory interactions should be restored after closing the bank"):
		return
	player._deposit_logs()
	if not _check(player.logs == 27 and player.bank_logs == 18, "Transfers must not work while the bank is closed"):
		return
	world.queue_free()
	await process_frame

	var reloaded := preload("res://scenes/main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	await _frames(2)
	if not _check(restored.logs == 27 and restored.bank_logs == 18 and restored.woodcutting_xp == 125, "Inventory, bank, and XP should survive a reload"):
		return
	restored._drop_logs()
	reloaded.queue_free()
	await process_frame
	var after_drop := preload("res://scenes/main.tscn").instantiate()
	var dropped = after_drop.get_node("Player")
	dropped.save_path = test_path
	root.add_child(after_drop)
	await _frames(2)
	if not _check(dropped.logs == 0 and dropped.bank_logs == 18 and dropped.woodcutting_xp == 125, "Dropping logs should be saved without changing bank or XP"):
		return
	dropped.global_position = Vector3(-5, 0.05, -2.5)
	dropped.velocity = Vector3.ZERO
	await _frames(15)
	dropped._add_items("axe",1)
	dropped.start_chopping(after_drop.get_node("Tree"))
	dropped.chop_time = 0.0
	await _frames(2)
	if not _check(dropped.logs == 1 and dropped.woodcutting_xp == 150, "Chopping should add a log and XP"):
		return
	after_drop.queue_free()
	await process_frame
	var after_chop := preload("res://scenes/main.tscn").instantiate()
	var chopped = after_chop.get_node("Player")
	chopped.save_path = test_path
	root.add_child(after_chop)
	if not _check(chopped.logs == 1 and chopped.bank_logs == 18 and chopped.woodcutting_xp == 150, "Chopping should save logs and XP"):
		return
	after_chop.queue_free()
	await process_frame

	var invalid := ConfigFile.new()
	invalid.set_value("progress", "logs", 29)
	invalid.set_value("progress", "bank_logs", 17)
	invalid.set_value("progress", "woodcutting_xp", 125)
	if not _check(invalid.save(test_path) == OK, "Test should write an invalid save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Invalid progress should disable saving"):
		return
	bad_player.logs = 2
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "logs") == 29, "Invalid save must not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Banking and persistence tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
