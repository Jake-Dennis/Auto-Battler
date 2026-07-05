# Hero Knight Sprite Sheets

Located at `res://assets/Hero Knight/Sprites/`.

## Frame Dimensions

All sprites: **180×180 px per frame**, 180px tall strips.

| Sheet | Frames | Strip Width | Speed |
|-------|--------|-------------|-------|
| `Idle.png` | 11 | 1980px | 11.0 |
| `Run.png` | 8 | 1440px | 8.0 |
| `Attack1.png` | 7 | 1260px | 7.0 |
| `Attack2.png` | 7 | 1260px | 7.0 |
| `Death.png` | 11 | 1980px | 11.0 |
| `Take Hit.png` | 4 | 720px | 4.0 |
| `Fall.png` | 3 | 540px | 3.0 |
| `Jump.png` | 3 | 540px | 3.0 |

## Full Animation Setup (GDScript)

```gdscript
func _setup_sprite_animations():
    if not sprite_node: return
    var sf = SpriteFrames.new()
    var anims = {
        "Idle":     ["Idle.png", 11, 11.0, true],
        "Run":      ["Run.png", 8, 8.0, true],
        "Attack1":  ["Attack1.png", 7, 7.0, false],
        "Attack2":  ["Attack2.png", 7, 7.0, false],
        "Death":    ["Death.png", 11, 11.0, false],
        "Take Hit": ["Take Hit.png", 4, 4.0, false],
        "Fall":     ["Fall.png", 3, 3.0, false],
        "Jump":     ["Jump.png", 3, 3.0, false],
    }
    var base = "res://assets/Hero Knight/Sprites/"
    var fw = 180; var fh = 180
    for name in anims:
        var d = anims[name]
        sf.add_animation(name)
        var tex = load(base + d[0])
        if not tex:
            print("Failed to load: ", base + d[0])
            continue
        sf.set_animation_speed(name, d[2])
        sf.set_animation_loop(name, d[3])
        for i in range(d[1]):
            var at = AtlasTexture.new()
            at.atlas = tex
            at.region = Rect2(i * fw, 0, fw, fh)
            sf.add_frame(name, at)
    sprite_node.sprite_frames = sf
    sprite_node.play("Idle")
    sprite_node.centered = true
    sprite_node.scale = Vector2(0.2, 0.2)  # 180px → 36px, matches radius 18
```

## Anti-Flicker Animation State Machine

Always use `has_animation()` guard before `play()` to support incremental setup:

```gdscript
if use_sprite and sprite_node:
    var wanted = "Idle"
    if death_anim_timer > 0:
        wanted = "Death"
    elif flash_timer > 0:
        wanted = "Take Hit"
    elif attack_anim_timer > 0:
        wanted = "Attack1" if randi() % 2 == 0 else "Attack2"
    elif velocity.length() > 0.1:
        wanted = "Run"
    elif current_hp < max_hp * 0.3:
        wanted = "Fall"

    # Flip sprite toward movement / attack direction
    if velocity.length() > 0.1:
        sprite_node.flip_h = velocity.x < 0
    elif attack_anim_timer > 0:
        sprite_node.flip_h = attack_anim_dir.x < 0

    # Hysteresis: don't flicker Run→Idle on brief stops between attacks
    if wanted == "Idle" and sprite_node.animation == "Run":
        anim_hysteresis += delta
        if anim_hysteresis < 0.25:
            wanted = "Run"
    else:
        anim_hysteresis = 0.0

    if wanted != sprite_node.animation and sprite_node.sprite_frames and sprite_node.sprite_frames.has_animation(wanted):
        sprite_node.play(wanted)
```

Key differences from a naive state machine:
- `flip_h` for left/right facing
- `has_animation()` guard prevents crashes when only some animations exist
- Hysteresis keeps Run playing for 0.25s after the player stops (avoids flicker)
- Only calls `play()` when the animation actually changes (avoids restarting from frame 0)

## Scale

With 180px frames and `scale = Vector2(0.2, 0.2)`, the character renders at ~36px — matches a physics radius of 18.

## Anti-Flicker Combat Wiring

In addition to the state machine above, wire your `_physics_process` and `do_attack()` to prevent animation flicker during combat:

**Stop moving during attack** (in `_physics_process`, after portal check):
```gdscript
if attack_anim_timer > 0:
    velocity = Vector2.ZERO
    move_and_slide()
    return
```

**Cooldown must exceed animation timer** (in `do_attack()` or variable declarations):
```gdscript
var attack_cooldown: float = 0.7    # gameplay cooldown — must be > attack_anim_timer
var attack_anim_timer: float = 0.5  # visual window — the sprite animation duration
```

With the cooldown longer than the animation window, the attack animation plays through without restarting, and there's a natural pause before the next attack cycle.
