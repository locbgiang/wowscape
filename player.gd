extends CharacterBody3D

const WALK_SPEED := 6.0
const SWIM_SPEED := 3.5
const JUMP_SPEED := 6.5
const ACCELERATION := 18.0
const MOUSE_SENSITIVITY := 0.003
const CAMERA_ROTATION_SPEED := 1.8
const CHOP_RANGE := 3.5
const CHOP_INTERVAL := 1.2
const INVENTORY_CAPACITY := 28
const MAX_LOGS := INVENTORY_CAPACITY - 1
const LOG_XP := 25
const FIREMAKING_XP := 40
const FIRE_SPACING := 1.0
const FISHING_RANGE := 3.5
const FISHING_INTERVAL := 2.0
const FISHING_XP := 10
const COOKING_XP := 30
const BANK_RANGE := 3.5
const STARTING_HITPOINTS_XP := 1154
const MAX_HITPOINTS_XP := 200000000
const HITPOINTS_REGEN_INTERVAL := 60.0
const LEVEL_UP_NOTICE_SECONDS := 5.0
const FOOD_HEAL := 3
const COMBAT_RANGE := 2.5
const PLAYER_DAMAGE := 3
const SWORD_DAMAGE := 6
const PLAYER_ATTACK_INTERVAL := 1.8
const GOBLIN_DAMAGE := 2
const SWORD_PRICE := 10
const NET_PRICE := 5
const NET_FISHING_INTERVAL := 1.2
const TreeScript = preload("res://tree.gd")
const GoblinScript = preload("res://goblin.gd")
const LootScript = preload("res://loot.gd")
const LootScene = preload("res://loot.tscn")
const FireScene = preload("res://fire.tscn")
const InventorySlot = preload("res://inventory_slot.gd")
const OreRock = preload("res://ore_rock.gd")

@export var save_path := "user://progress.cfg"
@export var persistence_enabled := true

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var model: Node3D = $Model
@onready var model_animation: AnimationPlayer = $Model/Character/AnimationPlayer
@onready var water: Area3D = $"../Water"
@onready var water_shape: BoxShape3D = water.get_node("Collision").shape
@onready var status: Label = $"../HUD/Panel/Margin/VBox/Status"
@onready var health_label: Label = $"../HUD/Panel/Margin/VBox/Health"
@onready var level_up_label: Label = $"../HUD/Panel/Margin/VBox/LevelUp"
@onready var combat_health_bar: ProgressBar = $"../HUD/CombatHealthBar"
@onready var attack_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Attack"
@onready var defence_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Defence"
@onready var hitpoints_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Hitpoints"
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var side_backdrop: ColorRect = $"../HUD/SideBackdrop"
@onready var minimap_viewport: SubViewport = $"../HUD/MinimapPanel/VBox/Center/Map/View/Viewport"
@onready var minimap_camera: Camera3D = $"../HUD/MinimapPanel/VBox/Center/Map/View/Viewport/Camera3D"
@onready var skills_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Woodcutting"
@onready var firemaking_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Firemaking"
@onready var fishing_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Fishing"
@onready var cooking_label: Label = $"../HUD/InventoryPanel/Tabs/Skills/VBox/Cooking"
@onready var inventory_label: Label = $"../HUD/InventoryPanel/Tabs/Bag/VBox/Inventory"
@onready var message_label: Label = $"../HUD/Panel/Margin/VBox/Message"
@onready var drop_button: Button = $"../HUD/InventoryPanel/Tabs/Bag/VBox/DropLogs"
@onready var save_label: Label = $"../HUD/Panel/Margin/VBox/SaveStatus"
@onready var bank: StaticBody3D = $"../BankChest"
@onready var shop: StaticBody3D = $"../Shop"
@onready var magic_shop: StaticBody3D = $"../MagicShop"
@onready var fishing_spot: Area3D = $"../FishingSpot"
@onready var bank_panel: PanelContainer = $"../HUD/BankPanel"
@onready var bank_label: Label = $"../HUD/BankPanel/Margin/VBox/BankBalance"
@onready var deposit_button: Button = $"../HUD/BankPanel/Margin/VBox/Deposit"
@onready var withdraw_button: Button = $"../HUD/BankPanel/Margin/VBox/Withdraw"
@onready var withdraw_raw_button: Button = $"../HUD/BankPanel/Margin/VBox/WithdrawRaw"
@onready var withdraw_cooked_button: Button = $"../HUD/BankPanel/Margin/VBox/WithdrawCooked"
@onready var withdraw_coins_button: Button = $"../HUD/BankPanel/Margin/VBox/WithdrawCoins"
@onready var withdraw_sword_button: Button = $"../HUD/BankPanel/Margin/VBox/WithdrawSword"
@onready var withdraw_net_button: Button = $"../HUD/BankPanel/Margin/VBox/WithdrawNet"
@onready var close_bank_button: Button = $"../HUD/BankPanel/Margin/VBox/Close"
@onready var inventory_grid: GridContainer = $"../HUD/InventoryPanel/Tabs/Bag/VBox/Grid"
@onready var inventory_panel: PanelContainer = $"../HUD/InventoryPanel"
@onready var interface_tabs: TabContainer = $"../HUD/InventoryPanel/Tabs"
@onready var combat_weapon_label: Label = $"../HUD/InventoryPanel/Tabs/Combat Options/VBox/Weapon"
@onready var weapon_button: Button = $"../HUD/InventoryPanel/Tabs/Equipment/VBox/Weapon"
@onready var shop_panel: PanelContainer = $"../HUD/ShopPanel"
@onready var shop_balance: Label = $"../HUD/ShopPanel/Margin/VBox/Balance"
@onready var shop_title: Label = $"../HUD/ShopPanel/Margin/VBox/Title"
@onready var buy_sword_button: Button = $"../HUD/ShopPanel/Margin/VBox/Sword"
@onready var buy_net_button: Button = $"../HUD/ShopPanel/Margin/VBox/Net"
@onready var close_shop_button: Button = $"../HUD/ShopPanel/Margin/VBox/Close"
@onready var spawn_position: Vector3 = global_position
@onready var demo = $DemoSystems

