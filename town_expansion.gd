extends Node3D

const HOUSE := preload("res://port_house.tscn")

var windmill_sails: Array[Node3D] = []


func _ready() -> void:
	var grass: Material = $"../Land/Mesh".get_active_material(0)
	var road := _material(Color(0.56, 0.50, 0.37))
	var wood := _material(Color(0.29, 0.18, 0.10))
	var stone := _material(Color(0.46, 0.43, 0.37))
	var canvas := _material(Color(0.84, 0.79, 0.62))
	var water: Material = $"../Water/Surface".get_active_material(0)
	_solid_box("EastGround", Vector3(21, -0.5, 0), Vector3(38, 1, 24), grass)
	_solid_box("EastNorthBoundary", Vector3(21, 1, -12.5), Vector3(38, 12, 1), stone, false)
	_solid_box("EastSouthBoundary", Vector3(22.5, 1, 12.5), Vector3(35, 12, 1), stone, false)
	_box(self, Vector3(32.5, 0.15, 22), Vector3(55, 0.05, 20), water)
	_box(self, Vector3(-31.5, 0.15, 22), Vector3(25, 0.05, 20), water)
	_box(self, Vector3(10, 0.15, 57), Vector3(100, 0.05, 50), water)
	_box(self, Vector3(8, 0.02, -1.5), Vector3(17, 0.035, 2.2), road)

	_sign($"../HouseWest", Vector3(0, 4.0, 0), "BANK")
	_house("GeneralStore", Vector3(2, 0, -5.5), 0.0, 1.0, "GENERAL STORE")
	_house("Blacksmith", Vector3(1.5, 0, 5.8), -PI / 2.0, 1.0, "BLACKSMITH")
	_house("MagicStore", Vector3(13, 0, -7.5), 0.0, 1.0, "MAGIC STORE")
	_house("Inn", Vector3(10, 0, 9), PI, 1.3, "THE SAILOR'S REST")
	_house("WestFarmhouse", Vector3(-40, 0, 7), 0.0, 1.0, "FARMHOUSE")
	_house("EastFarmhouse", Vector3(32, 0, -7.5), 0.0, 1.0, "FARMHOUSE")
	_create_smithy(wood, canvas)
	_create_inn_porch(wood)
	_tint_magic_stall()
	_field(Vector3(-30, 0, 7), Vector2(9, 7), wood)
	_field(Vector3(23, 0, 5.5), Vector2(10, 8), wood)
	_field(Vector3(23, 0, -7.3), Vector2(10, 6), wood)
	_windmill(Vector3(-37.5, 0, 2.5), stone, wood, canvas)
	_windmill(Vector3(35, 0, 4.5), stone, wood, canvas)


func _process(delta: float) -> void:
	for sails in windmill_sails:
		sails.rotate_z(delta * 0.35)


func _house(building_name: String, position: Vector3, angle: float, size: float, label: String) -> void:
	var house := HOUSE.instantiate() as StaticBody3D
	house.name = building_name
	house.position = position
	house.rotation.y = angle
	house.scale = Vector3.ONE * size
	add_child(house)
	_sign(house, Vector3(0, 4.0, 0), label)


func _sign(parent: Node3D, position: Vector3, text: String) -> void:
	var label := Label3D.new()
	label.position = position
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.text = text
	label.font_size = 28
	label.outline_size = 7
	parent.add_child(label)


func _create_smithy(wood: Material, canvas: Material) -> void:
	_box(self, Vector3(-2.2, 3.2, 3), Vector3(5.2, 0.18, 3.2), canvas)
	for x in [-4.6, 0.2]:
		for z in [1.6, 4.4]:
			_box(self, Vector3(x, 1.6, z), Vector3(0.17, 3.2, 0.17), wood)


func _create_inn_porch(wood: Material) -> void:
	var awning := _material(Color(0.47, 0.22, 0.16))
	_box(self, Vector3(10, 2.8, 6.2), Vector3(3.4, 0.16, 1.1), awning)
	for x in [8.45, 11.55]:
		_box(self, Vector3(x, 1.4, 5.8), Vector3(0.15, 2.8, 0.15), wood)


func _tint_magic_stall() -> void:
	var purple := _material(Color(0.38, 0.25, 0.55))
	for side in ["RoofLeft", "RoofRight"]:
		var stripe := $"../MagicShop/Stall".get_node(side) as MeshInstance3D
		stripe.material_override = purple


