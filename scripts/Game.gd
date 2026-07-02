# Game.gd - Wires up scene tree nodes, manages game flow
extends Node2D

@onready var player = $Player
@onready var arena = $ArenaManager
@onready var hud = $HUD

var current_wave: int = 0
var max_waves: int = 15
var current_portal: Portal = null

func _ready():
	print("==========================================")
	print("=   HERMES ACTION ROGUELITE (PoE-style)  =")
	print("==========================================")

	# Wire up cross-references between scene tree nodes
	player.arena_ref = arena
	arena.player = player
	hud.player_ref = player

	# Connect signals
	player.died.connect(_on_player_died)
	player.portal_entered.connect(_on_portal_entered)
	arena.wave_completed.connect(_on_wave_completed)

	# Initialize stats
	player.current_hp = player.max_hp

	# Start first wave
	await get_tree().create_timer(0.5).timeout
	start_next_wave()


func start_next_wave():
	current_wave += 1
	print("Wave %d starting!" % current_wave)
	hud.set_wave(current_wave, 3 + (current_wave * 2))
	arena.start_wave(current_wave)


func _on_wave_completed(_wave_num: int):
	print("Wave %d cleared!" % current_wave)

	if current_wave >= max_waves:
		print("YOU WIN!")
		return

	# Spawn portal after a brief moment
	await get_tree().create_timer(0.4).timeout
	spawn_portal()


func spawn_portal():
	if not is_instance_valid(player):
		return

	var portal = Portal.new()
	portal.name = "Portal_%d" % current_wave
	var offset = Vector2(120, 0)
	portal.global_position = player.global_position + offset
	add_child(portal)

	current_portal = portal
	player.portal_target = portal

	hud.wave_label.text = "Floor %d — Portal Open!" % (current_wave + 1)
	print("Portal spawned! Player walking toward it...")


func _on_portal_entered():
	print("Player entered the portal!")
	if is_instance_valid(current_portal):
		current_portal.queue_free()
		current_portal = null

	player.portal_target = null

	# Show gear selection screen
	var selection = load("res://scripts/gear_selection.gd").new()
	selection.player_ref = player
	selection.on_selected = _on_gear_selected
	add_child(selection)


func _on_gear_selected(_item: GearItem):
	# Item is already in backpack. Create the persistent action bar.
	hud.wave_label.text = "Floor %d — open [I]nventory to equip!" % [current_wave + 1]

	var bar = load("res://scripts/action_bar.gd").new()
	bar.player_ref = player
	add_child(bar)

	await get_tree().create_timer(1.5).timeout
	start_next_wave()


func _on_player_died():
	print("GAME OVER - Survived %d waves" % current_wave)
	hud.wave_label.text = "GAME OVER"
	set_process(false)
