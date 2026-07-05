---
name: godot-autobattler
description: "Build Godot 4 auto-battler / action-roguelite games with zero art assets. Covers _draw() visuals, auto-pilot AI, real-time combat, equipment + inventory systems, currency economies, shop screens, wave progression, and proper scene tree structure."
version: 2.7.0
author: Hermes Agent
license: MIT
platforms: [windows, linux, macos]
metadata:
  hermes:
    tags: [godot, gdscript, game-dev, autobattler, roguelite, prototyping]
    category: software-development
---

# Godot Autobattler — Zero-Art Game Development

Patterns and techniques for building Godot 4 auto-battler / action-roguelite games using only primitive drawing (`_draw()` circles) — no sprites, textures, or art assets required.

## Workflow: Proactive Build Mode

This user prefers **action over discussion**. When they say "just make it" or "i need you to make it all":
- Do NOT stop to explain architecture, ask for permission, or describe what you're about to do
- Do NOT write a plan first — write the code directly
- Build features end-to-end in one pass, then report what was done
- If blocked, try an alternative immediately rather than explaining the blocker
- Keep explanations to 1-2 bullet points max after completion
- Use memory to save project paths and wiki locations for cross-session retrieval

**Critical: Create proper .tscn scene files.** Do NOT build the node hierarchy in `_ready()` code. Each major component (player, arena manager, HUD) needs its own `.tscn` file with its script pre-attached and exported properties set. The main scene instances these `.tscn` files. `Game.gd` should use `@onready var player = $Player` to reference existing scene children, not `Player.new()` + `add_child()`.

## Setup

```bash
# Create project with .godot file, then set main scene:
# project.godot → [application] run/main_scene="res://Game.tscn"
```

Use `Node2D` root for the game world, `CanvasLayer` for UI overlays. Always create proper `.tscn` scene files for each major component and instance them in the main scene.

## Core Architecture

### Scene Tree Pattern
```
Game.tscn (Node2D)
├── Camera2D
├── Player (CharacterBody2D) — instanced from player.tscn
├── ArenaManager (Node)      — instanced from arena.tscn
└── HUD (CanvasLayer)        — instanced from hud.tscn
```

Each child is its own `.tscn` with script pre-attached. `Game.gd` uses `@onready` refs to wire cross-references and signals.

### Primeras Visuales (_draw)
```gdscript
func _draw():
    draw_circle(Vector2.ZERO, radius, Color(0.2, 0.8, 0.2))
    draw_circle(Vector2.ZERO, radius * 0.5, Color(0.4, 1.0, 0.4))
```

No sprites, no textures. Use colored circles, rectangles (ColorRect), and polygon shapes. Flash white on hit via a `flash_timer += delta` pattern.

### Auto-Pilot AI (State Machine)
Three states checked in order in `_physics_process`:
1. **Portal mode** — `portal_target` set → walk to it, check distance to trigger
2. **Flee mode** — 2+ enemies within `flee_distance` (40px) → calculate escape vector
3. **Seek mode** — Find nearest alive enemy, move toward it

### Real-Time Combat Loop
In `ArenaManager._process()` every frame:
```gdscript
# Auto-attack
if player.can_attack():
    var nearest = find_nearest_enemy()
    if nearest and player.distance_to(nearest) <= player.attack_range:
        player.do_attack()
        nearest.take_damage(player.attack_damage)

# Contact damage with per-enemy cooldown
if enemy.global_position.distance_to(player.global_position) < player.radius + enemy.radius + 5:
    if enemy.hit_cooldown <= 0:
        player.take_damage(enemy.damage)
        enemy.hit_cooldown = 0.4
```

### Equipment System (5 Slots)

| Slot     | Item Types                               |
|----------|------------------------------------------|
| Head     | Helm, Crown                              |
| Chest    | Pauldron, Cape                           |
| Weapon   | Bracer, Blade                            |
| Acc.     | Ring, Amulet, Talisman, Signet, Belt     |
| Feet     | Boots, Greaves                           |

Suffix → slot mapping via `GearItem.SUFFIX_SLOTS`. Slot labels via `GearItem.SLOT_LABELS[slot]`.

`equip_item(item)` unequips any existing item in that slot (subtracts bonuses, moves old to backpack) then equips new (adds bonuses). `unequip_slot(slot)` moves item to backpack. Only equipped items contribute stats. HP gear heals proportionally.

`_apply_gear_bonuses(item)` and `_remove_gear_bonuses(item)` handle stat deltas on equip/unequip. Stats are stored as **total mutable values** on the player — bonuses are added/subtracted directly, not computed from base + gear separately.

### Starter Gear
On game start, generate one Common item per slot via a helper function. Use a `while` loop to re-roll until `item.slot == slot and item.rarity == "Common"`:

