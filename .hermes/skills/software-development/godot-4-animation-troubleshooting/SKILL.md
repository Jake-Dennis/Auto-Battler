---
title: "Godot 4 Animation Troubleshooting"
description: "Fix animation flickering, spazzing, and state-transition issues in Godot 4 AnimatedSprite2D"
category: software-development
name: godot-4-animation-troubleshooting
---

# Godot 4 Animation Troubleshooting

Fix common animation issues when using `AnimatedSprite2D` in Godot 4 autobattlers / action games.

## Detecting the Sprite Node

Always guard against missing or incomplete sprite setups:

```gdscript
var use_sprite: bool = false
var sprite_node: AnimatedSprite2D = null

func _ready():
    sprite_node = get_node_or_null("AnimatedSprite2D")
    if sprite_node:
        use_sprite = true
        sprite_node.centered = true
```

## Safe Animation Switching

Always check `has_animation()` before playing to avoid crashes:

```gdscript
if wanted != sprite_node.animation and sprite_node.sprite_frames and sprite_node.sprite_frames.has_animation(wanted):
    sprite_node.play(wanted)
```

## Fixing Flickering (Animation Spazzing)

Three common causes and fixes:

### 1. Attack Animation Restarting Mid-Play

**Cause:** `attack_cooldown < attack_anim_timer` — the animation restarts before finishing.

**Fix:** Make cooldown longer than the animation window:

```gdscript
var attack_cooldown: float = 0.7
var attack_anim_timer: float = 0.5  # shorter than cooldown

func do_attack(dir):
    attack_timer = attack_cooldown
    attack_anim_timer = 0.5
```

### 2. Run ↔ Attack Flickering (Movement During Combat)

**Cause:** Player moves during the brief gap between attack animation ending and next cooldown expiring.

**Fix A — Lock movement for the full attack cycle:**

```gdscript
var attack_lock: float = 0.0

func _process(delta):
    attack_lock = max(0.0, attack_lock - delta)

func _physics_process(_delta):
    if attack_lock > 0:
        velocity = Vector2.ZERO
        move_and_slide()
        return

func do_attack(dir):
    attack_timer = attack_cooldown
    attack_anim_timer = 0.5
    attack_lock = attack_cooldown + 0.1  # covers full cycle
```

**Fix B — Hold animation during cooldown (no Attack→Idle→Attack cycle):**

```gdscript
# In _process() animation state machine:
elif attack_lock > 0:
    wanted = sprite_node.animation  # keep current frame, don't switch to Idle
```

**Fix C — Pick attack animation ONCE per swing, not every frame:**

Do NOT use `randi()` in `_process()` to pick Attack1 vs Attack2 — it evaluates every frame and flickers between them. Pick once in `do_attack()`:

```gdscript
var current_attack_anim: String = "Attack1"

func do_attack(dir: Vector2 = Vector2.RIGHT):
    ...
    current_attack_anim = "Attack1" if randi() % 2 == 0 else "Attack2"  # ← picked ONCE

# In _process():
elif attack_anim_timer > 0:
    wanted = current_attack_anim  # ← stable for the whole swing
```

### 3. Run ↔ Idle Flickering (Brief Stops)

**Cause:** Velocity drops to zero briefly between actions, causing instant animation switch.

**Fix:** Add animation hysteresis — stay in Run for 0.25s after stopping:

```gdscript
var anim_hysteresis: float = 0.0

if wanted == "Idle" and sprite_node.animation == "Run":
    anim_hysteresis += delta
    if anim_hysteresis < 0.25:
        wanted = "Run"  # keep running briefly
else:
    anim_hysteresis = 0.0
```

### 4. Left-Right Flip Flickering

**Cause:** Velocity.x oscillates when surrounded by enemies, flipping the sprite rapidly.

**Fix:** Add flip hysteresis — wait 0.2s before changing direction:

```gdscript
var flip_hysteresis: float = 0.0

var wanted_flip = sprite_node.flip_h
if velocity.length() > 0.1:
    wanted_flip = velocity.x < 0
if wanted_flip != sprite_node.flip_h:
    flip_hysteresis += delta
    if flip_hysteresis >= 0.2:
        sprite_node.flip_h = wanted_flip
        flip_hysteresis = 0.0
else:
    flip_hysteresis = 0.0
```

## Death Animation + Floor Restart Flow

When the player dies, play the Death animation, then restart from the current floor.

### Option A: In-Place Restart (simpler, risk of coroutine chain-reactions)

```gdscript
func _on_player_died():
    hud.wave_label.text = "☠ DIED ON FLOOR %d" % current_wave
    set_process(false)
    await get_tree().create_timer(1.5).timeout
    restart_from_floor(current_wave)

func restart_from_floor(floor: int):
    _save_progress()
    for child in arena.get_children():
        if child is Enemy: child.queue_free()
    player.current_hp = player.max_hp
    current_wave = floor - 1
    start_next_wave()
```

### Option B: Scene Reload + Auto-Start (cleaner, no coroutine issues)

Write the restart floor to a file, reload the scene, and pick it up in `_ready()`:

