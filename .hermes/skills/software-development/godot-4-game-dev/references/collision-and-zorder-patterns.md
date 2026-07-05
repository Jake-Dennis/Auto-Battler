# Collision System Patterns

## Why Collision Shapes Matter

`CharacterBody2D` without `CollisionShape2D` does NOT push other bodies. In auto-battlers, this causes:
- Player and enemies overlap completely
- Distance calculations jitter (flee/seek rapidly alternate)
- Animation "spazzing" as AI state flips every frame
- Attack hit detection unreliable (distance-based check flickers)

## Adding Collision Shapes in Code

### Player (fixed radius)

```gdscript
func _ready():
    var shape = CollisionShape2D.new()
    var circle = CircleShape2D.new()
    circle.radius = radius
    shape.shape = circle
    add_child(shape)
```

### Enemy (randomized radius)

```gdscript
func _ready():
    radius = 12.0 + (rng.randf() * 12.0)
    var shape = CollisionShape2D.new()
    var circle = CircleShape2D.new()
    circle.radius = radius
    shape.shape = circle
    add_child(shape)
```

**Order matters!** Randomize radius before creating the collision shape.

## Trade-offs: Collision Shapes vs Distance Checks

Collision shapes fix overlap but introduce push jitter:

| Approach | Issue |
|----------|-------|
| No collision shapes | Player/enemies overlap → distance contact works but AI distance calc jitters |
| With collision shapes | Physics pushes entities → velocity.x oscillates → flip_h flickers |

### Mitigation Strategies

**Option A: Collision shapes + flip hysteresis**
```gdscript
var flip_hysteresis: float = 0.0
if wanted_flip != sprite_node.flip_h:
    flip_hysteresis += delta
    if flip_hysteresis >= 0.2:
        sprite_node.flip_h = wanted_flip
        flip_hysteresis = 0.0
else:
    flip_hysteresis = 0.0
```

**Option B: No collision shapes (distance-based only)**
```gdscript
if global_position.distance_to(enemy.global_position) < radius + enemy.radius + 5.0:
    take_damage(enemy.damage)
```

Simpler, avoids physics jitter. Entities pass through visually but for top-down auto-battlers this is fine.

**Option C: Shapes + stop during attacks**
```gdscript
var attack_lock: float = 0.0
func _physics_process(_delta):
    if attack_lock > 0:
        velocity = Vector2.ZERO; move_and_slide(); return
```

## TileMapLayer Z-Order Issue

TileMapLayer renders ON TOP of siblings by default. Fix:

```gdscript
func _ready():
    z_index = 1  # push player above tilemap
```

### Camera + Arena Alignment

Keep arena boundaries within visible area between HUD and action bar:

```gdscript
const ARENA_LEFT = 60.0
const ARENA_RIGHT = 1100.0
const ARENA_TOP = 130.0     # below top HUD panel
const ARENA_BOTTOM = 640.0  # above bottom action bar

func _ready():
    $Camera2D.position = Vector2(580, 385)
```

## Portal Position Clamping

Always clamp portal spawn positions to arena bounds to prevent them spawning outside the visible area:

```gdscript
func spawn_portal():
    var pos = player.global_position + Vector2(120, 0)
    pos.x = clampf(pos.x, ARENA_LEFT + 40, ARENA_RIGHT - 40)
    pos.y = clampf(pos.y, ARENA_TOP + 40, ARENA_BOTTOM - 40)
    portal.global_position = pos
```
```
