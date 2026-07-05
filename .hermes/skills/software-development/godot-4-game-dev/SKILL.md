---
name: godot-4-game-dev
description: "Build Godot 4 games: scene architecture, procedural graphics, GDScript patterns, UI theming, auto-battler AI, equipment systems."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [godot, game-dev, gdscript, procedural-graphics, auto-battler]
    category: software-development
---

# Godot 4 Game Development

Patterns and reference for building Godot 4 games from scratch using procedural graphics (`_draw()`), self-building scenes, equipment/inventory systems, and auto-battler AI — all without art assets.

## When This Skill Activates

Use this skill when the user:
- Asks to create, modify, or debug a Godot 4 project
- Needs GDScript patterns for game mechanics (combat, inventory, shop, waves)
- Wants procedural visuals using `_draw()` instead of sprites
- Is setting up AnimatedSprite2D with sprite sheet atlases
- Encounters common Godot 4 GDScript errors

## Project Architecture

### Scene Structure (Proper Godot Way)

Build the main scene with ALL nodes in the `.tscn` file — never create them programmatically in `_ready()`:

```
Game.tscn (main scene, set in project.godot)
├── Game (Node2D) — Game.gd (wires references, manages game flow)
│   ├── Camera2D
│   ├── Player (CharacterBody2D) — player.gd
│   ├── ArenaManager (Node) — arena_manager.gd
│   └── HUD (CanvasLayer) — hud.gd
```

Each major component gets its OWN `.tscn` file instanced into the main scene:

```gdscript
# Game.gd uses @onready to reference scene children:
@onready var player = $Player
@onready var arena = $ArenaManager
@onready var hud = $HUD
```

**TSCN format for instanced scenes:**
```
[ext_resource type="PackedScene" path="res://player.tscn" id="2"]
[node name="Player" parent="." instance=ExtResource("2")]
position = Vector2(600, 400)
```

### UI Overlay Architecture

UI elements go in a `CanvasLayer` child so they render above the game world:

```
HUD (CanvasLayer) — hud.gd
├── ColorRect (background panel)
├── ColorRect (HP bar bg)
├── ColorRect (HP bar fill)
├── Label (HP text)
└── Label (wave counter)
```

Shop screens, inventory overlays, and gear selection are also `CanvasLayer` — created at runtime and `queue_free()`'d when dismissed.

## Procedural Graphics with `_draw()`

Without art assets, draw game characters using Godot's CanvasItem drawing:

```gdscript
# player.gd
extends CharacterBody2D

var radius: float = 18.0
var bob_phase: float = 0.0
var flash_timer: float = 0.0
var attack_anim_timer: float = 0.0

func _process(delta):
    bob_phase += delta * 4.0
    attack_anim_timer -= delta
    flash_timer -= delta
    queue_redraw()

func _draw():
    # Idle pulse
    var pulse = radius + sin(bob_phase) * 1.5

    # Hit flash
    var color = Color(0.2, 0.8, 0.2)
    if flash_timer > 0: color = Color(1, 1, 0.8)

    # Body
    draw_circle(Vector2.ZERO, pulse, color)

    # Attack arc (golden slash)
    if attack_anim_timer > 0:
        var p = 1.0 - (attack_anim_timer / 0.15)
        draw_arc(Vector2.ZERO, pulse * (1 + p * 1.5),
            angle - 0.6, angle + 0.6, 12,
            Color(1, 0.9, 0.2, 1 - p), 2 + p * 2)
```

### Animation State Machine

Track animation state with timers and draw different visuals per state:

```gdscript
var state: String = "idle"
var state_timer: float = 0.0

func _process(delta):
    state_timer -= delta
    match state:
        "idle":    # gentle pulse
        "attack":  # weapon arc
        "hit":     # flash white
        "death":   # shrink + fade
```

### AnimatedSprite2D from Sprite Sheets

When sprite assets exist, use `AnimatedSprite2D` with `AtlasTexture` sub-resources:

**In player.tscn:**
```
[node name="AnimatedSprite2D" type="AnimatedSprite2D" parent="."]
sprite_frames = SubResource("SpriteFrames_1")
```

**Set up SpriteFrames with AtlasTextures** (do this in the editor, or see `references/sprite-sheet-setup.md` for programmatic approach).

