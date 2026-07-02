# enemy.gd - Enemy that chases the player, drawn as a red circle
extends CharacterBody2D
class_name Enemy

var player_ref: Player
var speed: float = 100.0
var radius: float = 16.0

@export var max_hp: int = 30
var current_hp: int:
	set(value):
		current_hp = clampi(value, 0, max_hp)
@export var damage: int = 5
var xp_reward: int = 5

var flash_timer: float = 0.0
var alive: bool = true

signal killed()

func _ready():
	current_hp = max_hp
	var rng = RandomNumberGenerator.new()
	radius = 12.0 + (rng.randf() * 12.0)
	speed = 60.0 + (rng.randf() * 80.0)
	max_hp = 20 + rng.randi() % 30
	current_hp = max_hp
	damage = 3 + rng.randi() % 5
	xp_reward = 3 + floori(max_hp / 10.0)

var hit_cooldown: float = 0.0

func _process(delta):
	flash_timer -= delta
	hit_cooldown -= delta
	queue_redraw()

func _physics_process(_delta):
	if not alive or not is_instance_valid(player_ref):
		return
	var dir = (player_ref.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()

func _draw():
	if not alive:
		return
	var color = Color(0.8, 0.15, 0.15)
	if flash_timer > 0:
		color = Color(1.0, 1.0, 1.0)
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.6, Color(0.5, 0.1, 0.1))
	# Angry eyes
	var eye_off = radius * 0.25
	draw_circle(Vector2(-eye_off, -eye_off), 4, Color.YELLOW)
	draw_circle(Vector2(eye_off, -eye_off), 4, Color.YELLOW)
	draw_circle(Vector2(-eye_off, -eye_off), 2, Color.RED)
	draw_circle(Vector2(eye_off, -eye_off), 2, Color.RED)

func take_damage(amount: int):
	flash_timer = 0.08
	current_hp -= amount
	if current_hp <= 0:
		die()

func die():
	alive = false
	emit_signal("killed")
	queue_free()

func is_alive() -> bool:
	return alive and current_hp > 0

func set_player(p: Player):
	player_ref = p
