extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		print("Camera controls test requires a graphical display.")
		quit(0)
		return

	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	if not _check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "The cursor should be visible when the game starts"):
		return
	var camera_key := InputEventKey.new()
	camera_key.physical_keycode = KEY_Q
	if not _check(InputMap.action_has_event("camera_left", camera_key), "Q should be bound to camera-left"):
		return
	camera_key.physical_keycode = KEY_E
	if not _check(InputMap.action_has_event("camera_right", camera_key), "E should be bound to camera-right"):
		return

	var initial_yaw: float = player.camera_pivot.rotation.y
	Input.action_press("camera_left")
	await _frames(10)
	Input.action_release("camera_left")
	var left_yaw: float = player.camera_pivot.rotation.y
	if not _check(left_yaw > initial_yaw, "Q should rotate the camera left"):
		return
	Input.action_press("camera_right")
	await _frames(10)
	Input.action_release("camera_right")
	if not _check(player.camera_pivot.rotation.y < left_yaw, "E should rotate the camera right"):
		return

	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(30, 20)
	var yaw: float = player.camera_pivot.rotation.y
	var pitch: float = player.spring_arm.rotation.x
	root.push_input(motion, true)
	if not _check(is_equal_approx(player.camera_pivot.rotation.y, yaw) and is_equal_approx(player.spring_arm.rotation.x, pitch), "Moving the mouse alone must not rotate the camera"):
		return
	motion.button_mask = MOUSE_BUTTON_MASK_MIDDLE
	root.push_input(motion, true)
	if not _check(player.camera_pivot.rotation.y < yaw and player.spring_arm.rotation.x < pitch and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Middle-drag should rotate the camera while keeping the cursor visible"):
		return
	motion.relative = Vector2(0, 10000)
	root.push_input(motion, true)
	if not _check(is_equal_approx(player.spring_arm.rotation.x, -1.2), "Middle-drag should respect the camera pitch limit"):
		return
	motion.button_mask = 0
	yaw = player.camera_pivot.rotation.y
	root.push_input(motion, true)
	if not _check(is_equal_approx(player.camera_pivot.rotation.y, yaw), "Releasing middle mouse should stop camera rotation"):
		return

	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_items("axe",1)
	var tree: Node3D = world.get_node("Tree")
	var target := tree.global_position + Vector3(0, 1.3, 0)
	player.camera.look_at(target)
	player.camera.rotate_y(0.2)
	await _frames(2)
	var position: Vector2 = player.camera.unproject_position(target)
	if not _check(absf(position.x - root.get_visible_rect().size.x * 0.5) > 40.0, "Test target should be away from the screen center"):
		return
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = position
	click.global_position = position
	root.push_input(click, true)
	if not _check(player.chopping_tree == tree and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Clicking an off-center tree should interact without capturing the cursor"):
		return

	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_bank()
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.push_input(cancel, true)
	if not _check(not player.bank_panel.visible and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Escape should close the bank and leave the cursor visible"):
		return
	player.global_position = Vector3(0.9, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_shop()
	player._close_shop()
	if not _check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "Closing the shop must leave the cursor visible"):
		return

	world.queue_free()
	print("Camera controls tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
