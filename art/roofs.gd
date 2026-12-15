extends "res://art/craft.gd"

const BEAM := Color("502f25")
const END := Color("9b6040")
const BRASS := Color("edb968")


# Curved eaves and a lightly sagged ridgeline. Separate overlapping tiles
# follow the curve, with chipped corners and shadowed lips at the drip edge.
func point(side:int, w:float, d:float, base:float, rise:float, t:float,z:float) -> Vector3:
	var sag := .14*pow(absf(z)/(d+.42),2)
	return Vector3(side*t*(w+.47),base+rise*(1.-t)-.28*sin(t*PI)+sag,z)


func build(parent:Node3D,w:float,d:float,base:float,rise:float,tint:Color,stucco:Color, chimney:=false) -> void:
	# Shallow convex strips follow the tile profile and close the gable ends.
	# A separate layer lets indoor camera rays pass through the cutaway.
	var shell := StaticBody3D.new()
	shell.name = "RoofCollision"
	shell.collision_layer = 4
	shell.collision_mask = 0
	parent.add_child(shell)
	for side in [-1,1]:
		for i in 4:
			var hull := ConvexPolygonShape3D.new()
			var vertices := PackedVector3Array()
			for z in [-d-.41,d+.41]:
				for u in [i*.25,(i+1)*.25]:
					var corner := point(side,w,d,base,rise,u,0)
					corner.z = z
					vertices.append(corner+Vector3.UP*.15)
					corner.y = base-.025
					vertices.append(corner)
			hull.points = vertices
			var collision := CollisionShape3D.new()
			collision.shape = hull
			shell.add_child(collision)
	var rows := ceili((w+.47)/.31)
	var columns := ceili((d+.49)*2/.31)
	var step := (d+.49)*2/columns
	for side in [-1,1]:
		for i in rows:
			var t := float(i)/rows
			var end := float(i+1)/rows
			var shade := tint.darkened(.17*t)
			var a := point(side,w,d,base,rise,t,-d-.49)
			var b := point(side,w,d,base,rise,end,-d-.49)
			var c := point(side,w,d,base,rise,end,d+.49)
			var e := point(side,w,d,base,rise,t,d+.49)
			quad(a,b,c,e,BEAM)
			for z in [-d,d]:
				var p := point(side,w,d,base,rise,t,z)
				var q := point(side,w,d,base,rise,end,z)
				quad(p,q,Vector3(q.x,base-.1,z),Vector3(p.x,base-.1,z),stucco)
				var edge := Vector3(0,0,signf(z)*.52)
				plank(p+edge,q+edge,.145,.195,BEAM)
				plank(p+edge*1.144,q+edge*1.144,.039,.055,END)
			for j in columns+1:
				var low := maxf(-d-.5,-d-.5+(j-.5*(i%2))*step)
				var high := minf(d+.5,-d-.5+(j+1-.5*(i%2))*step)
				if high-low<.03: continue
				var v := end+rng.randf_range(.063,.16)/rows
				var u := t-.018/rows
				var lip := Vector3.UP*(.133+rng.randf_range(-.013,.012))
				var p := point(side,w,d,base,rise,u,low)+Vector3.UP*.046
				var q := point(side,w,d,base,rise,u,high)+Vector3.UP*.046
				var l := point(side,w,d,base,rise,v,low+.014)+lip
				var r := point(side,w,d,base,rise,v,high-.014)+lip
				var dye := shade.lightened(rng.randf_range(0.,.092)).darkened(rng.randf_range(0.,.185))
				var mid := (l+r)*.5+Vector3(.026*side,.015,0)
				quad(p,q.lerp(p,.5),mid,l,dye)
				quad(q.lerp(p,.5),q,r,mid,dye.darkened(.044))
				var down := Vector3.DOWN*.042
				quad(l,mid,mid+down,l+down,dye.darkened(.46))
				quad(mid,r,r+down,mid+down,dye.darkened(.46))
		for z in [-d,d]:
			var end := point(side,w,d,base,rise,1.,z)+Vector3(0,0,signf(z)*.52)
			rod(end+Vector3.UP*.1,end+Vector3.UP*.22,.071,BRASS)
		for j in columns:
			var z := -d-.49+step*j
			var end := point(side,w,d,base,rise,1.,z)
			plank(end,end+Vector3.BACK*step,.14,.18,BEAM)
			if j%2 == 0:
				plank(end-Vector3.UP*.135,end+Vector3(-.53*side,-.135,0),.116,.142,END)
	for j in columns:
		var p := point(1,w,d,base,rise,0.,-d-.5+step*j)+Vector3.UP*.108
		var q := point(1,w,d,base,rise,0.,-d-.5+step*(j+1))+Vector3.UP*.108
		rod(p,q+Vector3.BACK*.014,.146,tint.lightened(.095),9,.129)
	for s in [-1,1]:
		var z:float = s*(d+.065)
		var foot := Vector3(0,base,z)
		plank(foot,foot+Vector3.UP*(rise+.06),.152,.135,BEAM)
		for sign_x in [-1,1]:
			var shoulder := point(sign_x,w,d,base,rise,.59,z)
			plank(foot+Vector3(sign_x*w*.8,0,0),foot+Vector3(0,rise*.68,0),.105,.121,BEAM)
			plank(foot+Vector3(shoulder.x,0,0),shoulder,.122,.125,END)
		for i in 4:
			vine(Vector3((w-.91+i*.21)*s,base+.08,z+s*.16),rng.randf_range(.51,1.64),Color("426432"))
	if chimney:
		var p := Vector3(w*.51,base+rise+.37,-d*.48)
		for i in 12:
			var layer := p-Vector3.UP*i*.19
			rod(layer,layer+Vector3.UP*.181,.317 if i>0 else .378,Color("876050").lightened(rng.randf_range(0,.23)),7)
		for x in [-.128,.128]:
			var pot := p+Vector3(x,.18,0)
			rod(pot,pot+Vector3.UP*.37,.112,Color("9b4831"),10,.098)
			hoop(pot+Vector3.UP*.35,Vector3.UP,.114,.026,Color("b9623d"),10)
	mount(parent,"Shingled roof")


func canopy(parent:Node3D,width:float,d:float,cloth:Color) -> void:
	var strips := 13
	for i in strips:
		var x := (float(i)/strips-.5)*width
		var delta := Vector3.RIGHT*width/strips
		var last := Vector3(x,3.19,d+.13)
		var hue := cloth if i%2 == 0 else Color("ffe3ad")
		for j in range(1,7):
			var t := j/6.
			var p := Vector3(x,3.19-.49*t-.092*sin(t*PI),d+.13+t*1.12)
			quad(last,last+delta,p+delta,p,hue)
			last = p
		for j in 6:
			var a := last+delta*j/6.
			var b := last+delta*(j+1)/6.
			var u := a-Vector3.UP*(.112+.085*sin(PI*j/6.))
			var v := b-Vector3.UP*(.112+.085*sin(PI*(j+1)/6.))
			quad(a,b,v,u,hue)
			rod(u,v,.012,BRASS,4)
	for s in [-1,1]:
		var p := Vector3(s*width*.49,2.68,d+1.27)
		rod(p,p+Vector3(0,-.58,-1.13),.042,BEAM)
		rod(p,p+Vector3(0,.52,-1.13),.047,END)
	mount(parent,"Canvas")
