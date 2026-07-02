# arena_manager.gd - Spawns waves of enemies, manages real-time combat
extends Node

@export var player: Player

var current_wave: int = 0
var enemies_spawned: int = 0
var total_enemies: int = 0
var enemies_killed: int = 0
var wave_active: bool = false

signal wave_completed(wave_num: int)

func _process(_delta):
	if not wave_active or not is_instance_valid(player):
		return

	# Auto-attack: player hits nearest enemy in range
	if player.can_attack():
		var nearest = find_nearest_enemy()
		if nearest and nearest.is_alive():
			if player.global_position.distance_to(nearest.global_position) <= player.attack_range:
				player.do_attack()
				nearest.take_damage(player.attack_damage)

	# Enemies damage player on contact (melee range)
	for enemy in get_children():
		if not is_instance_valid(enemy) or not enemy.is_alive():
			continue
		if enemy.hit_cooldown > 0.0:
			continue
		if player.global_position.distance_to(enemy.global_position) < player.radius + enemy.radius + 5.0:
			player.take_damage(enemy.damage)
			enemy.hit_cooldown = 0.4

	# Check if wave is complete (all enemies spawned AND killed)
	if enemies_spawned >= total_enemies and enemies_killed >= total_enemies and total_enemies > 0:
		wave_active = false
		emit_signal("wave_completed", current_wave)


func start_wave(wave_number: int):
	current_wave = wave_number
	enemies_spawned = 0
	enemies_killed = 0
	total_enemies = 3 + (wave_number * 2)
	wave_active = true

	var spawn_radius = 450.0 + (wave_number * 30)

	# Calculate total first, then spawn
	for i in range(total_enemies):
		await get_tree().create_timer(0.12).timeout
		spawn_enemy(spawn_radius)
		enemies_spawned += 1

	print("Wave %d started with %d enemies" % [wave_number, total_enemies])


func spawn_enemy(spawn_dist: float):
	if not is_instance_valid(player):
		return

	var enemy = Enemy.new()
	var angle = randf() * TAU
	var spawn_pos = player.global_position + Vector2(cos(angle), sin(angle)) * spawn_dist
	# Clamp to a reasonable area
	spawn_pos.x = clampf(spawn_pos.x, 50, 1150)
	spawn_pos.y = clampf(spawn_pos.y, 50, 750)
	enemy.global_position = spawn_pos
	enemy.set_player(player)
	enemy.killed.connect(_on_enemy_killed.bind(enemy))
	add_child(enemy)


func _on_enemy_killed(enemy: Enemy):
	enemies_killed += 1
	if is_instance_valid(player):
		player.add_xp(enemy.xp_reward)


func find_nearest_enemy() -> Enemy:
	var nearest: Enemy = null
	var nearest_dist = INF
	for child in get_children():
		var e = child as Enemy
		if is_instance_valid(e) and e.is_alive() and is_instance_valid(player):
			var d = player.global_position.distance_to(e.global_position)
			if d < nearest_dist:
				nearest_dist = d
				nearest = e
	return nearest


func get_alive_enemies() -> Array:
	var result: Array = []
	for child in get_children():
		var e = child as Enemy
		if is_instance_valid(e) and e.is_alive():
			result.append(e)
	return result
