extends Node3D

var cave_roof: Node3D
var cave_entrance: Node3D
var cave: Node3D
var castle_roof: MeshInstance3D
var castle: Node3D
const CAVE_TRAIL := [
	Vector2(-8, -1), Vector2(-8, 7), Vector2(-11, 15),
	Vector2(-13, 22), Vector2(-9, 29), Vector2(-8, 36),
	Vector2(-10, 43), Vector2(-9, 50),
]
@onready var player: Node3D = $"../Player"


func _ready() -> void:
	var stone := _material(Color(0.45, 0.46, 0.41))
	var dark_stone := _material(Color(0.21, 0.24, 0.21))
	var wood := _material(Color(0.25, 0.15, 0.08))
	var roof := _material(Color(0.34, 0.20, 0.16))
	var gold := _material(Color(0.8, 0.58, 0.18))
	var blue := _material(Color(0.13, 0.30, 0.40))
	var grass: Material = $"../Land/Mesh".get_active_material(0)
	var distant_hills := _material(Color(0.25, 0.36, 0.25))
	for hill in [
		[Vector3(-104, -4, -40), Vector3(15, 7, 18)],
		[Vector3(-105, -4, -12), Vector3(16, 8, 20)],
		[Vector3(-104, -4, 16), Vector3(15, 6, 18)],
	]:
		_rock(self, hill[0], hill[1], distant_hills)
	_create_hill(grass)
	var wilds := Node3D.new()
	wilds.name = "NorthwestWilds"
	wilds.position = Vector3(-24, 0, 0)
	wilds.rotation.y = -PI / 2.0
	add_child(wilds)
	_create_south_ground(wilds, grass)
	_box(self, Vector3(-30, -0.5, 0), Vector3(28, 1, 24), grass, true)
	_box(self, Vector3(-30, 1, -12.5), Vector3(28, 12, 1), stone, true, false)
	_box(self, Vector3(-35, 1, 12.5), Vector3(18, 12, 1), stone, true, false)
	_box(self, Vector3(-22.5, 1, 12.5), Vector3(7, 12, 1), stone, true, false)
	_box(self, Vector3(-16.5, 1, -30), Vector3(1, 12, 36), stone, true, false)
	_box(self, Vector3(2.5, 1, -30), Vector3(1, 12, 36), stone, true, false)
	_box(wilds, Vector3(-26.5, 1, 36), Vector3(1, 12, 48), stone, true, false)
	_box(wilds, Vector3(2.5, 1, 36), Vector3(1, 12, 48), stone, true, false)
	_box(wilds, Vector3(-12, 1, 60.5), Vector3(28, 12, 1), stone, true, false)
	var road := _material(Color(0.56, 0.50, 0.37))
	_create_road("CastleRoad", [
		Vector2(-9, -3), Vector2(-9, -12), Vector2(-9, -16),
		Vector2(-12.5, -19), Vector2(-13, -21), Vector2(-11, -22.5),
		Vector2(-5.3, -23), Vector2(-3.8, -24.5), Vector2(-5.3, -26),
		Vector2(-10, -26.5), Vector2(-13, -26.5), Vector2(-14, -28), Vector2(-13, -29.5), Vector2(-11, -30), Vector2(-9, -30),
	], road)
	_create_road("CountryRoad", [
		Vector2(-9, -14), Vector2(-11, -12.2), Vector2(-15, -10.8),
		Vector2(-20, -9.5), Vector2(-28, -8), Vector2(-36, -7.5), Vector2(-44, -7),
	], road)
	_create_road("CaveTrail", CAVE_TRAIL, road, wilds)
	_create_cave(wilds)

	castle = Node3D.new()
	castle.name = "Castle"
	castle.position = Vector3(0, 4, -12)
	add_child(castle)
	_box(castle, Vector3(-9, 0.04, -24), Vector3(11, 0.08, 12), stone, false)
	_box(castle, Vector3(-14.5, 2, -24), Vector3(0.5, 4, 12), stone, true)
	_box(castle, Vector3(-3.5, 2, -24), Vector3(0.5, 4, 12), stone, true)
	_box(castle, Vector3(-9, 2, -30), Vector3(11, 4, 0.5), stone, true)
	_box(castle, Vector3(-13.1, 2, -18), Vector3(2.8, 4, 0.5), stone, true)
	_box(castle, Vector3(-4.9, 2, -18), Vector3(2.8, 4, 0.5), stone, true)
	_box(castle, Vector3(-9, 3.5, -18), Vector3(5.5, 1, 0.5), stone, false)
	castle_roof = _box(castle, Vector3(-9, 4.1, -24), Vector3(11.5, 0.35, 12.5), roof, false)
	_box(castle, Vector3(-9, 0.1, -24), Vector3(2.5, 0.04, 9.5), blue, false)
	_box(castle, Vector3(-9, 0.8, -29), Vector3(2.2, 1.6, 0.6), wood, true)
	for x in [-12.5, -5.5]:
		_box(castle, Vector3(x, 2.4, -29.72), Vector3(1.0, 1.8, 0.08), gold, false)
		_box(castle, Vector3(x, 2.4, -29.64), Vector3(0.12, 1.8, 0.08), wood, false)
		_box(castle, Vector3(x, 2.4, -29.63), Vector3(1.0, 0.12, 0.08), wood, false)
	for x in [-14.18, -3.82]:
		for z in [-21.0, -26.0]:
			_box(castle, Vector3(x, 2.3, z), Vector3(0.08, 1.7, 1.0), blue, false)
			_box(castle, Vector3(x, 2.5, z), Vector3(0.12, 0.1, 0.8), gold, false)
	for x in [-11.5, -6.5]:
		_box(castle, Vector3(x, 0.45, -24), Vector3(0.6, 0.9, 2.3), wood, true)
	for x in [-14.6, -3.4]:
		_box(castle, Vector3(x, 2.5, -18), Vector3(2, 5, 2), stone, true)
		_box(castle, Vector3(x, 5.1, -18), Vector3(2.3, 0.35, 2.3), roof, false)
		_box(castle, Vector3(x, 3.4, -16.9), Vector3(0.8, 1.4, 0.06), blue, false)
	_label(castle, Vector3(-9, 4.5, -17.5), "DUKE'S CASTLE")
	_create_duke(castle, Vector3(-9, 0, -27.8), blue, gold)

	var furnace := _station("Furnace", Vector3(-2.7, 0, 2.3), Vector3(1.2, 1.4, 1.0), stone, "furnaces", "FURNACE")
	_box(furnace, Vector3(0, 0.75, 0.52), Vector3(0.65, 0.6, 0.08), _material(Color(0.85, 0.34, 0.06)), false)
	_station("Anvil", Vector3(-4.2, 0, 2.8), Vector3(1.0, 0.65, 0.65), dark_stone, "anvils", "ANVIL")


