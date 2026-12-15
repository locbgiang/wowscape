extends Node3D


func _ready() -> void:
	_create_skyline()
	_seabirds()
	add_child(preload("res://scripts/world/uplands.gd").new())
	_willow_groves()
	_style_signs.call_deferred()
	add_child(preload("res://scripts/world/quayside.gd").new())


var grass_material := ShaderMaterial.new()
@onready var traveler: CharacterBody3D = $"../Player"


func plant_verges(lanes:RefCounted) -> void:
	grass_material.shader = preload("res://art/meadow.gdshader")
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_normal(Vector3.UP)
	for i in 8:
		var angle := i*2.4
		var axis := Vector3(cos(angle),0,sin(angle))
		var stem := axis*(.033+i*.016)
		var side := axis.cross(Vector3.UP)*.022
		var mid := stem+Vector3.UP*.138+axis*.026
		var tip := stem+Vector3.UP*(.292+.072*sin(angle*4.1))+axis*.093
		for v in [stem-side,stem+side,mid-side*.71,mid-side*.71,stem+side,mid+side*.71,mid-side*.71,mid+side*.71,tip]:
			surface.add_vertex(v)
	var mesh := surface.commit()
	mesh.surface_set_material(0, grass_material)
	var patches := MultiMesh.new()
	patches.transform_format = MultiMesh.TRANSFORM_3D
	patches.use_colors = true
	patches.mesh = mesh
	patches.instance_count = 21200
	var random := RandomNumberGenerator.new()
	random.seed = 8675309
	var clear_areas := [Rect2(-17.1,-5.4,7.1,6.9),Rect2(-25,-7,6,7),Rect2(-2.35,-6.95,6.5,7.29),
		Rect2(9.39,-9.7,7.2,7.9),Rect2(5.57,3.31,8.94,8.29),Rect2(21.94,1.44,6.22,8.21),
		Rect2(17.9,-10.4,10.2,6.2),Rect2(-34.6,3.38,9.2,7.25)]
	for house in get_tree().get_nodes_in_group("doorways"):
		var center:Vector3 = house.get_parent().global_position
		clear_areas.append(Rect2(center.x-2.24,center.z-2.24,4.48,4.48))
	var index := 0
	for attempt in 36000:
		if index>=patches.instance_count: break
		var point := Vector2(random.randf_range(-43.7,39.9),random.randf_range(-14.52,11.88))
		if lanes.wear(point)>.2 or clear_areas.any(func(area:Rect2)->bool:return area.has_point(point)):
			continue
		var scale_factor := random.randf_range(0.64, 1.45)
		var basis := Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor)
		patches.set_instance_transform(index, Transform3D(basis, Vector3(point.x, 0.015, point.y)))
		var variation := random.randf_range(0.0, 0.09)
		patches.set_instance_color(index, Color(0.103 + variation, 0.314 + variation, 0.036 + variation))
		index += 1
	patches.visible_instance_count = index
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = patches
	_wildflowers(random, patches)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _create_skyline() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 439
	var hill := SphereMesh.new()
	hill.radial_segments = 10
	hill.rings = 5
	hill.radius = 1.0
	hill.height = 2.0
	# Stagger two ridgelines beyond the playable boundaries, leaving a saddle behind the keep.
	for layer in 2:
		for i in range(-6, 7):
			var x := i * 17.0 + random.randf_range(-5, 5)
			var height := random.randf_range(12, 19) + layer * 6
			if absf(x + 9) < 25:
				height *= 0.53
			var color := Color("427568") if layer == 0 else Color("567692")
			var mountain := _scenery(hill, Vector3(x, -7, -69 - layer * 35 + random.randf_range(-5, 5)), color)
			mountain.scale = Vector3(random.randf_range(16, 27), height, 15)
			mountain.rotation.z = random.randf_range(-0.34, 0.34)


