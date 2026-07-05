# game_state.gd - Top-level state machine for the game loop
extends Node
class_name GameState

enum State {
	LOGIN,        # Login/register screen
	FLOOR_SELECT, # Pick a floor to play
	STARTING,     # Brief setup before gameplay
	PLAYING,      # Active wave combat
	WAVE_CLEAR,   # Wave cleared, portal visible
	PORTAL_WALK,  # Player walking toward portal
	DYING,        # Death animation playing
	RESPAWN,      # About to reload scene
}