func _process(_delta: float) -> void:
	var position := player.global_position
	var cave_position := cave.to_local(position)
	var near_cave := cave_position.z > 3.5 and cave_position.z < 13.0 and cave_position.x > -16.0 and cave_position.x < -2.0
	cave_roof.visible = not near_cave
	cave_entrance.visible = not near_cave
	var castle_position := castle.to_local(position)
	castle_roof.visible = not (castle_position.z < -15.0 and castle_position.z > -31.0 and castle_position.x > -16.0 and castle_position.x < -2.0 and castle_position.y > -1.0)


func _create_cave(parent: Node3D) -> void:
	var slate := _material(Color(0.31, 0.37, 0.35))
	var pale_stone := _material(Color(0.43, 0.48, 0.43))
	var dark_stone := _material(Color(0.19, 0.24, 0.23))
	var moss := _material(Color(0.28, 0.42, 0.24))
	var floor_stone := _material(Color(0.26, 0.29, 0.25))
	var wood := _material(Color(0.29, 0.18, 0.10))
	var amber := _material(Color(1.0, 0.56, 0.20))
	amber.emission_enabled = true
	amber.emission = Color(1.0, 0.31, 0.06)
	amber.emission_energy_multiplier = 1.0
	var crystal := _material(Color(0.45, 0.78, 0.73))
	crystal.emission_enabled = true
	crystal.emission = Color(0.18, 0.48, 0.43)
	crystal.emission_energy_multiplier = 0.5

	cave = Node3D.new()
	cave.name = "Cave"
	cave.position = Vector3(0, 0, 46)
	parent.add_child(cave)
	_rock(cave, Vector3(-9, -2, 16), Vector3(17, 8, 5), moss)
	_rock(cave, Vector3(-9, 0.02, 8), Vector3(7.1, 0.09, 4.2), floor_stone)
	cave_entrance = Node3D.new()
	cave_entrance.name = "Entrance"
	cave.add_child(cave_entrance)
	_box(cave_entrance, Vector3(-14.65, 1.65, 4), Vector3(2.7, 3.3, 0.8), dark_stone, true, false)
	_box(cave_entrance, Vector3(-3.35, 1.65, 4), Vector3(2.7, 3.3, 0.8), dark_stone, true, false)
	_box(cave, Vector3(-15.8, 1.65, 8), Vector3(0.5, 3.3, 8), dark_stone, true, false)
	_box(cave, Vector3(-2.2, 1.65, 8), Vector3(0.5, 3.3, 8), dark_stone, true, false)
	_box(cave, Vector3(-9, 1.65, 11.8), Vector3(14, 3.3, 0.4), dark_stone, true, false)
	_box(cave, Vector3(-9, 1.7, 12.05), Vector3(14, 3.4, 0.1), dark_stone, false)

	_create_cave_arch(cave_entrance)
	for rock_data in [
		[Vector3(-16.0, 0.7, 3.9), Vector3(1.4, 1.0, 1.0), pale_stone],
		[Vector3(-2.0, 0.7, 3.9), Vector3(1.4, 1.1, 1.0), pale_stone],
		[Vector3(-15.6, 1.8, 3.7), Vector3(0.9, 1.2, 0.5), slate],
		[Vector3(-2.4, 1.9, 3.7), Vector3(0.9, 1.3, 0.5), slate],
	]:
		_weathered_rock(cave_entrance, rock_data[0], rock_data[1], rock_data[2])
	for position in [Vector3(-16.7, 0.35, 3.0), Vector3(-15.5, 0.3, 2.8), Vector3(-2.5, 0.3, 2.9), Vector3(-1.3, 0.35, 3.0)]:
		_rock(cave_entrance, position, Vector3(0.65, 0.45, 0.55), moss)

	for rock_data in [
		[Vector3(-15.5, 1.4, 6), Vector3(1.0, 1.8, 2.2), slate],
		[Vector3(-15.5, 1.6, 10), Vector3(1.0, 1.9, 2.0), dark_stone],
		[Vector3(-2.5, 1.5, 6), Vector3(1.0, 1.8, 2.2), slate],
		[Vector3(-2.5, 1.5, 10), Vector3(1.0, 1.9, 2.0), dark_stone],
		[Vector3(-13, 1.7, 11.8), Vector3(2.7, 2.1, 0.9), slate],
		[Vector3(-9, 1.9, 11.8), Vector3(2.7, 2.3, 1.0), dark_stone],
		[Vector3(-5, 1.7, 11.8), Vector3(2.7, 2.1, 0.9), slate],
	]:
		_weathered_rock(cave, rock_data[0], rock_data[1], rock_data[2])

	cave_roof = Node3D.new()
	cave_roof.name = "Roof"
	cave.add_child(cave_roof)
	for rock_data in [
		[Vector3(-13, 3.7, 8), Vector3(3.0, 1.5, 4.0), slate],
		[Vector3(-8.9, 4.0, 8), Vector3(3.2, 1.5, 4.2), pale_stone],
		[Vector3(-5, 3.7, 8), Vector3(3.0, 1.5, 4.0), slate],
		[Vector3(-11.5, 5.0, 8), Vector3(2.3, 0.7, 3.0), moss],
		[Vector3(-5.6, 4.8, 8), Vector3(2.1, 0.7, 2.7), moss],
	]:
		_weathered_rock(cave_roof, rock_data[0], rock_data[1], rock_data[2])

	for position in [Vector3(-14.8, 0.4, 7), Vector3(-3.2, 0.4, 9.5), Vector3(-11.2, 0.3, 11)]:
		_cave_crystal(position, crystal)
	for position in [Vector3(-14.7, 0, 5.2), Vector3(-3.3, 0, 5.6)]:
		_box(cave, position + Vector3(0, 0.55, 0), Vector3(0.14, 1.1, 0.14), wood, false)
		_rock(cave, position + Vector3(0, 1.2, 0), Vector3(0.15, 0.25, 0.15), amber)
	var light := OmniLight3D.new()
	light.position = Vector3(-9, 2.6, 7.5)
	light.light_color = Color(1.0, 0.64, 0.32)
	light.light_energy = 1.15
	light.omni_range = 11.0
	cave.add_child(light)


