# BattleManager.gd (Handles turn-based combat logic)

extends Node

@export var player_team: Array[Character] # Array of Character nodes from Player
@export var enemy_team: Array[Character]   # Array of Character nodes from Enemy

signal battle_over(winner: Node, loser: Node)

func _ready():
	print("Battle Manager Initialized. Ready to start combat.")

func start_battle():
	# Reset states for a new fight
	for character in player_team + enemy_team:
		if character and "take_damage" in character.get_script().source_code: # Simple check if it's our class instance
			character.current_hp = character.max_hp

	# Main battle loop continues as long as both teams have living members
	while player_team.filter(func(c): return c and c.is_alive()).size() > 0 and \
		enemy_team.filter(func(c): return c and c.is_alive()).size() > 0:

		print("\n=======================================")
		print("--- STARTING BATTLE TURN ---")
		print("=======================================")
		
		# 1. Player Attacks
		if player_team.filter(func(c): return c and c.is_alive()).size() > 0:
			player_turn()

		# Check if the fight ended after player's attack
		if enemy_team.filter(func(c): return c and c.is_alive()).size() == 0:
			break # Player won

		# 2. Enemy Attacks (Only runs if both sides are still alive)
		if enemy_team.filter(func(c): return c and c.is_alive()).size() > 0:
			enemy_turn()


	print("\n=======================================")
	print("--- BATTLE ENDED ---")
	print("=======================================")

	# Determine the winner/loser
	player_wins := player_team.filter(func(c): return c and c.is_alive()).size() > 0
	enemy_wins := enemy_team.filter(func(c): return c and c.is_alive()).size() > 0

	if player_wins and not enemy_wins:
		print("VICTORY! The Player Team wins!")
		emit_signal("battle_over", self, null) # Pass the winner (self/player team context)
	elif enemy_wins and not player_wins:
		print("DEFEAT. The Enemy Team wins.")
		emit_signal("battle_over", null, self) # Pass the loser (self/enemy team context)
	else:
		# Draw or mutual destruction
		pass

func player_turn():
	var active_players = player_team.filter(func(c): return c and c.is_alive())
	if active_players.empty():
		print("Player team is incapacitated!")
		return

	for player in active_players:
		# Simple targeting: attack the first living enemy unit found
		var targets = enemy_team.filter(func(c): return c and c.is_alive())
		if not targets: break # Should already be checked, but safe guard
		
		target := targets[0] # Target the first available enemy
		player.attack_target(target)

func enemy_turn():
	var active_enemies = enemy_team.filter(func(c): return c and c.is_alive())
	if active_enemies.empty():
		return
	
	# Simple AI: all living enemies attack the first living player unit found
	for enemy in active_enemies:
		var targets = player_team.filter(func(c): return c and c.is_alive())
		if not targets: break # Should already be checked, but safe guard

		target := targets[0] # Target the first available player
		enemy.attack_target(target)