**Animate via script:**
```gdscript
func _ready():
    sprite_node = get_node_or_null("AnimatedSprite2D")
    if sprite_node:
        use_sprite = true
        sprite_node.centered = true
        sprite_node.play("Idle")  # MUST call play() — autoplay not enough

func _process(delta):
    if use_sprite and sprite_node:
        var wanted = "Idle"
        if attacking: wanted = "Attack1" if randi() % 2 == 0 else "Attack2"
        elif moving: wanted = "Run"
        elif low_hp: wanted = "Fall"

        # Flip sprite to face movement/attack direction
        if velocity.length() > 0.1:
            sprite_node.flip_h = velocity.x < 0
        elif attack_anim_timer > 0:
            sprite_node.flip_h = attack_anim_dir.x < 0

        # Guard with has_animation() — user may not have all animations set up yet
        if wanted != sprite_node.animation and sprite_node.sprite_frames \
                and sprite_node.sprite_frames.has_animation(wanted):
            sprite_node.play(wanted)
```

Key rules:
- ALWAYS call `sprite_node.play("Idle")` in `_ready()` — autoplay in the editor is unreliable
- Use `has_animation()` guard before `play()` — avoids crashes when user hasn't configured every animation yet
- Set `sprite_node.centered = true` in code to ensure proper positioning
- Use `flip_h = velocity.x < 0` to make the character face movement direction
- Only call `play()` when the animation actually changes (compare against `sprite_node.animation`)
- NEVER overwrite user's editor-configured `sprite_frames` with programmatic ones — detect and use what they set up

## GDScript Patterns & Pitfalls

### Common Godot 4 Errors

| Error | Cause | Fix |
|-------|-------|-----|
| `SHADOWED_VARIABLE_BASE_CLASS` | Parameter named `name` shadows `Node.name` | Rename to `char_name` |
| `SHADOWED_GLOBAL_IDENTIFIER` | Parameter named `floor` shadows built-in `floor()` | Rename to `wave_num` |
| `UNUSED_SIGNAL` | Signal declared but never emitted | Remove it |
| `UNUSED_PARAMETER` | Function parameter never used | Prefix with `_`: `_item` |
| `INTEGER_DIVISION` | `i / 5` discards decimal | Use `floori(i / 5.0)` |
| `String * int` not supported | `"─" * 50` in Godot 3 style | Use `"─".repeat(50)` |
| `get_viewport_rect()` removed | Godot 3 API | Use `get_viewport().get_visible_rect()` |
| Invalid operands 'int' and 'Dictionary' | Dictionary value returned unexpected type | Check dict structure, use `.get(key, default)` with `typeof` guard |

### Dictionary Patterns

**Iterate keys safely:**
```gdscript
# BAD: assumes dict values are ints
for r in player_ref.shards:
    shard_sum += player_ref.shards[r]

# GOOD: explicit key list + .get() with type guard
for r in ["Common", "Uncommon", "Rare", "Epic", "Legendary"]:
    var val = player_ref.shards.get(r, 0)
    if typeof(val) == TYPE_INT:
        shard_sum += val
```

**Child iteration with type safety:**
```gdscript
# BAD: calls .is_alive() on any child
for enemy in get_children():
    if not enemy.is_alive(): continue

# GOOD: cast to type first
for child in get_children():
    var enemy = child as Enemy
    if not is_instance_valid(enemy) or not enemy.is_alive():
        continue
```

### Signal Wiring

Connect signals in `_ready()` — never connect in the editor for dynamically-created nodes:

```gdscript
func _ready():
    player.died.connect(_on_player_died)
    arena.wave_completed.connect(_on_wave_completed)
```

### Safe Cleanup

Always use `queue_free()` (never `free()`), and check `is_instance_valid()` before accessing:

```gdscript
if is_instance_valid(some_node):
    some_node.queue_free()
```

## Auto-Battler AI Architecture

### Player AI States

```gdscript
# In _physics_process:
if portal_target:
    # 1. PORTAL MODE — walk to portal
elif surrounded or low_hp:
    # 2. FLEE MODE — calculate escape vector
else:
    # 3. SEEK MODE — move toward nearest enemy
```

### Combat Loop (per frame in arena_manager._process)

```
Find nearest alive enemy within attack_range
  → If in range, call player.do_attack(dir) + enemy.take_damage()
  → Apply life steal from gear

For each alive enemy touching player:
  → If hit_cooldown <= 0, deal damage to player
  → Set hit_cooldown = 0.4s
```

### Enemy AI

