extends Node3D

const HOUSE := preload("res://scenes/world/port_house.tscn")

const Hall := preload("res://scripts/world/harbor_hall.gd")
const Worker := preload("res://scripts/characters/harbor_worker.gd")
const Cast := preload("res://art/cast.gd")
const Livelihoods = preload("res://scripts/world/livelihoods.gd")
var halls: Array[Hall] = []
var innkeeper: Worker
@onready var player: CharacterBody3D = $"../Player"

var windmill_sails: Array[Node3D] = []


func _ready() -> void:
	var grass: Material = $"../Land/Mesh".get_active_material(0)
	var wood := _material(Color(0.29, 0.18, 0.10))
	var water: Material = $"../Water/Surface".get_active_material(0)
	_solid_box("EastGround", Vector3(21, -0.5, 0), Vector3(38, 1, 24), grass)
	_box(self, Vector3(-2, 0.15, 57), Vector3(175, 0.05, 50), water)

	_hall("Bank", Vector3(-13.6,0,-2), PI/2, 6.2, 6.6, Worker.Trade.BANK, Cast.create("Aster"), $"../BankChest")
	_hall("GeneralStore", Vector3(0.9,0,-3.27), 0, 6.2, 7.0, Worker.Trade.SUPPLIES, Cast.create("Pip"), $"../Shop")
	_hall("MagicStore", Vector3(13,0,-5.73), 0, 6.9, 7.6, Worker.Trade.RUNES, Cast.create("Vesper"), $"../MagicShop")
	_hall("Blacksmith", Vector3(-22,0,-3.4), PI, 5.4, 6.6, Worker.Trade.FORGE, Cast.create("Bram"), $"../Landmarks/Anvil")
	var bar := StaticBody3D.new()
	bar.name = "Bar"
	bar.position = Vector3(10,0,6.65)
	add_child(bar)
	var collision := CollisionShape3D.new()
	collision.position.y = 0.55
	collision.shape = $"../Shop/Collision".shape
	bar.add_child(collision)
	_box(bar,Vector3(0,0.55,0), Vector3(1.5,1.1,0.9),wood)
	_hall("Inn", Vector3(10,0,7.46), PI, 8.6, 7.8, Worker.Trade.INN, Cast.create("Maris"), bar)
	innkeeper = halls[Worker.Trade.INN].worker
	_well(wood)
	_house("WestFarmhouse", Vector3(-40, 0, 7), 1.27, 1.0, "FARMHOUSE")
	_house("EastFarmhouse", Vector3(31.4, 0, -8.3), -0.25, 1.0, "FARMHOUSE")
	_field(Vector3(-30, 0, 7), Vector2(9, 7))
	_field(Vector3(25, 0, 5.5), Vector2(6, 8))
	_field(Vector3(23, 0, -7.3), Vector2(10, 6))
	_windmill(Vector3(-37.5, 0, 2.5), wood)
	_windmill(Vector3(35, 0, 4.5), wood)
	Livelihoods.new().stall(self,true)
	Livelihoods.new().stall(self,false)
	Livelihoods.new().winch(self)
	Livelihoods.new().mine(self)
	Livelihoods.new().cart(self,Vector3(-64.36,0,-6.2),1.46,true)
	Livelihoods.new().cart(self,Vector3(-18.38,0,-6.89),.96,true)
	Livelihoods.new().cart(self,Vector3(-33.11,0,2.16),1.41,false)
	Livelihoods.new().cart(self,Vector3(31.18,0,2.43),-1.66,false)
	var lanes := preload("res://scripts/world/lanes.gd").new()
	lanes.build(self,grass)
	$"../CoastalDetails".plant_verges(lanes)


func _hall(title: String, center: Vector3, angle: float, width: float, length: float, role: Worker.Trade, person: Node3D, desk: StaticBody3D) -> void:
	var hall := Hall.new()
	hall.name = title
	hall.position = center
	hall.rotation.y = angle
	desk.rotation.y = angle
	add_child(hall)
	hall.build(role, person, desk, width, length)
	halls.append(hall)


func _well(wood: Material) -> void:
	var stone := _material(Color("b5a588"))
	var basin := StaticBody3D.new()
	basin.name = "MarketWell"
	basin.position = Vector3(6.91,0,-5.38)
	add_child(basin)
	var bounds := CylinderShape3D.new()
	bounds.radius = 1.17
	bounds.height = 1.16
	var shape := CollisionShape3D.new()
	shape.shape = bounds
	shape.position.y = 0.58
	basin.add_child(shape)
	for row in 3:
		for i in 12:
			var angle := TAU * (i + 0.5*row) / 12.0
			var radial := Node3D.new()
			radial.rotation.y = angle
			basin.add_child(radial)
			_box(radial,Vector3(0,0.19+row*0.315,1),Vector3(0.544,0.303,0.365),stone)
	for x in [-1.04,1.04]:
		_box(basin,Vector3(x,1.68,0),Vector3(0.14,1.81,0.14),wood)
	_box(basin,Vector3(0,2.46,0),Vector3(2.71,0.15,0.16),wood)
	_box(basin,Vector3(0,1.85,0),Vector3(0.036,1.23,0.036),wood)
	for layer in [[0.63,0.87,_material(Color("1998a3"))],[1.23,0.241,wood]]:
		var fill := CylinderMesh.new()
		fill.top_radius = layer[1]
		fill.bottom_radius = layer[1]
		fill.height = 0.34
		fill.material = layer[2]
		var item := MeshInstance3D.new()
		item.mesh = fill
		item.position.y = layer[0]
		basin.add_child(item)


func _process(delta: float) -> void:
	for hall in halls:
		hall.update_view(player)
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


const Harvest := preload("res://art/harvest.gd")


func _field(at: Vector3, size: Vector2) -> void:
	Harvest.new(hash(at)).field(self, at, size, at.z < 0)


func _windmill(position: Vector3, wood: Material) -> void:
	var mill := StaticBody3D.new()
	mill.position = position
	add_child(mill)
	var tower := CylinderMesh.new()
	tower.top_radius = 0.95
	tower.bottom_radius = 1.35
	tower.height = 4.5
	tower.radial_segments = 12
	tower.material = preload("res://art/craft.gd").wash(Color("d8c9aa"))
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
	sails.position = Vector3(0, 3.9, 1.81)
	mill.add_child(sails)
	Harvest.new().mill(mill,sails)
	mill.rotation.y = -.63 if position.x>0 else .51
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
