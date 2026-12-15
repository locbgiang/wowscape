extends Node3D

# Repeated pieces are batched by mesh so the small fittings cost only a few draws.
const OAK := "895037"
const TAR := "412831"
const ROPE := "d9a25d"
const BRASS := "ffb448"
const BLUE := "244477"
var batches := {}
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	name = "Quayside"
	rng.seed = 147
	_landing()
	_wharves()
	_ramparts()
	_headlands()
	_banks()
	_finish()


func _part(kind: String, p: Vector3, size: Vector3, color: String, basis := Basis.IDENTITY) -> void:
	if not batches.has(kind):
		batches[kind] = []
	batches[kind].append([Transform3D(basis.scaled_local(size),p),Color(color).srgb_to_linear()])


func _box(p: Vector3, size: Vector3, color: String, basis := Basis.IDENTITY) -> void:
	_part("Timber",p,size,color,basis)


func _beam(a: Vector3,b: Vector3,r: float,color: String) -> void:
	var axis := (b-a).normalized()
	var up := Vector3.RIGHT if absf(axis.y) > 0.99 else Vector3.UP
	_box((a+b)*0.5,Vector3(r,r,a.distance_to(b)+0.008),color,Basis.looking_at(axis,up))


func _post(p: Vector3, r: float, h: float, color: String) -> void:
	_part("Posts",p,Vector3(r,h,r),color)


func _solid(p: Vector3,size: Vector3, pitch := 0.0) -> void:
	var body := StaticBody3D.new()
	body.position = p
	body.rotation.x = pitch
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _finish() -> void:
	for kind in batches:
		var mesh: PrimitiveMesh = BoxMesh.new()
		if kind in ["Posts","Pines"]:
			var drum := CylinderMesh.new()
			drum.radial_segments = 10
			drum.height = 1
			drum.bottom_radius = 1
			drum.top_radius = 1 if kind == "Posts" else 0.01
			mesh = drum
		elif kind in ["Rocks","Fish"]:
			var sphere := SphereMesh.new()
			sphere.radial_segments = 9
			sphere.rings = 5
			mesh = sphere
		elif kind == "Gables":
			mesh = PrismMesh.new()
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.roughness = 0.91
		paint.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		if kind == "Lanterns":
			paint.emission_enabled = true
			paint.emission = Color("ff8a26")
			paint.emission_energy_multiplier = 2.9
		if kind in ["Timber","Posts","Rocks"]:
			var patina := ShaderMaterial.new()
			patina.shader = preload("res://art/weathered.gdshader")
			mesh.material = patina
		else:
			mesh.material = paint
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.mesh = mesh
		batch.instance_count = batches[kind].size()
		for i in batch.instance_count:
			var piece: Array = batches[kind][i]
			batch.set_instance_transform(i,piece[0])
			batch.set_instance_color(i,piece[1])
		var group := MultiMeshInstance3D.new()
		group.name = kind
		group.multimesh = batch
		add_child(group)
	batches.clear()


func _lamp(p: Vector3) -> void:
	_part("Lanterns",p,Vector3(.265,.42,.265),"ffde78")
	for sign_x in [-1,1]:
		for sign_z in [-1,1]:
			_box(p+Vector3(.133*sign_x,0,.133*sign_z),Vector3(.029,.44,.029),TAR)
		_box(p+Vector3.UP*.224*sign_x,Vector3(.367,.064,.367),TAR)
	_box(p,Vector3(.29,.028,.29),TAR)
	_part("Pines",p+Vector3.UP*.35,Vector3(.265,.21,.265),TAR)
	var light := OmniLight3D.new()
	light.light_color = Color("ff9a48")
	light.light_energy = 2.4
	light.omni_range = 3.5
	light.position = p
	add_child(light)


func _bollard(p: Vector3) -> void:
	_post(p+Vector3.UP*.43,.153,1.54,"54302a")
	_post(p+Vector3.UP*1.21,.138,.021,"b9804b")
	for i in 4:
		_post(p+Vector3.UP*(.8+i*.059),.174,.052,ROPE)
	_post(p+Vector3.UP*.51,.164,.084,TAR)


