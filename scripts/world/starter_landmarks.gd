extends Node3D

var routes: Array = []
var cave_roof: Node3D
var cave_entrance: Node3D
var cave: Node3D
var castle_roof: MeshInstance3D
var castle: Node3D
const KEEP_HEIGHT := 7.2
const CAVE_TRAIL := [
	Vector2(-8, -1), Vector2(-8, 7), Vector2(-11, 15),
	Vector2(-13, 22), Vector2(-9, 29), Vector2(-8, 36),
	Vector2(-10, 43), Vector2(-9, 50),
]
@onready var player: Node3D = $"../Player"


func _ready() -> void:
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://art/masonry.gdshader")
	stone.set_shader_parameter("stone", Color("b39b85"))
	stone.set_shader_parameter("joint", Color("766562"))
	stone.set_shader_parameter("block_size", Vector2(0.85, 0.44))
	var dark_stone := _material(Color(0.21, 0.24, 0.21))
	var wood := _material(Color(0.25, 0.15, 0.08))
	var roof := _material(Color("365263"))
	var gold := _material(Color(0.8, 0.58, 0.18))
	var blue := _material(Color("194080"))
	var grass: Material = $"../Land/Mesh".get_active_material(0)
	var distant_hills := _material(Color(0.25, 0.36, 0.25))
	for hill in [
		[Vector3(-104, -4, -40), Vector3(15, 7, 18)],
		[Vector3(-105, -4, -12), Vector3(16, 8, 20)],
		[Vector3(-104, -4, 16), Vector3(15, 6, 18)],
	]:
		_rock(self, hill[0], hill[1], distant_hills)
	_create_hill(grass)
	preload("res://art/lookout.gd").new().build(self)
	var wilds := Node3D.new()
	wilds.name = "NorthwestWilds"
	wilds.position = Vector3(-24, 0, 0)
	wilds.rotation.y = -PI / 2.0
	add_child(wilds)
	_create_south_ground(wilds, grass)
	_box(self, Vector3(-30, -0.5, 0), Vector3(28, 1, 24), grass, true)
	_box(self, Vector3(-36.5, 4, -37), Vector3(1, 16, 22), stone, true, false)
	_box(self, Vector3(40.5, 4, -30), Vector3(1, 16, 36), stone, true, false)
	_box(wilds, Vector3(-26.5, 1, 36), Vector3(1, 28, 48), stone, true, false)
	_box(wilds, Vector3(2.5, 1, 36), Vector3(1, 28, 48), stone, true, false)
	_box(wilds, Vector3(-12, 1, 60.5), Vector3(28, 28, 1), stone, true, false)
	routes.append([
		Vector2(-9, -3), Vector2(-9, -12), Vector2(-9, -16),
		Vector2(-12.5, -19), Vector2(-13, -21), Vector2(-11, -22.5),
		Vector2(-5.3, -23), Vector2(-3.8, -24.5), Vector2(-5.3, -26),
		Vector2(-10, -26.5), Vector2(-13, -26.5), Vector2(-14, -28), Vector2(-13, -29.5), Vector2(-11, -30), Vector2(-9, -30),
	])
	routes.append([
		Vector2(-9, -14), Vector2(-11, -12.2), Vector2(-15, -10.8),
		Vector2(-20, -9.5), Vector2(-28, -8), Vector2(-36, -7.5), Vector2(-44, -7),
	])
	var mine_road := []
	for point in CAVE_TRAIL:
		mine_road.append(Vector2(-24-point.y,point.x))
	routes.append(mine_road)
	_create_cave(wilds)

	castle = Node3D.new()
	castle.name = "Castle"
	castle.position = Vector3(0, KEEP_HEIGHT, -12)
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
	_fortify_castle(stone, roof, gold, blue)
	_box(castle,Vector3(-9,3.49,-17.22),Vector3(0.56,0.56,0.28),gold,false).rotation.z = PI/4
	_box(castle,Vector3(-9,3.49,-17.05),Vector3(0.33,0.33,0.1),blue,false).rotation.z = PI/4
	_box(castle,Vector3(-9,0.022,-17.43),Vector3(4.64,0.086,1.46),stone,false)
	_create_duke(castle, Vector3(-9, 0, -27.8))

	var furnace := _station("Furnace", Vector3(-20.98, 0, -5), Vector3(1.2, 1.4, 1.0), stone, "furnaces", "FURNACE")
	var embers := _material(Color("ff782a"))
	embers.emission_enabled = true
	embers.emission = Color("ff520b")
	embers.emission_energy_multiplier = 2.1
	_box(furnace, Vector3(0, 0.75, -0.52), Vector3(0.87, 0.76, 0.08), dark_stone, false)
	_box(furnace, Vector3(0, 0.68, -0.58), Vector3(0.71, 0.53, 0.08), embers, false)
	for x in [-0.25, 0.0, 0.25]:
		_box(furnace, Vector3(x, 0.57, -0.64), Vector3(0.052, 0.43, 0.057), dark_stone, false)
	_box(furnace, Vector3(0, 1.41, 0), Vector3(1.36, 0.16, 1.12), dark_stone, false)
	_station("Anvil", Vector3(-22.55, 0, -4.9), Vector3(1.0, 0.65, 0.65), dark_stone, "anvils", "ANVIL")


