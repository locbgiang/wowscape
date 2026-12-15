extends SceneTree

var test_path := "user://adventure_test_%d.cfg" % Time.get_ticks_usec()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "logs", 0)
	legacy.set_value("progress", "bank_logs", 4)
	legacy.set_value("progress", "woodcutting_xp", 100)
	if not _check(legacy.save(test_path) == OK, "Could not create legacy save"):
		return
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.save_path = test_path
	root.add_child(world)
	var goblin = world.get_node("Goblin")
	await _frames(15)
	if not _check(player.inventory_buttons[27].get_global_rect().end.y <= root.get_visible_rect().end.y, "Inventory slots should fit in the game window"):
		return
	if not _check(player.coins == 0 and player.defence_xp == 0 and player.equipped_weapon == "" and player.bank_logs == 4, "Existing saves must retain progress and start new fields empty"):
		return
	if not _check(get_nodes_in_group("goblins").size() == 3 and get_nodes_in_group("fishing_spots").size() == 3, "The starter area should contain multiple goblins and fishing spots"):
		return
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_combat(goblin)
	goblin.attack_time = 100.0
	player.player_attack_time = 0.0
	player.combat_rng.seed = 4
	await _frames(2)
	if not _check(goblin.health == 15 and player.attack_xp == 0, "A missed attack should not deal damage or award XP"):
		return
	goblin.attack_time = 0.0
	player.player_attack_time = 100.0
	player.combat_rng.seed = 4
	await _frames(2)
	if not _check(player.health == 10 and player.defence_xp == 0, "A missed goblin attack should not deal damage or award Defence XP"):
		return
	goblin.attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(2)
	if not _check(player.health == 8 and player.defence_xp == 8, "Damage from a goblin should award Defence XP"):
		return
	for i in 5:
		await _hit(player, goblin)
	if not _check(goblin.health == 0 and player.attack_xp == 60 and get_nodes_in_group("loot").size() == 1, "Defeating a goblin should drop loot and award Attack XP"):
		return
	await _frames(3)
	var loot = get_nodes_in_group("loot")[0]
	player.camera.look_at(loot.global_position + Vector3(0, 0.3, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(loot.global_position + Vector3(0, 0.3, 0)))
	await process_frame
	if not _check(player.coins == 5 and player.inventory_slots.count("coins") == 1 and player.inventory_slots.count("raw_fish") == 1 and get_nodes_in_group("loot").is_empty(), "Aiming at loot should collect coins and an item"):
		return
	var coin_slot: int = player.inventory_slots.find("coins")
	var coin_button = player.inventory_buttons[coin_slot]
	if not _check(coin_button.icon != null and coin_button.coin_count.visible and coin_button.coin_count.text == "5", "Collected coins should appear as an icon with their count in the inventory"):
		return
	player.move_inventory_item(coin_slot, 27)
	if not _check(coin_button.icon == null and player.inventory_buttons[27].coin_count.text == "5" and player.inventory_buttons[27].icon != null, "Moving coins should move the icon and count with them"):
		return
	player.move_inventory_item(27, coin_slot)
	coin_button.set_coin_amount(12345678)
	if not _check(coin_button.coin_count.text == "12M", "Large coin stacks should fit in the inventory slot"):
		return
	player._update_skills_ui()

	goblin.respawn_time = 0.01
	await _frames(3)
	player._start_combat(goblin)
	for i in 5:
		await _hit(player, goblin)
	if not _check(get_nodes_in_group("loot").size() == 1, "A respawned goblin should drop loot again"):
		return
	player._pick_up_loot(get_nodes_in_group("loot")[0])
	await process_frame
	if not _check(player.coins == 10 and player.inventory_slots.count("coins") == 1 and player.inventory_slots.count("raw_fish") == 2, "Coins should stack in one slot"):
		return
	if not _check(coin_button.coin_count.text == "10", "The coin icon should show the updated stack count"):
		return

	player.global_position = Vector3(0.9, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player.camera.look_at(world.get_node("Shop").global_position + Vector3(0, 0.55, 0))
	await _frames(2)
	player._interact(player.camera.unproject_position(world.get_node("Shop").global_position + Vector3(0, 0.55, 0)))
	if not _check(player.shop_panel.visible, "Aiming at the nearby shop should open it"):
		return
	if not _check(player.inventory_panel.visible and player.shop_panel.get_global_rect().end.x <= player.side_backdrop.position.x and player.shop_panel.get_global_rect().end.y <= root.get_visible_rect().end.y, "The shop controls should fit without overlapping the inventory"):
		return
	player.buy_sword_button.pressed.emit()
	if not _check(player.coins == 0 and player.inventory_slots.count("coins") == 0 and player.inventory_slots.count("bronze_sword") == 1, "Buying a sword should spend coins and add the item"):
		return
	if not _check(coin_button.icon == player.demo.Icons.get_icon("bronze_sword") and not coin_button.coin_count.visible, "Spending the last coins should remove their icon and count"):
		return
	player.buy_net_button.pressed.emit()
	if not _check(player.inventory_slots.count("fishing_net") == 0, "Buying without enough coins must not create an item"):
		return
	player._close_shop()
	var sword_slot: int = player.inventory_slots.find("bronze_sword")
	player._on_inventory_slot_pressed(sword_slot)
	if not _check(player.equipped_weapon == "bronze_sword" and player.inventory_slots.count("bronze_sword") == 0, "Clicking a sword should equip it"):
		return

	goblin.respawn_time = 0.01
	await _frames(3)
	player.global_position = goblin.home + Vector3(0, 0.05, -1.6)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_combat(goblin)
	await _hit(player, goblin)
	if not _check(goblin.health == 9, "Equipped sword should increase damage"):
		return
	await _hit(player, goblin)
	await _hit(player, goblin)
	if not _check(goblin.health == 0, "Sword attacks should defeat the goblin"):
		return
	player._pick_up_loot(get_nodes_in_group("loot")[0])
	await process_frame
	player.global_position = Vector3(0.9, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_shop()
	player.buy_net_button.pressed.emit()
	if not _check(player.coins == 0 and player.inventory_slots.count("fishing_net") == 1 and is_equal_approx(player._fishing_interval(), 1.2), "A purchased net should speed up fishing"):
		return
	player._close_shop()

	goblin.home = Vector3(-10, 0, 5)
	goblin.respawn_time = 0.01
	await _frames(3)
	player.global_position = Vector3(-10, 0.05, 3.4)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._start_combat(goblin)
	player._stop_action("You stop attacking.")
	goblin.attack_time = 0.0
	player.combat_rng.seed = 1
	await _frames(2)
	if not _check(player.health == 6 and player.defence_xp == 16 and goblin.target == player, "The goblin should still attack and train Defence after you stop attacking"):
		return
	player._start_combat(goblin)
	goblin.attack_time = 100.0
	player.global_position = Vector3(-6, 0.05, 3.4)
	var start_distance: float = goblin.global_position.distance_to(player.global_position)
	await _frames(60)
	if not _check(goblin.target == player and goblin.global_position.distance_to(player.global_position) < start_distance - 0.5, "An engaged goblin should pursue a fleeing player"):
		return
	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(3)
	player._open_bank()
	if not _check(not player.bank_panel.visible, "The bank must not open while a goblin is pursuing"):
		return
	player.global_position = Vector3(0.3, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(3)
	player._open_shop()
	if not _check(not player.shop_panel.visible, "The shop must not open while a goblin is pursuing"):
		return
	player.global_position = Vector3(1, 0.05, -10)
	player.velocity = Vector3.ZERO
	await _frames(5)
	if not _check(goblin.target == null and goblin.health == 15, "A goblin should disengage and heal when its leash is exceeded"):
		return

	player.global_position = Vector3(-3, 0.05, 11)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_items("fishing_pole",1)
	player._add_items("bait",1)
	player.camera.look_at(world.get_node("FishingSpot2").global_position)
	await _frames(2)
	player._interact(player.camera.unproject_position(world.get_node("FishingSpot2").global_position))
	if not _check(player.fishing and player.active_fishing_spot == world.get_node("FishingSpot2"), "The second fishing spot should be usable"):
		return
	player._stop_action("Test finished fishing.")
	player.global_position = Vector3(-14, 0.05, -5.7)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_items("axe",1)
	player.start_chopping(world.get_node("Tree2"))
	player.chop_time = 0.0
	await _frames(2)
	if not _check(player.inventory_slots.count("log") == 1, "The additional trees should be harvestable"):
		return
	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_coins(7)
	player._open_bank()
	await process_frame
	if not _check(player.inventory_panel.visible and player.bank_panel.get_global_rect().end.x <= player.side_backdrop.position.x and player.bank_panel.get_global_rect().end.y <= root.get_visible_rect().end.y, "The bank controls should fit without overlapping the inventory"):
		return
	player._deposit_logs()
	if not _check(player.bank_nets == 1 and player.bank_raw_fish == 3 and player.bank_coins == 7 and player.equipped_weapon == "bronze_sword" and is_equal_approx(player._fishing_interval(), 2.0), "Banking should store carried items without removing equipped gear"):
		return
	player._withdraw_coins()
	if not _check(player.coins == 7 and player.inventory_slots.count("coins") == 1 and player.bank_coins == 0, "Coins should be withdrawable as one stack"):
		return
	player._deposit_logs()
	player._withdraw_equipment("fishing_net")
	if not _check(player.bank_nets == 0 and is_equal_approx(player._fishing_interval(), 1.2), "Withdrawing a net should restore its effect"):
		return
	player._deposit_logs()
	player._close_bank()
	player._unequip_weapon()
	if not _check(player.equipped_weapon == "" and player.inventory_slots.count("bronze_sword") == 1, "A weapon should be removable into inventory"):
		return
	player._open_bank()
	player._deposit_logs()
	if not _check(player.bank_swords == 1, "A carried sword should be bankable"):
		return
	player._withdraw_equipment("bronze_sword")
	player._close_bank()
	player._on_inventory_slot_pressed(player.inventory_slots.find("bronze_sword"))
	var attack_xp: int = player.attack_xp
	var defence_xp: int = player.defence_xp
	world.queue_free()
	await process_frame

	var reloaded := preload("res://scenes/main.tscn").instantiate()
	var restored = reloaded.get_node("Player")
	restored.save_path = test_path
	root.add_child(reloaded)
	if not _check(not restored.saving_blocked and restored.equipped_weapon == "bronze_sword" and restored.bank_nets == 1 and restored.bank_raw_fish == 3 and restored.bank_coins == 7 and restored.attack_xp == attack_xp and restored.defence_xp == defence_xp, "Equipment, bank and combat skills should persist"):
		return
	restored._add_coins(7)
	restored._save_progress()
	reloaded.queue_free()
	await process_frame

	var coin_reload := preload("res://scenes/main.tscn").instantiate()
	var coin_player = coin_reload.get_node("Player")
	coin_player.save_path = test_path
	root.add_child(coin_reload)
	if not _check(coin_player.coins == 7 and coin_player.inventory_slots.count("coins") == 1 and coin_player.bank_coins == 7, "Carried and banked coins should survive reload"):
		return
	var restored_coin_button = coin_player.inventory_buttons[coin_player.inventory_slots.find("coins")]
	if not _check(restored_coin_button.icon != null and restored_coin_button.coin_count.visible and restored_coin_button.coin_count.text == "7", "Reloaded coins should appear with their count"):
		return
	coin_reload.queue_free()
	await process_frame
	var invalid := ConfigFile.new()
	if not _check(invalid.load(test_path) == OK, "Could not read the adventure save"):
		return
	invalid.set_value("progress", "coins", 0)
	if not _check(invalid.save(test_path) == OK, "Could not create inconsistent coin data"):
		return
	var bad_world := preload("res://scenes/main.tscn").instantiate()
	var bad_player = bad_world.get_node("Player")
	bad_player.save_path = test_path
	root.add_child(bad_world)
	if not _check(bad_player.saving_blocked, "Inconsistent coin slots must disable saving"):
		return
	bad_player._save_progress()
	var preserved := ConfigFile.new()
	if not _check(preserved.load(test_path) == OK and preserved.get_value("progress", "coins") == 0 and preserved.get_value("progress", "inventory_slots").count("coins") == 1, "An inconsistent save must not be overwritten"):
		return
	bad_world.queue_free()
	await process_frame

	var full_world := preload("res://scenes/main.tscn").instantiate()
	var full = full_world.get_node("Player")
	full.persistence_enabled = false
	root.add_child(full_world)
	await _frames(15)
	full._add_coins(10)
	full._add_logs(26)
	full.global_position = Vector3(0.9, 0.05, -0.36)
	full.velocity = Vector3.ZERO
	await _frames(15)
	full._open_shop()
	full._buy_item("fishing_net", 5)
	if not _check(full.coins == 10 and full.inventory_slots.count("fishing_net") == 0, "A purchase must not spend coins if the full inventory cannot hold the item"):
		return
	full._buy_item("bronze_sword", 10)
	if not _check(full._free_slots() == 0 and full.coins == 0 and full.inventory_slots.count("bronze_sword") == 1, "Spending the last coins should free a slot for a purchase"):
		return
	full._close_shop()
	full._remove_all_logs()
	full._add_coins(5)
	full._add_logs(25)
	var partial = preload("res://scenes/gameplay/loot.tscn").instantiate()
	full_world.add_child(partial)
	partial.global_position = full.global_position + Vector3(1, 0, 0)
	full._pick_up_loot(partial)
	if not _check(full.coins == 10 and partial.coins == 0 and partial.item == "raw_fish", "With a full inventory, stackable coins should be collected without losing remaining loot"):
		return
	full._remove_all_logs()
	full._pick_up_loot(partial)
	await process_frame
	if not _check(full.inventory_slots.count("raw_fish") == 1 and not is_instance_valid(partial), "Remaining loot should be collectable after freeing a slot"):
		return
	full.global_position = full_world.get_node("Goblin").home + Vector3(0, 0.05, -1.6)
	full.velocity = Vector3.ZERO
	await _frames(15)
	var training_goblin = full_world.get_node("Goblin")
	full._start_combat(training_goblin)
	training_goblin.attack_time = 100.0
	full.combat_rng.seed = 2
	full.player_attack_time = 0.0
	await _frames(2)
	if not _check(training_goblin.health == 15, "A low Attack level should miss this roll"):
		return
	full.attack_xp = 1154
	full.combat_rng.seed = 2
	full.player_attack_time = 0.0
	await _frames(2)
	if not _check(training_goblin.health == 12, "A higher Attack level should land the same roll"):
		return
	full.player_attack_time = 100.0
	full.combat_rng.seed = 5
	training_goblin.attack_time = 0.0
	await _frames(2)
	if not _check(full.health == 8, "A low Defence level should be hit on this roll"):
		return
	full.defence_xp = 4470
	full.combat_rng.seed = 5
	training_goblin.attack_time = 0.0
	await _frames(2)
	if not _check(full.health == 8, "A higher Defence level should avoid the same roll"):
		return
	full_world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	print("Adventure tests passed.")
	quit(0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _hit(player: Node, goblin: Node) -> void:
	goblin.attack_time = 100.0
	player.combat_rng.seed = 1
	player.player_attack_time = 0.0
	await _frames(2)


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
		quit(1)
	return condition
