@echo off
cd /d "%~dp0"

echo ╔══════════════════════════════════════════════╗
echo ║    coding-nexus — Hermes Game                ║
echo ╚══════════════════════════════════════════════╝
echo.

hermes -p coding-nexus -s ultrawork,deep-worker,code-planner,code-reviewer,graphify,godot-autobattler,godot-4-game-dev,godot-project-setup,godot-engine-docs,systematic-debugging

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo ⚠ Hermes not found or failed to start.
    echo   Make sure Hermes is installed and in your PATH.
    echo   Run setup.sh first if this is a new machine.
    pause
)
