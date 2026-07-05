# Floor Looping & Death-Respawn System

## Architecture

The game loops through floors rather than linearly progressing. After completing a floor (entering the portal), the player is sent back to Floor 1. When the player dies, they restart the same floor — no login screen, no floor selector.

## Floor Selector (Post-Login)

After login, the player sees a floor selection grid (5×3). Each floor tile shows:
- Floor number (dimmed if locked)
- ✓ for completed floors
- ★ for the current/highest floor
- 🔒 for locked floors

```gdscript
# Game.gd
func _show_floor_selector():
    var fs = load("res://scripts/floor_select_screen.gd").new()
    var unlocked = max(_player_data.get("max_wave", 0), _player_data.get("current_wave", 0))
    fs.unlocked_floors = max(1, unlocked)
    fs.on_floor_selected = _on_floor_selected
    add_child(fs)

func _on_floor_selected(floor: int):
    current_wave = floor - 1  # start_next_wave() increments by 1
    _wire_up_game()
```

**CRITICAL:** `_on_floor_selected` must set `current_wave = floor - 1` (not `= floor`) because `start_next_wave()` increments it. Without this, selecting floor 1 starts floor 2.

`max_wave` is saved alongside the rest of the player data and only increases (never decreases).

## Portal Loops to Floor 1 + Full Heal

```gdscript
func _on_portal_entered():
    _save_progress()
    player.current_hp = player.max_hp  # full heal on floor clear
    current_wave = 0  # will be incremented to 1 by start_next_wave()
    start_next_wave()
```

After clearing any floor, the portal sends the player back to Floor 1 with full HP.

## Death Restarts Current Floor (Scene Reload Approach)

The `restart_from_floor()` function (which tried to reset the arena mid-game) caused chain-reaction coroutine issues — old enemy-spawning `await` loops kept running alongside new ones, producing rapid floor cycling. The robust fix is to **reload the entire scene** and auto-start without showing the login screen:

```gdscript
# Game.gd — class variable
var _auto_start_floor: int = 0

func _ready():
    if _auto_start_floor > 0:
        _do_auto_start()
        return
    _show_login()  # normal first-run flow

func _do_auto_start():
    var floor = _auto_start_floor
    _auto_start_floor = 0
    # Load last used account automatically
    var path = "user://saves/last_account.txt"
    if not FileAccess.file_exists(path):
        _show_login(); return
    var f = FileAccess.open(path, FileAccess.READ)
    var last_user = f.get_as_text().strip_edges() if f else ""
    if last_user == "": _show_login(); return
    # Load saved data and start
    var save_path = "user://saves/" + last_user + ".save"
    f = FileAccess.open(save_path, FileAccess.READ)
    if not f: _show_login(); return
    var data = f.get_var()
    _on_logged_in(last_user, data)
    _auto_start_to_floor(floor)

func _auto_start_to_floor(floor: int):
    player.current_hp = player.max_hp
    current_wave = floor - 1
    _wire_up_game()

func _on_player_died():
    hud.wave_label.text = "☠ DIED ON FLOOR %d" % current_wave
    set_process(false)
    _save_last_account()           # save which account to auto-login
    await get_tree().create_timer(1.5).timeout
    _auto_start_floor = current_wave    # remember which floor
    get_tree().reload_current_scene()   # clean restart
```

### Full Death Flow

1. Player dies → death animation plays (`death_anim_timer`)
2. 1.5s delay for the animation to complete
3. Save last-used username to `user://saves/last_account.txt`
4. Set `_auto_start_floor` to the current floor number
5. `get_tree().reload_current_scene()` — completely resets all game state
6. `_ready()` sees `_auto_start_floor > 0` → skips login and floor selector
7. Loads the last account's save data, gives full HP, starts the same floor

### Why Not `restart_from_floor()`

The mid-game reset approach had a fundamental race condition: `start_wave()` uses `await` to stagger enemy spawns (0.12s between each enemy). If the player died while enemies were spawning, the OLD coroutine kept running alongside the NEW one — producing double enemies and rapid wave completion → portal → next wave → immediate completion → etc.

The scene-reload approach avoids this entirely because:
- All running coroutines are destroyed when the scene unloads
- All enemies, timers, and state are reset
- The `_auto_start_floor` mechanism provides a clean handoff across scene reloads

### Keeping the `spawning` Flag (Defense in Depth)

Even with scene-reload death respawn, the `ArenaManager.start_wave()` method should still use the `spawning` flag for when floors are changed mid-game via the action bar's floor selector button:

```gdscript
var spawning: bool = false

func start_wave(wave_number: int):
    spawning = false  # kill any old coroutine
    await get_tree().process_frame  # let it die
    spawning = true
    for i in range(total_enemies):
        if not spawning: return
        await get_tree().create_timer(0.12).timeout
        spawn_enemy(play_radius)
        enemies_spawned += 1
```

## Floor Button in Action Bar (Bottom-Left)

A persistent "Floor N" button in the bottom-left of the action bar lets the player jump to any unlocked floor at any time. Clicking it opens the same `floor_select_screen.gd` as a popup. When a floor is picked, `restart_from_floor()` is called (the mid-game variant, not the scene-reload approach):

```gdscript
func _on_floor_picked(floor: int):
    var fl = get_node_or_null("FloorLabel")
    if fl: fl.text = "Floor %d" % floor
    var game = get_parent()
    if game and game.has_method("restart_from_floor"):
        game.restart_from_floor(floor)
```

## Save Data Integration

The `max_wave` field is saved in the account file:
```gdscript
"max_wave": max(_player_data.get("max_wave", 0), current_wave),
```

The `last_account.txt` file is written on login AND on death, ensuring the auto-start can always find the user:
```gdscript
func _save_last_account():
    var f = FileAccess.open("user://saves/last_account.txt", FileAccess.WRITE)
    if f: f.store_string(_current_username)
```