var swimming := false
var water_jump_time := 0.0
var logs := 0
var bank_logs := 0
var bank_raw_fish := 0
var bank_cooked_fish := 0
var coins := 0
var bank_coins := 0
var bank_swords := 0
var bank_nets := 0
var equipped_weapon := ""
var woodcutting_xp := 0
var firemaking_xp := 0
var fishing_xp := 0
var cooking_xp := 0
var attack_xp := 0
var defence_xp := 0
var hitpoints_xp := STARTING_HITPOINTS_XP
var hitpoints_xp_remainder := 0
var health := 10
var hitpoints_regen_elapsed := 0.0
var level_up_notice_time := 0.0
var saving_blocked := false
var chopping_tree: TreeScript
var chop_time := 0.0
var fishing := false
var fish_time := 0.0
var active_fishing_spot: Area3D
var active_shop: StaticBody3D
var combat_target: GoblinScript
var player_attack_time := 0.0
var combat_rng := RandomNumberGenerator.new()
var tinderbox_selected := false
var selected_fish_slot := -1
var inventory_buttons: Array[InventorySlot] = []
var inventory_slots := PackedStringArray()
var camera_fov := 0.0
var goblin_health_bars: Dictionary[int, ProgressBar] = {}


func _ready() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("camera_left", KEY_Q)
	_add_key_action("camera_right", KEY_E)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("dive", KEY_CTRL)
	spring_arm.add_excluded_object(get_rid())
	camera_fov = camera.fov
	minimap_viewport.world_3d = get_viewport().world_3d
	side_backdrop.resized.connect(_update_camera_projection)
	_update_camera_projection.call_deferred()
	drop_button.pressed.connect(_drop_logs)
	deposit_button.pressed.connect(_deposit_logs)
	withdraw_button.pressed.connect(_withdraw_logs)
	withdraw_raw_button.pressed.connect(_withdraw_fish.bind("raw_fish"))
	withdraw_cooked_button.pressed.connect(_withdraw_fish.bind("cooked_fish"))
	withdraw_coins_button.pressed.connect(_withdraw_coins)
	withdraw_sword_button.pressed.connect(_withdraw_equipment.bind("bronze_sword"))
	withdraw_net_button.pressed.connect(_withdraw_equipment.bind("fishing_net"))
	close_bank_button.pressed.connect(_close_bank)
	weapon_button.pressed.connect(_unequip_weapon)
	buy_sword_button.pressed.connect(_buy_item.bind("bronze_sword", SWORD_PRICE))
	buy_net_button.pressed.connect(_buy_item.bind("fishing_net", NET_PRICE))
	close_shop_button.pressed.connect(_close_shop)
	combat_rng.randomize()
	inventory_slots.resize(INVENTORY_CAPACITY)
	inventory_slots.fill("")
	inventory_slots[0] = "tinderbox"
	_create_inventory_slots()
	_load_progress()
	demo.setup(self)
	for animation_name in [&"Idle", &"Walk", &"Chop", &"Attack"]:
		model_animation.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	interface_tabs.current_tab = 3
	_update_skills_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _update_camera_projection() -> void:
	var height := get_viewport().get_visible_rect().size.y
	if height <= 0.0:
		return
	var frustum_height := 2.0 * camera.near * tan(deg_to_rad(camera_fov) * 0.5)
	var offset := side_backdrop.size.x * frustum_height / (2.0 * height)
	camera.set_frustum(frustum_height, Vector2(offset, 0), camera.near, camera.far)


func _process(delta: float) -> void:
	minimap_camera.global_position = global_position + Vector3(0, 40, 0)
	_animate_model(delta)
	_update_combat_health_bar()


func _update_combat_health_bar() -> void:
	if _being_chased():
		_position_combat_health_bar(combat_health_bar, global_position + Vector3(0, 2.15, 0))
	else:
		combat_health_bar.hide()

	var active_goblins: Array[int] = []
	for goblin in get_tree().get_nodes_in_group("goblins"):
		if goblin.target != self or goblin.health <= 0:
			continue
		var id: int = goblin.get_instance_id()
		active_goblins.append(id)
		if not goblin_health_bars.has(id):
			var bar := combat_health_bar.duplicate() as ProgressBar
			combat_health_bar.get_parent().add_child(bar)
			combat_health_bar.get_parent().move_child(bar, combat_health_bar.get_index() + 1)
			goblin_health_bars[id] = bar
		var bar := goblin_health_bars[id]
		bar.max_value = GoblinScript.MAX_HEALTH
		bar.value = goblin.health
		_position_combat_health_bar(bar, goblin.global_position + Vector3(0, 1.8, 0))
	for id in goblin_health_bars.keys():
		if not active_goblins.has(id):
			goblin_health_bars[id].queue_free()
			goblin_health_bars.erase(id)


func _position_combat_health_bar(bar: ProgressBar, position_above: Vector3) -> void:
	if camera.is_position_behind(position_above):
		bar.hide()
		return
	var screen_position := camera.unproject_position(position_above)
	if screen_position.x < 0 or screen_position.x >= side_backdrop.position.x or screen_position.y < 0 or screen_position.y >= get_viewport().get_visible_rect().size.y:
		bar.hide()
		return
	bar.position = screen_position - Vector2(bar.size.x * 0.5, bar.size.y)
	bar.show()


func _exit_tree() -> void:
	for bar in goblin_health_bars.values():
		bar.queue_free()
	goblin_health_bars.clear()


