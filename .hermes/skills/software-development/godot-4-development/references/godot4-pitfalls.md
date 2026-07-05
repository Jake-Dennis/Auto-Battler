# Godot 4 GDScript Pitfalls

Exact error messages and fixes encountered during development.

## get_viewport_rect() removed

**Error:** `Parser Error: Function "get_viewport_rect()" not found in base self.`

**Context:** Called on a CanvasLayer or Control node.

**Fix:** Replace everywhere:
```gdscript
# BAD
var vp = get_viewport_rect().size
# GOOD
var vp = get_viewport().get_visible_rect().size
```

**Also affects:** `@onready var viewport_size = get_viewport_rect().size`

## String multiplication removed

**Error:** `Error at (106, 28): Invalid operands to operator *, String and int.`

**Context:** In Godot 4, `"text" * N` for string repetition was removed.

**Fix:**
```gdscript
# BAD
"─" * 50
# GOOD
"─".repeat(50)
```

## const must be compile-time

**Error:** `Parser Error: Assigned value for constant "SUFFIX_LIST" isn't a constant expression.`

**Context:** `const SUFFIX_LIST = SOME_DICT.keys()` — `.keys()` is a runtime method.

**Fix:** Define the list as a literal:
```gdscript
# BAD
const SUFFIX_SLOTS = {"Helm": "head", ...}
const SUFFIX_LIST = SUFFIX_SLOTS.keys()

# GOOD
const SUFFIX_LIST = ["Helm", "Crown", ...]
```

## Integer division warnings

**Warning:** `Integer division. Decimal part will be discarded.`

**Context:** `int / int` triggers a warning because GDScript assumes you meant float division.

**Fix:**
```gdscript
# BAD — warning
xp_reward = 3 + (max_hp / 10)

# GOOD — explicit float-then-floor
xp_reward = 3 + floori(max_hp / 10.0)
```

## Shadowing base class property

**Warning:** `The local function parameter "name" is shadowing an already-declared property in the base class "Node".`

**Context:** `func update_player(name: String, ...)` — `name` is a property on every Node.

**Fix:** Rename parameter to `char_name`, `display_name`, or anything not in Node's built-in properties.

```gdscript
# BAD
func update_player(name: String, hp: int): ...
# GOOD
func update_player(char_name: String, hp: int): ...
```

## Unused parameter warning

**Warning:** `The parameter "item" is never used in the function "_on_gear_selected()". If this is intended, prefix it with an underscore: "_item".`

**Fix:** Prefix unused parameter with `_`:
```gdscript
func _on_gear_selected(_item: GearItem): ...
```

## Unused signal warning

**Warning:** `The signal "entered" is declared but never explicitly used in the class.`

**Fix:** Remove the signal declaration if it's never connected or emitted:
```gdscript
# BAD
signal entered()   # never connected or emitted

# GOOD — just delete the line
```

## Class referenced as field type but not loaded

**Potential issue:** When using `@export var player: Character` where `Character` is a `class_name` in another script, Godot must load that script first. Since `class_name` scripts are auto-loaded on project start, this usually works. But for dynamic `load("...").new()` instances, `@export` annotations are just type hints — assign values in code.

## `@onready` references

- `@onready var player = $Player` resolves AFTER the node enters the scene tree
- Children's `_ready()` runs BEFORE parent's `_ready()`
- `@onready` vars are set before the parent's `_ready()` — safe to use in parent's `_ready()`
