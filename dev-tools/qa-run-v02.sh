#!/usr/bin/env bash
# Usage: dev-tools/qa-run-v02.sh /path/to/actual-v0.1-project
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
legacy="$(cd "$1" && pwd)"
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
godot --headless --script res://tests/test_v02_state.gd > evidence/v02-state.log 2>&1
godot --headless --script res://tests/test_v02_world.gd > evidence/v02-world.log 2>&1
godot --headless res://tests/test_v02_hud.tscn > evidence/v02-hud.log 2>&1
godot --headless --path "$legacy" --editor --import --quit > evidence/v01-import.log 2>&1
godot --headless --path "$legacy" --script res://tests/test_save_restart.gd -- write > evidence/v01-migration-source.log 2>&1
for mode in migrate read-v2 recover; do godot --headless --script res://tests/test_v02_migration.gd -- "$mode" > "evidence/v02-migration-$mode.log" 2>&1; done
godot --headless --path "$legacy" --script res://tests/test_save_restart.gd -- write > evidence/legacy-title-source.log 2>&1
cp "$XDG_DATA_HOME/Fusheng/restart-isolated-test.save" "$XDG_DATA_HOME/Fusheng/fusheng_v01.save"
godot --headless --script res://tests/test_v02_legacy_title.gd > evidence/legacy-title.log 2>&1
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/capture_v02.gd > evidence/capture.log 2>&1
