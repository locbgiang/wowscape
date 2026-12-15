extends Node3D

const Worker := preload("res://scripts/characters/harbor_worker.gd")
const SIGNS := ["TIDEWAY BANK", "GENERAL STORE", "MAGE SHOP", "BLACKSMITH", "THE SAILOR’S REST"]
const ROOFS := ["47445b", "ad5235", "4d4769", "75433a", "ae4f32"]
const TRIM := ["147c80", "d04c28", "7848a4", "993927", "993650"]
var timber := paint("492d2c")
var oak := paint("945137")
const Craft := preload("res://art/craft.gd")
const Roof := preload("res://art/roofs.gd")
var plaster: Material
var gold := paint("ffc15e")
var glass := paint("ffd379")
var cloth: StandardMaterial3D
var walls := [Node3D.new(), Node3D.new(), Node3D.new(), Node3D.new()]
var doors: Array[AnimatableBody3D] = []
var doorway := preload("res://scripts/world/doorway.gd").new()
var opening: float:
	get: return doorway.opening
var roof := Node3D.new()
var worker: Worker
var half_width: float
var depth: float
var masonry := ShaderMaterial.new()


func paint(hex: String) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(hex)
	mat.roughness = 0.89
	return mat


func shape(parent: Node3D, mesh: PrimitiveMesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	mesh.material = mat
	part.mesh = mesh
	part.position = at
	parent.add_child(part)
	return part


func box(parent: Node3D, at: Vector3, size: Vector3, mat: Material, solid := false) -> MeshInstance3D:
	var block := BoxMesh.new()
	block.size = size
	if solid:
		var body := StaticBody3D.new()
		body.position = at
		parent.add_child(body)
		var collider := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = size
		collider.shape = bounds
		body.add_child(collider)
		return shape(body, block, Vector3.ZERO, mat)
	return shape(parent, block, at, mat)


func round_part(parent: Node3D, at: Vector3, bottom: float, top: float, height: float, mat: Material) -> MeshInstance3D:
	var drum := CylinderMesh.new()
	drum.radial_segments = 12
	drum.top_radius = top
	drum.bottom_radius = bottom
	drum.height = height
	return shape(parent, drum, at, mat)


func build(role: Worker.Trade, person: Node3D, counter: StaticBody3D, width: float, length: float) -> void:
	half_width = width / 2.0
	depth = length / 2.0
	cloth = paint(TRIM[role])
	plaster = Craft.wash(Color(["e6cfaf","efc688","cabdd3","bd9881","eddbac"][role]))
	masonry.shader = preload("res://art/masonry.gdshader")
	masonry.set_shader_parameter("stone", Color("a5947c"))
	masonry.set_shader_parameter("joint", Color("645851"))
	glass.emission_enabled = true
	glass.emission = Color("ff9839")
	glass.emission_energy_multiplier = 0.68
	roof.name = "Roof"
	add_child(roof)
	for wall in walls:
		add_child(wall)
	_structure(role)
	var panes := ShaderMaterial.new()
	panes.shader = preload("res://art/leaded.gdshader")
	_entrance()
	doorway.install(walls[0],doors,1.02)
	_rear_facade(role)
	for wall in walls:
		for pane:MeshInstance3D in wall.find_children("*","MeshInstance3D",true,false):
			if pane.mesh is BoxMesh and pane.mesh.material == glass and pane.mesh.size.y>1.0:
				pane.material_override = panes
	_flower_boxes()
	_roof(role)
	worker = Worker.new()
	worker.prepare(person, role, counter)
	add_child(worker)
	worker.position = to_local(counter.global_position) + Vector3(-0.71 if role in [Worker.Trade.RUNES, Worker.Trade.BANK] else 0.71, 0.055, -0.90)
	worker.body_model.rotation.y = -signf(worker.position.x)*0.23
	_furnish(role)
	_trade_details(role)


func _structure(role: Worker.Trade) -> void:
	var w := half_width
	var d := depth
	var stone_floor := role in [Worker.Trade.FORGE, Worker.Trade.BANK]
	box(self, Vector3(0, 0.012, 0), Vector3(w*2, 0.085, d*2), masonry if stone_floor else oak)
	if not stone_floor:
		for i in 16:
			box(self, Vector3(0, 0.056, (i - 7.5)*d/8.0), Vector3(w*2, 0.009, 0.015), timber)
	box(walls[1], Vector3(0, 1.61, -d), Vector3(w*2, 3.22, 0.2), plaster, true)
	for s in [-1, 1]:
		var wall: Node3D = walls[2 if s < 0 else 3]
		box(wall, Vector3(s*w, 1.61, d/2), Vector3(0.19, 3.22, d), plaster, true)
		box(wall, Vector3(s*w, 0.38, d/2), Vector3(0.24, 0.76, d), masonry)
		for y in [0.87, 2.65]:
			box(wall, Vector3(s*w, y, d/2), Vector3(0.28, 0.13, d), timber)
		box(wall, Vector3(s*w,1.75,d/2),Vector3(0.24,1.39,1.31), timber)
		for z in [-0.29,0.29]:
			box(wall, Vector3(s*w,1.75,d/2+z),Vector3(0.26,1.2,0.51),glass)
		box(wall,Vector3(s*w,1.77,d/2),Vector3(0.28,0.09,1.3),timber)
		box(wall, Vector3(s*w, 1.61, -d*0.48), Vector3(0.19, 3.22, d*1.04), plaster, true)
		box(wall, Vector3(s*w, 0.38, -d*0.48), Vector3(0.24, 0.76, d*1.04), masonry)
		for z in [-d, 0, d]:
			box(wall, Vector3(s*w, 1.62, z), Vector3(0.28, 3.24, 0.28), timber, true)
			box(wall, Vector3(s*w, 0.283, z), Vector3(0.44, 0.57, 0.44), masonry)
			box(wall, Vector3(s*w, 2.64, z), Vector3(0.33, 0.1, 0.33), gold)
		for y in [0.87, 2.65]:
			box(wall, Vector3(s*w, y, -d*0.48), Vector3(0.28, 0.13, d), timber)
		# Twin leaded windows and a splayed corner brace.
		for offset in [-0.4, 0.4]:
			box(wall, Vector3(s*w, 1.77, -d/2 + offset), Vector3(0.225, 1.18, 0.72), glass)
		box(wall, Vector3(s*w, 1.77, -d/2), Vector3(0.265, 0.11, 1.6), timber)
		box(walls[0], Vector3(s*(w-0.43), 2.79, d), Vector3(0.16, 1.31, 0.19), timber).rotation.z = s*PI/4
		box(wall, Vector3(s*w, 3.12, 0), Vector3(0.37, 0.32, 2*d+0.45), timber)
		for end in [-1,1]:
			box(wall,Vector3(s*w,2.1,end*d*0.21),Vector3(.28,2.01,.13),timber).rotation.x = end*0.64
			box(wall,Vector3(s*w,2.1,end*d*0.79),Vector3(.28,2.01,.13),timber).rotation.x = -end*0.64
		_lantern(walls[0], Vector3(s*(w-0.52), 2.35, d+0.18))
	box(walls[0], Vector3(0,3.1,d), Vector3(w*2+0.45,0.29,0.33), timber)
	# Contrast the woven runner with the stone or plank floor.
	if role != Worker.Trade.FORGE:
		box(self, Vector3(0,0.07,d-1.12), Vector3(2.7,0.012,2.2), cloth)
		for side in [-1,1]:
			box(self, Vector3(1.21*side,0.078,d-1.12), Vector3(0.065,0.01,2.2), gold)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.35, 2.1)
	light.light_color = Color("ffe1b2") if role != Worker.Trade.RUNES else Color("c7dbff")
	light.omni_range = 5.4
	light.light_energy = 1.8
	add_child(light)


