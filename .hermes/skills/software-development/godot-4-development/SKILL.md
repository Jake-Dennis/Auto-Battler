---
name: godot-4-development
description: "Godot 4 game development: scenes, scripts, no-asset visuals, autobattler AI, equipment systems"
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [godot, game-dev, gdscript, tscn, autobattler]
    related_skills: [plan, simplify-code]
---

# Godot 4 Game Development

Engine-specific techniques for building Godot 4 games programmatically, with
heavy focus on no-asset visual prototypes.

**Core principle:** `.tscn` files and `.gd` scripts are both plain text that
`write_file` can create directly. You do not need the Godot editor GUI to build
a working scene hierarchy.

## TSCN Scene File Format

Godot 4 scenes are plain text (`.tscn`). Every node, script reference, and
property is text-serializable.

### Minimal Scene Structure

```gdscript
[gd_scene load_steps=N format=3]

[ext_resource type="Script" path="res://scripts/MyScript.gd" id="1"]

[node name="Root" type="Node2D"]
script = ExtResource("1")
```

- `load_steps` = number of ext_resources + 1 (the scene itself)
- `ExtResource("1")` references ext_resource id="1" by string ID
- Node `parent="."` means child of root. Use `parent="ParentName"` for deeper nesting
- Set exported properties under the node definition

### Instancing Child Scenes

For reusable components, create separate `.tscn` files and instance them:

```gdscript
[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/Game.gd" id="1"]
[ext_resource type="PackedScene" path="res://player.tscn" id="2"]
[ext_resource type="PackedScene" path="res://hud.tscn" id="3"]

[node name="Game" type="Node2D"]
script = ExtResource("1")

[node name="Player" parent="." instance=ExtResource("2")]
position = Vector2(600, 400)  # Override position from instanced scene

[node name="HUD" parent="." instance=ExtResource("3")]
```

### Standalone Component Scene

```gdscript
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/player.gd" id="1"]

[node name="Player" type="CharacterBody2D"]
script = ExtResource("1")
max_hp = 100
attack_damage = 15
defense = 5
```

Double-clickable in the editor — opens as its own editable scene.

### AnimatedSprite2D (Code-Based Setup)

When sprite assets exist but you need to build `SpriteFrames` programmatically
(rather than in the editor), load sprite sheets and create `AtlasTexture` slices:

```gdscript
func setup_animations(sprite_node: AnimatedSprite2D):
    var sf = SpriteFrames.new()
    var anims = {
        "Idle":     ["Idle.png", 11, 11.0],
        "Run":      ["Run.png", 8, 8.0],
        "Attack1":  ["Attack1.png", 7, 7.0],
    }
    var base = "res://assets/Hero Knight/Sprites/"
    var fw = 180  # Frame width
    var fh = 180  # Frame height

    for name in anims:
        var d = anims[name]
        sf.add_animation(name)
        var tex = load(base + d[0])
        if not tex:
            continue
        sf.set_animation_speed(name, d[2])
        sf.set_animation_loop(name, name == "Idle" or name == "Run")
        for i in range(d[1]):  # Frame count
            var at = AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(i * fw, 0, fw, fh)
            sf.add_frame(name, at)

    sprite_node.sprite_frames = sf
    sprite_node.play("Idle")
```

**OR** let the user set up frames in the editor — just detect the node and call
`play()` in `_ready()`:

```gdscript
sprite_node = get_node_or_null("AnimatedSprite2D")
if sprite_node:
    use_sprite = true
    sprite_node.centered = true
    sprite_node.play("Idle")
```

## Animation State Machine (Anti-Flicker)

Rapid state changes (Run → Attack → Idle → Attack) causes visible flickering.
Use **priority order + hysteresis** to smooth transitions:

