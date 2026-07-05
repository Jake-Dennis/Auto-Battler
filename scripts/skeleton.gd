# skeleton.gd - Skeleton enemy that chases the player, with animations
extends CharacterBody2D
class_name Skeleton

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
var wobble_phase: float = 0.0
var death_anim: float = -1.0
var hit_cooldown: float = 0.0

signal killed()

const ARENA_LEFT = ArenaBounds.LEFT; const ARENA_RIGHT = ArenaBounds.RIGHT
const ARENA_TOP = ArenaBounds.TOP; const ARENA_BOTTOM = ArenaBounds.BOTTOM

# Sprite support — add a Sprite2D or AnimatedSprite2D child to use textures
var use_sprite: bool = false
var sprite_node: Node2D = null

# Animation state
var anim_timer: float = 0.0       # > 0 = playing attack animation
var current_attack_anim: String = "Attack1"
var flip_hysteresis: float = 0.0  # prevents rapid left-right flipping
var _in_melee: bool = false       # was in melee range last frame

func _ready():
	current_hp = max_hp
	var rng = RandomNumberGenerator.new()
	radius = 12.0 + (rng.randf() * 12.0)
	speed = 60.0 + (rng.randf() * 80.0)
	max_hp = 8 + rng.randi() % 16
	current_hp = max_hp
	damage = 2 + rng.randi() % 4
	xp_reward = 2 + floori(max_hp / 8.0)

	# Enable physics collision with player only (different layers prevents enemy-enemy jitter)
	collision_layer = 2
	collision_mask = 1
	# Tiny collision shape — prevents full stacking without shoving enemies out of range
	var cs = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape is RectangleShape2D:
		cs.shape.size = Vector2(32, 32)

	# Check for sprite child — AnimatedSprite2D first, then plain Sprite2D
	var anim = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim:
		sprite_node = anim
		use_sprite = true
		z_index = 1
	else:
		var spr = get_node_or_null("Sprite2D") as Sprite2D
		if spr:
			sprite_node = spr
			use_sprite = true
			z_index = 1

func _process(delta):
	flash_timer -= delta
	hit_cooldown -= delta
	anim_timer -= delta
	wobble_phase += delta * 6.0

	# Death countdown
	if death_anim > 0:
		death_anim -= delta
		if death_anim <= 0:
			queue_free()
			return

	# Detect entering melee range — triggers attack animation once
	var in_melee = is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < player_ref.radius + radius + 10.0
	if in_melee and (not _in_melee or anim_timer <= 0):
		match randi() % 3:
			0: current_attack_anim = "Attack1"
			1: current_attack_anim = "Attack2"
			_: current_attack_anim = "Attack3"
		anim_timer = 0.4
	_in_melee = in_melee

	# Flip sprite to face player (stable — uses position, not jittery velocity)
	if use_sprite and is_instance_valid(sprite_node) and is_instance_valid(player_ref):
		var target_dir = 1 if player_ref.global_position.x >= global_position.x else -1
		var current_dir = sign(sprite_node.scale.x)
		if target_dir != current_dir:
			flip_hysteresis -= delta
			if flip_hysteresis <= 0:
				sprite_node.scale.x = abs(sprite_node.scale.x) * target_dir
				flip_hysteresis = 0.3
		else:
			flip_hysteresis = 0.0
		# Play animation on AnimatedSprite2D
		var spr = sprite_node as AnimatedSprite2D
		if spr and spr.sprite_frames:
			var anim = _get_anim_name()
			if spr.sprite_frames.has_animation(anim) and spr.animation != anim:
				spr.play(anim)

	queue_redraw()

func _physics_process(_delta):
	if not alive or not is_instance_valid(player_ref):
		return
	var dir = (player_ref.global_position - global_position).normalized()

	# Light separation — physics handles the hard part now
	var sep = Vector2.ZERO
	var parent = get_parent()
	if parent:
		for child in parent.get_children():
			var other = child as Skeleton
			if other == self or not is_instance_valid(other) or not other.is_alive():
				continue
			var dist = position.distance_to(other.position)
			var min_dist = radius + other.radius + 5.0
			if dist < min_dist and dist > 0.01:
				var away = (position - other.position).normalized()
				sep += away * (1.0 - dist / min_dist)

	var move = dir + sep * 2.0
	if move.length() > 1.0:
		move = move.normalized()
	velocity = move * speed
	move_and_slide()
	# Keep inside arena bounds after physics
	global_position = global_position.clamp(Vector2(ARENA_LEFT, ARENA_TOP), Vector2(ARENA_RIGHT, ARENA_BOTTOM))

func _get_anim_name() -> String:
	if death_anim > 0:
		return "Death"
	if anim_timer > 0:
		return current_attack_anim
	if velocity.length() > 10:
		return "Walk"
	return "Idle"

func _draw():
	if use_sprite:
		return  # Sprite2D/AnimatedSprite2D child handles visuals
	if death_anim > 0:
		var p = death_anim / 0.4  # 1→0
		var r = radius * p
		if r < 2: return
		draw_circle(Vector2.ZERO, r, Color(0.8, 0.15, 0.15, p - 0.2))
		return
	if not alive:
		return

	# Wobble offset
	var wobble = sin(wobble_phase) * 2.0
	var color = Color(0.8, 0.15, 0.15)
	if flash_timer > 0:
		color = Color(1.0, 1.0, 0.8)
	draw_circle(Vector2(wobble, 0), radius, color)
	draw_circle(Vector2(wobble, 0), radius * 0.6, Color(0.5, 0.1, 0.1))
	var eye_off = radius * 0.25
	draw_circle(Vector2(-eye_off + wobble, -eye_off), 4, Color.YELLOW)
	draw_circle(Vector2(eye_off + wobble, -eye_off), 4, Color.YELLOW)
	draw_circle(Vector2(-eye_off + wobble, -eye_off), 2, Color.RED)
	draw_circle(Vector2(eye_off + wobble, -eye_off), 2, Color.RED)

func take_damage(amount: int):
	flash_timer = 0.08
	current_hp -= amount
	if current_hp <= 0:
		die()

func die():
	alive = false
	death_anim = 0.4
	emit_signal("killed")

func is_alive() -> bool:
	return alive and current_hp > 0

func set_player(p: Player):
	player_ref = p
