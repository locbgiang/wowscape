extends CharacterBody3D

const Items = preload("res://scripts/gameplay/items.gd")
const WALK_SPEED := 6.0
const SPRINT_SPEED := 8.4
const STROLL_SPEED := 1.56
# Metres per full cycle, measured from the stance phase of each Blender clip.
const STRIDES := {&"Stroll": 1.31, &"Walk": 2.95, &"Sprint": 3.48}
const SWIM_SPEED := 3.5
const JUMP_SPEED := 7.35
const ACCELERATION := 18.0
const MOUSE_SENSITIVITY := 0.003
const CAMERA_ROTATION_SPEED := 1.8
const CHOP_RANGE := 3.5
const CHOP_INTERVAL := 1.2
const INVENTORY_CAPACITY := 28
const MAX_LOGS := INVENTORY_CAPACITY - 1
const FIREMAKING_XP := 40
const FIRE_SPACING := 1.0
const FISHING_RANGE := 3.5
const FISHING_INTERVAL := 2.0
const COOKING_XP := 30
const STARTING_HITPOINTS_XP := 1154
const MAX_HITPOINTS_XP := 200000000
const HITPOINTS_REGEN_INTERVAL := 60.0
const LEVEL_UP_NOTICE_SECONDS := 5.0
const COMBAT_RANGE := 2.5
const PLAYER_DAMAGE := 3
const SWORD_DAMAGE := 6
const PLAYER_ATTACK_INTERVAL := 1.8
const GOBLIN_DAMAGE := 2
const NET_FISHING_INTERVAL := 1.2
const TreeScript = preload("res://scripts/gameplay/tree.gd")
const GoblinScript = preload("res://scripts/characters/goblin.gd")
const LootScript = preload("res://scripts/gameplay/loot.gd")
const LootScene = preload("res://scenes/gameplay/loot.tscn")
const FireScene = preload("res://scenes/gameplay/fire.tscn")
const InventorySlot = preload("res://scripts/ui/inventory_slot.gd")
const OreRock = preload("res://scripts/gameplay/ore_rock.gd")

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
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var side_backdrop: ColorRect = $"../HUD/SideBackdrop"
@onready var minimap_viewport: SubViewport = $"../HUD/MinimapPanel/VBox/Center/Map/View/Viewport"
@onready var minimap_camera: Camera3D = $"../HUD/MinimapPanel/VBox/Center/Map/View/Viewport/Camera3D"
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
var armor := {"helmet":"", "chestplate":"", "platelegs":"", "shield":""}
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
const HarborWorker := preload("res://scripts/characters/harbor_worker.gd")
@onready var town: Node = $"../TownExpansion"
var nearby_door: Node3D
var nearby_worker: HarborWorker
var combat_target: GoblinScript
var player_attack_time := 0.0
var combat_rng := RandomNumberGenerator.new()
var tinderbox_selected := false
var selected_fish_slot := -1
var inventory_buttons: Array[InventorySlot] = []
var inventory_slots := PackedStringArray()
var camera_fov := 0.0
var goblin_health_bars: Dictionary[int, ProgressBar] = {}


var hud := preload("res://scripts/ui/harbor_hud.gd").new()
var sidebar_closed := false
var toggle: Button


func set_sidebar(closed: bool) -> void:
	if closed and (bank_panel.visible or shop_panel.visible):
		return
	sidebar_closed = closed
	side_backdrop.anchor_left = 1.0 if closed else 0.7
	$"../HUD/MinimapPanel".visible = not closed
	minimap_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED if closed else SubViewport.UPDATE_WHEN_VISIBLE
	inventory_panel.visible = not closed
	toggle.text = "‹" if closed else "›"
	toggle.anchor_left = side_backdrop.anchor_left
	toggle.anchor_right = side_backdrop.anchor_left
	_update_camera_projection()


