extends Node

const ROCK = preload("res://ore_rock.gd")
const SpellSlot = preload("res://spell_slot.gd")
const EMBER_ICON = preload("res://ember_dart.svg")
const RUNES := ["air_rune", "mind_rune", "fire_rune"]
const MATERIALS := ["copper_ore", "tin_ore", "bronze_bar"]
const EXTRA_ITEMS := ["air_rune", "mind_rune", "fire_rune", "copper_ore", "tin_ore", "bronze_bar"]
const SPELLS := {
	"ember": {"name": "Ember Dart", "level": 1, "damage": 8, "air_rune": 2, "mind_rune": 1, "fire_rune": 1},
}
const SPELL_IDS := ["", "ember"]
const SPELL_ICONS := {"ember": EMBER_ICON}
const SPELL_RANGE := 8.0
const MINE_INTERVAL := 2.0
const MAX_SKILL_XP := 200000000

var player: CharacterBody3D
var magic_xp := 0
var mining_xp := 0
var smithing_xp := 0
var runes := {"air_rune": 0, "mind_rune": 0, "fire_rune": 0}
var bank_items := {"air_rune": 0, "mind_rune": 0, "fire_rune": 0, "copper_ore": 0, "tin_ore": 0, "bronze_bar": 0}
var hotbar := PackedStringArray(["ember", "", ""])
var removed_wind_from_hotbar := false
var target: CharacterBody3D
var mining: StaticBody3D
var mine_time := 0.0
var spell_cooldown := 0.0
var cast_animation_time := 0.0
var hotbar_buttons: Array[Button] = []
var target_label: Label
var bank_select: OptionButton
var magic_label: Label
var mining_label: Label
var smithing_label: Label


func setup(owner_player: CharacterBody3D) -> void:
	player = owner_player
	var skills: VBoxContainer = player.get_node("../HUD/InventoryPanel/Tabs/Skills/VBox")
	magic_label = _add_skill_label(skills)
	mining_label = _add_skill_label(skills)
	smithing_label = _add_skill_label(skills)
	var schools: TabContainer = player.get_node("../HUD/InventoryPanel/Tabs/Spells/VBox/Schools")
	var spells: VBoxContainer = schools.get_node("Power")
	for school in schools.get_children():
		var grid := GridContainer.new()
		grid.name = "Grid"
		grid.columns = 4
		grid.add_theme_constant_override("v_separation", 0)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		school.add_child(grid)
		for slot in range(player.INVENTORY_CAPACITY):
			var button := SpellSlot.new()
			button.demo = self
			button.custom_minimum_size = Vector2(57, 32)
			button.focus_mode = Control.FOCUS_NONE
			if school == spells and slot == 0:
				button.spell_id = "ember"
				button.icon = EMBER_ICON
				button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				button.tooltip_text = "Ember Dart | Magic 1\n2 air, 1 mind, 1 fire rune\nDrag to a hotbar slot."
			else:
				button.disabled = true
			grid.add_child(button)
	if removed_wind_from_hotbar:
		player.message_label.text = "Wind Dart was removed. Assign Ember Dart in Spells > Power."
	var bar := HBoxContainer.new()
	bar.name = "SpellHotbar"
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	player.get_node("../HUD").add_child(bar)
	for slot in range(3):
		var button := SpellSlot.new()
		button.demo = self
		button.hotbar_index = slot
		button.custom_minimum_size = Vector2(102, 38)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(cast_slot.bind(slot))
		bar.add_child(button)
		hotbar_buttons.append(button)
	target_label = Label.new()
	target_label.text = "No target"
	target_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.52))
	bar.add_child(target_label)
	var bank_row := HBoxContainer.new()
	bank_select = OptionButton.new()
	bank_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for item in EXTRA_ITEMS:
		bank_select.add_item(item.replace("_", " ").capitalize())
	var withdraw := Button.new()
	withdraw.text = "Withdraw"
	withdraw.pressed.connect(_withdraw_extra)
	bank_row.add_child(bank_select)
	bank_row.add_child(withdraw)
	var bank_box: VBoxContainer = player.get_node("../HUD/BankPanel/Margin/VBox")
	bank_box.add_child(bank_row)
	bank_box.move_child(bank_row, bank_box.get_node("Close").get_index())
	var rune_pack := Button.new()
	rune_pack.text = "Rune pack (10 each) - 5 coins"
	rune_pack.pressed.connect(_buy_runes)
	var shop_box: VBoxContainer = player.get_node("../HUD/ShopPanel/Margin/VBox")
	shop_box.add_child(rune_pack)
	shop_box.move_child(rune_pack, shop_box.get_node("Close").get_index())
	update_ui()