func _entrance() -> void:
	var d := depth
	var span := half_width - 1.04
	box(walls[0],Vector3(0,2.82,d),Vector3(2.08,0.8,0.23),plaster,true)
	box(walls[0],Vector3(0,2.47,d),Vector3(2.42,0.18,0.39),timber)
	for side in [-1,1]:
		var x: float = side * (1.04 + span/2)
		box(walls[0],Vector3(x,1.61,d),Vector3(span,3.22,0.22),plaster,true)
		box(walls[0],Vector3(x,0.39,d),Vector3(span,0.78,0.31),masonry)
		box(walls[0],Vector3(side*1.1,1.2,d),Vector3(0.15,2.4,0.36),timber)
		box(walls[0],Vector3(x,1.64,d),Vector3(1.08,1.42,0.29),timber)
		for pane in [-1,1]:
			box(walls[0],Vector3(x+pane*0.24,1.65,d),Vector3(0.41,1.25,0.32),glass)
		box(walls[0],Vector3(x,1.81,d),Vector3(1.04,0.08,0.35),timber)
		box(walls[0],Vector3(x,0.93,d),Vector3(1.21,0.12,0.46),oak)
		var leaf := AnimatableBody3D.new()
		leaf.name = "DoorLeft" if side < 0 else "DoorRight"
		leaf.position = Vector3(side*0.51,1.2,d+0.02)
		leaf.sync_to_physics = false
		walls[0].add_child(leaf)
		doors.append(leaf)
		var collision := CollisionShape3D.new()
		var bounds := BoxShape3D.new()
		bounds.size = Vector3(1.02,2.4,0.12)
		collision.shape = bounds
		leaf.add_child(collision)
		box(leaf,Vector3.ZERO,bounds.size,timber)
		for plank in 5:
			box(leaf,Vector3((plank-2)*0.197,0,0),Vector3(0.186,2.29,0.135),oak)
		for height in [-0.86,0.86]:
			box(leaf,Vector3(0,height,0),Vector3(1.0,0.12,0.18),timber)
			for stud in [-0.39,0.39]:
				box(leaf,Vector3(stud,height,0),Vector3(0.05,0.05,0.21),gold)
		box(leaf,Vector3(0,0.38,0),Vector3(0.41,0.41,0.17),cloth).rotation.z = PI/4
		box(leaf,Vector3(0,0.38,0),Vector3(0.24,0.24,0.18),gold).rotation.z = PI/4
		box(leaf,Vector3(-side*0.33,-0.1,0),Vector3(0.1,0.24,0.25),gold)