```gdscript
# On death:
func _on_player_died():
    hud.wave_label.text = "☠ DIED ON FLOOR %d" % current_wave
    _save_last_account()
    _save_auto_start_floor(current_wave)
    var tree = get_tree()
    await tree.create_timer(1.5).timeout
    if not is_instance_valid(self) or not is_inside_tree(): return
    tree.reload_current_scene()

func _save_auto_start_floor(floor: int):
    var f = FileAccess.open("user://saves/auto_start_floor.txt", FileAccess.WRITE)
    if f: f.store_string(str(floor))

func _save_last_account():
    var f = FileAccess.open("user://saves/last_account.txt", FileAccess.WRITE)
    if f: f.store_string(_current_username)

# On scene reload:
func _ready():
    var saved_floor = _load_auto_start_floor()
    if saved_floor > 0:
        _auto_restart(saved_floor)
        return
    _show_login()

func _load_auto_start_floor() -> int:
    var path = "user://saves/auto_start_floor.txt"
    if not FileAccess.file_exists(path): return 0
    var f = FileAccess.open(path, FileAccess.READ)
    var val = f.get_as_text().strip_edges().to_int() if f else 0
    DirAccess.remove_absolute(path)
    return max(0, val)

func _auto_restart(floor: int):
    var last_user = _load_last_account()
    if last_user != "":
        var data = _load_save_data(last_user)
        if data: _on_logged_in(last_user, data)
    player.current_hp = player.max_hp
    current_wave = floor - 1
    start_next_wave()
```

The reload approach avoids GDScript coroutine chain-reactions (old `await` loops keep running during in-place restart). The auto-start floor file acts as a one-shot "respawn token" consumed on next `_ready()`.

## Take Hit Animation Causing Flicker

The `Take Hit` animation (triggered by `flash_timer > 0`) has HIGH priority in the animation state machine, so it interrupts attack/move animations every time the player takes damage. This causes visible flicker during combat when enemies hit frequently.

**Fixes:**
- **Disable**: Remove the `Take Hit` condition from `_process()` animation switching. Damage still shows via `modulate` flash on the sprite without changing animations.
- **Or extend**: Increase `flash_timer` to match the enemy's attack cooldown (0.4s) so the animation doesn't snap back instantly.

## Collision Shapes Cause Animation Flicker

Adding `CircleShape2D` collision shapes to `CharacterBody2D` nodes causes enemies to physically push each other and the player around. This velocity jitter triggers `flip_h` flickering and Run/Idle animation stutter.

**Fix:** Remove collision shapes. Contact damage via distance checks works fine without physics collisions:
```gdscript
if global_position.distance_to(enemy.global_position) < radius + enemy.radius + 5.0:
```
`move_and_slide()` still works without a CollisionShape2D — it just won't resolve overlaps, which is fine for distance-based hit detection.

## autoplay vs play() Duality

If the user sets `autoplay = "Idle"` on the `AnimatedSprite2D` in the editor, calling `sprite_node.play("Idle")` in `_ready()` restarts the animation from frame 0 redundantly. Either approach alone is sufficient:
- **Editor approach**: Set `autoplay = "Idle"` on the node — no `play()` needed in code
- **Code approach**: No `autoplay` set — call `sprite_node.play("Idle")` in `_ready()`

When both are present, the code's `play()` restarts the editor's autoplay from frame 0. Neither is wrong, but users may see the animation reset on startup if both are active.

## Floor Selector Integration (Action Bar)

Add a floor selector button to the bottom-left of the action bar. Clicking it opens the floor picker grid:

```gdscript
# In action_bar _ready():
var floor_btn = ColorRect.new()
floor_btn.position = Vector2(8, bar_y + 8)
floor_btn.size = Vector2(80, 34)
floor_btn_rect = Rect2(8, bar_y + 8, 80, 34)

# In _input():
if floor_btn_rect.has_point(pos):
    _toggle_floor_picker()

# Floor picker reuses floor_select_screen.gd
func _toggle_floor_picker():
    var picker = load("res://scripts/floor_select_screen.gd").new()
    picker.name = "FloorPicker"
    picker.on_floor_selected = _on_floor_picked
    picker.unlocked_floors = 15
    add_child(picker)
```

## Hiding Circle When Using Sprite

```gdscript
func _draw():
    if use_sprite:
        return  # AnimatedSprite2D child handles visuals
```

## Z-Index for Sprite Visibility

If the player is behind a TileMapLayer:

```gdscript
func _ready():
    z_index = 1  # render above tilemap layer (z_index=0)
```

## Pitfalls

- **Do NOT overwrite .tscn files** when the user has configured AnimatedSprite2D/sprite frames in the editor — only modify .gd scripts.
- **AnimatedSprite2D without collision shapes** won't detect physics collisions, but `_draw()` circles still render fine.
- **Mobile renderer** (`rendering_method="mobile"` in project.godot) can affect sprite rendering — try `gl_compatibility` if sprites don't show.
- **`.uid` files** missing for texture assets can break editor-configured sprite frames — reimport assets to regenerate them.
- **`autoplay`** on AnimatedSprite2D doesn't always start — call `sprite_node.play("Idle")` explicitly in `_ready()`.
