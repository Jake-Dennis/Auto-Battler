# floor_select_screen.gd - Pick a floor to start from
extends CanvasLayer

var unlocked_floors: int = 1
var selected_floor: int = 1
var on_floor_selected: Callable

func _ready():
	layer = 10
	_draw()

func _draw():
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame

	var vp = get_viewport().get_visible_rect().size
	var cx = vp.x / 2.0
	var cy = vp.y / 2.0

	var ov = ColorRect.new()
	ov.color = Color(0.04, 0.035, 0.05, 0.95)
	ov.anchors_preset = Control.PRESET_FULL_RECT
	add_child(ov)

	# Title
	var pw = 420
	var ph = 360
	var px = cx - pw / 2
	var py = cy - ph / 2 - 30
	var panel = ColorRect.new()
	panel.color = Color(0.08, 0.06, 0.04)
	panel.position = Vector2(px, py)
	panel.size = Vector2(pw, ph)
	add_child(panel)

	var gb = ColorRect.new()
	gb.color = Color(0.55, 0.38, 0.12)
	gb.position = Vector2(px, py)
	gb.size = Vector2(pw, 2)
	add_child(gb)

	var title = Label.new()
	title.text = "◆  S E L E C T   F L O O R  ◆"
	title.position = Vector2(px, py + 14)
	title.size = Vector2(pw, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.55, 0.38, 0.12))
	title.add_theme_font_size_override("font_size", 16)
	add_child(title)

	# Info
	var info = Label.new()
	info.text = "Unlocked: Floor 1-%d" % unlocked_floors
	info.position = Vector2(px, py + 50)
	info.size = Vector2(pw, 20)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.add_theme_color_override("font_color", Color(0.6, 0.55, 0.4))
	info.add_theme_font_size_override("font_size", 12)
	add_child(info)

	# Floor grid
	var cols = 5
	var rows = 3
	var bw = 60
	var bh = 50
	var gap = 8
	var grid_w = cols * (bw + gap) - gap
	var start_x = cx - grid_w / 2
	var start_y = py + 80
	floor_rects.clear()

	for floor in range(1, 16):
		var col = (floor - 1) % cols
		var row = (floor - 1) / cols
		var x = start_x + col * (bw + gap)
		var y = start_y + row * (bh + gap)

		var unlocked = floor <= unlocked_floors
		var selected = floor == selected_floor

		var bg = ColorRect.new()
		if selected:
			bg.color = Color(0.55, 0.38, 0.12, 0.4)
		elif unlocked:
			bg.color = Color(0.12, 0.1, 0.08)
		else:
			bg.color = Color(0.06, 0.05, 0.05)
		bg.position = Vector2(x, y)
		bg.size = Vector2(bw, bh)
		add_child(bg)

		if selected:
			var sb = ColorRect.new()
			sb.color = Color(0.55, 0.38, 0.12)
			sb.position = Vector2(x, y)
			sb.size = Vector2(bw, 2)
			add_child(sb)

		var lbl = Label.new()
		lbl.text = str(floor)
		lbl.position = Vector2(x, y + 6)
		lbl.size = Vector2(bw, 22)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if unlocked:
			lbl.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75))
		else:
			lbl.add_theme_color_override("font_color", Color(0.25, 0.2, 0.2))
		lbl.add_theme_font_size_override("font_size", 16)
		add_child(lbl)

		var status = Label.new()
		if unlocked and floor < unlocked_floors:
			status.text = "✓"
			status.add_theme_color_override("font_color", Color(0.3, 0.7, 0.3))
		elif unlocked and floor == unlocked_floors and floor > 1:
			status.text = "★"
			status.add_theme_color_override("font_color", Color(0.9, 0.7, 0.15))
		elif unlocked:
			status.text = ""
		else:
			status.text = "🔒"
			status.add_theme_color_override("font_color", Color(0.2, 0.15, 0.15))
		status.position = Vector2(x + bw - 20, y + bh - 18)
		status.size = Vector2(18, 16)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_font_size_override("font_size", 10)
		add_child(status)

		floor_rects.append({rect=Rect2(x, y, bw, bh), floor=floor, unlocked=unlocked})

	# Start button
	var btn_x = cx - 80
	var btn_y = start_y + rows * (bh + gap) + 20
	var btn_bg = ColorRect.new()
	btn_bg.name = "StartBtn"
	btn_bg.color = Color(0.15, 0.1, 0.05)
	btn_bg.position = Vector2(btn_x, btn_y)
	btn_bg.size = Vector2(160, 36)
	add_child(btn_bg)

	var btn_gb = ColorRect.new()
	btn_gb.color = Color(0.55, 0.38, 0.12)
	btn_gb.position = Vector2(btn_x, btn_y)
	btn_gb.size = Vector2(160, 2)
	add_child(btn_gb)

	var btn_lbl = Label.new()
	btn_lbl.text = "▶  START FLOOR %d" % selected_floor
	btn_lbl.position = Vector2(btn_x, btn_y)
	btn_lbl.size = Vector2(160, 36)
	btn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	btn_lbl.add_theme_color_override("font_color", Color(0.8, 0.65, 0.2))
	btn_lbl.add_theme_font_size_override("font_size", 12)
	add_child(btn_lbl)
	start_rect = Rect2(btn_x, btn_y, 160, 36)

var floor_rects: Array = []
var start_rect: Rect2

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos = event.position
		for entry in floor_rects:
			if entry.rect.has_point(pos) and entry.unlocked:
				selected_floor = entry.floor
				_draw()
				return
		if start_rect.has_point(pos):
			if on_floor_selected.is_valid():
				on_floor_selected.call(selected_floor)
			queue_free()

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER and start_rect.size.x > 0:
			if on_floor_selected.is_valid():
				on_floor_selected.call(selected_floor)
			queue_free()