func _animate_model(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var animation := &"Idle"
	var speed_scale := 1.0
	if demo.cast_animation_time > 0.0:
		animation = &"Attack"
	elif horizontal_speed > 0.2:
		animation = &"Walk"
		speed_scale = lerpf(0.8, 1.45, horizontal_speed / WALK_SPEED)
	elif chopping_tree or is_instance_valid(demo.mining):
		animation = &"Chop"
	elif combat_target:
		animation = &"Attack"
	model_animation.speed_scale = speed_scale
	if model_animation.current_animation != animation:
		model_animation.play(animation)


func _add_key_action(action: StringName, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		spring_arm.rotation.x = clampf(
			spring_arm.rotation.x - event.relative.y * MOUSE_SENSITIVITY, -1.2, 0.8
		)


func _unhandled_input(event: InputEvent) -> void:
	if demo.handle_key(event):
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if bank_panel.visible:
			_close_bank()
		elif shop_panel.visible:
			_close_shop()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if bank_panel.visible or shop_panel.visible:
			return
		elif selected_fish_slot >= 0:
			_cook_at_screen(event.position)
		else:
			_interact(event.position)


func _physics_process(delta: float) -> void:
	_regenerate_hitpoints(delta)
	if level_up_notice_time > 0.0:
		level_up_notice_time = maxf(level_up_notice_time - delta, 0.0)
		if level_up_notice_time == 0.0:
			level_up_label.hide()
	camera_pivot.rotate_y(Input.get_axis("camera_right", "camera_left") * CAMERA_ROTATION_SPEED * delta)
	water_jump_time = maxf(water_jump_time - delta, 0.0)
	swimming = water_jump_time == 0.0 and water.overlaps_body(self)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if bank_panel.visible and (input.length_squared() > 0.0 or swimming or not is_on_floor() or not _bank_in_range()):
		_close_bank()
	if shop_panel.visible and (input.length_squared() > 0.0 or swimming or not is_on_floor() or not _shop_in_range()):
		_close_shop()
	if chopping_tree:
		if input.length_squared() > 0.0 or Input.is_action_just_pressed("jump") or swimming or not is_on_floor():
			_stop_action("You stop chopping.")
		elif not _tree_in_range(chopping_tree):
			_stop_action("The tree is out of reach.")
		elif chopping_tree.logs_remaining <= 0:
			_stop_action("The tree has been depleted.")
		else:
			chop_time -= delta
			if chop_time <= 0.0:
				_harvest_log()
	if fishing:
		if input.length_squared() > 0.0 or Input.is_action_just_pressed("jump") or swimming or not is_on_floor():
			_stop_action("You stop fishing.")
		elif not is_instance_valid(active_fishing_spot) or global_position.distance_to(active_fishing_spot.global_position) > FISHING_RANGE:
			_stop_action("The fishing spot is out of reach.")
		else:
			fish_time -= delta
			if fish_time <= 0.0:
				_catch_fish()
	if combat_target:
		_update_combat(delta, input)
	var direction := camera_pivot.global_basis * Vector3(input.x, 0.0, input.y)
	direction.y = 0.0
	direction = direction.normalized() * input.length()

	var speed := SWIM_SPEED if swimming else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction.x * speed, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, ACCELERATION * delta)
	if direction.length_squared() > 0.01:
		model.rotation.y = lerp_angle(model.rotation.y, atan2(direction.x, direction.z), 12.0 * delta)

	if swimming:
		var water_surface := water.global_position.y + water_shape.size.y * 0.5
		if Input.is_action_just_pressed("jump") and global_position.y >= water_surface - 0.8:
			velocity.y = JUMP_SPEED
			water_jump_time = 0.5
		else:
			var vertical := Input.get_axis("dive", "jump")
			velocity.y = move_toward(velocity.y, vertical * SWIM_SPEED, ACCELERATION * delta)
			if velocity.y > 0.0:
				velocity.y = minf(velocity.y, maxf((water_surface - 0.7 - global_position.y) / delta, 0.0))
	else:
		if not is_on_floor():
			velocity += get_gravity() * delta
		elif Input.is_action_just_pressed("jump"):
			velocity.y = JUMP_SPEED

	move_and_slide()
	status.text = "SWIMMING" if swimming else "ON LAND"


func _interact(screen_position: Vector2) -> void:
	tinderbox_selected = false
	selected_fish_slot = -1
	_update_skills_ui()
	var hit := _raycast_screen(screen_position)
	if not hit.is_empty() and hit.collider == bank:
		_open_bank()
	elif not hit.is_empty() and (hit.collider == shop or hit.collider == magic_shop):
		_open_shop(hit.collider)
	elif not hit.is_empty() and hit.collider is LootScript:
		_pick_up_loot(hit.collider)
	elif not hit.is_empty() and hit.collider is Area3D and hit.collider.is_in_group("fishing_spots"):
		_start_fishing(hit.collider)
	elif not hit.is_empty() and hit.collider is TreeScript:
		start_chopping(hit.collider)
	elif not hit.is_empty() and hit.collider is OreRock:
		demo.start_mining(hit.collider)
	elif not hit.is_empty() and (hit.collider.is_in_group("furnaces") or hit.collider.is_in_group("anvils")):
		demo.use_station(hit.collider)
	elif not hit.is_empty() and hit.collider.is_in_group("duke"):
		if global_position.distance_to(hit.collider.global_position) <= 3.5:
			_stop_action("The duke welcomes you to the harbor. The goblins shelter in the northwest cave.")
		else:
			_stop_action("Move closer to speak with the duke.")
	elif not hit.is_empty() and hit.collider is GoblinScript:
		demo.select_goblin(hit.collider)
	else:
		_stop_action("Click a nearby tree, fishing spot, ore, forge, goblin, bank, or shop.")


func _raycast_screen(screen_position: Vector2) -> Dictionary:
	# Godot's ray projection ignores the camera's frustum offset.
	var ray_position := screen_position + Vector2(side_backdrop.size.x * 0.5, 0)
	var origin := camera.project_ray_origin(ray_position)
	var end := origin + camera.project_ray_normal(ray_position) * 100.0
	var query := PhysicsRayQueryParameters3D.create(origin, end)
	query.exclude = [get_rid()]
	query.collision_mask = 3
	query.collide_with_areas = true
	return get_world_3d().direct_space_state.intersect_ray(query)


func start_chopping(tree: TreeScript) -> void:
	if not _tree_in_range(tree):
		_stop_action("Move closer to the tree.")
	elif tree.logs_remaining <= 0:
		_stop_action("This tree is depleted. Wait for it to regrow.")
	elif _free_slots() == 0:
		_stop_action("Inventory full. Bank or drop your logs.")
	elif swimming or not is_on_floor():
		_stop_action("Stand on the ground to chop.")
	else:
		fishing = false
		combat_target = null
		demo.mining = null
		chopping_tree = tree
		chop_time = CHOP_INTERVAL
		var direction := tree.global_position - global_position
		model.rotation.y = atan2(direction.x, direction.z)
		message_label.text = "Chopping tree..."


func _tree_in_range(tree: TreeScript) -> bool:
	return is_instance_valid(tree) and global_position.distance_to(tree.global_position) <= CHOP_RANGE


func _harvest_log() -> void:
	if _free_slots() == 0:
		_stop_action("Inventory full. Bank or drop your logs.")
		return
	if not chopping_tree.harvest():
		_stop_action("The tree has been depleted.")
		return
	_add_logs(1)
	woodcutting_xp += LOG_XP
	_update_skills_ui()
	_save_progress()
	if chopping_tree.logs_remaining <= 0:
		_stop_action("The tree has been depleted. It will regrow.")
	elif _free_slots() == 0:
		_stop_action("Inventory full. Bank or drop your logs.")
	else:
		chop_time = CHOP_INTERVAL
		message_label.text = "You get a log. Chopping..."


func _stop_action(message: String) -> void:
	chopping_tree = null
	fishing = false
	combat_target = null
	demo.mining = null
	message_label.text = message


func _start_combat(goblin: GoblinScript) -> void:
	if not is_instance_valid(goblin) or goblin.health <= 0:
		_stop_action("The goblin is defeated. Wait for it to respawn.")
	elif global_position.distance_to(goblin.global_position) > COMBAT_RANGE:
		_stop_action("Move closer to the goblin.")
	elif swimming or not is_on_floor():
		_stop_action("Stand on the ground to fight.")
	elif combat_target == goblin:
		message_label.text = "You are already fighting the goblin."
	else:
		_stop_action("Fighting the goblin. It will pursue you if you flee.")
		combat_target = goblin
		player_attack_time = 0.4
		goblin.engage(self)
		var direction := goblin.global_position - global_position
		model.rotation.y = atan2(direction.x, direction.z)


func _update_combat(delta: float, input: Vector2) -> void:
	if not is_instance_valid(combat_target) or combat_target.health <= 0:
		_stop_action("The goblin is defeated.")
		return
	if input.length_squared() > 0.0 or Input.is_action_just_pressed("jump") or swimming or not is_on_floor():
		_stop_action("You disengage from combat.")
		return
	if global_position.distance_to(combat_target.global_position) > COMBAT_RANGE:
		_stop_action("The goblin is out of reach.")
		return
	player_attack_time -= delta
	if player_attack_time <= 0.0:
		player_attack_time = PLAYER_ATTACK_INTERVAL
		var hit_chance := minf(0.65 + 0.01 * (_level_for_xp(attack_xp) - 1), 0.9)
		if combat_rng.randf() >= hit_chance:
			message_label.text = "You miss the goblin."
		else:
			var max_damage := SWORD_DAMAGE if equipped_weapon == "bronze_sword" else PLAYER_DAMAGE
			var damage: int = combat_target.take_damage(max_damage)
			attack_xp += damage * 4
			_award_hitpoints_xp(damage)
			if combat_target.health <= 0:
				_spawn_loot(combat_target)
				_stop_action("You defeated the goblin. Click the loot to collect it.")
			else:
				message_label.text = "You hit the goblin for %d." % damage
			_update_skills_ui()
			_save_progress()


func receive_goblin_attack(attacker: GoblinScript) -> void:
	if not is_instance_valid(attacker) or attacker.health <= 0 or attacker.target != self:
		return
	var hit_chance := maxf(0.7 - 0.01 * (_level_for_xp(defence_xp) - 1), 0.25)
	if combat_rng.randf() >= hit_chance:
		message_label.text = "The goblin misses you."
		return
	var damage := mini(health, GOBLIN_DAMAGE)
	health -= damage
	defence_xp += damage * 4
	if health == 0:
		for goblin in get_tree().get_nodes_in_group("goblins"):
			if goblin.target == self:
				goblin.reset_health()
		health = _max_health()
		global_position = spawn_position
		velocity = Vector3.ZERO
		tinderbox_selected = false
		selected_fish_slot = -1
		_stop_action("The goblin defeated you. You respawn with your items.")
	else:
		message_label.text = "The goblin hits you for %d." % damage
	_update_skills_ui()
	_save_progress()


func _spawn_loot(goblin: GoblinScript) -> void:
	var loot := LootScene.instantiate()
	get_parent().add_child(loot)
	var toward_player := global_position - goblin.global_position
	toward_player.y = 0.0
	loot.global_position = goblin.global_position + toward_player.normalized() * 0.9


func _pick_up_loot(loot: LootScript) -> void:
	if not is_instance_valid(loot) or loot.is_queued_for_deletion():
		_stop_action("That loot is no longer available.")
		return
	if global_position.distance_to(loot.global_position) > COMBAT_RANGE:
		_stop_action("Move closer to the loot.")
		return
	_stop_action("You collect the loot.")
	var collected := false
	if loot.coins > 0 and _add_coins(loot.coins):
		loot.coins = 0
		collected = true
	if loot.item == "raw_fish" and _free_slots() > 0:
		_add_items(loot.item, 1)
		loot.item = ""
		collected = true
	if loot.coins == 0 and loot.item == "":
		loot.queue_free()
	else:
		loot.update_label()
		message_label.text = "Some loot remains: inventory full or coin limit reached."
	if collected:
		_update_skills_ui()
		_save_progress()


func _add_coins(amount: int) -> bool:
	if amount <= 0 or coins > 9223372036854775807 - amount:
		return false
	if coins == 0:
		if _free_slots() == 0:
			return false
		inventory_slots[inventory_slots.find("")] = "coins"
	coins += amount
	return true


func _start_fishing(spot: Area3D = null) -> void:
	if spot == null:
		spot = fishing_spot
	if global_position.distance_to(spot.global_position) > FISHING_RANGE:
		_stop_action("Move closer to the fishing spot.")
	elif swimming or not is_on_floor():
		_stop_action("Stand on the shore to fish.")
	elif _free_slots() == 0:
		_stop_action("Inventory full. Bank your items.")
	else:
		chopping_tree = null
		combat_target = null
		demo.mining = null
		fishing = true
		active_fishing_spot = spot
		fish_time = _fishing_interval()
		message_label.text = "Fishing..."


func _fishing_interval() -> float:
	return NET_FISHING_INTERVAL if inventory_slots.has("fishing_net") else FISHING_INTERVAL


func _catch_fish() -> void:
	if _free_slots() == 0:
		_stop_action("Inventory full. Bank your items.")
		return
	_add_items("raw_fish", 1)
	fishing_xp += FISHING_XP
	_update_skills_ui()
	_save_progress()
	if _free_slots() == 0:
		_stop_action("Inventory full. Bank your items.")
	else:
		fish_time = _fishing_interval()
		message_label.text = "You catch a fish. Fishing..."


func _woodcutting_level() -> int:
	return _level_for_xp(woodcutting_xp)


func _level_for_xp(xp: int) -> int:
	return _xp_progress(xp).x


func _xp_progress(xp: int) -> Vector2i:
	var points := 0.0
	for level in range(1, 99):
		points += floori(level + 300.0 * pow(2.0, level / 7.0))
		var next_level_xp := floori(points / 4.0)
		if xp < next_level_xp:
			return Vector2i(level, next_level_xp - xp)
	return Vector2i(99, 0)


func _max_health() -> int:
	return _level_for_xp(hitpoints_xp)


func _award_hitpoints_xp(damage: int) -> void:
	var old_level := _max_health()
	var thirds := damage * 4 + hitpoints_xp_remainder
	hitpoints_xp = mini(hitpoints_xp + thirds / 3, MAX_HITPOINTS_XP)
	hitpoints_xp_remainder = thirds % 3 if hitpoints_xp < MAX_HITPOINTS_XP else 0
	var new_level := _max_health()
	health += new_level - old_level
	if new_level > old_level:
		level_up_label.text = "Hitpoints level %d! Max health: %d" % [new_level, new_level]
		level_up_label.show()
		level_up_notice_time = LEVEL_UP_NOTICE_SECONDS


func _regenerate_hitpoints(delta: float) -> void:
	hitpoints_regen_elapsed += delta
	if hitpoints_regen_elapsed < HITPOINTS_REGEN_INTERVAL:
		return
	var ticks := floori(hitpoints_regen_elapsed / HITPOINTS_REGEN_INTERVAL)
	hitpoints_regen_elapsed -= ticks * HITPOINTS_REGEN_INTERVAL
	var healed := mini(ticks, _max_health() - health)
	if healed > 0:
		health += healed
		_update_skills_ui()
		_save_progress()


func _update_skills_ui() -> void:
	health_label.text = "Health: %d / %d" % [health, _max_health()]
	combat_health_bar.max_value = _max_health()
	combat_health_bar.value = health
	attack_label.text = "Attack: level %d  |  %d XP" % [_level_for_xp(attack_xp), attack_xp]
	defence_label.text = "Defence: level %d  |  %d XP" % [_level_for_xp(defence_xp), defence_xp]
	var hitpoints_progress := _xp_progress(hitpoints_xp)
	hitpoints_label.text = "Hitpoints: level %d  |  %d XP\n%s" % [
		hitpoints_progress.x, hitpoints_xp,
		"Maximum level" if hitpoints_progress.x == 99 else "%d XP to level %d" % [hitpoints_progress.y, hitpoints_progress.x + 1]
	]
	skills_label.text = "Woodcutting: level %d  |  %d XP" % [_woodcutting_level(), woodcutting_xp]
	firemaking_label.text = "Firemaking: level %d  |  %d XP" % [_level_for_xp(firemaking_xp), firemaking_xp]
	fishing_label.text = "Fishing: level %d  |  %d XP" % [_level_for_xp(fishing_xp), fishing_xp]
	cooking_label.text = "Cooking: level %d  |  %d XP" % [_level_for_xp(cooking_xp), cooking_xp]
	inventory_label.text = "Inventory: %d / %d  |  %d coins" % [INVENTORY_CAPACITY - _free_slots(), INVENTORY_CAPACITY, coins]
	drop_button.disabled = logs == 0
	bank_label.text = "Coins: %d | Logs: %d\nFish: %d raw / %d cooked\nSwords: %d | Nets: %d\nInventory: %d / %d" % [
		bank_coins, bank_logs, bank_raw_fish, bank_cooked_fish, bank_swords, bank_nets,
		INVENTORY_CAPACITY - _free_slots(), INVENTORY_CAPACITY
	]
	deposit_button.disabled = _free_slots() == MAX_LOGS
	withdraw_button.disabled = bank_logs == 0 or _free_slots() == 0
	withdraw_raw_button.disabled = bank_raw_fish == 0 or _free_slots() == 0
	withdraw_cooked_button.disabled = bank_cooked_fish == 0 or _free_slots() == 0
	withdraw_coins_button.disabled = bank_coins == 0 or (coins == 0 and _free_slots() == 0)
	withdraw_sword_button.disabled = bank_swords == 0 or _free_slots() == 0
	withdraw_net_button.disabled = bank_nets == 0 or _free_slots() == 0
	weapon_button.text = "Weapon: bronze sword (click to unequip)" if equipped_weapon == "bronze_sword" else "Weapon: unarmed"
	combat_weapon_label.text = "Bronze sword  |  Damage: %d" % SWORD_DAMAGE if equipped_weapon == "bronze_sword" else "Unarmed  |  Damage: %d" % PLAYER_DAMAGE
	weapon_button.disabled = equipped_weapon == "" or bank_panel.visible or shop_panel.visible
	shop_balance.text = "Coins: %d" % coins
	for index in inventory_buttons.size():
		var button := inventory_buttons[index]
		button.set_coin_amount(coins if inventory_slots[index] == "coins" else 0)
		button.toggle_mode = inventory_slots[index] == "tinderbox" or inventory_slots[index] == "raw_fish"
		if inventory_slots[index] == "tinderbox":
			button.button_pressed = tinderbox_selected
			button.text = "Tinder*" if tinderbox_selected else "Tinder"
			button.tooltip_text = "Tinderbox"
		elif inventory_slots[index] == "log":
			button.text = "Log"
			button.tooltip_text = "Log"
		elif inventory_slots[index] == "raw_fish":
			button.button_pressed = selected_fish_slot == index
			button.text = "Raw*" if selected_fish_slot == index else "Raw"
			button.tooltip_text = "Raw fish"
		elif inventory_slots[index] == "cooked_fish":
			button.text = "Cooked"
			button.tooltip_text = "Cooked fish (heals %d)" % FOOD_HEAL
		elif inventory_slots[index] == "coins":
			button.text = ""
			button.tooltip_text = "%d coins" % coins
		elif inventory_slots[index] == "bronze_sword":
			button.text = "Sword"
			button.tooltip_text = "Bronze sword (click to equip)"
		elif inventory_slots[index] == "fishing_net":
			button.text = "Net"
			button.tooltip_text = "Fishing net (faster fishing)"
		elif inventory_slots[index] in demo.RUNES:
			var rune: String = inventory_slots[index]
			button.text = "%s %s" % [rune.trim_suffix("_rune").capitalize(), InventorySlot.format_amount(demo.runes[rune])]
			button.tooltip_text = "%d %s" % [demo.runes[rune], rune.replace("_", " ")]
		elif inventory_slots[index] in demo.MATERIALS:
			var material: String = inventory_slots[index]
			button.text = {"copper_ore": "Copper", "tin_ore": "Tin", "bronze_bar": "Bar"}[material]
			button.tooltip_text = material.replace("_", " ").capitalize()
		else:
			button.text = ""
			button.tooltip_text = "Empty slot"
		button.disabled = bank_panel.visible or shop_panel.visible
	demo.update_ui()


func _create_inventory_slots() -> void:
	for index in INVENTORY_CAPACITY:
		var button := InventorySlot.new()
		button.inventory = self
		button.slot_index = index
		button.custom_minimum_size = Vector2(57, 32)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_inventory_slot_pressed.bind(index))
		inventory_grid.add_child(button)
		inventory_buttons.append(button)


