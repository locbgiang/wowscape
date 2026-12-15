extends "res://art/craft.gd"

const BARK := Color("73402d")
const GOLD := Color("efb645")
const STRAW := Color("ffd376")
const HAY := Color("ce8837")


func field(parent:Node3D, at:Vector3, plot:Vector2, leafy:bool) -> void:
	var root := Node3D.new()
	root.position = at
	root.name = "Kitchen garden" if leafy else "Barley"
	parent.add_child(root)
	var w := plot.x*.5
	var d := plot.y*.5
	var rows := floori(plot.y/(.67 if leafy else .39))
	var step := plot.y/rows
	for row in rows:
		var z := -d+step*(row+.5)
		var start := -w+rng.randf_range(-.04,.13)
		var end := w+rng.randf_range(-.1,.06)
		var soil := Color("754329").lightened(rng.randf_range(0,.075))
		for side in [-1,1]:
			var v: float = z+side*step*.51
			quad(Vector3(start,.01,v),Vector3(end,.01,v),Vector3(end,.09,z),Vector3(start,.09,z),soil)
		if leafy:
			for i in floori(plot.x/.53):
				var p := Vector3(start+.23+i*.53,.166,z+rng.randf_range(-.07,.07))
				for j in 9:
					var axis := Vector3(cos(j*2.4),0,sin(j*2.4))
					var wing := axis.cross(Vector3.UP)*.104
					var mid := p+axis*.115+Vector3.UP*(.13+.036*sin(j*7))
					var tip := mid+axis*.139+Vector3.UP*rng.randf_range(-.084,.07)
					var hue := Color("45805b").lightened(rng.randf_range(0,.27))
					quad(p,mid+wing,tip,mid,hue)
					quad(p,mid,tip,mid-wing,hue.darkened(.18))
				cushion(p+Vector3.UP*.103,Vector3.ONE*.123,Color("aed361"),6)
		else:
			for i in floori(plot.x*12):
				var x := start+rng.randf_range(.03,end-start)
				var foot := Vector3(x,.065,z+rng.randf_range(-.179,.179))
				var height := rng.randf_range(.59,.94)+.08*sin(x+z*2.1)
				var head := foot+Vector3(.083*sin(z*3.+x)+.037,height,rng.randf_range(-.082,.082))
				var hue := STRAW.lerp(HAY,rng.randf())
				var tip := head+Vector3(.043,.194,0)
				for axis in [Vector3.RIGHT,Vector3.BACK]:
					tri(foot-axis*.017,foot+axis*.017,tip,hue)
					tri(foot,head.lerp(foot,.44)+axis*.042,head+axis*.157,Color("b59d3c"))
					quad(head,head.lerp(tip,.43)+axis*.039,tip,head.lerp(tip,.54)-axis*.038,hue.lightened(.14))
					tri(tip-axis*.011,tip+axis*.011,tip+Vector3(.021,.086,0),STRAW)
	var crops := mount(root,"Crop rows")
	var wind := ShaderMaterial.new()
	wind.shader = preload("res://art/barley.gdshader")
	crops.material_override = wind
	tool = SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for s in [-1,1]:
		var last := Vector3(s*(w+.165),0,-d)
		var spans := ceili(d)
		for i in spans+1:
			var p := Vector3(s*(w+.165),0,-d+i*2*d/spans)
			var top := p+Vector3(.056*sin(i*19),rng.randf_range(.87,1.04),0)
			rod(p,top,.098,BARK,6,.074)
			rod(top,top+Vector3.UP*.024,.074,Color("bd8041"),6)
			if i>0:
				for y in [.32,.72]:
					plank(last+Vector3.UP*y,p+Vector3.UP*(y+.058*sin(i)),.067,.091,BARK)
			last = p
	if not leafy:
		for i in 3:
			var p := Vector3(w-1.2-i*.61,0,d-.37)
			rod(p,p+Vector3.UP*.94,.395,HAY,11,.194)
			rod(p+Vector3.UP*.83,p+Vector3.UP*1.36,.171,STRAW,11,.329)
			hoop(p+Vector3.UP*.8,Vector3.UP,.231,.035,BARK)
	mount(root,"Field fence")


func mill(tower:Node3D, sails:Node3D) -> void:
	for y in [.23,2.24,3.11,4.5]:
		hoop(Vector3.UP*y,Vector3.UP,1.395-.089*y,.065,BARK,24)
	for i in 12:
		var axis := Vector3(cos(i*PI/6),0,sin(i*PI/6))
		var a := Vector3.UP*2.35
		var next := Vector3(cos((i+1)*PI/6),0,sin((i+1)*PI/6))
		quad(a+axis*1.12,a+axis*1.6,a+next*1.6,a+next*1.12,Color("91613f"))
		rod(a+axis*1.57,a+axis*1.57+Vector3.UP*.57,.05,BARK)
		rod(a+axis*1.55,a+axis*1.21-Vector3.UP*.65,.051,BARK)
	hoop(Vector3.UP*2.91,Vector3.UP,1.57,.045,BARK,12)
	for side in [-1,1]:
		for y in [1.47,3.59]:
			var point := Vector3(side*(1.401-y*.089),y,0)
			var axis:Vector3 = Vector3.RIGHT*side
			rod(point,point+axis*.062,.329,BARK,14)
			rod(point,point+axis*.082,.261,Color("ffc66e"),14)
			for v in [Vector3.UP,Vector3.BACK]:
				rod(point+axis*.095-v*.27,point+axis*.095+v*.27,.029,BARK)
	rod(Vector3.UP*5.89,Vector3.UP*6.51,.073,BARK)
	tri(Vector3.UP*6.51,Vector3.UP*6.08,Vector3(1.23,6.31,.15),Color("bf4127"))
	mount(tower,"Mill gallery")
	var rotor := preload("res://art/craft.gd").new()
	rotor.rod(Vector3.FORWARD*.103,Vector3.BACK*.32,.286,BARK,12)
	rotor.rod(Vector3.BACK*.32,Vector3.BACK*.45,.147,GOLD,12)
	for i in 4:
		rotor.frame = Transform3D(Basis(Vector3.BACK,i*PI/2),Vector3.ZERO)
		rotor.rod(Vector3.ZERO,Vector3.UP*3.28,.095,BARK,7,.05)
		for j in 10:
			var p := Vector3.UP*(.79+j*.27)
			rotor.rod(p,p+Vector3.RIGHT*.72,.028,BARK,5)
			if j == 9: break
			for k in 4:
				var a := p+Vector3(k*.159+.04,0,.078+.106*sin(PI*k/4))
				var b := p+Vector3((k+1)*.159+.04,0,.078+.106*sin(PI*(k+1)/4))
				rotor.quad(a,a+Vector3.UP*.26,b+Vector3.UP*.26,b,Color("f5dbab") if j%3 else Color("dc995d"))
	rotor.mount(sails,"Reefed linen")