# Attach the entire upper keep to the cutaway so the throne room stays visible.
func _fortify_castle(stone: Material, slate: Material, gold: Material, blue: Material) -> void:
	var trim := _material(Color("e5d6ae"))
	var shadow := _material(Color("263848"))
	var coral := _material(Color("214797"))
	for side in [-1, 1]:
		var x: float = side * 5.6
		_box(castle_roof, Vector3(x, 0.32, 0), Vector3(0.52, 0.56, 12.4), stone, false)
		for i in 10:
			_box(castle_roof, Vector3(x, 0.83, i * 1.2 - 5.4), Vector3(0.56, 0.54, 0.68), trim, false)
		_spire(Vector3(x, 1.15, 6), 1.43, 4.3, stone, trim, shadow, gold, coral)
		_spire(Vector3(side * 4.45, 0.14, -4.8), 1.54, 7.35, stone, trim, shadow, gold, coral)
		# Deep stone arch with recessed ironwork and gilded keystone.
		for j in 6:
			var angle := (j + 0.5)*PI/12
			var at := Vector3(-9+side*2.46*cos(angle),1.26+2.23*sin(angle),-17.65)
			_box(castle,at,Vector3(0.55,0.63,0.61),trim,false).rotation.z = side*angle
		_box(castle,Vector3(-9+side*2.46,0.62,-17.65),Vector3(0.57,1.26,0.61),trim,false)
		_box(castle,Vector3(-9+side*2.46,1.26,-17.65),Vector3(0.78,0.21,0.87),slate,false)
		_box(castle,Vector3(-9+side*5.6,1.02,-16.9),Vector3(2.2,0.22,0.34),slate,false)
		_box(castle,Vector3(-9+side*5.6,3.4,-16.83),Vector3(0.39,0.39,0.1),gold,false).rotation.z = PI/4
		var banner_x: float = -9 + side * 3.54
		_box(castle, Vector3(banner_x, 2.5, -17.68), Vector3(1.08, 2.85, 0.12), blue, false)
		_box(castle, Vector3(banner_x, 2.6, -17.59), Vector3(0.5, 0.5, 0.06), gold, false).rotation.z = PI / 4
		_box(castle, Vector3(banner_x, 1.27, -17.59), Vector3(1.08, 0.12, 0.06), gold, false)
	_box(castle_roof, Vector3(0, 0.25, 6), Vector3(9.3, 0.52, 0.54), stone, false)
	for i in range(-3, 4):
		_box(castle_roof, Vector3(i * 1.2, 0.76, 6), Vector3(0.67, 0.55, 0.57), trim, false)
	_box(castle_roof, Vector3(0, 2, -1), Vector3(6.5, 4, 6.5), stone, false)
	_box(castle_roof, Vector3(0, 3.85, -1), Vector3(6.9, 0.35, 6.9), slate, false)
	for x in [-2.35, -1.18, 0, 1.18, 2.35]:
		_box(castle_roof, Vector3(x, 2.32, 2.26), Vector3(0.52, 1.65, 0.11), shadow, false)
		_box(castle_roof, Vector3(x, 1.48, 2.32), Vector3(0.74, 0.14, 0.26), trim, false)
	_spire(Vector3(0, 4, -1), 3.15, 5.25, stone, trim, shadow, gold, coral)


