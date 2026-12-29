#!/usr/bin/env bash
# Reproducible Linux QA with isolated user data, clean import and real rendering.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
cd "$here"
TMPROOT="$(mktemp -d)"
trap 'rm -rf "$TMPROOT"' EXIT
export XDG_DATA_HOME="$TMPROOT/data"
export XDG_CACHE_HOME="$TMPROOT/cache"
export XDG_CONFIG_HOME="$TMPROOT/config"
mkdir -p "$XDG_DATA_HOME/Fusheng" "$XDG_CACHE_HOME" "$XDG_CONFIG_HOME" evidence
godot --headless --editor --import --quit > evidence/import.log 2>&1
godot --headless --script res://tests/test_game_state.gd > evidence/state.log 2>&1
godot --headless --script res://tests/test_save_restart.gd -- write > evidence/restart-write.log 2>&1
godot --headless --script res://tests/test_save_restart.gd -- read > evidence/restart-read.log 2>&1
godot --headless --script res://tests/test_menu_flow.gd > evidence/menu.log 2>&1
godot --headless res://tests/hud_smoke.tscn > evidence/hud.log 2>&1
godot --headless res://tests/world_smoke.tscn > evidence/world.log 2>&1
godot --headless --script res://tests/test_integration.gd > evidence/integration.log 2>&1
godot --headless --script res://tests/test_ambience.gd > evidence/ambience.log 2>&1
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/capture_runtime.gd > evidence/capture.log 2>&1