func _scenery(mesh: Mesh, location: Vector3, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = location
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance


func _wildflowers(random: RandomNumberGenerator, grass: MultiMesh) -> void:
	# Reuse planted locations to keep the walkways and gathering spots clear.
	var flowers := MultiMesh.new()
	flowers.transform_format = MultiMesh.TRANSFORM_3D
	flowers.use_colors = true
	var petals := SurfaceTool.new()
	petals.begin(Mesh.PRIMITIVE_TRIANGLES)
	petals.set_normal(Vector3.UP)
	var center := Vector3(0, 0.309, 0)
	for i in 10:
		var a := TAU * i / 10
		var b := TAU * (i + 1) / 10
		petals.add_vertex(center)
		petals.add_vertex(center + Vector3(cos(a), 0.52, sin(a)) * (0.093 if i % 2 else 0.034))
		petals.add_vertex(center + Vector3(cos(b), 0.52, sin(b)) * (0.034 if i % 2 else 0.093))
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	flowers.mesh = petals.commit()
	flowers.mesh.surface_set_material(0, material)
	flowers.instance_count = floori(grass.visible_instance_count / 8.0)
	var colors := [Color("ffb13a"), Color("fff5cf"), Color("f57e68"), Color("b59aff")]
	for i in flowers.instance_count:
		var transform := grass.get_instance_transform(i * 8)
		var patch := floori(transform.origin.x * 0.5) + floori(transform.origin.z * 0.6)
		transform.basis = transform.basis.rotated(Vector3.RIGHT, random.randf_range(-0.25, 0.25))
		flowers.set_instance_transform(i, transform)
		flowers.set_instance_color(i, colors[posmod(patch, colors.size())])
	var bed := MultiMeshInstance3D.new()
	bed.multimesh = flowers
	bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bed)


func _style_signs() -> void:
	# Keep distant lettering out of both the skyline and the overhead map.
	for sign_node: Label3D in get_parent().find_children("*", "Label3D", true, false):
		sign_node.modulate = Color("fff1c4")
		sign_node.outline_modulate = Color("112435")
		sign_node.visibility_range_end = 18.0
		sign_node.visibility_range_end_margin = 1.0
		sign_node.font_size = mini(sign_node.font_size, 26)
		sign_node.outline_size = 6


func _willow_groves() -> void:
	var rng := RandomNumberGenerator.new()
	const KEEP := preload("res://scripts/world/starter_landmarks.gd").KEEP_HEIGHT
	rng.seed = 902
	for center in [
		Vector3(-18.4,0,-13.2), Vector3(4.35,0,-13.2), Vector3(6.2,0,-9.8),
		Vector3(17.85,0,-10.5), Vector3(2.6,0,8.76), Vector3(-17.4,0,7.53),
		Vector3(0.3,KEEP,-33), Vector3(0.4,KEEP,-40), Vector3(-12,KEEP,-44.9)
	]:
		for i in 3:
			var base: Vector3 = center + Vector3((i-1)*1.28,0,0.68*cos(3*i))
			preload("res://scripts/gameplay/tree.gd").plant(self,"Willow",base,rng.randf_range(2.6,4.5),i)


var gulls: Array[MeshInstance3D] = []
var breeze := 0.0


func _seabirds() -> void:
	var bird := SurfaceTool.new()
	bird.begin(Mesh.PRIMITIVE_TRIANGLES)
	bird.set_normal(Vector3.UP)
	for side in [-1,1]:
		var elbow := Vector3(0.39*side,0.12,0.16)
		var back := Vector3(0.43*side,0.08,-0.075)
		var wingtip := Vector3(0.8*side,-0.06,-0.27)
		var tail := Vector3(0.11*side,0,-0.32)
		bird.set_color(Color("fff8ea"))
		for v in [Vector3.FORWARD*0.25,Vector3.BACK*0.33,elbow, elbow,back,Vector3.FORWARD*0.25, elbow,wingtip,back, Vector3.ZERO,tail,Vector3.FORWARD*0.32]:
			bird.add_vertex(v)
		bird.set_color(Color("1c3446").srgb_to_linear())
		for v in [elbow.lerp(wingtip,0.61),wingtip,back.lerp(wingtip,0.52)]:
			bird.add_vertex(v)
	var material := ShaderMaterial.new()
	material.shader = preload("res://art/gulls.gdshader")
	bird.set_material(material)
	var mesh := bird.commit()
	for i in 9:
		var gull := MeshInstance3D.new()
		gull.mesh = mesh
		gull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(gull)
		gulls.append(gull)


func _process(delta: float) -> void:
	grass_material.set_shader_parameter("traveler",traveler.global_position)
	breeze += delta
	for i in gulls.size():
		var a := breeze*(0.16+i*0.004)+i*0.23+floori(i/3.0)*2.2
		var radius := 18.0+i
		var gull := gulls[i]
		gull.position = Vector3(-5+radius*cos(a),6.6+i*0.57+cos(a*3),12+radius*sin(a))
		gull.rotation = Vector3(0,-a,0.21*sin(a*2))
