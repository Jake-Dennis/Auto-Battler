# AnimatedSprite2D Patterns

## Initialization

```gdscript
func _ready():
    sprite_node = get_node_or_null("AnimatedSprite2D")
    if sprite_node:
        use_sprite = true
        sprite_node.centered = true
        sprite_node.play("Idle")  # required — autoplay in editor is unreliable
```

## Safe Animation Switching

Always guard with `has_animation()` to handle partial setups:

```gdscript
func _process(delta):
    if use_sprite and sprite_node:
        var wanted = "Idle"
        if death_anim_timer > 0:         wanted = "Death"
        elif flash_timer > 0:            wanted = "Take Hit"
        elif attack_anim_timer > 0:      wanted = current_attack_anim  # NOT randi() each frame
        elif velocity.length() > 0.1:    wanted = "Run"
        elif current_hp < max_hp * 0.3:  wanted = "Fall"

        if wanted != sprite_node.animation and \
           sprite_node.sprite_frames and \
           sprite_node.sprite_frames.has_animation(wanted):
            sprite_node.play(wanted)
```

## Flickering Fixes

### 1. Pick Attack Animation ONCE Per Swing

```gdscript
# BAD — randi() evaluated EVERY FRAME during attack, flickers A/B:
wanted = "Attack1" if randi() % 2 == 0 else "Attack2"

# GOOD — pick once when attack starts:
var current_attack_anim: String = "Attack1"

func do_attack(dir: Vector2):
    current_attack_anim = "Attack1" if randi() % 2 == 0 else "Attack2"
    attack_anim_timer = 0.9

# Then in _process:
wanted = current_attack_anim  # stable for the whole swing
```

### 2. Animation Hysteresis (Run ↔ Idle)

When the player briefly stops (between attack cycles), don't flicker to Idle:

```gdscript
var anim_hysteresis: float = 0.0

# In _process, after calculating wanted:
if wanted == "Idle" and sprite_node.animation == "Run":
    anim_hysteresis += delta
    if anim_hysteresis < 0.25:
        wanted = "Run"  # keep running for 0.25s after stopping
else:
    anim_hysteresis = 0.0
```

### 3. Flip Direction Hysteresis

Prevents rapid left-right flipping from velocity jitter:

```gdscript
var flip_hysteresis: float = 0.0

# In _process:
var wanted_flip = sprite_node.flip_h
if velocity.length() > 0.1:
    wanted_flip = velocity.x < 0
elif attack_anim_timer > 0:
    wanted_flip = attack_anim_dir.x < 0

if wanted_flip != sprite_node.flip_h:
    flip_hysteresis += delta
    if flip_hysteresis >= 0.2:
        sprite_node.flip_h = wanted_flip
        flip_hysteresis = 0.0
else:
    flip_hysteresis = 0.0
```

### 4. Stop Movement During Attack

Prevents Run animation from interrupting Attack:

```gdscript
var attack_lock: float = 0.0

func _process(delta):
    attack_lock = max(0.0, attack_lock - delta)

func _physics_process(_delta):
    if attack_lock > 0:
        velocity = Vector2.ZERO
        move_and_slide()
        return
    # ... normal AI movement ...

func do_attack(dir: Vector2):
    attack_lock = attack_cooldown + 0.1  # locked for full cooldown
```

### 5. Hold Animation During Cooldown

Between attack animation ending and next attack, DON'T switch to Idle:

```gdscript
# In animation switching:
if attack_anim_timer > 0:
    wanted = current_attack_anim
elif attack_lock > 0:
    wanted = sprite_node.animation  # hold current frame during cooldown
elif velocity.length() > 0.1:
    wanted = "Run"
```

## Timing

| Parameter | Value | Effect |
|-----------|-------|--------|
| `attack_cooldown` | 1.1 | Attack every 1.1s |
| `attack_anim_timer` | 0.9 | Animation visible for 0.9s |
| `attack_lock` | cooldown + 0.1 | Locked in place entire cycle |
| `Take Hit` flash_timer | 0.04 | Brief hit flash, no animation switch |
| flip_hysteresis | 0.2s | Wait before flipping direction |
| anim_hysteresis | 0.25s | Stay in Run after brief stop |

## Attack Animation Duration

`attack_anim_timer` controls how long the attack visual lasts:
- `0.15s` → only ~1 frame plays at 60fps, looks like a flicker
- `0.5s` → ~30 frames, enough for partial sprite sheet display
- `0.9s` → matches most attack animations (7 frames at speed 7.0 ≈ 1s)

Set in `do_attack()`:
```gdscript
func do_attack(dir: Vector2 = Vector2.RIGHT):
    attack_timer = attack_cooldown
    attack_anim_timer = 0.9       # long enough for partial playback
    attack_anim_dir = dir
    attack_lock = attack_cooldown + 0.1
    current_attack_anim = "Attack1" if randi() % 2 == 0 else "Attack2"
```

## DO NOT Override User's SpriteFrames

If the user configured sprite frames in the editor, don't replace them:

```gdscript
# BAD — replaces what user set up in editor:
sprite_node.sprite_frames = my_programmatic_frames

# GOOD — just detect and use their setup:
if sprite_node.sprite_frames:
    sprite_node.play("Idle")
```

## Take Hit Animation — Optional

When Take Hit plays during combat, it can interfere with attack flow. Either:
- Keep it: set `flash_timer` to match enemy hit_cooldown (0.4s) so it plays fully
- Disable it: remove the `elif flash_timer > 0` branch from animation switching