func _ready() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("camera_left", KEY_Q)
	_add_key_action("camera_right", KEY_E)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("stroll", KEY_CTRL)
	_add_key_action("dive", KEY_CTRL)
	wing = preload("res://art/windwing.gd").new().build(model)
	wing.hide()
	set_collision_mask_value(3,true)
	spring_arm.add_excluded_object(get_rid())
	# A nearby enemy crossing behind the player should not push the camera forward.
	for enemy in get_tree().get_nodes_in_group("goblins"):
		spring_arm.add_excluded_object(enemy.get_rid())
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
	close_shop_button.pressed.connect(_close_shop)
	combat_rng.randomize()
	inventory_slots.resize(INVENTORY_CAPACITY)
	inventory_slots.fill("")
	inventory_slots[0] = "tinderbox"
	_create_inventory_slots()
	_load_progress()
	toggle = Button.new()
	toggle.theme = inventory_panel.theme
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.tooltip_text = "Toggle sidebar  [B]"
	toggle.add_theme_font_size_override("font_size", 24)
	toggle.pressed.connect(func(): set_sidebar(not sidebar_closed))
	$"../HUD".add_child(toggle)
	toggle.position = Vector2(-30, 18)
	toggle.size = Vector2(30, 42)
	set_sidebar(false)
	demo.setup(self)
	add_child(hud)
	hud.setup(self)
	var kit := preload("res://scripts/characters/gathering_kit.gd").new()
	add_child(kit)
	kit.setup(self)
	add_child(preload("res://art/footfall.gd").new())
	for animation_name in [&"Idle", &"Stroll", &"Walk", &"Sprint", &"Glide", &"Climb", &"Chop", &"Attack", &"Swim", &"Fish"]:
		model_animation.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	interface_tabs.current_tab = 3
	_update_skills_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _update_camera_projection() -> void:
	var height := get_viewport().get_visible_rect().size.y
	if height <= 0.0:
		return
	var frustum_height := 2.0 * camera.near * tan(deg_to_rad(camera_fov + dash_view * 6.0) * 0.5)
	var offset := side_backdrop.size.x * frustum_height / (2.0 * height)
	camera.set_frustum(frustum_height, Vector2(offset, 0), camera.near, camera.far)


func _process(delta: float) -> void:
	var dash := smoothstep(WALK_SPEED, SPRINT_SPEED, ground_speed)
	if absf(dash - dash_view) > 0.0001:
		dash_view = lerpf(dash_view,dash,1.-exp(-6.*delta))
		if absf(dash - dash_view) < .001:
			dash_view = dash
		_update_camera_projection()
	var offset := Vector3.UP * (1.52 + .16*dash_view)
	# Ease the camera over the crest of a jump while keeping the landing visible.
	if not swimming and not is_on_floor():
		offset.y -= clampf(velocity.y*.052,-.12,.38)
	if is_instance_valid(demo.target) or _being_chased():
		offset += camera_pivot.basis.x * 1.34 + Vector3.UP * 0.63
	camera_pivot.position = camera_pivot.position.lerp(offset, 1.0 - exp(-8.0 * delta))
	RenderingServer.global_shader_parameter_set("traveler_focus",global_position+Vector3.UP*(1.45 if gliding else 1.))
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
			bar.add_theme_stylebox_override("fill", hud.style("f57650", 3))
			combat_health_bar.get_parent().add_child(bar)
			combat_health_bar.get_parent().move_child(bar, combat_health_bar.get_index() + 1)
			goblin_health_bars[id] = bar
		var bar := goblin_health_bars[id]
		bar.max_value = GoblinScript.MAX_HEALTH
		bar.value = goblin.health
		_position_combat_health_bar(bar, goblin.global_position + Vector3(0, 2.4, 0))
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
	if bar != combat_health_bar and combat_health_bar.visible and bar.get_rect().intersects(combat_health_bar.get_rect().grow(3)):
		bar.position.y = combat_health_bar.position.y - bar.size.y - 5
	bar.show()


func _exit_tree() -> void:
	for bar in goblin_health_bars.values():
		bar.queue_free()
	goblin_health_bars.clear()


var wing: MeshInstance3D
var gliding := false
var climbing := false
var vault_time := 0.
var summit := 0.
var wall_direction := Vector3.ZERO
var ground_speed := 0.0
var dash_view := 0.0
var jump_buffer := 0.0
var ledge_grace := 0.0
var hard_landing := 0.0
var brake := 0.0
var steer := 0.0
var throttle := 0.0


