extends StaticBody3D

signal depleted
signal respawned

const LOGS_PER_TREE := 4
const RESPAWN_SECONDS := 8.0

var species := "Ash"
var log_item := "log"
var wood_xp := 25
var logs_remaining := LOGS_PER_TREE
var respawn_time := 0.0

@onready var foliage: MeshInstance3D = $Foliage
@onready var trunk: MeshInstance3D = $Trunk
@onready var stump: MeshInstance3D = $Stump
@onready var trunk_collision: CollisionShape3D = $Collision


func _physics_process(delta: float) -> void:
	if logs_remaining > 0:
		return
	respawn_time -= delta
	if respawn_time <= 0.0:
		logs_remaining = LOGS_PER_TREE
		trunk.show()
		foliage.show()
		stump.hide()
		trunk_collision.set_deferred("disabled", false)
		set_physics_process(false)
		respawned.emit()


func harvest() -> bool:
	if logs_remaining <= 0:
		return false
	logs_remaining -= 1
	if logs_remaining == 0:
		trunk.hide()
		foliage.hide()
		stump.show()
		trunk_collision.set_deferred("disabled", true)
		respawn_time = RESPAWN_SECONDS
		set_physics_process(true)
		depleted.emit()
	return true


func _ready() -> void:
	add_to_group("woodcutting_trees")
	set_physics_process(false)
	if species == "Oak":
		log_item = "oak_log"
		wood_xp = 35
	elif species == "Willow":
		log_item = "willow_log"
		wood_xp = 45
	add_to_group(species)
	if is_in_group("grove"):
		return
	trunk.material_override = bark_finish()
	var leaves := ShaderMaterial.new()
	leaves.shader = preload("res://art/canopy.gdshader")
	var base := foliage.get_active_material(0) as StandardMaterial3D
	leaves.set_shader_parameter("leaf", base.albedo_color if base else Color("509142"))
	foliage.material_override = leaves
	for crown in foliage.get_children():
		if crown.name == "LeafSprays":
			continue
		crown.material_override = leaves
	# Wild trees duplicate the town tree, including its generated branches.
	if trunk.has_node("Boughs"):
		return
	var sprays := MeshInstance3D.new()
	sprays.name = "LeafSprays"
	sprays.mesh = crown(hash(name),Color("438538"))
	foliage.add_child(sprays)
	var boughs := Node3D.new()
	boughs.name = "Boughs"
	trunk.add_child(boughs)
	var branch := CylinderMesh.new()
	branch.material = trunk.get_active_material(0)
	branch.radial_segments = 8
	branch.height = 1.52
	branch.bottom_radius = 0.26
	branch.top_radius = 0.09
	for i in 4:
		var angle := i * PI * 0.5
		var limb := MeshInstance3D.new()
		limb.mesh = branch
		limb.position = Vector3(0.54 * cos(angle), 0.58 + 0.14 * i, -0.54 * sin(angle))
		limb.rotation = Vector3(0, angle, -0.82)
		boughs.add_child(limb)


# Each tree has independent harvest state. Reuse the crown mesh across the grove.
static var grove_meshes := {}
static var timber := {}
static var bark_paint: ShaderMaterial


static func bark_finish() -> ShaderMaterial:
	if not bark_paint:
		bark_paint = ShaderMaterial.new()
		bark_paint.shader = preload("res://art/bark.gdshader")
	return bark_paint


static func plant(parent: Node3D, species: String, at: Vector3, height: float, variation: int) -> void:
	var tree := new()
	tree.name = species
	tree.position = at
	tree.rotation.y = fposmod(at.x*9.77+at.z*3.74,TAU)
	tree.add_to_group("grove")
	tree.species = species
	var oak := species == "Oak"
	var radius := 0.23 if oak else 0.18
	if not timber.has(species):
		var bark := bark_finish()
		timber[species] = {}
		for part in ["Trunk","Stump"]:
			var mesh := CylinderMesh.new()
			mesh.height = 2.28 if part == "Trunk" else 0.38
			mesh.radial_segments = 8
			mesh.bottom_radius = radius
			mesh.top_radius = radius*0.68 if part == "Trunk" else radius
			mesh.material = bark
			timber[species][part] = mesh
	for part in timber[species]:
		var obj := MeshInstance3D.new()
		obj.name = part
		obj.mesh = timber[species][part]
		obj.position.y = obj.mesh.height/2
		obj.visible = part == "Trunk"
		tree.add_child(obj)
	for part in [["Collision",2.6],["StumpCollision",0.38]]:
		var body := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.height = part[1]
		cylinder.radius = radius + 0.06
		body.shape = cylinder
		body.position.y = cylinder.height/2
		body.name = part[0]
		tree.add_child(body)
	var leaves := MeshInstance3D.new()
	leaves.name = "Foliage"
	var key := species + str(variation)
	if not grove_meshes.has(key):
		grove_meshes[key] = _canopy(species,variation)
	leaves.mesh = grove_meshes[key]
	leaves.position.y = 1.48 if species != "Willow" else 1.73
	var width := minf(1.82,height*.35) if oak else 0.74+height*0.085
	leaves.scale = Vector3(width,height,width)
	tree.add_child(leaves)
	parent.add_child(tree)


