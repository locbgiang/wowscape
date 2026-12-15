extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	var tree = world.get_node("Tree")
	await _frames(15)

	player.start_chopping(tree)
	if not _check(player.chopping_tree == null and player.logs == 0, "A distant tree must not be chopped"):
		return

	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.start_chopping(tree)
	if not _check(player.chopping_tree == null and tree.logs_remaining == 4, "An axe is required"):
		return
	player._add_items("axe",1)
	player.camera.look_at(tree.global_position + Vector3(0, 1.3, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(tree.global_position + Vector3(0, 1.3, 0)))
	if not _check(player.chopping_tree == tree, "Aiming at the tree trunk should start chopping"):
		return

	await _frames(90)
	if not _check(player.logs == 1 and player.woodcutting_xp == 25, "A completed chop should give one log and 25 XP"):
		return
	Input.action_press("move_right")
	await _frames(2)
	Input.action_release("move_right")
	if not _check(player.chopping_tree == null, "Movement should cancel chopping"):
		return

	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(10)
	player.start_chopping(tree)
	for i in 3:
		player.chop_time = 0.0
		await _frames(2)
	if not _check(player.logs == 4 and player.woodcutting_xp == 100 and tree.logs_remaining == 0, "Four logs should deplete the tree and award XP"):
		return
	if not _check(player._woodcutting_level() == 2 and player.chopping_tree == null and tree.stump.visible, "Depletion should stop chopping, show a stump, and update level"):
		return
	if not _check(not tree.get_node("Foliage/CrownLeft").is_visible_in_tree(), "Extra foliage should disappear with a depleted tree"):
		return
	player.start_chopping(tree)
	if not _check(player.chopping_tree == null, "A depleted tree must not be chopped"):
		return
	if not _check(tree.respawn_time > 7.0, "The tree should have an eight-second respawn"):
		return
	tree.respawn_time = 0.01
	await _frames(3)
	if not _check(tree.logs_remaining == 4 and tree.foliage.visible and not tree.stump.visible, "Tree should regrow after its timer"):
		return
	if not _check(tree.get_node("Foliage/CrownLeft").is_visible_in_tree(), "Extra foliage should return when the tree regrows"):
		return

	player._add_logs(21)
	player.start_chopping(tree)
	player.chop_time = 0.0
	await _frames(2)
	if not _check(player.logs == 26 and player.chopping_tree == null, "Chopping should stop when inventory becomes full"):
		return
	var remaining: int = tree.logs_remaining
	var xp: int = player.woodcutting_xp
	player.start_chopping(tree)
	await _frames(3)
	if not _check(player.logs == 26 and player.woodcutting_xp == xp and tree.logs_remaining == remaining, "A full inventory must not consume logs or award XP"):
		return
	player.drop_button.pressed.emit()
	if not _check(player.logs == 0 and player.woodcutting_xp == xp and player.drop_button.disabled, "Dropping logs should free inventory without losing XP"):
		return

	player.woodcutting_xp = 82
	if not _check(player._woodcutting_level() == 1, "Level 2 should require 83 XP"):
		return
	player.woodcutting_xp = 174
	if not _check(player._woodcutting_level() == 3, "Level 3 should require 174 XP"):
		return

	print("Woodcutting tests passed.")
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
