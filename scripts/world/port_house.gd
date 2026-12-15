extends StaticBody3D

const Craft = preload("res://art/craft.gd")
const Roof = preload("res://art/roofs.gd")
const WOOD_COLOR := Color(0.24, 0.14, 0.08)


var doors: Array[AnimatableBody3D] = []
var doorway := preload("res://scripts/world/doorway.gd").new()
var opening: float:
	get: return doorway.opening
@onready var player := get_tree().root.find_child("Player",true,false) as CharacterBody3D


func _solid(at: Vector3, size: Vector3, mat: Material) -> void:
	_add_box(self, at, size, mat)
	var part := CollisionShape3D.new()
	var bounds := BoxShape3D.new()
	bounds.size = size
	part.shape = bounds
	part.position = at
	add_child(part)


func _ready() -> void:
	var panes := ShaderMaterial.new()
	panes.shader = preload("res://art/leaded.gdshader")
	$WindowLeft.material_override = panes
	$WindowRight.material_override = panes
	var wood := StandardMaterial3D.new()
	wood.albedo_color = WOOD_COLOR
	var seed_value := absi(roundi(global_position.x*31+global_position.z*7))
	var style := seed_value%5
	var dye := Color(["e8cd9c","d9ba9a","f2d6b8","c8d3ba","f2cda7"][style])
	var plaster := Craft.wash(dye)
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://art/masonry.gdshader")
	stone.set_shader_parameter("stone", Color("9e8871"))
	stone.set_shader_parameter("joint", Color("645552"))
	var shutters := Craft.wash(Color(["436570","82432e","426457","913b26","396779"][style]))
	var glass_frame := StandardMaterial3D.new()
	glass_frame.albedo_color = Color(0.16, 0.11, 0.07)

	_solid(Vector3(0,1.2,-1.84), Vector3(3.4,2.4,0.16), plaster)
	_solid(Vector3(0,2.28,1.84), Vector3(1.34,0.24,0.16), plaster)
	for side in [-1,1]:
		_solid(Vector3(side*1.62,1.2,0), Vector3(0.16,2.4,3.8), plaster)
		_solid(Vector3(side*1.18,1.2,1.84), Vector3(1.04,2.4,0.16), plaster)
		_add_box(self,Vector3(side*1.18,0.13,1.89),Vector3(1.04,0.26,0.17),stone)
	_add_box(self,Vector3(0,0.01,0),Vector3(3.36,0.05,3.8),wood)
	_add_box(self,Vector3(0,0.046,0),Vector3(1.55,0.02,2.12),shutters)
	_solid(Vector3(-0.72,0.38,-1.32),Vector3(1.42,0.76,0.65),wood)
	_add_box(self,Vector3(-0.8,0.92,-1.3),Vector3(0.18,0.32,0.18),$WindowLeft.get_active_material(0))
	var light := OmniLight3D.new()
	light.position = Vector3(-0.8,1.27,-1.3)
	light.light_color = Color("ffbc75")
	light.omni_range = 3.75
	add_child(light)
	for sign_x in [-1,1]:
		var door := AnimatableBody3D.new()
		door.name = "DoorLeft" if sign_x < 0 else "DoorRight"
		door.sync_to_physics = false
		door.position = Vector3(sign_x*0.33,1.075,1.84)
		add_child(door)
		doors.append(door)
		var panel := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = Vector3(0.66,2.15,0.12)
		panel.shape = bounds
		door.add_child(panel)
		_add_box(door,Vector3.ZERO,bounds.size,wood)
		var door_detail := Craft.new()
		for i in 5:
			var x := (i-2)*.126
			door_detail.plank(Vector3(x,-1.058,.066),Vector3(x,1.058,.066),.121,.038,Color("865439").lightened(.02*(i%3)))
		for y in [-.79,.79]:
			door_detail.plank(Vector3(-.324,y,.103),Vector3(.324,y,.103),.038,.092,Color("3c322e"))
			for x in [-.26,.26]:
				door_detail.rod(Vector3(x,y,.115),Vector3(x,y,.137),.026,Color("dc9a47"))
		door_detail.hoop(Vector3(-.19*sign_x,-.084,.16),Vector3.BACK,.086,.017,Color("d18a3c"))
		door_detail.mount(door,"Ironwork")
		for y in [-0.8,0.8]:
			_add_box(door,Vector3(0,y,0),Vector3(0.65,0.09,0.15),glass_frame)
		_add_box(door,Vector3(-sign_x*0.19,-0.05,0),Vector3(0.1,0.12,0.22),$WindowLeft.get_active_material(0))
	doorway.install(self,doors,0.66)
	for z in [-1.93, 1.93]:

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
			_add_box(self, Vector3(x + side * 0.45, 1.35, 1.98), Vector3(0.17, 0.82, 0.095), shutters)
	_add_box(self, Vector3(0, 2.21, 1.99), Vector3(1.54, 0.12, 0.16), wood)
	var tiles := Color(["855341","54717b","b05333","455675","9c4431"][style])
	var rise := 1.46+.151*style
	Roof.new(seed_value).build(self,1.74,1.94,2.38,rise,tiles,dye,style!=1)
	var detail := Craft.new(seed_value)
	for side in [-1,1]:
		var x:float = 1.12*side
		_add_box(self,Vector3(.715*side,1.08,1.97),Vector3(.109,2.16,.15),wood)
		_add_box(self,Vector3(x,.932,2.079),Vector3(.85,.142,.32),shutters)
		_add_box(self,Vector3(1.66*side,.242,0),Vector3(.239,.49,3.82),stone)
		for z in [-.74,.74]:
			_add_box(self,Vector3(side*1.72,1.39,z),Vector3(.1,1.01,.87),wood)
			_add_box(self,Vector3(side*1.76,1.39,z),Vector3(.064,.86,.725),panes)
			_add_box(self,Vector3(side*1.8,1.39,z),Vector3(.065,.89,.058),wood)
			_add_box(self,Vector3(side*1.8,1.44,z),Vector3(.065,.061,.82),wood)
			_add_box(self,Vector3(side*1.8,.907,z),Vector3(.34,.085,1.026),shutters)
		for j in 9:
			var flower := Vector3(x-.34+j*.085,1.06+detail.rng.randf_range(0,.125),2.136)
			detail.cushion(flower-Vector3.UP*.085,Vector3(.079,.149,.069),Color("3f753c"),5)
			detail.cushion(flower,Vector3(.059,.061,.056),Color("f9d482") if j%3 else Color("f86445"),5)
		for z in [-1.92,1.96]:
			detail.plank(Vector3(side*1.66,1.71,z),Vector3(side*.98,2.39,z),.092,.121,WOOD_COLOR)
	_add_box(self,Vector3(0,.242,-1.89),Vector3(3.45,.49,.24),stone)
	for x in [-.88,.88]:
		_add_box(self,Vector3(x,1.35,-1.953),Vector3(.856,.946,.11),wood)
		_add_box(self,Vector3(x,1.35,-2.02),Vector3(.723,.813,.067),panes)
		_add_box(self,Vector3(x,1.35,-2.07),Vector3(.081,.93,.08),wood)
		_add_box(self,Vector3(x,1.35,-2.07),Vector3(.844,.086,.08),wood)
		_add_box(self,Vector3(x,.86,-2.047),Vector3(1.11,.14,.26),shutters)
	var attic := Vector3(0,2.39+rise*.39,2.02)
	detail.rod(attic,attic+Vector3.BACK*.09,.306,WOOD_COLOR,16)
	detail.hoop(attic+Vector3.BACK*.109,Vector3.BACK,.261,.034,Color("af7754"))
	detail.rod(attic+Vector3.BACK*.136,attic+Vector3.BACK*.148,.222,Color("ffbf65"),16)
	for axis in [Vector3.UP,Vector3.RIGHT]:
		detail.rod(attic+Vector3.BACK*.157-axis*.23,attic+Vector3.BACK*.157+axis*.23,.024,WOOD_COLOR)
	for j in 6:
		detail.vine(Vector3(-1.8,2.394,1.65-.19*j),detail.rng.randf_range(.35,1.17),Color("538341"))
	for j in 3:
		var pot := Vector3(1.36+j*.22,0,2.29+.14*sin(j))
		detail.rod(pot,pot+Vector3.UP*.31,.114,Color("b35c38"),11,.168)
		detail.hoop(pot+Vector3.UP*.3,Vector3.UP,.17,.023,Color("db8e51"))
		for k in 9:
			var a := 2.4*k
			var tip := pot+Vector3(cos(a)*.22,.56+.131*sin(k),sin(a)*.22)
			var root := pot+Vector3.UP*.29
			detail.tri(root,root.lerp(tip,.59)+Vector3(-sin(a)*.082,.075,cos(a)*.082),tip,Color("628445"))
	detail.mount(self,"Garden")
	# Furniture set back from the swing of the door.
	_add_box(self,Vector3(1.01,.24,-.57),Vector3(.84,.47,1.99),wood)
	_add_box(self,Vector3(1.01,.52,-.57),Vector3(.86,.16,1.94),shutters)
	_add_box(self,Vector3(1.01,.639,-1.21),Vector3(.7,.125,.38),plaster)


func _add_box(parent: Node3D, position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = box
	instance.position = position
	parent.add_child(instance)
	return instance
