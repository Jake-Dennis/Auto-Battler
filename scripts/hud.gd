# hud.gd - Heads-up display drawn with ColorRects and Labels
extends CanvasLayer

var player_ref: Player

var hp_bar_bg: ColorRect
var hp_bar_fill: ColorRect
var hp_label: Label
var wave_label: Label
var level_label: Label
var xp_label: Label
var enemies_label: Label

func _ready():
	# HUD fills entire screen
	# HP Bar (top-left)
	hp_bar_bg = ColorRect.new()
	hp_bar_bg.color = Color(0.3, 0.1, 0.1)
	hp_bar_bg.anchor_left = 0.0
	hp_bar_bg.anchor_top = 0.0
	hp_bar_bg.offset_left = 15.0
	hp_bar_bg.offset_top = 15.0
	hp_bar_bg.offset_right = 315.0
	hp_bar_bg.offset_bottom = 35.0
	add_child(hp_bar_bg)

	hp_bar_fill = ColorRect.new()
	hp_bar_fill.color = Color(0.1, 0.9, 0.1)
	hp_bar_fill.anchor_left = 0.0
	hp_bar_fill.anchor_top = 0.0
	hp_bar_fill.offset_left = 15.0
	hp_bar_fill.offset_top = 15.0
	hp_bar_fill.offset_right = 315.0
	hp_bar_fill.offset_bottom = 35.0
	add_child(hp_bar_fill)

	hp_label = Label.new()
	hp_label.anchor_left = 0.0
	hp_label.anchor_top = 0.0
	hp_label.offset_left = 15.0
	hp_label.offset_top = 15.0
	hp_label.offset_right = 315.0
	hp_label.offset_bottom = 35.0
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.add_theme_color_override("font_color", Color.WHITE)
	hp_label.add_theme_font_size_override("font_size", 14)
	add_child(hp_label)

	# Stats label (ATK/DEF below HP bar)
	var stats_label = Label.new()
	stats_label.name = "StatsLabel"
	stats_label.anchor_left = 0.0
	stats_label.anchor_top = 0.0
	stats_label.offset_left = 15.0
	stats_label.offset_top = 38.0
	stats_label.offset_right = 315.0
	stats_label.offset_bottom = 55.0
	stats_label.add_theme_color_override("font_color", Color(0.7, 0.8, 0.9))
	stats_label.add_theme_font_size_override("font_size", 11)
	add_child(stats_label)

	# Wave (top-center)
	wave_label = Label.new()
	wave_label.anchor_left = 0.5
	wave_label.anchor_top = 0.0
	wave_label.offset_left = -100.0
	wave_label.offset_top = 15.0
	wave_label.offset_right = 100.0
	wave_label.offset_bottom = 35.0
	wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_label.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
	wave_label.add_theme_font_size_override("font_size", 16)
	add_child(wave_label)

	# Enemies left (top-center below wave)
	enemies_label = Label.new()
	enemies_label.anchor_left = 0.5
	enemies_label.anchor_top = 0.0
	enemies_label.offset_left = -100.0
	enemies_label.offset_top = 38.0
	enemies_label.offset_right = 100.0
	enemies_label.offset_bottom = 55.0
	enemies_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemies_label.add_theme_color_override("font_color", Color(0.9, 0.5, 0.5))
	enemies_label.add_theme_font_size_override("font_size", 12)
	add_child(enemies_label)

	# Level (top-right)
	level_label = Label.new()
	level_label.anchor_right = 1.0
	level_label.anchor_top = 0.0
	level_label.offset_left = -150.0
	level_label.offset_top = 15.0
	level_label.offset_right = -15.0
	level_label.offset_bottom = 35.0
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_label.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	level_label.add_theme_font_size_override("font_size", 14)
	add_child(level_label)

	# XP bar + label (top-right, below level)
	xp_label = Label.new()
	xp_label.anchor_right = 1.0
	xp_label.anchor_top = 0.0
	xp_label.offset_left = -150.0
	xp_label.offset_top = 38.0
	xp_label.offset_right = -15.0
	xp_label.offset_bottom = 55.0
	xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.9))
	xp_label.add_theme_font_size_override("font_size", 11)
	add_child(xp_label)

	# Upgrade notification (hidden by default, shown between waves)
	# Will add later

func _process(_delta):
	if not is_instance_valid(player_ref):
		return

	# Update HP bar
	var ratio = float(player_ref.current_hp) / float(player_ref.max_hp) if player_ref.max_hp > 0 else 0.0
	hp_bar_fill.offset_right = 15.0 + (300.0 * ratio)
	hp_bar_fill.color = Color(1.0 - ratio, ratio, 0.0)
	hp_label.text = "HP: %d/%d" % [player_ref.current_hp, player_ref.max_hp]

	# Update stats
	level_label.text = "Lv.%d" % player_ref.level
	var needed = 10 + (player_ref.level * 5)
	xp_label.text = "XP: %d/%d" % [player_ref.xp, needed]
	# ATK / DEF display
	var sl = get_node_or_null("StatsLabel")
	if sl:
		sl.text = "⚔ ATK: %d  🛡 DEF: %d" % [player_ref.attack_damage, player_ref.defense]

func set_wave(wave: int, enemies: int):
	wave_label.text = "Wave %d" % wave
	enemies_label.text = "Enemies: %d" % enemies

func update_enemy_count(count: int):
	enemies_label.text = "Enemies: %d" % count
