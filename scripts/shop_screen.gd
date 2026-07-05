# shop_screen.gd - Buy gear with shards or gold
extends CanvasLayer

var player_ref: Player
var floor: int = 1
var countdown: float = 3.0
var purchased: bool = false
var on_closed: Callable

var items_for_sale: Array = []  # [{item, shard_cost, gold_cost}]
var card_areas: Array = []  # For click detection
var reroll_btn_rect: Rect2

func _ready():
	if not is_instance_valid(player_ref):
		queue_free()
		return

	var DARK = Color(0.04, 0.035, 0.05)
	var GOLD = Color(0.55, 0.38, 0.12)
	var BLOOD = Color(0.25, 0.04, 0.03)

	# Full dark overlay
	var overlay = ColorRect.new()
	overlay.color = Color(DARK.r, DARK.g, DARK.b, 0.92)
	overlay.anchors_preset = Control.PRESET_FULL_RECT
	add_child(overlay)

	# Title with gothic flair
	var title_bg = ColorRect.new()
	title_bg.color = Color(0.08, 0.06, 0.04)
	title_bg.anchor_left = 0.5
	title_bg.anchor_top = 0.0
	title_bg.offset_left = -260.0
	title_bg.offset_top = 12.0
	title_bg.offset_right = 260.0
	title_bg.offset_bottom = 48.0
	add_child(title_bg)

	var title_gold = ColorRect.new()
	title_gold.color = GOLD
	title_gold.anchor_left = 0.5
	title_gold.anchor_top = 0.0
	title_gold.offset_left = -260.0
	title_gold.offset_top = 12.0
	title_gold.offset_right = 260.0
	title_gold.offset_bottom = 14.0
	add_child(title_gold)

	var title = Label.new()
	title.text = "◆  S H O P  ◆"
	title.anchor_left = 0.5
	title.anchor_top = 0.0
	title.offset_left = -250.0
	title.offset_top = 16.0
	title.offset_right = 250.0
	title.offset_bottom = 46.0
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_font_size_override("font_size", 22)
	add_child(title)

	# Currencies display
	var currency_bg = ColorRect.new()
	currency_bg.color = Color(0.08, 0.06, 0.04)
	currency_bg.anchor_left = 0.5
	currency_bg.anchor_top = 0.0
	currency_bg.offset_left = -260.0
	currency_bg.offset_top = 50.0
	currency_bg.offset_right = 260.0
	currency_bg.offset_bottom = 72.0
	add_child(currency_bg)

	var currency_text = "✦ Gold: %d  ◆  C:%d  U:%d  R:%d  E:%d  L:%d" % [
		player_ref.gold,
		player_ref.shards.get("Common", 0),
		player_ref.shards.get("Uncommon", 0),
		player_ref.shards.get("Rare", 0),
		player_ref.shards.get("Epic", 0),
		player_ref.shards.get("Legendary", 0)
	]
	var currency_lbl = Label.new()
	currency_lbl.text = currency_text
	currency_lbl.anchor_left = 0.5
	currency_lbl.anchor_top = 0.0
	currency_lbl.offset_left = -250.0
	currency_lbl.offset_top = 52.0
	currency_lbl.offset_right = 250.0
	currency_lbl.offset_bottom = 70.0
	currency_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	currency_lbl.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	currency_lbl.add_theme_font_size_override("font_size", 12)
	add_child(currency_lbl)

	# Timer label
	var tl = Label.new()
	tl.name = "TimerLabel"
	tl.anchor_left = 0.5
	tl.anchor_top = 0.0
	tl.offset_left = -150.0
	tl.offset_top = 78.0
	tl.offset_right = 150.0
	tl.offset_bottom = 98.0
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_color_override("font_color", Color(0.5, 0.4, 0.25))
	tl.add_theme_font_size_override("font_size", 12)
	add_child(tl)

	# Determine available rarities based on floor
	var all_rarities = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
	var min_idx = 0
	if floor >= 15: min_idx = 3  # Epic+
	elif floor >= 10: min_idx = 2  # Rare+
	elif floor >= 5: min_idx = 1  # Uncommon+
	var rarities = all_rarities.slice(min_idx)

	var vp = get_viewport().get_visible_rect().size
	var count = rarities.size()
	var card_w = 155
	var gap = 12
	var total_w = count * card_w + (count - 1) * gap
	var start_x = (vp.x - total_w) / 2.0

	var shard_costs = [2, 3, 4, 5, 7]

	for i in range(count):
		var rarity = rarities[i]
		var item = GearItem.generate_random()
		while item.rarity != rarity:
			item = GearItem.generate_random()

		var shard_cost = shard_costs[min_idx + i]
		var gold_cost = shard_cost * 15

		items_for_sale.append({item=item, shard_cost=shard_cost, gold_cost=gold_cost})

		var x = start_x + i * (card_w + gap)
		var card_rect = _draw_item_card(item, shard_cost, gold_cost, x)
		card_areas.append(card_rect)

	# Reroll button
	var rr_x = vp.x / 2 - 60
	var rr_y = 300.0
	reroll_btn_rect = Rect2(rr_x, rr_y, 120, 34)

	var rr_bg = ColorRect.new()
	rr_bg.color = Color(0.1, 0.07, 0.04)
	rr_bg.position = Vector2(rr_x, rr_y)
	rr_bg.size = Vector2(120, 34)
	add_child(rr_bg)

	var rr_gold = ColorRect.new()
	rr_gold.color = Color(0.55, 0.38, 0.12)
	rr_gold.position = Vector2(rr_x, rr_y)
	rr_gold.size = Vector2(120, 2)
	add_child(rr_gold)

	var rr_lbl = Label.new()
	rr_lbl.text = "⟳ REROLL (20✦)"
	rr_lbl.position = Vector2(rr_x, rr_y)
	rr_lbl.size = Vector2(120, 34)
	rr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rr_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rr_lbl.add_theme_color_override("font_color", Color(0.8, 0.65, 0.2))
	rr_lbl.add_theme_font_size_override("font_size", 12)
	add_child(rr_lbl)