func _animate_model(delta: float) -> void:
	var animation := &"Idle"
	var speed_scale := 1.0
	var previous := model_animation.assigned_animation
	if demo.cast_animation_time > 0.0:
		animation = &"Cast"
	elif swimming:
		animation = &"Swim"
		speed_scale = 0.55 if ground_speed < 0.2 else 1.3
	elif vault_time > 0.:
		animation = &"Vault"
	elif climbing:
		if position.y > summit-1.1:
			animation = &"Vault"
		else:
			animation = &"Climb"
			speed_scale = 1.32
	elif gliding:
		animation = &"Glide"
	elif not is_on_floor():
		animation = &"Jump" if velocity.y > 0.0 else &"Fall"
		speed_scale = 1.1
	elif fishing:
		animation = &"Fish"
	elif chopping_tree or is_instance_valid(demo.mining):
		animation = &"Chop"
	elif combat_target:
		animation = &"Attack"
	elif hard_landing > 0.0:
		animation = &"Land"
		speed_scale = 1.38
	elif brake > 0.0:
		animation = &"Brake"
		speed_scale = 1.4
	elif ground_speed > 0.14:
		animation = &"Stroll" if ground_speed < 2.24 else &"Walk"
		if ground_speed > (6.34 if previous == &"Sprint" else 6.76):
			animation = &"Sprint"
		var duration := model_animation.get_animation(animation).length
		speed_scale = clampf(ground_speed * duration / STRIDES[animation], .57, 1.77)

	wing.visible = gliding
	if gliding:
		wing.rotation.z = lerpf(wing.rotation.z, -steer*.3,1.-exp(-7.*delta))
		wing.scale.x = lerpf(wing.scale.x,1.,1.-exp(-22.*delta))
	else:
		wing.scale.x = .16
	var figure: Node3D = $Model/Character
	var ease := 1.0 - exp(-15.0 * delta)
	figure.rotation.z = lerpf(figure.rotation.z, -steer * .21, ease)
	# Rotate around the hips, keeping the torso near the waterline as the
	# swimmer kicks back. The capsule stays upright for dock collisions.
	var pitch := -throttle*.083
	var hip_offset := Vector3.ZERO
	if swimming:
		pitch = .26+.41*smoothstep(.1,SWIM_SPEED,ground_speed)-velocity.y*.076
		hip_offset = Vector3(0,.724-.94*cos(pitch),-.94*sin(pitch))
	figure.rotation.x = lerpf(figure.rotation.x,pitch,ease)
	figure.position = figure.position.lerp(hip_offset,ease)
	model_animation.speed_scale = speed_scale
	if previous != animation:
		var phase := 0.0
		if STRIDES.has(previous) and STRIDES.has(animation):
			phase = model_animation.current_animation_position / model_animation.current_animation_length
		model_animation.play(animation, .055 if animation in [&"Land",&"Jump",&"Brake"] else .116)
		if phase > 0.0:
			model_animation.seek(phase*model_animation.current_animation_length)


func _climb(direction: Vector3, delta: float) -> bool:
	if vault_time > 0.:
		# Finish pulling above the lip before moving the capsule onto the top.
		vault_time = maxf(0.,vault_time-delta)
		velocity = wall_direction*3.85
		velocity.y = -2. if global_position.y > summit else 0.
	elif climbing:
		if not Input.is_action_pressed("jump") or direction.dot(wall_direction) < -.25:
			climbing = false
			velocity = -wall_direction*1.7
			return false
		velocity = wall_direction*.38 + Vector3.UP*2.12
		if global_position.y > summit-1.1:
			velocity = Vector3.UP*4.7
		if global_position.y >= summit+.035:
			vault_time = .27
			climbing = false
	elif Input.is_action_pressed("jump") and direction.length_squared() > .01 and not swimming:
		var start := global_position+Vector3.UP*.85
		var query := PhysicsRayQueryParameters3D.create(start,start+direction.normalized()*.64,1,[get_rid()])
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty() or not hit.collider.is_in_group("climbable"): return false
		wall_direction = -hit.normal
		summit = hit.collider.global_position.y+hit.collider.get_meta("summit")
		climbing = true
		gliding = false
		velocity = wall_direction*2.
	else:
		return false
	jump_buffer = 0.
	ledge_grace = 0.
	throttle = 0.
	steer = 0.
	ground_speed = 0.
	model.rotation.y = lerp_angle(model.rotation.y,atan2(wall_direction.x,wall_direction.z),1.-exp(-20.*delta))
	move_and_slide()
	return true


