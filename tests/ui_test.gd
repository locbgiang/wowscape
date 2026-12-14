extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var world := preload("res://main.tscn").instantiate()
	var player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	await _frames(15)

	var play_area_width: float = player.side_backdrop.get_global_rect().position.x
	var projected_center: Vector2 = player.camera.unproject_position(player.camera_pivot.global_position)
	if not _check(absf(projected_center.x - play_area_width * 0.5) < 1.0, "The camera should center the player in the unobstructed play area"):
		return
	var minimap_panel: Control = world.get_node("HUD/MinimapPanel")
	if not _check(minimap_panel.get_global_rect().end.y <= player.inventory_panel.get_global_rect().position.y and player.minimap_viewport.world_3d == root.world_3d, "The minimap should show the game world above the bag"):
		return
	if not _check(absf(player.minimap_camera.global_position.x - player.global_position.x) < 0.01 and absf(player.minimap_camera.global_position.z - player.global_position.z) < 0.01, "The minimap should follow the player"):
		return
	var original_size := root.size
	root.size = Vector2i(1280, 720)
	await _frames(4)
	play_area_width = player.side_backdrop.get_global_rect().position.x
	projected_center = player.camera.unproject_position(player.camera_pivot.global_position)
	if not _check(absf(projected_center.x - play_area_width * 0.5) < 1.0, "The camera should stay centered when the window is resized"):
		return
	root.size = original_size
	await _frames(4)
	var tabs: TabContainer = player.interface_tabs
	var names := ["Combat Options", "Skills", "Quests", "Bag", "Equipment"]
	if not _check(tabs.get_tab_count() == names.size() and tabs.current_tab == 3, "The interface should open on the bag with five tabs"):
		return
	for index in names.size():
		if not _check(tabs.get_tab_title(index) == names[index], "Tabs should have the requested names and order"):
			return
	var tab_bar := tabs.get_tab_bar()
	if not _check(tab_bar.get_tab_rect(4).size.x > 0 and tab_bar.get_tab_rect(4).end.x <= tab_bar.size.x, "All five tabs should fit in the interface"):
		return

	_click_tab(tabs, 1)
	await process_frame
	if not _check(tabs.current_tab == 1 and player.attack_label.is_visible_in_tree() and not player.inventory_grid.is_visible_in_tree(), "The Skills tab should show skills instead of the bag"):
		return
	player.attack_xp = 100
	player._update_skills_ui()
	if not _check(player.attack_label.text.contains("100 XP"), "The Skills tab should show current XP"):
		return
	_click_tab(tabs, 2)
	await process_frame
	if not _check(tabs.current_tab == 2 and tabs.get_tab_control(2).get_node("VBox/Empty").is_visible_in_tree(), "The Quests tab should show the empty journal"):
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
	_click_control(player.weapon_button)
	if not _check(player.equipped_weapon == "" and player.inventory_slots.has("bronze_sword"), "Clicking equipped gear should return it to the bag"):
		return
	_click_tab(tabs, 0)
	await process_frame
	if not _check(player.combat_weapon_label.is_visible_in_tree() and player.combat_weapon_label.text.contains("Unarmed"), "Combat Options should reflect the current weapon"):
		return

	player.global_position = Vector3(-10, 0.05, 0.3)
	player.velocity = Vector3.ZERO
	await _frames(15)
	if not _check(absf(player.minimap_camera.global_position.x - player.global_position.x) < 0.01 and absf(player.minimap_camera.global_position.z - player.global_position.z) < 0.01, "The minimap should follow the player after moving"):
		return
	player._open_bank()
	if not _check(player.bank_panel.visible and not player.inventory_panel.visible, "Banking should hide the tab panel"):
		return
	player._close_bank()
	if not _check(player.inventory_panel.visible and tabs.current_tab == 0, "Closing the bank should restore the selected tab"):
		return
	player.global_position = Vector3(-1, 0.05, 1.3)
	player.velocity = Vector3.ZERO
	await _frames(15)
	player._open_shop()
	if not _check(player.shop_panel.visible and not player.inventory_panel.visible, "Shopping should hide the tab panel"):
		return
	player._close_shop()
	if not _check(player.inventory_panel.visible and tabs.current_tab == 0, "Closing the shop should restore the selected tab"):
		return

	world.queue_free()
	print("UI tests passed.")
	quit(0)


func _click_tab(tabs: TabContainer, index: int) -> void:
	var bar := tabs.get_tab_bar()
	_click_at(bar.global_position + bar.get_tab_rect(index).get_center())


func _click_control(control: Control) -> void:
	_click_at(control.get_global_rect().get_center())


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
