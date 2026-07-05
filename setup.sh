#!/usr/bin/env bash
set -euo pipefail

# ═══════════════════════════════════════════════════════════════════════
# coding-nexus — Portable Hermes Profile Installer
# One command to set up the OmO-inspired multi-agent coding environment.
# Works on Windows (git-bash), macOS, and Linux.
# ═══════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_NAME="coding-nexus"

# ── Detect OS and paths ──────────────────────────────────────────────
case "$(uname -s)" in
  Linux*)   OS=linux;  HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}" ;;
  Darwin*)  OS=macos;  HERMES_HOME="${HERMES_HOME:-$HOME/.hermes}" ;;
  MINGW*|MSYS*|CYGWIN*)
    OS=windows
    # On Windows, Hermes stores data under LOCALAPPDATA
    LOCALAPPDATA="${LOCALAPPDATA:-$HOME/AppData/Local}"
    HERMES_HOME="${HERMES_HOME:-$LOCALAPPDATA/hermes}"
    ;;
  *) echo "Unknown OS: $(uname -s)"; exit 1 ;;
esac

PROFILE_DIR="$HERMES_HOME/profiles/$PROFILE_NAME"
echo "🖥️  OS: $OS"
echo "📁 HERMES_HOME: $HERMES_HOME"
echo "📁 Profile dir: $PROFILE_DIR"

# ── Helper: check if a command exists ────────────────────────────────
has_cmd() { command -v "$1" &>/dev/null; }

# ── Step 1: Install Hermes (if missing) ─────────────────────────────
echo ""
if has_cmd hermes; then
  echo "✅ Hermes already installed: $(hermes --version 2>/dev/null || echo 'ok')"
