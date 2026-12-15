extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)
	var town: Vector3 = world.get_node("TownRoad").global_position
	var dock: Node3D = world.get_node("Dock")
	var cave_goblin: Node3D = world.get_node("Goblin")
	if not _check(dock.global_position.z > town.z and cave_goblin.global_position.x < town.x and cave_goblin.global_position.z < town.z, "The dock must be south and the cave northwest of town"):
		return
	for x in [-21.4,5.02,16.3,28.2]:
		player.global_position = Vector3(x,0.12,9.7)
		player.velocity = Vector3.ZERO
		await _frames(15)
		Input.action_press("move_backward")
		await _frames(86)
		Input.action_release("move_backward")
		if not _check(player.position.z > 16 and not player.swimming and player.is_on_floor(), "Wharf must be reachable from shore at %s, got %s" % [x,player.position]):
			return
		Input.action_press("move_forward")
		await _frames(117)
		Input.action_release("move_forward")
		if not _check(player.position.z < 11.8 and player.is_on_floor(), "Wharf must lead back to town at %s" % x):
			return
	player.global_position = Vector3(23,-1,20)
	player.velocity = Vector3.ZERO
	await _frames(12)
	if not _check(player.swimming, "The water between the new wharves should support swimming"):
		return
	var expansion = world.get_node("TownExpansion")
	if not _check(expansion.windmill_sails.size() == 2, "Both farms should have a windmill"):
		return
	var sail_angle: float = expansion.windmill_sails[0].rotation.z
	await _frames(15)
	if not _check(absf(expansion.windmill_sails[0].rotation.z - sail_angle) > 0.01, "Windmill sails should turn"):
		return
	player.global_position = Vector3(-1, 0.05, 1.3)
	player.velocity = Vector3.ZERO
	await _frames(15)
	for waypoint in [Vector2(2, 1.3), Vector2(6, 1.3), Vector2(10, 1.3), Vector2(13, -0.8), Vector2(18, 0), Vector2(23, 3)]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.is_on_floor() and player.global_position.x > 22, "The eastern shops and farmland must be reachable on foot"):
		return

	player.global_position = player.spawn_position
	player.velocity = Vector3.ZERO
	await _frames(15)
	for waypoint in [
		Vector2(-8, 10), Vector2(-8, 4), Vector2(-7.8, -2.5),
		Vector2(-9, -5), Vector2(-9, -12),
		Vector2(-9, -16), Vector2(-12.5, -19), Vector2(-13, -21),
		Vector2(-11, -22.5), Vector2(-5.3, -23), Vector2(-3.8, -24.5),
		Vector2(-5.3, -26), Vector2(-10, -26.5), Vector2(-13, -26.5), Vector2(-14, -28), Vector2(-13, -29.5), Vector2(-11, -30),
		Vector2(-9, -30), Vector2(-9, -37),
	]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.global_position.z < -36 and player.global_position.y > 3.8 and player.is_on_floor(), "The winding road must lead uphill into the castle on foot: %s, grounded: %s" % [player.global_position, player.is_on_floor()]):
		return
	var duke: StaticBody3D = world.get_node("Landmarks/Castle/Duke")
	if not _check(duke.is_in_group("duke") and not world.get_node("Landmarks").castle_roof.visible, "The duke should be inside a visible castle interior"):
		return
	player.camera.look_at(duke.global_position + Vector3(0, 0.7, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(duke.global_position + Vector3(0, 0.7, 0)))
	if not _check(player.message_label.text.contains("duke welcomes"), "The duke should be reachable and clickable inside the castle"):
		return
	player.global_position = Vector3(-9, 0.05, -14)
	player.velocity = Vector3.ZERO
	await _frames(15)
	for waypoint in [Vector2(-11, -12.2), Vector2(-15, -10.8), Vector2(-20, -9.5), Vector2(-28, -8), Vector2(-36, -7.5), Vector2(-42, -7)]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.global_position.x < -41 and player.is_on_floor(), "The branch out of town should be walkable to the countryside edge"):
		return
	player.global_position = Vector3(-9, 0.05, -14)
	player.velocity = Vector3.ZERO
	await _frames(15)
	var landmarks = world.get_node("Landmarks")
	if not _check(world.get_node("Goblin").home.distance_to(player.global_position) > 40 and landmarks.cave_roof.visible, "The cave and goblins should be far from town"):
		return
	for waypoint in [Vector2(-11, -12.2), Vector2(-15, -10.8), Vector2(-20, -9.5), Vector2(-28, -8), Vector2(-36, -7.5), Vector2(-42, -7), Vector2(-46, -13), Vector2(-53, -9), Vector2(-60, -8), Vector2(-67, -10), Vector2(-74.5, -9)]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.global_position.x < -73.5 and player.is_on_floor(), "The distant goblin cave must be reachable on foot from town"):
		return
	if not _check(not landmarks.cave_roof.visible and not landmarks.cave_entrance.visible, "The cave roof and entrance should not obstruct the player inside"):
		return
	for waypoint in [Vector2(-67, -10), Vector2(-60, -8), Vector2(-53, -9), Vector2(-46, -13), Vector2(-42, -7), Vector2(-36, -7.5), Vector2(-28, -8), Vector2(-20, -9.5), Vector2(-15, -10.8), Vector2(-11, -12.2), Vector2(-9, -14)]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.global_position.x > -10 and player.is_on_floor() and landmarks.cave_roof.visible and landmarks.cave_entrance.visible, "The trail must lead back to town and restore the cave exterior"):
		return
	for waypoint in [Vector2(-11, -12.2), Vector2(-15, -10.8), Vector2(-20, -9.5), Vector2(-28, -8), Vector2(-30, -3), Vector2(-30, 6)]:
		if not await _walk_to(player, waypoint):
			return
	if not _check(player.is_on_floor() and player.global_position.z > 5, "The western farm must be reachable from the road"):
		return
	# Walk from the edge of town into each stand, then turn toward the nearest trunk.
	player._add_items("axe",1)
	for x in [-24.0, 6.0]:
		player.global_position = Vector3(x,0.05,-11.3)
		player.velocity = Vector3.ZERO
		await _frames(10)
		if not await _walk_to(player,Vector2(x,-14.2)):
			return
		var nearest: StaticBody3D
		for tree in get_nodes_in_group("grove"):
			if not nearest or tree.position.distance_to(player.position) < nearest.position.distance_to(player.position):
				nearest = tree
		player.start_chopping(nearest)
		if not _check(player.chopping_tree == nearest, "Reach a tree from town at %s" % player.position):
			return
		player._stop_action("")
	world.queue_free()
	print("Landmark navigation tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _walk_to(player: CharacterBody3D, waypoint: Vector2) -> bool:
	for frame in range(300):
		var delta := waypoint - Vector2(player.global_position.x, player.global_position.z)
		if delta.length() < 0.65:
			_release_movement()
			await _frames(4)
			return true
		var direction := delta.normalized()
		Input.action_press("move_left", maxf(-direction.x, 0.0))
		Input.action_press("move_right", maxf(direction.x, 0.0))
		Input.action_press("move_forward", maxf(-direction.y, 0.0))
		Input.action_press("move_backward", maxf(direction.y, 0.0))
		await physics_frame
	_release_movement()
	return _check(false, "Could not walk to %s from %s" % [waypoint, player.global_position])


func _release_movement() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_backward"]:
		Input.action_release(action)


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
