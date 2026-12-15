extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)
	var demo = player.demo
	if not _check(player.is_on_floor() and not player.swimming and player.position.z > 13, "Arrival should be on the pier"):
		return
	_press(KEY_TAB)
	if not _check(demo.target == null, "The cave must be out of range from the harbor"):
		return
	Input.action_press("move_forward")
	# The longer landing adds ten metres before the original pier.
	for frame in 190:
		await physics_frame
		if not _check(not player.swimming, "The full landing should stay above the water"):
			return
		if player.position.z < 10:
			break
	Input.action_release("move_forward")
	if not _check(player.position.z < 11 and not player.swimming, "The pier must lead onto dry land"):
		return
	var first = world.get_node("Goblin")
	var second = world.get_node("Goblin2")
	var third = world.get_node("Goblin3")
	player.position = Vector3(-8, 0.05, 6)
	player.velocity = Vector3.ZERO
	first.position = Vector3(-8, 0.05, 4.4)
	second.position = Vector3(-10, 0.05, 3)
	third.position = Vector3(-12, 0.05, 0)
	await _frames(15)
	_press(KEY_TAB)
	await _frames(2)
	if not _check(demo.target == first and demo.target_ring.visible and player.combat_target == null and first.target == null, "Tab should mark the nearest enemy without pulling it"):
		return
	_press(KEY_TAB)
	if not _check(demo.target == second, "Tab should advance and skip an occluded enemy"):
		return
	_press(KEY_TAB, true)
	if not _check(demo.target == first, "Shift+Tab should reverse selection"):
		return
	_press(KEY_R)
	if not _check(player.combat_target == first, "R should engage the selected enemy"):
		return
	_press(KEY_ESCAPE)
	if not _check(player.combat_target == null and demo.target == null and first.target == player, "Escape should stop attacks without cancelling pursuit"):
		return
	first.take_damage(first.health)
	await _frames(2)
	_press(KEY_TAB)
	if not _check(demo.target == second, "Defeated enemies cannot be selected"):
		return
	_press(KEY_TAB)
	if not _check(demo.target == second, "A goblin behind another collider cannot be selected"):
		return
	player.position = Vector3(10, 0.05, 1)
	await _frames(3)
	if not _check(demo.target == null and not demo.target_ring.visible, "Distant targets should clear"):
		return
	world.queue_free()
	print("Targeting tests passed.")
	quit(0)


func _press(key: Key, reverse := false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.shift_pressed = reverse
	root.push_input(event)
	event.pressed = false
	root.push_input(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
