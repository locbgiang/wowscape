extends Area3D

var coins := 5
var item := "raw_fish"

@onready var label: Label3D = $Label


func _ready() -> void:
	update_label()


func update_label() -> void:
	var contents := []
	if coins > 0:
		contents.append("%d coins" % coins)
	if item == "raw_fish":
		contents.append("raw shrimp")
	label.text = "LOOT: " + " + ".join(contents)