func _on_inventory_slot_pressed(index: int) -> void:
	if bank_panel.visible or shop_panel.visible:
		return
	if inventory_slots[index] == "tinderbox":
		tinderbox_selected = not tinderbox_selected
		selected_fish_slot = -1
		message_label.text = "Select a log to light it." if tinderbox_selected else "Tinderbox deselected."
	elif inventory_slots[index] == "log":
		if tinderbox_selected:
			tinderbox_selected = false
			_light_fire(index)
		else:
			message_label.text = "Select the tinderbox, then a log."
	elif inventory_slots[index] == "raw_fish":
		tinderbox_selected = false
		selected_fish_slot = -1 if selected_fish_slot == index else index
		message_label.text = "Click a nearby fire, or click the fish again to cancel." if selected_fish_slot >= 0 else "Fish deselected."
	elif inventory_slots[index] == "cooked_fish":
		if tinderbox_selected or selected_fish_slot >= 0:
			message_label.text = "Deselect the item before eating."
		else:
			_eat_fish(index)
	elif inventory_slots[index] == "bronze_sword":
		if tinderbox_selected or selected_fish_slot >= 0:
			message_label.text = "Deselect the item before equipping."
		else:
			_equip_weapon(index)
	elif inventory_slots[index] == "fishing_net":
		message_label.text = "The net speeds up fishing while carried."
	elif inventory_slots[index] == "coins":
		message_label.text = "You have %d coins." % coins
	elif inventory_slots[index] in demo.RUNES:
		message_label.text = "Runes are used when casting spells."
	elif inventory_slots[index] in demo.MATERIALS:
		message_label.text = "Use ores at the furnace and bronze bars at the anvil."
	_update_skills_ui()