func _spire(base: Vector3, radius: float, height: float, stone: Material, trim: Material, shadow: Material, gold: Material, coral: Material) -> void:
	var tower := Node3D.new()
	castle_roof.add_child(tower)
	tower.position = base
	var peak := 1.26
	var count := ceili(TAU*radius/.91)
	for i in count:
		var angle := i*TAU/count
		var merlon := _box(tower,Vector3(sin(angle)*radius*1.09,height+.42,cos(angle)*radius*1.09),Vector3(.58,.91,.56),stone,false)
		merlon.rotation.y = angle
	_box(tower,Vector3(0,height-2.17,radius+.06),Vector3(radius*.78,3.32,.08),coral,false)
	_box(tower,Vector3(0,height-2.1,radius+.13),Vector3(.57,.57,.075),gold,false).rotation.z=PI/4
	_box(tower,Vector3(0,height-2.49,radius+.14),Vector3(.13,1.43,.082),gold,false)
	for part in [
		[0.0,height,1.,1.,stone],[0.0,.32,1.08,1.08,trim],
		[height-.54,.28,1.,1.16,stone],[height-.26,.3,1.17,1.17,trim],
		[height,3.23,.035,.021,gold],
	]:
		var mesh := CylinderMesh.new()
		mesh.radial_segments = 12
		mesh.height = part[1]
		mesh.bottom_radius = radius * part[2]
		mesh.top_radius = radius * part[3]
		mesh.material = part[4]
		var layer := MeshInstance3D.new()
		layer.mesh = mesh
		layer.position.y = part[0] + mesh.height * 0.5
		tower.add_child(layer)
	for i in 6:
		var angle := (i+.5) * TAU / 6.0
		var slit := _box(tower, Vector3(sin(angle) * radius, height - 1.08, cos(angle) * radius), Vector3(0.32, 0.96, 0.1), shadow, false)
		slit.rotation.y = angle
	for i in 6:
		var flag := _box(tower, Vector3(0.16 + i * 0.32, height + peak + 1.28, 0.12 * sin(i)), Vector3(0.34, 0.76 - i * 0.12, 0.08), coral, false)
		flag.rotation.y = -0.36 * cos(i)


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
	for x in [-13.1,-4.9]:
		var post := Vector3(x,1.61,3.24)
		_box(cave_entrance,post,Vector3(0.39,3.26,0.42),wood,false)
		_box(cave_entrance,post+Vector3(0,-1.27,0),Vector3(0.62,0.68,0.61),pale_stone,false)
		var sign_side := signf(-9.0-x)
		_box(cave_entrance,post+Vector3(0.59*sign_side,1.04,0),Vector3(0.22,1.8,0.33),wood,false).rotation.z = -sign_side*0.84
		for y in [-0.8,0.73,1.32]:
			_box(cave_entrance,post+Vector3.UP*y,Vector3(0.46,0.13,0.49),dark_stone,false)
		_box(cave_entrance,post+Vector3(0,0.27,-0.3),Vector3(0.28,0.45,0.26),amber,false)
		var lamp := OmniLight3D.new()
		lamp.position = post+Vector3(0,0.31,-0.74)
		lamp.omni_range = 4.6
		lamp.light_energy = 3.4
		lamp.light_color = Color("ff9138")
		cave_entrance.add_child(lamp)
	_box(cave_entrance,Vector3(-9,3.27,3.21),Vector3(9.75,0.41,0.56),wood,false)
	for i in 9:
		var at := Vector3(-13+i,3.56+1.08*sin(i*PI/8),3.35)
		_weathered_rock(cave_entrance,at,Vector3(0.77,0.54,0.66),moss)
	for spot in [Vector3(-13.5,1.4,9.6), Vector3(-5,1.7,8.7)]:
		var pool := OmniLight3D.new()
		pool.position = spot
		pool.light_color = Color("43d9ff")
		pool.light_energy = 2.1
		pool.omni_range = 5
		cave.add_child(pool)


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
	return KEEP_HEIGHT * progress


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


# The cave trail meets the west edge at x = -36 and is flat there.
func _forest_height(x: float, z: float) -> float:
	return _hill_height(z) * clampf((x + 36.0)/21.0, 0.0, 1.0)


func _create_hill(material: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(material)
	for step in range(72):
		var z := -12.0 - step * 0.5
		for span in [Vector2(-36,-15),Vector2(-15,40)]:
			var a := Vector3(span.x, _forest_height(span.x,z), z)
			var b := Vector3(span.y, _forest_height(span.y,z), z)
			var c := Vector3(span.x, _forest_height(span.x,z-0.5), z-0.5)
			var d := Vector3(span.y, _forest_height(span.y,z-0.5), z-0.5)
			for vertex in [a, c, b, b, c, d]:
				surface.add_vertex(vertex)
	surface.generate_normals()
	var hill := MeshInstance3D.new()
	hill.name = "CastleHill"
	hill.mesh = surface.commit()
	add_child(hill)
	hill.create_trimesh_collision()

	# Space the 452 woodland trees on walkable ground, with gaps between trunks.
	var random := RandomNumberGenerator.new()
	random.seed = 9426
	var sites: Array[Vector2] = []
	for row in 18:
		for column in 27:
			var x := -34.5 + column*2.0 if column < 9 else 3.6+(column-9)*2.02
			var z := -15.24 - row*1.86
			sites.append(Vector2(x + sin(row*0.98)*0.44,z))
	for i in 452:
		var index := random.randi_range(0,sites.size()-1)
		var site := sites[index]
		sites.remove_at(index)
		var x := site.x+random.randf_range(-0.26,0.26)
		var z := site.y+random.randf_range(-0.18,0.18)
		var height := random.randf_range(2.6,6.15)+smoothstep(20,43,-z)*1.0
		preload("res://scripts/gameplay/tree.gd").plant(self,"Oak" if i%3 else "Ash",Vector3(x,_forest_height(x,z),z),height,i%6)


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
	if material:
		_box(station, Vector3(0, size.y * 0.5, 0), size, material, false)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = size.y * 0.5
	station.add_child(collision)
	if group in ["furnaces", "anvils"]:
		_label(station, Vector3(0, size.y * 0.17, -size.z * 0.5 - 0.22), label_text)
	else:
		_label(station, Vector3(0, size.y + 0.95, 0), label_text)
	return station


func _create_duke(parent: Node3D, position: Vector3) -> void:
	var duke := _station("Duke", position, Vector3(0.8, 1.25, 0.5), null, "duke", "DUKE", parent)
	duke.add_child(preload("res://art/cast.gd").create("Regent"))
