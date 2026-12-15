extends Node3D

@onready var landmarks: Node3D = $"../Landmarks"


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 246810
	_create_horizon()
	_create_trees(random)
	_create_boulders()
	_scatter_plants(random)


func _create_horizon() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	for data in [
		[Vector3(-38, -5, 68), Vector3(21, 12, 12), Color(0.32, 0.46, 0.39)],
		[Vector3(-12, -6, 74), Vector3(24, 15, 13), Color(0.37, 0.50, 0.40)],
		[Vector3(17, -5, 68), Vector3(21, 11, 12), Color(0.34, 0.48, 0.42)],
	]:
		var material := StandardMaterial3D.new()
		material.albedo_color = data[2]
		material.roughness = 1.0
		var hill := MeshInstance3D.new()
		hill.mesh = mesh
		hill.material_override = material
		hill.position = data[0]
		hill.scale = data[1]
		add_child(hill)


func _create_trees(random: RandomNumberGenerator) -> void:
	var source: StaticBody3D = $"../Tree"
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.45
	crown_mesh.height = 2.9
	crown_mesh.radial_segments = 16
	crown_mesh.rings = 8
	var colors := [Color(0.20, 0.43, 0.21), Color(0.26, 0.48, 0.23), Color(0.31, 0.51, 0.25), Color(0.22, 0.40, 0.26)]
	var materials: Array[StandardMaterial3D] = []
	for color in colors:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		materials.append(material)
	for point in [
		Vector2(-14.6, 13.1), Vector2(-24, 20), Vector2(-20, 26),
		Vector2(-24, 32), Vector2(-21, 38), Vector2(-24, 44),
		Vector2(-21, 50), Vector2(-23, 56), Vector2(-2, 15),
		Vector2(-2, 22), Vector2(-2, 30), Vector2(-2, 37), Vector2(-1, 44),
	]:
		var tree := source.duplicate() as StaticBody3D
		tree.position = Vector3(point.x, landmarks.southern_height(point.x, point.y), point.y)
		tree.rotation.y = random.randf_range(0.0, TAU)
		var foliage := tree.get_node("Foliage") as MeshInstance3D
		foliage.scale = Vector3.ONE * random.randf_range(0.9, 1.15)
		var material := materials[random.randi_range(0, materials.size() - 1)]
		foliage.mesh = crown_mesh
		foliage.material_override = material
		for child in foliage.get_children():
			if child is MeshInstance3D and child.name != "LeafSprays":
				child.mesh = crown_mesh
				child.material_override = material
		add_child(tree)


func _create_boulders() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.48, 0.51, 0.43)
	material.roughness = 1.0
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 11
	mesh.rings = 6
	mesh.material = material
	for data in [
		[Vector2(-17.5, 16), Vector3(1.0, 0.65, 0.8)],
		[Vector2(-5.0, 20), Vector3(0.8, 0.55, 1.0)],
		[Vector2(-18.5, 29), Vector3(1.1, 0.7, 0.8)],
		[Vector2(-3.5, 33), Vector3(0.8, 0.5, 0.9)],
		[Vector2(-19.0, 39), Vector3(1.0, 0.6, 0.9)],
		[Vector2(-4.0, 44), Vector3(0.75, 0.5, 0.65)],
	]:
		var point: Vector2 = data[0]
		var rock_size: Vector3 = data[1]
		var body := StaticBody3D.new()
		body.position = Vector3(point.x, landmarks.southern_height(point.x, point.y), point.y)
		add_child(body)
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = minf(rock_size.x, rock_size.z) * 0.75
		collision.shape = shape
		collision.position.y = rock_size.y * 0.55
		body.add_child(collision)
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.position.y = rock_size.y * 0.5
		instance.scale = rock_size
		body.add_child(instance)


func _scatter_plants(random: RandomNumberGenerator) -> void:
	var grass := SurfaceTool.new()
	grass.begin(Mesh.PRIMITIVE_TRIANGLES)
	for angle in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var side := Vector3(cos(angle), 0, sin(angle)) * 0.045
		for vertex in [-side, side, Vector3(0.04 * cos(angle), 0.34, 0.04 * sin(angle))]:
			grass.add_vertex(vertex)
	_add_plant_field(grass.commit(), 700, random, [Color(0.26, 0.45, 0.18), Color(0.34, 0.51, 0.22), Color(0.38, 0.52, 0.23)])

	var flowers := SurfaceTool.new()
	flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(0, 0.22, 0)
	for index in range(8):
		var angle := TAU * index / 8.0
		var next := TAU * (index + 1) / 8.0
		var radius := 0.13 if index % 2 == 0 else 0.065
		var next_radius := 0.13 if (index + 1) % 2 == 0 else 0.065
		for vertex in [center, center + Vector3(cos(angle) * radius, 0, sin(angle) * radius), center + Vector3(cos(next) * next_radius, 0, sin(next) * next_radius)]:
			flowers.add_vertex(vertex)
	_add_plant_field(flowers.commit(), 140, random, [Color(0.98, 0.83, 0.50), Color(0.98, 0.76, 0.70), Color(0.85, 0.86, 0.98), Color(0.98, 0.94, 0.78)])


func _add_plant_field(mesh: ArrayMesh, count: int, random: RandomNumberGenerator, colors: Array) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.surface_set_material(0, material)
	var plants := MultiMesh.new()
	plants.transform_format = MultiMesh.TRANSFORM_3D
	plants.use_colors = true
	plants.mesh = mesh
	plants.instance_count = count
	for index in count:
		var point := Vector2(random.randf_range(-25.5, 1.5), random.randf_range(12.5, 48.0))
		while _near_trail(point):
			point = Vector2(random.randf_range(-25.5, 1.5), random.randf_range(12.5, 48.0))
		var size := random.randf_range(0.7, 1.3)
		var basis := Basis(Vector3.UP, random.randf_range(0, TAU)).scaled(Vector3.ONE * size)
		plants.set_instance_transform(index, Transform3D(basis, Vector3(point.x, landmarks.southern_height(point.x, point.y) + 0.02, point.y)))
		plants.set_instance_color(index, colors[random.randi_range(0, colors.size() - 1)])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = plants
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _near_trail(point: Vector2) -> bool:
	var path: Array = landmarks.CAVE_TRAIL
	for index in range(path.size() - 1):
		var closest := Geometry2D.get_closest_point_to_segment(point, path[index], path[index + 1])
		if point.distance_to(closest) < 1.8:
			return true
	return false
