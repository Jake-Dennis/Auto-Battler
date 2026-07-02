# gear_selection.gd - Shows 3 gear items to choose from, auto-picks after 2s
extends CanvasLayer

var cards: Array = []   # {item, bg, name_lbl, bonus_lbl, rarity_lbl}
var timer_label: Label
var countdown: float = 2.0
var selected: bool = false
var on_selected: Callable  # Called with the chosen GearItem
var player_ref: Player  # Set by Game.gd

func _ready():
	# Semi-transparent overlay
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.anchors_preset = Control.PRESET_FULL_RECT
	add_child(overlay)

	# Title
	var title = Label.new()
	title.text = "CHOOSE YOUR REWARD"
	title.anchor_left = 0.5
	title.anchor_top = 0.0
	title.offset_left = -200.0
	title.offset_top = 30.0
	title.offset_right = 200.0
	title.offset_bottom = 60.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
	title.add_theme_font_size_override("font_size", 24)
	add_child(title)

	# Timer label
	timer_label = Label.new()
	timer_label.anchor_left = 0.5
	timer_label.anchor_top = 0.0
	timer_label.offset_left = -100.0
	timer_label.offset_top = 65.0
	timer_label.offset_right = 100.0
	timer_label.offset_bottom = 85.0
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	add_child(timer_label)

	# Generate 3 items and create their cards
	var items = [
		GearItem.generate_random(),
		GearItem.generate_random(),
		GearItem.generate_random(),
	]

	var card_width = 180
	var spacing = 30
	var total_width = 3 * card_width + 2 * spacing
	var start_x = (get_viewport().size.x - total_width) / 2.0

	for i in range(3):
		var item = items[i]
		var x = start_x + i * (card_width + spacing)
		var card = _create_card(item, x)
		cards.append(card)


func _process(delta):
	if selected:
		return
	countdown -= delta
	var secs = ceil(countdown)
	timer_label.text = "Auto-selecting in %d..." % secs
	if countdown <= 0:
		_auto_select()


func _create_card(item: GearItem, x: float) -> Dictionary:
	var card_y = 130.0
	var card_w = 180.0
	var card_h = 220.0

	# Card background
	var bg = ColorRect.new()
	bg.color = Color(0.15, 0.15, 0.2)
	bg.position = Vector2(x, card_y)
	bg.size = Vector2(card_w, card_h)
	add_child(bg)

	# Rarity bar (top strip)
	var rarity_bar = ColorRect.new()
	rarity_bar.color = item.color
	rarity_bar.position = Vector2(x, card_y)
	rarity_bar.size = Vector2(card_w, 6)
	add_child(rarity_bar)

	# Rarity label
	var rarity_lbl = Label.new()
	rarity_lbl.text = item.rarity.to_upper()
	rarity_lbl.position = Vector2(x + 10, card_y + 15)
	rarity_lbl.size = Vector2(card_w - 20, 20)
	rarity_lbl.add_theme_color_override("font_color", item.color)
	rarity_lbl.add_theme_font_size_override("font_size", 11)
	add_child(rarity_lbl)

	# Item name
	var name_lbl = Label.new()
	name_lbl.text = item.item_name
	name_lbl.position = Vector2(x + 10, card_y + 35)
	name_lbl.size = Vector2(card_w - 20, 25)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	name_lbl.add_theme_font_size_override("font_size", 15)
	add_child(name_lbl)

	# Bonus lines
	var bonus_lbl = Label.new()
	bonus_lbl.text = item.get_bonus_description()
	bonus_lbl.position = Vector2(x + 10, card_y + 70)
	bonus_lbl.size = Vector2(card_w - 20, 130)
	bonus_lbl.add_theme_color_override("font_color", Color(0.7, 1.0, 0.7))
	bonus_lbl.add_theme_font_size_override("font_size", 13)
	add_child(bonus_lbl)

	return {item=item, bg=bg, name_lbl=name_lbl, bonus_lbl=bonus_lbl, rarity_lbl=rarity_lbl}


func _auto_select():
	selected = true
	var chosen = cards[randi() % cards.size()]
	var item = chosen.item

	# Add to player's backpack (don't auto-equip)
	if is_instance_valid(player_ref):
		player_ref.inventory.append(item)

	chosen.bg.color = Color(0.2, 0.3, 0.2)
	timer_label.text = "Added to backpack: %s" % item.item_name
	timer_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))

	for card in cards:
		if card != chosen:
			card.bg.color = Color(0.08, 0.08, 0.1)
			if is_instance_valid(card.name_lbl):
				card.name_lbl.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))
			if is_instance_valid(card.bonus_lbl):
				card.bonus_lbl.add_theme_color_override("font_color", Color(0.3, 0.3, 0.3))

	await get_tree().create_timer(0.5).timeout
	if on_selected:
		on_selected.call(item)
	queue_free()
