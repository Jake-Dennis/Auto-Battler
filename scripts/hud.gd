# hud.gd - Balanced HUD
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
	layer = 10
	var DARK = Color(0.06, 0.05, 0.07)
	var GOLD = Color(0.55, 0.38, 0.12)
	var BLOOD = Color(0.25, 0.05, 0.04)

	# Left panel (anchored top-left)
	var lbg = ColorRect.new()
	lbg.color = Color(DARK.r, DARK.g, DARK.b, 0.85)
	lbg.anchor_left = 0.0; lbg.anchor_top = 0.0
	lbg.offset_left = 8; lbg.offset_top = 8
	lbg.offset_right = 288; lbg.offset_bottom = 85
	add_child(lbg)

	var lgd = ColorRect.new()
	lgd.color = GOLD
	lgd.anchor_left = 0.0; lgd.anchor_top = 0.0
	lgd.offset_left = 8; lgd.offset_top = 8
	lgd.offset_right = 288; lgd.offset_bottom = 10
	add_child(lgd)

	# HP Bar
	hp_bar_bg = ColorRect.new()
	hp_bar_bg.color = BLOOD
	hp_bar_bg.anchor_left = 0.0; hp_bar_bg.anchor_top = 0.0
	hp_bar_bg.offset_left = 14; hp_bar_bg.offset_top = 13
	hp_bar_bg.offset_right = 282; hp_bar_bg.offset_bottom = 29
	add_child(hp_bar_bg)

	hp_bar_fill = ColorRect.new()
	hp_bar_fill.color = Color(0.35, 0.05, 0.04)
	hp_bar_fill.anchor_left = 0.0; hp_bar_fill.anchor_top = 0.0
	hp_bar_fill.offset_left = 14; hp_bar_fill.offset_top = 13
	hp_bar_fill.offset_right = 282; hp_bar_fill.offset_bottom = 29
	add_child(hp_bar_fill)

	hp_label = Label.new()
	hp_label.anchor_left = 0.0; hp_label.anchor_top = 0.0
	hp_label.offset_left = 14; hp_label.offset_top = 13
	hp_label.offset_right = 282; hp_label.offset_bottom = 29
	hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hp_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.75))
	hp_label.add_theme_font_size_override("font_size", 11)
	add_child(hp_label)

	var sl = Label.new()
	sl.name = "StatsLabel"
	sl.anchor_left = 0.0; sl.anchor_top = 0.0
	sl.offset_left = 14; sl.offset_top = 32
	sl.offset_right = 145; sl.offset_bottom = 47
	sl.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	sl.add_theme_font_size_override("font_size", 13)
	add_child(sl)

	var gl = Label.new()
	gl.name = "GoldLabel"
	gl.anchor_left = 0.0; gl.anchor_top = 0.0
	gl.offset_left = 148; gl.offset_top = 32
	gl.offset_right = 280; gl.offset_bottom = 47
	gl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	gl.add_theme_font_size_override("font_size", 13)
	add_child(gl)

	var eq = Label.new()
	eq.name = "EquipLabel"
	eq.anchor_left = 0.0; eq.anchor_top = 0.0
	eq.offset_left = 14; eq.offset_top = 50
	eq.offset_right = 280; eq.offset_bottom = 66
	eq.add_theme_color_override("font_color", Color(0.5, 0.45, 0.35))
	eq.add_theme_font_size_override("font_size", 10)
	add_child(eq)

	# Right panel (anchored top-right)
	var rbg = ColorRect.new()
	rbg.color = Color(DARK.r, DARK.g, DARK.b, 0.85)
	rbg.anchor_left = 1.0; rbg.anchor_right = 1.0; rbg.anchor_top = 0.0
	rbg.offset_left = -85; rbg.offset_top = 8
	rbg.offset_right = -8; rbg.offset_bottom = 85
	add_child(rbg)

	var rgd = ColorRect.new()
	rgd.color = GOLD
	rgd.anchor_left = 1.0; rgd.anchor_right = 1.0; rgd.anchor_top = 0.0
	rgd.offset_left = -85; rgd.offset_top = 8
	rgd.offset_right = -8; rgd.offset_bottom = 10
	add_child(rgd)

	level_label = Label.new()
	level_label.anchor_left = 1.0; level_label.anchor_right = 1.0; level_label.anchor_top = 0.0
	level_label.offset_left = -78; level_label.offset_top = 14
	level_label.offset_right = -10; level_label.offset_bottom = 36
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	level_label.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
	level_label.add_theme_font_size_override("font_size", 16)
	add_child(level_label)

	xp_label = Label.new()
	xp_label.anchor_left = 1.0; xp_label.anchor_right = 1.0; xp_label.anchor_top = 0.0
	xp_label.offset_left = -78; xp_label.offset_top = 38
	xp_label.offset_right = -10; xp_label.offset_bottom = 56
	xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_label.add_theme_color_override("font_color", Color(0.65, 0.6, 0.8))
	xp_label.add_theme_font_size_override("font_size", 12)
	add_child(xp_label)

	# Wave (center)
	wave_label = Label.new()
	wave_label.anchor_left = 0.5; wave_label.anchor_top = 0.0
	wave_label.offset_left = -80; wave_label.offset_top = 12
	wave_label.offset_right = 80; wave_label.offset_bottom = 34
	wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wave_label.add_theme_color_override("font_color", Color(0.9, 0.75, 0.15))
	wave_label.add_theme_font_size_override("font_size", 16)
	add_child(wave_label)

	enemies_label = Label.new()
	enemies_label.anchor_left = 0.5; enemies_label.anchor_top = 0.0
	enemies_label.offset_left = -80; enemies_label.offset_top = 36
	enemies_label.offset_right = 80; enemies_label.offset_bottom = 54
	enemies_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	enemies_label.add_theme_color_override("font_color", Color(0.7, 0.3, 0.25))
	enemies_label.add_theme_font_size_override("font_size", 12)
	add_child(enemies_label)


func _process(_delta):
	if not is_instance_valid(player_ref):
		return

	var ratio = float(player_ref.current_hp) / float(player_ref.max_hp) if player_ref.max_hp > 0 else 0.0
	hp_bar_fill.offset_right = 14.0 + (268.0 * ratio)
	hp_bar_fill.color = Color(0.9 - ratio * 0.6, 0.05 + ratio * 0.3, 0.04)
	hp_label.text = "HP: %d/%d" % [player_ref.current_hp, player_ref.max_hp]

	var sl = get_node_or_null("StatsLabel")
	if sl:
		sl.text = "⚔ %d  🛡 %d" % [player_ref.attack_damage, player_ref.defense]

	var gl = get_node_or_null("GoldLabel")
	if gl:
		var shard_sum = 0
		for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
			var val = player_ref.shards.get(r, 0)
			if typeof(val) == TYPE_INT:
				shard_sum += val
		gl.text = "✦ %d  ◆ %d" % [player_ref.gold, shard_sum]

	var eq = get_node_or_null("EquipLabel")
	if eq:
		eq.text = "Gear: %d/14" % player_ref.get_equipped_count()

	level_label.text = "Lv.%d" % player_ref.level
	var needed = 10 + (player_ref.level * 5)
	xp_label.text = "XP:%d/%d" % [player_ref.xp, needed]

func set_wave(wave: int, enemies: int):
	wave_label.text = "◈ Floor %d ◈" % wave
	enemies_label.text = "Enemies: %d" % enemies

func update_enemy_count(count: int):
	enemies_label.text = "Enemies: %d" % count
