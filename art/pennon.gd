extends MeshInstance3D

# Inextensible scarf. Store particles in world space so the tail trails turns.
const COUNT := 13
const STEP := .063
var points := PackedVector3Array()
var before := PackedVector3Array()
var cloth := ImmediateMesh.new()
var rig: Skeleton3D
var spine: int
var pin: Vector3
var time := 0.
var last_step := .0167


func _ready() -> void:
	rig = get_parent().rig
	spine = rig.find_bone("spine")
	pin = rig.get_bone_global_rest(spine).affine_inverse()*Vector3(-.057,1.565,-.113)
	mesh = cloth
	var dye := StandardMaterial3D.new()
	dye.cull_mode = BaseMaterial3D.CULL_DISABLED
	dye.vertex_color_use_as_albedo = true
	dye.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	dye.roughness = 1.
	material_override = dye
	extra_cull_margin = 2.


func _process(delta: float) -> void:
	if delta <= 0. or not is_visible_in_tree(): return
	time += delta
	var anchor := rig.global_transform * (rig.get_bone_global_pose(spine)*pin)
	var back := -global_basis.z.normalized()
	var across := global_basis.x.normalized()
	if points.is_empty() or points[0].distance_to(anchor) > 1.3:
		points.resize(COUNT)
		for i in COUNT:
			points[i] = anchor + (back+Vector3.DOWN).normalized()*i*STEP
		before = points.duplicate()
	var steps := clampi(ceili(delta*90.),1,6)
	var dt := minf(delta/steps,.01667)
	var start := points[0]
	for sub in steps:
		points[0] = start.lerp(anchor,float(sub+1)/steps)
		for i in range(1,COUNT):
			var p := points[i]
			var gust := sin(time*5.-i*.48)+.4*sin(time*8.-i*.85)
			var force := back*(5.+gust*2.)+Vector3.DOWN*14.+across*(6.*gust-3.)
			points[i] += (p-before[i])*exp(-6.*dt)*dt/last_step + force*dt*dt
			before[i] = p
		last_step = dt
		for sweep in 5:
			for i in range(1,COUNT):
				var span := points[i]-points[i-1]
				var correction := span - span.normalized()*STEP
				points[i] -= correction*(1. if i==1 else .5)
				if i>1: points[i-1] += correction*.5
				# Keep the tail outside the collar, shoulder and backpack.
				var depth := (points[i]-points[0]).dot(back)
				points[i] += back*maxf(0.,minf(.18,i*.052)-depth)
	# Project the last residual stretch out after a fast turn.
	for i in range(1,COUNT):
		points[i] = points[i-1]+(points[i]-points[i-1]).normalized()*STEP
	cloth.clear_surfaces()
	cloth.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in COUNT:
		var t := float(i)/(COUNT-1)
		var tangent := (points[mini(i+1,COUNT-1)]-points[maxi(i-1,0)]).normalized()
		var normal := tangent.cross(across).normalized()
		var side := normal.cross(tangent).rotated(tangent,t*.56*sin(time*4.-t*6.))
		cloth.surface_set_normal(global_basis.inverse()*normal)
		for sign_x in [-1,1]:
			var color := Color("ffbb55") if i==COUNT-3 else Color("ce3324") if sign_x<0 else Color("fa5425")
			cloth.surface_set_color(color.srgb_to_linear())
			var v: Vector3 = points[i]+side*sign_x*(.089-.024*t)
			if i==COUNT-1: v += tangent*.052*sign_x
			cloth.surface_add_vertex(to_local(v))
	cloth.surface_end()