func _eat_fish(index: int) -> void:
	if health >= _max_health():
		message_label.text = "Your health is already full."
		return
	if index < 0 or index >= INVENTORY_CAPACITY or inventory_slots[index] != "cooked_fish":
		push_error("Cannot eat without a cooked fish.")
		return
	var healed := mini(FOOD_HEAL, _max_health() - health)
	health += healed
	inventory_slots[index] = ""
	message_label.text = "You eat the fish and recover %d health." % healed
	_update_skills_ui()
	_save_progress()


func _equip_weapon(index: int) -> void:
	if inventory_slots[index] != "bronze_sword":
		push_error("Cannot equip an invalid weapon.")
		return
	if equipped_weapon == "bronze_sword":
		message_label.text = "A bronze sword is already equipped."
		return
	inventory_slots[index] = equipped_weapon
	equipped_weapon = "bronze_sword"
	message_label.text = "You equip the bronze sword."
	_update_skills_ui()
	_save_progress()


func _unequip_weapon() -> void:
	if bank_panel.visible or shop_panel.visible or equipped_weapon == "":
		return
	if _free_slots() == 0:
		message_label.text = "Free an inventory slot to unequip your weapon."
		return
	inventory_slots[inventory_slots.find("")] = equipped_weapon
	equipped_weapon = ""
	message_label.text = "You unequip the bronze sword."
	_update_skills_ui()
	_save_progress()


