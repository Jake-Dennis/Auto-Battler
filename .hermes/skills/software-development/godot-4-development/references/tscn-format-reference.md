# Godot 4 TSCN File Format Reference

Scenes are plain text. Every node, script, and property can be authored with `write_file`.

## Header

```gdscript
[gd_scene load_steps=N format=3]
```

- `load_steps` = number of ext_resources + the empty scene slot. Godot uses it for progress reporting. One extra doesn't cause errors.
- `format=3` = Godot 4.x format (Godot 3 used format=2)

## External Resources

```gdscript
[ext_resource type="Script" path="res://scripts/MyScript.gd" id="1"]
[ext_resource type="PackedScene" path="res://child.tscn" id="2"]
```

- `type` is the Godot resource class: `Script`, `PackedScene`, `Texture2D`, etc.
- `path` uses `res://` (project root) always
- `id` is a string used in `ExtResource("1")` references

## Nodes

### Root node
```gdscript
[node name="Root" type="Node2D"]
script = ExtResource("1")
```

### Child of root
```gdscript
[node name="Child" type="Node" parent="."]
script = ExtResource("2")
```

### Grandchild
```gdscript
[node name="Grandchild" type="Sprite2D" parent="Child"]
```

### Property overrides
Set exported properties under the node line (order doesn't matter):
```gdscript
[node name="Player" type="CharacterBody2D" parent="."]
script = ExtResource("2")
position = Vector2(600, 400)
max_hp = 100
attack_damage = 15
defense = 5
```

## Instanced Scenes

Instead of inline nodes, reference another `.tscn` file:
```gdscript
[node name="Player" parent="." instance=ExtResource("2")]
position = Vector2(600, 400)    # Override instanced scene's position
```

The parent scene has `type="PackedScene"` in its ext_resource, not `type="Script"`.

## Property Value Formats

| Type | TSCN representation |
|------|---------------------|
| Vector2 | `Vector2(600, 400)` |
| Color | `Color(0.2, 0.8, 0.2)` or `Color(0.2, 0.8, 0.2, 0.5)` |
| int | `100` |
| float | `85.0` |
| String | `"hello"` |
| bool | `true` / `false` |
| Array | `[1, 2, 3]` |
| Dictionary | `{"key": "value"}` |

## Multiple ExtResources With Same Path

Each ext_resource gets a unique ID. Two nodes can share the same script:
```gdscript
[ext_resource type="Script" path="res://scripts/character.gd" id="1"]

[node name="Player" type="CharacterBody2D" parent="."]
script = ExtResource("1")

[node name="Enemy" type="CharacterBody2D" parent="."]
script = ExtResource("1")
```

## Complete Minimal Example

```gdscript
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/Game.gd" id="1"]

[node name="Game" type="Node2D"]
script = ExtResource("1")
```
