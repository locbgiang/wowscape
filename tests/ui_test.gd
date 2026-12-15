extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://scenes/main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	var minimap_panel: Control = world.get_node("HUD/MinimapPanel")
	if not _check_layout(player, minimap_panel):
		return
	if not _check(minimap_panel.get_global_rect().end.y <= player.inventory_panel.get_global_rect().position.y and player.minimap_viewport.world_3d == root.world_3d, "The minimap should show the game world above the bag"):
		return
	if not _check(absf(player.minimap_camera.global_position.x - player.global_position.x) < 0.01 and absf(player.minimap_camera.global_position.z - player.global_position.z) < 0.01, "The minimap should follow the player"):
		return
	var original_size := root.size
	for window_size in [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1400, 700)]:
		root.size = window_size
		await _frames(4)
		if not _check_layout(player, minimap_panel):
			return
	root.size = original_size
	await _frames(4)
	var tabs: TabContainer = player.interface_tabs
	var names := ["Combat Options", "Skills", "Quests", "Bag", "Equipment", "Spells"]
	if not _check(tabs.get_tab_count() == names.size() and tabs.current_tab == 3, "The interface should open on the bag with six tabs"):
		return
	for index in names.size():
		if not _check(tabs.get_tab_title(index).is_empty() and tabs.get_tab_icon(index) != null and tabs.get_tab_bar().get_tab_tooltip(index) == names[index], "Tabs should have the requested names and order"):
			return
	var tab_bar := tabs.get_tab_bar()
	if not _check(tab_bar.get_tab_rect(5).size.x > 0 and tab_bar.get_tab_rect(5).end.x <= tab_bar.size.x, "All six tabs should fit in the interface"):
		return

	_click_tab(tabs, 1)
	await process_frame
	if not _check(tabs.current_tab == 1 and player.hud.tiles.Attack.is_visible_in_tree() and not player.inventory_grid.is_visible_in_tree(), "The Skills tab should show skills instead of the bag"):
		return
	var grid_skills = player.hud.tiles.Attack.get_parent()
	if not _check(grid_skills.columns == 3 and player.hud.tiles.size() == 10 and player.hud.total.text == "Total level\n19", "All ten starting skills should contribute to total level"):
		return
	for tile in player.hud.tiles.values():
		if not _check(tile.badge != null and tile.get_global_rect().end.x <= player.inventory_panel.get_global_rect().end.x, "Each skill needs an icon and must fit"):
			return
	player.health = 7
	player.attack_xp = 100
	player._update_skills_ui()
	_click_control(player.hud.tiles.Attack)
	if not _check(player.hud.tiles.Hitpoints.current == 7 and player.hud.tiles.Hitpoints.level == 10 and player.hud.total.text == "Total level\n20", "Current health should not reduce total level"):
		return
	if not _check(player.hud.details.text.contains("100 XP") and player.hud.tiles.Attack.level == 2, "The Skills tab should show current XP"):
		return
	_click_tab(tabs, 2)
	await process_frame
	if not _check(tabs.current_tab == 2 and tabs.get_tab_control(2).get_node("VBox/Journal").text == "No quests available.", "The Quests tab should show an empty journal"):
		return
	_click_tab(tabs, 3)
	await process_frame
	player._add_items("bronze_sword", 1)
	player._update_skills_ui()
	var sword_slot: int = player.inventory_slots.find("bronze_sword")
	_click_control(player.inventory_buttons[sword_slot])
	if not _check(player.equipped_weapon == "bronze_sword", "Equipping from the bag should still work"):
		return
	_click_tab(tabs, 4)
	await process_frame
	if not _check(player.weapon_button.is_visible_in_tree() and not player.weapon_button.disabled, "Equipped gear should appear in the Equipment tab"):
		return
	var portrait = tabs.get_node("Equipment/VBox/Portrait")
	var yaw: float = portrait.figure.rotation.y
	var center: Vector2 = portrait.get_global_rect().get_center()
	_motion(center)
	_mouse_button(center, true)
	_motion(center + Vector2(20, 0), MOUSE_BUTTON_MASK_LEFT, Vector2(20, 0))
	_mouse_button(center + Vector2(20, 0), false)
	if not _check(portrait.is_visible_in_tree() and not is_equal_approx(yaw, portrait.figure.rotation.y), "Dragging the preview should rotate the hero"):
		return
	_click_control(player.weapon_button)
	if not _check(player.equipped_weapon == "" and player.inventory_slots.has("bronze_sword"), "Clicking equipped gear should return it to the bag"):
		return
	_click_tab(tabs, 5)
	await process_frame
	var schools: TabContainer = tabs.get_tab_control(5).get_node("VBox/Schools")
	var school_names := ["Power", "Body", "Mind", "Life", "Soul"]
	var grid: GridContainer = schools.get_node("Power/Grid")
	var spell = grid.get_child(0)
	if not _check(tabs.current_tab == 5 and schools.get_tab_count() == 5 and schools.current_tab == 0 and schools.get_parent().get_child_count() == 1 and schools.get_node("Power").get_child_count() == 2 and spell.is_visible_in_tree() and not player.weapon_button.is_visible_in_tree(), "Spells should open directly on the Power grid with the spell guide"):
		return
	var school_bar := schools.get_tab_bar()
	if not _check(school_bar.get_tab_rect(4).size.x > 0 and school_bar.get_tab_rect(4).end.x <= school_bar.size.x, "All five school tabs should fit"):
		return
	if not _check(grid.columns == 4 and grid.get_child_count() == 16 and spell.spell_id == "ember" and spell.icon != null and grid.get_child(1).disabled and grid.get_global_rect().end.y <= player.inventory_panel.get_global_rect().end.y and minimap_panel.get_global_rect().end.y <= player.inventory_panel.get_global_rect().position.y, "Power should show Ember Dart in a bag-like grid that fits without overlapping the minimap"):
		return
	await _drag(spell, player.demo.hotbar_buttons[1])
	if not _check(player.demo.hotbar[1] == "ember" and player.demo.hotbar_buttons[1].icon == spell.icon and player.demo.hotbar_buttons[1].text.contains("Ember"), "Dragging a spell to an empty hotbar slot should assign it"):
		return
	_click_control_right(player.demo.hotbar_buttons[0])
	if not _check(player.demo.hotbar[0] == "" and player.demo.hotbar_buttons[0].icon == null, "Right-clicking a hotbar slot should clear it"):
		return
	await _drag(spell, player.demo.hotbar_buttons[0])
	await _drag(spell, player.demo.hotbar_buttons[1])
	if not _check(player.demo.hotbar[0] == "ember" and player.demo.hotbar[1] == "ember", "Dropping onto empty or occupied hotbar slots should assign the spell"):
		return
	var target = player.demo.hotbar_buttons[2]
	if not _check(not target._can_drop_data(Vector2.ZERO, {"inventory": player, "slot": 0}) and not target._can_drop_data(Vector2.ZERO, {"spellbook": player.demo, "spell_id": "unknown"}), "Hotbar slots must reject inventory items and unknown spells"):
		return
	await _drag(grid.get_child(1), target)
	if not _check(player.demo.hotbar[2] == "", "Empty spellbook cells must not assign spells"):
		return
	for index in range(1, school_names.size()):
		if not _check(schools.get_tab_title(index).is_empty() and schools.get_tab_icon(index) != null and school_bar.get_tab_tooltip(index) == school_names[index], "Magic schools should have the requested names and order"):
			return
		_click_tab(schools, index)
		await process_frame
		var school_grid: GridContainer = schools.get_tab_control(index).get_node("Grid")
		if index == 1:
			await _drag(school_grid.get_child(0), player.demo.hotbar_buttons[2])
			await _drag(player.demo.hotbar_buttons[2], player.demo.hotbar_buttons[1])
			if not _check(player.demo.hotbar == PackedStringArray(["ember","ward","ember"]), "Dragging hotbar spells should swap bindings"):
				return
		if not _check(schools.current_tab == index and schools.get_tab_control(index).get_child_count() == 2 and school_grid.get_child(0).icon != null and school_grid.columns == 4 and school_grid.get_child_count() == 16 and school_grid.get_global_rect().end.y <= player.inventory_panel.get_global_rect().end.y and minimap_panel.get_global_rect().end.y <= player.inventory_panel.get_global_rect().position.y and not spell.is_visible_in_tree() and player.demo.hotbar[0] == "ember", "Other schools should show the grid and guide without overlapping the minimap or changing the hotbar"):
			return
	_click_tab(schools, 0)
	await process_frame
	if not _check(school_bar.get_tab_tooltip(0) == "Power" and spell.is_visible_in_tree() and player.demo.hotbar[0] == "ember", "Returning to Power should preserve the spell assignment"):
		return
	_click_tab(tabs, 0)
	await process_frame
	if not _check(player.combat_weapon_label.is_visible_in_tree() and player.combat_weapon_label.text.contains("Unarmed"), "Combat Options should reflect the current weapon (selected: %d, first tab: %s, bar size: %s)" % [tabs.current_tab, tab_bar.get_tab_rect(0), tab_bar.size]):
		return

	player.global_position = Vector3(-10.8, 0.05, -2)
	player.velocity = Vector3.ZERO
	await _frames(15)
	if not _check(absf(player.minimap_camera.global_position.x - player.global_position.x) < 0.01 and absf(player.minimap_camera.global_position.z - player.global_position.z) < 0.01, "The minimap should follow the player after moving"):
		return
	player._add_logs(4)
	player._open_bank()
	await _frames(3)
	if not _check(player.bank_panel.visible and player.inventory_panel.visible and tabs.current_tab == 3 and player.bank_panel.get_global_rect().end.x < player.side_backdrop.position.x, "Banking should open a separate window alongside the bag"):
		return
	_click_control(player.deposit_button)
	if not _check(player.bank_logs == 4 and player.logs == 0, "Deposit inventory should move the stack to the bank"):
		return
	await process_frame
	_click_control(player.hud.bank_slots.log)
	if not _check(player.logs == 4 and player.bank_logs == 0 and player.hud.bank_slots.size() == 6 + player.demo.EXTRA_ITEMS.size(), "Clicking a bank stack should return it to the bag"):
		return
	_click_control(player.close_bank_button)
	if not _check(player.inventory_panel.visible and tabs.current_tab == 0, "Closing the bank should restore the selected tab"):
		return
	player.global_position = Vector3(0.9, 0.05, -0.36)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._add_coins(5)
	player._open_shop()
	await _frames(3)
	if not _check(player.shop_panel.visible and player.inventory_panel.visible and tabs.current_tab == 3 and player.shop_panel.get_global_rect().end.x < player.side_backdrop.position.x, "Shopping should open a separate window alongside the bag"):
		return
	_click_control(player.buy_net_button)
	if not _check(player.inventory_slots.has("fishing_net") and player.coins == 0, "Buying from the stock grid should update the bag"):
		return
	_click_control(player.close_shop_button)
	if not _check(player.inventory_panel.visible and tabs.current_tab == 0, "Closing the shop should restore the selected tab"):
		return

	world.queue_free()
	print("UI tests passed.")
	quit(0)


