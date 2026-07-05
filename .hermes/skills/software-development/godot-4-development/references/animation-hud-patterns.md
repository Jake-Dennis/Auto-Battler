# Animation & HUD Patterns (Session Notes)

## Combat Animation Cycle (No Flicker)

### Variables
```
attack_cooldown = 1.1        # Seconds between attacks
attack_anim_timer = 0.9      # Duration to show attack animation
attack_lock = 0.8            # How long player stays locked (no movement)
current_attack_anim =        # Pick Attack1/Attack2 once per swing
```

### Flow
1. `do_attack()` → sets `attack_timer=cooldown`, `attack_anim_timer=0.9`,
   `attack_lock=cooldown+0.1`, picks `current_attack_anim` randomly
2. `_process()` decrements all timers, switches to attack animation
3. `_physics_process()` sets velocity=0 while `attack_lock > 0`
4. After `attack_anim_timer` expires → holds current frame via `attack_lock` check
5. After full cycle → next `can_attack()` = true → repeat

### Animation Priority (in _process)
```
Death > Take Hit > Attack > (cooldown hold) > Run > Fall > Idle
```

### Error History
- **randi() per frame** → flickers between Attack1/Attack2 constantly
- **attack_cooldown < attack_anim_timer** → animation restarts mid-play
- **No attack_lock** → player runs during attack, velocity jitter flips sprite
- **No hysteresis** → brief stops between attacks flicker to Idle then back
- **No has_animation() guard** → crash when animation doesn't exist
- **No flip_hysteresis** → velocity jitter makes sprite spam left/right

## HUD Layout Reference

### Left Panel (280px wide)
```
offset_left=8 → offset_right=288 (from top-left)
  HP bar: 14→282, y=15-31
  ATK/DEF: 14→145, y=35-50
  Gold/Shards: 148→280, y=35-50
  Gear count: 14→280, y=52-68
```

### Right Panel (77px wide)
```
offset_left=-85 → offset_right=-8 (from right edge)
  Level: -78→-42, y=14-30
  XP: -42→-10, y=14-30
```

### Center
```
Wave: -80→80, y=12-34
Enemies: -80→80, y=36-54
```

### User Preferences (HUD)
- Level and XP should be readable size (14/13 font), not tiny
- Both panels should have matching gold top borders
- Panel height should match between left and right
- No long separator lines across the screen
