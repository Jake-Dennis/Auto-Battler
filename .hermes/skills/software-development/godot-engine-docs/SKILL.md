---
name: godot-engine-docs
description: "Full Godot Engine 4.7 documentation as a local searchable markdown knowledge base. 1,590 files covering class API reference (1,079 classes), tutorials, best practices, and engine details."
version: 1.0.0
author: Hermes Agent
license: MIT
platforms: [windows, linux, macos]
metadata:
  hermes:
    tags: [godot, documentation, reference, knowledge-base, gdscript]
    category: software-development
---

# Godot Engine 4.7 Documentation

Full Godot 4.7 docs converted from the official HTML to searchable markdown. Stored at `~/wiki/godot-engine-docs/`.

## How to Use

When you need Godot API info, a method signature, a class property, or a tutorial topic, **search the KB with `search_files`**:

```bash
# Search for a method, property, or concept across all docs
search_files "play()" path="~/wiki/godot-engine-docs" file_glob="*.md"

# Class reference for a specific node
search_files "AnimatedSprite2D" path="~/wiki/godot-engine-docs/classes" file_glob="*.md"

# Tutorial topic
search_files "custom drawing" path="~/wiki/godot-engine-docs/tutorials" file_glob="*.md"

# GDScript-specific docs
search_files "signal" path="~/wiki/godot-engine-docs/tutorials/scripting/gdscript" file_glob="*.md"

# Find a specific class file
search_files "class_*.md" target="files" path="~/wiki/godot-engine-docs/classes"
```

## Directory Structure

```
~/wiki/godot-engine-docs/
├── about/              — Introduction, FAQ, release policy (7 files)
├── classes/            — API reference (1,079 files, one per class)
├── community/          — Contributor guides
├── engine_details/     — Engine internals, rendering, physics
├── getting_started/    — First steps, installation, project setup
└── tutorials/          — Full manual (26 topic areas)
    ├── 2d/             — Custom drawing, 2D sprite animation
    ├── animation/      — Animation system docs
    ├── best_practices/ — Scene organization, node design
    ├── physics/        — Physics bodies, collision, move_and_slide
    ├── scripting/      — GDScript, C#, C++ bindings
    │   └── gdscript/   — GDScript reference, exports, static typing
    ├── ui/             — UI nodes, containers, theming
    └── ...             — 3D, audio, inputs, IO, shaders, etc.
```

## Key Class Reference Files

| Class | Path |
|-------|------|
| Node | `classes/class_node.md` |
| Node2D | `classes/class_node2d.md` |
| CanvasItem | `classes/class_canvasitem.md` |
| CharacterBody2D | `classes/class_characterbody2d.md` |
| AnimatedSprite2D | `classes/class_animatedsprite2d.md` |
| SpriteFrames | `classes/class_spriteframes.md` |
| CanvasLayer | `classes/class_canvaslayer.md` |
| Control | `classes/class_control.md` |
| TileMapLayer | `classes/class_tilemaplayer.md` |
| FileAccess | `classes/class_fileaccess.md` |
| Label | `classes/class_label.md` |
| ColorRect | `classes/class_colorrect.md` |

## Query Patterns

### API Signature Lookup
```
search_files "class_animatedsprite2d" target="files" path="~/wiki/godot-engine-docs/classes"
# Then read the file for method signatures and properties
```

### Property/Method Details
```
search_files "animation_finished" path="~/wiki/godot-engine-docs/classes" file_glob="*.md"
```

### Tutorial Lookup
```
search_files "move_and_slide" path="~/wiki/godot-engine-docs/tutorials" file_glob="*.md"
```

## Source

Scraped from https://docs.godotengine.org/en/stable/ (4.7 branch) on 2026-07-04.
The raw HTML zip (383 MB → 2.1 GB extracted) was converted to ~19 MB of markdown files.
Conversion tool at `~/wiki/convert_docs_fast.py`.

## Known Limitations

- Headerlink anchors () appear in headings — cosmetic, doesn't affect search
- Relative `.html` links between pages are preserved but won't work in markdown readers
- Images are stripped (text content only)
- Some HTML table formatting is rough in the markdown output
