extends Button

const COIN_ICON := preload("res://coin.svg")

var inventory: Node
var slot_index: int
var coin_count: Label


func _init() -> void:
	icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_count = Label.new()
	coin_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_count.add_theme_font_size_override("font_size", 11)
	coin_count.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	coin_count.add_theme_color_override("font_outline_color", Color.BLACK)
	coin_count.add_theme_constant_override("outline_size", 3)
	add_child(coin_count)
	coin_count.hide()


func set_coin_amount(amount: int) -> void:
	icon = COIN_ICON if amount > 0 else null
	coin_count.visible = amount > 0
	if amount > 0:
		coin_count.text = format_amount(amount)


static func format_amount(amount: int) -> String:
	var display_amount := float(amount)
	var suffixes := ["", "K", "M", "B", "T", "Qa", "Qi"]
	var suffix := 0
	while display_amount >= 10000.0 and suffix < suffixes.size() - 1:
		display_amount /= 1000.0
		suffix += 1
	return "%d%s" % [floori(display_amount), suffixes[suffix]]


func _get_drag_data(_position: Vector2) -> Variant:
	if disabled or inventory.inventory_slots[slot_index] == "":
		return null
	var preview := Label.new()
	preview.text = tooltip_text if inventory.inventory_slots[slot_index] == "coins" else text.replace("*", "")
	set_drag_preview(preview)
	return {"inventory": inventory, "slot": slot_index}


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	if disabled or not data is Dictionary:
		return false
	if data.get("inventory") != inventory or typeof(data.get("slot")) != TYPE_INT:
		return false
	var source: int = data.slot
	return source >= 0 and source < inventory.inventory_slots.size() \
		and source != slot_index and inventory.inventory_slots[source] != ""


func _drop_data(_position: Vector2, data: Variant) -> void:
	inventory.move_inventory_item(data.slot, slot_index)
