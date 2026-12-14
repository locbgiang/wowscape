extends Node3D

const LIFETIME := 30.0
var time_left := LIFETIME


func _process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
