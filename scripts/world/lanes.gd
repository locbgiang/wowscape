extends RefCounted

# Paint paths onto the actual terrain, including the slopes. Red measures wear
# across the path and green marks the stone paving near the square.
const ORIGIN := Vector2(-86,-50)
const SCALE := 8
var mask := Image.create(1024,512,false,Image.FORMAT_RG8)


func mark(p:Vector2,r:float,paved:bool) -> void:
	var center := Vector2i((p-ORIGIN)*SCALE)
	var radius := ceili(r*SCALE)
	for y in range(maxi(0,center.y-radius),mini(center.y+radius+1,mask.get_height())):
		for x in range(maxi(0,center.x-radius),mini(center.x+radius+1,mask.get_width())):
			var weight := 1.-Vector2(x,y).distance_squared_to(center)/(radius*radius)
			if weight<=0: continue
			var old := mask.get_pixel(x,y)
			if weight>old.r or (paved and weight>old.g):
				mask.set_pixel(x,y,Color(maxf(weight,old.r),maxf(weight if paved else 0.,old.g),0))


func path(points:Array,radius:float,paved:=false) -> void:
	var curve := Curve2D.new()
	for i in points.size():
		var tangent: Vector2 = (points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)])/6.
		curve.add_point(points[i],-tangent,tangent)
	curve.bake_interval = .25
	var length := curve.get_baked_length()
	for i in ceili(length*3.6)+1:
		var at := curve.sample_baked(i/3.6)
		mark(at,radius*(1.+.065*sin(at.x*1.1+at.y*.95)),paved)


func build(town: Node3D, ground:ShaderMaterial) -> void:
	var landmarks := town.get_node("../Landmarks")
	for route in landmarks.routes:
		path(route,1.29)
	path([Vector2(-8,11),Vector2(-8.5,6),Vector2(-8,1),Vector2(-9,-3.7),Vector2(-9,-8)],1.68,true)
	path([Vector2(-10.7,-2),Vector2(-7,-1),Vector2(-3,.65),Vector2(2,1.3),Vector2(5.83,.14),Vector2(9.3,.9),Vector2(13,-1.91)],1.75,true)
	path([Vector2(5.83,0),Vector2(5.44,-3.22),Vector2(6.91,-5.38)],1.35,true)
	path([Vector2(10,3.83),Vector2(10,.56),Vector2(16,.45),Vector2(20,.25),Vector2(28.85,-1.1),Vector2(35,1)],1.42)
	path([Vector2(-8,3.6),Vector2(-14,2.28),Vector2(-18.5,1.75),Vector2(-26,1),Vector2(-30,-2),Vector2(-28,-8)],1.35)
	path([Vector2(-19,2),Vector2(-18.6,-3.2),Vector2(-21,-7.3),Vector2(-21.4,-9)],1.36)
	path([Vector2(-21.4,11),Vector2(-20.11,6.7),Vector2(-19,2)],1.12)
	path([Vector2(-30,-1),Vector2(-37,.65),Vector2(-35.63,5.32),Vector2(-38,7.1)],1.05)
	path([Vector2(5,11),Vector2(4.29,5.78),Vector2(5.83,.14)],1.12)
	path([Vector2(16.3,11),Vector2(16,4),Vector2(17,.5)],1.05)
	path([Vector2(28.2,11),Vector2(28.76,6.4),Vector2(29.08,-1.5),Vector2(31,-5.7)],.98)
	path([Vector2(30,6),Vector2(34,7.34),Vector2(37,5)],1.06)
	path([Vector2(-8.1,7.18),Vector2(-5.2,6),Vector2(-3.5,2.58),Vector2(-1.3,.83)],1.1)
	path([Vector2(-5.2,6),Vector2(-2,7.7),Vector2(4.7,6.4)],.97)
	# Short individual walks to the nearest lane.
	for door in town.get_tree().get_nodes_in_group("doorways"):
		var p:Vector3 = door.global_position
		var start := Vector2(p.x,p.z)
		var heading:Vector3 = door.global_basis.z.normalized()
		var front := start+Vector2(heading.x,heading.z)*1.2
		var end := front
		for radius in 24:
			for i in 36:
				var test := front+Vector2.from_angle(TAU*i/36.)*radius*.38
				if wear(test)>.68 and (test-start).dot(front-start)>.36:
					end = test
					break
			if end!=front: break
		path([start,front,end],.83)
	for place in [Vector2(-8.1,1.4),Vector2(5.5,-1.1),Vector2(8.32,-3.6),Vector2(-5,4.8)]:
		mark(place,2.73,true)
	mask.generate_mipmaps()
	ground.set_shader_parameter("lanes",ImageTexture.create_from_image(mask))


func wear(p:Vector2) -> float:
	var xy := Vector2i((p-ORIGIN)*SCALE)
	return mask.get_pixel(xy.x,xy.y).r if Rect2i(Vector2i.ZERO,mask.get_size()).has_point(xy) else 0.