func move_inventory_item(source: int, target: int) -> void:
	if bank_panel.visible or shop_panel.visible or source < 0 or source >= INVENTORY_CAPACITY or target < 0 or target >= INVENTORY_CAPACITY:
		return
	if source == target or inventory_slots[source] == "":
		return
	var item := inventory_slots[source]
	inventory_slots[source] = inventory_slots[target]
	inventory_slots[target] = item
	tinderbox_selected = false
	selected_fish_slot = -1
	_update_skills_ui()
	_save_progress()


func _free_slots() -> int:
	return inventory_slots.count("")


func _add_logs(amount: int) -> void:
	_add_items("log", amount)


func _add_items(item: String, amount: int) -> void:
	for index in inventory_slots.size():
		if amount == 0:
			return
		if inventory_slots[index] == "":
			inventory_slots[index] = item
			if item == "log":
				logs += 1
			amount -= 1
	assert(amount == 0, "Not enough inventory slots for items")


func _remove_all_logs() -> void:
	for index in inventory_slots.size():
		if inventory_slots[index] == "log":
			inventory_slots[index] = ""
	logs = 0


func _light_fire(slot: int = -1) -> void:
	if bank_panel.visible:
		message_label.text = "Close the bank before lighting a fire."
		return
	if logs <= 0:
		message_label.text = "You need a log in your inventory."
		return
	if slot == -1:
		slot = inventory_slots.find("log")
	if slot < 0 or slot >= INVENTORY_CAPACITY or inventory_slots[slot] != "log":
		push_error("Cannot light a fire without a valid log slot.")
		return
	if swimming or not is_on_floor():
		message_label.text = "Stand on dry ground to light a fire."
		return
	for fire in get_tree().get_nodes_in_group("fires"):
		if fire is Node3D and fire.global_position.distance_to(global_position) < FIRE_SPACING:
			message_label.text = "Move away from the existing fire."
			return
	var fire := FireScene.instantiate()
	get_parent().add_child(fire)
	fire.global_position = global_position
	inventory_slots[slot] = ""
	logs -= 1
	firemaking_xp += FIREMAKING_XP
	_stop_action("You light a fire and gain %d Firemaking XP." % FIREMAKING_XP)
	_update_skills_ui()
	_save_progress()


func _cook_at_screen(screen_position: Vector2) -> void:
	var hit := _raycast_screen(screen_position)
	if hit.is_empty() or not hit.collider is Area3D:
		message_label.text = "Click a nearby fire to cook the fish."
		return
	var fire: Node = hit.collider.get_parent()
	if not fire is Node3D or not fire.is_in_group("fires"):
		message_label.text = "Click a nearby fire to cook the fish."
		return
	_cook_fish(fire)


func _cook_fish(fire: Node3D) -> void:
	if not is_instance_valid(fire) or fire.is_queued_for_deletion() or not fire.is_in_group("fires"):
		message_label.text = "That fire is no longer available."
	elif selected_fish_slot < 0 or inventory_slots[selected_fish_slot] != "raw_fish":
		message_label.text = "Select a raw fish first."
	elif global_position.distance_to(fire.global_position) > FISHING_RANGE:
		message_label.text = "Move closer to the fire."
	elif swimming or not is_on_floor():
		message_label.text = "Stand on dry ground to cook."
	else:
		inventory_slots[selected_fish_slot] = "cooked_fish"
		selected_fish_slot = -1
		cooking_xp += COOKING_XP
		_stop_action("You cook the fish and gain %d Cooking XP." % COOKING_XP)
		_update_skills_ui()
		_save_progress()


func _drop_logs() -> void:
	_remove_all_logs()
	tinderbox_selected = false
	_update_skills_ui()
	_stop_action("You dropped your logs.")
	_save_progress()


func _bank_in_range() -> bool:
	return global_position.distance_to(bank.global_position) <= BANK_RANGE


func _being_chased() -> bool:
	for goblin in get_tree().get_nodes_in_group("goblins"):
		if goblin.target == self and goblin.health > 0:
			return true
	return false


func _open_bank() -> void:
	if not _bank_in_range():
		_stop_action("Move closer to the bank chest.")
		return
	if swimming or not is_on_floor():
		_stop_action("Stand on the ground to use the bank.")
		return
	if _being_chased():
		message_label.text = "Escape the goblin before using the bank."
		return
	_stop_action("Bank open.")
	tinderbox_selected = false
	selected_fish_slot = -1
	bank_panel.show()
	inventory_panel.hide()
	_update_skills_ui()


func _close_bank() -> void:
	bank_panel.hide()
	inventory_panel.show()
	_update_skills_ui()
	message_label.text = "Bank closed."


