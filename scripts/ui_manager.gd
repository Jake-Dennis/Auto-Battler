# ui_manager.gd - Clean full-screen combat display using anchors
extends Control

# Top section
var top_panel: Control
var player_icon: ColorRect
var player_name: Label
var player_hp_bar: ColorRect
var player_hp_bg: ColorRect
var player_hp_text: Label
var player_stats: Label
var wave_label: Label
var round_label: Label
var enemy_container: Control

# Bottom section
var log_bg: ColorRect
var combat_log: RichTextLabel

var enemy_entries: Array = []

func _ready():
	# Root fills entire viewport
	anchors_preset = Control.PRESET_FULL_RECT

	# Dark background for entire screen
	var bg = ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12)
	bg.anchors_preset = Control.PRESET_FULL_RECT
	add_child(bg)

	# === TOP SECTION: Player info + Enemies ===
	top_panel = Control.new()
	top_panel.anchor_left = 0.0
	top_panel.anchor_top = 0.0
	top_panel.anchor_right = 1.0
	top_panel.anchor_bottom = 0.0
	top_panel.offset_right = 0.0
	top_panel.offset_bottom = 130.0  # 130px tall top bar
	add_child(top_panel)

	_build_player_card()
	_build_header_info()
	_build_enemy_area()

	# === BOTTOM SECTION: Combat log ===
	log_bg = ColorRect.new()
	log_bg.color = Color(0.1, 0.1, 0.14)
	log_bg.anchor_left = 0.0
	log_bg.anchor_top = 0.0
	log_bg.anchor_right = 1.0
	log_bg.anchor_bottom = 1.0
	log_bg.offset_top = 135.0
	log_bg.offset_bottom = 0.0
	add_child(log_bg)

	combat_log = RichTextLabel.new()
	combat_log.bbcode_enabled = true
	combat_log.scroll_active = true
	combat_log.anchor_left = 0.0
	combat_log.anchor_top = 0.0
	combat_log.anchor_right = 1.0
	combat_log.anchor_bottom = 1.0
	combat_log.offset_left = 8.0
	combat_log.offset_top = 140.0
	combat_log.offset_right = -8.0
	combat_log.offset_bottom = -8.0
	combat_log.add_theme_color_override("default_color", Color(0.7, 0.8, 0.9))
	add_child(combat_log)


func _build_player_card():
	# Green player icon
	player_icon = ColorRect.new()
	player_icon.color = Color(0.2, 0.7, 0.2)
	player_icon.anchor_left = 0.0
	player_icon.anchor_top = 0.0
	player_icon.offset_left = 15.0
	player_icon.offset_top = 12.0
	player_icon.offset_right = 65.0
	player_icon.offset_bottom = 62.0
	top_panel.add_child(player_icon)

	player_name = Label.new()
	player_name.anchor_left = 0.0
	player_name.anchor_top = 0.0
	player_name.offset_left = 75.0
	player_name.offset_top = 12.0
	player_name.offset_right = 350.0
	player_name.offset_bottom = 35.0
	player_name.add_theme_color_override("font_color", Color(0.3, 0.9, 0.3))
	player_name.add_theme_font_size_override("font_size", 18)
	top_panel.add_child(player_name)

	player_stats = Label.new()
	player_stats.anchor_left = 0.0
	player_stats.offset_left = 75.0
	player_stats.offset_top = 88.0
	player_stats.offset_right = 350.0
	player_stats.offset_bottom = 110.0
	player_stats.add_theme_color_override("font_color", Color(0.6, 0.6, 0.7))
	player_stats.add_theme_font_size_override("font_size", 11)
	top_panel.add_child(player_stats)

	# HP bar background
	player_hp_bg = ColorRect.new()
	player_hp_bg.color = Color(0.3, 0.1, 0.1)
	player_hp_bg.anchor_left = 0.0
	player_hp_bg.offset_left = 75.0
	player_hp_bg.offset_top = 62.0
	player_hp_bg.offset_right = 315.0
	player_hp_bg.offset_bottom = 82.0
	top_panel.add_child(player_hp_bg)

	# HP bar fill
	player_hp_bar = ColorRect.new()
	player_hp_bar.color = Color(0.1, 0.9, 0.1)
	player_hp_bar.anchor_left = 0.0
	player_hp_bar.offset_left = 75.0
	player_hp_bar.offset_top = 62.0
	player_hp_bar.offset_right = 315.0
	player_hp_bar.offset_bottom = 82.0
	top_panel.add_child(player_hp_bar)

	player_hp_text = Label.new()
	player_hp_text.anchor_left = 0.0
	player_hp_text.offset_left = 75.0
	player_hp_text.offset_top = 62.0
	player_hp_text.offset_right = 315.0
	player_hp_text.offset_bottom = 82.0
	player_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_hp_text.add_theme_color_override("font_color", Color.WHITE)
	player_hp_text.add_theme_font_size_override("font_size", 13)
	top_panel.add_child(player_hp_text)


