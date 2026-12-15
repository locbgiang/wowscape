extends "res://art/craft.gd"

const CEDAR := Color("964d31")
const TAR := Color("3c2825")
const LINE := Color("bf8e54")
const LINEN := Color("ffedc3")
const PAINT := [Color("2b6769"),Color("883c2e"),Color("345473")]


func rail(t:float, side:int, h:float) -> Vector3:
	var width := (1.04+.074*t)*(1.-pow(absf(t),1.84))
	return Vector3(side*width*(.45+.72*sqrt(h)),.76*h-.156+pow(t,4.)*.339,t*3.44)


func build(parent:Node3D,at:Vector3,angle:float,factor:float,rigged:bool) -> void:
	frame = Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*factor),at)
	var stripe: Color = PAINT[absi(roundi(at.x))%3]
	for i in 24:
		var u := i/12.-1.
		var v := (i+1)/12.-1.
		quad(rail(u,-1,.28),rail(v,-1,.28),rail(v,1,.28),rail(u,1,.28),TAR)
		if i in [4,9,14,19]:
			plank(rail(u,-1,.72),rail(u,1,.72),.324,.078,CEDAR.lightened(.14))
		for s in [-1,1]:
			for row in 6:
				var h := row/6.
				var a := rail(u,s,h)
				var b := rail(v,s,h)
				var c := rail(v,s,h+1./6.)
				var d := rail(u,s,h+1./6.)
				var tint: Color = [TAR,TAR,CEDAR,CEDAR.lightened(.06),stripe,stripe][row]
				quad(a,b,c,d,tint)
				rod(a,b,.014,tint.darkened(.37),4)
			rod(rail(u,s,1.),rail(v,s,1.),.057,LINE,7)
			if i%3==1:
				rod(rail(u,s,.28),rail(u,s,.985),.031,TAR,5)
	for s in [-1,1]:
		var end := rail(s,1,1.)
		rod(end-Vector3.UP*.77,end+Vector3(0,.356,.139*s),.076,TAR,7)
		rod(end+Vector3(0,.228,.106*s),end+Vector3(0,.297,.12*s),.082,LINE)
	for j in 5:
		hoop(Vector3(.36,.136,.124),Vector3.UP,.311-j*.041,.021,LINE)
	for s in [-1,1]:
		rod(Vector3(s*.25,.29,1.77),Vector3(s*.962,.68,-1.4),.033,LINE)
		plank(Vector3(s*.935,.68,-1.38),Vector3(s*1.111,.751,-2.18),.116,.049,CEDAR)
	if rigged:
		var top := Vector3(0,5.63,0)
		rod(Vector3.ZERO,top,.119,TAR,10,.047)
		for s in [-1,1]:
			rod(top-Vector3.UP*.42,Vector3(0,.86,3.22*s),.018,LINE,5)
			rod(top-Vector3.UP*.82,Vector3(1.13*s,.59,.17),.016,TAR,5)
			rod(Vector3(0,3.98,0),Vector3(s*.903,.56,-1.53),.016,TAR,5)
		var low := Vector3(0,2.19,-1.67)
		var high := Vector3(0,5.04,1.67)
		rod(low,high,.068,CEDAR,9)
		for j in 14:
			var t := j/14.
			var u := (j+1)/14.
			var a := low.lerp(high,t)
			var b := low.lerp(high,u)
			var tint := stripe if j in [1,11,12] else LINEN
			var spread := .79 if at.x < 0 or at.x>26 else .31
			for k in range(1,7):
				var f := k/6.
				var l := low.lerp(high,t)
				var r := low.lerp(high,u)
				var wave := .38*sin(f*PI)
				var c := l+Vector3(wave*4*t*(1.-t),-spread*f*(l.y-1.62),-f*.37)
				var d := r+Vector3(wave*4*u*(1.-u),-spread*f*(r.y-1.62),-f*.37)
				quad(a,b,d,c,tint)
				a=c
				b=d
			rod(a,b,.023,LINE,5)
		tri(top,top-Vector3.UP*.49,top+Vector3(.25,-.21,1.37),stripe)
	mount(parent,"Sailing lugger" if rigged else "Tender")
