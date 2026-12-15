extends Node3D

var rng := RandomNumberGenerator.new()
var surface := SurfaceTool.new()


func _ready() -> void:
	rng.seed = 9426
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Folded ridges, with an open valley behind the keep.
	for side in [-1,1]:
		for i in 8:
			var x: float = -9 + side*(26+i*12)
			var h := rng.randf_range(20,37) + minf(i*2,10)
			_peak(Vector3(x,-4,-81+rng.randf_range(-7,7)),h)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1
	surface.generate_normals()
	surface.set_material(mat)
	var ridge := MeshInstance3D.new()
	ridge.mesh = surface.commit()
	add_child(ridge)


func _triangle(a: Vector3,b: Vector3,c: Vector3,tint: Color) -> void:
	surface.set_color(tint.srgb_to_linear())
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)


func _peak(center: Vector3, height: float) -> void:
	var previous := PackedVector3Array()
	var drift := rng.randf_range(-8,8)
	for layer in [0.0,0.43,0.69,0.83,1.0]:
		var ring := PackedVector3Array()
		for i in 12:
			var a := TAU*i/12
			var r: float = (1.0-layer)*rng.randf_range(16,34)
			var y: float = layer*height + (rng.randf_range(-3,3) if r > 0 else 0.0)
			ring.append(center+Vector3(r*cos(a)+drift*layer, y, r*sin(a)*0.7))
		if previous.size():
			for i in 12:
				var shade := Color("526c82") if layer < 0.8 else Color("7e9aab")
				if layer == 1.0 and height > 36:
					shade = Color("e2f2f4")
				shade = shade.darkened(rng.randf()*0.18)
				_triangle(previous[i-1],previous[i],ring[i],shade)
				if layer < 1.0:
					_triangle(previous[i-1],ring[i],ring[i-1],shade.lightened(0.044))
		previous = ring
