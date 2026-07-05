---
name: godot-project-setup
description: "Build and structure Godot 4 projects — .tscn scene files, GDScript patterns, node wiring, no-asset prototyping"
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [windows, linux, macos]
metadata:
  hermes:
    tags: [godot, gamedev, gdscript, scenes, prototyping]
    category: software-development
    related_skills: []
---

# Godot Project Setup

Build Godot 4 projects with proper scene-node architecture, GDScript patterns, and no-asset visual prototyping using `_draw()` circles and `ColorRect` UI elements.

## Core Principles

### Scene-First Architecture
- Create `.tscn` files for every major component (Player, HUD, managers)
- Instance scenes in the main scene via `instance=ExtResource("N")`
- Store `.gd` scripts in `scripts/` folder
- Main scene set via `run/main_scene="res://Game.tscn"` in `project.godot`
- Use `@onready var node = $NodeName` to reference scene tree children — never `get_node()` in `_ready()`

### Script → Node Alignment
Every script's `extends` must match the node type in its `.tscn` file:

| Script extends | .tscn node type | Use case |
|----------------|-----------------|----------|
| `Node2D` | `Node2D` | Root game scene |
| `CharacterBody2D` | `CharacterBody2D` | Player, enemies with movement |
| `Node` | `Node` | Managers, data containers |
| `Control` | `Control` | Full-screen UI overlays |
| `CanvasLayer` | `CanvasLayer` | HUD, persistent UI above world |

### Dynamic Scene Loading
For runtime-created overlays (shop, inventory, menus):
```gdscript
var screen = load("res://scripts/shop_screen.gd").new()
screen.player_ref = player
add_child(screen)
```

## Godot 4 GDScript Gotchas

### String repetition
```gdscript
# WRONG — removed in Godot 4:
"─" * 50

# RIGHT:
"─".repeat(50)
```

### Viewport size
```gdscript
# WRONG — removed in Godot 4:
get_viewport_rect().size

# RIGHT:
get_viewport().get_visible_rect().size
```

### Null vs None
```gdscript
# WRONG:
var x = None

# RIGHT:
var x = null
```

### Const initialization
```gdscript
# WRONG — method calls are runtime, not compile-time:
const KEYS = SOME_DICT.keys()

# RIGHT — literal array:
const KEYS = ["a", "b", "c"]
```

### Integer division warning
```gdscript
# Produces INTEGER_DIVISION warning:
var row = i / 5

# Fix — explicit float division + floor:
var row = floori(i / 5.0)
```

### Parameter shadowing
```gdscript
# WRONG — shadows class-level var:
var slot: String
func generate(slot: String):  # shadows `slot`

# RIGHT:
func generate(item_slot: String):
```

## No-Asset Prototyping

Without art assets, use Godot's built-in drawing and UI:

### Character visuals via _draw()
```gdscript
func _draw():
    draw_circle(Vector2.ZERO, radius, Color(0.2, 0.8, 0.2))  # body
    draw_circle(Vector2.ZERO, radius * 0.5, Color(0.4, 1.0, 0.4))  # highlight
```

### UI via ColorRect + Label
```gdscript
var bg = ColorRect.new()
bg.color = Color(0.15, 0.15, 0.2)
bg.position = Vector2(x, y)
bg.size = Vector2(width, height)
add_child(bg)

var lbl = Label.new()
lbl.text = "Hello"
lbl.add_theme_color_override("font_color", Color.WHITE)
lbl.add_theme_font_size_override("font_size", 14)
add_child(lbl)
```

### Dark Fantasy UI Theme Palette
```gdscript
var DARK_BG = Color(0.04, 0.035, 0.05)     # near-black
var GOLD = Color(0.55, 0.38, 0.12)          # trim/borders
var BLOOD = Color(0.25, 0.04, 0.03)         # HP bar bg
var TEXT_WARM = Color(0.85, 0.8, 0.7)       # body text
var TEXT_GOLD = Color(0.9, 0.7, 0.15)       # accent
```

## Class Registration

Scripts that need global access use `class_name`:
```gdscript
# In the script file, at the top:
extends Node2D
class_name Player

# Then any other script can reference it:
var p: Player = Player.new()
```

`class_name` scripts are auto-loaded by Godot — no `.tscn` file needed for them if they're created dynamically.

## Signal Patterns

Use signals for decoupled game flow:
```gdscript
# Declare:
signal died()
signal wave_completed(wave_num: int)

# Emit:
emit_signal("died")

# Connect:
player.died.connect(_on_player_died)
```

## Equipment System Pattern

When building slot-based equipment:
1. Define slot names once in a `const SLOT_ORDER` array
2. Use the same slot names in `equipped_slots` Dictionary, suffix→slot mappings, and UI display
3. All three must stay aligned — mismatch causes invisible gear

```gdscript
const SLOT_ORDER = ["head", "chest", "weapon", "accessory", "feet"]

var equipped_slots: Dictionary = {
    "head": null, "chest": null, "weapon": null,
    "accessory": null, "feet": null
}
```

## Currency System Pattern

Keep currency data structures flat and consistent:
```gdscript
var gold: int = 0
var shards: Dictionary = {"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Legendary": 0}

# Access:
player.shards["Common"] += 1
player.gold -= 30

# Safe read with default:
player.shards.get("Rare", 0)
```

Avoid nested structures (`shards[rarity][tier]`) unless the crafting system fully supports them — they break all simpler access patterns.

## Verification Patterns

After editing GDScript files, run ad-hoc verification:
```python
# Check brace/paren balance:
for kind, o, c in [('()','(',')'),('{}','{','}'),('[]','[',']')]:
    if t.count(o) != t.count(c):
        print(f"unbalanced {kind}")

# Check for Godot 3→4 migration issues:
for item in ['"str" * n', 'get_viewport_rect(', 'None', '\.keys() in const']:
    if item in t:
        print(f"stale pattern: {item}")
```
