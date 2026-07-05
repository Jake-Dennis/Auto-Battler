# player.gd - Fully autonomous player with equipment, animations, and combat
extends CharacterBody2D
class_name Player

# Base stats (set in scene file)
@export var max_hp: int = 100
var current_hp: int:
	set(value):
		current_hp = clampi(value, 0, max_hp)
@export var attack_damage: int = 15
@export var defense: int = 5
@export var attack_range: float = 55.0
var attack_cooldown: float = 0.35
var attack_timer: float = 0.0
var attack_lock: float = 0.0

var speed: float = 100.0
var level: int = 1
var xp: int = 0
var gold: int = 0
var shards: Dictionary = {
	"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Legendary": 0,
}

# Visual
var radius: float = 18.0
var flash_timer: float = 0.0
var use_sprite: bool = false
var sprite_node: Node2D = null
var flip_hysteresis: float = 0.0

# Equipment & Inventory
var equipped_slots: Dictionary = {
	"head": null, "chest": null, "hands": null, "legs": null, "feet": null,
	"main_hand": null, "off_hand": null, "cape": null,
	"necklace": null, "belt": null,
	"ring1": null, "ring2": null, "earring1": null, "earring2": null,
}
var inventory: Array[GearItem] = []

# AI state
var target_enemy: Node = null
var flee_distance: float = 40.0
var arena_ref: Node = null
var portal_target: Portal = null

signal died()
signal portal_entered()

func _ready():
	current_hp = max_hp
	z_index = 2
	collision_layer = 1
	collision_mask = 2
	# Shrink collision shape to prevent excessive push-back
	var cs = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs and cs.shape is RectangleShape2D:
		cs.shape.size = Vector2(32, 32)
	# Use AnimatedSprite2D if set up in the scene
	sprite_node = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite_node:
		use_sprite = true
		sprite_node.centered = true
# Animation state
var current_attack_anim: String = "Attack1"
var _prev_anim_state: String = ""
var anim_timer: float = 0.0

func _process(delta):
	attack_timer -= delta
	flash_timer -= delta
	anim_timer -= delta

	# Sprite flip to face movement direction
	if use_sprite and sprite_node:
		var target_dir = 0
		if anim_timer > 0:
			# Face attack target while swinging
			if is_instance_valid(target_enemy):
				target_dir = 1 if target_enemy.global_position.x >= global_position.x else -1
			# If enemy is dead, keep last facing direction
		if target_dir == 0 and velocity.length() > 1.0:
			target_dir = 1 if velocity.x >= 0 else -1

		if target_dir != 0:
			var cur = sign(sprite_node.scale.x)
			if target_dir != cur:
				flip_hysteresis -= delta
				if flip_hysteresis <= 0:
					sprite_node.scale.x = abs(sprite_node.scale.x) * target_dir
					flip_hysteresis = 0.2
			else:
				flip_hysteresis = 0.0

	# Determine desired animation
	var desired = _get_anim_name()

	# Pick attack variant ONCE per swing (on transition into attack)
	if desired == "Attack1" or desired == "Attack2":
		if _prev_anim_state != "attack":
			match randi() % 2:
				0: current_attack_anim = "Attack1"
				_: current_attack_anim = "Attack2"
		desired = current_attack_anim
		_prev_anim_state = "attack"
	else:
		_prev_anim_state = desired

	# Apply animation
	if use_sprite and sprite_node is AnimatedSprite2D:
		var spr = sprite_node as AnimatedSprite2D
		if spr.sprite_frames and spr.sprite_frames.has_animation(desired):
			if spr.animation != desired or not spr.is_playing():
				spr.play(desired)

	queue_redraw()


func _get_anim_name() -> String:
	if current_hp <= 0 and flash_timer > 0:
		return "Death"
	if anim_timer > 0:
		return current_attack_anim
	if velocity.length() > 10:
		return "Run"
	return "Idle"

func _physics_process(delta):
	attack_lock -= delta
	
	if is_instance_valid(portal_target) and portal_target.active:
		var dist = global_position.distance_to(portal_target.global_position)
		if dist < portal_target.radius + radius:
			portal_target.active = false
			emit_signal("portal_entered")
			portal_target = null
			velocity = Vector2.ZERO
			move_and_slide()
			return
		velocity = (portal_target.global_position - global_position).normalized() * speed
		move_and_slide()
		return

	# Attack lock — stop during attack animation
	if anim_timer > 0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var enemies = get_alive_enemies_in_range(600.0)
	if enemies.size() == 0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var flee = Vector2.ZERO
	var close_count = 0
	for e in enemies:
		var d = global_position.distance_to(e.global_position)
		if d < flee_distance:
			var away = (global_position - e.global_position).normalized()
			flee += away * (1.0 - d / flee_distance)
			close_count += 1

	var move_dir: Vector2
	if close_count >= 2 or (close_count == 1 and current_hp < max_hp * 0.3):
		move_dir = flee.normalized()
	else:
		var nearest: Node = null
		var nearest_d = INF
		for e in enemies:
			var d = global_position.distance_to(e.global_position)
			if d < nearest_d:
				nearest_d = d
				nearest = e
		if nearest:
			target_enemy = nearest
			move_dir = (nearest.global_position - global_position).normalized()
		else:
			move_dir = Vector2.ZERO

	velocity = move_dir * speed
	move_and_slide()
	# Keep inside arena bounds
	global_position = global_position.clamp(
		Vector2(ArenaBounds.LEFT, ArenaBounds.TOP),
		Vector2(ArenaBounds.RIGHT, ArenaBounds.BOTTOM)
	)

