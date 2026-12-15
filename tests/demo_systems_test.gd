extends SceneTree

var test_path := "user://demo_systems_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	await _frames(15)
	var demo = player.demo
	if not _check(demo.magic_xp == 0 and demo.mining_xp == 0 and demo.smithing_xp == 0, "New skills should start at zero XP"):
		return
	var cast_key := InputEventKey.new()
	cast_key.keycode = KEY_1
	cast_key.pressed = true
	player._unhandled_input(cast_key)
	if not _check(player.message_label.text.contains("target"), "Casting without a target should explain why it failed"):
		return

	var magic_shop: StaticBody3D = world.get_node("MagicShop")
	player.global_position = Vector3(13, 0.05, -2.7)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_coins(5)
	player.camera.look_at(magic_shop.global_position + Vector3(0, 0.55, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(magic_shop.global_position + Vector3(0, 0.55, 0)))
	if not _check(player.shop_panel.visible and player.active_shop == magic_shop and player.shop_title.text == "MAGIC STORE" and not player.buy_net_button.visible, "Clicking the magic store should open its rune counter"):
		return
	player._buy_item("fishing_net", 5)
	if not _check(player.coins == 5 and not player.inventory_slots.has("fishing_net"), "The magic store must not sell general-store equipment"):
		return
	demo._buy_runes()
	if not _check(player.coins == 0 and demo.runes.air_rune == 10 and demo.runes.mind_rune == 10 and demo.runes.fire_rune == 10 and player.inventory_slots.has("air_rune"), "A rune pack should spend coins and create three stacks"):
		return
	player.global_position = Vector3(0.9, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(15)
	if not _check(not player.shop_panel.visible, "The magic store should close when the player leaves its counter"):
		return
	player._open_shop(magic_shop)
	if not _check(not player.shop_panel.visible and player.message_label.text.contains("closer"), "The magic store must not open from the general store"):
		return
	player._open_shop()
	if not _check(player.shop_panel.visible and player.buy_net_button.visible and player.shop_title.text == "GENERAL STORE", "The general store should retain its equipment selection"):
		return
	player._close_shop()
	await process_frame
	if not _check(player.inventory_buttons[27].get_global_rect().end.y <= root.get_visible_rect().end.y, "Rune stacks should not push the inventory outside the window"):
		return
	player.interface_tabs.current_tab = 5
	await process_frame
	var spell_grid: GridContainer = player.interface_tabs.get_node("Spells/VBox/Schools/Power/Grid")
	if not _check(spell_grid.get_global_rect().end.y <= player.inventory_panel.get_global_rect().end.y, "The spell grid should fit in the interface"):
		return
	await _drag(spell_grid.get_child(0), demo.hotbar_buttons[2])
	player.interface_tabs.current_tab = 3
	if not _check(demo.hotbar[2] == "ember", "Spells should be assignable to hotbar slots"):
		return

	var goblin = world.get_node("Goblin")
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.camera.look_at(goblin.global_position + Vector3(0, 0.8, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(goblin.global_position + Vector3(0, 0.8, 0)))
	goblin.attack_time = 100.0
	player.player_attack_time = 100.0
	if not _check(demo.target == goblin, "Clicking a goblin should select the spell target"):
		return
	var hotbar_position: Vector2 = demo.hotbar_buttons[0].get_global_rect().get_center()
	_motion(hotbar_position)
	_mouse_button(hotbar_position, true)
	_mouse_button(hotbar_position, false)
	if not _check(goblin.health == 7 and demo.runes.air_rune == 8 and demo.runes.mind_rune == 9 and demo.runes.fire_rune == 9 and demo.magic_xp == 22, "Level-one Ember Dart should consume its runes, damage its target and award Magic XP"):
		return
	demo.cast_slot(0)
	if not _check(goblin.health == 7 and demo.runes.air_rune == 8, "Casting during cooldown must not consume runes"):
		return
	demo.spell_cooldown = 0.0
	demo.runes.mind_rune = 0
	player.inventory_slots[player.inventory_slots.find("mind_rune")] = ""
	demo.cast_slot(0)
	if not _check(goblin.health == 7 and demo.runes.air_rune == 8, "A spell without enough runes must not cause damage"):
		return
	demo.runes.mind_rune = 9
	player.inventory_slots[player.inventory_slots.find("")] = "mind_rune"
	demo.magic_xp = 388
	goblin.health = 5
	demo.cast_slot(2)
	if not _check(goblin.health == 0 and demo.magic_xp == 404 and demo.runes.air_rune == 6 and demo.runes.mind_rune == 8 and demo.runes.fire_rune == 8 and get_nodes_in_group("loot").size() == 1, "Ember Dart should use its runes and drop loot on a lethal hit"):
		return
	goblin.reset_health()
	demo.target = null
	player._stop_action("Test.")
	var blocked_goblin = world.get_node("Goblin2")
	player.global_position = blocked_goblin.home + Vector3(6.3, 0.05, 0)
	player.velocity = Vector3.ZERO
	await _frames(15)
	demo.select_goblin(blocked_goblin)
	demo.spell_cooldown = 0.0
	demo.cast_slot(0)
	if not _check(blocked_goblin.health == 15 and demo.runes.air_rune == 6 and player.message_label.text.contains("blocked"), "Walls must block spells without consuming runes"):
		return

	var copper = world.get_node("CopperRock")
	var tin = world.get_node("TinRock")
	player.global_position = copper.global_position + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	demo.start_mining(copper)
	if not _check(demo.mining == null and copper.available, "Mining needs a pickaxe"):
		return
	player._add_items("pickaxe",1)
	player.camera.look_at(copper.global_position + Vector3(0, 0.5, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(copper.global_position + Vector3(0, 0.5, 0)))
	if not _check(demo.mining == copper, "Clicking a nearby ore rock should start mining"):
		return
	await _frames(30)
	if not _check(not player.inventory_slots.has("copper_ore"), "Mining should take time rather than producing ore immediately"):
		return
	await _frames(95)
	if not _check(player.inventory_slots.count("copper_ore") == 1 and demo.mining_xp == 17 and not copper.available, "Mining should produce ore, XP and depletion"):
		return
	demo.start_mining(copper)
	if not _check(demo.mining == null, "A depleted rock should not be mineable"):
		return
	copper.respawn_time = 0.01
	await _frames(3)
	if not _check(copper.available, "Depleted ore should respawn"):
		return
	player.global_position = tin.global_position + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	demo.start_mining(tin)
	demo.mine_time = 0.0
	await _frames(2)
	if not _check(player.inventory_slots.count("tin_ore") == 1 and demo.mining_xp == 34, "Tin should use the same mining loop"):
		return
	var furnace = world.get_node("Landmarks/Furnace")
	var anvil = world.get_node("Landmarks/Anvil")
	player.global_position = Vector3(-21.87, 0.05, -6.05)
	player.camera_pivot.rotation.y = PI
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.camera.look_at(furnace.global_position + Vector3(0, 0.7, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(furnace.global_position + Vector3(0, 0.7, 0)))
	if not _check(player.inventory_slots.count("bronze_bar") == 1 and not player.inventory_slots.has("copper_ore") and not player.inventory_slots.has("tin_ore") and demo.smithing_xp == 6, "The furnace should turn both ores into a bronze bar"):
		return
	demo.use_station(furnace)
	if not _check(player.inventory_slots.count("bronze_bar") == 1 and demo.smithing_xp == 6, "Smelting without both ores must not produce extra bars or XP"):
		return
	demo.use_station(anvil)
	if not _check(player.inventory_slots.has("bronze_sword") and not player.inventory_slots.has("bronze_bar") and demo.smithing_xp == 18, "The anvil should turn a bronze bar into an equipable sword"):
		return

	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_bank()
	player._deposit_logs()
	if not _check(demo.runes.air_rune == 0 and demo.bank_items.air_rune == 6 and demo.bank_items.mind_rune == 8, "Banking should preserve rune stacks"):
		return
	if not _check(not player.bank_panel.get_global_rect().intersects(world.get_node("HUD/MinimapPanel").get_global_rect()), "The expanded bank controls should not overlap the minimap"):
		return
	player.hud.bank_slots.air_rune.pressed.emit()
	if not _check(demo.runes.air_rune == 6 and demo.bank_items.air_rune == 0, "Rune stacks should be withdrawable"):
		return
	player._close_bank()
	player._save_progress()
	world.queue_free()
	await process_frame
	var legacy := ConfigFile.new()
	if not _check(legacy.load(test_path) == OK, "Could not read the demo save"):
		return
	if not _check(legacy.get_value("progress", "spell_hotbar") == PackedStringArray(["ember", "", "ember"]), "Dragged spell assignments should be saved"):
		return
	legacy.set_value("progress", "spell_hotbar", PackedStringArray(["wind", "ember", "ember"]))
	if not _check(legacy.save(test_path) == OK, "Could not create an old spell hotbar"):
		return
	var restored_world := preload("res://scenes/main.tscn").instantiate()
	var restored = restored_world.get_node("Player")
	restored.save_path = test_path
	root.add_child(restored_world)
	await _frames(15)
	if not _check(not restored.saving_blocked and restored.demo.magic_xp == 404 and restored.demo.mining_xp == 34 and restored.demo.smithing_xp == 18 and restored.demo.hotbar == PackedStringArray(["", "ember", "ember"]) and restored.demo.hotbar_buttons[0].icon == null and restored.demo.hotbar_buttons[1].icon != null and restored.message_label.text.contains("Wind Dart was removed") and restored.demo.runes.air_rune == 6 and restored.demo.bank_items.mind_rune == 8, "Old Wind assignments should clear while other progress and Ember assignments survive reload"):
		return
	var last_goblin = restored_world.get_node("Goblin")
	restored.global_position = last_goblin.home + Vector3(0, 0.05, -1.6)
	restored.velocity = Vector3.ZERO
	await _frames(15)
	restored.demo.runes.air_rune = 2
	restored.demo.runes.mind_rune = 1
	restored.demo.runes.fire_rune = 1
	restored.inventory_slots[restored.inventory_slots.find("")] = "mind_rune"
	restored.demo.select_goblin(last_goblin)
	last_goblin.attack_time = 100.0
	restored.player_attack_time = 100.0
	restored.demo.cast_slot(2)
	if not _check(not restored.inventory_slots.has("air_rune") and not restored.inventory_slots.has("mind_rune") and not restored.inventory_slots.has("fire_rune"), "Casting the last rune in a stack should free its inventory slot"):
		return
	restored_world.queue_free()
	await process_frame
	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read the demo save"):
		return
	if not _check(invalid.get_value("progress", "spell_hotbar") == PackedStringArray(["", "ember", "ember"]), "Migrated spell assignments should be saved without Wind Dart"):
		return
	invalid.set_value("progress", "spell_hotbar", PackedStringArray(["unknown", "ember", "ember"]))
	var validator = preload("res://scripts/gameplay/demo_systems.gd").new()
	var unknown_rejected: bool = not validator.load_progress(invalid, invalid.get_value("progress", "inventory_slots"))
	validator.free()
	if not _check(unknown_rejected, "Unknown saved spells should still be rejected"):
		return
	invalid.set_value("progress", "spell_hotbar", PackedStringArray(["", "ember", "ember"]))
	var bad_runes: Dictionary = invalid.get_value("progress", "runes")
	bad_runes["air_rune"] = -1
	invalid.set_value("progress", "runes", bad_runes)
	if not _check(invalid.save(test_path) == OK, "Could not create an invalid demo save"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad = bad_world.get_node("Player")
	bad.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad.saving_blocked, "Invalid rune data must disable saving"):
		return
	bad._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "runes")["air_rune"] == -1, "Invalid rune data must not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Demo systems tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _drag(source: Control, target: Control) -> void:
	var from := source.get_global_rect().get_center()
	var to := target.get_global_rect().get_center()
	_motion(from)
	_mouse_button(from, true)
	_motion(from + Vector2(12, 0), MOUSE_BUTTON_MASK_LEFT, Vector2(12, 0))
	await process_frame
	_motion(to, MOUSE_BUTTON_MASK_LEFT, to - from)
	await process_frame
	_mouse_button(to, false)
	await process_frame


func _motion(position: Vector2, mask: int = 0, relative: Vector2 = Vector2.ZERO) -> void:
	var event := InputEventMouseMotion.new()
	event.position = position
	event.global_position = position
	event.relative = relative
	event.button_mask = mask
	root.push_input(event, true)


func _mouse_button(position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = position
	event.global_position = position
	event.pressed = pressed
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(event, true)


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