### Gear Generation (Static Factory)
```gdscript
static func generate(item_slot: String, item_rarity: String) -> GearItem:
    var item = GearItem.new()
    item.rarity = item_rarity
    item.color = RARITY_COLORS.get(item_rarity, Color.WHITE)
    item.slot = item_slot
    var matching = []
    for s in SUFFIX_SLOTS:
        if SUFFIX_SLOTS[s] == item_slot: matching.append(s)
    var suffix = matching.pick_random() if matching.size() > 0 else item_slot
    item.item_name = PREFIXES.pick_random() + " " + suffix
    item.roll_bonuses()
    return item
```

Use `randi()`, `randf()`, `TAU` directly (no RNG instance needed for simple cases).

### Currency System (Flat Shards — No Tiers)

**Important architecture note:** The shards dictionary must be FLAT (rarity → count), not nested (rarity → tier → count). A previous version used a nested structure which caused `int + Dictionary` runtime errors in the HUD when `player_ref.shards.get("Common", 0)` returned a Dictionary instead of an int. If you're adding a crafting/tier system, keep the main game loop consuming flat shards and convert only at the crafting UI boundary.

#### Player Storage (Flat)
```gdscript
var gold: int = 0
var shards: Dictionary = {"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Legendary": 0}
```

Do NOT use `shards[rarity] = {}` anywhere — that converts the flat int value to a nested Dictionary and breaks all consumers.
### Shop Screen

The shop (shop_screen.gd) appears after entering the portal, replacing free gear selection. See the "Shop Screen Implementation" subsection below.

## Prefer the Generic Path for Random Generation

### Click Detection for Dynamic UI Cards
Track clickable areas as an array of Rect2 + action dictionaries. Check in `_input(event)`:
```gdscript
var clickable_areas: Array = []  # [{rect: Rect2, type: "equip", item: GearItem, slot: String}]

func _input(event):
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var pos = event.position
        for area in clickable_areas:
            if area.rect.has_point(pos):
                _handle_click(area)
                return
```

Populate `clickable_areas` when building card UIs in `_ready()`. Clear and repopulate on refresh (reroll/inventory changes).

### Interactive Inventory/Equipment Overlays
Two modes on the same screen script, switched via a `mode` variable:
- **Inventory mode**: Shows backpack items with "Equip" buttons. Clicking equips the item to its slot.
- **Equipment mode**: Shows 5 equipment slot cards with "Unequip" buttons. Clicking moves item to backpack.

Use `_draw_screen()` to rebuild the display after an equip/unequip action:

### Wave Progression & Coroutine-Based Spawning
```
enemies = 2 + (wave_number * 1)   # reduced from 3+(w*2) to account for slower attack speed
spawn_radius = 450 + (wave_number * 30)
stagger = 0.12s between spawns
```

**CRITICAL: Cancel old spawning coroutines before starting new ones.**
`start_wave()` uses `await` to stagger enemy spawns. If the player dies mid-wave (or restarts a floor), the OLD spawning coroutine keeps running alongside the new one — doubling enemies and causing rapid floor cycling.

**Pattern: `spawning` flag + `await process_frame`:**

```gdscript
var spawning: bool = false

func start_wave(wave_number: int):
    # ... reset counters ...
    # Cancel any previous spawning coroutine:
    spawning = false
    await get_tree().process_frame  # yields, letting old coroutine hit its guard
    spawning = true

    for i in range(total_enemies):
        if not spawning:
            return  # ← old coroutine exits here when new one starts
        await get_tree().create_timer(0.12).timeout
        spawn_enemy(spawn_radius)
        enemies_spawned += 1
```

This ensures only ONE spawning coroutine is active at a time. Without it, dying during a wave causes old spawns + new spawns to run concurrently, producing rapid floor cycling or double enemies.

### Sprite / AnimatedSprite2D Integration

When the user adds an `AnimatedSprite2D` child to the player scene, make the `_draw()` circle rendering a **fallback** by detecting the child in `_ready()`:

```gdscript
var use_sprite: bool = false
var sprite_node: AnimatedSprite2D = null

func _ready():
    sprite_node = get_node_or_null("AnimatedSprite2D")
    if sprite_node:
        use_sprite = true
        _setup_sprite_animations()

func _process(delta):
    flash_timer -= delta
    attack_anim_timer -= delta
    # Animation state machine (only when sprite active)
    if use_sprite and sprite_node:
        var wanted = "Idle"
        if death_anim_timer > 0:
            wanted = "Death"
        elif flash_timer > 0:
            wanted = "Take Hit"
        elif attack_anim_timer > 0:
            wanted = "Attack1"
        elif velocity.length() > 0.1:
            wanted = "Run"
        if wanted != sprite_node.animation and sprite_node.sprite_frames and sprite_node.sprite_frames.has_animation(wanted):
            sprite_node.play(wanted)          # ← only call play() when changing, and only if the animation exists
    if not use_sprite:
        queue_redraw()
```