func _rear_facade(role: Worker.Trade) -> void:
	var z := -depth
	var w := half_width
	box(walls[1], Vector3(0,0.36,z-0.04), Vector3(w*2,0.72,0.27), masonry)
	box(walls[1], Vector3(0,3.12,z), Vector3(w*2,0.24,0.31), timber)
	box(roof, Vector3(0,4.14,z-0.052), Vector3(0.18,2.04,0.18), timber)
	for s in [-1,1]:
		var x: float = s*w*0.54
		box(walls[1],Vector3(s*0.68,1.61,z),Vector3(0.152,3.2,0.34),timber)
		box(walls[1],Vector3(x,1.78,z-0.112),Vector3(1.22,1.48,0.08),timber)
		box(walls[1],Vector3(x,1.78,z-0.16),Vector3(1.046,1.31,0.05),glass)
		box(walls[1],Vector3(x,1.78,z-0.21),Vector3(0.087,1.39,0.07),timber)
		box(walls[1],Vector3(x,1.84,z-0.21),Vector3(1.16,0.094,0.07),timber)
		box(walls[1],Vector3(x,1.04,z-0.264),Vector3(1.46,0.17,0.37),oak)
		box(roof,Vector3(s*0.92,3.75,z-0.083),Vector3(0.134,2.16,0.152),timber).rotation.z = s*PI/3
	# A framed textile inside and out breaks up the long plaster wall.
	for side in [-1,1]:
		box(walls[1],Vector3(0,2.09,z+side*0.15),Vector3(0.97,1.68,0.077),cloth)
		box(walls[1],Vector3(0,2.91,z+side*0.185),Vector3(1.22,0.087,0.12),gold)
		box(walls[1],Vector3(0,2.23,z+side*0.208),Vector3(0.39,0.39,0.055),gold).rotation.z = PI/4
		box(walls[1],Vector3(0,2.23,z+side*0.247),Vector3(0.226,0.226,0.055),cloth).rotation.z = PI/4
	if role == Worker.Trade.INN:
		box(walls[1],Vector3(-1.26,0.59,z+0.29),Vector3(1.93,1.16,0.55),masonry,true)
		box(walls[1],Vector3(-1.26,0.49,z+0.59),Vector3(1.28,0.77,0.07),timber)
		for i in 5:
			round_part(walls[1],Vector3(-1.26+(i-2)*0.2,0.39,z+0.67),0.19,0.012,0.56-abs(i-2)*0.086,glass)


