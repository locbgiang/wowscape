extends Node

var player: CharacterBody3D
var panel: PanelContainer
var hp: ProgressBar
var activity: ProgressBar
var title: Label
var last_message := ""
var message_age := 0.0
const SkillTile = preload("res://scripts/ui/skill_tile.gd")
var tiles := {}
var total := Label.new()
var experience_total := Label.new()
var details := Label.new()
var selected := "Attack"


func style(color: String, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.set_corner_radius_all(radius)
	return box


func meter(parent: Control, height: int, tint: String) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_stylebox_override("background", style("071720", 3))
	bar.add_theme_stylebox_override("fill", style(tint, 3))
	bar.custom_minimum_size.y = height
	parent.add_child(bar)
	return bar


func setup(hero: CharacterBody3D) -> void:
	player = hero
	_icon_tabs(hero.interface_tabs, ["bronze_sword","skills","journal","bag","armor","magic"])
	_icon_tabs(hero.interface_tabs.get_node("Spells/VBox/Schools"), ["ember","ward","frost","mend","home"])
	_build_windows()
	_build_equipment()
	panel = hero.get_node("../HUD/Panel")
	var box := panel.get_node("Margin/VBox")
	title = box.get_node("Title")
	title.add_theme_font_size_override("font_size", 14)
	hp = meter(box, 6, "ff7567")
	box.move_child(hp, 1)
	activity = meter(box, 4, "ffc865")
	activity.hide()
	box.get_node("Controls").hide()
	box.get_node("Health").hide()
	panel.offset_right = 280
	panel.custom_minimum_size.x = 254
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := style("0b202dda", 7)
	bg.border_color = Color("efbf66")
	bg.border_width_left = 3
	panel.add_theme_stylebox_override("panel", bg)
	player.message_label.add_theme_font_size_override("font_size", 13)
	player.message_label.custom_minimum_size.x = 0
	var skills: VBoxContainer = hero.interface_tabs.get_node("Skills/VBox")
	var grid := GridContainer.new()
	grid.name = "Grid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation",1)
	grid.add_theme_constant_override("v_separation",1)
	skills.add_child(grid)
	for skill in SkillTile.ART:
		var tile := SkillTile.new(skill)
		grid.add_child(tile)
		tiles[skill] = tile
		tile.mouse_entered.connect(inspect_skill.bind(skill))
		tile.pressed.connect(inspect_skill.bind(skill))
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	total.add_theme_color_override("font_color",Color("ffeb55"))
	total.add_theme_font_size_override("font_size",16)
	total.add_theme_stylebox_override("normal",style("443827",1))
	grid.add_child(total)
	experience_total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	experience_total.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	experience_total.add_theme_color_override("font_color",Color("f1cc85"))
	experience_total.add_theme_stylebox_override("normal",style("443827",1))
	grid.add_child(experience_total)
	details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_theme_color_override("font_color",Color("ffe6af"))
	skills.add_child(details)


func inspect_skill(skill: String) -> void:
	selected = skill
	details.text = tiles[skill].tooltip_text


func refresh() -> void:
	_refresh_bank()
	_refresh_equipment()
	var xp := {"Attack":player.attack_xp, "Hitpoints":player.hitpoints_xp, "Defence":player.defence_xp,
		"Woodcutting":player.woodcutting_xp, "Firemaking":player.firemaking_xp, "Fishing":player.fishing_xp,
		"Cooking":player.cooking_xp, "Magic":player.demo.magic_xp, "Mining":player.demo.mining_xp,
		"Smithing":player.demo.smithing_xp}
	var ranks := 0
	var experience := 0
	for skill in tiles:
		var rank: Vector2i = player._xp_progress(xp[skill])
		ranks += rank.x
		experience += xp[skill]
		tiles[skill].update_values(rank.x,player.health if skill == "Hitpoints" else rank.x,xp[skill],rank.y)
	total.text = "Total level\n%d" % ranks
	experience_total.text = "Total XP\n%s" % player.InventorySlot.format_amount(experience)
	inspect_skill(selected)


func _process(delta: float) -> void:
	var note: Label = player.message_label
	if last_message != note.text:
		message_age = 0
		last_message = note.text
	message_age += delta
	note.visible = message_age < 6
	player.save_label.visible = player.saving_blocked or player.save_label.text.begins_with("Save failed")
	hp.max_value = player._max_health()
	hp.value = player.health
	var state := "SWIMMING" if player.swimming else "WAYFARER"
	if player.demo.ward_time > 0:
		state = "WARD  %ds" % ceili(player.demo.ward_time)
	activity.visible = true
	if player.fishing:
		state = str(player.active_fishing_spot.get_meta("species")).to_upper() + "  ·  FISHING"
		activity.value = 100*(1-player.fish_time/player._fishing_interval())
	elif player.chopping_tree:
		state = player.chopping_tree.species.to_upper() + "  ·  CHOPPING"
		activity.value = 100*(1-player.chop_time/player.CHOP_INTERVAL)
	elif is_instance_valid(player.demo.mining):
		state = "MINING"
		activity.value = 100*(1-player.demo.mine_time/player.demo.mining_interval())
	else:
		activity.hide()
	title.text = "%s      %d / %d" % [state, player.health, hp.max_value]
	player.status.visible = false
	panel.reset_size()


