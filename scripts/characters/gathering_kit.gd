extends Node3D

var hero: CharacterBody3D
var rig: Skeleton3D
var joint: int
var grip: Vector3
var chopper := Node3D.new()
var pick := Node3D.new()
var net := Node3D.new()
var pole := Node3D.new()
var line: MeshInstance3D
var bobber: MeshInstance3D
var clock := 0.0


func piece(parent: Node3D, mesh: PrimitiveMesh, tint: String, at: Vector3) -> MeshInstance3D:
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(tint)
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = paint
	obj.position = at
	parent.add_child(obj)
	return obj


func shaft(parent: Node3D, length: float, width: float, y: float, color: String) -> MeshInstance3D:
	var stick := CylinderMesh.new()
	stick.radial_segments = 8
	stick.top_radius = width*0.8
	stick.bottom_radius = width
	stick.height = length
	return piece(parent,stick,color,Vector3.UP*y)


func setup(player: CharacterBody3D) -> void:
	hero = player
	rig = hero.model.find_children("*","Skeleton3D",true,false)[0]
	joint = rig.find_bone("forearm.R")
	grip = rig.get_bone_global_rest(joint).affine_inverse() * Vector3(0.325,0.738,0.028)
	for tool in [pick,chopper,pole,net]:
		add_child(tool)
		tool.hide()
		shaft(tool,0.87,0.034,0.23,"854427")
		shaft(tool,0.09,0.046,0.54,"ffc269")
		shaft(tool,0.08,0.042,-0.12,"47302b")
	shaft(net,0.65,0.025,0.95,"d69650")
	for i in 5:
		var hoop := TorusMesh.new()
		hoop.outer_radius = 0.34 - 0.052*i
		hoop.inner_radius = hoop.outer_radius-0.018
		piece(net,hoop,"ffcc81" if i==0 else "9be2dd",Vector3(i*0.09,1.58,0)).rotation.z = PI/2
	for i in 12:
		var a := TAU*i/12
		var strand := shaft(net,0.44,0.009,1.58,"9be2dd")
		var radial := Vector3(0,cos(a),sin(a))
		strand.position += Vector3.RIGHT*0.18 + radial*0.23
		strand.quaternion = Quaternion(Vector3.UP,(Vector3.RIGHT*0.36-radial*0.21).normalized())
	shaft(pole,1.25,0.023,1.245,"d69650")
	shaft(pole,0.05,0.021,1.87,"ffdc70")
	var wedge := PrismMesh.new()
	wedge.size = Vector3(0.28,0.29,0.1)
	piece(chopper,wedge,"d2e1d6",Vector3(0,0.69,0.09)).rotation.y = PI/2
	for side in [-1,1]:
		var point := CylinderMesh.new()
		point.height = 0.32
		point.top_radius = 0.009
		point.bottom_radius = 0.088
		point.radial_segments = 5
		piece(pick,point,"97b1be",Vector3(0,0.67,side*0.13)).rotation.x = side*1.82
	line = shaft(self,1.0,0.006,0,"fff4c8")
	var ball := SphereMesh.new()
	ball.radius = 0.074
	ball.height = 0.18
	bobber = piece(self,ball,"ff4c22",Vector3.ZERO)
	shaft(bobber,0.145,0.025,0.123,"fff5c8")
	hide()


func _process(delta: float) -> void:
	clock += delta
	visible = hero.fishing or is_instance_valid(hero.chopping_tree) or is_instance_valid(hero.demo.mining)
	var gear: Dictionary = hero.model.get_node("Character").gear
	for part in ["sword","shield"]:
		if gear.has(part):
			gear[part].visible = not (visible or hero.climbing or hero.vault_time > 0 or hero.gliding or hero.swimming)
	if not visible:
		return
	chopper.visible = is_instance_valid(hero.chopping_tree)
	pick.visible = is_instance_valid(hero.demo.mining)
	net.visible = hero.fishing and hero.active_fishing_spot.get_meta("species") == "shrimp"
	pole.visible = hero.fishing and not net.visible
	line.visible = pole.visible
	bobber.visible = pole.visible
	var pose := rig.get_bone_global_pose(joint)
	global_position = rig.to_global(pose*grip)
	global_basis = hero.model.global_basis.orthonormalized()
	if net.visible:
		net.rotation.x = 1.98+0.24*sin(clock*3)
	elif pole.visible and is_instance_valid(hero.active_fishing_spot):
		pole.rotation.x = 0.95 + 0.15*sin(clock*2.6)
		var tip := pole.to_global(Vector3.UP*1.89)
		var end: Vector3 = hero.active_fishing_spot.global_position + Vector3.UP*(sin(clock*4)*0.045-0.049)
		bobber.global_position = end
		line.global_position = (tip+end)*0.5
		line.global_basis = Basis(Quaternion(Vector3.UP,(end-tip).normalized())).scaled_local(Vector3(1,tip.distance_to(end),1))
	else:
		var active := pick if pick.visible else chopper
		active.rotation.x = clampf((1.34-global_position.y)*1.5+0.55,-0.68,1.48)