func _lantern(wall: Node3D, at: Vector3) -> void:
	box(wall, at+Vector3.UP*0.42, Vector3(0.04,0.49,0.04), timber)
	round_part(wall, at,0.14,0.16,0.38,glass)
	round_part(wall, at+Vector3.UP*0.22,0.225,0.083,0.14,timber)
	round_part(wall, at-Vector3.UP*0.21,0.132,0.18,0.07,timber)


func _roof(role: Worker.Trade) -> void:
	var w := half_width
	var d := depth
	var tile := ShaderMaterial.new()
	tile.shader = preload("res://art/shingles.gdshader")
	tile.set_shader_parameter("tile",Color(ROOFS[role]))
	var rise := 2.1 if role != Worker.Trade.RUNES else 2.65
	var gable_tint := Color(["efd9af","ffcf96","cabecc","d1ae88","ffe0bb"][role])
	Roof.new(533+role).build(roof,w,d,3.12,rise+.42,Color(ROOFS[role]),gable_tint)
	if role in [Worker.Trade.SUPPLIES,Worker.Trade.INN]:
		Roof.new().canopy(roof,w*1.75,d,Color(TRIM[role]))
	var detail := Craft.new()
	for s in [-1,1]:
		var x: float = s*(w-.38)
		for i in 5:
			detail.vine(Vector3(x-s*.15*i,3.12,d+.22),.47+.84*cos(i*.33),Color("3b6938"))
		for i in 4:
			var y := 1.14+i*.316
			var u: float = s*(w+1.04)/2
			detail.rod(Vector3(u-.43,y,d+.18),Vector3(u+.43,y,d+.18),.014,Color("784335"),4)
	for z in [-d-.13,d+.13]:
		detail.hoop(Vector3(0,4.31,z),Vector3.BACK,.445,.052,Color("97623b"))
	detail.mount(roof,"Casements")
	round_part(roof,Vector3(0,4.31,d+0.06),0.426,0.426,0.13,timber).rotation.x = PI/2
	round_part(roof,Vector3(0,4.31,d+0.14),0.338,0.338,0.06,glass).rotation.x = PI/2
	for angle in [0, PI/2]:
		box(roof,Vector3(0,4.31,d+0.19),Vector3(0.056,0.72,0.062),timber).rotation.z = angle
	box(roof, Vector3(0,3.54,d+0.27), Vector3(3.92,0.58,0.28), timber)
	box(roof, Vector3(0,3.54,d+0.424), Vector3(3.79,0.47,0.04), cloth)
	var title := Label3D.new()
	title.text = SIGNS[role]
	title.font_size = 54
	title.pixel_size = 0.00655
	title.modulate = Color("fff1c4")
	title.outline_size = 5
	title.position = Vector3(0,3.54,d+0.46)
	roof.add_child(title)
	if role == Worker.Trade.RUNES:
		round_part(roof,Vector3(0,5.57,-1.32),1.29,1.15,2.12,plaster)
		round_part(roof,Vector3(0,6.63,-1.32),1.51,1.52,0.2,gold)
		round_part(roof,Vector3(0,8,-1.32),1.58,0.03,2.6,tile)
		round_part(roof,Vector3(0,9.39,-1.32),0.13,0.04,0.5,glass)
	elif role in [Worker.Trade.INN, Worker.Trade.FORGE]:
		box(roof,Vector3(-1.6,5.23,-1.2),Vector3(0.94,3.1,1.05),masonry)
		box(roof,Vector3(-1.6,6.8,-1.2),Vector3(1.1,0.25,1.21),timber)
		for i in 2:
			round_part(roof,Vector3(-1.6,7.18,-1.45+i*.5),.205,.169,.63,oak)
			round_part(roof,Vector3(-1.6,7.48,-1.45+i*.5),.213,.205,.13,timber)
		_chimney_smoke()