func _deposit_logs() -> void:
	if not bank_panel.visible or not _bank_in_range() or _free_slots() == MAX_LOGS:
		return
	var raw_count := inventory_slots.count("raw_fish")
	var cooked_count := inventory_slots.count("cooked_fish")
	var sword_count := inventory_slots.count("bronze_sword")
	var net_count := inventory_slots.count("fishing_net")
	if bank_logs > 9223372036854775807 - logs or bank_raw_fish > 9223372036854775807 - raw_count or bank_cooked_fish > 9223372036854775807 - cooked_count or bank_coins > 9223372036854775807 - coins or bank_swords > 9223372036854775807 - sword_count or bank_nets > 9223372036854775807 - net_count or not demo.can_deposit():
		message_label.text = "Bank cannot hold more items."
		return
	bank_logs += logs
	bank_raw_fish += raw_count
	bank_cooked_fish += cooked_count
	bank_coins += coins
	bank_swords += sword_count
	bank_nets += net_count
	demo.deposit_extra()
	coins = 0
	_remove_all_logs()
	for index in inventory_slots.size():
		if inventory_slots[index] in ["raw_fish", "cooked_fish", "coins", "bronze_sword", "fishing_net"]:
			inventory_slots[index] = ""
	_update_skills_ui()
	_save_progress()


func _withdraw_logs() -> void:
	if not bank_panel.visible or not _bank_in_range() or bank_logs == 0:
		return
	var amount := mini(bank_logs, _free_slots())
	_add_logs(amount)
	bank_logs -= amount
	_update_skills_ui()
	if amount > 0:
		_save_progress()


func _withdraw_fish(item: String) -> void:
	if not bank_panel.visible or not _bank_in_range():
		return
	if item != "raw_fish" and item != "cooked_fish":
		push_error("Cannot withdraw an unknown fish type: %s" % item)
		return
	var available := bank_raw_fish if item == "raw_fish" else bank_cooked_fish
	var amount := mini(available, _free_slots())
	if amount == 0:
		return
	_add_items(item, amount)
	if item == "raw_fish":
		bank_raw_fish -= amount
	else:
		bank_cooked_fish -= amount
	_update_skills_ui()
	_save_progress()


func _withdraw_coins() -> void:
	if not bank_panel.visible or not _bank_in_range() or bank_coins == 0:
		return
	var amount := mini(bank_coins, 9223372036854775807 - coins)
	if amount <= 0 or not _add_coins(amount):
		message_label.text = "No room for coins in your inventory."
		return
	bank_coins -= amount
	_update_skills_ui()
	_save_progress()


func _withdraw_equipment(item: String) -> void:
	if not bank_panel.visible or not _bank_in_range():
		return
	if item != "bronze_sword" and item != "fishing_net":
		push_error("Cannot withdraw unknown equipment: %s" % item)
		return
	var available := bank_swords if item == "bronze_sword" else bank_nets
	var amount := mini(available, _free_slots())
	if amount == 0:
		return
	_add_items(item, amount)
	if item == "bronze_sword":
		bank_swords -= amount
	else:
		bank_nets -= amount
	_update_skills_ui()
	_save_progress()


func _shop_in_range(target: StaticBody3D = null) -> bool:
	if target == null:
		target = active_shop if is_instance_valid(active_shop) else shop
	return global_position.distance_to(target.global_position) <= BANK_RANGE


func _open_shop(target: StaticBody3D = null) -> void:
	if target == null:
		target = shop
	if target != shop and target != magic_shop:
		push_error("Cannot open an unknown shop.")
		return
	if not _shop_in_range(target):
		_stop_action("Move closer to the shop.")
		return
	if swimming or not is_on_floor():
		_stop_action("Stand on the ground to use the shop.")
		return
	if _being_chased():
		message_label.text = "Escape the goblin before using the shop."
		return
	_stop_action("Shop open.")
	active_shop = target
	shop_title.text = "MAGIC STORE" if target == magic_shop else "GENERAL STORE"
	buy_sword_button.visible = target == shop
	buy_net_button.visible = target == shop
	tinderbox_selected = false
	selected_fish_slot = -1
	shop_panel.show()
	inventory_panel.hide()
	_update_skills_ui()


func _close_shop() -> void:
	shop_panel.hide()
	active_shop = null
	inventory_panel.show()
	_update_skills_ui()
	message_label.text = "Shop closed."


func _buy_item(item: String, price: int) -> void:
	if not shop_panel.visible or not _shop_in_range():
		return
	if active_shop != shop:
		message_label.text = "That item is sold at the general store."
		return
	if not ((item == "bronze_sword" and price == SWORD_PRICE) or (item == "fishing_net" and price == NET_PRICE)):
		push_error("Invalid shop item or price.")
		return
	if coins < price:
		message_label.text = "Not enough coins."
		return
	if _free_slots() == 0 and coins != price:
		message_label.text = "Free an inventory slot before buying."
		return
	coins -= price
	if coins == 0:
		inventory_slots[inventory_slots.find("coins")] = ""
	_add_items(item, 1)
	message_label.text = "You buy a bronze sword." if item == "bronze_sword" else "You buy a fishing net."
	_update_skills_ui()
	_save_progress()


