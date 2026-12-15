extends Node

const ROCK = preload("res://scripts/gameplay/ore_rock.gd")
const SpellSlot = preload("res://scripts/ui/spell_slot.gd")
const EMBER_ICON = preload("res://art/icons/ember_dart.svg")
const RUNES := ["air_rune", "mind_rune", "fire_rune"]
const MATERIALS := ["copper_ore", "tin_ore", "bronze_bar"]
const Items = preload("res://scripts/gameplay/items.gd")
var EXTRA_ITEMS := Items.extras()
const Icons = preload("res://scripts/ui/harbor_icons.gd")
var ward_time := 0.0
const SPELLS := {
	"ward": {"name":"Tide Ward", "school":"Body", "level":1, "air_rune":1, "mind_rune":1, "fire_rune":0, "info":"Block one blow within 8 seconds."},
	"frost": {"name":"Rime", "school":"Mind", "level":2, "damage":5, "air_rune":1, "mind_rune":2, "fire_rune":0, "info":"Deal 5 damage and root for 1.5 seconds."},
	"mend": {"name":"Bloom", "school":"Life", "level":1, "air_rune":0, "mind_rune":2, "fire_rune":1, "info":"Recover up to 4 health."},
	"home": {"name":"Homeward", "school":"Soul", "level":1, "air_rune":1, "mind_rune":0, "fire_rune":0, "info":"Return to the pier outside combat."},
	"ember": {"name": "Ember Dart", "school":"Power", "info":"Deal 8 damage within 8 metres.", "level": 1, "damage": 8, "air_rune": 2, "mind_rune": 1, "fire_rune": 1},
}
const SPELL_IDS := ["", "ember", "ward", "frost", "mend", "home"]
const TARGET_RANGE := 12.0
const SPELL_RANGE := 8.0
const MINE_INTERVAL := 2.0
const MAX_SKILL_XP := 200000000

var player: CharacterBody3D
var magic_xp := 0
var mining_xp := 0
var smithing_xp := 0
var runes := {"air_rune": 0, "mind_rune": 0, "fire_rune": 0}
var bank_items := {}
var hotbar := PackedStringArray(["ember", "", ""])
var removed_wind_from_hotbar := false
var target: CharacterBody3D
var mining: StaticBody3D
var mine_time := 0.0
var spell_cooldown := 0.0
var cast_animation_time := 0.0
var hotbar_buttons: Array[Button] = []
var target_label: Label
var service_label: Label
var target_ring: MeshInstance3D
var rune_pack: Button
var guides := {}


func _init() -> void:
	for item in EXTRA_ITEMS:
		bank_items[item] = 0


func spell_tip(id: String) -> String:
	var spell: Dictionary = SPELLS[id]
	return "%s   ·   Magic %d\n%s\nAir %d    Mind %d    Fire %d\nDrag to slots 1–3." % [spell.name, spell.level, spell.info, spell.air_rune, spell.mind_rune, spell.fire_rune]


func spell_icon(id: String) -> Texture2D:
	return EMBER_ICON if id == "ember" else Icons.get_icon(id)