func _furnish(role: Worker.Trade) -> void:
	var w := half_width
	var back := -depth+0.48
	var stock := [paint("842f2b"), paint("407874"), paint("deb463"), paint("566794"), paint("764165")]
	for x in [-w+1.06, w-1.06]:
		if role == Worker.Trade.FORGE:
			continue
		box(self, Vector3(x,1.18,back),Vector3(1.75,2.36,0.57),timber,true)
		for level in 3:
			var y := 0.67 + level*0.62
			box(self,Vector3(x,y,back+0.207),Vector3(1.84,0.083,0.6),oak)
			for i in 5:
				var p := Vector3(x-0.63+i*0.31, y+0.235, back+0.352)
				var color: Material = stock[(i*3+level)%5]
				if role in [Worker.Trade.RUNES, Worker.Trade.INN]:
					round_part(self,p,0.127,0.093,0.3,color)
					round_part(self,p+Vector3.UP*0.187,0.048,0.048,0.097,gold)
				else:
					box(self,p,Vector3(0.26,0.39,0.24),color)
					box(self,p+Vector3(0,0.094,0.126),Vector3(0.237,0.033,0.015),gold)
	var desk := worker.counter
	if role != Worker.Trade.FORGE:
		box(desk, Vector3(0,1.093,0),Vector3(1.85,0.105,1.04),timber)
		box(desk, Vector3(0,0.699,0.462),Vector3(0.86,0.79,0.04),cloth)
		box(desk, Vector3(0,0.702,0.495),Vector3(0.29,0.29,0.065),gold).rotation.z = PI/4
		box(desk, Vector3(0,0.702,0.535),Vector3(0.17,0.17,0.043),cloth).rotation.z = PI/4
		for x in [-0.66,0.66]:
			box(desk,Vector3(x,0.55,0.467),Vector3(0.089,1,0.054),timber)
	match role:
		Worker.Trade.BANK:
			box(desk,Vector3(0.24,1.181,-0.185),Vector3(0.76,0.08,0.51),plaster)
			for i in 3:
				round_part(desk,Vector3(-0.38-i*0.135,1.189+i*0.03,0),0.058,0.058,0.09+0.06*i,gold)
		Worker.Trade.SUPPLIES:
			for i in 3:
				box(desk,Vector3(-0.39,1.194+i*0.103,0),Vector3(0.63,0.1,0.46),stock[i])
			for i in 5:
				round_part(desk,Vector3(0.2+i*0.14,1.224,0.22),0.094,0.074,0.16,stock[i%2])
		Worker.Trade.RUNES:
			var jade := paint("3de8e0")
			jade.emission_enabled = true
			jade.emission = Color("23d6cb")
			var focus := Node3D.new()
			desk.add_child(focus)
			focus.position = Vector3(0.34,1.53,0)
			round_part(focus,Vector3.UP*0.143,0.18,0.001,0.286,jade)
			round_part(focus,Vector3.DOWN*0.143,0.001,0.18,0.286,jade)
			for s in [-1,1]:
				round_part(desk,Vector3(s*0.52,1.274,0),0.063,0.063,0.263,plaster)
				round_part(desk,Vector3(s*0.52,1.46,0),0.044,0.001,0.134,glass)
		Worker.Trade.FORGE:
			var coals := OmniLight3D.new()
			coals.light_color = Color("ff6c24")
			coals.light_energy = 2.0
			coals.omni_range = 2.5
			coals.position = Vector3(-1.04,1.68,1.64)
			add_child(coals)
			var steel := paint("41455a")
			box(desk,Vector3(0,0.755,0),Vector3(1.19,0.237,0.714),steel)
			box(desk,Vector3(0.26,0.897,0),Vector3(0.52,0.057,0.196),glass)
		Worker.Trade.INN:
			for x in [-2.63,2.63]:
				round_part(self,Vector3(x,0.81,0.61),0.864,0.864,0.137,oak)
				box(self,Vector3(x,0.38,0.61),Vector3(0.55,0.74,0.55),timber,true)
				for z in [-0.49,1.7]:
					box(self,Vector3(x,0.27,z),Vector3(1.26,0.51,0.39),oak,true)
				round_part(self,Vector3(x,0.978,0.61),0.133,0.168,0.21,glass)
			for i in 3:
				round_part(desk,Vector3(-0.68+i*0.24,1.234,0.12),0.096,0.097,0.18,stock[2])