const Icons := preload("res://scripts/ui/harbor_icons.gd")
const Items := preload("res://scripts/gameplay/items.gd")
var bank_slots := {}
var stock := {}
var categories := HBoxContainer.new()
var gear_buttons := {}
var gear_hint: Label
var portrait: SubViewportContainer

var previous_tab := 3
var was_collapsed := false


func _icon_tabs(tabs: TabContainer, ids: Array) -> void:
	var bar := tabs.get_tab_bar()
	for i in ids.size():
		bar.set_tab_tooltip(i, tabs.get_tab_control(i).name)
		tabs.set_tab_title(i, "")
		tabs.set_tab_icon(i, player.demo.spell_icon(ids[i]))
		bar.set_tab_icon_max_width(i, 24)
	for state in ["tab_selected","tab_unselected","tab_hovered"]:
		var skin := tabs.get_theme_stylebox(state).duplicate() as StyleBox
		skin.content_margin_left = 11
		skin.content_margin_right = 11
		skin.content_margin_top = 4
		skin.content_margin_bottom = 4
		tabs.add_theme_stylebox_override(state, skin)


func _build_windows() -> void:
	for window in [player.bank_panel, player.shop_panel]:
		var frame := style("12242efc", 9)
		frame.border_color = Color("c29a57")
		frame.set_border_width_all(2)
		frame.shadow_size = 15
		frame.shadow_color = Color("030c17a0")
		window.add_theme_stylebox_override("panel",frame)
		var column: VBoxContainer = window.get_node("Margin/VBox")
		column.add_theme_constant_override("separation", 10)
		var header := HBoxContainer.new()
		column.add_child(header)
		column.move_child(header,0)
		var caption := column.get_node("Title") as Label
		caption.reparent(header)
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		caption.add_theme_color_override("font_color",Color("ffdc8e"))
		var close := column.get_node("Close") as Button
		close.reparent(header)
		close.text = "×"
		close.tooltip_text = "Close  [Esc]"
		close.custom_minimum_size = Vector2(34,32)
		close.add_theme_font_size_override("font_size",20)
		var line := ColorRect.new()
		line.custom_minimum_size.y = 1
		line.color = Color("8d754c")
		column.add_child(line)
		column.move_child(line,1)
		var grid := GridContainer.new()
		grid.name = "Stock"
		grid.columns = 4 if window == player.bank_panel else 3
		grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation",6)
		grid.add_theme_constant_override("v_separation",6)
		column.add_child(grid)
		if window == player.bank_panel:
			var scroll := ScrollContainer.new()
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			column.add_child(scroll)
			grid.reparent(scroll)
			grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var buttons := [player.withdraw_coins_button,player.withdraw_button,player.withdraw_raw_button,
				player.withdraw_cooked_button,player.withdraw_sword_button,player.withdraw_net_button]
			var items := ["coins","log","raw_fish","cooked_fish","bronze_sword","fishing_net"]
			for i in items.size():
				_stock_slot(grid,buttons[i],items[i])
				bank_slots[items[i]] = buttons[i]
			for item in player.demo.EXTRA_ITEMS:
				var button := Button.new()
				button.pressed.connect(player.demo._withdraw_extra.bind(item))
				_stock_slot(grid,button,item)
				bank_slots[item] = button
			column.move_child(player.deposit_button,-1)
			player.deposit_button.text = "Deposit inventory"
			player.deposit_button.custom_minimum_size.y = 36
		else:
			grid.custom_minimum_size.y = 237
			column.add_child(categories)
			column.move_child(categories,grid.get_index())
			var group := ButtonGroup.new()
			for page in ["Supplies","Bronze","Iron","Steel"]:
				var tab := Button.new()
				tab.text = page
				tab.toggle_mode = true
				tab.button_group = group
				tab.focus_mode = Control.FOCUS_NONE
				tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tab.pressed.connect(show_stock.bind(page))
				categories.add_child(tab)
			for item in Items.TOOLS:
				_offer(grid,item,player.buy_net_button if item=="fishing_net" else Button.new())
			for tier in Items.TIERS:
				for part in Items.PARTS:
					var item: String = tier+"_"+part
					_offer(grid,item,player.buy_sword_button if item=="bronze_sword" else Button.new())
			_stock_slot(grid,player.demo.rune_pack,"mind_rune")
			player.demo.rune_pack.text = "Rune pack\n5 coins"
			player.demo.rune_pack.tooltip_text = "10 air, 10 mind and 10 fire runes"
			show_stock("Supplies")


