extends StaticBody3D

const WALL_COLOR := Color(0.73, 0.66, 0.48)
const WOOD_COLOR := Color(0.24, 0.14, 0.08)


func _ready() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = WOOD_COLOR
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.39, 0.37, 0.31)
	var plaster := StandardMaterial3D.new()
	plaster.albedo_color = WALL_COLOR
	plaster.cull_mode = BaseMaterial3D.CULL_DISABLED
	var glass_frame := StandardMaterial3D.new()
	glass_frame.albedo_color = Color(0.16, 0.11, 0.07)

	_add_box(self, Vector3(0, 0.14, 0), Vector3(3.55, 0.28, 3.95), stone)
	for z in [-1.93, 1.93]:
		_add_gable(z, plaster)
		_add_box(self, Vector3(0, 2.4, z), Vector3(3.5, 0.14, 0.16), wood)
		for x in [-1.66, 1.66]:
			_add_box(self, Vector3(x, 1.3, z), Vector3(0.16, 2.2, 0.16), wood)
	for x in [-1.72, 1.72]:
		_add_box(self, Vector3(x, 2.1, 0), Vector3(0.16, 0.14, 3.8), wood)
		for z in [-1.35, 0.0, 1.35]:
			_add_box(self, Vector3(x, 1.25, z), Vector3(0.16, 2.1, 0.15), wood)
	for x in [-1.12, 1.12]:
		_add_box(self, Vector3(x, 1.35, 2.01), Vector3(0.07, 0.72, 0.06), glass_frame)
		_add_box(self, Vector3(x, 1.35, 2.01), Vector3(0.72, 0.07, 0.06), glass_frame)
		for side in [-1, 1]:
			_add_box(self, Vector3(x + side * 0.45, 1.35, 1.98), Vector3(0.2, 0.75, 0.08), wood)
	_add_box(self, Vector3(0, 1.68, 1.99), Vector3(0.95, 0.12, 0.16), wood)
	_add_box(self, Vector3(0.28, 0.83, 2.0), Vector3(0.07, 0.07, 0.05), stone)
	_add_box(self, Vector3(-1.0, 3.05, -0.85), Vector3(0.43, 1.25, 0.45), stone)
	_add_shingles($RoofLeft)
	_add_shingles($RoofRight)


func _add_box(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = box
	instance.position = position
	parent.add_child(instance)


func _add_gable(z: float, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_normal(Vector3.FORWARD)
	surface.add_vertex(Vector3(-1.68, 2.39, z))
	surface.add_vertex(Vector3(1.68, 2.39, z))
	surface.add_vertex(Vector3(0, 3.3, z))
	var instance := MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.material_override = material
	add_child(instance)


func _add_shingles(roof: MeshInstance3D) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	var tile := BoxMesh.new()
	tile.size = Vector3(0.28, 0.035, 0.49)
	tile.material = material
	var tiles := MultiMesh.new()
	tiles.transform_format = MultiMesh.TRANSFORM_3D
	tiles.use_colors = true
	tiles.mesh = tile
	tiles.instance_count = 64
	for row in range(8):
		for column in range(8):
			var index := row * 8 + column
			tiles.set_instance_transform(index, Transform3D(Basis.IDENTITY, Vector3(-0.96 + row * 0.275, 0.105, -1.8 + column * 0.51)))
			var shade := float((row * 7 + column * 11) % 5) * 0.018
			tiles.set_instance_color(index, Color(0.40 + shade, 0.16 + shade * 0.6, 0.11 + shade * 0.4))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = tiles
	roof.add_child(instance)