```gdscript
# In enemy._physics_process:
var dir = (player_ref.global_position - global_position).normalized()
velocity = dir * speed
move_and_slide()
```

## Equipment & Inventory System

### 5 Equipment Slots
```
head, chest, weapon, accessory, feet
```

### Data Flow
1. Gear generated via `GearItem.generate_random()` with random suffix → slot, prefix → name, rarity roll, stat rolls
2. When picked from shop, item goes to `player.inventory` (Array)
3. When equipped via `player.equip_item(item)`, bonuses are applied to stats, old item goes to inventory
4. When unequipped via `player.unequip_slot(slot)`, bonuses are subtracted, item goes to inventory

### Stat Calculation
Stats are DIRECTLY modified on equip/unequip (not computed properties):
```gdscript
func _apply_gear_bonuses(item):
    for stat in item.bonuses:
        match stat:
            "hp": max_hp += val; current_hp = ceil(max_hp * ratio)
            "atk": attack_damage += val
            "def": defense += val
```

## Currency System

```
Gold:  2 + (wave * 0.5) per kill — used for shop purchases
Shards: 35% drop chance per kill — weighted by rarity
  Common 35% / Uncommon 28% / Rare 20% / Epic 12% / Legendary 5%
```

Shop rarities scale with floor:
- Floors 1-4: All 5 rarities
- Floors 5-9: Uncommon+ (no Common)
- Floors 10-14: Rare+
- Floors 15+: Epic+

## UI Theming (Dark Fantasy / Diablo Style)

Without art assets, use ColorRects and Labels with a cohesive color palette:

```gdscript
var DARK = Color(0.04, 0.035, 0.05)    # Near-black backgrounds
var GOLD = Color(0.55, 0.38, 0.12)     # Gold trim
var BLOOD = Color(0.25, 0.04, 0.03)    # HP bar backgrounds
var TEXT = Color(0.85, 0.8, 0.7)       # Warm off-white text
```

**HP bar:** Blood-red background, fill transitions from red→green based on ratio
**Panels:** Dark semi-transparent rectangles with thin gold border strips
**Decorations:** Unicode characters for separators (═, ─, ◆, ◈, ✦, ⟳)

## Starter Gear (Beginning of Run)

Generate one Common item per slot at game start:
```gdscript
func give_starter_gear():
    for slot in ["head", "chest", "weapon", "accessory", "feet"]:
        var item = GearItem.generate_random()
        while item.slot != slot or item.rarity != "Common":
            item = GearItem.generate_random()
        player.equip_item(item)
```

## Animation Flickering — Root Causes & Fixes

The most common visual bug in auto-battlers is animation spazzing — rapid switching between states. There are FIVE distinct causes:

| Cause | Symptom | Fix |
|-------|---------|-----|
| `randi()` each frame for attack choice | Flickers between Attack1/Attack2 every frame | Pick ONCE per swing via `current_attack_anim` |
| Run↔Idle on brief stops | Run animation constantly restarts | Add 0.25s hysteresis timer |
| Left-right flip from velocity jitter | Character spams direction change | Add 0.2s flip_hysteresis |
| Attack animation interrupted by movement | Run plays between Attack frames | Stop movement via `attack_lock` during entire cooldown |
| Idle plays during cooldown | Attack→Idle→Attack flicker | Hold current animation while `attack_lock > 0` |

See `references/animated-sprite-patterns.md` for code for each fix.

## Death & Respawn Loop

When the player dies, play the death animation, then reload the scene and auto-start from the same floor — skipping the login screen.

### Auto-Start File Flag

Since instance variables are lost on scene reload, persist the target floor to a file:

```gdscript
# On death — save the floor before reloading
func _on_player_died():
    _save_last_account()
    _save_auto_start_floor(current_wave)
    var tree = get_tree()
    await tree.create_timer(1.5).timeout
    tree.reload_current_scene()

func _save_auto_start_floor(floor: int):
    var f = FileAccess.open("user://saves/auto_start_floor.txt", FileAccess.WRITE)
    if f: f.store_string(str(floor))

# In _ready() — detect and use the flag
func _ready():
    var saved_floor = _load_auto_start_floor()
    if saved_floor > 0:
        _do_auto_start(saved_floor)
        return

func _load_auto_start_floor() -> int:
    var path = "user://saves/auto_start_floor.txt"
    if not FileAccess.file_exists(path): return 0
    var f = FileAccess.open(path, FileAccess.READ)
    var val = f.get_as_text().strip_edges().to_int()
    DirAccess.remove_absolute(path)  # one-shot
    return max(0, val)
```