func setup(owner_player: CharacterBody3D) -> void:
	player = owner_player
	var ring := TorusMesh.new()
	ring.inner_radius = 0.57
	ring.outer_radius = 0.65
	ring.ring_segments = 8
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color("ffbe47")
	ring.material = glow
	target_ring = MeshInstance3D.new()
	target_ring.mesh = ring
	target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target_ring.hide()
	add_child(target_ring)
	var schools: TabContainer = player.get_node("../HUD/InventoryPanel/Tabs/Spells/VBox/Schools")

	for school in schools.get_children():
		var id: String = SPELLS.keys().filter(func(key): return SPELLS[key].school == school.name)[0]
		var grid := GridContainer.new()
		grid.name = "Grid"
		grid.columns = 4
		grid.add_theme_constant_override("v_separation", 0)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		school.add_child(grid)
		for slot in range(16):
			var button := SpellSlot.new()
			button.demo = self
			button.custom_minimum_size = Vector2(57, 32)
			button.focus_mode = Control.FOCUS_NONE
			if slot == 0:
				button.spell_id = id
				button.icon = spell_icon(id)
				button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				button.tooltip_text = spell_tip(id)
			else:
				button.disabled = true
			grid.add_child(button)
		var guide := Label.new()
		guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		guide.text = spell_tip(id)
		guide.add_theme_font_size_override("font_size", 13)
		guide.add_theme_color_override("font_color", Color("fae2a9"))
		school.add_child(guide)
		guides[id] = guide
	if removed_wind_from_hotbar:
		player.message_label.text = "Wind Dart was removed. Assign Ember Dart in Spells > Power."
	var bar := HBoxContainer.new()
	bar.name = "SpellHotbar"
	bar.theme = player.inventory_panel.theme
	bar.add_theme_constant_override("separation", 6)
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
	target_label.text = "[Tab] Target"
	target_label.add_theme_stylebox_override("normal", player.inventory_panel.get_theme_stylebox("panel"))
	target_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.52))
	bar.add_child(target_label)
	service_label = target_label.duplicate() as Label
	service_label.name = "ServicePrompt"
	service_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	service_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	service_label.hide()
	player.get_node("../HUD").add_child(service_label)
	rune_pack = Button.new()
	rune_pack.text = "Rune pack (10 each) - 5 coins"
	rune_pack.pressed.connect(_buy_runes)
	var shop_box: VBoxContainer = player.get_node("../HUD/ShopPanel/Margin/VBox")
	shop_box.add_child(rune_pack)
	shop_box.move_child(rune_pack, shop_box.get_node("Close").get_index())
	update_ui()


func _process(_delta: float) -> void:
	if not is_instance_valid(player) or hotbar_buttons.is_empty():
		return
	var bar := hotbar_buttons[0].get_parent() as Control
	bar.position = Vector2(maxf(0.0, (player.side_backdrop.position.x - bar.size.x) * 0.5), get_viewport().get_visible_rect().size.y - bar.size.y - 12.0)
	bar.visible = not player.bank_panel.visible and not player.shop_panel.visible
	var worker = player.nearby_worker
	var at_crag := player.global_position.distance_squared_to($"../../Landmarks/WindwardCrag".global_position) < 35.
	service_label.visible = bar.visible and (is_instance_valid(worker) or is_instance_valid(player.nearby_door) or player.gliding or player.climbing or at_crag or player.global_position.y>7.95)
	if service_label.visible:
		if player.nearby_door:
			service_label.text = "[F]  Close door" if player.nearby_door.opened else "[F]  Open door"
		elif player.gliding:
			service_label.text = "[Space]  Fold wing"
		elif player.climbing:
			service_label.text = "Hold Space to climb   ·   Release to drop"
		elif not worker:
			service_label.text = "Jump, then press Space near the apex to glide" if player.global_position.y>7.95 else "Windward Crag   ·   Move into rock and hold Space"
		else:
			service_label.text = "[F]  %s    ·    %s, %s" % [worker.ACTIONS[worker.trade], worker.name, worker.TITLES[worker.trade]]
		if not player.nearby_door and worker == player.town.innkeeper:
			service_label.text = "[F] Rest    ·    Maris    ·    [G] Sell cooked fish  +%d coins" % worker.FISH_PRICE
		service_label.reset_size()
		service_label.position = Vector2((player.side_backdrop.position.x - service_label.size.x) / 2, bar.position.y - service_label.size.y - 9)
	target_ring.visible = is_instance_valid(target) and target.health > 0
	if target_ring.visible:
		target_ring.global_position = target.global_position + Vector3.UP * 0.065
		target_label.text = "Goblin  %d/%d   [R] Melee" % [target.health, target.MAX_HEALTH]
	else:
		target_label.text = "[Tab] Target"


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	ward_time = maxf(ward_time - delta, 0.0)
	spell_cooldown = maxf(spell_cooldown - delta, 0.0)
	cast_animation_time = maxf(cast_animation_time - delta, 0.0)
	if is_instance_valid(target) and (target.health <= 0 or player.global_position.distance_to(target.global_position) > TARGET_RANGE):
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


