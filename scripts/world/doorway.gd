extends Node3D

# Manual double doors. Leaf centers travel on arcs around their outer jambs.
var leaves: Array[AnimatableBody3D]
var width: float
var opening := 0.0
var opened := false
var swing := 1.0
var player: CharacterBody3D


func install(parent: Node3D, panels: Array[AnimatableBody3D], span: float) -> void:
	name = "Doorway"
	leaves = panels
	width = span
	position = (panels[0].position+panels[1].position)*0.5
	parent.add_child(self)
	add_to_group("doorways")
	for leaf in panels:
		leaf.set_meta("doorway",self)
	player = get_tree().root.find_child("Player",true,false)
	set_physics_process(false)


func in_reach() -> bool:
	var p := to_local(player.global_position)
	return absf(p.y) < 1.65 and absf(p.x) < width+.64 and absf(p.z) < 1.85


func toggle() -> void:
	if not in_reach():
		player.message_label.text = "Move closer to the door."
		return
	var p := to_local(player.global_position)
	if opened and _obstructed(p):
		player.message_label.text = "Step clear of the doorway."
		return
	if opening == 0:
		swing = 1.0 if p.z >= 0 else -1.0
	opened = not opened
	set_physics_process(true)


func _obstructed(p: Vector3) -> bool:
	# The leaves only sweep one side. Allow closing from the opposite step.
	var clearance := .48 # Player capsule radius plus panel thickness
	var depth := p.z*swing
	return absf(p.x) < width+clearance and depth > -width-clearance and depth < clearance and absf(p.y) < 1.75


func _physics_process(delta: float) -> void:
	if not opened and _obstructed(to_local(player.global_position)):
		# Pause a requested close if the player steps into the swing.
		return
	opening = move_toward(opening,float(opened),delta*3.25)
	var angle := smoothstep(0,1,opening)*PI*.5*swing
	for i in 2:
		var side := 2*i-1
		var leaf := leaves[i]
		leaf.rotation.y = -side*angle
		leaf.position = position + Vector3(side*width*(1.-.5*cos(angle)),0,-.5*width*sin(angle))
	if opening == float(opened):
		set_physics_process(false)
