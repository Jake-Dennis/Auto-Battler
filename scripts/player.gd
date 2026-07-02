# player.gd - Fully autonomous player with equipment slots + inventory
extends CharacterBody2D
class_name Player

# Base stats (set in scene file)
@export var max_hp: int = 100
var current_hp: int:
	set(value):
		current_hp = clampi(value, 0, max_hp)
@export var attack_damage: int = 15
@export var defense: int = 5
@export var attack_range: float = 85.0
var attack_cooldown: float = 0.35
var attack_timer: float = 0.0

var speed: float = 180.0
var level: int = 1
var xp: int = 0

# Visual
var radius: float = 18.0
var flash_timer: float = 0.0

# Equipment & Inventory
var equipped_slots: Dictionary = {
	"head": null, "chest": null, "weapon": null,
	"accessory": null, "feet": null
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

func _process(delta):
	attack_timer -= delta
	flash_timer -= delta
	queue_redraw()

func _physics_process(_delta):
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

func _draw():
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
	return attack_timer <= 0.0

func do_attack():
	attack_timer = attack_cooldown

func take_damage(amount: int):
	var reduced = max(1, amount - defense)
	flash_timer = 0.1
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

	# Unequip old (subtract its bonuses)
	if old != null:
		_remove_gear_bonuses(old)

	# Equip new (add its bonuses)
	equipped_slots[slot] = item
	_apply_gear_bonuses(item)

	# Remove from inventory if it was there
	if item in inventory:
		inventory.erase(item)

	# Add old item to inventory (if any)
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
		"weapon": return "Weapon"
		"accessory": return "Acc."
		"feet": return "Feet"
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
		var e = child as Enemy
		if is_instance_valid(e) and e.is_alive():
			if global_position.distance_to(e.global_position) <= range_limit:
				result.append(e)
	return result
