# Game.gd - Wires up scene tree nodes, manages game flow (state machine)
extends Node2D

@onready var player = $Player
@onready var arena = $ArenaManager
@onready var hud = $HUD

var current_wave: int = 0
var selected_floor: int = 1
var current_portal: Portal = null
var _current_username: String = ""
var _player_data: Dictionary = {}

func _ready():
	print("==========================================")
	print("=   HERMES ACTION ROGUELITE (PoE-style)  =")
	print("==========================================")

	# Wire up cross-references
	player.arena_ref = arena
	arena.player = player
	hud.player_ref = player

	player.died.connect(_on_player_died)
	player.portal_entered.connect(_on_portal_entered)
	arena.wave_completed.connect(_on_wave_completed)

	# Check for auto-start floor (death respawn)
	var saved_floor = _load_auto_start_floor()
	if saved_floor > 0:
		_auto_restart(saved_floor)
		return

	# Normal startup — skip login, go straight to game
	give_starter_gear()
	_wire_up_game()


func _wire_up_game():
	# Create the action bar
	var bar = load("res://scripts/action_bar.gd").new()
	bar.player_ref = player
	add_child(bar)

	# Start first wave
	await get_tree().create_timer(0.5).timeout
	start_next_wave()


func start_next_wave():
	current_wave += 1
	print("Wave %d starting!" % current_wave)
	hud.set_wave(current_wave, 2 + (current_wave * 1))
	arena.start_wave(current_wave)


func _on_wave_completed(_wave_num: int):
	print("Wave %d cleared!" % current_wave)
	# Wait for death animations to finish before spawning portal
	var timer = Timer.new()
	timer.one_shot = true
	timer.wait_time = 1.0
	timer.timeout.connect(spawn_portal)
	add_child(timer)
	timer.start()


func spawn_portal():
	if not is_instance_valid(player):
		return

	var portal = Portal.new()
	portal.name = "Portal_%d" % current_wave
	portal.z_index = 10
	portal.global_position = player.global_position + Vector2(120, 0)
	add_child(portal)

	current_portal = portal
	player.portal_target = portal

	hud.wave_label.text = "Floor %d — Portal Open!" % current_wave
	print("Portal spawned! Player walking toward it...")


func _on_portal_entered():
	print("Player entered the portal!")
	if is_instance_valid(current_portal):
		current_portal.queue_free()
		current_portal = null

	player.portal_target = null

	# Heal player to full
	player.current_hp = player.max_hp

	# Progress to next wave
	current_wave += 1
	print("Entering floor %d!" % (current_wave + 1))
	hud.set_wave(current_wave, 2 + (current_wave * 1))
	arena.start_wave(current_wave)


func _on_player_died():
	print("Player died!")

	# Save progress
	_save_progress()

	# Small delay then restart
	await get_tree().create_timer(1.5).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		return
	get_tree().reload_current_scene()


func give_starter_gear():
	# Give one random Common item for each slot
	for slot in GearItem.SLOT_ORDER:
		var item = GearItem.generate(slot, "Common")
		player.inventory.append(item)
		player.equip_item(item)
	print("Starter gear equipped! %d slots filled." % GearItem.SLOT_ORDER.size())


func _on_floor_selected(floor: int):
	_save_progress()
	selected_floor = floor
	current_wave = floor - 1
	# Clear arena and restart
	for child in arena.get_children():
		if child.has_method("is_alive"):
			child.queue_free()
	player.current_hp = player.max_hp
	start_next_wave()


func restart_from_floor(floor: int):
	arena.spawning = false
	_save_progress()
	# Reset arena — clear all enemies
	for child in arena.get_children():
		if child.has_method("is_alive"):
			child.queue_free()
	# Heal and restart the floor
	player.current_hp = player.max_hp
	selected_floor = floor
	current_wave = floor - 1
	await get_tree().process_frame
	start_next_wave()


func _auto_restart(floor: int):
	await get_tree().process_frame
	# Re-setup refs after scene reload
	player.arena_ref = arena
	arena.player = player
	hud.player_ref = player
	selected_floor = floor
	current_wave = floor - 1
	give_starter_gear()
	# Set up HUD and bar for floor restart
	hud.set_wave(current_wave, 2 + (current_wave * 1))
	start_next_wave()


func _save_progress():
	if _current_username == "":
		return
	var data = {
		"floor": current_wave,
		"gold": player.gold,
		"shards": player.shards.duplicate(),
		"xp": player.xp,
	}
	var dir = DirAccess.open("user://saves")
	if not dir:
		DirAccess.make_dir_recursive_absolute("user://saves")
	var path = "user://saves/" + _current_username + ".json"
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
	print("Progress saved for %s" % _current_username)


func _load_progress():
	if _current_username == "":
		return
	var path = "user://saves/" + _current_username + ".json"
	if not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if file:
		var text = file.get_as_text()
		var data = JSON.parse_string(text)
		if data is Dictionary:
			player.gold = data.get("gold", 0)
			player.shards = data.get("shards", {})
			player.xp = data.get("xp", 0)
			current_wave = data.get("floor", 0)
			print("Progress loaded for %s (wave %d)" % [_current_username, current_wave])


func _save_last_account():
	if _current_username == "":
		return
	var path = "user://saves/last_account.txt"
	var dir = DirAccess.open("user://saves")
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(_current_username)


func _load_auto_start_floor() -> int:
	var path = "user://saves/auto_start.txt"
	if not FileAccess.file_exists(path):
		return 0
	var f = FileAccess.open(path, FileAccess.READ)
	if f:
		var floor = int(f.get_as_text().strip_edges())
		return floor
	return 0