func _load_progress() -> void:
	if not persistence_enabled or not FileAccess.file_exists(save_path):
		return
	var config := ConfigFile.new()
	var error := config.load(save_path)
	if error != OK:
		_block_saving("Could not read save: %s" % error_string(error))
		return
	var saved_logs = config.get_value("progress", "logs", null)
	var saved_bank = config.get_value("progress", "bank_logs", null)
	var saved_xp = config.get_value("progress", "woodcutting_xp", null)
	var saved_firemaking = config.get_value("progress", "firemaking_xp", 0)
	var saved_fishing = config.get_value("progress", "fishing_xp", 0)
	var saved_cooking = config.get_value("progress", "cooking_xp", 0)
	var saved_bank_raw = config.get_value("progress", "bank_raw_fish", 0)
	var saved_bank_cooked = config.get_value("progress", "bank_cooked_fish", 0)
	var saved_health = config.get_value("progress", "health", 10)
	var saved_hitpoints_xp = config.get_value("progress", "hitpoints_xp", STARTING_HITPOINTS_XP)
	var saved_hitpoints_remainder = config.get_value("progress", "hitpoints_xp_remainder", 0)
	var saved_attack = config.get_value("progress", "attack_xp", 0)
	var saved_defence = config.get_value("progress", "defence_xp", 0)
	var saved_coins = config.get_value("progress", "coins", 0)
	var saved_bank_coins = config.get_value("progress", "bank_coins", 0)
	var saved_bank_swords = config.get_value("progress", "bank_swords", 0)
	var saved_bank_nets = config.get_value("progress", "bank_nets", 0)
	var saved_weapon = config.get_value("progress", "equipped_weapon", "")
	if typeof(saved_logs) != TYPE_INT or typeof(saved_bank) != TYPE_INT or typeof(saved_xp) != TYPE_INT or typeof(saved_firemaking) != TYPE_INT or typeof(saved_fishing) != TYPE_INT or typeof(saved_cooking) != TYPE_INT or typeof(saved_bank_raw) != TYPE_INT or typeof(saved_bank_cooked) != TYPE_INT or typeof(saved_health) != TYPE_INT or typeof(saved_hitpoints_xp) != TYPE_INT or typeof(saved_hitpoints_remainder) != TYPE_INT or typeof(saved_attack) != TYPE_INT or typeof(saved_defence) != TYPE_INT or typeof(saved_coins) != TYPE_INT or typeof(saved_bank_coins) != TYPE_INT or typeof(saved_bank_swords) != TYPE_INT or typeof(saved_bank_nets) != TYPE_INT or typeof(saved_weapon) != TYPE_STRING:
		_block_saving("Save is invalid; progress was not loaded.")
		return
	if saved_logs < 0 or saved_logs > INVENTORY_CAPACITY or saved_bank < 0 or saved_xp < 0 or saved_firemaking < 0 or saved_fishing < 0 or saved_cooking < 0 or saved_bank_raw < 0 or saved_bank_cooked < 0 or saved_hitpoints_xp < STARTING_HITPOINTS_XP or saved_hitpoints_xp > MAX_HITPOINTS_XP or saved_hitpoints_remainder < 0 or saved_hitpoints_remainder > 2 or (saved_hitpoints_xp == MAX_HITPOINTS_XP and saved_hitpoints_remainder != 0) or saved_health < 1 or saved_health > _level_for_xp(saved_hitpoints_xp) or saved_attack < 0 or saved_defence < 0 or saved_coins < 0 or saved_bank_coins < 0 or saved_bank_swords < 0 or saved_bank_nets < 0 or saved_weapon not in ["", "bronze_sword"]:
		_block_saving("Save contains invalid values; progress was not loaded.")
		return
	var overflow: int = maxi(saved_logs - MAX_LOGS, 0)
	if overflow > 0 and saved_bank == 9223372036854775807:
		_block_saving("Save has no room to move an extra log into the bank.")
		return
	if config.has_section_key("progress", "inventory_slots"):
		var saved_slots = config.get_value("progress", "inventory_slots")
		if typeof(saved_slots) != TYPE_PACKED_STRING_ARRAY or saved_slots.size() != INVENTORY_CAPACITY:
			_block_saving("Save contains invalid inventory slots.")
			return
		var coin_slots: int = 1 if saved_coins > 0 else 0
		var valid_slot_count: int = saved_slots.count("") + saved_slots.count("log") + saved_slots.count("tinderbox") + saved_slots.count("raw_fish") + saved_slots.count("cooked_fish") + saved_slots.count("coins") + saved_slots.count("bronze_sword") + saved_slots.count("fishing_net")
		for item in demo.EXTRA_ITEMS:
			valid_slot_count += saved_slots.count(item)
		if saved_slots.count("tinderbox") != 1 or saved_slots.count("log") != saved_logs or saved_slots.count("coins") != coin_slots or valid_slot_count != INVENTORY_CAPACITY:
			_block_saving("Save contains invalid inventory items.")
			return
		if not demo.load_progress(config, saved_slots):
			_block_saving("Save contains invalid magic or crafting progress.")
			return
		inventory_slots = saved_slots
		logs = saved_logs
	else:
		if saved_coins > 0:
			_block_saving("Save contains coins without inventory slots.")
			return
		if not demo.load_progress(config, inventory_slots):
			_block_saving("Save contains invalid magic or crafting progress.")
			return
		_add_logs(saved_logs - overflow)
	bank_logs = saved_bank + overflow
	woodcutting_xp = saved_xp
	firemaking_xp = saved_firemaking
	fishing_xp = saved_fishing
	cooking_xp = saved_cooking
	bank_raw_fish = saved_bank_raw
	bank_cooked_fish = saved_bank_cooked
	health = saved_health
	hitpoints_xp = saved_hitpoints_xp
	hitpoints_xp_remainder = saved_hitpoints_remainder
	attack_xp = saved_attack
	defence_xp = saved_defence
	coins = saved_coins
	bank_coins = saved_bank_coins
	bank_swords = saved_bank_swords
	bank_nets = saved_bank_nets
	equipped_weapon = saved_weapon
	save_label.text = "Progress loaded."
	if overflow > 0:
		message_label.text = "One log moved to the bank to make room for your tinderbox."
		_save_progress()


func _block_saving(message: String) -> void:
	saving_blocked = true
	save_label.text = message + " Saving disabled."
	push_error(save_label.text)


func _save_progress() -> void:
	if not persistence_enabled or saving_blocked:
		return
	var config := ConfigFile.new()
	config.set_value("progress", "logs", logs)
	config.set_value("progress", "bank_logs", bank_logs)
	config.set_value("progress", "woodcutting_xp", woodcutting_xp)
	config.set_value("progress", "firemaking_xp", firemaking_xp)
	config.set_value("progress", "fishing_xp", fishing_xp)
	config.set_value("progress", "cooking_xp", cooking_xp)
	config.set_value("progress", "bank_raw_fish", bank_raw_fish)
	config.set_value("progress", "bank_cooked_fish", bank_cooked_fish)
	config.set_value("progress", "health", health)
	config.set_value("progress", "hitpoints_xp", hitpoints_xp)
	config.set_value("progress", "hitpoints_xp_remainder", hitpoints_xp_remainder)
	config.set_value("progress", "attack_xp", attack_xp)
	config.set_value("progress", "defence_xp", defence_xp)
	config.set_value("progress", "coins", coins)
	config.set_value("progress", "bank_coins", bank_coins)
	config.set_value("progress", "bank_swords", bank_swords)
	config.set_value("progress", "bank_nets", bank_nets)
	config.set_value("progress", "equipped_weapon", equipped_weapon)
	config.set_value("progress", "inventory_slots", inventory_slots)
	demo.save_progress(config)
	var temporary_path := save_path + ".tmp"
	var error := config.save(temporary_path)
	if error == OK:
		error = DirAccess.rename_absolute(
			ProjectSettings.globalize_path(temporary_path), ProjectSettings.globalize_path(save_path)
		)
	if error != OK:
		save_label.text = "Save failed: %s. Progress is not saved." % error_string(error)
		push_error(save_label.text)
	else:
		save_label.text = "Progress saved."
