extends SceneTree

var test_path := "user://combat_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 0)
	legacy.set_value("progress", "bank_logs", 4)
	legacy.set_value("progress", "woodcutting_xp", 100)
	if not _check(legacy.save(test_path) == OK, "Could not create legacy save"):
		return
	var world := preload("res://main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	var goblin = world.get_node("Goblin")
	await _frames(15)
	if not _check(player.health == 10 and player.attack_xp == 0 and player.bank_logs == 4, "Old saves should start combat at full health without losing progress"):
		return
	player.global_position = goblin.home + Vector3(0, 0.05, -5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	goblin.engage(player)
	await _frames(8)
	if not _check(goblin.walk_phase > 0.0 and goblin.model.position.y > 0.0, "A pursuing goblin should animate while moving"):
		return
	goblin.reset_health()
	await _frames(15)
	if not _check(is_zero_approx(goblin.model.position.y) and is_zero_approx(goblin.model.rotation.z), "A stopped goblin should settle back into its idle pose"):
		return
	player._start_combat(goblin)
	if not _check(player.combat_target == null and goblin.health == 15, "A distant goblin should not be attacked"):
		return
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_items("cooked_fish", 3)
	player._update_skills_ui()
	var food_slot: int = player.inventory_slots.find("cooked_fish")
	_click(player.inventory_buttons[food_slot])
	if not _check(player.health == 10 and player.inventory_slots.count("cooked_fish") == 3, "Food must not be consumed at full health"):
		return
	player.camera.look_at(goblin.global_position + Vector3(0, 0.8, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(goblin.global_position + Vector3(0, 0.8, 0)))
	if not _check(player.combat_target == goblin, "Aiming at a nearby goblin should start combat"):
		return
	player.player_attack_time = 0.7
	goblin.attack_time = 0.25
	player._start_combat(goblin)
	if not _check(is_equal_approx(player.player_attack_time, 0.7) and is_equal_approx(goblin.attack_time, 0.25), "Repeated clicks must not reset attack timers"):
		return
	player.player_attack_time = 0.0
	goblin.attack_time = 100.0
	player.combat_rng.seed = 1
	await _frames(2)
	if not _check(goblin.health == 12 and player.attack_xp == 12, "A hit should damage the goblin and award Attack XP"):
		return
	player.player_attack_time = 100.0
	goblin.attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(2)
	goblin.attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(2)
	if not _check(player.health == 6 and player.combat_target == goblin, "The engaged goblin should deal damage"):
		return
	_click(player.inventory_buttons[food_slot])
	if not _check(player.health == 9 and player.inventory_slots.count("cooked_fish") == 2 and player.combat_target == goblin, "Eating should heal during combat without disengaging"):
		return
	food_slot = player.inventory_slots.find("cooked_fish")
	_click(player.inventory_buttons[food_slot])
	if not _check(player.health == 10 and player.inventory_slots.count("cooked_fish") == 1, "Healing should be capped at maximum health"):
		return
	food_slot = player.inventory_slots.find("cooked_fish")
	_click(player.inventory_buttons[food_slot])
	if not _check(player.inventory_slots.count("cooked_fish") == 1, "Food should remain at full health"):
		return

	for i in 4:
		player.player_attack_time = 0.0
		goblin.attack_time = 100.0
		player.combat_rng.seed = 1
		await _frames(2)
	if not _check(goblin.health == 0 and player.attack_xp == 60 and player.combat_target == null and goblin.marker.visible, "Defeat should award XP, stop combat and show the defeated state"):
		return
	player._start_combat(goblin)
	if not _check(player.combat_target == null, "A defeated goblin cannot be attacked"):
		return
	if not _check(goblin.respawn_time > 7.0, "Goblin respawn should take eight seconds"):
		return
	goblin.respawn_time = 0.01
	await _frames(3)
	if not _check(goblin.health == 15 and goblin.appearance.visible, "Goblin should respawn at full health"):
		return
	player._start_combat(goblin)
	goblin.attack_time = 100.0
	player.combat_rng.seed = 1
	await _frames(145)
	if not _check(goblin.health == 9 and player.attack_xp == 84, "Combat should continue with repeated timed attacks"):
		return
	Input.action_press("move_left")
	await _frames(2)
	Input.action_release("move_left")
	if not _check(player.combat_target == null and goblin.target == player, "Movement should disengage while the goblin continues pursuing"):
		return
	player.velocity = Vector3.ZERO
	await _frames(5)
	player._start_combat(goblin)
	player.health = 2
	player.player_attack_time = 100.0
	goblin.attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(3)
	if not _check(player.health == 10 and player.combat_target == null and player.global_position.distance_to(player.spawn_position) < 0.5 and goblin.health == 15 and player.inventory_slots.count("cooked_fish") == 1, "Death should respawn the player with items and reset the goblin"):
		return
	world.queue_free()
	await process_frame

	var reloaded := preload("res://main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	if not _check(restored.health == 10 and restored.attack_xp == 84 and restored.bank_logs == 4 and restored.inventory_slots.count("cooked_fish") == 1, "Combat progress, health and items should survive reload"):
		return
	restored.health = 7
	restored._save_progress()
	reloaded.queue_free()
	await process_frame
	var damaged_world := preload("res://main.tscn").instantiate()
	var damaged = damaged_world.get_node("Player")
	damaged.save_path = test_path
	root.add_child(damaged_world)
	if not _check(damaged.health == 7 and damaged.attack_xp == 84, "Remaining health should survive reload"):
		return
	damaged_world.queue_free()
	await process_frame

	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read save"):
		return
	invalid.set_value("progress", "health", 0)
	if not _check(invalid.save(test_path) == OK, "Could not write invalid save"):
		return
	var bad_world := preload("res://main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Invalid health should disable saving"):
		return
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "health") == 0, "Invalid save should not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Combat tests passed.")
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