func _add_skill_label(parent: VBoxContainer) -> Label:
	var label := Label.new()
	parent.add_child(label)
	return label


func _process(_delta: float) -> void:
	if not is_instance_valid(player) or hotbar_buttons.is_empty():
		return
	var bar := hotbar_buttons[0].get_parent() as Control
	bar.position = Vector2(maxf(0.0, (player.side_backdrop.position.x - bar.size.x) * 0.5), get_viewport().get_visible_rect().size.y - bar.size.y - 12.0)
	bar.visible = not player.bank_panel.visible and not player.shop_panel.visible
	target_label.text = "Target: Goblin" if is_instance_valid(target) and target.health > 0 else "No target"


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	spell_cooldown = maxf(spell_cooldown - delta, 0.0)
	cast_animation_time = maxf(cast_animation_time - delta, 0.0)
	if is_instance_valid(target) and target.health <= 0:
		target = null
	if not is_instance_valid(mining):
		mining = null
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if input.length_squared() > 0.0 or Input.is_action_just_pressed("jump") or player.swimming or not player.is_on_floor():
		player._stop_action("You stop mining.")
	elif player.global_position.distance_to(mining.global_position) > 3.5:
		player._stop_action("The ore is out of reach.")
	else:
		mine_time -= delta
		if mine_time <= 0.0:
			_mine_ore()


func handle_key(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode >= KEY_1 and event.keycode <= KEY_3:
		cast_slot(event.keycode - KEY_1)
		return true
	return false


func select_goblin(goblin: CharacterBody3D) -> void:
	if goblin.health <= 0:
		target = null
		player.message_label.text = "That goblin is defeated."
		return
	target = goblin
	if player.global_position.distance_to(goblin.global_position) <= player.COMBAT_RANGE:
		player._start_combat(goblin)
	else:
		player._stop_action("Goblin targeted. Use a hotbar spell or move closer for melee.")
	update_ui()


func _assign_spell(id: String, slot: int) -> void:
	hotbar[slot] = id
	update_ui()
	player._save_progress()


func cast_slot(slot: int) -> void:
	if player.bank_panel.visible or player.shop_panel.visible:
		player.message_label.text = "Close the bank or shop before casting."
		return
	var id := hotbar[slot]
	if id == "":
		player.message_label.text = "Assign a spell in the Spells tab first."
		return
	var spell: Dictionary = SPELLS[id]
	if player._level_for_xp(magic_xp) < spell.level:
		player.message_label.text = "%s requires Magic level %d." % [spell.name, spell.level]
	elif not is_instance_valid(target) or target.health <= 0:
		player.message_label.text = "Click a goblin to target it first."
	elif player.global_position.distance_to(target.global_position) > SPELL_RANGE:
		player.message_label.text = "Move closer to cast at your target."
	elif player.swimming or not player.is_on_floor():
		player.message_label.text = "Stand on dry ground to cast."
	elif spell_cooldown > 0.0:
		player.message_label.text = "Your spell is still recharging."
	elif not _has_runes(spell):
		player.message_label.text = "Not enough runes. Buy a rune pack at the shop."
	elif not _has_line_of_sight(target):
		player.message_label.text = "Your target is blocked."
	else:
		for rune in RUNES:
			runes[rune] -= spell[rune]
			if runes[rune] == 0 and player.inventory_slots.has(rune):
				player.inventory_slots[player.inventory_slots.find(rune)] = ""
		spell_cooldown = 2.0
		cast_animation_time = 0.45
		target.engage(player)
		var victim := target
		var damage: int = victim.take_damage(spell.damage)
		magic_xp = mini(magic_xp + 6 + damage * 2, MAX_SKILL_XP)
		player._award_hitpoints_xp(damage)
		_spell_effect(victim.global_position + Vector3(0, 0.9, 0))
		if victim.health <= 0:
			player._spawn_loot(victim)
			if player.combat_target == victim:
				player._stop_action("You defeated the goblin with magic.")
			else:
				player.message_label.text = "You defeated the goblin with magic."
			target = null
		else:
			player.message_label.text = "%s hits for %d." % [spell.name, damage]
		player._update_skills_ui()
		player._save_progress()


func _has_runes(spell: Dictionary) -> bool:
	for rune in RUNES:
		if runes[rune] < spell[rune]:
			return false
	return true


func _has_line_of_sight(victim: CharacterBody3D) -> bool:
	var query := PhysicsRayQueryParameters3D.create(player.global_position + Vector3(0, 1, 0), victim.global_position + Vector3(0, 0.8, 0))
	query.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == victim


func _spell_effect(destination: Vector3) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.42, 0.12)
	material.emission_enabled = true
	material.emission = material.albedo_color
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	sphere.material = material
	var effect := MeshInstance3D.new()
	effect.mesh = sphere
	player.get_parent().add_child(effect)
	effect.global_position = player.global_position + Vector3(0, 1.2, 0)
	var tween := effect.create_tween()
	tween.tween_property(effect, "global_position", destination, 0.2)
	tween.tween_callback(effect.queue_free)


