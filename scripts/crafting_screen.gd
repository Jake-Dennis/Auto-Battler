# crafting_screen.gd - Craft gear by spending shards + gold
extends CanvasLayer

var player_ref: Player
var action_bar: Node = null

var selected_slot: String = "head"
var selected_rarity: String = "Common"
var slot_rects: Array = []
var rarity_rects: Array = []
var craft_btn_rect: Rect2
var close_on_click: bool = false

const DARK = Color(0.04, 0.035, 0.05)
const GOLD = Color(0.55, 0.38, 0.12)
const BLOOD = Color(0.25, 0.04, 0.03)

func _ready():
	if not is_instance_valid(player_ref):
		queue_free()
		return
	layer = 20
	_draw_ui()

func _draw_ui():
	var vp = get_viewport().get_visible_rect().size
	var cx = vp.x / 2

	# Overlay
	var overlay = ColorRect.new()
	overlay.color = Color(DARK.r, DARK.g, DARK.b, 0.92)
	overlay.position = Vector2.ZERO
	overlay.size = vp
	add_child(overlay)

	# Title bar
	var title_bg = ColorRect.new()
	title_bg.color = Color(0.08, 0.06, 0.04)
	title_bg.position = Vector2(cx - 200, 20)
	title_bg.size = Vector2(400, 42)
	add_child(title_bg)

	var title_line = ColorRect.new()
	title_line.color = GOLD
	title_line.position = Vector2(cx - 200, 20)
	title_line.size = Vector2(400, 2)
	add_child(title_line)

	var title = Label.new()
	title.text = "◆ CRAFTING ◆"
	title.position = Vector2(cx - 200, 20)
	title.size = Vector2(400, 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 18)
	add_child(title)

	# Currency display
	var currency_bg = ColorRect.new()
	currency_bg.color = Color(0.08, 0.06, 0.04)
	currency_bg.position = Vector2(cx - 200, 68)
	currency_bg.size = Vector2(400, 28)
	add_child(currency_bg)

	var shard_sum = 0
	for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
		var val = player_ref.shards.get(r, 0)
		if typeof(val) == TYPE_INT:
			shard_sum += val
	var currency_text = "✦ Gold: %d  ◆  Total Shards: %d" % [player_ref.gold, shard_sum]
	var currency_lbl = Label.new()
	currency_lbl.text = currency_text
	currency_lbl.position = Vector2(cx - 190, 68)
	currency_lbl.size = Vector2(380, 28)
	currency_lbl.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	currency_lbl.add_theme_font_size_override("font_size", 14)
	add_child(currency_lbl)

	# Slot selection label
	var slot_title = Label.new()
	slot_title.text = "SELECT SLOT:"
	slot_title.position = Vector2(cx - 300, 110)
	slot_title.size = Vector2(600, 24)
	slot_title.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	slot_title.add_theme_font_size_override("font_size", 12)
	add_child(slot_title)

	# Slot grid — 2 rows of 7
	var slots = GearItem.SLOT_ORDER
	var slot_labels = GearItem.SLOT_LABELS
	var start_y = 138
	var col = 0
	var row = 0
	slot_rects.clear()
	for s in slots:
		var sx = cx - 300 + col * 86
		var sy = start_y + row * 48
		var label = slot_labels.get(s, s.capitalize())

		# Slot button bg
		var btn = ColorRect.new()
		btn.color = Color(0.12, 0.1, 0.08) if s != selected_slot else Color(0.25, 0.15, 0.05)
		btn.position = Vector2(sx, sy)
		btn.size = Vector2(80, 40)
		add_child(btn)

		# Slot border
		var bdr = ColorRect.new()
		bdr.color = GOLD if s == selected_slot else Color(0.3, 0.2, 0.1)
		bdr.position = Vector2(sx, sy)
		bdr.size = Vector2(80, 2)
		add_child(bdr)

		# Label
		var lbl = Label.new()
		lbl.text = label
		lbl.position = Vector2(sx, sy)
		lbl.size = Vector2(80, 40)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_color_override("font_color", GOLD if s == selected_slot else Color(0.7, 0.6, 0.4))
		lbl.add_theme_font_size_override("font_size", 10)
		add_child(lbl)

		slot_rects.append({rect=Rect2(sx, sy, 80, 40), slot=s})
		col += 1
		if col >= 7:
			col = 0
			row += 1

	# Rarity selection
	var rarity_y = start_y + 2 * 48 + 20
	var rarity_title = Label.new()
	rarity_title.text = "RARITY:"
	rarity_title.position = Vector2(cx - 300, rarity_y)
	rarity_title.size = Vector2(600, 24)
	rarity_title.add_theme_color_override("font_color", Color(0.8, 0.7, 0.5))
	rarity_title.add_theme_font_size_override("font_size", 12)
	add_child(rarity_title)

	var rarities = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
	var rarity_colors = GearItem.RARITY_COLORS
	var rx = cx - 240
	rarity_rects.clear()
	for i in range(rarities.size()):
		var r = rarities[i]
		var is_sel = r == selected_rarity
		var col_r = rarity_colors.get(r, Color.WHITE)

		var btn = ColorRect.new()
		btn.color = Color(col_r.r * 0.3, col_r.g * 0.3, col_r.b * 0.3, 0.8) if not is_sel else col_r
		btn.position = Vector2(rx + i * 120, rarity_y + 28)
		btn.size = Vector2(110, 36)
		add_child(btn)

		var lbl = Label.new()
		lbl.text = r
		lbl.position = Vector2(rx + i * 120, rarity_y + 28)
		lbl.size = Vector2(110, 36)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_color_override("font_color", Color.WHITE if is_sel else col_r)
		lbl.add_theme_font_size_override("font_size", 12)
		add_child(lbl)

		rarity_rects.append({rect=Rect2(rx + i * 120, rarity_y + 28, 110, 36), rarity=r})

	# Cost display
	var cost_y = rarity_y + 80
	var shard_cost = GearItem.CRAFT_COST_SHARDS.get(selected_rarity, 1)
	var gold_cost = GearItem.CRAFT_COST_GOLD.get(selected_rarity, 30)
	var has_shards = false
	for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
		var val = player_ref.shards.get(r, 0)
		if typeof(val) == TYPE_INT and val > 0:
			has_shards = true

	var cost_bg = ColorRect.new()
	cost_bg.color = Color(0.08, 0.06, 0.04)
	cost_bg.position = Vector2(cx - 200, cost_y)
	cost_bg.size = Vector2(400, 36)
	add_child(cost_bg)

	var cost_text = "Cost: ◆ %d shards  +  ✦ %d gold" % [shard_cost, gold_cost]
	var cost_lbl = Label.new()
	cost_lbl.text = cost_text
	cost_lbl.position = Vector2(cx - 190, cost_y)
	cost_lbl.size = Vector2(380, 36)
	cost_lbl.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	cost_lbl.add_theme_font_size_override("font_size", 14)
	add_child(cost_lbl)

	# Craft button
	var btn_y = cost_y + 50
	var can_afford = gold_cost <= player_ref.gold and has_shards
	var btn = ColorRect.new()
	btn.color = Color(0.2, 0.35, 0.15) if can_afford else Color(0.15, 0.1, 0.1)
	btn.position = Vector2(cx - 100, btn_y)
	btn.size = Vector2(200, 44)
	add_child(btn)

	var btn_border = ColorRect.new()
	btn_border.color = GOLD if can_afford else Color(0.3, 0.2, 0.1)
	btn_border.position = Vector2(cx - 100, btn_y)
	btn_border.size = Vector2(200, 2)
	add_child(btn_border)

	var btn_lbl = Label.new()
	btn_lbl.text = "CRAFT" if can_afford else "NOT ENOUGH SHARDS"
	btn_lbl.position = Vector2(cx - 100, btn_y)
	btn_lbl.size = Vector2(200, 44)
	btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_lbl.add_theme_color_override("font_color", GOLD if can_afford else Color(0.5, 0.4, 0.3))
	btn_lbl.add_theme_font_size_override("font_size", 14)
	add_child(btn_lbl)

	craft_btn_rect = Rect2(cx - 100, btn_y, 200, 44)


