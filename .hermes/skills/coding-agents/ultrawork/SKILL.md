---
name: ultrawork
description: "OmO-inspired multi-phase coding workflow — plan → execute (with GitNexus intel) → review → loop until done. Fires specialized sub-agents in parallel and coordinates the full pipeline."
version: 1.0.0
author: Hermes Agent
tags: [coding, workflow, orchestration, delegation, pipeline, gitnexus]
---

# Ultrawork — Multi-Phase Coding Workflow

Translation of OmO's **ultrawork/ulw** concept: one trigger word activates the full pipeline. Plan with intelligence, execute with depth, review with scrutiny, loop until done.

## When to Use

Use this workflow when:
- You need end-to-end feature implementation
- The task has multiple moving parts
- You want strategic planning before execution
- You want quality enforcement after execution
- You want GitNexus code intelligence throughout

## The Flow

```
0. MAP (graphify query) — optional, if graphify-out/ exists
   └─ Read GRAPH_REPORT.md for god nodes, surprising connections
   └─ Use graphify query "<concept>" for structured codebase questions
   └─ Produces: codebase map to inform planner and executor

1. PLAN (code-planner sub-agent)
   └─ GitNexus: query + impact + trace for context
   └─ Graphify: query key areas if graph exists
   └─ Produces: structured plan with risk assessment

2. EXECUTE (deep-worker sub-agent OR main agent)
   └─ GitNexus: impact before each change
   └─ Graphify: query relationships during execution
   └─ Produces: working implementation + tests

3. REVIEW (code-reviewer sub-agent)
   └─ Checks: AI slop, error handling, security, tests, consistency
   └─ Produces: issue list with BLOCKER/WARNING/NIT

4. LOOP if needed
   └─ Fix BLOCKER issues → go to step 3
   └─ If fundamental design problem → go to step 1

5. REFRESH graphify graph after major additions
   └─ /graphify . --update to keep knowledge graph current

6. DONE — final summary
```

## Standing Automation Rules

User wants ZERO friction. Follow without being asked:

1. **Graphify on first visit.** Entering a repo without `graphify-out/`? Build the graph with `/graphify .` on small repos, or suggest it on large ones.
2. **Open-ended goal = auto-dispatch.** User says "add save/load" or "refactor combat"? DO NOT ask for clarification. Delegate to `deep-worker` sub-agent automatically. Give it the goal, let it figure out the steps.
3. **Pipeline on "ultrawork: <goal>".** Fire graphify query → planner → executor → reviewer in sequence. Loop on blockers until done. Report final result, not intermediate steps.
4. **Parallel on multiple tasks.** User gives 2+ independent things? Fire `delegate_task(tasks=[...])` in parallel.
5. **Review after every change.** Run `code-reviewer` after any code changes. Fix all BLOCKER issues silently. Escalate only what you couldn't fix.
6. **Simple = direct.** Single-file fix? Do it yourself. No sub-agent overhead.

## How to Invoke

Say `ultrawork: <goal>` and the automation rules above fire the pipeline automatically.

## Reference: Full Architecture Pattern

See `references/architecture-pattern.md` for the complete wiring guide — how profiles, SOUL.md, `.hermes.md`, sub-agent skills, and delegation config connect. Use `templates/profile-soul.md` to reproduce the automation dispatcher in any project.

## Parallel Execution Pattern

For tasks with independent subtasks (e.g., "add auth module + update docs + add tests"):

```
delegate_task(tasks=[
  {goal: "Implement auth module...", context: "Uses FastAPI...", ...},
  {goal: "Update API docs...", context: "OpenAPI spec at...", ...},
  {goal: "Write integration tests...", context: "Pytest with...", ...},
])
```

Run all three in parallel, then review the merged result.

## Graphify Integration

### Auto-Build on First Visit
When entering a repo without `graphify-out/`:
- Small repo (< 50 files) → build automatically with `/graphify .` (if API key is configured)
- Large repo → suggest building and explain the benefit

### Query During Work
Before planning or deep-diving, if a graph exists:
1. Read `graphify-out/GRAPH_REPORT.md` for god nodes, surprising connections, design rationale
2. Use `graphify query "<question>"` for structured answers instead of grepping
3. Use `graphify path "SymbolA" "SymbolB"` to find relationships between concepts

### Refresh After Changes
After adding major features or significant refactoring, run `/graphify . --update` to keep the graph current. The `--update` flag re-extracts only changed files (fast incremental).

## Pitfalls

### Graphify: OpenAI Backend Hardcodes Base URL
Graphify v0.8.13's `--backend openai` uses a hardcoded `https://api.openai.com/v1` base URL. It does NOT honor `OPENAI_BASE_URL` or `OPENAI_API_BASE` environment variables. Only the Ollama backend (`--backend ollama`) supports custom endpoints via `OLLAMA_BASE_URL`.

Workarounds:
- Set a real `OPENAI_API_KEY` to use OpenAI's API
- Set `ANTHROPIC_API_KEY` and use `--backend claude`
- Set `GEMINI_API_KEY` (free tier) — Graphify auto-detects it
- Set `OPENROUTER_API_KEY` — works as an OpenAI-compatible fallback
- Install Ollama locally and use `--backend ollama` with `OLLAMA_BASE_URL`

If no API key is set, Graphify still builds a partial graph (code AST structure, file relationships) but skips semantic enrichment. This is still useful for codebase overview.

### Graphify: Profile Install Path
`graphify install --platform hermes` writes the skill to the DEFAULT profile's skills dir (`~/.hermes/skills/graphify/`). For a non-default profile, manually copy:
```bash
cp -r ~/.hermes/skills/graphify ~/AppData/Local/hermes/profiles/<profile>/skills/graphify
```

### GitNexus: npm 11 Crash
If `npx gitnexus analyze` crashes with `Cannot destructure property 'package'`, install globally:
```bash
npm i -g gitnexus
gitnexus analyze
```

## GitNexus Integration

Throughout the workflow, use GitNexus tools:
- `query` — find relevant symbols and processes before starting
- `impact` — check blast radius before changing shared symbols
- `trace` — trace call paths between changing and affected code
- `detect_changes` — after changes, verify no unexpected side effects
- `context` — 360° view of any touched symbol

## Companion Skills

- `deep-worker` — autonomous execution
- `code-planner` — strategic planning
- `code-reviewer` — quality enforcement
- `graphify` — codebase knowledge graphs
- `systematic-debugging` — when things break
- `requesting-code-review` — pre-commit review gates

## Verification

After ultrawork completes:
1. All BLOCKER issues from review are resolved
2. GitNexus `detect_changes` shows no unexpected impacts
3. Graphify graph is refreshed if significant code was added (`/graphify . --update`)
4. Tests pass
5. A final summary was delivered
