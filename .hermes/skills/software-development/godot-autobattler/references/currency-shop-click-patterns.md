# Currency, Shop, and Click Patterns

## Shard Drop on Enemy Kill (arena_manager.gd)
```gdscript
func _on_enemy_killed(enemy: Enemy):
    enemies_killed += 1
    if is_instance_valid(player):
        # Gold: 2 + (wave * 0.5)
        player.gold += ceil(2 + (current_wave * 0.5))
        # Shard: 35% chance
        if randf() < 0.35:
            var roll = randi() % 100
            var rarity = "Common"
            if roll >= 95: rarity = "Legendary"    # 5%
            elif roll >= 83: rarity = "Epic"       # 12%
            elif roll >= 63: rarity = "Rare"       # 20%
            elif roll >= 35: rarity = "Uncommon"    # 28%
            # else 35% Common
            player.shards[rarity] += 1
```

## Starter Gear (Game.gd)
```gdscript
func give_starter_gear():
    var slots = ["head", "chest", "weapon", "accessory", "feet"]
    for slot in slots:
        var item: GearItem = null
        while item == null or item.slot != slot or item.rarity != "Common":
            item = GearItem.generate_random()
        player.equip_item(item)
```

## Floor-Scaled Shop Rarities
```gdscript
var all_rarities = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
var min_idx = 0
if floor >= 15: min_idx = 3   # Epic+
elif floor >= 10: min_idx = 2  # Rare+
elif floor >= 5: min_idx = 1   # Uncommon+
var rarities = all_rarities.slice(min_idx)

# Pricing per rarity index
var shard_costs = [2, 3, 4, 5, 7]
var shard_cost = shard_costs[min_idx + i]  # i = 0..rarities.size()-1
var gold_cost = shard_cost * 15
```

## Refreshable UI via _ready() recall
```gdscript
func _reroll():
    for child in get_children():
        child.queue_free()
    items_for_sale.clear()
    card_areas.clear()
    countdown = 3.0
    purchased = false
    _ready()
```

## Click Detection for Dynamic UI
```gdscript
var clickable_areas: Array = []

func _input(event):
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var pos = event.position
        for area in clickable_areas:
            if area.rect.has_point(pos):
                _handle_click(area)
                return
        # Click outside → close
        queue_free()
```

## HUD Currency Display
Add a Label named "GoldLabel" in HUD._ready(), then update every _process():
```gdscript
var gl = get_node_or_null("GoldLabel")
if gl:
    var total = 0
    var keys = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]
    for r in keys:
        var val = player_ref.shards.get(r, 0)
        if typeof(val) == TYPE_INT:
            total += val
    gl.text = "✦ %dG  ◆ %d shards" % [player_ref.gold, total]
```
