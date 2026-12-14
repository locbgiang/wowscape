extends StaticBody3D

signal depleted
signal respawned

const LOGS_PER_TREE := 4
const RESPAWN_SECONDS := 8.0

var logs_remaining := LOGS_PER_TREE
var respawn_time := 0.0

@onready var foliage: MeshInstance3D = $Foliage
@onready var trunk: MeshInstance3D = $Trunk
@onready var stump: MeshInstance3D = $Stump
@onready var trunk_collision: CollisionShape3D = $Collision


func _physics_process(delta: float) -> void:
	if logs_remaining > 0:
		return
	respawn_time -= delta
	if respawn_time <= 0.0:
		logs_remaining = LOGS_PER_TREE
		trunk.show()
		foliage.show()
		stump.hide()
		trunk_collision.set_deferred("disabled", false)
		respawned.emit()


func harvest() -> bool:
	if logs_remaining <= 0:
		return false
	logs_remaining -= 1
	if logs_remaining == 0:
		trunk.hide()
		foliage.hide()
		stump.show()
		trunk_collision.set_deferred("disabled", true)
		respawn_time = RESPAWN_SECONDS
		depleted.emit()
	return true
