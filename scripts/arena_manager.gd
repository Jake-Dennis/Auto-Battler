# arena_manager.gd - Spawns waves of enemies, manages real-time combat
extends Node

@export var player: Player

var current_wave: int = 0
var enemies_spawned: int = 0
var total_enemies: int = 0
var enemies_killed: int = 0
var wave_active: bool = false
var spawning: bool = false

signal wave_completed(wave_num: int)

const SkeletonScene = preload("res://skeleton.tscn")
const BatScene = preload("res://bat.tscn")
const MimicScene = preload("res://mimic.tscn")
const RatScene = preload("res://rat.tscn")
const SlimeScene = preload("res://slime.tscn")
const FlyingEyeScene = preload("res://flying-eye.tscn")
const GoblinScene = preload("res://goblin.tscn")
const MushroomScene = preload("res://mushroom.tscn")

func _process(_delta):
	if not wave_active or not is_instance_valid(player):
		return

	# Auto-attack: player hits nearest enemy in range
	if player.can_attack():
		var nearest = find_nearest_enemy()
		if nearest and nearest.is_alive():
			if player.global_position.distance_to(nearest.global_position) <= player.attack_range:
				var dir = (nearest.global_position - player.global_position).normalized()
				player.do_attack()
				nearest.take_damage(player.attack_damage)

	# Enemies damage player on contact (melee range)
	for child in get_children():
		if not is_instance_valid(child) or not child.has_method("is_alive") or not child.is_alive():
			continue
		if child.hit_cooldown > 0.0:
			continue
		if player.global_position.distance_to(child.global_position) < 120.0:
			player.take_damage(child.damage)
			child.hit_cooldown = 0.4

	# Check if wave is complete (all enemies spawned AND killed)
	if enemies_spawned >= total_enemies and enemies_killed >= total_enemies and total_enemies > 0:
		wave_active = false
		emit_signal("wave_completed", current_wave)


func start_wave(wave_number: int):
	current_wave = wave_number
	enemies_spawned = 0
	enemies_killed = 0
	total_enemies = 2 + (wave_number * 1)
	wave_active = true

	var spawn_radius = 450.0 + (wave_number * 30)

	# Cancel any previous spawning coroutine
	spawning = false
	await get_tree().process_frame
	spawning = true

	for i in range(total_enemies):
		if not spawning:
			return
		await get_tree().create_timer(0.12).timeout
		spawn_enemy(spawn_radius)
		enemies_spawned += 1

	print("Wave %d started with %d enemies" % [wave_number, total_enemies])


func spawn_enemy(spawn_dist: float):
	if not is_instance_valid(player):
		return

	var roll = randi() % 40
	var scene = SkeletonScene if roll < 5 else BatScene if roll < 10 else MimicScene if roll < 15 else RatScene if roll < 20 else SlimeScene if roll < 25 else FlyingEyeScene if roll < 30 else GoblinScene if roll < 35 else MushroomScene
	var enemy = scene.instantiate()
	var angle = randf() * TAU
	var spawn_pos = player.global_position + Vector2(cos(angle), sin(angle)) * spawn_dist
	# Clamp to a reasonable area
	spawn_pos.x = clampf(spawn_pos.x, 50, 1150)
	spawn_pos.y = clampf(spawn_pos.y, 50, 750)
	enemy.global_position = spawn_pos
	enemy.set_player(player)
	enemy.killed.connect(_on_enemy_killed.bind(enemy))
	add_child(enemy)


func _on_enemy_killed(enemy: Node2D):
	enemies_killed += 1
	if is_instance_valid(player):
		player.add_xp(enemy.xp_reward)
		# Gold drop
		var gold_drop = 5 + (current_wave * 2)
		player.gold += ceil(gold_drop)
		# Shard drop (50% chance, weighted rarity)
		if randf() < 0.50:
			var roll = randi() % 100
			var rar = "Common"
			if roll >= 95: rar = "Legendary"    # 5%
			elif roll >= 83: rar = "Epic"       # 12%
			elif roll >= 63: rar = "Rare"       # 20%
			elif roll >= 35: rar = "Uncommon"   # 28%
			player.shards[rar] += 1


func find_nearest_enemy():
	var nearest: Node2D = null
	var nearest_dist = INF
	for child in get_children():
		if not is_instance_valid(child) or not child.has_method("is_alive") or not child.is_alive() or not is_instance_valid(player):
			continue
		var d = player.global_position.distance_to(child.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = child
	return nearest


func get_alive_enemies() -> Array:
	var result: Array = []
	for child in get_children():
		if is_instance_valid(child) and child.has_method("is_alive") and child.is_alive():
			result.append(child)
	return result