### Auto-Load Last Account

Also persist the last logged-in username to `user://saves/last_account.txt`, read it on scene reload to bypass the login screen:

```gdscript
func _do_auto_start(floor: int):
    var last_user = _load_last_account()
    if last_user == "": _show_login(); return
    var data = _load_account_data(last_user)
    if data.is_empty(): _show_login(); return
    _on_logged_in(last_user, data)
    player.current_hp = player.max_hp
    current_wave = floor - 1
    _wire_up_game()
```

### Full HP Triggers

Heal the player to full HP at THREE points:
- On floor start (in `_wire_up_game` / `_auto_start_to_floor`)
- On portal entry (after clearing a floor)
- On death respawn (in `_do_auto_start`)

## Floor Selector UI

A grid-based floor picker shown after login. Players select any previously-unlocked floor to start from.

### Grid Layout

```gdscript
# floor_select_screen.gd — 5 columns × 3 rows (floors 1-15)
var cols = 5
var bw = 60  # button width
var bh = 50  # button height
var gap = 8

# Visual states per floor:
#   Locked (floor > unlocked): dim, 🔒 icon
#   Completed (floor < unlocked): ✓ icon
#   Current (floor == unlocked): ★ icon, gold border
#   Selected (clicked): gold highlight background
```

### Storage

Track highest floor reached in save data:
```gdscript
"max_wave": max(saved_max_wave, current_wave)
```

Show floors 1 through `max_wave` as unlocked in the selector.

### Action Bar Integration