```gdscript
# In _process():
if use_sprite and sprite_node:
    # 1) Pick desired animation by priority
    var wanted = "Idle"
    if death_anim_timer > 0:
        wanted = "Death"
    elif flash_timer > 0:
        wanted = "Take Hit"
    elif attack_anim_timer > 0:
        wanted = current_attack_anim  # Pre-picked, not randi() every frame!
    elif attack_lock > 0:
        wanted = sprite_node.animation  # Hold current during cooldown
    elif velocity.length() > 0.1:
        wanted = "Run"

    # 2) Flip sprite with hysteresis (don't flicker on velocity jitter)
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

    # 3) Hysteresis: don't flicker Run↔Idle on brief stops
    if wanted == "Idle" and sprite_node.animation == "Run":
        anim_hysteresis += delta
        if anim_hysteresis < 0.25:
            wanted = "Run"
    else:
        anim_hysteresis = 0.0

    # 4) Only play if animation actually changed AND exists
    if wanted != sprite_node.animation and \
       sprite_node.sprite_frames and \
       sprite_node.sprite_frames.has_animation(wanted):
        sprite_node.play(wanted)
```

### Key anti-flicker rules:
- Pick attack animation **once per swing** (`current_attack_anim`), not `randi()` every frame
- Hold current animation during cooldown (`attack_lock > 0`)
- Add `anim_hysteresis` timer — stay in Run for 0.25s after stopping
- Add `flip_hysteresis` timer — wait 0.2s before flipping direction
- Use `has_animation()` guard so missing animations don't crash
- **Stop movement during attack** (`attack_lock`) so Run/Attack don't compete

## CanvasLayer HUD Layout (Anchor-Based)

For UI that scales across resolutions, anchor Controls to screen edges rather
than using absolute positions:

```gdscript
# Left panel (anchored top-left)
var panel = ColorRect.new()
panel.color = Color(0.06, 0.05, 0.07, 0.85)
panel.anchor_left = 0.0; panel.anchor_top = 0.0
panel.offset_left = 8; panel.offset_top = 8
panel.offset_right = 288; panel.offset_bottom = 78
add_child(panel)

# Right panel (anchored top-right)
var rpanel = ColorRect.new()
rpanel.anchor_right = 1.0; rpanel.anchor_top = 0.0
rpanel.offset_left = -85; rpanel.offset_top = 8
rpanel.offset_right = -8; rpanel.offset_bottom = 78
add_child(rpanel)

# Center text (anchored horizontal center)
var label = Label.new()
label.anchor_left = 0.5; label.anchor_top = 0.0
label.offset_left = -80; label.offset_top = 12
label.offset_right = 80; label.offset_bottom = 34
label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
add_child(label)
```

### Negative offsets = anchored to right/bottom edge
- `offset_left = -85` with `anchor_right = 1.0` → 85px from right edge
- `offset_right = -8` with `anchor_right = 1.0` → 8px inset from right edge

## Z-Index for Rendering Layers

When a `TileMapLayer` (or any child node) renders on top of entities:

```gdscript
# In player _ready():
z_index = 1  # Renders above z_index=0 (TileMapLayer default)
```

**Entities without CollisionShape2D** (distance-based contact):
- `move_and_slide()` still works — it just won't push other bodies
- Use distance checks for damage: `pos.distance_to(enemy.pos) < radius + enemy.radius`
- No pushing = no velocity jitter = smoother animations

## Local Save/Load (Multi-Account)

Save player progress to local files per account:

```gdscript
func save_progress(username: String, data: Dictionary):
    var path = "user://saves/" + username + ".save"
    var dir = DirAccess.open("user://")
    if dir: dir.make_dir("saves")
    var file = FileAccess.open(path, FileAccess.WRITE)
    if file: file.store_var(data)

func load_progress(username: String) -> Dictionary:
    var path = "user://saves/" + username + ".save"
    if not FileAccess.file_exists(path):
        return {}
    var file = FileAccess.open(path, FileAccess.READ)
    return file.get_var() if file else {}
```

`store_var()` / `get_var()` uses Godot's built-in serialization — supports
nested Dictionaries, Arrays, and basic types.

# GDScript Pitfalls (Godot 4 ONLY)

These are Godot 4 breakages from Godot 3 that cause runtime errors:

| Wrong (Godot 3) | Right (Godot 4) | Error message |
|-----------------|-----------------|---------------|
| `get_viewport_rect().size` | `get_viewport().get_visible_rect().size` | "Function not found" |
| `"text" * 5` | `"text".repeat(5)` | "Invalid operands to operator *" |
| `const LIST = SOME_DICT.keys()` | `const LIST = ["literal", "values"]` | "Assigned value for constant isn't a constant expression" |
| `name` as function parameter | `char_name` or any non-builtin name | "Shadowing property in base class Node" |
| `i / 5` (integer division) | `floori(i / 5.0)` | "Integer division. Decimal part discarded" |
| `current_hp = max_hp` inside setter | Same line works (backing field, not recursive) | — |
| `rect.position` / `rect.size` | `position` / `size` directly on Control | "Invalid property" |