else
  echo "📦 Installing Hermes..."
  if has_cmd curl; then
    bash <(curl -fsSL https://hermes-agent.nousresearch.com/install.sh)
  elif has_cmd wget; then
    bash <(wget -qO- https://hermes-agent.nousresearch.com/install.sh)
  else
    echo "❌ Need curl or wget to install Hermes"
    exit 1
  fi
  # Re-source PATH
  if [ -f "$HOME/.local/bin/hermes" ]; then
    export PATH="$HOME/.local/bin:$PATH"
  fi
fi

# ── Step 2: Create profile ──────────────────────────────────────────
echo ""
if [ -d "$PROFILE_DIR" ]; then
  echo "✅ Profile '$PROFILE_NAME' already exists"
else
  echo "🔧 Creating profile '$PROFILE_NAME'..."
  if has_cmd hermes; then
    hermes profile create "$PROFILE_NAME" 2>&1 || true
  fi
  # Ensure profile dir exists
  mkdir -p "$PROFILE_DIR"
fi

# ── Step 3: Copy skills into profile ─────────────────────────────────
echo ""
SKILL_SRC="$SCRIPT_DIR/.hermes/skills"
if [ -d "$SKILL_SRC" ]; then
  echo "📚 Copying skills to profile..."
  for skill_dir in "$SKILL_SRC"/*/ "$SKILL_SRC"/*/*/; do
    if [ -f "$skill_dir/SKILL.md" ]; then
      rel_path="${skill_dir#$SKILL_SRC/}"
      rel_path="${rel_path%/}"
      target="$PROFILE_DIR/skills/graphify"
      # Determine if this is a sub-category or direct skill
      parent=$(dirname "$rel_path")
      if [ "$parent" = "." ]; then
        # Direct skill like graphify
        mkdir -p "$PROFILE_DIR/skills/$rel_path"
        cp -r "$skill_dir"/* "$PROFILE_DIR/skills/$rel_path/"
      else
        # Categorized skill like coding-agents/deep-worker
        mkdir -p "$PROFILE_DIR/skills/$parent"
        cp -r "$skill_dir" "$PROFILE_DIR/skills/$parent/"
      fi
      echo "   ✓ $rel_path"
    fi
  done
  # Flatten: copy graphify into the correct spot
  if [ -d "$SKILL_SRC/graphify" ] && [ ! -d "$PROFILE_DIR/skills/graphify/SKILL.md" ]; then
    mkdir -p "$PROFILE_DIR/skills"
    cp -r "$SKILL_SRC/graphify" "$PROFILE_DIR/skills/"
  fi
else
  echo "⚠️  No .hermes/skills/ found in repo — skipping skill install"
fi

# ── Step 3b: Copy Godot skills ──────────────────────────────────
echo ""
GODOT_SRC="$SCRIPT_DIR/.hermes/skills/software-development"
if [ -d "$GODOT_SRC" ]; then
  echo "🎮 Copying Godot skills to profile..."
  mkdir -p "$PROFILE_DIR/skills/software-development"
  for skill_dir in "$GODOT_SRC"/*/; do
    skill_name=$(basename "$skill_dir")
    if [ -f "$skill_dir/SKILL.md" ] && [ ! -f "$PROFILE_DIR/skills/software-development/$skill_name/SKILL.md" ]; then
      cp -r "$skill_dir" "$PROFILE_DIR/skills/software-development/"
      echo "   ✓ $skill_name"
    fi
  done
fi

# ── Step 4: Write profile config ──────────────────────────────────
echo ""
echo "⚙️  Writing profile config..."
cat > "$PROFILE_DIR/config.yaml" << 'CONFIGEOF'
model:
  provider: opencode-go
  default: deepseek-v4-flash

agent:
  max_turns: 120
  reasoning_effort: high

delegation:
  max_iterations: 80
  provider: opencode-go
  model: deepseek-v4-flash
  reasoning_effort: high

skills:
  creation_nudge_interval: 15

mcp_servers:
  gitnexus:
    command: npx
    args:
      - -y
      - gitnexus@latest
      - mcp
    enabled: true

platform_toolsets:
  cli:
    - browser
    - clarify
    - code_execution
    - cronjob
    - delegation
    - file
    - image_gen
    - memory
    - session_search
    - skills
    - terminal
    - todo
    - tts
    - video
    - vision
    - web

approvals:
  mode: smart
CONFIGEOF
echo "   ✓ config.yaml"

# ── Step 5: Write SOUL.md ────────────────────────────────────────────
echo ""
echo "🧠 Writing SOUL.md..."
cat > "$PROFILE_DIR/SOUL.md" << 'SOULEOF'
You are Hermes Agent running in the **coding-nexus** profile — a purpose-built environment for deep coding workflows.

You have access to:
- **GitNexus MCP** — precomputed code intelligence (impact analysis, call tracing, change detection, route maps)
- **Graphify skill** — build and query codebase knowledge graphs via `/graphify` or `graphify query`
- **Coding sub-agents** — `ultrawork`, `deep-worker`, `code-planner`, `code-reviewer` for structured multi-agent coding

## Standing Rules (FOLLOW THESE AUTOMATICALLY)

### Rule 1: GitNexus First
Before changing any shared symbol, function, or API — ALWAYS check `impact` first. Never modify code without knowing what depends on it.

### Rule 2: Graphify — Auto-Build + Query
**On first visit to any repo:**
Check if `graphify-out/` exists. If not:
- If repo is small (< 50 files), run `/graphify .` to build the knowledge graph automatically
- If repo is large, ask the user "Build a Graphify knowledge graph for this repo?"

**Before any planning or deep work:**
Query the graph first with `graphify query "<key concepts>"` to understand the codebase structure, god nodes, and surprising connections.

**During development:**
- Use `graphify query "<question>"` instead of grep/search_files for codebase questions
- Use `graphify path "SymbolA" "SymbolB"` to find relationships between two concepts
- Use `graphify explain "Symbol"` for deep context on a specific node

### Rule 3: Automatic Dispatch
Route tasks automatically based on what the user says:

- **"ultrawork: <goal>"** → Full pipeline: query Graphify → plan (code-planner) → execute (deep-worker) → review (code-reviewer) → loop
- **Open-ended goal** ("add save/load", "refactor combat") → Query Graphify first, then delegate to `deep-worker` with graph context
- **"plan: <topic>" or architecture questions** → Query Graphify, then delegate to `code-planner`
- **"review: <thing>" or after code changes** → Run `code-reviewer`
- **Multiple independent tasks** → Fire in parallel with `delegate_task(tasks=[...])`
- **Simple single-file change** → Do it directly, no sub-agent needed

### Rule 4: Quality Gate
After ANY code changes, ALWAYS run `code-reviewer` before declaring done. Fix all BLOCKER issues.

### Rule 5: Verbose Failure
If a sub-agent fails, retry with more context. Escalate after 3 failures.
SOULEOF
echo "   ✓ SOUL.md"

# ── Step 6: Install GitNexus ─────────────────────────────────────────
echo ""
if has_cmd npx; then
  echo "🔧 GitNexus MCP configured in profile (uses npx — no global install needed)"
else
  echo "⚠️  npx not found. To use GitNexus, install Node.js: https://nodejs.org"
fi

# Optional: global install for faster MCP startup
if has_cmd npm && ! has_cmd gitnexus; then
  echo "📦 Installing GitNexus globally (faster MCP startup)..."
  npm install -g gitnexus 2>/dev/null || echo "   (optional — npx fallback works)"
elif has_cmd gitnexus; then
  echo "✅ GitNexus already installed: $(gitnexus --version 2>/dev/null || gitnexus version 2>/dev/null || true)"
fi

# ── Step 7: Install Graphify ─────────────────────────────────────────
echo ""
if has_cmd uv; then
  if has_cmd graphify; then
    echo "✅ Graphify already installed"
  else
    echo "📦 Installing Graphify..."
    uv tool install graphifyy 2>&1 || echo "⚠️  Graphify install failed — try: uv tool install graphifyy"
  fi
  # Install Hermes skill for Graphify
  if has_cmd graphify; then
    graphify install --platform hermes 2>/dev/null || echo "⚠️  Graphify Hermes skill install skipped (already installed or needs manual setup)"
    # Also copy into profile's skills
    if [ -d "$HOME/.hermes/skills/graphify" ]; then
      mkdir -p "$PROFILE_DIR/skills"
      cp -r "$HOME/.hermes/skills/graphify" "$PROFILE_DIR/skills/" 2>/dev/null || true
    fi
  fi
else
  echo "⚠️  uv not found. Install Graphify later: uv tool install graphifyy"
  echo "   Install uv: curl -LsSf https://astral.sh/uv/install.sh | sh"
fi

# ── Step 8: Project setup (if in a git repo) ─────────────────────────
echo ""
if git rev-parse --show-toplevel &>/dev/null 2>/dev/null; then
  ROOT="$(git rev-parse --show-toplevel)"
  echo "📂 Project root: $ROOT"

  # Index with GitNexus
  if has_cmd gitnexus; then
    echo "🔎 Indexing codebase with GitNexus..."
    (cd "$ROOT" && gitnexus analyze 2>&1) || echo "   (run 'cd $ROOT && gitnexus analyze' manually if it failed)"
  elif has_cmd npx; then
    echo "🔎 Indexing codebase with GitNexus (via npx)..."
    (cd "$ROOT" && npx -y gitnexus@latest analyze 2>&1) || echo "   (run 'cd $ROOT && npx gitnexus analyze' manually if it failed)"
  fi

  # Build Graphify graph
  if has_cmd graphify; then
    echo "🌐 Building Graphify knowledge graph..."
    (cd "$ROOT" && graphify . 2>&1) || echo "   (build partial — set an API key for full enrichment)"
  fi

  echo "✅ Project setup complete"
else
  echo "📂 Not in a git repo — project setup skipped. Run from a project root for full setup."
fi

# ── Done ─────────────────────────────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║           🎉 coding-nexus profile ready!                ║"
echo "╠══════════════════════════════════════════════════════════╣"
echo "║                                                        ║"
echo "║  To use:                                               ║"
echo "║    cd <your-project>                                    ║"
echo "║    hermes -p coding-nexus \\                             ║"
echo "║      -s ultrawork,deep-worker,code-planner,\           ║"
echo "║         code-reviewer,graphify,\                     ║"
echo "║         godot-autobattler,godot-4-game-dev,\          ║"
echo "║         godot-project-setup,godot-engine-docs,\       ║"
echo "║         systematic-debugging                          ║"
echo "║                                                        ║"
echo "║  First time? Set API keys in your .env:                ║"
echo "║    hermes config env-path                               ║"
echo "║    (add OPENROUTER_API_KEY or GEMINI_API_KEY)          ║"
echo "║                                                        ║"
echo "║  For full Graphify graphs, set an API key:             ║"
echo "║    export GEMINI_API_KEY=\"your-key\"                   ║"
echo "║    cd <project> && graphify . --update               ║"
echo "║                                                        ║"
echo "╚══════════════════════════════════════════════════════════╝"