static func _canopy(species: String, variation: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shade: Color = {"Oak":Color("29592e"),"Willow":Color("298466"),"Ash":Color("649337")}[species]
	shade = shade.lightened(variation * 0.023)
	var willow := species == "Willow"
	# Overlapping lobes around a central crown. Willows trail below the branches.
	for j in range(13 if willow else 7):
		var angle := j*2.4+variation
		var offset := Vector3(cos(angle),0,sin(angle))*0.63
		var length := 0.34 if species == "Oak" else 0.42
		var width := 0.64 if species == "Oak" else 0.48
		offset.y = 0.42 + sin(angle*3.1)*0.07
		if willow:
			length = 0.39 + 0.074*sin(j*4.5)
			offset.y = 0.36
			width = 0.34
		if j == 0:
			length = 0.42
			offset = Vector3(0,0.58,0)
			width = 0.89
		var previous := PackedVector3Array()
		for layer in 6:
			var pitch := PI*(layer/5.0-0.5)
			var radius := cos(pitch)*width
			if willow and j > 0:
				radius *= 0.77+sin(pitch)*0.62
			var ring := PackedVector3Array()
			for i in 8:
				var a := TAU*i/8+angle
				ring.append(offset+Vector3(cos(a)*radius,sin(pitch)*length,sin(a)*radius))
			if layer:
				tool.set_color(shade.darkened(0.29).lerp(shade.lightened(0.18),layer/5.0).srgb_to_linear())
				for i in 8:
					var n := (i+1)%8
					for v in [previous[i],previous[n],ring[i],ring[i],previous[n],ring[n]]:
						tool.add_vertex(v)
			previous = ring
		# Pointed sprays extend past the crown and trail along willow branches.
		for k in (17 if willow else 28):
			var azimuth := k*2.4
			var normal := Vector3(cos(azimuth),sin(k*17.4)*.8,sin(azimuth)).normalized()
			var p := offset+normal*Vector3(width,length,width)
			var side := Vector3(-normal.z,0,normal.x)*.121
			var tip := p+normal*Vector3(.135,.022,.135)+Vector3.DOWN*(.043 if not willow else .111)
			tool.set_color(shade.lightened(.095+.089*sin(k)).srgb_to_linear())
			tool.add_vertex(p-side)
			tool.add_vertex(tip)
			tool.add_vertex(p+side+Vector3.UP*.059)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://art/leafage.gdshader")
	tool.set_material(paint)
	tool.generate_normals()
	return tool.commit()


# Clusters of broad painted leaves along irregular, overlapping crowns.
static func crown(seed_value: int, hue: Color) -> Mesh:
	var rand := RandomNumberGenerator.new()
	rand.seed = seed_value
	var leaves := SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var a := i*2.4
		var h := i/24.0
		var off := Vector3(cos(a)*(1.0-h),h*1.65,sin(a)*(1-h)) * 1.43
		var radius := rand.randf_range(0.46,0.96)
		var shade := hue.darkened(0.33).lerp(hue.lightened(0.18), h)
		for j in 165:
			var normal := Vector3(rand.randfn(),rand.randfn(),rand.randfn()).normalized()
			var p := off + normal * Vector3(radius,radius*0.7,radius)
			var length := rand.randf_range(0.14,0.34)
			var side := normal.cross(Vector3.UP).normalized()*length
			var tip := side.cross(normal)*0.93
			leaves.set_normal((normal+Vector3.UP*1.4).normalized())
			leaves.set_color(shade.lerp(Color("d4df59"),rand.randf()*0.32*maxf(normal.y,0)))
			for v in [p-side,p+tip,p+side,p-side,p+side,p-tip]:
				leaves.add_vertex(v)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://art/boughs.gdshader")
	leaves.set_material(mat)
	return leaves.commit()