- Add the `AnimatedSprite2D` as a child node in the player's `.tscn` file
- Use `play()` not `animation =` — the property setter (`sprite_node.animation = "Run"`) does NOT auto-play. `play()` sets AND starts the animation. Call `play("Idle")` once in `_ready()`.
- **CRITICAL: Only call `play()` when the animation changes.** Calling `play()` every frame in `_process()` restarts the animation from frame 0 each tick, making it appear frozen on the first frame. Use a `wanted` variable and compare with the current animation before calling `play()`.
- **`autoplay` in the scene file OR `play()` in code — not both.** If the user set `autoplay = "Idle"` on the AnimatedSprite2D in the editor, calling `play("Idle")` in `_ready()` restarts it from frame 0 redundantly. Either works alone.
- When a sprite exists, `_draw()` is never called (saves draw calls) — add `if use_sprite: return` at the top of `_draw()`
- **Keep a fallback draw**: Even when `use_sprite` is true, draw a low-opacity circle in `_draw()` so the player is never completely invisible if the sprite textures fail to load: `draw_circle(Vector2.ZERO, radius, Color(0.2, 0.8, 0.2, 0.4))`
- The hit-flash uses `modulate` on the sprite: `sprite_node.modulate = Color(3, 3, 3)` on hit, `Color(1, 1, 1)` normally
- **Reverting to `_draw()` requires removing the AnimatedSprite2D from both the `.tscn` file AND all script references.** If you strip the scene but leave `use_sprite`/`sprite_node` code in the script, the old detection path may still block `queue_redraw()`.

### Loading Sprite Sheets Programmatically

When sprite asset files exist (PNG strips in `assets/`), create `SpriteFrames` at runtime rather than in the scene file to avoid massive TSCN sub-resource bloat:

```gdscript
func _setup_sprite_animations():
    if not sprite_node: return
    var sf = SpriteFrames.new()
    var anims = {
        "Idle":     ["Idle.png", 11, 11.0],
        "Run":      ["Run.png", 8, 8.0],
        "Attack1":  ["Attack1.png", 7, 7.0],
        "Death":    ["Death.png", 11, 11.0],
        "Take Hit": ["Take Hit.png", 4, 4.0],
    }
    var base = "res://assets/Hero Knight/Sprites/"
    var frame_w = 180; var frame_h = 180
    for anim_name in anims:
        var data = anims[anim_name]
        sf.add_animation(anim_name)
        var tex = load(base + data[0])
        sf.set_animation_speed(anim_name, data[2])
        sf.set_animation_loop(anim_name, anim_name == "Idle" or anim_name == "Run")
        for i in range(data[1]):
            var at = AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(i * frame_w, 0, frame_w, frame_h)
            sf.add_frame(anim_name, at)
    sprite_node.sprite_frames = sf
    sprite_node.play("Idle")
    sprite_node.centered = true
    sprite_node.scale = Vector2(0.2, 0.2)  # adjust to match game scale
```

Key points:
- `AtlasTexture` slices a spritesheet into individual frames
- `SpriteFrames` is created and assigned to the `AnimatedSprite2D`
- Animation state is driven from `_process()` based on velocity, timers
- The `centered = true` centers the sprite on the node position
- Scale to fit: sprite sheets are often 180×180 per frame, scale down to ~0.2 for a 36px character

### Key GDScript Conventions
| Pattern | Usage |
|---------|-------|
| `class_name` | Global types: Player, Enemy, Portal, GearItem |
| `@export var` | Inspector-editable stats on scene nodes |
| `@onready var` | Scene tree references in Game.gd |
| `await get_tree().create_timer(n).timeout` | Delays, staggered spawning |
| `queue_free()` + `is_instance_valid()` | Safe node cleanup |
| Signal callbacks | Decoupled flow: `combat_over`, `portal_entered`, `died` |
| Dictionary tracking | Dynamic UI cards/entries |

## Local Account Save/Load System (No Server)

For single-player profile support without a backend server, use `FileAccess.store_var()` / `FileAccess.get_var()` with `user://` paths:

### Save File Location
```
user://saves/<username>.save
```
Uses Godot's `user://` prefix which resolves to an OS-specific writable directory.

### Data Format (Dictionary + store_var)
```gdscript
var data = {
    "password": passwd,           # plaintext — local only, no security needed
    "gold": player.gold,
    "shards": player.shards.duplicate(),
    "level": player.level,
    "xp": player.xp,
    "current_wave": current_wave,
    "equipment": {                # slot_name → null or {slot, rarity, name, bonuses}
        "head": null,
        "weapon": {"slot": "weapon", "rarity": "Common", "name": "Iron Blade", "bonuses": {"atk": 2}},
    },
    "inventory": [                # same item dict format as equipment
        {"slot": "chest", "rarity": "Rare", "name": "Steel Plate", "bonuses": {"hp": 30, "def": 4}},
    ],
}
```

### Writing
```gdscript
var file = FileAccess.open(path, FileAccess.WRITE)
file.store_var(data)
```
`store_var` handles serialization of nested Dictionaries and Arrays automatically.

### Reading
```gdscript
var file = FileAccess.open(path, FileAccess.READ)
var data = file.get_var()
```
`get_var` reconstructs the same nested structure. Check `FileAccess.file_exists(path)` before reading. The `.save` extension is arbitrary — any extension works.