func start_mining(rock: StaticBody3D) -> void:
	if player.global_position.distance_to(rock.global_position) > 3.5:
		player._stop_action("Move closer to the ore.")
	elif not rock.available:
		player._stop_action("This ore is depleted.")
	elif player._free_slots() == 0:
		player._stop_action("Inventory full. Bank your items.")
	elif player.swimming or not player.is_on_floor():
		player._stop_action("Stand on the ground to mine.")
	else:
		player._stop_action("Mining ore...")
		mining = rock
		mine_time = MINE_INTERVAL


func _mine_ore() -> void:
	if player._free_slots() == 0:
		player._stop_action("Inventory full. Bank your items.")
	elif mining.harvest():
		var ore: String = mining.ore
		player._add_items(ore, 1)
		mining_xp = mini(mining_xp + 17, MAX_SKILL_XP)
		player._stop_action("You mine %s and gain 17 Mining XP." % ore.replace("_", " "))
		player._update_skills_ui()
		player._save_progress()
	else:
		player._stop_action("This ore is depleted.")


func use_station(station: StaticBody3D) -> void:
	if player.global_position.distance_to(station.global_position) > 3.5:
		player.message_label.text = "Move closer to the forge."
	elif player.swimming or not player.is_on_floor():
		player.message_label.text = "Stand on the ground to use the forge."
	elif station.is_in_group("furnaces"):
		if not player.inventory_slots.has("copper_ore") or not player.inventory_slots.has("tin_ore"):
			player.message_label.text = "Smelting needs one copper ore and one tin ore."
			return
		player.inventory_slots[player.inventory_slots.find("copper_ore")] = "bronze_bar"
		player.inventory_slots[player.inventory_slots.find("tin_ore")] = ""
		smithing_xp = mini(smithing_xp + 6, MAX_SKILL_XP)
		player._stop_action("You smelt a bronze bar and gain 6 Smithing XP.")
		player._update_skills_ui()
		player._save_progress()
	elif station.is_in_group("anvils"):
		if not player.inventory_slots.has("bronze_bar"):
			player.message_label.text = "Smithing a sword needs a bronze bar."
			return
		player.inventory_slots[player.inventory_slots.find("bronze_bar")] = "bronze_sword"
		smithing_xp = mini(smithing_xp + 12, MAX_SKILL_XP)
		player._stop_action("You smith a bronze sword and gain 12 Smithing XP.")
		player._update_skills_ui()
		player._save_progress()


func _buy_runes() -> void:
	if not player.shop_panel.visible or not player._shop_in_range():
		return
	if player.coins < 5:
		player.message_label.text = "A rune pack costs 5 coins."
		return
	var needed := 0
	for rune in RUNES:
		if runes[rune] == 0:
			needed += 1
		if runes[rune] > 9223372036854775807 - 10:
			player.message_label.text = "Your rune stack is full."
			return
	if player._free_slots() + int(player.coins == 5) < needed:
		player.message_label.text = "Free enough inventory slots for the rune stacks."
		return
	player.coins -= 5
	if player.coins == 0:
		player.inventory_slots[player.inventory_slots.find("coins")] = ""
	for rune in RUNES:
		if runes[rune] == 0:
			player.inventory_slots[player.inventory_slots.find("")] = rune
		runes[rune] += 10
	player.message_label.text = "You buy 10 air, mind and fire runes."
	player._update_skills_ui()
	player._save_progress()


func can_deposit() -> bool:
	for item in EXTRA_ITEMS:
		var amount: int = runes[item] if item in RUNES else player.inventory_slots.count(item)
		if bank_items[item] > 9223372036854775807 - amount:
			return false
	return true


func deposit_extra() -> void:
	for item in EXTRA_ITEMS:
		var amount: int = runes[item] if item in RUNES else player.inventory_slots.count(item)
		bank_items[item] += amount
		if item in RUNES:
			runes[item] = 0
	for index in player.inventory_slots.size():
		if player.inventory_slots[index] in EXTRA_ITEMS:
			player.inventory_slots[index] = ""


