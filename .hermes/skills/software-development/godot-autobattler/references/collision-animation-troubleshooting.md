# Collision & Animation Troubleshooting

## Collision Shapes Cause Velocity Jitter

Adding `CollisionShape2D` (CircleShape2D) to player and enemies so they physically push each other via `move_and_slide()` causes MORE problems than it solves:

- **Velocity jitter**: Multiple enemies pushing from different directions makes `velocity.x` oscillate rapidly, triggering `flip_h` flickering and Run/Idle animation stutter
- **No functional benefit**: Contact damage already uses distance checks (`radius + enemy.radius + 5.0`) — physics collision is redundant

**Solution:** Remove CollisionShape2D from both player and enemies. The CharacterBody2D warnings about missing shapes are harmless.

## Fix: Collision Shape Removal

```gdscript
# player.gd _ready() — remove this:
# var shape = CollisionShape2D.new()
# var circle = CircleShape2D.new()
# circle.radius = radius
# shape.shape = circle
# add_child(shape)
```

Same pattern for enemy.gd.

## Animation Flicker Hierarchical Debugging

When animations flicker, apply fixes in this order — each targets a different root cause:

| # | Fix | Target |
|---|-----|--------|
| 1 | `attack_cooldown > attack_anim_timer` | Attack restarts mid-play |
| 2 | `attack_lock` stops movement | Run competing with Attack |
| 3 | `anim_hysteresis` for Run→Idle | Brief stops between attacks |
| 4 | `current_attack_anim` (no per-frame randi) | Attack1/Attack2 per-frame flip |
| 5 | Hold animation during cooldown | Attack→Idle→Attack cycle |
| 6 | `flip_hysteresis` for direction | Left-right velocity jitter |
| 7 | Remove collision shapes | Physics push causing #6 |

## Progressive Disable Strategy

When a sprite-based player is invisible, disable features one at a time to isolate:

1. **Fall back to `_draw()` circles** — set `use_sprite = false`, ensure `queue_redraw()` runs
2. **Force `z_index = 1`** — tilemap layers render on z=0
3. **Add visible marker** — 3x radius circle, bright color, print in `_draw()`
4. **Check Output panel** — look for texture load errors, missing animation errors
5. **Restart Godot** — clears stale compiled script cache
6. **Verify `.tscn` file has the node** — `get_node_or_null("AnimatedSprite2D")`
