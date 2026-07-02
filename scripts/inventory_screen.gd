# inventory_screen.gd - Interactive equipment & inventory management
extends CanvasLayer

var player_ref: Player
var mode: String = "inventory"  # "inventory" or "equipment"
var action_bar: Node = null  # So we can update the count

# Card tracking for click detection
var clickable_areas: Array = []  # [{rect: Rect2, type: "equip"|"unequip", item: GearItem, slot: String}]

func _ready():
	_draw_screen()
	set_process_input(true)

func _draw_screen():
	# Remove old display if refreshing
	for child in get_children():
		child.queue_free()
	await get_tree().process_frame
	clickable_areas.clear()

	# Dark overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.anchors_preset = Control.PRESET_FULL_RECT
	add_child(overlay)

	if mode == "inventory":
		_draw_inventory_mode()
	else:
		_draw_equipment_mode()

	# Close hint
	var hint = Label.new()
	hint.text = "Click an item to equip/unequip  |  Click outside to close"
	hint.anchor_left = 0.5
	hint.anchor_bottom = 1.0
	hint.offset_left = -200.0
	hint.offset_top = -60.0
	hint.offset_right = 200.0
	hint.offset_bottom = -40.0
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	hint.add_theme_font_size_override("font_size", 11)
	add_child(hint)


func _draw_inventory_mode():
	if not is_instance_valid(player_ref):
		return

	# Title
	var title = Label.new()
	title.text = "INVENTORY (%d items)" % player_ref.inventory.size()
	title.anchor_left = 0.5
	title.anchor_top = 0.0
	title.offset_left = -200.0
	title.offset_top = 20.0
	title.offset_right = 200.0
	title.offset_bottom = 50.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
	title.add_theme_font_size_override("font_size", 20)
	add_child(title)

	if player_ref.inventory.size() == 0:
		var empty = Label.new()
		empty.text = "No items in backpack. Clear a floor to get gear!"
		empty.anchor_left = 0.5
		empty.anchor_top = 0.5
		empty.offset_left = -200.0
		empty.offset_top = -15.0
		empty.offset_right = 200.0
		empty.offset_bottom = 15.0
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		empty.add_theme_font_size_override("font_size", 16)
		add_child(empty)
		return

	# List backpack items with "Equip" buttons
	var start_y = 70
	var x = get_viewport().get_visible_rect().size.x / 2 - 300
	var item_h = 50
	var i = 0

	for item in player_ref.inventory:
		var y = start_y + (i * (item_h + 8))
		var card = ColorRect.new()
		card.color = Color(0.15, 0.15, 0.2)
		card.position = Vector2(x, y)
		card.size = Vector2(600, item_h)
		add_child(card)

		# Rarity bar
		var bar = ColorRect.new()
		bar.color = item.color
		bar.position = Vector2(x, y)
		bar.size = Vector2(4, item_h)
		add_child(bar)

		# Name
		var name_lbl = Label.new()
		name_lbl.text = item.item_name
		name_lbl.position = Vector2(x + 12, y + 4)
		name_lbl.size = Vector2(200, 22)
		name_lbl.add_theme_color_override("font_color", item.color)
		name_lbl.add_theme_font_size_override("font_size", 14)
		add_child(name_lbl)

		# Slot tag
		var slot_tag = Label.new()
		slot_tag.text = "[" + player_ref.get_slot_label(item.slot) + "]"
		slot_tag.position = Vector2(x + 12, y + 26)
		slot_tag.size = Vector2(100, 18)
		slot_tag.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
		slot_tag.add_theme_font_size_override("font_size", 11)
		add_child(slot_tag)

		# Bonus text
		var bonus_lbl = Label.new()
		bonus_lbl.text = item.get_bonus_description().replace("\n", " | ")
		bonus_lbl.position = Vector2(x + 120, y + 6)
		bonus_lbl.size = Vector2(300, 20)
		bonus_lbl.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
		bonus_lbl.add_theme_font_size_override("font_size", 12)
		add_child(bonus_lbl)

		# Equip button
		var btn = ColorRect.new()
		var btn_x = x + 520
		btn.color = Color(0.2, 0.4, 0.2)
		btn.position = Vector2(btn_x, y + 8)
		btn.size = Vector2(70, 34)
		add_child(btn)

		var btn_lbl = Label.new()
		btn_lbl.text = "Equip"
		btn_lbl.position = Vector2(btn_x, y + 8)
		btn_lbl.size = Vector2(70, 34)
		btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		btn_lbl.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
		btn_lbl.add_theme_font_size_override("font_size", 13)
		add_child(btn_lbl)

		clickable_areas.append({
			rect = Rect2(btn_x, y + 8, 70, 34),
			type = "equip",
			item = item,
			slot = item.slot
		})

		i += 1


