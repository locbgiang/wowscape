extends SceneTree

const Items = preload("res://scripts/gameplay/items.gd")
var path := "user://gear_%d.cfg" % Time.get_ticks_usec()
var world
var player
var failed := false


func _initialize() -> void:
	run.call_deferred()


func visit(at: Vector3) -> void:
	player.global_position = at
	player.velocity = Vector3.ZERO
	for i in 20:
		await physics_frame


func check(ok: bool, detail: String) -> void:
	if not ok:
		push_error(detail)
		failed = true


func load_world() -> void:
	world = preload("res://scenes/main.tscn").instantiate()
	player = world.get_node("Player")
	player.save_path = path
	root.add_child(world)
	await physics_frame


func check_gear(part: String, id: String) -> void:
	check(player.worn(part) == id, "Wrong gear slot for "+id)
	for actor in [player.model.get_node("Character"),player.hud.portrait.figure]:
		var node = actor.gear.get(part)
		if id == "":
			check(not node, "Unequipped mesh should be removed")
		else:
			check(node != null and node.name == id and node.get_node(node.skeleton) == actor.rig and node.skin.get_bind_count() == actor.rig.get_bone_count(), "Missing bound mesh for "+id)
			if part in ["sword","shield"]:
				var bone: int = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_BONES][0]
				# In the +Z-facing rest pose the right forearm is at negative X.
				var side := -1 if part == "sword" else 1
				check(actor.rig.get_bone_global_rest(bone).origin.x*side > 0 and node.mesh.get_aabb().get_center().x*side > 0, "Wrong hand for "+id)
	if id:
		check(player.hud.gear_buttons[part].tooltip_text.contains(Items.label(id)), "Preview label "+id)


func run() -> void:
	# The original bank only had six extra item IDs.
	var legacy := ConfigFile.new()
	legacy.set_value("progress","logs",0)
	legacy.set_value("progress","bank_logs",3)
	legacy.set_value("progress","woodcutting_xp",0)
	legacy.set_value("progress","bank_extra",{"air_rune":7,"mind_rune":0,"fire_rune":0,"copper_ore":0,"tin_ore":0,"bronze_bar":0})
	legacy.save(path)
	await load_world()
	check(not player.saving_blocked and player.demo.bank_items.air_rune == 7, "Migrate original bank")
	await visit(Vector3(.9,.05,-.36))
	player._open_shop()
	for id in ["axe","pickaxe"]:
		player.hud.stock[id].pressed.emit()
		player.hud.stock[id].pressed.emit()
		check(player.inventory_slots.count(id) == 1, "One free "+id)
	player._add_coins(500)
	for tier in Items.TIERS:
		player.hud.show_stock(tier.capitalize())
		for part in Items.PARTS:
			var id: String = tier+"_"+part
			var button: Button = player.hud.stock[id]
			check(button.visible and button.icon != null,"Missing offer "+id)
			button.pressed.emit()
	player._close_shop()
	check(player.coins == 176, "Charge for all fifteen pieces")
	for tier in Items.TIERS:
		for part in Items.PARTS:
			var id: String = tier+"_"+part
			if not player.inventory_slots.has(id):
				check(false,"Purchase failed "+id)
				continue
			player._on_inventory_slot_pressed(player.inventory_slots.find(id))
			check_gear(part,id)
		check(player.melee_damage() == 3+3*Items.rank(tier+"_sword") and player.protection() == 8*Items.rank(tier+"_helmet"), "Increase bonuses with tier")
	player._add_items("oak_log",2)
	player._add_items("willow_log",1)
	player._add_items("bait",player._free_slots())
	player._unequip_weapon("helmet")
	check_gear("helmet","steel_helmet")
	player._on_inventory_slot_pressed(player.inventory_slots.find("iron_helmet"))
	check_gear("helmet","iron_helmet")
	check(player.inventory_slots.count("steel_helmet")==1,"Full bag should swap without loss")
	await visit(Vector3(-10.8,.05,-2))
	player._open_bank()
	player._deposit_logs()
	check(player.bank_logs == 3 and player.demo.bank_items.oak_log == 2 and player.demo.bank_items.willow_log == 1,"Keep three wood balances")
	player.demo._withdraw_extra("willow_log")
	player._close_bank()
	world.queue_free()
	await process_frame
	await load_world()
	check(not player.saving_blocked and player.logs == 1 and player.inventory_slots.has("willow_log") and player.demo.bank_items.steel_helmet == 1,"Restore bank and logs")
	for part in Items.PARTS:
		check_gear(part, "iron_helmet" if part == "helmet" else "steel_"+part)
		player.hud.gear_buttons[part].pressed.emit()
		check_gear(part,"")
	await visit(Vector3(-13,.05,11))
	player._light_fire()
	check(player.logs == 0,"Burn a willow log")
	for spot in get_nodes_in_group("fishing_spots"):
		var species: String = spot.get_meta("species")
		var recipe: Dictionary = Items.CATCH[species]
		await visit(spot.position+Vector3(0,-.2,-2.2))
		player._start_fishing(spot)
		check(not player.fishing, "Require supplies for "+species)
		if not player.inventory_slots.has(recipe.tool):
			player._add_items(recipe.tool,1)
		if recipe.supply:
			player._start_fishing(spot)
			check(not player.fishing,"Require "+recipe.supply)
			player._add_items(recipe.supply,1)
		player._start_fishing(spot)
		check(player.fishing,"Start "+species)
		player._catch_fish()
		check(player.inventory_slots.has(recipe.raw),"Catch "+species)
		if recipe.supply:
			check(not player.fishing and not player.inventory_slots.has(recipe.supply),"Use last "+recipe.supply)
		player._stop_action("")
	check(player.fishing_xp == 60,"Species XP")
	await visit(Vector3(-13,.05,11))
	for raw in Items.COOKED:
		var index: int = player.inventory_slots.find(raw)
		if index < 0:
			continue
		player._on_inventory_slot_pressed(index)
		player._cook_fish(get_first_node_in_group("fires"))
		check(player.inventory_slots[index]==Items.COOKED[raw],"Cook "+raw)
		player.health = 1
		player._on_inventory_slot_pressed(index)
		check(player.health == 1+Items.HEAL[Items.COOKED[raw]], "Eat "+raw)
	world.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not failed:
		print("Gear and gathering tests passed.")
	quit(int(failed))