### Warnings That Aren't Errors (but should be fixed)

- `UNUSED_SIGNAL` — signal declared but never emitted. Remove the signal line.
- `UNUSED_PARAMETER` — prefix unused param with `_` (e.g. `_item` instead of `item`)
- `SHADOWED_VARIABLE_BASE_CLASS` — rename variable, typically `name` → `char_name`
- `INTEGER_DIVISION` — use `floori(x / y.f)` for explicit float-then-floor

## Node Hierarchy Best Practices

### 2D Game With UI Overlay

```
Game (Node2D)           ← Root scene
├── Camera2D            ← Viewport camera
├── [GameWorld]         ← CharacterBody2D, Area2D, etc.
└── CanvasLayer         ← UI overlay (renders on top of world)
    └── HUD (Control)   ← Labels, ColorRects, health bars
```

### Autobattler (No Player Input)

Components are siblings in the scene tree. Game.gd wires cross-references:

```gdscript
# Game.gd
@onready var player = $Player
@onready var arena = $ArenaManager
@onready var hud = $HUD

func _ready():
    player.arena_ref = arena    # Cross-reference for enemy targeting
    arena.player = player       # So arena manager can spawn enemies near player
    hud.player_ref = player     # So HUD can read player HP/level
    player.died.connect(_on_player_died)
```

### Programmatic Node Creation (When Scene File Isn't Enough)

Use `@onready` for scene-tree children. Use `load()` + `.new()` for runtime-only
nodes (portals, gear selection overlays, enemies):

```gdscript
# Scene tree child (exists in .tscn)
@onready var player = $Player

# Runtime-only (created in _ready)
var portal = load("res://scripts/portal.gd").new()
portal.global_position = player.global_position + Vector2(120, 0)
add_child(portal)
```

**The `@export` annotation on dynamically-loaded scripts is just a type hint.**
You must assign values in code after `.new()`.

## No-Asset Visuals (Drawing Without Sprites)

Use `_draw()` on Node2D-derived nodes for circle-based characters:

```gdscript
extends CharacterBody2D

var radius: float = 18.0
var flash_timer: float = 0.0

func _process(delta):
    flash_timer -= delta
    queue_redraw()    # Triggers _draw() next frame

func _draw():
    var color = Color(0.2, 0.8, 0.2)  # Green = player
    if flash_timer > 0:
        color = Color.WHITE           # Flash white when hit

    # Body
    draw_circle(Vector2.ZERO, radius, color)
    # Inner highlight
    draw_circle(Vector2.ZERO, radius * 0.5, Color(0.4, 1.0, 0.4))
    # Eyes (direction indicator)
    draw_circle(Vector2(-5, -5), 4, Color.WHITE)
    draw_circle(Vector2(5, -5), 4, Color.WHITE)
    draw_circle(Vector2(-5, -5), 2, Color.BLACK)
    draw_circle(Vector2(5, -5), 2, Color.BLACK)
```

### Portal Effect (Animated)
```gdscript
func _draw():
    var glow = radius + sin(pulse) * 6.0
    draw_circle(Vector2.ZERO, glow, Color(0.3, 0.1, 0.7, 0.3))  # Outer glow
    draw_circle(Vector2.ZERO, radius, Color(0.5, 0.15, 0.85))    # Body
    draw_circle(Vector2.ZERO, radius * 0.35, Color(1.0, 0.8, 1.0))  # Core
    # Swirl rays (rotating)
    for i in range(8):
        var angle = (i * TAU / 8) + pulse * 0.7
        # draw_colored_polygon for triangular rays
```

## Autobattler AI Patterns

### Auto-Seek Nearest Enemy
```gdscript
func _physics_process(_delta):
    var enemies = get_alive_enemies_in_range(600.0)
    if enemies.size() == 0:
        velocity = Vector2.ZERO
        move_and_slide()
        return

    # Find nearest
    var nearest: Node = null
    var nearest_d = INF
    for e in enemies:
        var d = global_position.distance_to(e.global_position)
        if d < nearest_d:
            nearest_d = d
            nearest = e

    velocity = (nearest.global_position - global_position).normalized() * speed
    move_and_slide()
```

