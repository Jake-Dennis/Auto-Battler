# Floor Selector & CanvasLayer Anchor Pitfalls

## Floor Selector Flow

```
Login → _on_logged_in() → _show_floor_selector() → 
  floor_select_screen.gd (CanvasLayer, layer=10) →
  _on_floor_selected(floor) → _wire_up_game()
```

Unlocked floors = `max(1, max(saved.max_wave, saved.current_wave))`. 
Save `max_wave` separately to track highest floor ever reached.

## CanvasLayer anchor_left Default

In Godot 4, `Control.anchor_left` defaults to `0` (left edge of parent). 
When you set `anchor_right = 1.0` without also setting `anchor_left = 1.0`,
the element stretches from screen-left to screen-right plus offsets.
This caused the right panel's semi-transparent dark background to cover 
the entire screen, making left-panel stats appear "under" something transparent.

**Always pair anchor_left and anchor_right when right-aligning.**