func _withdraw_extra() -> void:
	if not player.bank_panel.visible or not player._bank_in_range():
		return
	var item: String = EXTRA_ITEMS[bank_select.selected]
	var amount: int = bank_items[item]
	if item in RUNES:
		amount = mini(amount, 9223372036854775807 - runes[item])
		if amount > 0 and (runes[item] > 0 or player._free_slots() > 0):
			if runes[item] == 0:
				player.inventory_slots[player.inventory_slots.find("")] = item
			runes[item] += amount
			bank_items[item] -= amount
		else:
			player.message_label.text = "No runes available or no room for their stack."
	else:
		amount = mini(amount, player._free_slots())
		if amount > 0:
			player._add_items(item, amount)
			bank_items[item] -= amount
		else:
			player.message_label.text = "No items available or inventory full."
	player._update_skills_ui()
	player._save_progress()


func update_ui() -> void:
	if magic_label == null:
		return
	magic_label.text = "Magic: level %d  |  %d XP" % [player._level_for_xp(magic_xp), magic_xp]
	mining_label.text = "Mining: level %d  |  %d XP" % [player._level_for_xp(mining_xp), mining_xp]
	smithing_label.text = "Smithing: level %d  |  %d XP" % [player._level_for_xp(smithing_xp), smithing_xp]
	for slot in range(hotbar_buttons.size()):
		var id := hotbar[slot]
		hotbar_buttons[slot].text = "%d: %s" % [slot + 1, SPELLS[id].name if id != "" else "Empty"]
		hotbar_buttons[slot].icon = SPELL_ICONS.get(id)
		hotbar_buttons[slot].tooltip_text = "Drag a spell here. Right-click to clear." if id == "" else "Ember Dart: 2 air + 1 mind + 1 fire; Magic 1.\nRight-click to clear."
	if bank_select != null:
		for index in EXTRA_ITEMS.size():
			var item: String = EXTRA_ITEMS[index]
			bank_select.set_item_text(index, "%s: %d" % [item.replace("_", " ").capitalize(), bank_items[item]])


func load_progress(config: ConfigFile, slots: PackedStringArray) -> bool:
	var saved_magic = config.get_value("progress", "magic_xp", 0)
	var saved_mining = config.get_value("progress", "mining_xp", 0)
	var saved_smithing = config.get_value("progress", "smithing_xp", 0)
	var saved_runes = config.get_value("progress", "runes", runes)
	var saved_bank = config.get_value("progress", "bank_extra", bank_items)
	var saved_hotbar = config.get_value("progress", "spell_hotbar", hotbar)
	for xp in [saved_magic, saved_mining, saved_smithing]:
		if typeof(xp) != TYPE_INT or xp < 0 or xp > MAX_SKILL_XP:
			return false
	if typeof(saved_runes) != TYPE_DICTIONARY or typeof(saved_bank) != TYPE_DICTIONARY or typeof(saved_hotbar) != TYPE_PACKED_STRING_ARRAY or saved_hotbar.size() != 3:
		return false
	if saved_runes.size() != RUNES.size() or saved_bank.size() != EXTRA_ITEMS.size():
		return false
	for rune in RUNES:
		if not saved_runes.has(rune) or typeof(saved_runes[rune]) != TYPE_INT or saved_runes[rune] < 0 or slots.count(rune) != int(saved_runes[rune] > 0):
			return false
	for item in EXTRA_ITEMS:
		if not saved_bank.has(item) or typeof(saved_bank[item]) != TYPE_INT or saved_bank[item] < 0:
			return false
	for id in saved_hotbar:
		if id not in SPELL_IDS and id != "wind":
			return false
	magic_xp = saved_magic
	mining_xp = saved_mining
	smithing_xp = saved_smithing
	runes = saved_runes.duplicate()
	bank_items = saved_bank.duplicate()
	hotbar = saved_hotbar.duplicate()
	for slot in hotbar.size():
		if hotbar[slot] == "wind":
			hotbar[slot] = ""
			removed_wind_from_hotbar = true
	return true


func save_progress(config: ConfigFile) -> void:
	config.set_value("progress", "magic_xp", magic_xp)
	config.set_value("progress", "mining_xp", mining_xp)
	config.set_value("progress", "smithing_xp", smithing_xp)
	config.set_value("progress", "runes", runes)
	config.set_value("progress", "bank_extra", bank_items)
	config.set_value("progress", "spell_hotbar", hotbar)
