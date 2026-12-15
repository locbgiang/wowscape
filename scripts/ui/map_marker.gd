extends Control

@onready var player: CharacterBody3D = get_node("../../../../../../Player")


func _process(_delta: float) -> void:
	rotation = -player.camera_pivot.rotation.y


func _draw() -> void:
	draw_set_transform(size * 0.5)
	draw_circle(Vector2.ZERO, 7.0, Color("133042"), true, -1, true)
	draw_arc(Vector2.ZERO, 7.0, 0.0, TAU, 32, Color("fff4d9"), 1.4, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, -9), Vector2(5, 5), Vector2(0, 3), Vector2(-5, 5)
	]), Color("ffca57"))