func _move_traveler(direction: Vector3, delta: float) -> void:
	if _climb(direction,delta): return
	var grounded := is_on_floor()
	var toggle_wing := false
	if grounded or swimming:
		gliding = false
	elif Input.is_action_just_pressed("jump") and velocity.y < 1.2 and ledge_grace <= 0.:
		# Preserve the buffered jump when a boot is about to touch down.
		var clear := not test_move(global_transform,Vector3.DOWN*.62)
		if gliding or (clear and not test_move(global_transform,Vector3.UP*1.2)):
			gliding = not gliding
			toggle_wing = true
	var speed := WALK_SPEED
	if swimming:
		speed = SWIM_SPEED
	elif gliding:
		speed = 7.65
		if direction.length_squared()<.01:
			direction = model.basis.z.normalized()*.68
	elif Input.is_action_pressed("stroll"):
		speed = STROLL_SPEED
	elif Input.is_action_pressed("sprint"):
		speed = SPRINT_SPEED
	var moving := direction.length_squared() > .001
	var horizontal := Vector2(velocity.x,velocity.z)
	var desired := Vector2(direction.x,direction.z)*speed
	var rate := ACCELERATION
	if not swimming:
		if not grounded:
			rate = 13.5 if moving else 5.0
		elif not moving:
			rate = 39.
		elif horizontal.dot(desired) < 0:
			rate = 54.
		elif horizontal.length() > 1.65:
			rate = 31.
	brake = maxf(0,brake-delta)
	hard_landing = maxf(0,hard_landing-delta)
	if moving or swimming or not grounded:
		brake = 0.
	elif ground_speed > 4.3 and brake == 0.:
		brake = .224
	if moving and hard_landing > 0.:
		hard_landing = minf(.085, hard_landing)
	horizontal = horizontal.move_toward(desired, rate*delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	steer = 0.
	if moving:
		var yaw := atan2(direction.x, direction.z)
		var turn := angle_difference(model.rotation.y, yaw)
		if grounded or gliding:
			steer = clampf(turn*1.55,-1.,1.) * smoothstep(1.,6.,ground_speed)
		model.rotation.y += turn * (1. - exp(-(19. if grounded else 11.) * delta))

	jump_buffer = .12 if Input.is_action_just_pressed("jump") else maxf(0.,jump_buffer-delta)
	if toggle_wing: jump_buffer = 0.
	if gliding:
		velocity.y = move_toward(velocity.y,-1.72,delta*54.)
	elif swimming:
		jump_buffer = 0.
		ledge_grace = 0.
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
		ledge_grace = .095 if grounded else maxf(0.,ledge_grace-delta)
		if jump_buffer > 0. and ledge_grace > 0.:
			velocity.y = JUMP_SPEED
			jump_buffer = 0.
			ledge_grace = 0.
			brake = 0.
			hard_landing = 0.
		elif not grounded:
			var gravity := 24. if velocity.y <= 0 else (19. if Input.is_action_pressed("jump") else 33.)
			velocity.y = maxf(-32.,velocity.y - gravity*delta)
	var impact := -velocity.y
	move_and_slide()
	if is_on_floor() or is_on_wall():
		gliding = false
	if not swimming and is_on_floor() and not grounded and impact > 4.:
		hard_landing = .095 if moving else .26
	# Use actual displacement, so pushing against a wall doesn't run in place.
	var travel := get_position_delta()
	var measured := Vector2(travel.x,travel.z).length()/delta
	throttle = clampf((measured-ground_speed)/(delta*26.),-1.,1.) if grounded and moving else 0.
	ground_speed = measured


func _add_key_action(action: StringName, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _input(event: InputEvent) -> void:
	# Handle Tab before Godot moves keyboard focus between HUD controls.
	if event is InputEventKey and event.keycode == KEY_TAB and not event.ctrl_pressed and not event.alt_pressed:
		if not bank_panel.visible and not shop_panel.visible:
			get_viewport().set_input_as_handled()
			if event.pressed and not event.echo:
				demo.cycle_target(event.shift_pressed)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		camera_pivot.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		spring_arm.rotation.x = clampf(
			spring_arm.rotation.x - event.relative.y * MOUSE_SENSITIVITY, -1.2, 0.8
		)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and not bank_panel.visible and not shop_panel.visible:
		match event.keycode:
			KEY_B:
				set_sidebar(not sidebar_closed)
				return
			KEY_J, KEY_K:
				set_sidebar(false)
				interface_tabs.current_tab = 2 if event.keycode == KEY_J else 5
				return
			KEY_F:
				if nearby_door:
					nearby_door.toggle()
					get_viewport().set_input_as_handled()
					return
			KEY_G:
				if nearby_worker:
					nearby_worker.buy_fish(self)
				return
	if event is InputEventKey and event.keycode == KEY_F and event.pressed and not event.echo and nearby_worker and not bank_panel.visible and not shop_panel.visible:
		nearby_worker.serve(self)
		get_viewport().set_input_as_handled()
	elif demo.handle_key(event):
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		if bank_panel.visible:
			_close_bank()
		elif shop_panel.visible:
			_close_shop()
		else:
			demo.clear_target()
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

	_move_traveler(direction, delta)
	# Cut away the shop shell instead of shortening the arm at the doorway.
	var indoors := false
	for hall in town.halls:
		var p: Vector3 = hall.to_local(global_position)
		if hall.contains_player(p):
			indoors = true
			break
	spring_arm.collision_mask = 0 if indoors else 5
	nearby_worker = null
	nearby_door = null
	if not bank_panel.visible and not shop_panel.visible:
		for door in get_tree().get_nodes_in_group("doorways"):
			if door.in_reach():
				nearby_door = door
				break
		var best := INF
		for hall in town.halls:
			var worker: HarborWorker = hall.worker
			var distance := global_position.distance_squared_to(worker.counter.global_position)
			if distance < best and worker.can_serve(self):
				nearby_worker = worker
				if nearby_door and nearby_door.to_local(global_position).z < -0.32:
					nearby_door = null
				best = distance
	status.text = "SWIMMING" if swimming else "ON LAND"


func _interact(screen_position: Vector2) -> void:
	tinderbox_selected = false
	selected_fish_slot = -1
	_update_skills_ui()
	var hit := _raycast_screen(screen_position)
	if not hit.is_empty() and hit.collider.has_meta("doorway"):
		hit.collider.get_meta("doorway").toggle()
	elif not hit.is_empty() and hit.collider.is_in_group("townsfolk"):
		var local = hit.collider
		if global_position.distance_to(local.global_position)<4.:
			_stop_action("%s   ·   %s" % [local.name,local.get_meta("greeting")])
		else:
			_stop_action("Walk closer to %s." % local.name)
	elif not hit.is_empty() and hit.collider is HarborWorker:
		hit.collider.serve(self)
	elif not hit.is_empty() and hit.collider == town.innkeeper.counter:
		town.innkeeper.serve(self)
	elif not hit.is_empty() and hit.collider == bank:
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
			_stop_action("The duke welcomes you to Sunwake Harbor.")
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
	var ignored: Array[RID] = [get_rid()]
	for hall in town.halls:
		for wall in hall.walls:
			if not wall.visible:
				for body in wall.get_children():
					if body is CollisionObject3D:
						ignored.append(body.get_rid())
	query.exclude = ignored
	query.collision_mask = 3 if spring_arm.collision_mask == 0 else 7
	query.collide_with_areas = true
	return get_world_3d().direct_space_state.intersect_ray(query)


func start_chopping(tree: TreeScript) -> void:
	if not _tree_in_range(tree):
		_stop_action("Move closer to the tree.")
	elif not inventory_slots.has("axe"):
		_stop_action("Axe required. Get one free at the general store.")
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
		message_label.text = "Chopping %s..." % tree.species


func _tree_in_range(tree: TreeScript) -> bool:
	return is_instance_valid(tree) and global_position.distance_to(tree.global_position) <= CHOP_RANGE


func _harvest_log() -> void:
	if not inventory_slots.has("axe"):
		_stop_action("You need an axe.")
		return
	if _free_slots() == 0:
		_stop_action("Inventory full. Bank or drop your logs.")
		return
	if not chopping_tree.harvest():
		_stop_action("The tree has been depleted.")
		return
	_add_items(chopping_tree.log_item, 1)
	woodcutting_xp += chopping_tree.wood_xp
	_update_skills_ui()
	_save_progress()
	if chopping_tree.logs_remaining <= 0:
		_stop_action("The tree has been depleted. It will regrow.")
	elif _free_slots() == 0:
		_stop_action("Inventory full. Bank or drop your logs.")
	else:
		chop_time = CHOP_INTERVAL
		message_label.text = "Gathered %s." % Items.label(chopping_tree.log_item)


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
			var max_damage := melee_damage()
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
	if demo.ward_time > 0:
		demo.ward_time = 0
		message_label.text = "Tide Ward absorbs the blow."
		return
	var hit_chance := maxf(0.7 - 0.01 * (_level_for_xp(defence_xp) - 1 + protection()), 0.25)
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
		demo.clear_target()
		climbing = false
		gliding = false
		vault_time = 0.
		jump_buffer = 0.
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


func _can_fish(spot: Area3D) -> bool:
	var species: String = spot.get_meta("species")
	var recipe: Dictionary = Items.CATCH[species]
	for item in [recipe.tool,recipe.supply]:
		if item != "" and not inventory_slots.has(item):
			_stop_action("%s requires %s from the general store." % [species.capitalize(), Items.label(item)])
			return false
	if _free_slots() == 0 and recipe.supply == "":
		_stop_action("Inventory full. Bank your items.")
		return false
	return true


func _start_fishing(spot: Area3D = null) -> void:
	if spot == null:
		spot = fishing_spot
	if global_position.distance_to(spot.global_position) > FISHING_RANGE:
		_stop_action("Move closer to the fishing spot.")
	elif swimming or not is_on_floor():
		_stop_action("Stand on the shore to fish.")
	elif _can_fish(spot):
		chopping_tree = null
		combat_target = null
		demo.mining = null
		fishing = true
		active_fishing_spot = spot
		var toward := spot.global_position - global_position
		model.rotation.y = atan2(toward.x, toward.z)
		fish_time = _fishing_interval()
		message_label.text = "Fishing for %s..." % spot.get_meta("species")


func _fishing_interval() -> float:
	var net: bool = active_fishing_spot.get_meta("species") == "shrimp" if fishing else inventory_slots.has("fishing_net")
	var base := NET_FISHING_INTERVAL if net else FISHING_INTERVAL
	return base * maxf(0.65, 1.0 - 0.025 * (_level_for_xp(fishing_xp) - 1))


func _catch_fish() -> void:
	if not fishing or not is_instance_valid(active_fishing_spot) or not _can_fish(active_fishing_spot):
		return
	var species: String = active_fishing_spot.get_meta("species")
	var recipe: Dictionary = Items.CATCH[species]
	if recipe.supply != "":
		# Each catch replaces exactly one bait or feather, even with a full bag.
		inventory_slots[inventory_slots.find(recipe.supply)] = recipe.raw
	else:
		_add_items(recipe.raw, 1)
	fishing_xp += recipe.xp
	_update_skills_ui()
	_save_progress()
	if recipe.supply != "" and not inventory_slots.has(recipe.supply):
		_stop_action("Caught %s. Out of %s." % [species, recipe.supply])
	elif _can_fish(active_fishing_spot):
		fish_time = _fishing_interval()
		message_label.text = "Caught %s. Fishing..." % species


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
	inventory_label.text = "Inventory: %d / %d  |  %d coins" % [INVENTORY_CAPACITY - _free_slots(), INVENTORY_CAPACITY, coins]
	drop_button.disabled = logs == 0 or bank_panel.visible or shop_panel.visible
	bank_label.text = "Select a stack to withdraw   ·   %d free bag slots" % _free_slots()
	deposit_button.disabled = _free_slots() == MAX_LOGS
	withdraw_button.disabled = bank_logs == 0 or _free_slots() == 0
	withdraw_raw_button.disabled = bank_raw_fish == 0 or _free_slots() == 0
	withdraw_cooked_button.disabled = bank_cooked_fish == 0 or _free_slots() == 0
	withdraw_coins_button.disabled = bank_coins == 0 or (coins == 0 and _free_slots() == 0)
	withdraw_sword_button.disabled = bank_swords == 0 or _free_slots() == 0
	withdraw_net_button.disabled = bank_nets == 0 or _free_slots() == 0
	combat_weapon_label.text = "%s  |  Damage: %d" % [Items.label(equipped_weapon) if equipped_weapon else "Unarmed", melee_damage()]
	shop_balance.text = "Coins: %d" % coins
	for index in inventory_buttons.size():
		var button := inventory_buttons[index]
		var item := inventory_slots[index]
		button.set_coin_amount(coins if item == "coins" else 0)
		button.toggle_mode = item == "tinderbox" or item in Items.COOKED
		if button.toggle_mode:
			button.button_pressed = tinderbox_selected if item == "tinderbox" else selected_fish_slot == index
		if item != "coins":
			button.icon = demo.Icons.get_icon(item)
		match item:
			"": button.tooltip_text = "Empty slot"
			"coins": button.tooltip_text = "%d coins" % coins
			"tinderbox": button.tooltip_text = "Tinderbox  ·  select, then click a log"
			_:
				button.tooltip_text = Items.label(item)
				if item in Items.COOKED:
					button.tooltip_text += "  ·  select, then click a fire"
				elif item in Items.HEAL:
					button.tooltip_text += "  ·  heal %d or sell at the inn" % Items.HEAL[item]
				elif Items.slot(item):
					button.tooltip_text += "  ·  click to equip"
				elif item in Items.USE:
					button.tooltip_text += "  ·  " + Items.USE[item]
				if item in demo.RUNES:
					button.coin_count.show()
					button.coin_count.text = InventorySlot.format_amount(demo.runes[item])
					button.tooltip_text = "%d %s" % [demo.runes[item], item.replace("_", " ")]
		button.disabled = bank_panel.visible or shop_panel.visible
	demo.update_ui()
	hud.refresh()


func _create_inventory_slots() -> void:
	for index in INVENTORY_CAPACITY:
		var button := InventorySlot.new()
		button.inventory = self
		button.slot_index = index
		button.custom_minimum_size = Vector2(57, 32)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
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
	elif inventory_slots[index] in Items.LOGS:
		if tinderbox_selected:
			tinderbox_selected = false
			_light_fire(index)
		else:
			message_label.text = "Select the tinderbox, then a log."
	elif inventory_slots[index] in Items.COOKED:
		tinderbox_selected = false
		selected_fish_slot = -1 if selected_fish_slot == index else index
		message_label.text = "Click a nearby fire, or click the fish again to cancel." if selected_fish_slot >= 0 else "Fish deselected."
	elif inventory_slots[index] in Items.HEAL:
		if tinderbox_selected or selected_fish_slot >= 0:
			message_label.text = "Deselect the item before eating."
		else:
			_eat_fish(index)
	elif Items.slot(inventory_slots[index]) != "":
		if tinderbox_selected or selected_fish_slot >= 0:
			message_label.text = "Deselect the item before equipping."
		else:
			_equip_item(index)
	elif inventory_slots[index] in Items.USE:
		message_label.text = Items.USE[inventory_slots[index]]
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
	if index < 0 or index >= INVENTORY_CAPACITY or inventory_slots[index] not in Items.HEAL:
		push_error("Cannot eat without a cooked fish.")
		return
	var healed := mini(Items.HEAL[inventory_slots[index]], _max_health() - health)
	health += healed
	inventory_slots[index] = ""
	message_label.text = "You eat the fish and recover %d health." % healed
	_update_skills_ui()
	_save_progress()


func melee_damage() -> int:
	return PLAYER_DAMAGE + (SWORD_DAMAGE - PLAYER_DAMAGE) * Items.rank(equipped_weapon)


func protection() -> int:
	var bonus := 0
	for item in armor.values():
		bonus += Items.rank(item) * 2
	return bonus


func worn(part: String) -> String:
	return equipped_weapon if part == "sword" else armor[part]


func _swap_gear(part: String, index: int) -> void:
	var next := inventory_slots[index]
	inventory_slots[index] = worn(part)
	if part == "sword":
		equipped_weapon = next
	else:
		armor[part] = next
	message_label.text = "Equipped %s." % Items.label(next) if next else "Removed %s." % Items.label(inventory_slots[index])
	_update_skills_ui()
	_save_progress()


func _equip_item(index: int) -> void:
	var part := Items.slot(inventory_slots[index])
	if part == "" or bank_panel.visible or shop_panel.visible:
		return
	if worn(part) == inventory_slots[index]:
		message_label.text = "Already equipped."
		return
	_swap_gear(part,index)


func _unequip_weapon(part := "sword") -> void:
	if bank_panel.visible or shop_panel.visible or worn(part) == "":
		return
	if _free_slots() == 0:
		message_label.text = "Free an inventory slot to unequip this item."
		return
	_swap_gear(part,inventory_slots.find(""))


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
			if item in Items.LOGS:
				logs += 1
			amount -= 1
	assert(amount == 0, "Not enough inventory slots for items")


func _remove_all_logs() -> void:
	for index in inventory_slots.size():
		if inventory_slots[index] in Items.LOGS:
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
		for item in Items.LOGS:
			slot = inventory_slots.find(item)
			if slot >= 0:
				break
	if slot < 0 or slot >= INVENTORY_CAPACITY or inventory_slots[slot] not in Items.LOGS:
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
	elif selected_fish_slot < 0 or inventory_slots[selected_fish_slot] not in Items.COOKED:
		message_label.text = "Select a raw fish first."
	elif global_position.distance_to(fire.global_position) > FISHING_RANGE:
		message_label.text = "Move closer to the fire."
	elif swimming or not is_on_floor():
		message_label.text = "Stand on dry ground to cook."
	else:
		inventory_slots[selected_fish_slot] = Items.COOKED[inventory_slots[selected_fish_slot]]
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
	return town.halls[HarborWorker.Trade.BANK].worker.can_serve(self)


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
	hud.open_window(bank_panel)
	_update_skills_ui()


func _close_bank() -> void:
	hud.close_window(bank_panel)
	_update_skills_ui()
	message_label.text = "Bank closed."


func _deposit_logs() -> void:
	if not bank_panel.visible or not _bank_in_range() or _free_slots() == MAX_LOGS:
		return
	var ash_count := inventory_slots.count("log")
	var raw_count := inventory_slots.count("raw_fish")
	var cooked_count := inventory_slots.count("cooked_fish")
	var sword_count := inventory_slots.count("bronze_sword")
	var net_count := inventory_slots.count("fishing_net")
	if bank_logs > 9223372036854775807 - ash_count or bank_raw_fish > 9223372036854775807 - raw_count or bank_cooked_fish > 9223372036854775807 - cooked_count or bank_coins > 9223372036854775807 - coins or bank_swords > 9223372036854775807 - sword_count or bank_nets > 9223372036854775807 - net_count or not demo.can_deposit():
		message_label.text = "Bank cannot hold more items."
		return
	bank_logs += ash_count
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
	var role := HarborWorker.Trade.RUNES if target == magic_shop else HarborWorker.Trade.SUPPLIES
	return town.halls[role].worker.can_serve(self)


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
	hud.show_stock("Supplies" if target == shop else "Magic")
	tinderbox_selected = false
	selected_fish_slot = -1
	hud.open_window(shop_panel)
	_update_skills_ui()


func _close_shop() -> void:
	hud.close_window(shop_panel)
	active_shop = null
	_update_skills_ui()
	message_label.text = "Shop closed."


func _buy_item(item: String, price: int) -> void:
	if not shop_panel.visible or not _shop_in_range():
		return
	if active_shop != shop:
		message_label.text = "That item is sold at the general store."
		return
	if price < 0 or price != Items.price(item):
		push_error("Invalid shop item or price.")
		return
	if price == 0 and (inventory_slots.has(item) or demo.bank_items[item] > 0):
		message_label.text = "Check your bag or bank. You already own this tool."
		return
	if coins < price:
		message_label.text = "Not enough coins."
		return
	if _free_slots() == 0 and (coins != price or price == 0):
		message_label.text = "Free an inventory slot before buying."
		return
	coins -= price
	if price > 0 and coins == 0:
		inventory_slots[inventory_slots.find("coins")] = ""
	_add_items(item, 1)
	message_label.text = "Received %s." % Items.label(item)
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
	var saved_armor = config.get_value("progress", "armor", armor)
	if typeof(saved_armor) != TYPE_DICTIONARY or saved_armor.size() != armor.size():
		_block_saving("Save contains invalid armor.")
		return
	for part in armor:
		var item = saved_armor.get(part)
		if typeof(item) != TYPE_STRING or (item != "" and Items.slot(item) != part):
			_block_saving("Save contains invalid armor.")
			return
	var saved_weapon = config.get_value("progress", "equipped_weapon", "")
	if typeof(saved_logs) != TYPE_INT or typeof(saved_bank) != TYPE_INT or typeof(saved_xp) != TYPE_INT or typeof(saved_firemaking) != TYPE_INT or typeof(saved_fishing) != TYPE_INT or typeof(saved_cooking) != TYPE_INT or typeof(saved_bank_raw) != TYPE_INT or typeof(saved_bank_cooked) != TYPE_INT or typeof(saved_health) != TYPE_INT or typeof(saved_hitpoints_xp) != TYPE_INT or typeof(saved_hitpoints_remainder) != TYPE_INT or typeof(saved_attack) != TYPE_INT or typeof(saved_defence) != TYPE_INT or typeof(saved_coins) != TYPE_INT or typeof(saved_bank_coins) != TYPE_INT or typeof(saved_bank_swords) != TYPE_INT or typeof(saved_bank_nets) != TYPE_INT or typeof(saved_weapon) != TYPE_STRING:
		_block_saving("Save is invalid; progress was not loaded.")
		return
	if saved_logs < 0 or saved_logs > INVENTORY_CAPACITY or saved_bank < 0 or saved_xp < 0 or saved_firemaking < 0 or saved_fishing < 0 or saved_cooking < 0 or saved_bank_raw < 0 or saved_bank_cooked < 0 or saved_hitpoints_xp < STARTING_HITPOINTS_XP or saved_hitpoints_xp > MAX_HITPOINTS_XP or saved_hitpoints_remainder < 0 or saved_hitpoints_remainder > 2 or (saved_hitpoints_xp == MAX_HITPOINTS_XP and saved_hitpoints_remainder != 0) or saved_health < 1 or saved_health > _level_for_xp(saved_hitpoints_xp) or saved_attack < 0 or saved_defence < 0 or saved_coins < 0 or saved_bank_coins < 0 or saved_bank_swords < 0 or saved_bank_nets < 0 or (saved_weapon != "" and Items.slot(saved_weapon) != "sword"):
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
		if saved_slots.count("tinderbox") != 1 or saved_slots.count("log") + saved_slots.count("oak_log") + saved_slots.count("willow_log") != saved_logs or saved_slots.count("coins") != coin_slots or valid_slot_count != INVENTORY_CAPACITY:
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
	armor = saved_armor.duplicate()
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
	config.set_value("progress", "armor", armor)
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