func _draw_equipment_mode():
	if not is_instance_valid(player_ref):
		return

	var title = Label.new()
	title.text = "EQUIPMENT"
	title.anchor_left = 0.5
	title.anchor_top = 0.0
	title.offset_left = -200.0
	title.offset_top = 20.0
	title.offset_right = 200.0
	title.offset_bottom = 50.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
	title.add_theme_font_size_override("font_size", 20)
	add_child(title)

	var slot_order = ["head", "chest", "weapon", "accessory", "feet"]
	var slot_positions = {
		"head": Vector2(120, 80),
		"chest": Vector2(320, 80),
		"weapon": Vector2(520, 80),
		"accessory": Vector2(220, 210),
		"feet": Vector2(420, 210),
	}
	var vp = get_viewport().get_visible_rect().size
	var offset_x = (vp.x - 640) / 2

	for slot in slot_order:
		var item = player_ref.equipped_slots.get(slot, null)
		var pos = slot_positions[slot] + Vector2(offset_x, 0)
		_draw_slot_card(slot, item, pos)


func _draw_slot_card(slot: String, item: GearItem, pos: Vector2):
	var card_w = 180
	var card_h = 100
	var slot_label = player_ref.get_slot_label(slot)

	var bg = ColorRect.new()
	bg.color = Color(0.15, 0.15, 0.2)
	bg.position = pos
	bg.size = Vector2(card_w, card_h)
	add_child(bg)

	var sl = Label.new()
	sl.text = slot_label
	sl.position = Vector2(pos.x + 5, pos.y + 5)
	sl.size = Vector2(card_w - 10, 20)
	sl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	sl.add_theme_font_size_override("font_size", 11)
	add_child(sl)

	if item == null:
		var empty = Label.new()
		empty.text = "[ empty ]"
		empty.position = Vector2(pos.x + 5, pos.y + 45)
		empty.size = Vector2(card_w - 10, 30)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
		empty.add_theme_font_size_override("font_size", 14)
		add_child(empty)
		return

	var bar = ColorRect.new()
	bar.color = item.color
	bar.position = Vector2(pos.x, pos.y)
	bar.size = Vector2(card_w, 4)
	add_child(bar)

	var name_lbl = Label.new()
	name_lbl.text = item.item_name
	name_lbl.position = Vector2(pos.x + 5, pos.y + 28)
	name_lbl.size = Vector2(card_w - 10, 22)
	name_lbl.add_theme_color_override("font_color", item.color)
	name_lbl.add_theme_font_size_override("font_size", 13)
	add_child(name_lbl)

	var bonus_lbl = Label.new()
	bonus_lbl.text = item.get_bonus_description()
	bonus_lbl.position = Vector2(pos.x + 5, pos.y + 52)
	bonus_lbl.size = Vector2(card_w - 10, 25)
	bonus_lbl.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	bonus_lbl.add_theme_font_size_override("font_size", 11)
	add_child(bonus_lbl)

	# Unequip button
	var btn = ColorRect.new()
	btn.color = Color(0.4, 0.2, 0.2)
	btn.position = Vector2(pos.x + 50, pos.y + 78)
	btn.size = Vector2(80, 20)
	add_child(btn)

	var btn_lbl = Label.new()
	btn_lbl.text = "Unequip"
	btn_lbl.position = Vector2(pos.x + 50, pos.y + 78)
	btn_lbl.size = Vector2(80, 20)
	btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_lbl.add_theme_color_override("font_color", Color(1.0, 0.6, 0.6))
	btn_lbl.add_theme_font_size_override("font_size", 12)
	add_child(btn_lbl)

	clickable_areas.append({
		rect = Rect2(pos.x + 50, pos.y + 78, 80, 20),
		type = "unequip",
		item = item,
		slot = slot
	})


func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position

		for area in clickable_areas:
			if area.rect.has_point(pos):
				_handle_click(area)
				return

		# Clicked outside any button — close
		queue_free()
		if action_bar:
			if mode == "inventory":
				action_bar.inv_screen_open = false
			else:
				action_bar.eq_screen_open = false

	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			queue_free()
			if action_bar:
				if mode == "inventory":
					action_bar.inv_screen_open = false
				else:
					action_bar.eq_screen_open = false


func _handle_click(area: Dictionary):
	if not is_instance_valid(player_ref):
		return

	if area.type == "equip":
		player_ref.equip_item(area.item)
	elif area.type == "unequip":
		player_ref.unequip_slot(area.slot)

	# Refresh display
	_draw_screen()

	# Update action bar inventory count
	if action_bar:
		action_bar._update_inv_count()
