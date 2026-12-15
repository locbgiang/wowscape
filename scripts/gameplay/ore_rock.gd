extends StaticBody3D

@export_enum("copper_ore", "tin_ore") var ore := "copper_ore"
const RESPAWN_SECONDS := 8.0
var respawn_time := 0.0
var available := true
var seams := Node3D.new()

@onready var mesh: MeshInstance3D = $Mesh
@onready var label: Label3D = $Label


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.65, 0.31, 0.16) if ore == "copper_ore" else Color(0.64, 0.70, 0.70)
	var basalt := StandardMaterial3D.new()
	basalt.albedo_color = Color("464450")
	mesh.material_override = basalt
	add_child(seams)
	material.emission_enabled = true
	material.emission = Color("ff6e31") if ore == "copper_ore" else Color("79bbef")
	material.emission_energy_multiplier = 0.38
	for i in 11:
		var shard := MeshInstance3D.new()
		var prism := CylinderMesh.new()
		prism.top_radius = 0.095
		prism.bottom_radius = 0.19
		prism.height = 0.37+sin(i*5.1)*0.1
		prism.radial_segments = 5
		prism.material = material
		shard.mesh = prism
		var a := i*2.4
		var r := 0.23+i*0.055
		shard.position = Vector3(cos(a)*r,1.04-r*r*0.66,sin(a)*r*0.8)
		shard.rotation = Vector3(0,-a,-r)
		seams.add_child(shard)
	label.text = "COPPER" if ore == "copper_ore" else "TIN"


func _physics_process(delta: float) -> void:
	if available:
		return
	respawn_time -= delta
	if respawn_time <= 0.0:
		available = true
		mesh.transparency = 0.0
		seams.show()
		label.text = "COPPER" if ore == "copper_ore" else "TIN"


func harvest() -> bool:
	if not available:
		return false
	available = false
	respawn_time = RESPAWN_SECONDS
	mesh.transparency = 0.7
	seams.hide()
	label.text = "DEPLETED"
	return true
