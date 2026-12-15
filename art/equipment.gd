extends RefCounted

# Cross-sections are in the Traveler's rest space. Both viewports use the
# same mesh resources, with independent bones and animation playback.
const Items = preload("res://scripts/gameplay/items.gd")
static var meshes := {}
var surface := SurfaceTool.new()
var metal: Color
var trim: Color
var shade: Color
var jewel: Color
var skeleton: Skeleton3D


func build(rig: Skeleton3D, item: String) -> ArrayMesh:
	if meshes.has(item):
		return meshes[item]
	skeleton = rig
	var tier := Items.rank(item)-1
	metal = Color(["c47339","9294a6","76aad1"][tier])
	trim = Color(["ffce7f","e5eeee","ffe194"][tier])
	jewel = Color(["5ad8b4","f35c51","31faff"][tier])
	shade = metal.darkened(0.48)
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	match Items.slot(item):
		"helmet": _helm()
		"chestplate": _cuirass()
		"platelegs": _legs()
		"shield": _shield()
		"sword": _sword()
	surface.generate_normals()
	meshes[item] = surface.commit()
	return meshes[item]


func _bind(joint: String) -> void:
	surface.set_bones(PackedInt32Array([skeleton.find_bone(joint),0,0,0]))
	surface.set_weights(PackedFloat32Array([1,0,0,0]))


# Rows specify height, half-width, half-depth, then optional forward offset.
func _shell(color: Color, rows: Array, x := 0.0, sides := 16, frame := Transform3D.IDENTITY) -> void:
	var prev := PackedVector3Array()
	surface.set_color(color.srgb_to_linear())
	for row in rows:
		var ring := PackedVector3Array()
		for i in sides:
			var a := TAU*i/sides
			ring.append(frame*Vector3(x+row[1]*cos(a),row[0],row[2]*sin(a)+(row[3] if row.size()>3 else 0.0)))
		if not prev.is_empty():
			for i in sides:
				var n := (i+1)%sides
				for v in [prev[i],prev[n],ring[i],ring[i],prev[n],ring[n]]:
					surface.add_vertex(v)
		prev = ring


func _helm() -> void:
	_bind("head")
	_shell(metal,[[1.823,.207,.214,-.027],[1.972,.235,.241,-.027],[2.026,.167,.188,-.023],[2.059,.067,.089,-.022],[2.074,0,0]],-.008)
	_shell(shade,[[1.81,.182,.188,-.022],[1.839,.219,.226,-.027],[1.866,.208,.22,-.027]])
	_shell(trim,[[1.832,.22,.228,-.027],[1.851,.218,.227,-.027]])
	_shell(trim,[[1.84,.02,.224,-.027],[1.98,.026,.245,-.023],[2.063,.024,.108,-.022],[2.083,0,0]])
	_shell(jewel,[[1.804,0,0,.202],[1.853,.034,.015,.201],[1.909,0,0,.197]],0,4)
	for side in [-1,1]:
		_shell(metal,[[1.615,.014,.016,.049],[1.68,.044,.078,.043],[1.82,.052,.122,.013],[1.864,.036,.074]],side*.158,8)
		_shell(trim,[[1.72,0,0],[1.77,.04,.055],[1.82,0,0]],side*.19,8)


