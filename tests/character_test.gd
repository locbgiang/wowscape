extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	var cast := [player.model.get_node("Character"), world.get_node("Landmarks/Castle/Duke/Regent"), world.get_node("Goblin/Appearance/Model")]
	for hall in world.get_node("TownExpansion").halls:
		cast.append(hall.worker.body_model)
	for resident in get_nodes_in_group("townsfolk"):
		cast.append(resident.get_node(NodePath(resident.name)))
	var identities := {}
	for body in cast:
		var rig: Skeleton3D = body.rig
		var piece: String = body.actor
		if not _check(rig.get_child_count() == 1 and body.animation.is_playing() == (piece == "Traveler"), "%s should play animations only for the hero" % piece):
			return
		identities[piece] = true
		var mesh := rig.get_node(piece) as MeshInstance3D
		if not _check(mesh != null and mesh.get_node(mesh.skeleton) == rig and mesh.skin.get_bind_count() == rig.get_bone_count(), "Costume must follow the animated skeleton"):
			return
		var arrays := mesh.mesh.surface_get_arrays(0)
		var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		if not _check(joints.size() == 4 * arrays[Mesh.ARRAY_VERTEX].size() and weights.size() == joints.size(), "Every costume vertex needs skinning data"):
			return
		for i in range(0, joints.size(), 4):
			var total := 0.0
			for j in range(i,i+4):
				if not _check(joints[j] >= 0 and joints[j] < rig.get_bone_count() and weights[j] >= 0, "Invalid bone or weight"):
					return
				total += weights[j]
			if not _check(absf(total - 1.0) < 0.001,"Skin weights should sum to one"):
				return
	if not _check(identities.size() == 11, "All eleven roles should have distinct models"):
		return
	var animation: AnimationPlayer = player.model_animation
	if not _check(animation.has_animation("Jump") and animation.has_animation("Cast"), "The hero needs jump and casting clips"):
		return
	for name in [&"Idle", &"Stroll", &"Walk", &"Chop", &"Attack", &"Swim", &"Fish"]:
		if not _check(animation.has_animation(name), "Character should contain the %s animation" % name):
			return
		if not _check(animation.get_animation(name).loop_mode != Animation.LOOP_NONE, "%s should loop while the action continues" % name):
			return
	if not _check(animation.current_animation == &"Idle", "The character should idle while standing"):
		return
	await _frames(140)
	if not _check(animation.is_playing() and animation.current_animation == &"Idle", "Idle should still play after its first cycle"):
		return
	var skeleton: Skeleton3D = player.model.get_node("Character").rig
	var ankle := skeleton.find_bone("foot.L")
	if not _check(ankle >= 0 and skeleton.find_bone("foot.R") >= 0, "Both boots should articulate at the ankle"):
		return
	Input.action_press("move_forward")
	await _frames(5)
	if not _check(animation.current_animation == "Stroll", "Movement should start at a walking pace"):
		return
	await _frames(10)
	var planted := skeleton.get_bone_pose_rotation(ankle)
	await _frames(8)
	if not _check(planted.angle_to(skeleton.get_bone_pose_rotation(ankle)) > 0.04, "Ankles should flex through the stride"):
		return
	Input.action_release("move_forward")
	if not _check(animation.current_animation == &"Walk", "The character should walk while moving"):
		return
	await _frames(40)
	if not _check(animation.current_animation == &"Idle", "The character should return to idle after stopping"):
		return
	player.global_position = Vector3(-5, 0.05, -2.5)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_items("axe",1)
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
