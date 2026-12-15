extends Node3D

var boats: Array[Node3D] = []
var tide := 0.0


func _ready() -> void:
	_rig_boat()
	boats.append($Boat)
	# Distant fishing craft stay beyond the swimmable harbor.
	for berth in [Vector3(13, 0.2, -18), Vector3(27, 0.2, 8), Vector3(32, 0.2, -4)]:
		var boat := $Boat.duplicate() as Node3D
		boat.position = berth
		boat.rotation.y = sin(berth.x) * 1.2
		boat.scale = Vector3.ONE * 1.65
		add_child(boat)
		boats.append(boat)
	# Keep the collision at the mean waterline while the visual hull rocks.
	# Only this dinghy is inside the playable bay.
	var moored := StaticBody3D.new()
	moored.name = "MooredHull"
	moored.position = $Boat.position
	add_child(moored)
	var shape := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	var vertices := PackedVector3Array()
	for i in 8:
		var a := TAU*i/8
		vertices.append(Vector3(1.8*cos(a),.32,.7*sin(a)))
		vertices.append(Vector3(1.17*cos(a),-.33,.455*sin(a)))
	hull.points = vertices
	shape.shape = hull
	moored.add_child(shape)
	_add_planks($Deck, 7.0, 2.3, 0.105)
	_add_planks($Ramp, 3.2, 2.3, 0.095)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.18, 0.09)
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.18, 0.19, 0.17)
	_mooring_posts(wood,iron)
	_add_barrel(Vector3(0.4, 0.0, 1.8), wood, iron)
	_add_barrel(Vector3(-0.2, 0.0, 1.85), wood, iron)


func _process(delta: float) -> void:
	tide += delta
	for i in boats.size():
		boats[i].position.y = 0.2 + 0.045 * sin(tide * 1.8 + i)
		boats[i].rotation.x = 0.06 * sin(tide * 1.35 + i)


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


func _rig_boat() -> void:
	# Shape two bowed sails around the mast. Duplicate the finished boat for the fleet.
	var cloth := StandardMaterial3D.new()
	cloth.vertex_color_use_as_albedo = true
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1, 1]:
		for row in 10:
			surface.set_color(Color("da5237") if row in [1, 7] else Color("ffedb9"))
			for column in 6:
				for offset in [Vector2.ZERO, Vector2.DOWN, Vector2.RIGHT, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
					var u: float = (column + offset.x) / 6.0
					var v: float = (row + offset.y) / 10.0
					var width := 1.46 if side > 0 else 1.04
					var height := 1.81 if side > 0 else 1.46
					var billow := sin(PI*u) * (1.0 - v)
					surface.add_vertex(Vector3(side * (0.08 + u * width * (1.0 - v * 0.96)), 0.64 + v * height + u * 0.12, 0.29 * billow))
	surface.generate_normals()
	$Boat/Sail.transform = Transform3D.IDENTITY
	$Boat/Sail.mesh = surface.commit()
	$Boat/Sail.material_override = cloth
	$Boat/Mast.scale.y = 1.96
	$Boat/Mast.position.y = 1.33
	for layer in [[0.324, Color("ffbc5b")], [0.37, Color("185963")]]:
		var rim := MeshInstance3D.new()
		rim.mesh = $Boat/Hull.mesh
		rim.scale = Vector3(1.85, 0.1, 0.733)
		rim.position.y = layer[0]
		var paint := StandardMaterial3D.new()
		paint.albedo_color = layer[1]
		rim.material_override = paint
		$Boat.add_child(rim)


func _mooring_posts(wood: Material, iron: Material) -> void:
	var rope := StandardMaterial3D.new()
	rope.albedo_color = Color("daae68")
	var light := StandardMaterial3D.new()
	light.albedo_color = Color("ffdf80")
	light.emission_enabled = true
	light.emission = Color("ffb534")
	light.emission_energy_multiplier = 1.6
	for side in [-1,1]:
		for i in 4:
			var x := 2.97+i*2.32
			var foot := Vector3(x,0,side*1.16)
			for part in [[0.51,0.126,1.34,wood],[1.17,0.15,0.08,iron],[0.96,0.144,0.145,rope],[0.36,0.153,0.08,iron]]:
				_post(foot,part)
			if i == 0 or i == 3:
				_post(foot,[1.39,0.135,0.36,light])
				_post(foot,[1.59,0.19,0.096,iron])
				_post(foot,[1.67,0.055,0.13,rope])
			if i == 3:
				continue
			var last := foot+Vector3.UP*0.95
			for step in range(1,9):
				var u := step/8.0
				var end := foot+Vector3(2.32*u,0.95-0.21*sin(PI*u),0)
				var cord := _post((last+end)*0.5,[0.0,0.03,last.distance_to(end)+0.009,rope])
				cord.rotation.z = atan2(end.y-last.y,end.x-last.x)-PI/2
				last = end


func _post(at: Vector3, part: Array) -> MeshInstance3D:
	var cylinder := CylinderMesh.new()
	cylinder.radial_segments = 10
	cylinder.top_radius = part[1]
	cylinder.bottom_radius = part[1]
	cylinder.height = part[2]
	cylinder.material = part[3]
	var obj := MeshInstance3D.new()
	obj.mesh = cylinder
	obj.position = at+Vector3.UP*part[0]
	add_child(obj)
	return obj