func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position

		# Slot selection
		for entry in slot_rects:
			if entry.rect.has_point(pos):
				selected_slot = entry.slot
				_rebuild()
				return

		# Rarity selection
		for entry in rarity_rects:
			if entry.rect.has_point(pos):
				selected_rarity = entry.rarity
				_rebuild()
				return

		# Craft button
		if craft_btn_rect.has_point(pos):
			_do_craft()
			return

		# Close on background click
		var vp = get_viewport().get_visible_rect().size
		if pos.y > vp.y - 60:
			close_on_click = true
			_close_self()

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C or event.keycode == KEY_ESCAPE:
			_close_self()


func _do_craft():
	if not is_instance_valid(player_ref):
		return

	var rarity = selected_rarity
	var shard_cost = GearItem.CRAFT_COST_SHARDS.get(rarity, 1)
	var gold_cost = GearItem.CRAFT_COST_GOLD.get(rarity, 30)

	# Check if we have any shards (any rarity counts as 1)
	var total_shards = 0
	var shard_rarity = "Common"
	for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
		var val = player_ref.shards.get(r, 0)
		if typeof(val) == TYPE_INT:
			total_shards += val
			if val > 0 and r == shard_rarity:
				pass  # keep tracking

	if total_shards < shard_cost or player_ref.gold < gold_cost:
		return

	# Deduct shards (take from lowest rarity first)
	var remaining = shard_cost
	for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
		if remaining <= 0:
			break
		var have = player_ref.shards.get(r, 0)
		if typeof(have) == TYPE_INT and have > 0:
			var take = mini(remaining, have)
			player_ref.shards[r] = have - take
			remaining -= take

	player_ref.gold -= gold_cost

	# Generate and give the item
	var item = GearItem.generate(selected_slot, rarity)
	player_ref.inventory.append(item)
	print("Crafted [%s] %s (%s)" % [item.slot, item.item_name, item.rarity])

	# Refresh UI
	_rebuild()


func _rebuild():
	# Clear and redraw
	for child in get_children():
		child.queue_free()
	_draw_ui()


func _close_self():
	for child in get_children():
		child.queue_free()
	queue_free()
