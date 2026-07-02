# PlayerCharacterEnhancer.gd

extends Node

class_name CharacterEnhancer # Define a separate class name for clarity

var current_gold: int = 0
var current_xp: int = 0

const XP_PER_LEVEL: int = 50
const GOLD_STARTING_AMOUNT: int = 10

func _ready():
	# Initialize the character with starting resources
	current_gold = GOLD_STARTING_AMOUNT
	print("--- Enhancer Initialized ---")
	print("Starting Gold: %d" % current_gold)


# Called every time the player wins a wave. This function calculates and grants rewards.
func grant_rewards(wave_number: int, enemies_defeated: int):
	var gold_gained = 10 + (wave_number * 5) # Small linear increase in reward
	var xp_gained = 20 + (enemies_defeated * 3) # Bigger gain based on fight difficulty

	current_gold += gold_gained
	current_xp += xp_gained

	print("\n*** REWARD RECEIVED ***")
	print("Wave %d Rewards: +" % [wave_number])
	print("Gold Gained: %d" % gold_gained)
	print("XP Gained: %d" % xp_gained)
	print("-----------------------")

# Called by the user when they choose to upgrade their character between waves.
func spend_and_upgrade(stat_type: String, cost: int, boost: float) -> bool:
	if current_gold < cost:
		print("Not enough gold! Need %d more." % (cost - current_gold))
		return false

	current_gold -= cost
	
	# Apply the permanent stat change to the PlayerCharacter object
	var character = get_node("/root/Game/PlayerCharacter") # Adjust path if needed
	if character and "attack_power" in character.get_script().source_code:
		var current_stat = getattr(character, stat_type)
		setattr(character, stat_type, int(current_stat * (1 + boost)))
		print("SUCCESS! %s upgraded by %.2f%. New value: %d." % [stat_type, (boost * 100), int(getattr(character, stat_type))])
	else:
		# This is a fallback if the node path or script doesn't exist yet.
		print("WARNING: Could not find PlayerCharacter to apply upgrade.")
		
	return true

# Helper function for display
func get_stats():
	return {
		"Gold": current_gold,
		"XP": current_xp,
		"Level": int(current_xp / XP_PER_LEVEL) + 1
	}