# Graph Report - .  (2026-07-04)

## Corpus Check
- Corpus is ~42,978 words - fits in a single context window. You may not need a graph.

## Summary
- 165 nodes · 180 edges · 16 communities (10 shown, 6 thin omitted)
- Extraction: 77% EXTRACTED · 23% INFERRED · 0% AMBIGUOUS · INFERRED: 42 edges (avg confidence: 0.84)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_GitNexus File Tracking|GitNexus File Tracking]]
- [[_COMMUNITY_Player Animation System|Player Animation System]]
- [[_COMMUNITY_Arena and Dungeon Tiles|Arena and Dungeon Tiles]]
- [[_COMMUNITY_Game Economy and UI|Game Economy and UI]]
- [[_COMMUNITY_GitNexus Code Analysis|GitNexus Code Analysis]]
- [[_COMMUNITY_GitNexus Repository Metadata|GitNexus Repository Metadata]]
- [[_COMMUNITY_Graphify File Detection|Graphify File Detection]]
- [[_COMMUNITY_GitNexus Engine Capabilities|GitNexus Engine Capabilities]]
- [[_COMMUNITY_Godot Development Knowledge|Godot Development Knowledge]]
- [[_COMMUNITY_Graphify and Automation|Graphify and Automation]]
- [[_COMMUNITY_Setup Script|Setup Script]]
- [[_COMMUNITY_GitNexus Parse Cache|GitNexus Parse Cache]]
- [[_COMMUNITY_Godot 4 Scene Development|Godot 4 Scene Development]]
- [[_COMMUNITY_Camera System|Camera System]]
- [[_COMMUNITY_Game Icon|Game Icon]]
- [[_COMMUNITY_Tile Map Layer|Tile Map Layer]]

## God Nodes (most connected - your core abstractions)
1. `fileHashes` - 33 edges
2. `Hermes Game Project` - 14 edges
3. `GitNexus MCP Code Intelligence` - 14 edges
4. `Player CharacterBody2D` - 8 edges
5. `stats` - 7 edges
6. `RF Catacombs Tileset` - 7 edges
7. `files` - 6 edges
8. `Graphify Knowledge Graph Tool` - 6 edges
9. `vectorSearch` - 5 edges
10. `Godot 4.7 Engine` - 5 edges

## Surprising Connections (you probably didn't know these)
- `Hero Attack Animation` --conceptually_related_to--> `Attack Animation System`  [INFERRED]
  assets/Hero Knight/Sprites/Attack.png → .hermes.md
- `systematic-debugging Skill` --semantically_similar_to--> `GitNexus Debugging Skill`  [INFERRED] [semantically similar]
  .hermes/skills/software-development/systematic_debugging/SKILL.md → .claude/skills/gitnexus/debugging/SKILL.md
- `Graphify AST Extraction` --conceptually_related_to--> `GitNexus MCP Code Intelligence`  [INFERRED]
  .hermes/skills/graphify/SKILL.md → AGENTS.md
- `Hermes Game Project` --references--> `GDScript Language`  [INFERRED]
  .hermes.md → .godot-4-game-dev/SKILL.md
- `godot-engine-docs Skill` --references--> `Godot 4.7 Engine`  [INFERRED]
  .hermes/skills/software-development/godot_engine_docs/SKILL.md → .hermes.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Game Combat Loop** — player_char_body_2d, enemy_system, attack_animation_sys, arena_system, wave_system [INFERRED 0.85]
- **Godot Animation System** — animated_sprite_2d, attack_animation_sys, anim_hysteresis, flip_hysteresis, attack_lock [INFERRED 0.90]
- **Developer Workflow Pipeline** — code_planner_agent, deep_worker_agent, code_reviewer_agent, ultrawork_agent, gitnexus_mcp [INFERRED 0.85]
- **Hero Knight Animation Set** — hero_attack_anim, hero_idle_anim, hero_run_anim, hero_jump_anim, hero_fall_anim, hero_death_anim, hero_take_hit_anim [EXTRACTED 1.00]
- **RF Catacombs Dungeon Tileset** — candle_a_anim, candle_b_anim, torch_anim, spike_traps, decorative_tiles, main_level_build [EXTRACTED 1.00]
- **Economy Loop** — shard_currency, shop_system, inventory_system, gear_equipment, currency_shop_patterns [INFERRED 0.80]
- **Godot Development Skillset** — godot_autobattler_skill, godot_4_game_dev_skill, godot_engine_docs_skill, godot_project_setup_skill, godot_4_animation_troubleshooting [INFERRED 0.90]

## Communities (16 total, 6 thin omitted)

