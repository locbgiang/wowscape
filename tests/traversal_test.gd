extends SceneTree

var hero
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(value: bool, message: String) -> void:
	if not value:
		push_error("%s at %s during %s" % [message,hero.position,hero.model_animation.assigned_animation])
		failed = true


func wait_frames(n: int) -> void:
	for i in n: await physics_frame


func run() -> void:
	var scene := preload("res://scenes/main.tscn").instantiate()
	hero = scene.get_node("Player")
	hero.persistence_enabled = false
	root.add_child(scene)
	await wait_frames(20)
	var start: float = hero.position.y
	Input.action_press("move_forward")
	Input.action_press("stroll")
	await wait_frames(26)
	check(hero.model_animation.current_animation == "Stroll" and absf(hero.ground_speed-1.56)<.02,"Controlled walk")
	Input.action_release("stroll")
	await wait_frames(24)
	check(hero.model_animation.current_animation == "Walk" and absf(hero.ground_speed-6.)<.02,"Free run")
	Input.action_press("sprint")
	await wait_frames(25)
	check(hero.model_animation.current_animation == "Sprint" and absf(hero.ground_speed-8.4)<.02 and hero.dash_view>.6,"Full sprint")
	Input.action_release("sprint")
	Input.action_release("move_forward")
	await wait_frames(5)
	check(hero.model_animation.assigned_animation == "Brake","Foot plant")
	await wait_frames(24)
	check(hero.ground_speed<.01,"Brake to rest")
	for held in [false,true]:
		Input.action_press("jump")
		await wait_frames(2)
		if not held: Input.action_release("jump")
		var apex := 0.
		var fall := false
		var land := false
		for i in 64:
			apex = maxf(apex,hero.position.y-start)
			fall = fall or hero.model_animation.assigned_animation == "Fall"
			land = land or hero.model_animation.assigned_animation == "Land"
			await physics_frame
		Input.action_release("jump")
		check(fall and land and hero.is_on_floor(),"Air and landing poses")
		check(apex>1.35 if held else apex<1.12,"Variable jump height")
	hero.global_position = Vector3(-40.15,.1,-15)
	hero.velocity = Vector3.ZERO
	await wait_frames(20)
	Input.action_press("move_forward")
	await wait_frames(47)
	Input.action_press("jump")
	await wait_frames(47)
	check(hero.climbing and hero.position.y>1. and hero.model_animation.assigned_animation=="Climb","Climb the lookout")
	var vault := false
	for i in 250:
		await physics_frame
		vault = vault or hero.vault_time>0.
		if vault and hero.is_on_floor(): break
	Input.action_release("jump")
	Input.action_release("move_forward")
	check(vault and hero.position.y>8. and hero.is_on_floor(),"Pull up onto the summit")
	await wait_frames(17)
	hero.camera_pivot.rotation.y=PI
	Input.action_press("move_forward")
	Input.action_press("jump")
	await wait_frames(19)
	Input.action_release("jump")
	await wait_frames(8)
	Input.action_press("jump")
	await wait_frames(6)
	Input.action_release("jump")
	await wait_frames(30)
	check(hero.gliding and hero.wing.visible and hero.model_animation.current_animation=="Glide" and absf(hero.velocity.y+1.72)<.02,"Deploy and hold the wing")
	Input.action_press("jump")
	await wait_frames(4)
	Input.action_release("jump")
	check(not hero.gliding and not hero.wing.visible,"Fold wing")
	Input.action_release("move_forward")
	await wait_frames(68)
	check(hero.is_on_floor(),"Touch down on the lane")
	for hall in scene.get_node("TownExpansion").halls:
		hero.global_position = hall.global_position + Vector3.UP*11
		hero.velocity = Vector3.ZERO
		await wait_frames(82)
		check(hero.position.y>4.8 and hall.roof.visible, "Landing should stay above "+hall.name)
	if not failed: print("Traversal tests passed.")
	scene.queue_free()
	quit(int(failed))