func _trade_details(role: Worker.Trade) -> void:
	var back := -depth + 0.25
	var steel := paint("464354")
	match role:
		Worker.Trade.FORGE:
			# Log rounds, ore bins and stacked ingots flank the smith.
			for side in [-1,1]:
				var x: float = side * 1.65
				box(self,Vector3(x,0.42,back+0.38),Vector3(1.35,0.84,0.9),oak,true)
				for y in [0.22,0.68]:
					box(self,Vector3(x,y,back+0.38),Vector3(1.38,0.09,0.93),steel)
				for row in 3:
					for i in range(3-row):
						box(self,Vector3(x+(i-1+row*0.5)*0.39,0.96+row*0.205,back+0.38),Vector3(0.35,0.19,0.62),gold if side < 0 else steel)
				for i in 4:
					box(self,Vector3(x+(i-1.5)*0.304,2.08,back),Vector3(0.237,1.43,0.18),timber)
				for i in 3:
					var px: float = x+(i-1)*0.375
					box(self,Vector3(px,2.12,back+0.137),Vector3(0.057,0.68,0.089),oak)
					box(self,Vector3(px,2.45,back+0.13),Vector3(0.31,0.138,0.164),steel)
		Worker.Trade.BANK:
			for side in [-1,1]:
				for step in 2:
					var x: float = side*(half_width-0.56)
					var z: float = -0.71-step*1.18
					box(self,Vector3(x,0.36,z),Vector3(0.77,0.65,1.04),oak,true)
					box(self,Vector3(x,0.68,z),Vector3(0.82,0.14,1.08),timber)
					for end in [-1,1]:
						box(self,Vector3(x,0.413,z+end*0.305),Vector3(0.831,0.723,0.084),gold)
		Worker.Trade.INN:
			for x in [-2.67,2.67]:
				for i in 3:
					var height := 0.4 + i*0.25
					box(roof,Vector3(x+i*0.4-0.4,3.19-height/2,0.12),Vector3(0.034,height,0.034),timber)
					round_part(roof,Vector3(x+i*0.4-0.4,3.04-height,0.12),0.2,0.19,0.35,glass)
			var hearth := OmniLight3D.new()
			hearth.position = Vector3(-1.26,0.95,back+0.99)
			hearth.light_color = Color("ff8235")
			hearth.light_energy = 2.8
			hearth.omni_range = 3.5
			add_child(hearth)
		Worker.Trade.RUNES:
			for x in [-1.18,1.18]:
				for i in 3:
					var y := 2.9 - i*0.318
					box(roof,Vector3(x,y,-0.74),Vector3(0.014,0.59,0.014),gold)
					box(roof,Vector3(x,y-0.21,-0.74),Vector3(0.143,0.143,0.082),glass).rotation.z = PI/4
			for i in 2:
				var circle := TorusMesh.new()
				circle.inner_radius = 1.35-i*0.29
				circle.outer_radius = circle.inner_radius+0.053
				shape(self,circle,Vector3(0,0.087,0.28),gold)
		Worker.Trade.SUPPLIES:
			var produce := [paint("c64229"),paint("739b30")]
			for s in [-1,1]:
				var x: float = s * 1.77
				box(self,Vector3(x,0.465,1.54),Vector3(1.06,0.84,0.94),oak,true)
				for y in [0.22,0.57,0.87]:
					box(self,Vector3(x,y,1.54),Vector3(1.1,0.077,0.97),timber)
				for i in 3:
					for j in 3:
						var apple := SphereMesh.new()
						apple.radius = 0.158
						apple.height = 0.291
						apple.radial_segments = 8
						apple.rings = 5
						shape(self,apple,Vector3(x+(i-1)*0.328,0.995,1.54+(j-1)*0.296),produce[0 if s < 0 else 1])


