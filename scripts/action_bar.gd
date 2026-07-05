# action_bar.gd - Dark fantasy bottom bar
extends CanvasLayer

var player_ref: Player
var inv_screen_open: bool = false
var eq_screen_open: bool = false
var craft_screen_open: bool = false
var floor_btn_rect: Rect2
var floor_picker_open: bool = false

@onready var viewport_size = get_viewport().get_visible_rect().size

func _ready():
	var bar_y = viewport_size.y - 50.0
	var DARK = Color(0.06, 0.05, 0.07, 0.92)
	var GOLD = Color(0.55, 0.38, 0.12)

	# Bar background
	var bar_bg = ColorRect.new()
	bar_bg.color = DARK
	bar_bg.position = Vector2(0, bar_y)
	bar_bg.size = Vector2(viewport_size.x, 50)
	add_child(bar_bg)

	# Gold top border line
	var top_line = ColorRect.new()
	top_line.color = GOLD
	top_line.position = Vector2(0, bar_y)
	top_line.size = Vector2(viewport_size.x, 2)
	add_child(top_line)

	# Floor selector button (bottom-left)
	var floor_btn = ColorRect.new()
	floor_btn.name = "FloorBtn"
	floor_btn.color = Color(0.12, 0.1, 0.08)
	floor_btn.position = Vector2(8, bar_y + 8)
	floor_btn.size = Vector2(80, 34)
	add_child(floor_btn)

	var floor_border = ColorRect.new()
	floor_border.color = GOLD
	floor_border.position = Vector2(8, bar_y + 8)
	floor_border.size = Vector2(80, 2)
	add_child(floor_border)

	var floor_lbl = Label.new()
	floor_lbl.name = "FloorLabel"
	floor_lbl.text = "Floor 1"
	floor_lbl.position = Vector2(8, bar_y + 8)
	floor_lbl.size = Vector2(80, 34)
	floor_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	floor_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	floor_lbl.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	floor_lbl.add_theme_font_size_override("font_size", 11)
	add_child(floor_lbl)

	floor_btn_rect = Rect2(8, bar_y + 8, 80, 34)

	# Decorative separator
	var sep = Label.new()
	sep.text = " ──── ⚔ ──── "
	sep.position = Vector2(viewport_size.x / 2 - 70, bar_y - 16)
	sep.size = Vector2(140, 16)
	sep.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sep.add_theme_color_override("font_color", GOLD)
	sep.add_theme_font_size_override("font_size", 10)
	add_child(sep)

	# Inventory button
	var inv_btn = ColorRect.new()
	inv_btn.name = "InvButton"
	inv_btn.color = Color(0.12, 0.1, 0.08)
	inv_btn.position = Vector2(viewport_size.x / 2 - 130, bar_y + 8)
	inv_btn.size = Vector2(120, 34)
	add_child(inv_btn)

	# Gold border on button
	var inv_border = ColorRect.new()
	inv_border.color = GOLD
	inv_border.position = Vector2(viewport_size.x / 2 - 130, bar_y + 8)
	inv_border.size = Vector2(120, 2)
	add_child(inv_border)

	var inv_lbl = Label.new()
	inv_lbl.text = "[ I ] INVENTORY"
	inv_lbl.position = Vector2(viewport_size.x / 2 - 130, bar_y + 8)
	inv_lbl.size = Vector2(120, 34)
	inv_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inv_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inv_lbl.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	inv_lbl.add_theme_font_size_override("font_size", 12)
	add_child(inv_lbl)

	# Equipment button
	var eq_btn = ColorRect.new()
	eq_btn.name = "EqButton"
	eq_btn.color = Color(0.12, 0.1, 0.08)
	eq_btn.position = Vector2(viewport_size.x / 2 + 10, bar_y + 8)
	eq_btn.size = Vector2(120, 34)
	add_child(eq_btn)

	var eq_border = ColorRect.new()
	eq_border.color = GOLD
	eq_border.position = Vector2(viewport_size.x / 2 + 10, bar_y + 8)
	eq_border.size = Vector2(120, 2)
	add_child(eq_border)

	var eq_lbl = Label.new()
	eq_lbl.text = "[ E ] EQUIPMENT"
	eq_lbl.position = Vector2(viewport_size.x / 2 + 10, bar_y + 8)
	eq_lbl.size = Vector2(120, 34)
	eq_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eq_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	eq_lbl.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	eq_lbl.add_theme_font_size_override("font_size", 12)
	add_child(eq_lbl)

	# Crafting button
	var craft_btn = ColorRect.new()
	craft_btn.name = "CraftButton"
	craft_btn.color = Color(0.12, 0.1, 0.08)
	craft_btn.position = Vector2(viewport_size.x / 2 + 150, bar_y + 8)
	craft_btn.size = Vector2(100, 34)
	add_child(craft_btn)

	var craft_border = ColorRect.new()
	craft_border.color = GOLD
	craft_border.position = Vector2(viewport_size.x / 2 + 150, bar_y + 8)
	craft_border.size = Vector2(100, 2)
	add_child(craft_border)

	var craft_lbl = Label.new()
	craft_lbl.text = "[ C ] CRAFT"
	craft_lbl.position = Vector2(viewport_size.x / 2 + 150, bar_y + 8)
	craft_lbl.size = Vector2(100, 34)
	craft_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	craft_lbl.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	craft_lbl.add_theme_font_size_override("font_size", 11)
	add_child(craft_lbl)


