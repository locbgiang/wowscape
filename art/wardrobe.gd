extends Node3D

# Build costume pieces in the rig's rest space and bind them to the existing
# animation bones. All of the trim and hair share a single mesh and material.
const GOLD := Color("f7bf56")
const INK := Color("192739")
const CREAM := Color("ffdf9c")
const CORAL := Color("dd4932")
const HAIR := Color("562f33")
const JADE := Color("10767a")
const HERO_PALETTE := {
	"Tunic - Weathered blue": Color("176973"), "Trousers - Olive": Color("29324a"),
	"Leather": Color("85412a"), "Dark leather": Color("412638"),
	"Skin": Color("e89a6e"), "Brass": GOLD, "Linen collar": CREAM,
	"Hair": HAIR, "Eyes": Color("163343"), "Lips": Color("8a4235")
}
const GOBLIN_PALETTE := {
	"Moss green skin": Color("78a84e"), "Nose and eyelids": Color("a7bf52"),
	"Dark leather": Color("442336"), "Worn ochre tunic": Color("633755"),
	"Amber eyes": Color("ffc434"), "Dull brass": GOLD, "Linen bindings": Color("e9bd86")
}

@export var royal := false

var surface := SurfaceTool.new()
var rig: Skeleton3D
var bone := -1


func _ready() -> void:
	var skeletons := find_children("*", "Skeleton3D", true, false)
	if not skeletons.is_empty():
		rig = skeletons[0]
	var palette := HERO_PALETTE if rig else GOBLIN_PALETTE
	var materials := {}
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var original := part.get_active_material(0) as StandardMaterial3D
		if not original:
			continue
		var key := original.resource_name
		if not materials.has(key):
			var paint := original.duplicate() as StandardMaterial3D
			paint.albedo_color = palette.get(key, original.albedo_color)
			paint.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
			paint.roughness = 0.77
			paint.rim_enabled = true
			paint.rim = 0.23
			paint.rim_tint = 0.65
			materials[key] = paint
		part.material_override = materials[key]
		if not rig and part.name.begins_with("Brow"):
			part.rotation.z = signf(part.position.x) * 0.31
		if rig and (part.name.begins_with("HairSweep") or part.name in [&"Nose", &"Cloak", &"Mantle", &"Fringe", &"TunicHem", &"SatchelStrap", &"Mouth"]):
			part.hide()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if rig:
		_adventurer()
		_cape()
	elif royal:
		_duke()
	else:
		_scout()
	surface.generate_normals()
	var cloth := StandardMaterial3D.new()
	cloth.vertex_color_use_as_albedo = true
	cloth.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	cloth.roughness = 0.8
	_add_mesh("Finery", surface.commit(), cloth)


func _add_mesh(piece: String, mesh: Mesh, material: Material) -> void:
	var model := MeshInstance3D.new()
	model.name = piece
	model.mesh = mesh
	model.material_override = material
	if rig:
		model.skeleton = NodePath("..")
		model.skin = rig.create_skin_from_rest_transforms()
		rig.add_child(model)
	else:
		add_child(model)


func _bind(tool: SurfaceTool, joint: int) -> void:
	tool.set_bones(PackedInt32Array([joint, 0, 0, 0]))
	tool.set_weights(PackedFloat32Array([1, 0, 0, 0]))


# Each row describes an elliptical cross section (x, height, z, width, depth).
func _loft(color: Color, rows: Array, sides := 12) -> void:
	if rig:
		_bind(surface, bone)
	surface.set_color(color.srgb_to_linear())
	var prev := PackedVector3Array()
	for row in rows:
		var ring := PackedVector3Array()
		for i in sides:
			var angle := TAU * i / sides
			ring.append(Vector3(row[0] + cos(angle) * row[3], row[1], row[2] + sin(angle) * row[4]))
		if not prev.is_empty():
			for i in sides:
				var j := (i + 1) % sides
				for v in [prev[i], prev[j], ring[i], ring[i], prev[j], ring[j]]:
					surface.add_vertex(v)
		prev = ring


func _bead(color: Color, p: Vector3, size: Vector3) -> void:
	var rows := []
	for i in 7:
		var a := PI * (i / 6.0 - 0.5)
		rows.append([p.x, p.y + size.y * sin(a), p.z, size.x * cos(a), size.z * cos(a)])
	_loft(color, rows)


