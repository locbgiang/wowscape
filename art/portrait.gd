extends SubViewportContainer

const Cast := preload("res://art/cast.gd")
var figure: Node3D


func _ready() -> void:
	stretch = true
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	tooltip_text = "Drag to rotate"
	var view := SubViewport.new()
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	add_child(view)
	var studio := Node3D.new()
	view.add_child(studio)
	figure = Cast.create("Traveler")
	studio.add_child(figure)
	figure.rotation.y = -0.48
	var camera := Camera3D.new()
	studio.add_child(camera)
	camera.position = Vector3(0,1.11,3.45)
	camera.look_at(Vector3.UP*1.02)
	camera.fov = 38
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("192d3e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9bb3cc")
	env.ambient_light_energy = 0.51
	camera.environment = env
	for entry in [[Vector3(2,3,3),"ffdbac",0.91],[Vector3(-2,2,-1),"7bd7ff",1.35]]:
		var light := DirectionalLight3D.new()
		studio.add_child(light)
		light.position = entry[0]
		light.look_at(Vector3.ZERO)
		light.light_color = Color(entry[1])
		light.light_energy = entry[2]
	for i in 3:
		var base := MeshInstance3D.new()
		var stone := CylinderMesh.new()
		stone.top_radius = 0.62+i*0.03
		stone.bottom_radius = stone.top_radius
		stone.height = 0.029
		var surface := StandardMaterial3D.new()
		surface.albedo_color = Color("ac8450") if i == 1 else Color("334550")
		stone.material = surface
		base.mesh = stone
		base.position.y = -0.015-i*0.029
		studio.add_child(base)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		figure.rotate_y(event.relative.x*0.018)
		accept_event()
