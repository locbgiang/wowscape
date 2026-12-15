extends SceneTree

var test_path := "user://fishing_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 0)
	legacy.set_value("progress", "bank_logs", 4)
	legacy.set_value("progress", "woodcutting_xp", 100)
	legacy.set_value("progress", "firemaking_xp", 40)
	if not _check(legacy.save(test_path) == OK, "Could not create legacy save"):
		return
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)
	if not _check(player.fishing_xp == 0 and player.cooking_xp == 0 and player.bank_logs == 4, "Old saves should retain progress and start new skills at zero"):
		return
	player._start_fishing()
	if not _check(not player.fishing, "Fishing should require proximity"):
		return
	player.global_position = Vector3(-13, 0.05, 11)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_fishing()
	if not _check(not player.fishing, "Shrimp require a fishing net"):
		return
	player._add_items("fishing_net",1)
	player.camera.look_at(world.get_node("FishingSpot").global_position)
	await _frames(2)
	player._interact(player.camera.unproject_position(world.get_node("FishingSpot").global_position))
	if not _check(player.fishing, "Aiming at the fishing spot should start fishing from shore"):
		return
	await _frames(135)
	if not _check(player.inventory_slots.count("raw_fish") == 1 and player.fishing_xp == 10, "A completed catch should give fish and XP"):
		return
	Input.action_press("move_left")
	await _frames(2)
	Input.action_release("move_left")
	if not _check(not player.fishing, "Movement should cancel fishing"):
		return
	player.global_position = Vector3(-13, 0.05, 11)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_logs(1)
	player._light_fire()
	await _frames(3)
	var fires := get_nodes_in_group("fires")
	if not _check(fires.size() == 1, "A fire should be available for cooking"):
		return
	var fire: Node3D = fires[0]
	var raw_slot: int = player.inventory_slots.find("raw_fish")
	_click(player.inventory_buttons[raw_slot])
	if not _check(player.selected_fish_slot == raw_slot, "Clicking raw fish should select it"):
		return
	player.global_position = Vector3(-5, 0.05, 0)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._cook_fish(fire)
	if not _check(player.inventory_slots[raw_slot] == "raw_fish" and player.cooking_xp == 0, "A distant fire must not cook fish"):
		return
	player.global_position = Vector3(-13, 0.05, 11)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.camera.look_at(fire.global_position + Vector3(0, 0.5, 0))
	await _frames(2)
	_click_at(player.camera.unproject_position(fire.global_position + Vector3(0, 0.5, 0)))
	if not _check(player.inventory_slots[raw_slot] == "cooked_fish" and player.cooking_xp == 30, "Selecting fish and clicking a fire should cook that fish"):
		return
	player._add_items("raw_fish", 1)
	player._add_logs(1)
	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_bank()
	player._deposit_logs()
	if not _check(player.bank_raw_fish == 1 and player.bank_cooked_fish == 1 and player.bank_logs == 5, "Deposit should bank each item type"):
		return
	var saved_bank := ConfigFile.new()
	if not _check(saved_bank.load(test_path) == OK and saved_bank.get_value("progress", "bank_raw_fish") == 1 and saved_bank.get_value("progress", "bank_cooked_fish") == 1, "Fish bank balances should be saved"):
		return
	player._withdraw_fish("raw_fish")
	player._withdraw_fish("cooked_fish")
	if not _check(player.inventory_slots.count("raw_fish") == 1 and player.inventory_slots.count("cooked_fish") == 1 and player.bank_raw_fish == 0 and player.bank_cooked_fish == 0, "Fish withdrawals should restore the correct types"):
		return
	player._close_bank()
	player._add_logs(25)
	player.global_position = Vector3(-13, 0.05, 11)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_fishing()
	if not _check(not player.fishing and player.fishing_xp == 10, "Mixed items should fill inventory and prevent fishing"):
		return
	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.start_chopping(world.get_node("Tree"))
	if not _check(player.chopping_tree == null, "A full mixed inventory must not start chopping"):
		return
	player._save_progress()
	world.queue_free()
	await process_frame

	var reloaded := preload("res://scenes/main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	if not _check(not restored.saving_blocked and restored.fishing_xp == 10 and restored.cooking_xp == 30 and restored.inventory_slots.count("raw_fish") == 1 and restored.inventory_slots.count("cooked_fish") == 1 and restored.logs == 25 and restored.bank_logs == 5, "Fish, skills, logs and bank should survive reload"):
		return
	restored.global_position = Vector3(-10.8, 0.05, -2)
	restored.velocity = Vector3.ZERO
	await _frames(15)
	restored._open_bank()
	restored._deposit_logs()
	reloaded.queue_free()
	await process_frame

	var bank_reload := preload("res://scenes/main.tscn").instantiate()
	var banker = bank_reload.get_node("Player")
	banker.save_path = test_path
	root.add_child(bank_reload)
	if not _check(banker.bank_raw_fish == 1 and banker.bank_cooked_fish == 1 and banker.bank_logs == 30 and banker.cooking_xp == 30, "Banked fish and skill XP should survive reload"):
		return
	banker.global_position = Vector3(-10.8, 0.05, -2)
	banker.velocity = Vector3.ZERO
	await _frames(15)
	banker._open_bank()
	banker._withdraw_fish("raw_fish")
	banker._withdraw_logs()
	banker._withdraw_fish("cooked_fish")
	if not _check(banker.logs == 26 and banker.inventory_slots.count("raw_fish") == 1 and banker.bank_logs == 4 and banker.bank_cooked_fish == 1, "Withdrawals must respect shared inventory capacity"):
		return
	bank_reload.queue_free()
	await process_frame

	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read save"):
		return
	invalid.set_value("progress", "fishing_xp", -1)
	if not _check(invalid.save(test_path) == OK, "Could not write invalid save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Invalid Fishing XP should disable saving"):
		return
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "fishing_xp") == -1, "Invalid save should not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Fishing and cooking tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _click(button: Button) -> void:
	_click_at(button.get_global_rect().get_center())


func _click_at(position: Vector2) -> void:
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
