# game_test.gd (Test harness for BattleManager)

extends Node

@onready var battle_manager = %BattleManager # Assumes BattleManager node exists in the scene tree

func _ready():
	print("--- STARTING ROGUELITE COMBAT TEST SIMULATION ---")
	
	# 1. Create Mock Characters (Simulating pre-instantiated nodes)
	player_team: Array[Character] = []
	enemy_team: Array[Character] = []

	# Player Character A - Tank
	var player1 = Character.new() # Dynamically instantiate the class/script
	player1.character_name = "Guardian"
	player1.max_hp = 200
	player1.attack_power = 8
	player1.defense_power = 15
	player1.level = 3
	player_team.append(player1)

	# Player Character B - DPS (Damage Dealer)
	var player2 = Character.new()
	player2.character_name = "Archer"
	player2.max_hp = 80
	player2.attack_power = 15
	player2.defense_power = 5
	player2.level = 2
	player_team.append(player2)

	# Enemy Character A - Brute
	var enemy1 = Character.new()
	enemy1.character_name = "Goblin Bruiser"
	enemy1.max_hp = 150
	enemy1.attack_power = 12
	enemy1.defense_power = 8
	enemy1.level = 1
	enemy_team.append(enemy1)

	# Enemy Character B - Caster
	var enemy2 = Character.new()
	enemy2.character_name = "Dark Mage"
	enemy2.max_hp = 90
	enemy2.attack_power = 18
	enemy2.defense_power = 3
	enemy2.level = 2
	enemy_team.append(enemy2)

	# 2. Set up BattleManager's team arrays (In a real setup, you would pass nodes)
	battle_manager.player_team = player_team
	battle_manager.enemy_team = enemy_team
	
	# 3. Run the test!
	battle_manager.start_battle()