func _barrel(at: Vector3) -> void:
	_post(at+Vector3.UP*.48,.357,.96,OAK)
	_post(at+Vector3.UP*.48,.39,.59,"9d6540")
	for h in [.12,.32,.67,.86]:
		_post(at+Vector3.UP*h,.402 if h in [.32,.67] else .37,.064,TAR)
	_post(at+Vector3.UP*.967,.31,.017,"63392c")
	for i in 12:
		var a := TAU*i/12
		_beam(at+Vector3(.36*cos(a),.06,.36*sin(a)),at+Vector3(.36*cos(a),.94,.36*sin(a)),.022,TAR)


func _fish(p: Vector3, hanging: bool) -> void:
	var axis := Basis(Vector3.RIGHT,PI/2 if hanging else -.08)
	_part("Fish",p,Vector3(.13,.195,.53),"b3cdd7",axis)
	_part("Fish",p+axis*Vector3(-.029,.027,0),Vector3(.102,.158,.51),"4d6482",axis)
	_part("Gables",p+axis*Vector3(0,0,-.296),Vector3(.19,.148,.046),"b25d4c",axis*Basis(Vector3.RIGHT,PI/2))
	_part("Fish",p+axis*Vector3(.052,.018,.15),Vector3.ONE*.034,TAR)


func _crate(p: Vector3) -> void:
	_box(p+Vector3.UP*.2,Vector3(1.04,.38,.74),TAR)
	for i in 3:
		for s in [-1,1]:
			_box(p+Vector3(0,.105+i*.157,s*.37),Vector3(1.1,.132,.04),OAK)
			_box(p+Vector3(s*.52,.105+i*.157,0),Vector3(.04,.132,.76),"b77c4c")
	for i in 5:
		_fish(p+Vector3((i-2)*.182,.46,.026*sin(i)),false)


func _landing() -> void:
	# New walking surface joins the old pier flush at z=20.
	_solid(Vector3(-9.55,.16,24.65),Vector3(6.48,.18,9.3))
	for i in 31:
		var at := Vector3(-9.55,.222,20.15+i*.3)
		_box(at,Vector3(6.48,.101,.29),["986143","a06e51","885139","81503e"][rng.randi()%4])
		for x in [-11.8,-9.25,-6.65]:
			_post(Vector3(x,.276,at.z),.022,.01,TAR)
		for j in 4:
			_box(at+Vector3(rng.randf_range(-2.3,2.3),.052,rng.randf_range(-.117,.117)),Vector3(rng.randf_range(.19,1.32),.003,.009),"69412e")
	for i in 5:
		for x in [-12.6,-6.47]:
			_bollard(Vector3(x,0,20.18+i*2.2))
	# A dipped hemp line ties the outer piles together.
	var ropes := preload("res://art/craft.gd").new()
	for x in [-12.6,-6.47]:
		for i in 4:
			var p := Vector3(x,.988,20.18+i*2.2)
			for j in 10:
				var t := (j+1)*.1
				var q := Vector3(x,.988-.38*sin(PI*t),20.18+(i+t)*2.2)
				ropes.rod(p,q,.029,Color(ROPE),6)
				p = q
	ropes.mount(self,"Mooring ropes")
	# A timber fish stall, its net, hanging catch, crates and cooperage.
	_solid(Vector3(-11.46,.98,24.2),Vector3(2.23,1.49,5.16))
	for z in [21.8,24.3,26.8]:
		for x in [-12.51,-10.41]:
			_box(Vector3(x,1.7,z),Vector3(.17,3.24,.17),TAR)
			_beam(Vector3(x,2.26,z),Vector3(x+.62,2.91,z),.115,OAK)
		_box(Vector3(-11.32,3.07,z),Vector3(3.78,.19,.18),TAR,Basis(Vector3.BACK,-.19))
	for i in 19:
		_box(Vector3(-11.36,3.2,21.59+i*.302),Vector3(3.86,.142,.295),["773632","984332","9d503d"][i%3],Basis(Vector3.BACK,-.19))
	for i in 18:
		_box(Vector3(-12.49,1.55,21.76+i*.29),Vector3(.09,2.53,.285),OAK)
	_box(Vector3(-10.38,2.34,24.23),Vector3(.11,.098,5.25),TAR)
	for i in 8:
		var top := Vector3(-10.31,2.34,22+i*.29)
		var center := top-Vector3.UP*(.52+sin(i*2)*.103)
		_beam(top,center,.023,ROPE)
		_fish(center,true)
	for i in 11:
		for s in [-1,1]:
			var start := Vector3(-10.28,2.36,24.4+i*.15)
			_beam(start,start+Vector3(.11,-1.39,.65*s),.013,"c69056")
	_box(Vector3(-11.29,.71,24.25),Vector3(2.23,.87,5.04),"694637")
	for i in 5:
		_crate(Vector3(-10.5,1.15,22.39+i*.89))
	for p in [Vector3(-10,.27,24.62),Vector3(-10.44,.27,26.4),Vector3(-11.48,.27,21.16)]:
		_barrel(p)
	_lamp(Vector3(-9.73,2.46,24.3))
	_lamp(Vector3(-9.73,2.46,21.8))
	_crate(Vector3(-9.92,.27,23.31))
	for j in 3:
		for i in 24:
			var a := TAU*i/24
			var b := TAU*(i+1)/24
			var r := .39-.071*j
			var center := Vector3(-9.55,.31,25.84)
			_beam(center+Vector3(r*cos(a),0,r*sin(a)),center+Vector3(r*cos(b),0,r*sin(b)),.06,ROPE)
	_boat(Vector3(-4.1,.16,23.2),-.18,1.0,false)
	_solid(Vector3(-4.1,.42,23.2),Vector3(1.87,.74,5.78))
	for i in 11:
		_box(Vector3(-12.47,1.61,21.99+i*.437),Vector3(.12,2.48,.05),TAR)
	for h in [.56,1.62,2.76]:
		_box(Vector3(-12.56,h,24.29),Vector3(.12,.11,5.26),TAR)
	for i in 9:
		var a := Vector3(-12.53,2.97,26.8)
		var b := Vector3(-10.46,1.22,26.8)
		_beam(a.lerp(Vector3(a.x,b.y,a.z),i/9.), b.lerp(Vector3(a.x,b.y,a.z),i/9.),.012,ROPE)
		_beam(a.lerp(Vector3(b.x,a.y,a.z),i/9.), b.lerp(Vector3(b.x,a.y,a.z),i/9.),.012,ROPE)


