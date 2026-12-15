extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	var animation: AnimationPlayer = player.model_animation
	for name in [&"Idle", &"Walk", &"Chop", &"Attack"]:
		if not _check(animation.has_animation(name), "Character should contain the %s animation" % name):
			return
		if not _check(animation.get_animation(name).loop_mode != Animation.LOOP_NONE, "%s should loop while the action continues" % name):
			return
	if not _check(animation.current_animation == &"Idle", "The character should idle while standing"):
		return
	await _frames(140)
	if not _check(animation.is_playing() and animation.current_animation == &"Idle", "Idle should still play after its first cycle"):
		return
	Input.action_press("move_forward")
	await _frames(15)
	Input.action_release("move_forward")
	if not _check(animation.current_animation == &"Walk", "The character should walk while moving"):
		return
	await _frames(40)
	if not _check(animation.current_animation == &"Idle", "The character should return to idle after stopping"):
		return
	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.start_chopping(world.get_node("Tree"))
	await _frames(3)
	if not _check(animation.current_animation == &"Chop", "The character should animate while chopping"):
		return
	player._stop_action("Test")
	player.global_position = world.get_node("Goblin").home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_combat(world.get_node("Goblin"))
	await _frames(3)
	if not _check(animation.current_animation == &"Attack", "The character should animate while fighting"):
		return
	world.queue_free()
	print("Character tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