func _build_header_info():
	wave_label = Label.new()
	wave_label.anchor_left = 0.5
	wave_label.anchor_top = 0.0
	wave_label.offset_left = -100.0
	wave_label.offset_top = 8.0
	wave_label.offset_right = 100.0
	wave_label.offset_bottom = 30.0
	wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_label.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
	wave_label.add_theme_font_size_override("font_size", 18)
	top_panel.add_child(wave_label)

	round_label = Label.new()
	round_label.anchor_left = 0.5
	round_label.anchor_top = 0.0
	round_label.offset_left = -150.0
	round_label.offset_top = 32.0
	round_label.offset_right = 150.0
	round_label.offset_bottom = 52.0
	round_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	round_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	round_label.add_theme_font_size_override("font_size", 13)
	top_panel.add_child(round_label)


func _build_enemy_area():
	enemy_container = Control.new()
	enemy_container.anchor_left = 0.0
	enemy_container.anchor_top = 0.0
	enemy_container.anchor_right = 1.0
	enemy_container.anchor_bottom = 1.0
	enemy_container.offset_left = 350.0
	enemy_container.offset_right = -10.0
	enemy_container.offset_top = 10.0
	enemy_container.offset_bottom = -10.0
	top_panel.add_child(enemy_container)


# ========== PUBLIC API ==========

func update_player(char_name: String, hp: int, max_hp: int, atk: int, def: int):
	player_name.text = char_name
	player_hp_text.text = "HP: %d/%d" % [hp, max_hp]
	player_stats.text = "⚔ ATK: %d  🛡 DEF: %d" % [atk, def]

	var ratio = float(hp) / float(max_hp) if max_hp > 0 else 0.0
	var bar_width = 240.0 * ratio
	player_hp_bar.offset_right = 75.0 + bar_width
	player_hp_bar.color = Color(1.0 - ratio, ratio, 0.0)


func show_enemies(enemies: Array):
	# Clear old enemy UI entries
	for entry in enemy_entries:
		for n in [entry.card, entry.body, entry.name, entry.hp_bg, entry.hp_fill, entry.hp_text]:
			if is_instance_valid(n):
				n.queue_free()
	enemy_entries.clear()

	var i = 0
	for e in enemies:
		if not e.is_alive:
			i += 1
			continue

		var col = i % 5
		var row = floori(i / 5.0)
		var x = col * 90
		var y = row * 110

		var card = ColorRect.new()
		card.color = Color(0.2, 0.12, 0.12)
		card.position = Vector2(x, y)
		card.size = Vector2(80, 95)
		enemy_container.add_child(card)

		var body = ColorRect.new()
		body.color = Color(0.8, 0.2, 0.2)
		body.position = Vector2(x + 15, y + 8)
		body.size = Vector2(50, 35)
		enemy_container.add_child(body)

		var name_lbl = Label.new()
		name_lbl.text = e.name
		name_lbl.position = Vector2(x, y + 48)
		name_lbl.size = Vector2(80, 14)
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
		name_lbl.add_theme_font_size_override("font_size", 10)
		enemy_container.add_child(name_lbl)

		var hp_bg = ColorRect.new()
		hp_bg.color = Color(0.3, 0.1, 0.1)
		hp_bg.position = Vector2(x + 5, y + 65)
		hp_bg.size = Vector2(70, 10)
		enemy_container.add_child(hp_bg)

		var ratio = float(e.hp) / float(e.max_hp) if e.max_hp > 0 else 0.0
		var hp_fill = ColorRect.new()
		hp_fill.color = Color(1.0 - ratio, ratio, 0.0)
		hp_fill.position = Vector2(x + 5, y + 65)
		hp_fill.size = Vector2(70.0 * ratio, 10)
		enemy_container.add_child(hp_fill)

		var hp_txt = Label.new()
		hp_txt.text = "%d/%d" % [e.hp, e.max_hp]
		hp_txt.position = Vector2(x + 5, y + 65)
		hp_txt.size = Vector2(70, 10)
		hp_txt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hp_txt.add_theme_color_override("font_color", Color.WHITE)
		hp_txt.add_theme_font_size_override("font_size", 9)
		enemy_container.add_child(hp_txt)

		enemy_entries.append({
			card=card, body=body, name=name_lbl,
			hp_bg=hp_bg, hp_fill=hp_fill, hp_text=hp_txt
		})
		i += 1


func set_wave(text: String):
	if is_instance_valid(wave_label):
		wave_label.text = text

func set_round(text: String):
	if is_instance_valid(round_label):
		round_label.text = text

func log(message: String):
	if is_instance_valid(combat_log):
		combat_log.append_text(message + "\n")
		combat_log.scroll_to_line(combat_log.get_line_count() - 1)

func clear_log():
	if is_instance_valid(combat_log):
		combat_log.clear()
