extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)
	var goblin = world.get_node("Goblin")
	var other = world.get_node("Goblin2")
	if not _check(player.goblin_health_bars.is_empty(), "Goblin health bars should be absent outside combat"):
		return
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	other.global_position = goblin.home + Vector3(1.2, 0.05, 0)
	await _frames(15)
	player.camera.look_at(goblin.global_position + Vector3(0, 1.6, 0))
	goblin.engage(player)
	other.engage(player)
	goblin.attack_time = 100.0
	other.attack_time = 100.0
	await _frames(3)
	var first_id: int = goblin.get_instance_id()
	var other_id: int = other.get_instance_id()
	if not _check(player.goblin_health_bars.size() == 2, "Each pursuing goblin should have its own health bar"):
		return
	var first_bar: ProgressBar = player.goblin_health_bars[first_id]
	var other_bar: ProgressBar = player.goblin_health_bars[other_id]
	if not _check(first_bar.visible and first_bar.value == 15 and first_bar.max_value == 15, "A visible goblin should show its full health"):
		return
	goblin.take_damage(5)
	other.take_damage(3)
	await _frames(3)
	if not _check(first_bar.value == 10 and other_bar.value == 12, "Each bar should follow its own goblin's health"):
		return
	player._stop_action("Stopped attacking.")
	await _frames(3)
	if not _check(player.goblin_health_bars.size() == 2, "Bars should remain during pursuit after the player stops attacking"):
		return
	player.camera.look_at(player.camera.global_position + Vector3(0, 0, 1))
	await _frames(3)
	if not _check(not first_bar.visible, "Bars should hide when their goblin is behind the camera"):
		return
	player.camera.look_at(goblin.global_position + Vector3(0, 1.6, 0))
	await _frames(3)
	if not _check(first_bar.visible, "Bars should return when the goblin is visible again"):
		return
	goblin.take_damage(10)
	await _frames(3)
	if not _check(not player.goblin_health_bars.has(first_id) and player.goblin_health_bars.has(other_id), "Defeat should remove only that goblin's bar"):
		return
	other.reset_health()
	await _frames(3)
	if not _check(player.goblin_health_bars.is_empty(), "A reset goblin should no longer have a combat bar"):
		return
	other.engage(player)
	await _frames(3)
	player.global_position = Vector3(1, 0.05, -10)
	player.velocity = Vector3.ZERO
	await _frames(5)
	if not _check(other.target == null and player.goblin_health_bars.is_empty(), "The bar should disappear when a goblin stops pursuing"):
		return
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	other.reset_health()
	other.engage(player)
	await _frames(3)
	if not _check(player.goblin_health_bars.has(other_id), "Re-engaging should create a new bar"):
		return
	other.queue_free()
	await _frames(3)
	if not _check(player.goblin_health_bars.is_empty(), "Removing a goblin should also remove its bar"):
		return
	world.queue_free()
	print("Goblin health bar tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
