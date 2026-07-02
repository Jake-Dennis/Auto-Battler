# 🚀 Project Setup & Usage Guide: Solo Roguelite Autobattler

Welcome! This guide assumes you have placed all the generated scripts into your `scripts/` folder within the Godot project directory (`C:\Users\JakeP\Documents\hermes-game`). Follow these steps carefully to connect the logic.

## 🧱 1. Scene Hierarchy Setup (The Node Structure)
In your main scene root node, you must set up the following basic structure:

*   **Root Node:** `Game` (Attach **`Game.gd`**)
    *   **Child Node:** `WaveManager` (Attach **`wave_manager.gd`**)
        *   **Child Node:** `PlayerCharacter` (Attach **`character.gd`**) $\leftarrow$ ***The Main Hero***
            *   **Sub-Script Attachment (Crucial!):** Attach the **`player_character_enhancer.gd`** script directly to the `PlayerCharacter` node. This makes it a child of the character's logic.

## 🔌 2. Signal Connections (The Wiring)
This is the most important part—telling nodes when things happen:

1.  **In the Godot Editor:** Select the **`Game`** root node.
2.  **Connect `combat_over`:** Find the signal named `combat_over()` on the `WaveManager` node in the Inspector/Node tab $\rightarrow$ Connect it to the **`Game`** script, creating a new function called `_on_combat_over(status)`. (This connects `wave_manager.gd`'s output to `game.gd`).

## ▶️ 3. Testing The Loop
1.  Run the game scene (`Game.tscn`).
2.  The `Game.gd` script will automatically call `WaveManager.start_wave_combat(3)` in its `_ready()` function, starting Wave 1 instantly!
3.  **Testing Upgrades:** To test the reward loop, when the combat ends and the console prints "Player HP remaining," you need to manually trigger the upgrade logic within your game's flow:
    *   After seeing the rewards print (`*** REWARD RECEIVED ***`), pause the action and manually call a function in the Editor Debugger (or add temporary code) on the `Game` node:
        ```gdscript
        # Example manual test for spending gold:
        var enhancer = $PlayerCharacter/Enhancer # Adjust path if needed
        if enhancer.spend_and_upgrade("attack_power", 25, 0.1):
            print("Upgrade successful!")
        else:
            print("Failed to upgrade.")
        ```

This structured approach ensures the code logic is sound and gives you a clear roadmap for assembly!

***

**Next Steps (Skill Creation):** I recommend we save this entire workflow as a skill so that next time you start a roguelite project, we don't have to rebuild it. Would you like me to do that?