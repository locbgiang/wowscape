extends SceneTree

var world
var player
var demo
var failed := false


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for i in count:
		await physics_frame


func visit(point: Vector3) -> void:
	player.global_position = point + Vector3.UP * 0.065
	player.velocity = Vector3.ZERO
	await frames(16)


func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	player._unhandled_input(event)


func check(ok: bool, detail: String) -> void:
	if not ok:
		push_error(detail + " / " + player.message_label.text)
		failed = true


func run() -> void:
	world = preload("res://scenes/main.tscn").instantiate()
	player = world.get_node("Player")
	player.persistence_enabled = false
	root.add_child(world)
	demo = player.demo
	await frames(16)
	key(KEY_B)
	await frames(3)
	check(player.sidebar_closed and not player.inventory_panel.visible and player.side_backdrop.size.x < 1, "Collapse the sidebar")
	check(absf(player.camera.unproject_position(player.camera_pivot.global_position).x-root.get_visible_rect().size.x*0.5)<1, "Recenter camera")
	key(KEY_J)
	check(player.interface_tabs.current_tab == 2 and not player.sidebar_closed, "Journal should reopen sidebar")
	key(KEY_K)
	check(player.interface_tabs.current_tab == 5, "Spellbook shortcut")
	await visit(Vector3(-13,0,11))
	for tool in ["fishing_net","axe","pickaxe"]:
		player._add_items(tool,1)
	player._start_fishing()
	await frames(126)
	check(player.inventory_slots.has("raw_fish") and player.model_animation.current_animation == "Fish", "Fishing pose and catch")
	await visit(Vector3(-5,0,-2.5))
	player.start_chopping(world.get_node("Tree"))
	await frames(ceili(player.CHOP_INTERVAL*60)+4)
	player._light_fire()
	player._on_inventory_slot_pressed(player.inventory_slots.find("raw_fish"))
	player._cook_fish(get_first_node_in_group("fires"))
	check(player.inventory_slots.has("cooked_fish"), "Cook the catch")
	key(KEY_G)
	check(player.coins == 0, "No remote sale")
	await visit(Vector3(10,0,5))
	player.coins = 9223372036854775807
	key(KEY_G)
	check(player.inventory_slots.has("cooked_fish"), "Roll back rejected payment")
	player.coins = 0
	key(KEY_G)
	key(KEY_G)
	check(player.coins == 2 and not player.inventory_slots.has("cooked_fish"), "Pay once per fish")
	player._add_items("cooked_fish",2)
	key(KEY_G)
	key(KEY_G)
	check(player.coins == 6, "Fish have a fixed resale price")
	await visit(Vector3(13,0,-2.7))
	player.set_sidebar(true)
	player._open_shop(world.get_node("MagicShop"))
	demo._buy_runes()
	player._close_shop()
	check(player.sidebar_closed and demo.runes.air_rune == 10, "Fish sales fund runes")
	demo._assign_spell("mend",1)
	demo.cast_slot(1)
	check(demo.runes.mind_rune == 10, "Do not spend runes when full")
	player.health = 3
	demo.cast_slot(1)
	check(player.health == 7 and demo.runes.mind_rune == 8, "Bloom heals")
	await visit(Vector3(-71,0,-10))
	var goblin = world.get_node("Goblin")
	demo.cycle_target(false)
	demo.spell_cooldown = 0
	demo._assign_spell("ward",2)
	demo.cast_slot(2)
	goblin.engage(player)
	player.receive_goblin_attack(goblin)
	check(player.health == 7 and demo.ward_time == 0, "Ward blocks one blow")
	demo._assign_spell("frost",2)
	demo.spell_cooldown = 0
	demo.cast_slot(2)
	check(goblin.health == 15, "Rime needs level 2")
	demo.magic_xp = 83
	demo.cast_slot(2)
	check(goblin.health == 10 and goblin.root_time > 0, "Rime hits and roots")
	for i in 2:
		demo.spell_cooldown = 0
		demo.cast_slot(0)
	check(goblin.health == 0, "Defeating a goblin should count")
	for name in ["TinRock","CopperRock"]:
		var rock = world.get_node(name)
		await visit(rock.global_position + Vector3(0,0,-1.6))
		demo.start_mining(rock)
		await frames(125)
	await visit(Vector3(-21.87,0,-6.05))
	demo.use_station(world.get_node("Landmarks/Furnace"))
	demo.use_station(world.get_node("Landmarks/Anvil"))
	check(player.inventory_slots.has("bronze_sword"), "Forge from the two mined ores")
	await visit(Vector3(-9,world.get_node("Landmarks").KEEP_HEIGHT,-37.4))
	demo._assign_spell("home",2)
	var config := ConfigFile.new()
	demo.save_progress(config)
	var restored := preload("res://scripts/gameplay/demo_systems.gd").new()
	check(not config.has_section_key("progress","first_light"), "New saves do not store quest flags")
	config.set_value("progress","first_light",7)
	check(restored.load_progress(config,player.inventory_slots) and restored.hotbar[2] == "home", "Ignore old quest flags and preserve spells")
	restored.free()
	demo.cast_slot(2)
	check(player.global_position.is_equal_approx(player.spawn_position), "Return to the pier")
	world.queue_free()
	await process_frame
	if not failed:
		print("Trade and progression tests passed.")
	quit(int(failed))