### Community 0 - "GitNexus File Tracking"
Cohesion: 0.06
Nodes (33): fileHashes, AGENTS.md, arena_manager.tscn, CLAUDE.md, Game.tscn, godot-copy-all-errors-5ab5055222311666b16982270e1fac051cdd17aa/addons/copy_all_errors/plugin.cfg, godot-copy-all-errors-5ab5055222311666b16982270e1fac051cdd17aa/addons/copy_all_errors/plugin.gd, godot-copy-all-errors-5ab5055222311666b16982270e1fac051cdd17aa/addons/copy_all_errors/plugin.gd.uid (+25 more)

### Community 1 - "Player Animation System"
Cohesion: 0.13
Nodes (18): Animation Hysteresis (0.25s), AnimatedSprite2D Pattern, Attack Animation System, Attack Lock Cooldown, Flip Hysteresis (0.2s), godot-4-animation-troubleshooting Skill, Hero Attack Animation, Hero Death Animation (+10 more)

### Community 2 - "Arena and Dungeon Tiles"
Cohesion: 0.13
Nodes (15): Arena Bounds (60-1100 x 130-640), Arena System, Candle A Animation, Candle B Animation, Death Respawn System, Decorative Tiles, Enemy Cast Pattern, Enemy System (+7 more)

### Community 3 - "Game Economy and UI"
Cohesion: 0.20
Nodes (14): Action Bar, CanvasLayer Pattern, Coding Nexus Agent Profile, Currency and Shop Click Patterns, GDScript Language, Gear/Equipment System, Hermes Game Project, HUD System (+6 more)

### Community 4 - "GitNexus Code Analysis"
Cohesion: 0.21
Nodes (14): Code Planner Agent, Code Review Quality Gate, Code Reviewer Agent, Context Symbol Analysis, Detect Changes Workflow, GitNexus CLI Skill, GitNexus Debugging Skill, GitNexus Exploring Skill (+6 more)

### Community 5 - "GitNexus Repository Metadata"
Cohesion: 0.14
Nodes (13): branch, cacheKeys, indexedAt, lastCommit, repoPath, schemaVersion, stats, communities (+5 more)

### Community 6 - "Graphify File Detection"
Cohesion: 0.14
Nodes (13): files, code, document, image, paper, video, graphifyignore_patterns, needs_graph (+5 more)

### Community 7 - "GitNexus Engine Capabilities"
Cohesion: 0.17
Nodes (12): capabilities, fts, graph, vectorSearch, provider, status, provider, status (+4 more)

### Community 8 - "Godot Development Knowledge"
Cohesion: 0.18
Nodes (11): Autobattler Architecture Overview, Collision and Animation Troubleshooting, Collision and Z-Order Patterns, Combat Patterns, Equipment Patterns, Godot 4.7 Engine, godot-4-game-dev Skill, godot-autobattler Skill (+3 more)

### Community 9 - "Graphify and Automation"
Cohesion: 0.22
Nodes (9): Deep Worker Agent, Graphify AST Extraction, graphify-out Graph Output, Graphify Query (BFS/DFS), GRAPH_REPORT.md Audit Report, Graphify Semantic Extraction, Graphify Knowledge Graph Tool, Ultrawork Agent (OmO Pipeline) (+1 more)

## Knowledge Gaps
- **98 isolated node(s):** `repoPath`, `lastCommit`, `indexedAt`, `branch`, `files` (+93 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Hermes Game Project` connect `Game Economy and UI` to `Player Animation System`, `Arena and Dungeon Tiles`, `GitNexus Code Analysis`, `Godot Development Knowledge`, `Graphify and Automation`?**
  _High betweenness centrality (0.172) - this node is a cross-community bridge._
- **Why does `fileHashes` connect `GitNexus File Tracking` to `GitNexus Repository Metadata`?**
  _High betweenness centrality (0.099) - this node is a cross-community bridge._
- **Why does `Player CharacterBody2D` connect `Player Animation System` to `Arena and Dungeon Tiles`, `Game Economy and UI`?**
  _High betweenness centrality (0.089) - this node is a cross-community bridge._
- **Are the 10 inferred relationships involving `Hermes Game Project` (e.g. with `Action Bar` and `Arena System`) actually correct?**
  _`Hermes Game Project` has 10 INFERRED edges - model-reasoned connections that need verification._
- **Are the 2 inferred relationships involving `GitNexus MCP Code Intelligence` (e.g. with `Code Reviewer Agent` and `Graphify AST Extraction`) actually correct?**
  _`GitNexus MCP Code Intelligence` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Are the 2 inferred relationships involving `Player CharacterBody2D` (e.g. with `Hermes Game Project` and `Hero Knight Character`) actually correct?**
  _`Player CharacterBody2D` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `repoPath`, `lastCommit`, `indexedAt` to the rest of the system?**
  _105 weakly-connected nodes found - possible documentation gaps or missing edges._