func _create_cave_arch(parent: Node3D) -> void:
	var material := _material(Color(0.47, 0.52, 0.46))
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	surface.set_smooth_group(0)
	for segment in range(24):
		var angle := PI * segment / 24.0
		var next := PI * (segment + 1) / 24.0
		var inner := _arch_point(angle, false)
		var outer := _arch_point(angle, true)
		var inner_next := _arch_point(next, false)
		var outer_next := _arch_point(next, true)
		for vertex in [inner, outer, inner_next, outer, outer_next, inner_next]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var arch := MeshInstance3D.new()
	arch.name = "StoneArch"
	arch.mesh = surface.commit()
	parent.add_child(arch)


func _arch_point(angle: float, outer: bool) -> Vector3:
	var radius := 8.2 + 0.3 * sin(angle * 7.0) if outer else 4.6 + 0.12 * sin(angle * 9.0)
	var height := 5.3 if outer else 3.3
	var depth := 4.5 + 0.35 * sin(angle * 8.0) if outer else 4.0 + 0.15 * sin(angle * 5.0)
	return Vector3(-9 + radius * cos(angle), height * sin(angle), depth)


func _weathered_rock(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	var seed := position.x * 2.7 + position.z * 1.9
	for row in range(6):
		var latitude := PI * row / 6.0
		var next_latitude := PI * (row + 1) / 6.0
		for column in range(10):
			var longitude := TAU * column / 10.0
			var next_longitude := TAU * (column + 1) / 10.0
			var a := _rock_vertex(latitude, longitude, seed)
			var b := _rock_vertex(latitude, next_longitude, seed)
			var c := _rock_vertex(next_latitude, longitude, seed)
			var d := _rock_vertex(next_latitude, next_longitude, seed)
			for vertex in [a, c, b, b, c, d]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	instance.mesh = surface.commit()
	instance.position = position
	instance.scale = size
	parent.add_child(instance)


func _rock_vertex(latitude: float, longitude: float, seed: float) -> Vector3:
	var direction := Vector3(sin(latitude) * cos(longitude), cos(latitude), sin(latitude) * sin(longitude))
	var variation := 1.0 + 0.12 * sin(direction.x * 7.3 + direction.z * 5.7 + seed) * cos(direction.y * 6.1 - seed)
	return direction * variation


func _cave_crystal(position: Vector3, material: Material) -> void:
	var crystal := PrismMesh.new()
	crystal.size = Vector3(0.35, 0.8, 0.3)
	crystal.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = crystal
	instance.position = position
	cave.add_child(instance)


func _hill_height(z: float) -> float:
	var progress := clampf((-z - 16.0) / 14.0, 0.0, 1.0)
	return 4.0 * smoothstep(0.0, 1.0, progress)


func southern_height(x: float, z: float) -> float:
	var fade := smoothstep(20.0, 26.0, z) * (1.0 - smoothstep(39.0, 46.0, z))
	return 0.55 * sin((z - 12.0) * 0.17) * cos((x + 12.0) * 0.14) * fade


func _create_south_ground(parent: Node3D, material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for x_step in range(28):
		for z_step in range(48):
			var x := -26.0 + x_step
			var z := 12.0 + z_step
			var a := Vector3(x, southern_height(x, z), z)
			var b := Vector3(x + 1, southern_height(x + 1, z), z)
			var c := Vector3(x, southern_height(x, z + 1), z + 1)
			var d := Vector3(x + 1, southern_height(x + 1, z + 1), z + 1)
			for vertex in [a, b, c, b, d, c]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var ground := MeshInstance3D.new()
	ground.name = "SouthernMeadow"
	ground.mesh = surface.commit()
	parent.add_child(ground)
	ground.create_trimesh_collision()


func _create_hill(material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for step in range(72):
		var z := -12.0 - step * 0.5
		var next_z := z - 0.5
		var a := Vector3(-16, _hill_height(z), z)
		var b := Vector3(2, _hill_height(z), z)
		var c := Vector3(-16, _hill_height(next_z), next_z)
		var d := Vector3(2, _hill_height(next_z), next_z)
		for vertex in [a, c, b, b, c, d]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var hill := MeshInstance3D.new()
	hill.name = "CastleHill"
	hill.mesh = surface.commit()
	add_child(hill)
	hill.create_trimesh_collision()


func _create_road(road_name: String, points: Array, material: Material, parent: Node3D = null) -> void:
	var curve := Curve3D.new()
	curve.bake_interval = 0.25
	for index in points.size():
		var point: Vector2 = points[index]
		var previous: Vector2 = points[maxi(index - 1, 0)]
		var next: Vector2 = points[mini(index + 1, points.size() - 1)]
		var tangent := (next - previous) / 6.0
		curve.add_point(Vector3(point.x, 0, point.y), Vector3(-tangent.x, 0, -tangent.y), Vector3(tangent.x, 0, tangent.y))
	var length := curve.get_baked_length()
	var steps := ceili(length / 0.25)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	var edges: Array[Vector3] = []
	for index in range(steps + 1):
		var distance := length * index / steps
		var center := curve.sample_baked(distance, true)
		var before := curve.sample_baked(maxf(distance - 0.1, 0.0), true)
		var after := curve.sample_baked(minf(distance + 0.1, length), true)
		var direction := Vector2(after.x - before.x, after.z - before.z).normalized()
		var side := Vector2(-direction.y, direction.x) * 0.9
		for sign_value in [-1.0, 1.0]:
			var edge: Vector2 = Vector2(center.x, center.z) + side * sign_value
			var height := southern_height(edge.x, edge.y) if edge.y > 12.0 else _hill_height(edge.y)
			edges.append(Vector3(edge.x, height + 0.08, edge.y))
	for index in range(steps):
		var a := edges[index * 2]
		var b := edges[index * 2 + 1]
		var c := edges[index * 2 + 2]
		var d := edges[index * 2 + 3]
		for vertex in [a, c, b, b, c, d]:
			surface.add_vertex(vertex)
	surface.generate_normals()
	var road := MeshInstance3D.new()
	road.name = road_name
	road.mesh = surface.commit()
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if parent == null:
		parent = self
	parent.add_child(road)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material


func _box(parent: Node3D, position: Vector3, size: Vector3, material: Material, collision: bool, visible_mesh: bool = true) -> MeshInstance3D:
	var holder: Node3D = parent
	if collision:
		var body := StaticBody3D.new()
		parent.add_child(body)
		holder = body
		body.position = position
		var shape := BoxShape3D.new()
		shape.size = size
		var collision_shape := CollisionShape3D.new()
		collision_shape.shape = shape
		body.add_child(collision_shape)
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.visible = visible_mesh
	holder.add_child(instance)
	if not collision:
		instance.position = position
	return instance


func _label(parent: Node3D, position: Vector3, text: String) -> void:
	var label := Label3D.new()
	label.position = position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.text = text
	label.font_size = 24
	label.outline_size = 6
	parent.add_child(label)


func _rock(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 9
	mesh.rings = 5
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.scale = size
	parent.add_child(instance)


func _station(station_name: String, position: Vector3, size: Vector3, material: Material, group: String, label_text: String, parent: Node3D = self) -> StaticBody3D:
	var station := StaticBody3D.new()
	station.name = station_name
	station.position = position
	station.add_to_group(group)
	parent.add_child(station)
	_box(station, Vector3(0, size.y * 0.5, 0), size, material, false)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = size.y * 0.5
	station.add_child(collision)
	_label(station, Vector3(0, size.y + 0.6, 0), label_text)
	return station


func _create_duke(parent: Node3D, position: Vector3, robe: Material, gold: Material) -> void:
	var duke := _station("Duke", position, Vector3(0.8, 1.25, 0.5), robe, "duke", "DUKE", parent)
	var head := SphereMesh.new()
	head.radius = 0.3
	head.height = 0.6
	head.material = _material(Color(0.72, 0.48, 0.31))
	var instance := MeshInstance3D.new()
	instance.mesh = head
	instance.position.y = 1.55
	duke.add_child(instance)
	_box(duke, Vector3(0, 1.88, 0), Vector3(0.55, 0.13, 0.4), gold, false)
