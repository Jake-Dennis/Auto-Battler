# Hermes Autobattler — Project Reference

**Path:** `C:\Users\JakeP\Documents\hermes-game`
**Wiki:** `~/wiki/concepts/hermes-autobattler.md`

## File Map

| File | Role |
|------|------|
| `Game.tscn` | Main scene (Node2D root) — instanced via `Game.tscn` |
| `player.tscn` | CharacterBody2D + player.gd |
| `arena_manager.tscn` | Node + arena_manager.gd |
| `hud.tscn` | CanvasLayer + hud.gd |
| `scripts/Game.gd` | Wires cross-references, starter gear, wave/portal/shop flow |
| `scripts/player.gd` | Auto-pilot AI (seek/flee/portal), 5-slot equipment, flat shards |
| `scripts/arena_manager.gd` | Enemy spawning, combat ticks, 35% shard drop (weighted rarity) |
| `scripts/enemy.gd` | Red circle chaser AI, randomized stats, hit cooldown |
| `scripts/portal.gd` | Purple portal with pulsing glow + rotating swirl rays |
| `scripts/gear_item.gd` | Data class: slot from suffix, `generate(slot,rarity)` factory, HP/ATK/DEF bonuses, 5 rarities |
| `scripts/shop_screen.gd` | Buy gear with shards or gold — 1 item per rarity tier, floor-based rarity scaling |
| `scripts/action_bar.gd` | Bottom bar with [I]nventory [E]quipment buttons |
| `scripts/inventory_screen.gd` | Interactive equip/unequip overlay (clickable cards), two modes |
| `scripts/hud.gd` | Dark fantasy HUD: HP bar, ATK/DEF, gold, total shards, wave, level/XP |

## Key Stats

| System | Values |
|--------|--------|
| Default player stats | HP:100, ATK:15, DEF:5, Range:85px, Speed:180 |
| Attack cooldown | 0.35s |
| Enemy hit cooldown | 0.4s |
| Equipment slots | 5 (head, chest, weapon, accessory, feet) |
| Wave formula | `3 + (wave × 2)` enemies |
| Max waves | 15 |
| Level-up | `10 + (level × 5)` XP — +20HP, +3ATK, +10spd |
| Gold per kill | `2 + (wave × 0.5)` |
| Shard drop rate | 35% per kill, then weighted: C:35%, U:28%, R:20%, E:12%, L:5% |
| Shop prices (shards) | C:2, U:3, R:4, E:5, L:7 |
| Shop prices (gold) | C:30, U:45, R:60, E:75, L:105 |
| Shop floor scaling | F1-4: all rarities, F5-9: Uncommon+, F10-14: Rare+, F15+: Epic+ |

## Flow

```
Game loads → Starter gear equipped (5 Common items, one per slot)
  → Wave 1 starts → Enemies spawn at edges
  → Player auto-seeks nearest enemy → Auto-attacks in range
  → Contact damage from enemies (0.4s cooldown)
  → Kills drop gold + 35% chance of weighted-rarity shard
  → Kill all enemies → Purple portal appears → Player walks into portal
  → Shop opens: buy gear with shards or gold (auto-buys best affordable after 3s)
  → Item goes to backpack → Press [I] to equip, [E] to see equipment
  → Action bar persists for rest of run
  → Next wave (more enemies, shop quality improves at floors 5/10/15)
  → Die = Game Over | 15 waves = Win
```

## Important Architecture Decisions

### Flat Shards — NOT Nested
`shards` is a flat Dictionary `{"Common": N, "Uncommon": N, ...}`. Do NOT convert to `shards[rarity][tier]` — that breaks all consumers. arena_manager uses `player.shards[rar] += 1`, shop and HUD use `.get(rarity, 0)`.

### 5 Equipment Slots — NOT 14
`SLOT_ORDER`, `SUFFIX_SLOTS`, `equipped_slots`, and the equipment screen all use exactly: head, chest, weapon, accessory, feet. `SUFFIX_SLOTS` maps all suffix strings to these 5. `generate_random()` picks from `SLOT_ORDER`.

### Starter Gear via while-loop
`give_starter_gear()` loops over each slot and re-rolls `generate_random()` until `item.slot == slot AND item.rarity == "Common"`. Works because `SLOT_ORDER` matches `equipped_slots` keys.

### Shop Replaced Gear Selection
The old `gear_selection.gd` (free pick-1-of-3) was replaced by `shop_screen.gd` (buy with currencies). The `gear_selection.gd` file still exists but is no longer referenced.

### Unused Files Removed
`crafting_screen.gd` was removed — it referenced nonexistent methods on Player (`get_shard_tier`, `add_shard`) and used nested shard access that caused parse errors in Godot.
