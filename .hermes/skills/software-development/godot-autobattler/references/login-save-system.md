# Local Login/Save System

## File Structure
```
user://saves/<username>.save  — single file per account
```

## Save Data Format (Dictionary via store_var)
```gdscript
{
    "password": "plaintext",
    "gold": 0,
    "shards": {"Common": 0, "Uncommon": 0, "Rare": 0, "Epic": 0, "Legendary": 0},
    "level": 1,
    "xp": 0,
    "current_wave": 0,
    "max_wave": 0,            # highest floor ever reached
    "equipment": {            # slot_name → null or {slot, rarity, name, bonuses}
        "head": null,
        "chest": null,
        "weapon": null,
        "accessory": null,
        "feet": null,
    },
    "inventory": []            # array of {slot, rarity, name, bonuses} dicts
}
```

## Login Screen Pattern

1. Game starts → show `login_screen.gd` CanvasLayer (layer=10)
2. User enters username + password
3. **Login**: Check `FileAccess.file_exists(path)`, verify password match
4. **Register**: Create dir `user://saves/`, write initial data, log in
5. On success, call `on_logged_in.call(username, data)` → Game.gd applies data

## Save on Portal Entry
Auto-save in `_on_portal_entered()` before starting next wave. Store `max_wave = max(saved, current_wave)`.

## Load Equipment from Save
`GearItem` objects can't be serialized by store_var. Store as plain dicts:

```gdscript
# Save:
inv_data.append({"slot": item.slot, "rarity": item.rarity, "name": item.item_name, "bonuses": item.bonuses.duplicate()})

# Load:
var item = GearItem.new()
item.slot = id.slot
item.rarity = id.rarity
item.item_name = id.name
item.color = GearItem.RARITY_COLORS.get(id.rarity, Color.WHITE)
if id.has("bonuses"): item.bonuses = id.bonuses.duplicate()
player.inventory.append(item)
```

## Floor Selector
After login, show `floor_select_screen.gd`. Unlocked floors = `max(1, max_wave)`. Player picks a floor, game starts from there via `restart_from_floor(floor)`.
