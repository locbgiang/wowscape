extends "res://art/craft.gd"

# Windward Crag, above the bend where the mine road leaves the orchards.
const HEIGHT := 8.2
const MOSS := Color("80a639")
const STRATA := [Color("756462"),Color("63585b"),Color("85716a"),Color("90755f")]


func build(parent: Node3D) -> void:
	var ledge := StaticBody3D.new()
	ledge.name = "WindwardCrag"
	ledge.position = Vector3(-40.15,0,-21.5)
	parent.add_child(ledge)
	ledge.add_to_group("climbable")
	ledge.set_meta("summit", HEIGHT)
	var shape := ConvexPolygonShape3D.new()
	var shell := PackedVector3Array()
	var ridge := PackedVector3Array()
	for i in 12:
		var a := TAU*(i+.5)/12.
		var p := Vector3(sin(a)*3.13,0,cos(a)*3.37)
		ridge.append(p)
		shell.append(p+Vector3.DOWN*.42)
		shell.append(p+Vector3.UP*HEIGHT)
	shape.points = shell
	var bounds := CollisionShape3D.new()
	bounds.shape = shape
	ledge.add_child(bounds)
	var last := ridge.duplicate()
	for j in 13:
		var ring := PackedVector3Array()
		for i in 12:
			var y := lerpf(-.45,HEIGHT,j/12.)
			if j>0 and j<12: y += .21*sin(i*3.+j*.72)
			var rough := .94+rng.randf()*.104 if j<12 else 1.
			ring.append(ridge[i]*rough+Vector3.UP*y)
		if j:
			for i in 12:
				var tint:Color = STRATA[(j/2+i*3)%4]
				if j==12: tint = MOSS.darkened(.22)
				tri(last[i-1],last[i],ring[i],tint)
				tri(last[i-1],ring[i],ring[i-1],tint.lightened(.07))
				var point := ring[i-1].lerp(ring[i],rng.randf_range(.25,.75))
				if j<12:
					if i!=0 and rng.randf()>.49:
						var axis := (ring[i]-ring[i-1]).normalized()
						var edge := point+axis*rng.randf_range(.24,.79)
						plank(point-axis*.39,edge,.22,rng.randf_range(.064,.19),tint.lightened(.16))
						if j>5 and rng.randf()<.31: vine(edge,rng.randf_range(.36,1.62),MOSS.darkened(.27))
				else:
					tri(ring[i-1],ring[i],Vector3.UP*HEIGHT,MOSS)
					for k in 18:
						var base := point+Vector3(rng.randf_range(-.3,.3),0,rng.randf_range(-.3,.3))
						tri(base-Vector3.RIGHT*.035,base+Vector3.RIGHT*.035,base+Vector3(.094,rng.randf_range(.1,.42),.02),MOSS.lightened(.21))
		last = ring
	# Pale seams mark the climb on the south face.
	for j in 11:
		var x := rng.randf_range(-.36,.29)
		var p := Vector3(x,.55+j*.652,3.229)
		var line := Vector3(rng.randf_range(.37,.86),rng.randf_range(-.1,.1),0)
		var edge := p+Vector3(.03,.086,.076)
		tri(p-line,p+line,edge,Color("bc9268"))
		tri(p-line,edge,p+Vector3(-.18,-.09,.04),Color("9f7257"))
		tri(p+line,edge,p+Vector3(-.18,-.09,.04),Color("614c44"))
	for i in 18:
		var origin := ridge[i%12].lerp(ridge[(i+1)%12],rng.randf())
		vine(origin*1.03+Vector3.UP*HEIGHT,rng.randf_range(.27,1.73),Color("658336"))
	# Split buttresses merge into the ridge beyond the back of the summit.
	for i in 8:
		var x := -3.1+i*.9
		var base := Vector3(x,-1.5,-4.9)
		var crown := Vector3(x+.46,rng.randf_range(2.31,6.14),-4.42)
		rod(base,crown,1.63,STRATA[i%4],7,1.1)
		rod(crown,crown+Vector3.UP*.35,1.12,MOSS,7,.81)
	var mast := Vector3(1.68,HEIGHT,-1.72)
	rod(mast,mast+Vector3.UP*3,.074,Color("59372b"),8,.047)
	for j in 3:
		var p := mast+Vector3.UP*(2.98-j*.28)
		tri(p,p-Vector3.UP*.28,p+Vector3(1.28,-.21,.18),Color("d74826") if j!=1 else Color("ffe3a5"))
	mount(ledge,"Basalt and turf")
