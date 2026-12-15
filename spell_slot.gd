extends Button

var demo: Node
var spell_id := ""
var hotbar_index := -1


func _get_drag_data(_position: Vector2) -> Variant:
	if hotbar_index >= 0 or spell_id == "":
		return null
	var preview := TextureRect.new()
	preview.texture = icon
	preview.custom_minimum_size = Vector2(32, 32)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)
	return {"spellbook": demo, "spell_id": spell_id}


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return hotbar_index >= 0 and data is Dictionary \
		and data.get("spellbook") == demo and data.get("spell_id") in demo.SPELLS


func _drop_data(_position: Vector2, data: Variant) -> void:
	demo._assign_spell(data.spell_id, hotbar_index)


func _gui_input(event: InputEvent) -> void:
	if hotbar_index >= 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		demo._assign_spell("", hotbar_index)
		accept_event()
