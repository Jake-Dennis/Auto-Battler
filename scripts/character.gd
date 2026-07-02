# character.gd - Base class for all combat units
extends Node
class_name Character

@export var character_name: String = "Unit"
@export var max_hp: int = 100:
	set(value):
		max_hp = max(1, value)
@export var attack_power: int = 10
@export var defense_power: int = 5
@export var level: int = 1

var current_hp: int:
	set(value):
		current_hp = clampi(value, 0, max_hp)

func _ready():
	current_hp = max_hp

func take_damage(amount: int) -> int:
	var actual = max(0, amount - defense_power)
	current_hp -= actual
	return actual

func attack_target(target: Character):
	var damage = max(1, attack_power + (level * 2))
	var dealt = target.take_damage(damage)
	print("%s attacks %s for %d (%d blocked)" % [character_name, target.character_name, damage, damage - dealt])

func is_alive() -> bool:
	return current_hp > 0

func get_hp_string() -> String:
	return "%s %d/%d" % [character_name, current_hp, max_hp]