func _draw_item_card(item: GearItem, shard_cost: int, gold_cost: int, x: float) -> Rect2:
	var y = 85.0
	var w = 155
	var h = 205
	var GOLD = Color(0.55, 0.38, 0.12)

	# Card background
	var bg = ColorRect.new()
	bg.color = Color(0.07, 0.055, 0.05)
	bg.position = Vector2(x, y)
	bg.size = Vector2(w, h)
	add_child(bg)

	# Gold border
	var gold_top = ColorRect.new()
	gold_top.color = GOLD
	gold_top.position = Vector2(x, y)
	gold_top.size = Vector2(w, 2)
	add_child(gold_top)

	var gold_bot = ColorRect.new()
	gold_bot.color = GOLD
	gold_bot.position = Vector2(x, y + h - 2)
	gold_bot.size = Vector2(w, 2)
	add_child(gold_bot)

	var gold_l = ColorRect.new()
	gold_l.color = GOLD
	gold_l.position = Vector2(x, y)
	gold_l.size = Vector2(2, h)
	add_child(gold_l)

	var gold_r = ColorRect.new()
	gold_r.color = GOLD
	gold_r.position = Vector2(x + w - 2, y)
	gold_r.size = Vector2(2, h)
	add_child(gold_r)

	# Rarity bar (top)
	var bar = ColorRect.new()
	bar.color = item.color
	bar.position = Vector2(x + 2, y + 2)
	bar.size = Vector2(w - 4, 4)
	add_child(bar)

	# Rarity label
	var rl = Label.new()
	rl.text = item.rarity.to_upper()
	rl.position = Vector2(x + 6, y + 10)
	rl.size = Vector2(w - 12, 16)
	rl.add_theme_color_override("font_color", item.color * 0.85)
	rl.add_theme_font_size_override("font_size", 9)
	add_child(rl)

	# Separator
	var sep = Label.new()
	sep.text = " ─── "
	sep.position = Vector2(x + 6, y + 22)
	sep.size = Vector2(w - 12, 12)
	sep.add_theme_color_override("font_color", GOLD * 0.6)
	sep.add_theme_font_size_override("font_size", 8)
	add_child(sep)

	# Item name
	var nl = Label.new()
	nl.text = item.item_name
	nl.position = Vector2(x + 6, y + 32)
	nl.size = Vector2(w - 12, 22)
	nl.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75))
	nl.add_theme_font_size_override("font_size", 13)
	add_child(nl)

	# Stats
	var bl = Label.new()
	bl.text = item.get_bonus_description()
	bl.position = Vector2(x + 6, y + 55)
	bl.size = Vector2(w - 12, 45)
	bl.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	bl.add_theme_font_size_override("font_size", 12)
	add_child(bl)

	# Slot tag
	var sl = Label.new()
	sl.text = "[" + item.slot.capitalize() + "]"
	sl.position = Vector2(x + 6, y + 100)
	sl.size = Vector2(w - 12, 14)
	sl.add_theme_color_override("font_color", Color(0.45, 0.4, 0.35))
	sl.add_theme_font_size_override("font_size", 9)
	add_child(sl)

	# Separator
	var sep2 = Label.new()
	sep2.text = " ─── "
	sep2.position = Vector2(x + 6, y + 112)
	sep2.size = Vector2(w - 12, 12)
	sep2.add_theme_color_override("font_color", GOLD * 0.6)
	sep2.add_theme_font_size_override("font_size", 8)
	add_child(sep2)

	# Price: shards
	var price_y = y + 125
	var can_afford_shard = player_ref.shards.get(item.rarity, 0) >= shard_cost
	var shard_color = Color(0.7, 0.9, 0.3) if can_afford_shard else Color(0.35, 0.2, 0.15)
	var price_lbl = Label.new()
	price_lbl.text = "◆  %d %s shards" % [shard_cost, item.rarity]
	price_lbl.position = Vector2(x + 6, price_y)
	price_lbl.size = Vector2(w - 12, 18)
	price_lbl.add_theme_color_override("font_color", shard_color)
	price_lbl.add_theme_font_size_override("font_size", 11)
	add_child(price_lbl)

	# Price: gold
	var can_afford_gold = player_ref.gold >= gold_cost
	var gold_color = Color(0.9, 0.7, 0.15) if can_afford_gold else Color(0.35, 0.2, 0.15)
	var gold_lbl = Label.new()
	gold_lbl.text = "✦  %d gold" % gold_cost
	gold_lbl.position = Vector2(x + 6, price_y + 18)
	gold_lbl.size = Vector2(w - 12, 18)
	gold_lbl.add_theme_color_override("font_color", gold_color)
	gold_lbl.add_theme_font_size_override("font_size", 11)
	add_child(gold_lbl)

	return Rect2(x, y, w, h)


