extends SceneTree

const TreeScript = preload("res://scripts/gameplay/tree.gd")
var failures := 0
var player


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		if failures <= 10:
			push_error(message)


# Sample standing room using the same capsule and collision mask as the player.
func approach(tree: StaticBody3D) -> Vector3:
	var origin := tree.global_position
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	var body := PhysicsShapeQueryParameters3D.new()
	body.shape = player.get_node("Collision").shape
	body.collision_mask = player.collision_mask
	body.exclude = [player.get_rid()]
	for i in 16:
		var angle := i*TAU/16
		var point := origin + Vector3(sin(angle),0,cos(angle))*1.12
		var floor_ray := PhysicsRayQueryParameters3D.create(point+Vector3.UP,point-Vector3.UP,1,body.exclude)
		var floor_hit := space.intersect_ray(floor_ray)
		if floor_hit.is_empty() or absf(floor_hit.position.y-origin.y)>0.55 or floor_hit.normal.y<0.85:
			continue
		var foot: Vector3 = floor_hit.position
		body.transform = Transform3D(Basis.IDENTITY,foot+Vector3.UP*1.0)
		if not space.intersect_shape(body,1).is_empty():
			continue
		var ray := PhysicsRayQueryParameters3D.create(foot+Vector3.UP*1.6,origin+Vector3.UP*1.1,1,body.exclude)
		if space.intersect_ray(ray).get("collider") == tree:
			return foot
	return Vector3.INF


func run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	for i in 15:
		await physics_frame
	player._add_items("axe",1)
	var trees := get_nodes_in_group("woodcutting_trees")
	check(get_nodes_in_group("grove").size() == 488 and get_nodes_in_group("Willow").size() == 27 and trees.size() == 504, "Missing trees")
	var tested := 0
	for tree in trees:
		var at := approach(tree)
		check(at.is_finite(), "No approach at %s" % tree.global_position)
		if not at.is_finite():
			continue
		player.global_position = at
		player.velocity = Vector3.ZERO
		player.move_and_slide()
		player.apply_floor_snap()
		var aim: Vector3 = tree.global_position + Vector3.UP*1.1
		var old: Transform3D = player.camera.global_transform
		player.camera.global_position = at + Vector3.UP*1.6
		player.camera.look_at(aim)
		player._interact(player.camera.unproject_position(aim))
		player.camera.global_transform = old
		check(player.chopping_tree == tree,"Cannot start at %s / %s" % [tree.global_position,player.message_label.text])
		if player.chopping_tree != tree:
			continue
		var before: int = player.woodcutting_xp
		for log_index in TreeScript.LOGS_PER_TREE:
			player._harvest_log()
		check(player.logs == 4 and player.inventory_slots.count(tree.log_item) == 4 and player.woodcutting_xp == before + tree.wood_xp*4,"Incorrect yield")
		check(tree.stump.visible and not tree.trunk.visible and not tree.foliage.visible and not tree.harvest(),"Depletion failed")
		tree.respawn_time = 0.01
		player._drop_logs()
		tested += 1
	for i in 4:
		await physics_frame
	for tree in trees:
		check(tree.logs_remaining == 4 and tree.trunk.visible and tree.foliage.visible and not tree.stump.visible and not tree.trunk_collision.disabled,"Tree failed to regrow")
	print("Tested %d trees, %d failures" % [tested,failures])
	world.queue_free()
	if failures == 0:
		print("Forest tests passed.")
	quit(int(failures>0))
