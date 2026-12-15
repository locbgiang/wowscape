extends Node3D


func _ready() -> void:
	var grass_material := StandardMaterial3D.new()
	grass_material.vertex_color_use_as_albedo = true
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	grass_material.roughness = 1.0
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_normal(Vector3.UP)
	for angle in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var side := Vector3(cos(angle), 0.0, sin(angle)) * 0.035
		surface.add_vertex(-side)
		surface.add_vertex(side)
		surface.add_vertex(Vector3(0.04 * cos(angle), 0.25, 0.04 * sin(angle)))
	var mesh := surface.commit()
	mesh.surface_set_material(0, grass_material)
	var patches := MultiMesh.new()
	patches.transform_format = MultiMesh.TRANSFORM_3D
	patches.use_colors = true
	patches.mesh = mesh
	patches.instance_count = 180
	var random := RandomNumberGenerator.new()
	random.seed = 8675309
	var clear_areas := [
		Rect2(-14.6, -2.7, 14.5, 2.5),
		Rect2(-1.5, -9.0, 2.7, 8.2),
		Rect2(-9.3, -2.0, 2.6, 13.5),
		Rect2(-15.9, -4.1, 3.8, 4.2),
		Rect2(-9.9, -11.8, 3.8, 4.2),
		Rect2(-16.0, 4.0, 14.0, 8.0),
	]
	for index in range(patches.instance_count):
		var point := Vector2(random.randf_range(-15.6, 1.5), random.randf_range(-11.5, 11.5))
		while clear_areas.any(func(area: Rect2) -> bool: return area.has_point(point)):
			point = Vector2(random.randf_range(-15.6, 1.5), random.randf_range(-11.5, 11.5))
		var scale_factor := random.randf_range(0.65, 1.3)
		var basis := Basis(Vector3.UP, random.randf_range(0.0, TAU)).scaled(Vector3.ONE * scale_factor)
		patches.set_instance_transform(index, Transform3D(basis, Vector3(point.x, 0.015, point.y)))
		var variation := random.randf_range(0.0, 0.09)
		patches.set_instance_color(index, Color(0.19 + variation, 0.34 + variation, 0.11 + variation * 0.6))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = patches
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
