#!/usr/bin/env bash
# Usage: qa-run-v05.sh /path/to/delivered-v01 /path/to/delivered-v02 /path/to/delivered-v03 /path/to/delivered-v04
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
v1="$(cd "$1" && pwd)"; v2="$(cd "$2" && pwd)"; v3="$(cd "$3" && pwd)"; v4="$(cd "$4" && pwd)"
cd "$here"
TMPROOT="$(mktemp -d)"
trap 'rm -rf "$TMPROOT"' EXIT
export XDG_DATA_HOME="$TMPROOT/data" XDG_CACHE_HOME="$TMPROOT/cache" XDG_CONFIG_HOME="$TMPROOT/config"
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
godot --headless --script res://tests/test_v02_state_regression_v5.gd > evidence/v02-state.log 2>&1
godot --headless --script res://tests/test_v02_world.gd > evidence/v02-world.log 2>&1
godot --headless res://tests/test_v02_hud_v04.tscn > evidence/v02-hud.log 2>&1
godot --headless --script res://tests/test_v03_state_regression_v5.gd > evidence/v03-state.log 2>&1
godot --headless --script res://tests/test_v03_world.gd > evidence/v03-world.log 2>&1
godot --headless res://tests/test_v03_hud_v05.tscn > evidence/v03-hud.log 2>&1
godot --headless --script res://tests/test_v03_map_menu.gd > evidence/v03-map-menu.log 2>&1
godot --headless --script res://tests/test_v03_visual.gd > evidence/v03-visual.log 2>&1
godot --headless --script res://tests/test_v04_state_regression_v5.gd > evidence/v04-state.log 2>&1
godot --headless --script res://tests/test_v04_world.gd > evidence/v04-world.log 2>&1
godot --headless res://tests/test_v04_hud.tscn > evidence/v04-hud.log 2>&1
godot --headless --script res://tests/test_v04_map_menu.gd > evidence/v04-map-menu.log 2>&1
godot --headless --script res://tests/test_v04_visual.gd > evidence/v04-visual.log 2>&1
godot --headless --script res://tests/test_v05_state.gd > evidence/v05-state.log 2>&1
godot --headless --script res://tests/test_v05_world.gd > evidence/v05-world.log 2>&1
godot --headless res://tests/test_v05_hud.tscn > evidence/v05-hud.log 2>&1
godot --headless --script res://tests/test_v05_yard_menu.gd > evidence/v05-yard-menu.log 2>&1
godot --headless --script res://tests/test_v05_visual.gd > evidence/v05-visual.log 2>&1
for version in 1 2 3 4; do 
 old="v$version"
 godot --headless --path "${!old}" --editor --import --quit > "evidence/v0${version}-import.log" 2>&1
done
for version in 1 2 3 4; do
 godot --headless --path "$v1" --script res://tests/test_save_restart.gd -- write > "evidence/v05-source-$version-v1.log" 2>&1
 if [ "$version" -ge 2 ]; then godot --headless --path "$v2" --script res://tests/test_v02_migration.gd -- migrate > "evidence/v05-source-$version-v2.log" 2>&1; fi
 if [ "$version" -ge 3 ]; then godot --headless --path "$v3" --script res://tests/test_v03_migration.gd -- migrate 2 > "evidence/v05-source-$version-v3.log" 2>&1; fi
 if [ "$version" -ge 4 ]; then godot --headless --path "$v4" --script res://tests/test_v04_migration.gd -- migrate 3 > "evidence/v05-source-$version-v4.log" 2>&1; fi
 for mode in migrate restart recover; do godot --headless --script res://tests/test_v05_migration.gd -- "$mode" "$version" > "evidence/v05-migrate-$version-$mode.log" 2>&1; done
done
godot --headless --path "$v1" --script res://tests/test_save_restart.gd -- write > evidence/legacy-title-v1-source.log 2>&1
godot --headless --path "$v2" --script res://tests/test_v02_migration.gd -- migrate > evidence/legacy-title-v2-source.log 2>&1
godot --headless --path "$v3" --script res://tests/test_v03_migration.gd -- migrate 2 > evidence/legacy-title-v3-source.log 2>&1
godot --headless --path "$v4" --script res://tests/test_v04_migration.gd -- migrate 3 > evidence/legacy-title-v4-source.log 2>&1
cp "$XDG_DATA_HOME/Fusheng/restart-isolated-test.save" "$XDG_DATA_HOME/Fusheng/fusheng_v01.save"
godot --headless --script res://tests/test_v05_legacy_title.gd > evidence/legacy-title.log 2>&1
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/capture_v05.gd > evidence/capture.log 2>&1