func _boat(at: Vector3, angle: float, scale_factor: float, mast: bool) -> void:
	preload("res://art/lugger.gd").new().build(self,at,angle,scale_factor,mast)
	if not mast:
		_lamp(at+Basis(Vector3.UP,angle)*Vector3(0,1.04,-2.69))


func _wharves() -> void:
	for x in [-21.4,5.02,16.3,28.2]:
		# Shallow ramps bring the boardwalk above the swim surface.
		_solid(Vector3(x,.36,16.32),Vector3(2.38,.18,8.64))
		_solid(Vector3(x,.134,11.09),Vector3(2.38,.16,1.94),-.234)
		_box(Vector3(x,.134,11.09),Vector3(2.38,.16,1.94),OAK,Basis(Vector3.RIGHT,-.234))
		for i in 27:
			_box(Vector3(x,.37,12.15+i*.32),Vector3(2.38,.16,.31),[OAK,"ac7551","774e36"][i%3])
		for s in [-1,1]:
			for i in 5:
				_bollard(Vector3(x+1.08*s,0,12.38+i*1.99))
		_barrel(Vector3(x-.51,.45,14.23))
		_lamp(Vector3(x+1.08,1.48,18.35))
		_boat(Vector3(x+3.18,.11,17.68),.16,1.22,true)
		_solid(Vector3(x+3.18,.32,17.68),Vector3(2.19,.95,7.69))
	for x in [6.73,14.6,23.74]:
		_solid(Vector3(x+3.84,.23,12.61),Vector3(8,.2,1.36))
		for i in 22:
			_box(Vector3(x+i*.366,.24,12.61),Vector3(.355,.19,1.36),OAK)
		for i in 5:
			_bollard(Vector3(x+i*1.92,0,13.18))