func clear_target() -> void:
	target = null
	if player.combat_target:
		player._stop_action("You stop attacking.")
	target_ring.hide()


func cycle_target(reverse: bool) -> void:
	var candidates: Array[CharacterBody3D] = []
	var origin: Vector3 = player.global_position
	for enemy in get_tree().get_nodes_in_group("goblins"):
		if enemy.health > 0 and origin.distance_to(enemy.global_position) <= TARGET_RANGE and _has_line_of_sight(enemy):
			candidates.append(enemy)
	if candidates.is_empty():
		clear_target()
		player.message_label.text = "No goblins in sight. Follow the west road to the northwest cave."
		return
	candidates.sort_custom(func(a, b): return origin.distance_squared_to(a.global_position) < origin.distance_squared_to(b.global_position))
	var index := candidates.find(target)
	var next := 0 if index < 0 else posmod(index + (-1 if reverse else 1), candidates.size())
	if player.combat_target and player.combat_target != candidates[next]:
		player._stop_action("You stop attacking.")
	target = candidates[next]
	player.message_label.text = "Goblin targeted. Press R for melee or 1–3 to cast."


func handle_key(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		if player.bank_panel.visible or player.shop_panel.visible:
			return false
		if not is_instance_valid(target) or target.health <= 0:
			player.message_label.text = "Press Tab to select a goblin."
		elif not _has_line_of_sight(target):
			player.message_label.text = "Your target is blocked."
		else:
			player._start_combat(target)
		return true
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
	elif id == "home" and (player._being_chased() or player.combat_target):
		player.message_label.text = "Leave combat before returning."
	elif id == "mend" and player.health >= player._max_health():
		player.message_label.text = "Health is already full."
	elif id == "ward" and ward_time > 0:
		player.message_label.text = "Tide Ward is already active."
	elif spell.has("damage") and (not is_instance_valid(target) or target.health <= 0):
		player.message_label.text = "Press Tab or click a goblin to target it first."
	elif spell.has("damage") and player.global_position.distance_to(target.global_position) > SPELL_RANGE:
		player.message_label.text = "Move closer to cast at your target."
	elif player.swimming or not player.is_on_floor():
		player.message_label.text = "Stand on dry ground to cast."
	elif spell_cooldown > 0.0:
		player.message_label.text = "Your spell is still recharging."
	elif not _has_runes(spell):
		player.message_label.text = "Not enough runes. Buy a rune pack at the shop."
	elif spell.has("damage") and not _has_line_of_sight(target):
		player.message_label.text = "Your target is blocked."
	else:
		for rune in RUNES:
			runes[rune] -= spell[rune]
			if runes[rune] == 0 and player.inventory_slots.has(rune):
				player.inventory_slots[player.inventory_slots.find(rune)] = ""
		spell_cooldown = 2.0
		cast_animation_time = 0.45
		if not spell.has("damage"):
			match id:
				"ward":
					ward_time = 8.0
					player.message_label.text = "Tide Ward protects you for 8 seconds."
				"mend":
					var amount := mini(4, player._max_health() - player.health)
					player.health += amount
					player.message_label.text = "Bloom restores %d health." % amount
				"home":
					clear_target()
					player._stop_action("Welcome back to Sunwake Harbor.")
					player.global_position = player.spawn_position
					player.velocity = Vector3.ZERO
			_spell_effect(player.global_position + Vector3.UP * 2, Color("53ffd4"))
			magic_xp = mini(magic_xp + 10, MAX_SKILL_XP)
			player._update_skills_ui()
			player._save_progress()
			return
		target.engage(player)
		if id == "frost":
			target.root_time = 1.5
		var toward: Vector3 = target.global_position - player.global_position
		player.model.rotation.y = atan2(toward.x, toward.z)
		var victim := target
		var damage: int = victim.take_damage(spell.damage)
		magic_xp = mini(magic_xp + 6 + damage * 2, MAX_SKILL_XP)
		player._award_hitpoints_xp(damage)
		_spell_effect(victim.global_position + Vector3(0, 0.9, 0), Color("87dbff") if id == "frost" else Color("ff7521"))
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


func _spell_effect(destination: Vector3, tint: Color) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = material.albedo_color
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	sphere.material = material
	var effect := MeshInstance3D.new()
	effect.mesh = sphere
	player.get_parent().add_child(effect)
	effect.global_position = player.global_position + Vector3.UP*1.32 + player.model.basis.z*0.51
	var halo := OmniLight3D.new()
	halo.light_color = tint
	halo.light_energy = 3.0
	halo.omni_range = 3.3
	effect.add_child(halo)
	var sparks := CPUParticles3D.new()
	sparks.amount = 54
	sparks.lifetime = 0.24
	sparks.spread = 180
	sparks.gravity = Vector3.UP*1.6
	sparks.initial_velocity_min = 0.35
	sparks.initial_velocity_max = 2
	sparks.scale_amount_min = 0.055
	sparks.scale_amount_max = 0.27
	sparks.local_coords = false
	sparks.mesh = sphere
	effect.add_child(sparks)
	var tween := effect.create_tween()
	tween.tween_property(effect, "global_position", destination, 0.31)
	tween.tween_property(effect, "scale", Vector3.ONE * 2.1, 0.065)
	tween.tween_property(effect, "scale", Vector3.ONE * 0.015, 0.14)
	tween.tween_callback(effect.queue_free)


func start_mining(rock: StaticBody3D) -> void:
	if player.global_position.distance_to(rock.global_position) > 3.5:
		player._stop_action("Move closer to the ore.")
	elif not player.inventory_slots.has("pickaxe"):
		player._stop_action("Pickaxe required. Get one free at the general store.")
	elif not rock.available:
		player._stop_action("This ore is depleted.")
	elif player._free_slots() == 0:
		player._stop_action("Inventory full. Bank your items.")
	elif player.swimming or not player.is_on_floor():
		player._stop_action("Stand on the ground to mine.")
	else:
		player._stop_action("Mining ore...")
		mining = rock
		var toward: Vector3 = rock.global_position - player.global_position
		player.model.rotation.y = atan2(toward.x,toward.z)
		mine_time = mining_interval()


func mining_interval() -> float:
	return MINE_INTERVAL * maxf(0.6, 1.0 - 0.025 * (player._level_for_xp(mining_xp) - 1))


func _mine_ore() -> void:
	if not player.inventory_slots.has("pickaxe"):
		player._stop_action("You need a pickaxe.")
	elif player._free_slots() == 0:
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


func _withdraw_extra(item: String) -> void:
	if not player.bank_panel.visible or not player._bank_in_range():
		return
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
	if hotbar_buttons.is_empty():
		return
	for id in guides:
		var state := "Ready"
		if player._level_for_xp(magic_xp) < SPELLS[id].level:
			state = "Locked  ·  Magic %d required" % SPELLS[id].level
		elif not _has_runes(SPELLS[id]):
			state = "Need runes  ·  Shop price 5 coins"
		guides[id].text = spell_tip(id) + "\n\n" + state
	for slot in range(hotbar_buttons.size()):
		var id := hotbar[slot]
		hotbar_buttons[slot].text = "%d: %s" % [slot + 1, SPELLS[id].name if id != "" else "Empty"]
		hotbar_buttons[slot].icon = spell_icon(id)
		hotbar_buttons[slot].tooltip_text = "Drag a spell here. Right-click to clear." if id == "" else spell_tip(id) + "\nRight-click to clear."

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
	if not config.has_section_key("progress", "armor") and saved_bank.size() == RUNES.size() + MATERIALS.size():
		saved_bank = saved_bank.duplicate()
		for item in EXTRA_ITEMS:
			if item not in RUNES and item not in MATERIALS:
				saved_bank[item] = 0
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