Add a "Floor N" button to the bottom-left of the action bar. Clicking it opens the full floor picker overlay. On floor selection:
1. Save current progress
2. Clear all enemies from arena
3. Heal player
4. Set `current_wave = floor - 1` (offset by `start_next_wave()`'s increment)
5. Call `start_next_wave()` to begin from the chosen floor

## CanvasLayer Anchor Gotcha

For UI elements anchored to the RIGHT edge, you MUST set BOTH `anchor_left = 1.0` AND `anchor_right = 1.0`. Setting only `anchor_right = 1.0` while `anchor_left` defaults to 0.0 causes the element to stretch across the ENTIRE screen width:

```gdscript
# BAD — stretches across screen
var panel = ColorRect.new()
panel.anchor_right = 1.0  # anchor_left still 0.0!
panel.offset_left = -85
panel.offset_right = -8

# GOOD — stays on the right side
var panel = ColorRect.new()
panel.anchor_left = 1.0   # ← must also set this
panel.anchor_right = 1.0
panel.offset_left = -85
panel.offset_right = -8
```

### Three-Zone HUD Layout

```gdscript
# LEFT PANEL (anchored top-left)
var lbg = ColorRect.new()
lbg.anchor_left = 0.0; lbg.anchor_top = 0.0
lbg.offset_left = 8; lbg.offset_right = 280  # 272px wide

# CENTER (anchored center)
var wave = Label.new()
wave.anchor_left = 0.5
wave.offset_left = -80; wave.offset_right = 80  # 160px wide

# RIGHT PANEL (anchored top-right)
var rbg = ColorRect.new()
rbg.anchor_left = 1.0; rbg.anchor_right = 1.0  # BOTH set to 1.0!
rbg.offset_left = -85; rbg.offset_right = -8    # 77px wide
```

## Portal Spawning

Clamp portal position to stay within arena bounds:

```gdscript
func spawn_portal():
    var portal = Portal.new()
    var pos = player.global_position + Vector2(120, 0)
    pos.x = clampf(pos.x, player.ARENA_LEFT + 40, player.ARENA_RIGHT - 40)
    pos.y = clampf(pos.y, player.ARENA_TOP + 40, player.ARENA_BOTTOM - 40)
    portal.global_position = pos
    add_child(portal)
```

## Coroutine Cancellation Pattern

GDScript `await` coroutines cannot be forcibly cancelled. Use a flag the coroutine checks after each await point:

```gdscript
var spawning: bool = false

func start_wave(wave_number: int):
    # Cancel any previous spawning coroutine
    spawning = false
    await get_tree().process_frame
    spawning = true

    for i in range(total_enemies):
        if not spawning:  # previous coroutine was cancelled
            return
        await get_tree().create_timer(0.12).timeout
        spawn_enemy(...)
```

## Enemy Rebalance After Attack Speed Changes

When `attack_cooldown` changes from 0.35s → 1.1s (3x slower), adjust enemy stats proportionally:

| Property | Before | After | Ratio |
|----------|--------|-------|-------|
| Enemy HP | 20-49 | 8-23 | ~0.45× |
| Enemy DMG | 3-7 | 2-5 | ~0.7× |
| Wave size | 3+(w×2) | 2+(w×1) | ~0.5× |
| XP reward | 3 + HP/10 | 2 + HP/8 | matched |

## Collision Shape Trade-off

Adding `CollisionShape2D` to `CharacterBody2D` entities prevents overlap BUT causes velocity jitter from physics push — which triggers the flip_h flicker. Three approaches:

1. **No shapes**: Simple distance-based contact damage, entities pass through
2. **Shapes + flip hysteresis**: Physics pushes, but direction changes have a 0.2s delay
3. **Shapes + attack lock**: Stop movement during attack cycles to prevent push jitter during combat

See `references/collision-and-zorder-patterns.md` for all three.

## Local Account Save/Load System

For single-player games that need profile-based progression without a server:

### Login Screen
Create `login_screen.gd` as a `CanvasLayer` overlay with:
- Username + Password `LineEdit` fields
- Login/Register toggle
- Save files at `user://saves/<username>.save` using `FileAccess.store_var()`

### Auto-Save on Floor Transitions
```gdscript
func _save_progress():
    if _current_username == "": return
    var path = "user://saves/" + _current_username + ".save"
    var file = FileAccess.open(path, FileAccess.WRITE)
    var data = {
        "password": "...",
        "gold": player.gold,
        "shards": player.shards.duplicate(),
        "level": player.level,
        "xp": player.xp,
        "current_wave": current_wave,
        "equipment": {slot: {slot, rarity, name, bonuses} for each slot},
        "inventory": [{slot, rarity, name, bonuses} for each item],
    }
    file.store_var(data)
```

### Auto-Load on Login
Rebuild `GearItem` objects from saved dicts:
```gdscript
var item = GearItem.new()
item.slot = data.slot
item.rarity = data.rarity
item.item_name = data.name
item.color = GearItem.RARITY_COLORS.get(data.rarity, Color.WHITE)
if data.has("bonuses"):
    item.bonuses = data.bonuses.duplicate()
```

## Pitfalls

- **AnimatedSprite2D detection:** If an `AnimatedSprite2D` child exists, `_draw()` is skipped. Always keep a fallback draw in `_draw()` so the player is visible even if sprites fail to load.
- **`@onready` timing:** `@onready` vars resolve BEFORE `_ready()`, but AFTER the node enters the tree. Children inherit the parent's `_ready()` order (children first).
- **Autoplay vs `play()`:** `autoplay` in the scene file starts the animation automatically, but calling `sprite_node.play("X")` in `_ready()` restarts it. Set autoplay OR call play() — not both.
- **Shards dictionary shape:** Ensure shards is FLAT (`{rarity: count}`) not nested (`{rarity: {tier: count}}`). Nested structure causes `int + Dictionary` errors when other code treats it as flat.
- **`as Enemy` cast:** Always cast `children as Enemy` before calling enemy methods — prevents crashes from unexpected node types in the hierarchy.
- **`play()` spam:** Don't call `sprite_node.play()` every frame — compare against `sprite_node.animation` first, only call `play()` when the desired animation changes.
- **Scene file overwrites:** Writing a `.tscn` file with `write_file` OVERWRITES any editor changes. Always coordinate with the user before overwriting scenes they've edited.
- **TileMapLayer renders on top:** A `TileMapLayer` child of a sibling `Node` renders ON TOP of other siblings by default. If entities (player, enemies) appear behind the tilemap, set `z_index = 1` on the entity node in `_ready()` to push it above the tile layer.
- **Collision shapes prevent AI spazzing:** `CharacterBody2D` nodes without `CollisionShape2D` children overlap completely. This causes auto-battler AI to rapidly flip between flee/seek as distance calculations jitter. Add circular collision shapes via code:
  ```gdscript
  func _ready():
      var shape = CollisionShape2D.new()
      var circle = CircleShape2D.new()
      circle.radius = radius
      shape.shape = circle
      add_child(shape)
  ```
