# rat.gd - Fast swarming enemy, weak but numerous
extends CharacterBody2D
class_name Rat

var player_ref: Player
var speed: float = 200.0
var radius: float = 10.0

@export var max_hp: int = 12
var current_hp: int:
	set(value):
		current_hp = clampi(value, 0, max_hp)
@export var damage: int = 3
var xp_reward: int = 2

var flash_timer: float = 0.0
var alive: bool = true
var death_anim: float = -1.0
var hit_cooldown: float = 0.0

signal killed()

const ARENA_LEFT = ArenaBounds.LEFT; const ARENA_RIGHT = ArenaBounds.RIGHT
const ARENA_TOP = ArenaBounds.TOP; const ARENA_BOTTOM = ArenaBounds.BOTTOM

# Animation
var anim_timer: float = 0.0
var flip_hysteresis: float = 0.0
var _in_melee: bool = false

func _ready():
	current_hp = max_hp
	collision_layer = 2
	collision_mask = 1
	# Tiny collision shape — prevents full stacking without shoving enemies out of range
	var cs = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape is RectangleShape2D:
		cs.shape.size = Vector2(32, 32)

	z_index = 1

func _process(delta):
	flash_timer -= delta
	hit_cooldown -= delta
	anim_timer -= delta

	if death_anim > 0:
		death_anim -= delta
		if death_anim <= 0:
			queue_free()
			return

	var in_melee = is_instance_valid(player_ref) and global_position.distance_to(player_ref.global_position) < player_ref.radius + radius + 5.0
	if in_melee and (not _in_melee or anim_timer <= 0):
		anim_timer = 0.3
	_in_melee = in_melee

	if is_instance_valid(player_ref):
		var target_dir = 1 if player_ref.global_position.x >= global_position.x else -1
		var spr = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if spr:
			var cur = sign(spr.scale.x)
			if target_dir != cur:
				flip_hysteresis -= delta
				if flip_hysteresis <= 0:
					spr.scale.x = abs(spr.scale.x) * target_dir
					flip_hysteresis = 0.3
			else:
				flip_hysteresis = 0.0
			var anim_name = _get_anim_name()
			if spr.sprite_frames and spr.sprite_frames.has_animation(anim_name):
				if spr.animation != anim_name or not spr.is_playing():
					spr.play(anim_name)

	queue_redraw()

func _physics_process(_delta):
	if not alive or not is_instance_valid(player_ref):
		return
	var dir = (player_ref.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()
	global_position = global_position.clamp(Vector2(ARENA_LEFT, ARENA_TOP), Vector2(ARENA_RIGHT, ARENA_BOTTOM))

func _get_anim_name() -> String:
	if death_anim > 0:
		return "death"
	if anim_timer > 0:
		return "attack1"
	if velocity.length() > 10:
		return "walk"
	return "idle"

func _draw():
	pass

func take_damage(amount: int):
	flash_timer = 0.08
	current_hp -= amount
	if current_hp <= 0:
		die()

func die():
	alive = false
	death_anim = 0.3
	emit_signal("killed")

func is_alive() -> bool:
	return alive and current_hp > 0

func set_player(p: Player):
	player_ref = p
