# Dark Fantasy UI Theming Reference

## Core Palette for Godot Autobattler

```gdscript
# Base colors
DARK     = Color(0.04, 0.035, 0.05)    # #0a090d — near-black bg
GOLD     = Color(0.55, 0.38, 0.12)     # #8c611e — trim/borders
BLOOD    = Color(0.25, 0.04, 0.03)     # #3f0a07 — HP bar bg
PANEL    = Color(0.08, 0.06, 0.04)     # #140f0a — panel backgrounds
WARM     = Color(0.9, 0.85, 0.75)      # #e6d9bf — body text
CARD_BG  = Color(0.07, 0.055, 0.05)    # #120e0c — item card bg
AFFORD   = Color(0.7, 0.9, 0.3)        # green — affordable price
UNAFFORD = Color(0.35, 0.2, 0.15)      # dark — unaffordable price
HINT     = Color(0.4, 0.35, 0.25)      # dim gold — hint text
```

## HP Bar Color Gradient

```gdscript
var ratio = float(current_hp) / float(max_hp)
# Full HP → bright red, Low HP → dark blood
var r = 0.9 - ratio * 0.6
var g = 0.05 + ratio * 0.3
hp_fill.color = Color(r, g, 0.04)
```

## Unicode Decorations by Purpose

| Purpose | Symbols |
|---------|---------|
| Titles/section headers | `◆`, `◈`, `✦` |
| Currency | `✦` (gold), `◆` (shards) |
| Reroll/action | `⟳` |
| Separators | `═`, `─`, `╌`, `━━━` |
| Combat | `⚔`, `🛡` |
| Death/victory | `☠`, `✧`, `✝` |
| Progression | `🌊`, `🌟` |

## Card Layout Template

```
┌──────────── gold border (2px) ────────────┐
│█ rarity bar (4px, inside border)          │
│ COMMON  ◀ rarity label                    │
│ ───     ◀ unicode separator              │
│ Item Name                                 │
│ +12 HP                                    │
│ +2 ATK                                    │
│ [Head]   ◀ slot tag, dim                 │
│ ───                                       │
│ ◆ 2 Common shards   ◀ green if affordable │
│ ✦ 30 gold           ◀ gold if affordable  │
└───────────────────────────────────────────┘
```