func _process(delta):
	if purchased:
		return
	countdown -= delta
	var tl = get_node_or_null("TimerLabel")
	if tl:
		tl.text = "Auto-buying in %d..." % ceil(countdown)
	if countdown <= 0:
		_auto_buy()


func _auto_buy():
	purchased = true
	# Try to buy the best item we can afford (highest rarity first)
	for i in range(items_for_sale.size() - 1, -1, -1):
		var entry = items_for_sale[i]
		var item = entry.item
		var shard_cost = entry.shard_cost
		var gold_cost = entry.gold_cost

		if player_ref.shards.get(item.rarity, 0) >= shard_cost:
			_buy_item(i, "shards")
			return
		elif player_ref.gold >= gold_cost:
			_buy_item(i, "gold")
			return

	# Can't afford anything
	var tl = get_node_or_null("TimerLabel")
	if tl:
		tl.text = "Can't afford anything! Moving on..."
	await get_tree().create_timer(0.8).timeout
	_close_shop()


func _buy_item(index: int, currency: String):
	var entry = items_for_sale[index]
	var item = entry.item

	if currency == "shards":
		player_ref.shards[item.rarity] -= entry.shard_cost
	else:
		player_ref.gold -= entry.gold_cost

	player_ref.inventory.append(item)

	var tl = get_node_or_null("TimerLabel")
	if tl:
		tl.text = "Bought %s for %s!" % [item.item_name, currency]
		tl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))

	# Highlight the bought card
	# (skip visual highlight for simplicity)

	await get_tree().create_timer(1.0).timeout
	_close_shop()


func _close_shop():
	if on_closed:
		on_closed.call()
	queue_free()


func _input(event):
	if purchased:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position
		# Check reroll button
		if reroll_btn_rect.has_point(pos):
			if player_ref.gold >= 20:
				player_ref.gold -= 20
				_reroll()
			return
		# Check item cards
		for i in range(card_areas.size()):
			if card_areas[i].has_point(pos):
				_try_buy_click(i)
				return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_close_shop()


func _try_buy_click(index: int):
	if index >= items_for_sale.size():
		return
	var entry = items_for_sale[index]
	var item = entry.item
	# Try shards first, then gold
	if player_ref.shards.get(item.rarity, 0) >= entry.shard_cost:
		_buy_item(index, "shards")
	elif player_ref.gold >= entry.gold_cost:
		_buy_item(index, "gold")


func _reroll():
	# Recreate the shop with new items
	for child in get_children():
		child.queue_free()
	items_for_sale.clear()
	card_areas.clear()
	countdown = 3.0
	purchased = false
	_ready()