### Loading GearItem Back from Save Data
`FileAccess.store_var/get_var` stores VARIANT types — it does NOT serialize `GearItem` objects directly (objects break serialization). Instead, store a plain Dictionary per item and reconstruct `GearItem` on load:

```gdscript
# Save (store plain dict)
inv_data.append({"slot": item.slot, "rarity": item.rarity, "name": item.item_name, "bonuses": item.bonuses.duplicate()})

# Load (recreate GearItem from dict)
var item = GearItem.new()
item.slot = id.slot
item.rarity = id.rarity
item.item_name = id.name
item.color = GearItem.RARITY_COLORS.get(id.rarity, Color.WHITE)
if id.has("bonuses"):
    item.bonuses = id.bonuses.duplicate()
player.inventory.append(item)
```

### Login Screen Flow
1. Game starts → show `login_screen.gd` CanvasLayer overlay
2. User enters username + password, clicks Login or Register
3. **Login**: Check `user://saves/<user>.save` exists, verify password match
4. **Register**: Create new save file with default data, then log in
5. On success, emit callback `on_logged_in.call(username, data)` to Game.gd
6. Apply loaded data (gold, shards, level, XP, gear, wave) to player
7. Auto-save on portal entry via `_save_progress()`

### Login Screen Controls
- `Tab` to switch between Username/Password fields
- `Enter` to submit
- Click "No account? Register →" text to toggle to registration mode

### Key Implementation Details
- Use `DirAccess.open("user://")` then `make_dir("saves")` to ensure the directory exists
- Validate password length (min 3 chars) and non-empty fields before submitting
- Display status messages below the form (green for success, red for errors)
- The toggle button at the bottom switches between login/register mode by re-calling `_draw_screen()`
- `LineEdit.secret = true` masks password input
- `LineEdit.placeholder_text` provides in-field hints

### Dark Fantasy UI Theming (No Assets)

Achieve a Diablo/Dark Souls aesthetic using only ColorRects and Labels:

### Color Palette
```gdscript
var DARK  = Color(0.04, 0.035, 0.05)   # near-black bg
var GOLD  = Color(0.55, 0.38, 0.12)    # trim/borders
var BLOOD = Color(0.25, 0.04, 0.03)    # HP bar bg
var WARM  = Color(0.9, 0.85, 0.75)     # body text
```

### Gold Borders on Panels
Use thin ColorRects as border lines rather than StyleBoxes (no theme resources needed):
```gdscript
var gold_top = ColorRect.new()
gold_top.color = GOLD
gold_top.position = Vector2(panel_x, panel_y)
gold_top.size = Vector2(panel_w, 2)   # 2px thin line
add_child(gold_top)
# Repeat for bottom, left, right edges
```

### Gothic Title Bars
Stacked ColorRects: dark bg panel → gold top-line accent → centered label with decorative unicode:
```gdscript
var title = Label.new()
title.text = "◆  S H O P  ◆"
title.add_theme_color_override("font_color", GOLD)
```

### HP Bar (Blood Red)
```gdscript
var ratio = float(hp) / float(max_hp)
hp_bar_fill.color = Color(0.9 - ratio * 0.6, 0.05 + ratio * 0.3, 0.04)
```
Goes from bright red (full HP) to dark red (low HP).

### Unicode Decorations
Use symbols for visual flair without sprites: `◆`, `✦`, `⟳`, `◈`, `═`, `─`, `╌`, `┌`, `┐`, `└`, `┘`, `▰`, `▱`, `◆`, `◇`, `✦`, `✧`, `⚔`, `🛡`

