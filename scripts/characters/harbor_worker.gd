extends StaticBody3D

enum Trade { BANK, SUPPLIES, RUNES, FORGE, INN }
const FISH_PRICE := 2
const TITLES := ["Banker", "Merchant", "Mage", "Smith", "Innkeeper"]
const ACTIONS := ["Bank", "Trade", "Buy runes", "Craft", "Rest"]
var trade: Trade
var counter: StaticBody3D
var body_model: Node3D
var tag: Label3D


func prepare(character: Node3D, role: Trade, desk: StaticBody3D) -> void:
	trade = role
	counter = desk
	name = character.name
	body_model = character
	add_child(character)
	var body := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height = 2.0
	shape.radius = 0.37
	body.shape = shape
	body.position.y = 1.0
	add_child(body)
	tag = Label3D.new()
	tag.position.y = 2.64 if trade == Trade.RUNES else 2.29
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font_size = 25
	tag.outline_size = 6
	add_child(tag)


func can_serve(player: CharacterBody3D) -> bool:
	if player.global_position.distance_to(counter.global_position) > 3.5:
		return false
	var query := PhysicsRayQueryParameters3D.create(
		player.global_position + Vector3.UP * 1.62, global_position + Vector3.UP * 1.64)
	query.exclude = [player.get_rid(), get_rid(), counter.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func serve(player: CharacterBody3D) -> void:
	if not can_serve(player):
		player.message_label.text = "Step up to %s’s counter." % name
		return
	if player.swimming or not player.is_on_floor() or player._being_chased():
		player.message_label.text = "Come back when you're safe on dry ground."
		return
	match trade:
		Trade.BANK:
			player._open_bank()
		Trade.SUPPLIES, Trade.RUNES:
			player._open_shop(counter)
		Trade.FORGE:
			if player.inventory_slots.has("bronze_bar"):
				player.demo.use_station(counter)
			elif player.inventory_slots.has("copper_ore") and player.inventory_slots.has("tin_ore"):
				player.demo.use_station(player.get_node("../Landmarks/Furnace"))
			else:
				player._stop_action("Bram needs copper and tin from the northwest cave. Bring both to smelt a bar, then talk again to forge a sword.")
		Trade.INN:
			if player.health == player._max_health():
				player._stop_action("Maris welcomes you to the Sailor’s Rest. You’re already at full health.")
			else:
				player.health = player._max_health()
				player._stop_action("Maris brings hot stew. You rest by the hearth and recover all your health.")
				player._update_skills_ui()
				player._save_progress()


func buy_fish(player: CharacterBody3D) -> void:
	if trade != Trade.INN or player.nearby_worker != self or not can_serve(player):
		return
	if player.swimming or not player.is_on_floor() or player._being_chased() or player.shop_panel.visible or player.bank_panel.visible:
		return
	var index := -1
	for fish in player.Items.HEAL:
		index = player.inventory_slots.find(fish)
		if index >= 0:
			break
	if index < 0:
		player.message_label.text = "Maris needs cooked fish. Select a raw fish and click a campfire."
		return
	var sold: String = player.inventory_slots[index]
	player.inventory_slots[index] = ""
	if not player._add_coins(FISH_PRICE):
		player.inventory_slots[index] = sold
		player.message_label.text = "Your coin stack is full."
		return
	player.selected_fish_slot = -1
	player._stop_action("Maris pays %d coins for supper. A rune pack costs 5 at the mage shop." % FISH_PRICE)
	player._update_skills_ui()
	player._save_progress()