func _cuirass() -> void:
	_bind("spine")
	_shell(shade,[[1.084,.216,.151],[1.21,.2,.15],[1.42,.25,.184],[1.52,.274,.157],[1.596,.101,.106]])
	for i in 3:
		var y := 1.112+i*.081
		_shell(metal,[[y,.233,.182],[y+.089,.222,.169]])
		_shell(trim,[[y,.235,.183],[y+.012,.234,.183]])
	_shell(metal,[[1.308,.217,.171],[1.414,.261,.202],[1.49,.282,.204],[1.56,.238,.18],[1.596,.105,.109]])
	_shell(trim,[[1.303,.219,.173],[1.323,.227,.179]])
	_shell(trim,[[1.561,.24,.183],[1.606,.108,.111]])
	for s in [-1,1]:
		_shell(trim,[[1.321,0,0,s*.178],[1.45,.107,.025,s*.192],[1.562,0,0,s*.138]],0,4)
		_shell(jewel,[[1.38,0,0,s*.205],[1.449,.049,.014,s*.213],[1.516,0,0,s*.179]],0,4)
		_bind("upper_arm.L" if s<0 else "upper_arm.R")
		_shell(metal,[[1.328,.125,.137],[1.414,.145,.164],[1.508,.123,.149],[1.565,.071,.103],[1.577,0,0]],s*.259,12)
		_shell(trim,[[1.342,.132,.145],[1.366,.139,.154]],s*.259,12)
		_bind("forearm.L" if s<0 else "forearm.R")
		_shell(shade,[[.857,.068,.081,.017],[1.057,.095,.102],[1.113,.092,.096]],s*.312,12)
		_shell(trim,[[1.045,.098,.105],[1.07,.098,.105]],s*.312,12)
		_bind("spine")


func _legs() -> void:
	_bind("hips")
	_shell(shade,[[.863,.27,.192],[1.02,.246,.196],[1.125,.215,.18]])
	_shell(trim,[[.887,.27,.196],[.908,.268,.197]])
	for s in [-1,1]:
		_bind("thigh.L" if s<0 else "thigh.R")
		_shell(metal,[[.476,.121,.155],[.569,.124,.153],[.755,.126,.15],[.87,.124,.15],[.892,.081,.097]],s*.124,12)
		_shell(trim,[[.768,.129,.153],[.793,.131,.154]],s*.124,12)
		_bind("shin.L" if s<0 else "shin.R")
		_shell(shade,[[.16,.077,.089],[.37,.108,.116],[.445,.127,.15],[.525,.12,.148]],s*.136,12)
		_shell(metal,[[.162,.085,.104],[.342,.119,.131],[.448,.122,.153]],s*.136,12)
		_shell(trim,[[.35,.123,.14],[.374,.124,.146]],s*.136,12)
		_shell(trim,[[.399,0,0,.133],[.515,.115,.049,.14],[.631,0,0,.133]],s*.13,6)
		_shell(metal,[[.427,0,0,.15],[.516,.09,.04,.16],[.606,0,0,.15]],s*.13,6)


func _shield() -> void:
	_bind("forearm.R")
	var frame := Transform3D(Basis(Vector3.UP,1.22),Vector3(.451,.887,.034))
	_shell(trim,[[-.464,0,0],[-.205,.247,.051],[.256,.307,.056],[.332,0,0]],0,8,frame)
	_shell(shade,[[-.403,0,0],[-.19,.218,.055],[.23,.277,.064],[.304,0,0]],0,8,frame)
	_shell(metal,[[-.338,0,0,.033],[-.173,.174,.033,.035],[.197,.239,.035,.037],[.27,0,0,.027]],0,8,frame)
	_shell(trim,[[-.262,0,0,.074],[.061,.164,.026,.078],[.228,0,0,.074]],0,4,frame)
	_shell(jewel,[[-.116,0,0,.099],[.061,.075,.024,.104],[.167,0,0,.099]],0,4,frame)


func _sword() -> void:
	# Imported rest space faces +Z. The negative-X arm is the anatomical right.
	_bind("forearm.L")
	var frame := Transform3D(Basis(Vector3.UP,-.39)*Basis(Vector3.RIGHT,1.10),Vector3(-.297,.728,.033))
	_shell(shade,[[-.16,.024,.024],[.15,.024,.024]],0,8,frame)
	_shell(trim,[[-.193,0,0],[-.161,.047,.047],[-.121,.027,.027]],0,8,frame)
	_shell(trim,[[.097,.031,.025],[.136,.167,.043],[.172,.175,.045],[.185,.055,.029]],0,8,frame)
	_shell(metal,[[.174,.059,.028],[.264,.069,.028],[.949,.042,.021],[1.104,0,0]],0,4,frame)
	_shell(trim,[[.208,.009,.031],[.852,.005,.025],[.945,0,0]],0,4,frame)
