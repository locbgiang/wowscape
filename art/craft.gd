extends RefCounted

# Small architectural and landscape details share a surface per building section.
# Double sided geometry lets cloth, shingles and leaves stay thin.
var tool := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var frame := Transform3D.IDENTITY
const Paint := preload("res://art/weathered.gdshader")
static var finish: ShaderMaterial


func _init(seed_value := 76) -> void:
	rng.seed = seed_value
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)


static func wash(tint: Color) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = Paint
	surface.set_shader_parameter("pigment",tint)
	surface.set_shader_parameter("use_dye",false)
	return surface


func mount(parent: Node3D, title: String) -> MeshInstance3D:
	if not finish:
		finish = ShaderMaterial.new()
		finish.shader = Paint
	tool.generate_normals()
	var obj := MeshInstance3D.new()
	obj.mesh = tool.commit()
	obj.material_override = finish
	obj.name = title
	parent.add_child(obj)
	return obj


func tri(a: Vector3,b: Vector3,c: Vector3,hue: Color) -> void:
	tool.set_color(hue.srgb_to_linear())
	tool.add_vertex(frame*a)
	tool.add_vertex(frame*b)
	tool.add_vertex(frame*c)


func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,hue: Color) -> void:
	tri(a,b,c,hue)
	tri(a,c,d,hue)


func rod(a: Vector3,b: Vector3,r: float,hue: Color,n := 7, tip := -1.0) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.UP if absf(axis.y)<.95 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var top := tip if tip >= 0. else r
	var last := u
	for j in n:
		var angle := TAU*(j+1)/n
		var radial := cos(angle)*u+sin(angle)*v
		quad(a+last*r,a+radial*r,b+radial*top,b+last*top,hue)
		tri(b,b+last*top,b+radial*top,hue)
		tri(a,a+radial*r,a+last*r,hue)
		last = radial


func hoop(center:Vector3, axis:Vector3, radius:float, gauge:float, hue:Color, n:=16) -> void:
	var u := axis.cross(Vector3.UP if absf(axis.y)<.95 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var last := center+u*radius
	for j in n:
		var a := TAU*(j+1)/n
		var p := center+(cos(a)*u+sin(a)*v)*radius
		rod(last,p,gauge,hue,5)
		last = p


func cushion(p:Vector3,extent:Vector3,hue:Color,n:=8) -> void:
	var prev := PackedVector3Array()
	for k in 5:
		var pitch := PI*(k*.25-.5)
		var ring := PackedVector3Array()
		for j in n:
			var a := TAU*j/n
			ring.append(p+Vector3(cos(pitch)*cos(a),sin(pitch),cos(pitch)*sin(a))*extent)
		if k:
			for j in n:
				var l := (j+1)%n
				quad(prev[j],prev[l],ring[l],ring[j],hue)
		prev = ring


func plank(a:Vector3,b:Vector3,width:float,height:float,hue:Color,roll:=0.) -> void:
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.UP if absf(axis.y)<.999 else Vector3.FORWARD).normalized().rotated(axis,roll)*width*.5
	var up := side.cross(axis).normalized()*height*.5
	var v := [up+side,up-side,-up-side,-up+side]
	for j in 4:
		quad(a+v[j],a+v[j-1],b+v[j-1],b+v[j],hue)
	quad(a+v[0],a+v[1],a+v[2],a+v[3],hue)
	quad(b+v[3],b+v[2],b+v[1],b+v[0],hue)


func vine(start:Vector3,length:float,hue:Color) -> void:
	var last := start
	for j in ceili(length/.091):
		var p := start+Vector3(.075*sin(j*.9),-j*.09,.025*sin(j*1.7))
		if j:
			rod(last,p,.009,hue.darkened(.34),4)
		var s := 1 if j%2 else -1
		var tip := p+Vector3(.145*s,-.16,.021)
		var mid := p.lerp(tip,.4)
		var leaf := hue.lightened(rng.randf_range(0,.15))
		quad(p,mid+Vector3(.086*s,.034,0),tip,mid+Vector3(0,0,.064),leaf)
		quad(p,mid+Vector3(0,0,.064),tip,mid+Vector3(-.052*s,-.081,0),leaf.darkened(.23))
		last = p