func _field(position: Vector3, size: Vector2, wood: Material) -> void:
	var field := Node3D.new()
	field.position = position
	add_child(field)
	var soil := _material(Color(0.33, 0.24, 0.14))
	var furrow := _material(Color(0.43, 0.32, 0.18))
	_box(field, Vector3(0, 0.025, 0), Vector3(size.x, 0.05, size.y), soil)
	var rows := floori(size.y / 0.75)
	var columns := floori(size.x / 0.55)
	for row in rows:
		var z := -size.y * 0.5 + 0.45 + row * 0.75
		_box(field, Vector3(0, 0.055, z), Vector3(size.x - 0.25, 0.035, 0.30), furrow)
	var wheat_material := StandardMaterial3D.new()
	wheat_material.vertex_color_use_as_albedo = true
	wheat_material.roughness = 1.0
	var wheat := BoxMesh.new()
	wheat.size = Vector3(0.10, 0.55, 0.10)
	wheat.material = wheat_material
	var crop := MultiMesh.new()
	crop.transform_format = MultiMesh.TRANSFORM_3D
	crop.use_colors = true
	crop.mesh = wheat
	crop.instance_count = rows * columns
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.19, 0.24, 0.16)
	head_mesh.material = wheat_material
	var heads := MultiMesh.new()
	heads.transform_format = MultiMesh.TRANSFORM_3D
	heads.use_colors = true
	heads.mesh = head_mesh
	heads.instance_count = crop.instance_count
	for row in rows:
		for column in columns:
			var index := row * columns + column
			var x := -size.x * 0.5 + 0.35 + column * 0.55
			var z := -size.y * 0.5 + 0.45 + row * 0.75
			var height := 0.8 + float((index * 7) % 5) * 0.08
			crop.set_instance_transform(index, Transform3D(Basis.IDENTITY.scaled(Vector3(1, height, 1)), Vector3(x, 0.30 * height + 0.06, z)))
			crop.set_instance_color(index, Color(0.34 + 0.025 * (index % 4), 0.45 + 0.025 * (index % 4), 0.17))
			heads.set_instance_transform(index, Transform3D(Basis.IDENTITY, Vector3(x, 0.55 * height + 0.1, z)))
			heads.set_instance_color(index, Color(0.72 + 0.035 * (index % 4), 0.60 + 0.025 * (index % 4), 0.25))
	var crops := MultiMeshInstance3D.new()
	crops.multimesh = crop
	crops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.add_child(crops)
	var crop_heads := MultiMeshInstance3D.new()
	crop_heads.multimesh = heads
	crop_heads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	field.add_child(crop_heads)
	for x in [-size.x * 0.5 - 0.2, size.x * 0.5 + 0.2]:
		for z in [-size.y * 0.5, 0.0, size.y * 0.5]:
			_box(field, Vector3(x, 0.45, z), Vector3(0.13, 0.9, 0.13), wood)
		_box(field, Vector3(x, 0.65, 0), Vector3(0.10, 0.10, size.y), wood)


func _windmill(position: Vector3, stone: Material, wood: Material, canvas: Material) -> void:
	var mill := StaticBody3D.new()
	mill.position = position
	add_child(mill)
	var tower := CylinderMesh.new()
	tower.top_radius = 0.95
	tower.bottom_radius = 1.35
	tower.height = 4.5
	tower.radial_segments = 12
	tower.material = stone
	var body := MeshInstance3D.new()
	body.mesh = tower
	body.position.y = 2.25
	mill.add_child(body)
	var shape := CylinderShape3D.new()
	shape.radius = 1.35
	shape.height = 4.5
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = 2.25
	mill.add_child(collision)
	var roof := CylinderMesh.new()
	roof.top_radius = 0.0
	roof.bottom_radius = 1.45
	roof.height = 1.5
	roof.radial_segments = 12
	roof.material = wood
	var roof_instance := MeshInstance3D.new()
	roof_instance.mesh = roof
	roof_instance.position.y = 5.25
	mill.add_child(roof_instance)
	_box(mill, Vector3(0, 0.85, -1.27), Vector3(0.8, 1.7, 0.12), wood)
	var sails := Node3D.new()
	sails.position = Vector3(0, 3.9, -1.2)
	mill.add_child(sails)
	for angle in [0.0, PI / 2.0, PI, 3.0 * PI / 2.0]:
		var arm := Node3D.new()
		arm.rotation.z = angle
		sails.add_child(arm)
		_box(arm, Vector3(0, 1.45, 0), Vector3(0.12, 2.9, 0.12), wood)
		_box(arm, Vector3(0.34, 1.75, 0), Vector3(0.60, 2.0, 0.06), canvas)
	windmill_sails.append(sails)


func _solid_box(box_name: String, position: Vector3, size: Vector3, material: Material, visible_mesh: bool = true) -> void:
	var body := StaticBody3D.new()
	body.name = box_name
	body.position = position
	add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	if visible_mesh:
		_box(body, Vector3.ZERO, size, material)


func _box(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	parent.add_child(instance)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
