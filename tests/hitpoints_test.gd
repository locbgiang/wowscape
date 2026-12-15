extends SceneTree

var test_path := "user://hitpoints_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 0)
	legacy.set_value("progress", "bank_logs", 0)
	legacy.set_value("progress", "woodcutting_xp", 0)
	legacy.set_value("progress", "health", 7)
	if not _check(legacy.save(test_path) == OK, "Could not create an old save"):
		return
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)
	if not _check(player.health == 7 and player.hitpoints_xp == 1154 and player._max_health() == 10 and not player.saving_blocked, "Old saves should retain health and begin at level 10 Hitpoints"):
		return
	if not _check(not player.combat_health_bar.visible and player.hud.tiles.Hitpoints.tooltip_text.contains("level 10"), "The health bar should be hidden outside combat and Hitpoints should be listed in Skills"):
		return
	player.global_position = world.get_node("Goblin").home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	var goblin = world.get_node("Goblin")
	player._start_combat(goblin)
	goblin.attack_time = 100.0
	player.player_attack_time = 100.0
	await _frames(3)
	if not _check(player.combat_health_bar.visible and player.combat_health_bar.value == 7 and player.combat_health_bar.max_value == 10, "The combat bar should show current and maximum health"):
		return
	player._stop_action("Stopped attacking.")
	await _frames(3)
	if not _check(player.combat_health_bar.visible, "The health bar should remain visible while a goblin is pursuing"):
		return
	player.global_position = Vector3(1, 0.05, -10)
	player.velocity = Vector3.ZERO
	await _frames(5)
	if not _check(not player.combat_health_bar.visible and goblin.target == null, "The health bar should hide after escaping a goblin"):
		return
	goblin.reset_health()
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_combat(goblin)
	goblin.health = 1
	player.player_attack_time = 0.0
	player.combat_rng.seed = 4
	await _frames(2)
	if not _check(player.hitpoints_xp == 1154 and player.hitpoints_xp_remainder == 0, "A miss must not award Hitpoints XP"):
		return
	player.combat_rng.seed = 1
	player.player_attack_time = 0.0
	await _frames(3)
	if not _check(player.hitpoints_xp == 1155 and player.hitpoints_xp_remainder == 1, "Hitpoints XP should use actual damage and retain fractional thirds"):
		return
	if not _check(not player.combat_health_bar.visible, "The bar should hide after the last enemy is defeated"):
		return
	world.queue_free()
	await process_frame

	var reloaded := preload("res://scenes/main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	await _frames(15)
	if not _check(restored.hitpoints_xp == 1155 and restored.hitpoints_xp_remainder == 1 and restored.health == 7, "Hitpoints XP, fractional progress and current health must persist"):
		return
	restored._award_hitpoints_xp(1)
	restored._award_hitpoints_xp(1)
	if not _check(restored.hitpoints_xp == 1158 and restored.hitpoints_xp_remainder == 0, "Fractional XP should accumulate exactly across hits"):
		return
	restored.hitpoints_xp = 199999999
	restored.hitpoints_xp_remainder = 2
	restored._award_hitpoints_xp(3)
	if not _check(restored.hitpoints_xp == 200000000 and restored.hitpoints_xp_remainder == 0, "Hitpoints XP should stop cleanly at the maximum"):
		return
	restored.hitpoints_xp = 1357
	restored.hitpoints_xp_remainder = 2
	restored.health = 7
	restored._award_hitpoints_xp(1)
	restored._update_skills_ui()
	if not _check(restored._max_health() == 11 and restored.health == 8 and restored.hud.tiles.Hitpoints.tooltip_text.contains("level 11"), "Leveling Hitpoints should increase maximum and current health by one"):
		return
	restored._add_items("cooked_fish", 1)
	restored._eat_fish(restored.inventory_slots.find("cooked_fish"))
	if not _check(restored.health == 11, "Food should heal up to the new maximum"):
		return
	restored._save_progress()
	reloaded.queue_free()
	await process_frame

	var higher_world := preload("res://scenes/main.tscn").instantiate()
	var higher = higher_world.get_node("Player")
	higher.save_path = test_path
	root.add_child(higher_world)
	await _frames(15)
	if not _check(not higher.saving_blocked and higher._max_health() == 11 and higher.health == 11, "Higher maximum and current health should survive reload"):
		return
	higher.global_position = higher_world.get_node("Goblin").home + Vector3(0, 0.05, -1.6)
	higher.velocity = Vector3.ZERO
	await _frames(15)
	var enemy = higher_world.get_node("Goblin")
	higher._start_combat(enemy)
	higher.health = 2
	higher.combat_rng.seed = 1
	higher.receive_goblin_attack(enemy)
	if not _check(higher.health == 11 and enemy.target == null, "Death should restore the trained maximum health"):
		return
	higher_world.queue_free()
	await process_frame

	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read saved Hitpoints"):
		return
	invalid.set_value("progress", "hitpoints_xp_remainder", 3)
	if not _check(invalid.save(test_path) == OK, "Could not create an invalid save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad = bad_world.get_node("Player")
	bad.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad.saving_blocked, "Invalid fractional Hitpoints XP should disable saving"):
		return
	bad._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "hitpoints_xp_remainder") == 3, "An invalid save must not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Hitpoints tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
