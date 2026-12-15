extends Node3D

const SCENE := preload("res://art/sunwake_cast.glb")
const POSES := {
	"Aster": "Ledger", "Pip": "Trade", "Bram": "Forge", "Vesper": "Ritual", "Maris": "Serve",
	"Nessa":"Trade", "Alden":"Serve", "Oren":"Ledger"
}
@export var actor := "Traveler"
@onready var rig: Skeleton3D = $CharacterRig/Skeleton3D
@onready var animation: AnimationPlayer = $AnimationPlayer


static func create(identity: String) -> Node3D:
	var body := SCENE.instantiate()
	body.set_script(load("res://art/cast.gd"))
	body.actor = identity
	body.name = identity
	return body


func _ready() -> void:
	# Each instance keeps only its own skinned surface. Animation tracks target the shared bone names.
	for mesh in rig.get_children():
		if mesh.name != actor:
			mesh.free()
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://art/linen.gdshader")
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://art/ink.gdshader")
	paint.next_pass = ink
	rig.get_node(actor).material_override = paint
	var motion: String = POSES.get(actor,"Idle")
	if actor == "Traveler":
		add_child(preload("res://art/pennon.gd").new())
		animation.get_animation(motion).loop_mode = Animation.LOOP_LINEAR
		animation.play(motion)
	else:
		# Sample the authored pose once. No idle, work or combat playback on NPCs.
		animation.play(motion)
		animation.seek(animation.current_animation_length * 0.38, true)
		animation.stop(true)
		animation.active = false
	if actor == "Scout":
		scale = Vector3(0.91,0.75,0.87)
	elif actor in ["Vesper","Aster","Pip","Maris"]:
		scale = Vector3.ONE*0.96


const Equipment = preload("res://art/equipment.gd")
var gear := {}


func dress(part: String, item: String) -> void:
	var piece: MeshInstance3D = gear.get(part)
	if piece and piece.name == item:
		return
	if piece:
		piece.free()
		gear.erase(part)
	if item.is_empty():
		return
	piece = MeshInstance3D.new()
	piece.name = item
	piece.mesh = Equipment.new().build(rig,item)
	piece.material_override = rig.get_node(actor).material_override
	piece.skin = rig.create_skin_from_rest_transforms()
	piece.skeleton = NodePath("..")
	rig.add_child(piece)
	gear[part] = piece
