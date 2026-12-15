extends MultiMeshInstance3D

# Small clods leave the trailing boot at push-off. Reuse the same pool for spray.
const CAPACITY := 48
var hero: CharacterBody3D
var rig: Skeleton3D
var boots: Array[int]
var rng := RandomNumberGenerator.new()
var positions := PackedVector3Array()
var droplets := PackedByteArray()
var speeds := PackedVector3Array()
var life := PackedFloat32Array()
var cursor := 0
var half_step := -1
var wet := false
var grounded := true
var impact := 0.
var spray_timer := 0.
var sea: ShaderMaterial
var water_y: float


func _ready() -> void:
	hero = get_parent()
	top_level = true
	global_transform = Transform3D.IDENTITY
	rig = hero.model.get_node("Character").rig
	for foot in ["foot.L","foot.R"]:
		boots.append(rig.find_bone(foot))
	var surface: MeshInstance3D = hero.water.get_node("Surface")
	water_y = surface.global_position.y
	sea = surface.get_active_material(0)
	rng.seed = 3731
	var fleck := SphereMesh.new()
	fleck.radius = .5
	fleck.height = 1.
	fleck.radial_segments = 5
	fleck.rings = 2
	var dye := StandardMaterial3D.new()
	dye.vertex_color_use_as_albedo = true
	fleck.material = dye
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = fleck
	multimesh.instance_count = CAPACITY
	multimesh.visible_instance_count = 0
	positions.resize(CAPACITY)
	droplets.resize(CAPACITY)
	speeds.resize(CAPACITY)
	life.resize(CAPACITY)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func scatter(origin: Vector3, count: int, strength: float, spray: bool) -> void:
	if spray: origin.y = water_y+.02
	for i in count:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)
		positions[cursor] = origin+axis*rng.randf_range(.03,.19)
		speeds[cursor] = (axis*rng.randf_range(.31,1.26)+Vector3.UP*rng.randf_range(.68,1.83))*strength
		droplets[cursor] = int(spray)
		life[cursor] = rng.randf_range(.18,.36)
		cursor = (cursor+1)%CAPACITY


func _process(delta: float) -> void:
	var clip: AnimationPlayer = hero.model_animation
	var swimming: bool = hero.swimming
	var floor_now := hero.is_on_floor()
	var p := hero.global_position
	var afloat := swimming and p.y>water_y-1.28
	sea.set_shader_parameter("swimmer",Vector3(p.x,1. if afloat else 0.,p.z))
	spray_timer -= delta
	if swimming and not wet:
		scatter(p,24,1.92,true)
	elif afloat and hero.ground_speed>1. and spray_timer<=0.:
		spray_timer = .154
		scatter(p,4,.77,true)
	elif floor_now and not swimming and p.z<11.85:
		if not grounded and impact>4.:
			scatter(p,12,1.,false)
		elif clip.current_animation in [&"Walk",&"Sprint"] and hero.ground_speed>4.:
			var phase := fposmod(clip.current_animation_position/clip.current_animation_length-.23,1.)
			var step := int(phase*2.)
			if step!=half_step:
				var at := rig.to_global(rig.get_bone_global_pose(boots[step]).origin)
				at.y = p.y+.03
				scatter(at,4,.67,false)
				half_step = step
	impact = -hero.velocity.y
	wet = swimming
	grounded = floor_now
	var shown := 0
	for i in CAPACITY:
		if life[i]<=0.: continue
		life[i] -= delta
		speeds[i].y -= 9.8*delta
		positions[i] += speeds[i]*delta
		var size := .073*smoothstep(0.,.25,life[i])
		var spray := droplets[i] == 1
		var scale_y := 1.46 if spray else .61
		multimesh.set_instance_color(shown,Color("dcffff") if spray else Color("deb274"))
		multimesh.set_instance_transform(shown,Transform3D(Basis.from_scale(Vector3(1,scale_y,1)*size),positions[i]))
		shown+=1
	multimesh.visible_instance_count = shown