func _standard(p: Vector3) -> void:
	_box(p,Vector3(1.55,3.42,.084),BLUE)
	_box(p+Vector3.UP*1.71,Vector3(1.84,.13,.19),BRASS)
	for side in [-1,1]:
		_box(p+Vector3(side*.72,0,.05),Vector3(.055,3.4,.06),BRASS)
		_beam(p+Vector3(side*.72,-1.61,.05),p+Vector3(0,-1.27,.05),.067,BRASS)
		_beam(p+Vector3(0,.03,.09),p+Vector3(side*.55,.63,.09),.13,BRASS)
	_box(p+Vector3(0,.19,.081),Vector3(.55,.55,.107),BRASS,Basis(Vector3.BACK,PI/4))
	_box(p+Vector3(0,-.36,.087),Vector3(.135,1.12,.1),BRASS)


func _ramparts() -> void:
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://art/masonry.gdshader")
	stone.set_shader_parameter("stone",Color("998980"))
	stone.set_shader_parameter("joint",Color("635663"))
	stone.set_shader_parameter("block_size",Vector2(.94,.47))
	# Follow the north ridge behind the playable woods. Trees and paths stay clear.
	for side in [-1,1]:
		var start := Vector3(-9+side*6,13.2,-41)
		for section in 6:
			var end := Vector3(-9+side*(15+section*9),17.2+sin(section*1.5)*2.1,-50+minf(0,section-2)*.72)
			if section == 0:
				end = Vector3(start.x,15.95,-50)
			var axis := end-start
			var length := Vector2(axis.x,axis.z).length()
			var yaw := atan2(-axis.z,axis.x)
			var frame := Basis(Vector3.UP,yaw)
			var n := ceili(length/1.36)
			for i in n:
				var p := start.lerp(end,(i+.5)/n)
				var wall := MeshInstance3D.new()
				var block := BoxMesh.new()
				block.material = stone
				block.size = Vector3(length/n+.025,p.y+1.,1.56)
				wall.mesh = block
				wall.rotation.y = yaw
				wall.position = Vector3(p.x,(p.y-1)*.5,p.z)
				add_child(wall)
				_box(p,Vector3(length/n+.034,.32,1.96),"ceaf92",frame)
				_box(p+Vector3.UP*.43,Vector3(.69,.77,1.66),"b09380",frame)
				if i%3 == 1:
					_box(p+Vector3(0,-1.23,.785),Vector3(.2,.71,.07),TAR)
			if section%2 == 1:
				_box(end-Vector3.UP*4.74,Vector3(3.56,13.5,3.76),"90766c")
				_box(end+Vector3.UP*1.97,Vector3(4.2,.42,4.34),"d7bda4")
				for i in 4:
					for s in [-1,1]:
						_box(end+Vector3(i-1.5,2.59,1.84*s),Vector3(.58,.98,.56),"a78876")
						_box(end+Vector3(1.82*s,2.59,i-1.5),Vector3(.55,.98,.55),"b49983")
				_standard(end+Vector3(0,-.14,1.94))
				_post(end+Vector3.UP*3.45,.06,3.48,TAR)
				_box(end+Vector3(.87,4.85,0),Vector3(1.73,.79,.084),BLUE)
			start=end


