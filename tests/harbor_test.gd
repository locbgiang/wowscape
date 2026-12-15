extends SceneTree

const Worker := preload("res://scripts/characters/harbor_worker.gd")
var player
var world


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	world = preload("res://scenes/main.tscn").instantiate()
	player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)
	var booths = world.get_node("TownExpansion").halls
	if not _check(booths.size() == 5 and player.nearby_worker == null, "The pier should be outside the five service areas"):
		return
	var locations := {}
	for hall in booths:
		locations[hall] = hall.worker.global_transform
	await _frames(380)
	for hall in booths:
		if not _check(locations[hall] == hall.worker.global_transform and not hall.worker.body_model.animation.is_playing(), "Residents must stay still at the counter"):
			return
	for hall in booths:
		if not _check(hall.opening == 0 and hall.doors.size() == 2, "Shop doors should start closed"):
			return
		var door_ray := PhysicsRayQueryParameters3D.create(hall.to_global(Vector3(0.35,1,hall.depth+0.6)), hall.to_global(Vector3(0.35,1,hall.depth-0.6)))
		var space: PhysicsDirectSpaceState3D = hall.get_world_3d().direct_space_state
		if not _check(space.intersect_ray(door_ray).get("collider") in hall.doors, "Closed doors must block the entrance to " + hall.name):
			return
		var worker: Worker = hall.worker
		player.global_position = hall.to_global(Vector3(1.95, 0.07, hall.depth+0.51))
		player.velocity = Vector3.ZERO
		await _frames(8)
		if not _check(not worker.can_serve(player), "Walls must block trades at " + hall.name):
			return
		var forward := worker.global_basis.z
		var desk := worker.counter.global_position
		player.global_position = hall.global_position + forward * (hall.depth + 1.18) + Vector3.UP * 0.07
		player.velocity = Vector3.ZERO
		player.camera_pivot.rotation.y = atan2(forward.x, forward.z)
		await _frames(15)
		if not _check(hall.opening == 0 and player.nearby_door == hall.doorway, "Approach must leave door latched at "+hall.name):
			return
		if worker.trade == Worker.Trade.BANK:
			player._interact(player.camera.unproject_position(hall.doors[0].global_position))
		else:
			press_door()
		await _frames(23)
		Input.action_press("move_forward")
		await _frames(24)
		Input.action_release("move_forward")
		await _frames(18)
		if not _check(hall.opening > 0.95 and player.nearby_worker == worker and player.is_on_floor() and absf(hall.to_local(player.position).z) < hall.depth, "Walk into %s from the street, got %s" % [hall.name, player.position]):
			return
		var rig: Skeleton3D = worker.body_model.rig
		var arm := rig.find_bone("upper_arm.R")
		var old := rig.get_bone_pose_rotation(arm)
		await _frames(11)
		if not _check(old.is_equal_approx(rig.get_bone_pose_rotation(arm)), "%s should hold a fixed pose" % worker.name):
			return
		if worker.trade == Worker.Trade.INN:
			player.health = 3
		elif worker.trade == Worker.Trade.FORGE:
			player._add_items("copper_ore", 1)
			player._add_items("tin_ore", 1)
		var point := worker.global_position + Vector3.UP*1.65
		var screen: Vector2 = player.camera.unproject_position(point)
		var hit = player._raycast_screen(screen)
		if not _check(hit.get("collider") == worker, "Cannot click %s across counter, hit %s" % [worker.name, hit.get("collider")]):
			return
		if worker.trade == Worker.Trade.RUNES:
			player.set_sidebar(true)
			await _frames(4)
			screen = player.camera.unproject_position(point)
		var framing: Vector2 = player.camera.frustum_offset
		var view: Transform3D = player.camera.global_transform
		var lens: float = player.camera.size
		player._interact(screen)
		await _frames(16)
		if not _check(view.is_equal_approx(player.camera.global_transform) and framing.is_equal_approx(player.camera.frustum_offset) and is_equal_approx(lens,player.camera.size) and is_equal_approx(player.spring_arm.get_hit_length(),player.spring_arm.spring_length), "Camera changed at " + hall.name):
			return
		match worker.trade:
			Worker.Trade.BANK:
				if not _check(player.bank_panel.visible, "Banker opens the bank"):
					return
				player._close_bank()
			Worker.Trade.SUPPLIES, Worker.Trade.RUNES:
				if not _check(player.shop_panel.visible and player.active_shop == worker.counter, "Wrong storefront"):
					return
				player._close_shop()
				if not _check(player.sidebar_closed == (worker.trade == Worker.Trade.RUNES), "Opening a window should preserve sidebar framing"):
					return
				player.set_sidebar(false)
			Worker.Trade.FORGE:
				if not _check(player.inventory_slots.has("bronze_bar"), "Smith should smelt ore"):
					return
				var key := InputEventKey.new()
				key.keycode = KEY_F
				key.pressed = true
				root.push_input(key)
				key.pressed = false
				root.push_input(key)
				if not _check(player.inventory_slots.has("bronze_sword"), "F should use the nearby smith"):
					return
			Worker.Trade.INN:
				if not _check(player.health == player._max_health(), "Innkeeper restores health"):
					return
				player.health = 2
				player.global_position = player.spawn_position
				worker.serve(player)
				if not _check(player.health == 2, "Rest requires proximity"):
					return
	var homes: Array = world.find_children("*","StaticBody3D",true,false).filter(func(node): return node.get_script() == preload("res://scripts/world/port_house.gd"))
	if not _check(homes.size() == 17, "All cottages should be present"):
		return
	for house in homes:
		for other in homes:
			if other != house and not _check(house.global_position.distance_to(other.global_position)>7.8, "Crowded cottages at "+str(house.global_position)):
				return
		var path := str(house.global_position)
		player.camera_pivot.rotation.y = house.rotation.y
		player.global_position = house.to_global(Vector3(0,0.05,2.55))
		player.velocity = Vector3.ZERO
		await _frames(18)
		if not _check(house.opening == 0 and player.nearby_door == house.doorway,"House should wait for input at "+path):
			return
		press_door()
		await _frames(22)
		Input.action_press("move_forward")
		await _frames(24)
		Input.action_release("move_forward")
		if not _check(house.opening > 0.9 and house.to_local(player.global_position).z < 1.38, "Cannot enter " + path + " at " + str(house.to_local(player.global_position))):
			return
		Input.action_press("move_backward")
		await _frames(68)
		Input.action_release("move_backward")
		if not _check(house.to_local(player.global_position).z > 2.1, "Cannot leave " + path + str(house.to_local(player.global_position))):
			return
		if not _check(house.opening == 1, "Leaving should leave the door open at "+path):
			return
		player.global_position = house.to_global(Vector3(0,.05,2.55))
		player.velocity = Vector3.ZERO
		await _frames(8)
		press_door()
		await _frames(23)
		if not _check(house.opening == 0, "Cannot shut the door at "+path):
			return
	world.queue_free()
	print("Harbor tests passed.")
	quit(0)


func press_door() -> void:
	var press := InputEventKey.new()
	press.keycode = KEY_F
	press.pressed = true
	player._unhandled_input(press)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
