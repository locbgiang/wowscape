extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	var start: Vector3 = player.global_position
	Input.action_press("move_forward")
	await _frames(20)
	Input.action_release("move_forward")
	if not _check(player.global_position.z < start.z - 0.5, "W should move relative to the camera"):
		return

	var ground_height: float = player.global_position.y
	Input.action_press("jump")
	await _frames(10)
	Input.action_release("jump")
	if not _check(player.global_position.y > ground_height + 0.3, "Space should jump on land"):
		return

	player.global_position = Vector3(-13, -2, 18)
	player.velocity = Vector3.ZERO
	await _frames(5)
	if not _check(player.swimming, "Player should enter swimming mode in the pool"):
		return
	var underwater_height: float = player.global_position.y
	Input.action_press("jump")
	await _frames(15)
	Input.action_release("jump")
	if not _check(player.global_position.y > underwater_height + 0.3, "Space should swim upward"):
		return
	underwater_height = player.global_position.y
	Input.action_press("dive")
	await _frames(40)
	Input.action_release("dive")
	if not _check(player.global_position.y < underwater_height - 0.3, "Ctrl should dive"):
		return

	player.global_position = Vector3(-13, -0.55, 18)
	player.velocity = Vector3.ZERO
	await _frames(5)
	Input.action_press("jump")
	await _frames(10)
	Input.action_release("jump")
	if not _check(player.global_position.y > 0.0, "Space should jump out at the surface"):
		return

	await _frames(40)
	player.global_position = Vector3(-13, -0.55, 12.6)
	player.velocity = Vector3.ZERO
	await _frames(5)
	Input.action_press("move_forward")
	Input.action_press("jump")
	await _frames(45)
	Input.action_release("move_forward")
	Input.action_release("jump")
	if not _check(player.global_position.z < 11.5 and not player.swimming, "Player should be able to jump from the pool onto land"):
		return

	player.global_position = Vector3(-8, 0.05, 9)
	player.velocity = Vector3.ZERO
	await _frames(15)
	Input.action_press("move_backward")
	await _frames(80)
	Input.action_release("move_backward")
	await _frames(3)
	if not _check(player.global_position.z > 14.0 and player.is_on_floor() and not player.swimming, "Player should be able to walk from the shore onto the dock"):
		return
	Input.action_press("move_left")
	await _frames(30)
	Input.action_release("move_left")
	if not _check(player.global_position.x > -8.8 and player.is_on_floor(), "Dock rails should keep the player from walking through them"):
		return
	Input.action_press("move_left")
	Input.action_press("jump")
	await _frames(20)
	Input.action_release("jump")
	await _frames(60)
	Input.action_release("move_left")
	await _frames(10)
	if not _check(player.global_position.x < -9.5 and player.swimming, "Player should be able to jump from the dock and swim"):
		return

	print("Movement tests passed.")
	world.queue_free()
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