func contains_player(p: Vector3) -> bool:
	return p.y < 2.6 and absf(p.x) < half_width and absf(p.z) < depth+.18


func update_view(player: CharacterBody3D) -> void:
	var p := to_local(player.global_position)
	var inside := contains_player(p)
	var eye := to_local(player.camera.global_position)
	roof.visible = not inside or (eye.y < 2.62 and absf(eye.x) < half_width+.5 and absf(eye.z) < depth+5.5)
	walls[0].visible = not inside or eye.z < depth - 0.28
	walls[1].visible = not inside or eye.z > -depth + 0.28
	walls[2].visible = not inside or eye.x > -half_width + 0.28
	walls[3].visible = not inside or eye.x < half_width - 0.28
	var distance := worker.global_position.distance_to(player.global_position)
	worker.tag.visible = distance < 6.5 and player.nearby_worker != worker
	if worker.tag.visible:
		worker.tag.text = "%s  ·  %s" % [worker.name, Worker.TITLES[worker.trade]]


func _flower_boxes() -> void:
	var blossom := paint("ff7c4b")
	var daisies := paint("fff0a9")
	var green := paint("348157")
	for side in [-1,1]:
		var x: float = side*half_width*0.54
		var pot := Vector3(x,1.14,-depth-0.35)
		box(walls[1],pot,Vector3(1.24,0.26,0.34),timber)
		box(walls[1],pot+Vector3.UP*0.115,Vector3(1.32,0.068,0.38),oak)
		for i in 8:
			var at := pot+Vector3((i-3.5)*0.15,0.2+0.05*cos(i*1.7),-0.06)
			round_part(walls[1],at,0.1,0.134,0.16,green)
			round_part(walls[1],at+Vector3(0,0.107,-0.065),0.051,0.092,0.126,blossom if i%3 else daisies).rotation.x = -0.7
		_lantern(walls[1], Vector3(side*(half_width-0.22),2.49,-depth-0.38))


func _chimney_smoke() -> void:
	var smoke := CPUParticles3D.new()
	smoke.amount = 21
	smoke.lifetime = 3.9
	smoke.position = Vector3(-1.6,7.52,-1.2)
	smoke.direction = Vector3(0.36,1,0.1)
	smoke.spread = 13
	smoke.gravity = Vector3(0.29,0.12,0)
	smoke.initial_velocity_min = 0.8
	smoke.initial_velocity_max = 1.2
	smoke.scale_amount_min = 0.36
	smoke.scale_amount_max = 0.62
	var puff := SphereMesh.new()
	puff.radial_segments = 9
	puff.rings = 5
	var ash := paint("f2dfc9")
	ash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ash.vertex_color_use_as_albedo = true
	puff.material = ash
	smoke.mesh = puff
	smoke.color_ramp = Gradient.new()
	smoke.color_ramp.colors = PackedColorArray([Color(1,1,1,0.19), Color(1,1,1,0)])
	smoke.scale_amount_curve = Curve.new()
	smoke.scale_amount_curve.max_value = 3
	smoke.scale_amount_curve.add_point(Vector2(0,0.55))
	smoke.scale_amount_curve.add_point(Vector2(1,3))
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	roof.add_child(smoke)