func _draw():
	if use_sprite:
		return
	var body_color = Color(0.2, 0.8, 0.2)
	if flash_timer > 0:
		body_color = Color.WHITE
	draw_circle(Vector2.ZERO, radius, body_color)
	draw_circle(Vector2.ZERO, radius * 0.5, Color(0.4, 1.0, 0.4))
	if velocity.length() > 0.1:
		var eye_dir = velocity.normalized() * radius * 0.3
		draw_circle(Vector2(eye_dir.x - 5, eye_dir.y - 5), 4, Color.WHITE)
		draw_circle(Vector2(eye_dir.x + 5, eye_dir.y - 5), 4, Color.WHITE)
		draw_circle(Vector2(eye_dir.x - 5, eye_dir.y - 5), 2, Color.BLACK)
		draw_circle(Vector2(eye_dir.x + 5, eye_dir.y - 5), 2, Color.BLACK)
	else:
		draw_circle(Vector2(-5, -5), 4, Color.WHITE)
		draw_circle(Vector2(5, -5), 4, Color.WHITE)
		draw_circle(Vector2(-5, -5), 2, Color.BLACK)
		draw_circle(Vector2(5, -5), 2, Color.BLACK)

# ----- Combat -----

func can_attack() -> bool:
	return attack_timer <= 0.0 and attack_lock <= 0.0

func do_attack():
	attack_timer = attack_cooldown
	attack_lock = 1.2
	anim_timer = 1.6

func take_damage(amount: int):
	var reduced = max(1, amount - defense)
	flash_timer = 0.4
	current_hp -= reduced
	if current_hp <= 0:
		emit_signal("died")

func heal(amount: int):
	current_hp = min(current_hp + amount, max_hp)

func add_xp(amount: int) -> bool:
	xp += amount
	var needed = 10 + (level * 5)
	if xp >= needed:
		level += 1
		xp -= needed
		max_hp += 20
		current_hp = min(current_hp + 20, max_hp)
		attack_damage += 3
		speed += 10
		return true
	return false

func is_alive() -> bool:
	return current_hp > 0

# ----- Equipment -----

func equip_item(item: GearItem) -> GearItem:
	var slot = item.slot
	var old = equipped_slots.get(slot, null)
	if old != null:
		_remove_gear_bonuses(old)
	equipped_slots[slot] = item
	_apply_gear_bonuses(item)
	if item in inventory:
		inventory.erase(item)
	if old != null:
		inventory.append(old)
	print("Equipped [%s] %s (%s)" % [slot, item.item_name, item.rarity])
	return old

func _apply_gear_bonuses(item: GearItem):
	for stat in item.bonuses:
		var val = item.bonuses[stat]
		match stat:
			"hp":
				var ratio = float(current_hp) / float(max_hp) if max_hp > 0 else 1.0
				max_hp += val
				current_hp = ceil(max_hp * ratio)
			"atk":
				attack_damage += val
			"def":
				defense += val

func _remove_gear_bonuses(item: GearItem):
	for stat in item.bonuses:
		var val = item.bonuses[stat]
		match stat:
			"hp":
				max_hp -= val
				current_hp = min(current_hp, max_hp)
			"atk":
				attack_damage -= val
			"def":
				defense -= val

func get_equipped_count() -> int:
	var count = 0
	for s in equipped_slots:
		if equipped_slots[s] != null:
			count += 1
	return count

func get_slot_label(slot: String) -> String:
	match slot:
		"head": return "Head"
		"chest": return "Chest"
		"hands": return "Hands"
		"legs": return "Legs"
		"feet": return "Feet"
		"main_hand": return "Main Hand"
		"off_hand": return "Off Hand"
		"cape": return "Cape"
		"necklace": return "Necklace"
		"belt": return "Belt"
		"ring1": return "Ring 1"
		"ring2": return "Ring 2"
		"earring1": return "Earring 1"
		"earring2": return "Earring 2"
	return slot

func unequip_slot(slot: String) -> GearItem:
	var item = equipped_slots.get(slot, null)
	if item == null:
		return null
	_remove_gear_bonuses(item)
	equipped_slots[slot] = null
	inventory.append(item)
	print("Unequipped: %s" % item.item_name)
	return item

func get_alive_enemies_in_range(range_limit: float) -> Array:
	var result: Array = []
	if not is_instance_valid(arena_ref):
		return result
	for child in arena_ref.get_children():
		if is_instance_valid(child) and child.has_method("is_alive") and child.is_alive():
			if global_position.distance_to(child.global_position) <= range_limit:
				result.append(child)
	return result