### Card Layout Pattern
For inventory/equipment/shop cards, use a consistent pattern:
1. Dark stone bg (`Color(0.07, 0.055, 0.05)`)
2. Full gold border (4 thin ColorRects)
3. Rarity accent bar (2px high, top, inside border)
4. Text in warm off-white
5. Separator lines using unicode ` ─── `
6. Prices/actions at bottom with color coding (green = affordable, dark = can't afford)

Pitfall: All positions are hardcoded in pixels — ensure they fit within 1152×648 (default Godot window) or use anchors for larger views.
- `"str".repeat(n)` NOT `"str" * n` (string repetition)
- `get_viewport().get_visible_rect().size` NOT `get_viewport_rect().size`
- `null` NOT `None`
- `floori()` for explicit integer division
- `add_theme_color_override("font_color", ...)` NOT `add_color_override("font_color", ...)`
- `HORIZONTAL_ALIGNMENT_CENTER` NOT `ALIGN_CENTER`
- `bbcode_enabled = true` for RichTextLabel BBCode support

## CRITICAL: Never Overwrite User's .tscn Files

If the user has set up nodes in the editor (especially `AnimatedSprite2D` with sprite frames), **do not overwrite their `.tscn` file**. Your `write_file` destroys all their editor work — sub-resources, ext_resource UIDs, and node properties.

**Always check before writing a .tscn:** run this probe FIRST:
```bash
grep -c 'ext_resource type="Texture2D"\|SubResource type="SpriteFrames"' path/to/file.tscn
```
If count > 0, the user has editor-setup content. **Do NOT use `write_file`.** Use `patch` to add/remove bare nodes, or leave the file untouched and handle everything in GDScript.

Instead:
- Add the `AnimatedSprite2D` node to the scene **once** with a bare node declaration (no sub-resources)
- Handle all sprite frame setup in GDScript via `_setup_sprite_animations()`
- If the user re-sets up sprites in the editor, **stop writing to the .tscn file entirely** and only modify the `.gd` script
- If you accidentally overwrote the file and the user re-sets up their sprites from scratch, **do NOT write to that .tscn again** — only modify the `.gd` script going forward

### Debugging Strategy: Print-Based Tracing

When a node is invisible and you're not sure why, add **strategic `print()` statements** at every decision point:

```gdscript
func _ready():
    print("Player _ready, position: ", global_position)
    sprite_node = get_node_or_null("AnimatedSprite2D")
    print("AnimatedSprite2D found: ", sprite_node != null)

func _process():
    print("_draw visible: ", has_meta("_draw_called"))
    queue_redraw()

func _draw():
    print("_draw called at ", global_position)
```

**The print-based approach was critical in this session** — it revealed that `_draw()` was firing, the AnimatedSprite2D was found, `play()` was called, but the sprite still didn't render. This narrowed the issue to rendering-layer order (TileMapLayer on top), not script logic. Without prints, we'd have kept guessing at code bugs that didn't exist.

### Animation Flicker Debugging & Fixes

When attack/move animations flicker rapidly (spazzing):

**Root cause:** The animation switches too quickly between states (Run ↔ Idle ↔ Attack). The player briefly stops moving between attacks, triggering Idle, then the next attack starts, triggering Attack, then the player moves, triggering Run.

**Fix 1: Stop movement during attack animation**
Add this at the top of `_physics_process()` (after portal check):
```gdscript
if attack_anim_timer > 0:
    velocity = Vector2.ZERO
    move_and_slide()
    return
```
This prevents the player from moving while attacking, so Run animation doesn't compete with Attack.

**Fix 2: Attack cooldown > animation timer**
Ensure `attack_cooldown` (the gameplay cooldown) is longer than `attack_anim_timer` (the visual animation). If cooldown is shorter, the attack animation restarts mid-play every time `can_attack()` fires:
```gdscript
var attack_cooldown: float = 0.7    # gameplay: how often attacks can happen
var attack_anim_timer: float = 0.5  # visual: how long the sprite animation plays
```
Cooldown of 0.7 > animation of 0.5 = 0.2s gap between animation ending and next attack.

**Fix 3: Animation hysteresis (Run/Idle debounce)**
Add a timer that delays the Run→Idle transition by ~0.25s, preventing flicker when the player briefly stops between attacks:
```gdscript
var anim_hysteresis: float = 0.0

# In _process(), after determining `wanted`:
if wanted == "Idle" and sprite_node.animation == "Run":
    anim_hysteresis += delta
    if anim_hysteresis < 0.25:
        wanted = "Run"  # Stay in Run for 0.25s after stopping
else:
    anim_hysteresis = 0.0
```

**Fix 4: `has_animation()` guard**
Always verify an animation exists before playing it — this lets you add animations incrementally without crashes:
```gdscript
if wanted != sprite_node.animation and sprite_node.sprite_frames and sprite_node.sprite_frames.has_animation(wanted):
    sprite_node.play(wanted)
```

**Fix 5: `randi()` per-frame flicker (Attack1/Attack2)**
Do NOT evaluate `randi() % 2 == 0` every frame in `_process()` — it picks a DIFFERENT animation every frame, flickering between Attack1 and Attack2 constantly. Pick ONCE per swing:
```gdscript
var current_attack_anim: String = "Attack1"

func do_attack(dir: Vector2 = Vector2.RIGHT):
    attack_timer = attack_cooldown
    attack_anim_timer = anim_duration
    attack_dir = dir
    attack_lock = attack_cooldown + 0.1
    current_attack_anim = "Attack1" if randi() % 2 == 0 else "Attack2"  # ← picked ONCE

# In _process():
elif attack_anim_timer > 0:
    wanted = current_attack_anim  # ← stable for the entire swing, not randi() each frame
```

**Fix 6: `attack_lock` — keep player stopped during full cooldown**
Don't just stop during the animation window (`attack_anim_timer`). Stop during the ENTIRE cooldown cycle so there's no movement gap between attacks:
```gdscript
var attack_lock: float = 0.0

func do_attack(...):
    attack_lock = attack_cooldown + 0.1  # slightly longer than cooldown
    
# In _physics_process():
if attack_lock > 0:  # ← use lock, not anim_timer
    velocity = Vector2.ZERO
    move_and_slide()
    return
```

**Fix 7: Hold animation during cooldown**
During the cooldown window (between attack animation ending and next attack), don't switch to Idle. Hold the current animation:
```gdscript
elif attack_lock > 0:
    wanted = sprite_node.animation  # ← keeps current animation, no switch
```

Without this, the animation switches from Attack → Idle → Attack every cycle, causing visible flicker.

**Fix 8: Flip hysteresis (left/right direction)**
Don't flip direction instantly when velocity.x changes sign. Add a delay to prevent rapid left-right flipping when enemies push the player:
```gdscript
var flip_hysteresis: float = 0.0

# In _process(), after determining wanted_flip:
if wanted_flip != sprite_node.flip_h:
    flip_hysteresis += delta
    if flip_hysteresis >= 0.2:  # Wait 0.2s before flipping
        sprite_node.flip_h = wanted_flip
        flip_hysteresis = 0.0
else:
    flip_hysteresis = 0.0
```

**Complete combat cycle with all fixes applied:**
1. Run toward enemy (Run animation)
2. Reach attack range → stop (attack_lock sets velocity to zero)
3. Attack animation plays (Attack1/Attack2, chosen ONCE per swing)
4. During cooldown, animation holds on last attack frame (no Idle flicker)
5. Next attack fires → repeat from step 3
6. Enemy dies → attack_lock expires → player runs to next enemy

### Invisible Sprite Debugging Checklist

When a player `AnimatedSprite2D` isn't rendering:

1. **Is the node in the scene?** `get_node_or_null("AnimatedSprite2D")` returns null if missing.
2. **Is `use_sprite` set?** Without it, `_draw()` may draw a circle instead of the sprite.
3. **Is `_draw()` blocking?** If `_draw()` draws a circle and `queue_redraw()` runs every frame, the circle renders on the parent CanvasItem. The child `AnimatedSprite2D` renders ON TOP of the parent's `_draw()` — so the circle should NOT hide the sprite. But if `_draw()` is called and the sprite is missing, only the circle shows.
4. **Is `play()` called at least once?** `autoplay` in the scene file OR `play()` in `_ready()` — one is enough, both restarts from frame 0.
5. **Is `play()` called EVERY frame?** If `play()` is called in `_process()` regardless of whether the animation changed, it restarts from frame 0 each tick → looks frozen on frame 1. Only call `play()` when `wanted != sprite_node.animation`.
6. **Are sprite textures loading?** Check the Output panel for errors. `load("res://assets/...")` returns `null` silently on failure — always print a warning if `tex` is null after `load()`. Also verify `.uid` files exist for the textures in the `assets/` folder (`.png.uid`) — missing UID files cause Godot to fall back to path-based loading, which works but can silently fail if the path is wrong.
7. **Is the camera active?** If `Camera2D` isn't the current camera, the view defaults to root-level (0,0). A player at (600, 400) may be off-screen. **Always explicitly set** `current = true` in the TSCN file: `[node name="Camera2D" type="Camera2D" parent="." current="true"]`. Do NOT rely on Godot's auto-current behavior — it can fail silently when nodes are added/removed at runtime.
8. **Check Z-index and visibility.** AnimatedSprite2D inherits `visible = true` by default. If a sibling fills the screen (e.g., ColorRect overlay on CanvasLayer), check layer order.
9. **Restart Godot.** Script cache can hold stale compiled versions — a full editor restart clears it.
10. **Temp-disable sprite to isolate.** Temporarily set `use_sprite = false` in `_ready()` and see if `_draw()` circles appear. If they do, the issue is in the sprite setup. If they don't, the issue is in the scene tree, camera, or rendering pipeline — not the script.

When switching between sprite and circle rendering: **Always keep a fallback circle.** Even when `use_sprite` is true, draw `draw_circle(Vector2.ZERO, radius, Color(0.2, 0.8, 0.2, 0.4))` inside `_draw()` so the player is never completely invisible if the sprite fails to load. This saved us in this session multiple times.

### Floor Selector (Local Save-Based Unlock)

After login, show a floor selector that lets the player pick which floor to start from (1 through `max_wave`). The selector stores which floors are unlocked in the save data's `max_wave` field:

```gdscript
# Game.gd — after login:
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

The floor selector screen displays a 5×3 grid of 15 floors. Each button shows:
- Floor number (dimmed if locked)
- ✓ checkmark for completed floors
- ★ star for the current floor
- 🔒 lock icon for locked floors

Selection is via `Rect2` click detection on each tile. The `start_rect` button calls `on_floor_selected(selected_floor)` and `queue_free()`.

Save `max_wave` alongside the existing save data:
```gdscript
"max_wave": max(_player_data.get("max_wave", 0), current_wave),
```

This ensures the player can always replay previously completed floors.

### CRITICAL: CanvasLayer Anchor Defaults

`Control` nodes (ColorRect, Label) have `anchor_left = 0` by default. When you set `anchor_right = 1.0` for a right-edge panel but forget to also set `anchor_left = 1.0`, the panel stretches from `x = 0 + offset_left` to `x = screen_width + offset_right` — covering the entire screen width.

**Always set BOTH anchors when right-aligning:**
```gdscript
# WRONG — panel covers entire screen:
panel.anchor_right = 1.0
panel.offset_left = -85   # left edge at x = 0 + (-85) = -85
panel.offset_right = -8   # right edge at x = screen_width + (-8)

# CORRECT — panel stays on right side:
panel.anchor_left = 1.0
panel.anchor_right = 1.0
panel.offset_left = -85   # left edge at x = screen_width + (-85)
panel.offset_right = -8   # right edge at x = screen_width + (-8)
```

This applies to ALL right-aligned elements: background panels, gold borders, labels — any Control with `anchor_right = 1.0` must also have `anchor_left = 1.0`.

## Pitfalls
- **`CharacterBody2D` without `CollisionShape2D` prints warnings — use `Node` if no physics needed. However, the player MUST remain a `CharacterBody2D` for `move_and_slide()` to work — the warnings about missing collision shape are harmless.
- **CanvasLayer anchor defaults cause invisible full-screen overlays.** `Control` nodes (ColorRect, Label) have `anchor_left = 0` by default. Setting only `anchor_right = 1.0` without also setting `anchor_left = 1.0` makes the panel stretch from x=0+offset_left to x=screen_width+offset_right — covering the **entire screen** as a semi-transparent overlay. Always set BOTH when right-aligning:
```gdscript
# WRONG — covers full screen:
panel.anchor_right = 1.0
# CORRECT — stays on right side:
panel.anchor_left = 1.0; panel.anchor_right = 1.0
```
- **Never `write_file` over a `.tscn` the user has edited.** Check for `ext_resource type="Texture2D"` or `SubResource type="SpriteFrames"` in the file first. If either exists, the user set up content in the editor. Use `patch` to add/remove bare nodes, or leave the file untouched and handle everything in code.
- **If the user re-sets up an `AnimatedSprite2D` after you stripped the file, STOP touching that .tscn.** Only modify the `.gd` script. Every `write_file` overwrite destroys their editor work and causes frustration.
- **`autoplay = "..."` in the TSCN file AND `play()` in `_ready()` = double restart.** If the user set `autoplay = "Idle"` on the `AnimatedSprite2D` node, calling `sprite_node.play("Idle")` in `_ready()` restarts the animation from frame 0. Either is sufficient — not both.
- `await` in a non-awaited call returns a coroutine — works but shows warnings
- Dictionary items accessed with dot notation (`entry.card`) — works only if keys are valid identifiers
- `get_viewport().get_visible_rect()` returns a `Rect2` — access `.size` for dimensions
- `const SUFFIX_LIST = SUFFIX_SLOTS.keys()` is **not allowed** — `.keys()` is a runtime method, not a constant expression. Define the list as a literal array: `const SUFFIX_LIST = ["Helm", "Crown", ...]`
- When instancing scenes in TSCN: use `instance=ExtResource("N")` with `load_steps` counting all resources
- Timer callbacks from `_on_gear_selected` style functions must clean up overlays before creating new ones
- **Shards must be flat:** `shards[rarity]` must store an int, not a Dictionary. A nested `shards[rarity][tier]` structure breaks all consumers that do `shards.get(rarity, 0)`. The `int + Dictionary` error at runtime means something converted a shard value from int to Dictionary — check for `shards[rarity] = {}` assignments.
- **Shadowed variables in GDScript:** Function parameters named `slot` or `rarity` shadow instance variables with the same name. Rename params to `item_slot`/`item_rarity`. Local vars in static funcs shadow too — use `sl`/`rar`.
- **`floor` parameter shadows built-in:** Don't name a parameter `floor` (it shadows `floor()`). Use `wave_num` instead.
- **Dead files cause cryptic errors:** Unused `.gd` files in the `scripts/` folder are still parsed by Godot. If they call missing methods or reference nonexistent constants, they produce parse errors that look like they come from unrelated files. Remove or fix unused files immediately when errors appear.
- **TSCN instance syntax:** Use `[node name="Player" parent="." instance=ExtResource("2")]` with the `.tscn` file as `type="PackedScene"` in ext_resource. The child node properties (position, scale) can be overridden on the instance line.
- **SLOT_ORDER must match equipped_slots keys:** If `gear_item.gd`'s `SLOT_ORDER` has different slot names than `player.gd`'s `equipped_slots` dictionary, items will be equipped to keys that the equipment screen doesn't display. Keep both in sync with the same 5 slots.
- **`generate_random()` picks from SLOT_ORDER:** Ensure `SLOT_ORDER` only contains the slots that `equipped_slots` and `_draw_equipment_mode` support. If `SLOT_ORDER` has 14 slots but only 5 are displayed, items with unrecognized slots silently go to backpack.
- **`as Enemy` casting for safe iteration:** When iterating `get_children()` on a node that may contain non-Enemy nodes (e.g., TileMapLayer, Portal), always cast: `var enemy = child as Enemy` then check `is_instance_valid(enemy)` before calling enemy-specific methods. Uncasted loops like `for enemy in get_children(): enemy.is_alive()` crash on the first non-Enemy child.
- **Collision shapes on CharacterBody2D cause more problems than they solve:** Adding CircleShape2D collision shapes makes enemies push each other and the player around, causing velocity jitter that triggers `flip_h` flickering and Run/Idle animation stutter. Contact damage via distance checks (`global_position.distance_to(other) < radius + other.radius + threshold`) works fine without physics collisions. Remove collision shapes if animation flicker occurs. The `move_and_slide()` call still works without a CollisionShape2D — it just won't resolve overlaps, which is fine for a game using distance-based hit detection.
- **`Take Hit` animation interrupts combat flow:** The Take Hit animation (triggered by `flash_timer > 0`) has higher priority than Run/Attack in the animation state machine. Every time the player takes damage, the animation switches to Take Hit and back, causing visible flicker. If combat feels jerky, either: (a) disable the Take Hit condition in `_process()` so damage only shows via `modulate` flash on the sprite, or (b) increase `flash_timer` to match the enemy's attack cooldown (0.4s) so the hit animation doesn't snap back instantly.
- **Arena boundaries must clear HUD/action bar overlap:** The player/enemy `ARENA_LEFT/RIGHT/TOP/BOTTOM` constants must account for on-screen HUD elements. The HUD (top-left panel, ~80px tall) and action bar (bottom, ~50px tall) cover parts of the game world. With a camera at (580, 385) and default 1152×648 window, set `ARENA_TOP = 130` to keep gameplay below the HUD, `ARENA_BOTTOM = 640` to stay above the action bar, and `ARENA_LEFT = 60 / ARENA_RIGHT = 1100` for horizontal centering. If the HUD or action bar sizes change, recalculate these values.
- **`randi()` per-frame flicker (Attack1/Attack2):** Do NOT evaluate `randi() % 2 == 0` every frame in `_process()` — it picks a DIFFERENT animation each frame, flickering between Attack1 and Attack2 constantly. Pick ONCE per swing by storing in a `current_attack_anim` variable in `do_attack()` and reading it in `_process()`.
- **`play()` needs `has_animation()` guard:** Calling `sprite_node.play("Run")` when "Run" doesn't exist in the sprite_frames crashes with "There is no animation with name 'Run'". Always check: `sprite_node.sprite_frames and sprite_node.sprite_frames.has_animation(wanted)` before calling `play()`. This lets you add animations incrementally without crashes.
- **TileMapLayer covers player:** If the ArenaManager has a TileMapLayer child and the player isn't visible, the tilemap may be rendering ON TOP of the player. Set the player's `z_index = 1` in `_ready()` to render above tilemaps. This is the most common invisible-player fix when using dungeon tilesets. Also add a fallback: even when `use_sprite` is true, draw a dim circle in `_draw()` so the player is never completely invisible if the sprite fails: `draw_circle(Vector2.ZERO, radius, Color(0.2, 0.8, 0.2, 0.4))` — but you MUST also call `queue_redraw()` every frame even in sprite mode for this fallback to follow the player.
- **Camera2D needs `current = true` explicitly:** In the TSCN file, set `current = "true"` on the Camera2D node: `[node name="Camera2D" type="Camera2D" parent="." current="true"]`. Do NOT rely on Godot's auto-current behavior — it can fail silently when nodes are added/removed at runtime. Also set the camera position to center on the arena: `position = Vector2(580, 385)` for a 60-1100 x 130-640 arena.
- **Arena boundaries must clear HUD/action bar:** The player/enemy `ARENA_*` constants must account for HUD overlap at the top of the screen and action bar overlap at the bottom. With a camera at (580, 385) and HUD covering the top ~80px of screen, set `ARENA_TOP = 130` to keep gameplay visible. `ARENA_BOTTOM = 640` clears the 50px action bar at the bottom. Center horizontally: `ARENA_LEFT = 60`, `ARENA_RIGHT = 1100`.
- **Collision shapes on CharacterBody2D cause more problems than they solve:** Adding CircleShape2D collision shapes makes enemies push each other and the player around, causing velocity jitter. This triggers `flip_h` flickering and Run/Idle animation stutter. Contact damage via distance checks works fine without physics collisions. Remove collision shapes if animation flicker occurs.
- **`Take Hit` animation interrupts combat flow:** The Take Hit animation (triggered by `flash_timer > 0`) interrupts attack/move animations every time the player takes damage. If combat feels jerky, remove the Take Hit condition from the animation state machine. The hit can still be shown via `modulate` flash on the sprite without changing animations.

## Related
- Reference project documented in wiki: `~/wiki/concepts/hermes-autobattler.md`
- Collision & Animation Troubleshooting: `references/collision-animation-troubleshooting.md`
- Login/Save System: `references/login-save-system.md`
- Floor Looping & Death-Respawn: `references/floor-looping-death-respawn.md`