func _headlands() -> void:
	# Outcrops capped by grass soften the straight edge of the bay.
	for side in [-1,1]:
		for i in 44:
			var p := Vector3(side*rng.randf_range(43,69),-3,rng.randf_range(-26,21))
			# The working mine and cart track occupy the northwest strip.
			if side<0 and p.z<8: p.z -= 37
			if side>0: p.x += 6.
			var h := rng.randf_range(12,22)-p.z*.28
			var size := Vector3(rng.randf_range(9,17),h,13)
			_part("Rocks",p,size,["645a64","776565","655864"][i%3])
			_part("Rocks",p+Vector3.UP*(h*.39),Vector3(size.x*.77,h*.265,10),"637b35")
		for i in 12:
			var p := Vector3(side*(39+i*.91),-.4,12.37+sin(i*.7)*1.31)
			_part("Rocks",p,Vector3(3.14,2.2+i*.38,3.),"6a5960")
		for i in 86:
			var p := Vector3(side*rng.randf_range(43,69),rng.randf_range(3,7),rng.randf_range(-16,3))
			if side<0: p.z -= 31
			if side>0: p.x += 6.
			for tier in 3:
				_part("Pines",p+Vector3.UP*tier*1.4,Vector3(1.9-tier*.38,4,1.9-tier*.38),["1f4844","315743","47673e"][tier])
	# Leave the quay for freight. Homes follow the lanes to the fields and mine.
	for site in [Vector3(-41.56,0,-2.34),Vector3(-31.2,0,-13.05),
		Vector3(31.12,0,8.2),Vector3(21.1,0,-1.03),Vector3(37.11,0,-.48),
		Vector3(-47,0,-17.4),Vector3(-56,0,-16),Vector3(-66.05,0,-16.15),
		Vector3(-15.93,0,-23.45),Vector3(-.58,0,-24.5)]:
		var cottage := preload("res://scenes/world/port_house.tscn").instantiate() as StaticBody3D
		cottage.position = site
		cottage.rotation.y = rng.randf_range(-.28,.28)
		cottage.scale = Vector3.ONE * rng.randf_range(1.07,1.19)
		if site.x < -44:
			cottage.position.y = get_node("../../Landmarks").southern_height(site.z,-site.x-24.)
		elif site.z < -20:
			cottage.rotation.y = PI
			cottage.scale = Vector3.ONE * 1.05
			cottage.position.y = preload("res://scripts/world/starter_landmarks.gd").KEEP_HEIGHT * (-site.z-14.)/14.
			cottage.position.y *= minf(1., (site.x+36.)/21.)
			var foot := cottage.position-Vector3.UP*1.42
			var support := MeshInstance3D.new()
			var foundation := BoxMesh.new()
			foundation.size = Vector3(3.74,3.04,4.2)
			var stones := ShaderMaterial.new()
			stones.shader = preload("res://art/masonry.gdshader")
			stones.set_shader_parameter("stone", Color("867765"))
			stones.set_shader_parameter("joint", Color("514533"))
			foundation.material = stones
			support.mesh = foundation
			support.position = foot-Vector3.UP*.107
			add_child(support)
			var ivy := preload("res://art/craft.gd").new()
			for j in 12:
				ivy.vine(Vector3(foot.x-1.74+.309*j,foot.y+1.4,foot.z+2.14),rng.randf_range(.45,1.88),Color("456731"))
			ivy.mount(self,"Trailing ivy")
			_solid(foot,Vector3(3.58,2.82,4.))
		elif site.x > 25:
			cottage.rotation.y -= PI/2
		elif site.x < -36:
			cottage.rotation.y += PI
		elif site.x > 20:
			cottage.rotation.y -= PI/2
		add_child(cottage)


func _banks() -> void:
	# Rock, grass, and hedge bands bordering the switchbacks.
	for side in [-1,1]:
		for i in 48:
			var z := rng.randf_range(-29.5,-16.45)
			var x: float = rng.randf_range(5.97,7.54)*side-9
			if z > -20 or (side == -1 and z < -21.1) or (side == 1 and z > -26):
				continue
			var y := preload("res://scripts/world/starter_landmarks.gd").KEEP_HEIGHT*clampf((-z-16)/14.,0.,1.)
			_part("Rocks",Vector3(x,y-.03,z),Vector3(1.42,1.62,1.68),["8a7670","756675","72605e"][i%3])
			_part("Rocks",Vector3(x,y+.59,z-.18),Vector3(1.4,.6,1.3),"698433")
	for i in 125:
		var x := rng.randf_range(-38,40)
		if absf(x+8)<1.52 or absf(x+13)<1.55 or absf(x+3)<1.4 or absf(x-2.75)<1.3 or (x>5 and x<31) or absf(x+21.4)<1.5:
			continue
		_part("Rocks",Vector3(x,.05,12.13+rng.randf_range(-.08,.27)),Vector3(rng.randf_range(.32,1.0),rng.randf_range(.35,.97),.77),["645159","847071","8e685b"][i%3])
	# Keep the three fishing approaches open and use harvestable shoreline oaks.
	for site in [Vector3(-10.9,0,7.4),Vector3(-15.76,0,9.1),Vector3(-0.45,0,9.5),
		Vector3(4.67,0,6.36),Vector3(18.2,0,9.55),Vector3(-10.45,0,-10.55),
		Vector3(-18.1,0,4.26),Vector3(28.91,0,1.26),Vector3(6.89,0,-9.54)]:
		preload("res://scripts/gameplay/tree.gd").plant(self,"Oak",site,rng.randf_range(3.2,4.2),rng.randi_range(0,5))
