extends Button

var demo: Node
var spell_id := ""
var hotbar_index := -1


func _get_drag_data(_position: Vector2) -> Variant:
	if hotbar_index >= 0:
		spell_id = demo.hotbar[hotbar_index]
	if spell_id == "":
		return null
	var preview := TextureRect.new()
	preview.texture = icon
	preview.custom_minimum_size = Vector2(32, 32)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	set_drag_preview(preview)
	return {"spellbook": demo, "spell_id": spell_id, "source": hotbar_index}


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return hotbar_index >= 0 and data is Dictionary \
		and data.get("spellbook") == demo and data.get("spell_id") in demo.SPELLS


func _drop_data(_position: Vector2, data: Variant) -> void:
	var source = data.get("source", -1)
	if typeof(source) == TYPE_INT and source >= 0 and source < demo.hotbar.size() and demo.hotbar[source] == data.spell_id:
		demo.hotbar[source] = demo.hotbar[hotbar_index]
	demo._assign_spell(data.spell_id, hotbar_index)


func _gui_input(event: InputEvent) -> void:
	if hotbar_index >= 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		demo._assign_spell("", hotbar_index)
		accept_event()


func _process(_delta: float) -> void:
	if hotbar_index >= 0 and demo.spell_cooldown > 0:
		queue_redraw()


func _draw() -> void:
	if hotbar_index < 0 or demo.hotbar[hotbar_index] == "":
		return
	var fraction: float = demo.spell_cooldown / 2.0
	draw_rect(Rect2(4, size.y - 4, (size.x - 8) * (1.0 - fraction), 2), Color("69d9c6"))
	if fraction > 0:
		draw_rect(Rect2(0, 0, size.x * fraction, size.y), Color(0.04,0.1,0.18,0.55))