### Flee When Surrounded
```gdscript
# Calculate flee vector from nearby enemies
var flee = Vector2.ZERO
var close_count = 0
for e in enemies:
    var d = global_position.distance_to(e.global_position)
    if d < flee_distance:
        var away = (global_position - e.global_position).normalized()
        flee += away * (1.0 - d / flee_distance)
        close_count += 1

if close_count >= 2 or (close_count == 1 and current_hp < max_hp * 0.3):
    move_dir = flee.normalized()  # Run away
else:
    move_dir = toward_nearest_enemy  # Attack
```

### Auto-Attack on Cooldown
```gdscript
# In arena_manager._process():
if player.can_attack():
    var nearest = find_nearest_enemy()
    if nearest and nearest.is_alive():
        if player.global_position.distance_to(nearest.global_position) <= player.attack_range:
            player.do_attack()
            nearest.take_damage(player.attack_damage)
```

### Portal Seeking (Wave Clear → Next Floor)
```gdscript
# In player._physics_process (checked BEFORE combat AI):
if is_instance_valid(portal_target) and portal_target.active:
    var dist = global_position.distance_to(portal_target.global_position)
    if dist < portal_target.radius + radius:
        portal_target.active = false
        emit_signal("portal_entered")
        portal_target = null
        return
    velocity = (portal_target.global_position - global_position).normalized() * speed
    move_and_slide()
    return
```

## Equipment & Inventory System

### Gear Item Data Class
```gdscript
class_name GearItem
var item_name: String
var rarity: String        # Common / Magic / Rare / Epic
var slot: String          # head / chest / weapon / accessory / feet
var bonuses: Dictionary   # {"hp": 25, "atk": 5, "def": 3}
```

### Equipment Slots (stored in Player)
```gdscript
var equipped_slots: Dictionary = {
    "head": null, "chest": null, "weapon": null,
    "accessory": null, "feet": null
}
var inventory: Array[GearItem] = []  # Backpack
```

### Equip (Swaps with slot occupant)
```gdscript
func equip_item(item: GearItem) -> GearItem:
    var slot = item.slot
    var old = equipped_slots.get(slot, null)
    if old != null: _remove_gear_bonuses(old)
    equipped_slots[slot] = item
    _apply_gear_bonuses(item)
    if item in inventory: inventory.erase(item)
    if old != null: inventory.append(old)
    return old
```

### Stat Application (HP heals proportionally)
```gdscript
func _apply_gear_bonuses(item: GearItem):
    for stat in item.bonuses:
        var val = item.bonuses[stat]
        match stat:
            "hp":
                var ratio = float(current_hp) / float(max_hp) if max_hp > 0 else 1.0
                max_hp += val
                current_hp = ceil(max_hp * ratio)
            "atk": attack_damage += val
            "def": defense += val
```

## Gear Generation (Weights + Ranges)

```gdscript
const RARITY_WEIGHTS = {"Common": 50, "Magic": 30, "Rare": 15, "Epic": 5}

const BONUS_RANGES = {
    "Common": { "hp": [8, 20], "atk": [1, 3], "def": [1, 2] },
    "Epic":   { "hp": [60, 120], "atk": [8, 16], "def": [6, 12] },
}

static func roll_rarity() -> String:
    var total = 50 + 30 + 15 + 5  # Sum of weights
    var roll = randi() % total
    var accumulated = 0
    for r in RARITY_WEIGHTS.keys():
        accumulated += RARITY_WEIGHTS[r]
        if roll < accumulated:
            return r
    return "Common"
```

## Common Node Conversions

| Godot 3 | Godot 4 |
|---------|---------|
| `ALIGN_CENTER` | `HORIZONTAL_ALIGNMENT_CENTER` |
| `add_color_override("font_color", ...)` | `add_theme_color_override("font_color", ...)` |
| `add_font_size_override(...)` | `add_theme_font_size_override(...)` |
| `Input.is_key_pressed(KEY_D)` | Same |

## References

- `references/godot4-pitfalls.md` — Full list of GDScript 3→4 migration issues
- `references/tscn-format-reference.md` — TSCN syntax reference
