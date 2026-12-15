extends Node3D


func _ready() -> void:
	_add_planks($Deck, 7.0, 2.3, 0.105)
	_add_planks($Ramp, 3.2, 2.3, 0.095)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.18, 0.09)
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.18, 0.19, 0.17)
	_add_barrel(Vector3(0.4, 0.0, 1.8), wood, iron)
	_add_barrel(Vector3(-0.2, 0.0, 1.85), wood, iron)


func _add_planks(parent: Node3D, length: float, width: float, y: float) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	var plank := BoxMesh.new()
	plank.size = Vector3(0.27, 0.025, width)
	plank.material = material
	var planks := MultiMesh.new()
	planks.transform_format = MultiMesh.TRANSFORM_3D
	planks.use_colors = true
	planks.mesh = plank
	planks.instance_count = floori(length / 0.29)
	for index in range(planks.instance_count):
		var x := -length / 2.0 + 0.15 + index * 0.29
		planks.set_instance_transform(index, Transform3D(Basis.IDENTITY, Vector3(x, y, 0)))
		var shade := float((index * 7) % 5) * 0.015
		planks.set_instance_color(index, Color(0.36 + shade, 0.23 + shade, 0.12 + shade))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = planks
	parent.add_child(instance)


func _add_barrel(position: Vector3, wood: Material, iron: Material) -> void:
	var barrel := Node3D.new()
	barrel.position = position
	add_child(barrel)
	for part in [[0.38, 0.28, 0.76, wood], [0.15, 0.295, 0.055, iron], [0.6, 0.295, 0.055, iron]]:
		var mesh := CylinderMesh.new()
		mesh.top_radius = part[1]
		mesh.bottom_radius = part[1]
		mesh.height = part[2]
		mesh.radial_segments = 12
		mesh.material = part[3]
		var instance := MeshInstance3D.new()
		instance.position.y = part[0]
		instance.mesh = mesh
		barrel.add_child(instance)