func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I:
			_toggle_inventory()
		elif event.keycode == KEY_E:
			_toggle_equipment()
		elif event.keycode == KEY_C:
			_toggle_crafting()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position
		var bar_y = viewport_size.y - 50.0
		var inv_rect = Rect2(viewport_size.x / 2 - 130, bar_y + 8, 120, 34)
		if inv_rect.has_point(pos):
			_toggle_inventory()
		var eq_rect = Rect2(viewport_size.x / 2 + 10, bar_y + 8, 120, 34)
		if eq_rect.has_point(pos):
			_toggle_equipment()
		var craft_rect = Rect2(viewport_size.x / 2 + 150, bar_y + 8, 100, 34)
		if craft_rect.has_point(pos):
			_toggle_crafting()
		if floor_btn_rect.has_point(pos):
			_toggle_floor_picker()


func _toggle_floor_picker():
	if floor_picker_open:
		_close_screen("FloorPicker")
		floor_picker_open = false
		return
	_close_all_screens()
	var picker = load("res://scripts/floor_select_screen.gd").new()
	picker.name = "FloorPicker"
	picker.on_floor_selected = _on_floor_picked
	# Show floors 1-15 based on player progress
	var max_wave = 1
	if player_ref and player_ref.has_method("get_level"):
		# Use game's save data if available
		pass
	picker.unlocked_floors = 15
	add_child(picker)
	floor_picker_open = true

func _on_floor_picked(floor: int):
	floor_picker_open = false
	# Update floor label
	var fl = get_node_or_null("FloorLabel")
	if fl:
		fl.text = "Floor %d" % floor
	# Get the Game node to restart from this floor
	var game = get_parent()
	if game and game.has_method("restart_from_floor"):
		game.restart_from_floor(floor)

func _close_all_screens():
	inv_screen_open = false
	eq_screen_open = false
	craft_screen_open = false
	floor_picker_open = false
	for child in get_children():
		if child is CanvasLayer and child.name in ["InventoryScreen", "EquipmentScreen", "CraftScreen", "FloorPicker"]:
			child.queue_free()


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

func _toggle_crafting():
	if craft_screen_open:
		_close_screen("CraftScreen")
		return
	_close_all_screens()
	var screen = load("res://scripts/crafting_screen.gd").new()
	screen.name = "CraftScreen"
	screen.player_ref = player_ref
	screen.action_bar = self
	add_child(screen)
	craft_screen_open = true

func _close_screen(name: String):
	for child in get_children():
		if child is CanvasLayer and child.name == name:
			child.queue_free()
			return

func _update_inv_count():
	for child in get_children():
		if child is Label and child.text.begins_with("[ I ]"):
			child.text = "[ I ] INVENTORY (%d)" % player_ref.inventory.size()
			break