func _click_tab(tabs: TabContainer, index: int) -> void:
	var bar := tabs.get_tab_bar()
	_click_at(bar.global_position + bar.get_tab_rect(index).get_center())


func _check_layout(player, minimap_panel: Control) -> bool:
	var viewport_width: float = root.get_visible_rect().size.x
	var boundary: float = player.side_backdrop.get_global_rect().position.x
	var projected_center: Vector2 = player.camera.unproject_position(player.camera_pivot.global_position)
	return _check(absf(boundary - viewport_width * 0.7) < 1.0 and absf(player.side_backdrop.size.x - viewport_width * 0.3) < 1.0 and absf(projected_center.x - boundary * 0.5) < 1.0 and _panel_in_sidebar(minimap_panel, player) and _panel_in_sidebar(player.inventory_panel, player), "The game and sidebar should remain 70/30 with the camera centered and panels inside the sidebar")


func _panel_in_sidebar(panel: Control, player) -> bool:
	var panel_rect := panel.get_global_rect()
	return panel_rect.position.x >= player.side_backdrop.get_global_rect().position.x and panel_rect.end.x <= root.get_visible_rect().end.x + 0.5


func _click_control(control: Control) -> void:
	_click_at(control.get_global_rect().get_center())


func _click_control_right(control: Control) -> void:
	var position := control.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_RIGHT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		root.push_input(event, true)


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


func _click_at(position: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = position
		event.global_position = position
		root.push_input(event, true)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
	return condition