func _adventurer() -> void:
	bone = rig.find_bone("head")
	_loft(Color("de885d"), [[0,1.582,0.14,0.014,0.008],[0,1.598,0.147,0.017,0.016],[0,1.635,0.137,0.005,0.005]],8)
	# A tied crest keeps the silhouette readable from the chase camera.
	_bead(GOLD, Vector3(0.018, 1.834, -0.127), Vector3(0.084, 0.044, 0.075))
	for i in 3:
		var x := (i - 1) * 0.05
		_loft(HAIR if i != 1 else Color("713932"), [
			[0.02+x,1.845,-0.138,0.03,0.04],
			[0.04+x,1.917,-0.167,0.054,0.073],
			[0.05+x,1.966,-0.179,0.046,0.061],
			[0.051+x,1.994-absf(x)*0.36,-0.191,0.003,0.002]], 9)
	# Swept, tapered locks around the nape, with a part above the left brow.
	for i in 13:
		var a := PI * (0.89 + i * 0.102)
		var x := cos(a)
		var z := sin(a)
		_loft([HAIR, Color("713a31"), Color("633134")][i % 3], [
			[x * 0.189 + 0.016, 1.494 + 0.047 * sin(i * 2.1), z * 0.16 - 0.03, 0.001, 0.001],
			[x * 0.157, 1.647, z * 0.148 - 0.02, 0.057, 0.061],
			[x * 0.12 - 0.018, 1.78, z * 0.117 - 0.02, 0.068, 0.061],
			[x * 0.073 - 0.028, 1.857, z * 0.08 - 0.01, 0.041, 0.034],
			[-0.035, 1.88, -0.02, 0.005, 0.004]], 8)
	for i in 6:
		var x := (i - 2.5) * 0.053
		var side := -1 if i < 2 else 1
		_loft(Color("703830") if i % 2 else HAIR, [
			[x + side * 0.044, 1.7 - absf(x) * 0.45, 0.17 - x * x * 4.1, 0.001, 0.001],
			[x, 1.755, 0.145 - x * x * 3.2, 0.056, 0.038],
			[x * 0.65 - 0.04, 1.83, 0.082, 0.059, 0.045],
			[x * 0.42 - 0.04, 1.861, 0.043, 0.043, 0.025],
			[-0.046, 1.88, -0.024, 0.004, 0.004]], 9)
	for s in [-1, 1]:
		_bead(Color("fff1cd"), Vector3(s * 0.064, 1.644, 0.136), Vector3(0.031, 0.021, 0.01))
		_bead(INK, Vector3(s * 0.063, 1.645, 0.144), Vector3(0.016, 0.022, 0.006))
		_bead(Color("276065"), Vector3(s * 0.063, 1.639, 0.149), Vector3(0.011, 0.012, 0.002))
		_bead(Color("8e473e"), Vector3(s * 0.017, 1.544, 0.138), Vector3(0.019, 0.004, 0.005))
		_bead(Color("8e473e"), Vector3(s * 0.033, 1.548, 0.136), Vector3(0.006, 0.005, 0.005))
		_bead(Color.WHITE, Vector3(s * 0.065 + 0.004, 1.655, 0.149), Vector3.ONE * 0.004)
		_bead(GOLD, Vector3(s * 0.176, 1.586, 0.02), Vector3(0.014, 0.024, 0.014))
	bone = rig.find_bone("spine")
	_loft(Color("783727"), [[0.157,0.76,0.131,0.039,0.022], [0.054,0.926,0.148,0.04,0.019], [-0.061,1.11,0.16,0.04,0.02], [-0.143,1.295,0.134,0.04,0.022]])
	_loft(CORAL, [[0,1.235,0,0.235,0.165], [0,1.3,0,0.322,0.202], [0,1.39,0,0.228,0.162], [0,1.42,0,0.09,0.09]])
	_loft(Color("ff7543"), [[0,1.32,0,0.29,0.2], [0,1.4,0,0.211,0.167], [0,1.455,0,0.168,0.134], [0,1.45,0,0.08,0.08]])
	_bead(GOLD, Vector3(-0.135,1.305,0.176), Vector3(0.055,0.054,0.027))
	_bead(JADE, Vector3(-0.135,1.305,0.198), Vector3(0.031,0.032,0.014))
	bone = rig.find_bone("hips")
	_loft(Color("155967"), [[0,0.607,0,0.295,0.185], [0,0.682,0,0.28,0.18], [0,0.754,0,0.23,0.145]])
	_loft(GOLD, [[0,0.618,0,0.297,0.187], [0,0.638,0,0.294,0.186]])
	for s in [-1, 1]:
		var suffix := ".L" if s < 0 else ".R"
		bone = rig.find_bone("upper_arm" + suffix)
		_loft(INK, [[s*0.36,1.135,0,0.103,0.114], [s*0.33,1.246,0,0.144,0.155], [s*0.3,1.355,0,0.108,0.112], [s*0.3,1.377,0,0.001,0.001]])
		_loft(GOLD, [[s*0.35,1.18,0,0.126,0.137], [s*0.346,1.206,0,0.137,0.147]])
		bone = rig.find_bone("forearm" + suffix)
		for y in [0.705, 0.885]:
			var x: float = s * (0.42 - (y - 0.68) * 0.112)
			_loft(GOLD, [[x,y,0,0.084,0.089], [x,y+0.023,0,0.084,0.089]])
		bone = rig.find_bone("shin" + suffix)
		_loft(Color("a15731"), [[s*0.16,0.28,0,0.099,0.101], [s*0.16,0.36,0,0.116,0.113], [s*0.16,0.37,0,0.085,0.09]])