func _offer(grid: GridContainer, item: String, button: Button) -> void:
	var price := Items.price(item)
	button.pressed.connect(player._buy_item.bind(item,price))
	_stock_slot(grid,button,item)
	button.text = Items.label(item)+"\n"+("Free" if not price else "%d coin%s" % [price,"" if price == 1 else "s"])
	button.tooltip_text = Items.USE.get(item,"Click to buy. Equip from your bag.")
	stock[item] = button


func show_stock(page: String) -> void:
	categories.visible = page != "Magic"
	for tab in categories.get_children():
		tab.button_pressed = tab.text == page
	for id in stock:
		stock[id].visible = (page == "Supplies" and id in Items.TOOLS) or id.begins_with(page.to_lower()+"_")
	player.demo.rune_pack.visible = page in ["Supplies","Magic"]


func _build_equipment() -> void:
	var box := player.weapon_button.get_parent() as VBoxContainer
	portrait = box.get_node("Portrait")
	portrait.ready.connect(_refresh_equipment)
	gear_hint = box.get_node("Hint")
	gear_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear_hint.add_theme_font_size_override("font_size",13)
	box.add_theme_constant_override("separation",5)
	var row := HBoxContainer.new()
	box.add_child(row)
	for part in Items.PARTS:
		var button := Button.new() if part != "sword" else player.weapon_button as Button
		if part == "sword":
			button.reparent(row)
		else:
			row.add_child(button)
			button.pressed.connect(player._unequip_weapon.bind(part))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_font_size_override("font_size",12)
		button.add_theme_constant_override("h_separation",0)
		gear_buttons[part] = button


func _refresh_equipment() -> void:
	if gear_buttons.is_empty():
		return
	gear_hint.text = "Hit %d  ·  Def +%d  ·  Drag to rotate" % [player.melee_damage(),player.protection()]
	for part in gear_buttons:
		var button: Button = gear_buttons[part]
		var item: String = player.worn(part)
		button.disabled = item == "" or player.bank_panel.visible or player.shop_panel.visible
		button.text = item.get_slice("_",0).capitalize() if item else {"helmet":"Head","chestplate":"Body","platelegs":"Legs","shield":"Shield","sword":"Sword"}[part]
		button.icon = Icons.get_icon(item if item else "iron_"+part)
		button.tooltip_text = Items.label(item)+"  ·  Click to unequip" if item else "Empty "+part+" slot"
		player.model.get_node("Character").dress(part,item)
		if portrait.figure:
			portrait.figure.dress(part,item)


func _stock_slot(grid: GridContainer, button: Button, item: String) -> void:
	if button.get_parent():
		button.reparent(grid)
	else:
		grid.add_child(button)
	button.icon = Icons.get_icon(item)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",13)
	button.focus_mode = Control.FOCUS_NONE


func _refresh_bank() -> void:
	if not player.bank_panel.visible:
		return
	var amounts := {"coins":player.bank_coins,"log":player.bank_logs,"raw_fish":player.bank_raw_fish,
		"cooked_fish":player.bank_cooked_fish,"bronze_sword":player.bank_swords,"fishing_net":player.bank_nets}
	amounts.merge(player.demo.bank_items)
	for id in bank_slots:
		var button: Button = bank_slots[id]
		button.visible = amounts[id] > 0 or id in ["coins","log","raw_fish","cooked_fish","bronze_sword","fishing_net"] or id in player.demo.RUNES or id in player.demo.MATERIALS
		var label := Items.label(id)
		button.add_theme_font_size_override("font_size",12 if label.length() > 15 else 13)
		button.text = "%s\n%s" % [label, player.InventorySlot.format_amount(amounts[id])]
		button.tooltip_text = "Withdraw %d %s" % [amounts[id], label]
		if id in player.demo.EXTRA_ITEMS:
			button.disabled = amounts[id] == 0 or (player._free_slots() == 0 and not (id in player.demo.RUNES and player.demo.runes[id] > 0))


func open_window(window: PanelContainer) -> void:
	if not player.shop_panel.visible and not player.bank_panel.visible:
		previous_tab = player.interface_tabs.current_tab
		was_collapsed = player.sidebar_closed
	var center := 0.5 if was_collapsed else 0.35
	window.set_anchor(SIDE_LEFT,center,true)
	window.set_anchor(SIDE_RIGHT,center,true)
	player.interface_tabs.current_tab = 3
	window.show()
	window.move_to_front()


func close_window(window: PanelContainer) -> void:
	if not window.visible:
		return
	window.hide()
	player.interface_tabs.current_tab = previous_tab
	player.set_sidebar(was_collapsed)
