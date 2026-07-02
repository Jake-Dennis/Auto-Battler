# action_bar.gd - Persistent bottom bar with Inventory & Equipment buttons
extends CanvasLayer

var player_ref: Player
var inv_screen_open: bool = false
var eq_screen_open: bool = false

@onready var viewport_size = get_viewport().get_visible_rect().size

func _ready():
	var bar_y = viewport_size.y - 50.0

	# Bar background
	var bar_bg = ColorRect.new()
	bar_bg.color = Color(0.1, 0.1, 0.15, 0.8)
	bar_bg.position = Vector2(0, bar_y)
	bar_bg.size = Vector2(viewport_size.x, 50)
	add_child(bar_bg)

	# "I" Inventory button
	var inv_btn = ColorRect.new()
	inv_btn.name = "InvButton"
	inv_btn.color = Color(0.2, 0.25, 0.35)
	inv_btn.position = Vector2(viewport_size.x / 2 - 120, bar_y + 8)
	inv_btn.size = Vector2(110, 34)
	add_child(inv_btn)

	var inv_lbl = Label.new()
	inv_lbl.text = "[I] Inventory (%d)" % player_ref.inventory.size()
	inv_lbl.position = Vector2(viewport_size.x / 2 - 120, bar_y + 8)
	inv_lbl.size = Vector2(110, 34)
	inv_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inv_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inv_lbl.add_theme_color_override("font_color", Color.WHITE)
	inv_lbl.add_theme_font_size_override("font_size", 13)
	add_child(inv_lbl)

	# "E" Equipment button
	var eq_btn = ColorRect.new()
	eq_btn.name = "EqButton"
	eq_btn.color = Color(0.2, 0.25, 0.35)
	eq_btn.position = Vector2(viewport_size.x / 2 + 10, bar_y + 8)
	eq_btn.size = Vector2(110, 34)
	add_child(eq_btn)

	var eq_lbl = Label.new()
	eq_lbl.text = "[E] Equipment"
	eq_lbl.position = Vector2(viewport_size.x / 2 + 10, bar_y + 8)
	eq_lbl.size = Vector2(110, 34)
	eq_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eq_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	eq_lbl.add_theme_color_override("font_color", Color.WHITE)
	eq_lbl.add_theme_font_size_override("font_size", 13)
	add_child(eq_lbl)

	# Hint text
	var hint = Label.new()
	hint.text = "Click buttons or press I / E"
	hint.anchor_left = 0.5
	hint.anchor_top = 0.0
	hint.offset_left = -120.0
	hint.offset_top = bar_y - 22.0
	hint.offset_right = 120.0
	hint.offset_bottom = bar_y - 4.0
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.6))
	hint.add_theme_font_size_override("font_size", 11)
	add_child(hint)


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I:
			_toggle_inventory()
		elif event.keycode == KEY_E:
			_toggle_equipment()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position
		var bar_y = viewport_size.y - 50.0

		# Check Inventory button click
		var inv_rect = Rect2(viewport_size.x / 2 - 120, bar_y + 8, 110, 34)
		if inv_rect.has_point(pos):
			_toggle_inventory()

		# Check Equipment button click
		var eq_rect = Rect2(viewport_size.x / 2 + 10, bar_y + 8, 110, 34)
		if eq_rect.has_point(pos):
			_toggle_equipment()


func _toggle_inventory():
	if inv_screen_open:
		_close_screen("InventoryScreen")
		return

	_close_screen("EquipmentScreen")
	eq_screen_open = false

	var screen = load("res://scripts/inventory_screen.gd").new()
	screen.name = "InventoryScreen"
	screen.player_ref = player_ref
	screen.mode = "inventory"
	screen.action_bar = self
	add_child(screen)
	inv_screen_open = true

	# Update the inventory button count
	_update_inv_count()


func _toggle_equipment():
	if eq_screen_open:
		_close_screen("EquipmentScreen")
		return

	_close_screen("InventoryScreen")
	inv_screen_open = false

	var screen = load("res://scripts/inventory_screen.gd").new()
	screen.name = "EquipmentScreen"
	screen.player_ref = player_ref
	screen.mode = "equipment"
	screen.action_bar = self
	add_child(screen)
	eq_screen_open = true


func _close_screen(name: String):
	for child in get_children():
		if child is CanvasLayer and child.name == name:
			child.queue_free()
			return


func _update_inv_count():
	for child in get_children():
		if child is Label and child.text.begins_with("[I]"):
			child.text = "[I] Inventory (%d)" % player_ref.inventory.size()
			break
