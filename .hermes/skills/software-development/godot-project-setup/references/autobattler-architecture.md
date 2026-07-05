# Autobattler Architecture Reference

Key patterns learned while building the Hermes Autobattler (Godot 4.7)

## Scene Tree Structure

```
Game (Node2D) — Game.gd
├── Camera2D
├── Player (CharacterBody2D) — player.tscn / player.gd
├── ArenaManager (Node) — arena_manager.tscn / arena_manager.gd
└── HUD (CanvasLayer) — hud.tscn / hud.gd
```

## Auto-Battle AI Flow

```
Every _physics_process:
  1. If portal_target is active → seek portal (overrides combat)
  2. Find nearest alive enemy within 600px
  3. If none: stand still
  4. If 2+ enemies within flee_distance (40px): flee away from cluster
  5. If HP < 30% and 1 enemy close: flee
  6. Otherwise: seek nearest enemy
```

## Combat Tick (in arena_manager _process)

```
Every frame:
  1. If player.can_attack() and enemy in range → deal damage
  2. For each alive enemy: if touching player → deal damage (0.4s cooldown per enemy)
  3. If all enemies killed and spawned → emit wave_completed
```

## Wave Progression

```
enemies = 3 + (wave_number * 2)
spawn_radius = 450 + (wave_number * 30)
stagger = 0.12s per enemy
```

## Drop System (per kill)

```
gold = ceil(2 + (wave * 0.5))
shard chance = 35%
  Common(35%) Uncommon(28%) Rare(20%) Epic(12%) Legendary(5%)
```

## Shop Pricing

| Rarity | Shards | Gold |
|--------|--------|------|
| Common | 2 | 30 |
| Uncommon | 3 | 45 |
| Rare | 4 | 60 |
| Epic | 5 | 75 |
| Legendary | 7 | 105 |

Floor scaling: floors 5+ remove Common, 10+ remove Uncommon, 15+ remove Rare.

## Equipment Slot Alignment

All of these MUST use the same 5 slot names:
- `gear_item.gd` → `SUFFIX_SLOTS` values
- `player.gd` → `equipped_slots` keys
- `inventory_screen.gd` → `slot_order` in equipment mode
- `Game.gd` → starter gear slot list

Slots: `head`, `chest`, `weapon`, `accessory`, `feet`