func _cape() -> void:
	var cloth := SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	_bind(cloth, rig.find_bone("spine"))
	for row in 18:
		for column in 24:
			for offset in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.DOWN, Vector2.RIGHT, Vector2.ONE]:
				var uv: Vector2 = (Vector2(column, row) + offset) / Vector2(24, 18)
				var x := uv.x * 2.0 - 1.0
				var y := uv.y
				var fold := 0.024 * cos(4 * PI * x) * (0.5 + y)
				cloth.set_uv(uv)
				cloth.add_vertex(Vector3(x * (0.218 + y * 0.117), 1.285 - y * (0.815 - absf(x) * 0.13), -0.157 - 0.109*y - 0.106*y*y + x*x*0.04 + fold * y))
	cloth.generate_normals()
	var weave := ShaderMaterial.new()
	weave.shader = preload("res://art/mariner_cape.gdshader")
	_add_mesh("MarinerCape", cloth.commit(), weave)


func _scout() -> void:
	_loft(Color("41243a"), [[0,0.339,0,0.27,0.19], [0,0.446,0,0.295,0.208], [0,0.556,0,0.276,0.195]])
	_loft(Color("ad3531"), [[0,0.82,0,0.272,0.206], [0,0.91,0,0.298,0.229], [0,0.995,0,0.18,0.154]])
	_loft(GOLD, [[0,0.845,0,0.285,0.222], [0,0.867,0,0.289,0.224]])
	for s in [-1, 1]:
		_loft(Color("904435"), [[s*0.32,0.73,0,0.108,0.109], [s*0.32,0.794,0,0.113,0.113]])
		_bead(GOLD, Vector3(s*0.363,1.212,-0.01), Vector3(0.023,0.038,0.024))
		_bead(CREAM, Vector3(s*0.13+0.007,1.29,0.25), Vector3.ONE*0.009)
		_loft(CREAM, [[s*0.12,1.073,0.285,0.026,0.027], [s*0.126,1.115,0.301,0.022,0.025], [s*0.134,1.181,0.303,0.001,0.001]])
	for i in 5:
		var z := i * 0.064 - 0.15
		_loft(Color("42223c"), [[0,1.38,z,0.079,0.081], [0,1.486,z,0.058,0.063], [0.024,1.52 + i*0.033,z-0.082,0.001,0.001]], 8)



func _duke() -> void:
	var silver := Color("ece3c5")
	var velvet := Color("702442")
	_loft(INK, [[0,0,0,0.39,0.26], [0,0.74,0,0.286,0.209], [0,1.178,0,0.371,0.225], [0,1.28,0,0.135,0.15]])
	for y in [0.06, 0.114, 0.715]:
		var width: float = 0.4 - y*0.135
		_loft(GOLD, [[0,y,0,width,0.27-y*0.067], [0,y+0.034,0,width,0.27-y*0.067]])
	_bead(velvet, Vector3(0,1.171,0), Vector3(0.515,0.149,0.276))
	_bead(silver, Vector3(0,1.267,0), Vector3(0.452,0.107,0.263))
	_bead(GOLD, Vector3(0,1.153,0.274), Vector3(0.073,0.072,0.037))
	_bead(JADE, Vector3(0,1.153,0.303), Vector3(0.042,0.042,0.018))
	_bead(Color("bf7850"), Vector3(0,1.53,0), Vector3(0.239,0.288,0.207))
	_bead(silver, Vector3(0,1.56,-0.07), Vector3(0.262,0.265,0.194))
	_loft(silver, [[0,1.20,0.223,0.003,0.002], [0,1.36,0.155,0.165,0.113], [0,1.474,0.119,0.216,0.112]])
	_bead(Color("bd674a"), Vector3(0,1.507,0.196), Vector3(0.044,0.057,0.054))
	for s in [-1, 1]:
		_bead(velvet, Vector3(s*0.36,0.91,0), Vector3(0.126,0.303,0.143))
		_bead(Color("bf7850"), Vector3(s*0.36,0.65,0.039), Vector3(0.083,0.118,0.1))
		_bead(INK, Vector3(s*0.092,1.561,0.19), Vector3(0.023,0.03,0.017))
		_bead(silver, Vector3(s*0.098,1.619,0.185), Vector3(0.073,0.019,0.02))
		_bead(silver, Vector3(s*0.078,1.456,0.214), Vector3(0.095,0.034,0.045))
	_loft(GOLD, [[0,1.698,0,0.251,0.217], [0,1.80,0,0.269,0.236]])
	for i in 8:
		var x := sin(i*TAU/8)*0.206
		var z := cos(i*TAU/8)*0.183
		_loft(GOLD, [[x,1.79,z,0.091,0.072], [x,1.922,z,0.004,0.004]], 6)
		_bead(JADE, Vector3(x,1.918,z), Vector3.ONE*0.025)
