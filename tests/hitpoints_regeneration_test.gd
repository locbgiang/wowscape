extends SceneTree

var test_path := "user://hitpoints_regeneration_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)
	player.set_physics_process(false)
	if not _check(player.hud.tiles.Hitpoints.tooltip_text.contains("204 XP to level 11"), "Starting Hitpoints should show the XP needed for level 11"):
		return
	player.hitpoints_xp = 1357
	player._update_skills_ui()
	if not _check(player.hud.tiles.Hitpoints.tooltip_text.contains("1 XP to level 11"), "XP remaining should update as the player approaches a level"):
		return
	player.hitpoints_xp = 13034431
	player._update_skills_ui()
	if not _check(player.hud.tiles.Hitpoints.tooltip_text.contains("Maximum level"), "Level 99 should not show a nonexistent next level"):
		return

	player.hitpoints_xp = 1154
	player.health = 7
	player.hitpoints_regen_elapsed = 0.0
	player._update_skills_ui()
	var goblin = world.get_node("Goblin")
	goblin.engage(player)
	goblin.attack_time = 100.0
	player._regenerate_hitpoints(59.0)
	if not _check(player.health == 7, "Hitpoints should not regenerate before 60 seconds"):
		return
	player._regenerate_hitpoints(1.0)
	if not _check(player.health == 8 and player.health_label.text == "Health: 8 / 10" and player.combat_health_bar.value == 8, "Regeneration should heal one point in combat and update the HUD"):
		return
	player._regenerate_hitpoints(120.0)
	if not _check(player.health == 10, "Multiple regeneration intervals must not heal past maximum health"):
		return
	var saved := ConfigFile.new()
	if not _check(saved.load(test_path) == OK and saved.get_value("progress", "health") == 10, "Regenerated health should be saved"):
		return
	player.hitpoints_regen_elapsed = 0.0
	player._regenerate_hitpoints(59.5)
	player.health = 9
	player._regenerate_hitpoints(0.4)
	if not _check(player.health == 9, "A full-health timer must not heal before its next interval"):
		return
	player._regenerate_hitpoints(0.2)
	if not _check(player.health == 10, "The regeneration timer should continue while at full health"):
		return

	goblin.reset_health()
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	player.hitpoints_xp = 1355
	player.hitpoints_xp_remainder = 0
	player.set_physics_process(true)
	await _frames(15)
	player._start_combat(goblin)
	goblin.attack_time = 100.0
	player.player_attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(3)
	if not _check(player._max_health() == 11 and player.level_up_label.visible and player.level_up_label.text.contains("level 11"), "A combat level-up should show the new Hitpoints level"):
		return
	if not _check(player.hud.tiles.Hitpoints.tooltip_text.contains("level 11") and not player.hud.tiles.Hitpoints.tooltip_text.contains("XP to level 11"), "The next-level display should advance after leveling"):
		return
	player.message_label.text = "Another combat message."
	if not _check(player.level_up_label.visible, "Combat messages should not replace the level-up notice"):
		return
	player.level_up_notice_time = 0.01
	await _frames(3)
	if not _check(not player.level_up_label.visible, "The level-up notice should disappear after its timeout"):
		return
	world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Hitpoints regeneration tests passed.")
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
