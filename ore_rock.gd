extends StaticBody3D

@export_enum("copper_ore", "tin_ore") var ore := "copper_ore"
const RESPAWN_SECONDS := 8.0
var respawn_time := 0.0
var available := true

@onready var mesh: MeshInstance3D = $Mesh
@onready var label: Label3D = $Label


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.65, 0.31, 0.16) if ore == "copper_ore" else Color(0.64, 0.70, 0.70)
	mesh.material_override = material
	label.text = "COPPER" if ore == "copper_ore" else "TIN"


func _physics_process(delta: float) -> void:
	if available:
		return
	respawn_time -= delta
	if respawn_time <= 0.0:
		available = true
		mesh.transparency = 0.0
		label.text = "COPPER" if ore == "copper_ore" else "TIN"


func harvest() -> bool:
	if not available:
		return false
	available = false
	respawn_time = RESPAWN_SECONDS
	mesh.transparency = 0.7
	label.text = "DEPLETED"
	return true
