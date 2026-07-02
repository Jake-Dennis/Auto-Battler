# WaveManager.gd - Solo character vs endless waves of enemies
extends Node

@export var player_character: Character
@export var ui_manager: Control  # Reference to the GUI display

var is_combat_active: bool = false

signal combat_over(status: String)

func start_wave_combat(enemy_count: int):
	if not is_instance_valid(player_character):
		push_error("WaveManager: No player character assigned!")
		return

	is_combat_active = true
	var active_enemies: Array[Character] = []

	# Generate the wave enemies with progressive difficulty
	for i in range(enemy_count):
		var enemy = Character.new()
		enemy.character_name = "Enemy %d" % [i + 1]
		enemy.max_hp = 40 + (i * 15)
		enemy.current_hp = enemy.max_hp
		enemy.attack_power = 8 + (i * 3)
		enemy.defense_power = 2
		enemy.level = 1
		add_child(enemy)
		active_enemies.append(enemy)

	# --- UI Update: Show wave start ---
	if ui_manager:
		ui_manager.set_round("Ready...")
		ui_manager.clear_log()
		ui_manager.log("[b]⚔ WAVE START: %d enemies[/b]" % enemy_count)
		ui_manager.log("Player: %s (HP: %d/%d)" % [player_character.character_name, player_character.current_hp, player_character.max_hp])

	print("\n============================================")
	print("=== WAVE START: %d enemies ===" % enemy_count)
	print("Player: %s | HP: %d/%d" % [player_character.character_name, player_character.current_hp, player_character.max_hp])
	print("============================================\n")

	# --- Update enemy visuals ---
	refresh_enemy_ui(active_enemies)

	var round_num = 0

	# === Main combat loop ===
	while true:
		var alive_enemies = active_enemies.filter(func(c): return is_instance_valid(c) and c.is_alive())

		if alive_enemies.size() == 0:
			break  # Victory
		if not player_character.is_alive():
			break  # Defeat

		round_num += 1

		if ui_manager:
			ui_manager.set_round("Round %d — %d enemies remaining" % [round_num, alive_enemies.size()])

		# --- Player attacks the first alive enemy ---
		var target = alive_enemies[0]
		var raw_damage = max(1, player_character.attack_power + (player_character.level * 2))
		var dealt = target.take_damage(raw_damage)
		var blocked = raw_damage - dealt

		var attack_msg = "%s ⚡ %s [color=yellow]%d dmg[/color] (%d blocked)" % [
			player_character.character_name, target.character_name, raw_damage, blocked
		]
		print(attack_msg)
		if ui_manager:
			ui_manager.log(attack_msg)
			ui_manager.update_player(player_character.character_name, player_character.current_hp, player_character.max_hp, player_character.attack_power, player_character.defense_power)
			refresh_enemy_ui(active_enemies)

		# If target died, free action (continue attacking next)
		if not target.is_alive():
			var death_msg = "[color=red]☠ %s defeated![/color]" % target.character_name
			print("  >> %s defeated!" % target.character_name)
			if ui_manager:
				ui_manager.log(death_msg)
				refresh_enemy_ui(active_enemies)
			remove_child(target)
			continue  # Player gets another attack (autobattler feel)

		# --- All alive enemies attack the player once ---
		for enemy in alive_enemies:
			if not player_character.is_alive():
				break
			if not is_instance_valid(enemy) or not enemy.is_alive():
				continue

			var enemy_dealt = player_character.take_damage(enemy.attack_power)
			var enemy_blocked = enemy.attack_power - enemy_dealt
			var enemy_msg = "%s ⚡ %s [color=orange]%d dmg[/color] (%d blocked)" % [
				enemy.character_name, player_character.character_name, enemy.attack_power, enemy_blocked
			]
			print(enemy_msg)
			if ui_manager:
				ui_manager.log(enemy_msg)

		# Update UI after all enemy attacks
		if ui_manager:
			ui_manager.update_player(player_character.character_name, player_character.current_hp, player_character.max_hp, player_character.attack_power, player_character.defense_power)
			ui_manager.log("─".repeat(50))

		print(" %s HP: %d/%d" % [player_character.character_name, player_character.current_hp, player_character.max_hp])

	# === Wave End ===
	is_combat_active = false

	# Clean up enemy nodes
	for enemy in active_enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()

	# Determine outcome
	if player_character.is_alive():
		if ui_manager:
			ui_manager.log("\n[color=lime][b]✧ VICTORY! ✧[/b][/color]")
			ui_manager.set_round("VICTORY")
		print("\n>>> VICTORY: All enemies eliminated! <<<\n")
		emit_signal("combat_over", "VICTORY")
	else:
		if ui_manager:
			ui_manager.log("\n[color=red][b]✝ DEFEAT ✝[/b][/color]")
			ui_manager.set_round("GAME OVER")
		print("\n>>> DEFEAT: The hero has fallen... <<<\n")
		emit_signal("combat_over", "DEFEAT")


func next_wave(completed_wave_number: int):
	var enemy_count = 3 + (completed_wave_number * 2)
	if ui_manager:
		ui_manager.set_wave("🌊 Wave %d" % [completed_wave_number + 1])
		ui_manager.log("\n[color=cyan]═══ Preparing Wave %d (%d enemies) ═══[/color]" % [completed_wave_number + 1, enemy_count])
	print("--- Preparing Wave %d (%d enemies) ---" % [completed_wave_number + 1, enemy_count])
	await get_tree().create_timer(0.5).timeout
	start_wave_combat(enemy_count)


func refresh_enemy_ui(enemies: Array):
	if not ui_manager:
		return
	var enemy_data = []
	for e in enemies:
		if not is_instance_valid(e):
			enemy_data.append({name="???", hp=0, max_hp=1, is_alive=false})
		else:
			enemy_data.append({
				name = e.character_name,
				hp = e.current_hp,
				max_hp = e.max_hp,
				is_alive = e.is_alive()
			})
	ui_manager.show_enemies(enemy_data)
