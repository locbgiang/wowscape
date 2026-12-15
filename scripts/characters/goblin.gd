extends CharacterBody3D

const MAX_HEALTH := 15
const RESPAWN_SECONDS := 8.0
const CHASE_SPEED := 2.4
const ATTACK_RANGE := 1.8
const LEASH_RANGE := 12.0
const ATTACK_INTERVAL := 2.4

var health := MAX_HEALTH
var respawn_time := 0.0
var target: CharacterBody3D
var attack_time := 0.0
var returning := false

@onready var appearance: Node3D = $Appearance
@onready var model: Node3D = $Appearance/Model
@onready var marker: MeshInstance3D = $DefeatedMarker
@onready var label: Label3D = $Label
@onready var collision: CollisionShape3D = $Collision
@onready var home: Vector3 = global_position


var root_time := 0.0


func _ready() -> void:
	_update_display()


func _physics_process(delta: float) -> void:
	if health <= 0:
		respawn_time -= delta
		if respawn_time <= 0.0:
			reset_health()
		return
	if is_instance_valid(target):
		var from_home := target.global_position - home
		from_home.y = 0.0
		if from_home.length() > LEASH_RANGE:
			target = null
			returning = true
			health = MAX_HEALTH
			_update_display()
		else:
			var toward := target.global_position - global_position
			toward.y = 0.0
			if toward.length() <= ATTACK_RANGE and absf(target.global_position.y - global_position.y) < 1.5:
				velocity.x = 0.0
				velocity.z = 0.0
				attack_time -= delta
				if attack_time <= 0.0:
					attack_time = ATTACK_INTERVAL
					target.receive_goblin_attack(self)
			else:
				_move_toward(toward)
	elif returning:
		var toward := home - global_position
		toward.y = 0.0
		if toward.length() < 0.1:
			returning = false
			velocity.x = 0.0
			velocity.z = 0.0
		else:
			_move_toward(toward)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	if root_time > 0:
		root_time -= delta
		velocity.x = 0
		velocity.z = 0
	velocity.y += get_gravity().y * delta
	move_and_slide()
	global_position.x = minf(global_position.x, 1.4)


func _move_toward(direction: Vector3) -> void:
	var horizontal := direction.normalized() * CHASE_SPEED
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if global_position.x >= 1.4 and velocity.x > 0.0:
		velocity.x = 0.0
	if direction.length_squared() > 0.01:
		appearance.rotation.y = atan2(direction.x, direction.z)


func engage(player: CharacterBody3D) -> void:
	if health <= 0:
		return
	if target != player:
		target = player
		attack_time = 1.2
	returning = false


func take_damage(amount: int) -> int:
	assert(amount > 0, "Damage must be positive")
	if health <= 0:
		return 0
	var damage := mini(amount, health)
	health -= damage
	var number := Label3D.new()
	number.text = "−%d" % damage
	number.modulate = Color("ffde75")
	number.outline_size = 10
	number.font_size = 64
	number.pixel_size = 0.009
	number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	number.no_depth_test = true
	get_parent().add_child(number)
	number.global_position = global_position + Vector3.UP * 2.95
	var float_up := number.create_tween()
	float_up.tween_property(number, "position:y", number.position.y+0.6, 0.58).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	float_up.parallel().tween_property(number, "modulate:a", 0.0, 0.23).set_delay(0.35)
	float_up.tween_callback(number.queue_free)
	if health == 0:
		respawn_time = RESPAWN_SECONDS
		target = null
		returning = false
		velocity = Vector3.ZERO
		collision.set_deferred("disabled", true)
	_update_display()
	return damage


func reset_health() -> void:
	root_time = 0
	health = MAX_HEALTH
	respawn_time = 0.0
	target = null
	returning = false
	velocity = Vector3.ZERO
	global_position = home
	collision.set_deferred("disabled", false)
	_update_display()


func _update_display() -> void:
	appearance.visible = health > 0
	marker.visible = health == 0
	label.text = "GOBLIN  %d / %d" % [health, MAX_HEALTH] if health > 0 else "GOBLIN DEFEATED"
