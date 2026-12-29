#!/usr/bin/env bash
# Usage: qa-run-v10.sh /path/to/delivered-v01 ... /path/to/delivered-v09
set -euo pipefail
PROJECT="$(cd "$(dirname "$0")/.." && pwd)"
v1="$(cd "$1" && pwd)"; v2="$(cd "$2" && pwd)"; v3="$(cd "$3" && pwd)"; v4="$(cd "$4" && pwd)"; v5="$(cd "$5" && pwd)"; v6="$(cd "$6" && pwd)"; v7="$(cd "$7" && pwd)"; v8="$(cd "$8" && pwd)"; v9="$(cd "$9" && pwd)"
cd "$PROJECT"
QAROOT="$(mktemp -d)"
trap 'rm -rf "$QAROOT"' EXIT
EVIDENCE="$PROJECT/evidence"; mkdir -p "$EVIDENCE"
MAX_JOBS=4
source "$PROJECT/dev-tools/qa-parallel-lib.sh"
new_xdg import
godot --headless --editor --import --quit > "$EVIDENCE/import.log" 2>&1
queue_job run_job state --script res://tests/test_game_state.gd
queue_job run_restart_pair
queue_job run_job menu --script res://tests/test_menu_flow.gd
queue_job run_job hud res://tests/hud_smoke.tscn
queue_job run_job world res://tests/world_smoke.tscn
queue_job run_job integration --script res://tests/test_integration.gd
queue_job run_job ambience --script res://tests/test_ambience.gd
queue_job run_job v02-state --script res://tests/test_v02_state_regression_v9.gd
queue_job run_job v02-world --script res://tests/test_v02_world.gd
queue_job run_job v02-hud res://tests/test_v02_hud_v04.tscn
queue_job run_job v03-state --script res://tests/test_v03_state_regression_v9.gd
queue_job run_job v03-world --script res://tests/test_v03_world_v09.gd
queue_job run_job v03-hud res://tests/test_v03_hud_v05.tscn
queue_job run_job v03-map-menu --script res://tests/test_v03_map_menu.gd
queue_job run_job v03-visual --script res://tests/test_v03_visual.gd
queue_job run_job v04-state --script res://tests/test_v04_state_regression_v9.gd
queue_job run_job v04-world --script res://tests/test_v04_world.gd
queue_job run_job v04-hud res://tests/test_v04_hud.tscn
queue_job run_job v04-map-menu --script res://tests/test_v04_map_menu.gd
queue_job run_job v04-visual --script res://tests/test_v04_visual.gd
queue_job run_job v05-state --script res://tests/test_v05_state_regression_v9.gd
queue_job run_job v05-world --script res://tests/test_v05_world.gd
queue_job run_job v05-hud res://tests/test_v05_hud.tscn
queue_job run_job v05-yard-menu --script res://tests/test_v05_yard_menu.gd
queue_job run_job v05-visual --script res://tests/test_v05_visual.gd
queue_job run_job v06-state --script res://tests/test_v06_state_regression_v9.gd
queue_job run_job v06-world --script res://tests/test_v06_world.gd
queue_job run_job v06-hud res://tests/test_v06_hud.tscn
queue_job run_job v06-shop-menu --script res://tests/test_v06_shop_menu.gd
queue_job run_job v06-visual --script res://tests/test_v06_visual.gd
queue_job run_job v07-state --script res://tests/test_v07_state_regression_v9.gd
queue_job run_job v07-world --script res://tests/test_v07_world.gd
queue_job run_job v07-hud res://tests/test_v07_hud.tscn
queue_job run_job v07-calendar-menu --script res://tests/test_v07_calendar_menu.gd
queue_job run_job v07-visual --script res://tests/test_v07_visual.gd
queue_job run_job v08-state --script res://tests/test_v08_state_regression_v9.gd
queue_job run_job v08-world --script res://tests/test_v08_world.gd
queue_job run_job v08-hud res://tests/test_v08_hud.tscn
queue_job run_job v08-estate-menu --script res://tests/test_v08_estate_menu.gd
queue_job run_job v08-visual --script res://tests/test_v08_visual.gd
queue_job run_job v09-state --script res://tests/test_v09_state.gd
queue_job run_job v09-world --script res://tests/test_v09_world.gd
queue_job run_job v09-hud res://tests/test_v09_hud.tscn
queue_job run_job v09-story-menu --script res://tests/test_v09_shrine_menu.gd
queue_job run_job v09-visual --script res://tests/test_v09_visual.gd
queue_job run_job v10-state --script res://tests/test_v10_state.gd
queue_job run_job v10-world --script res://tests/test_v10_world.gd
queue_job run_job v10-hud res://tests/test_v10_hud.tscn
queue_job run_job v10-settings-menu --script res://tests/test_v10_settings_menu.gd
queue_job run_job v10-audio --script res://tests/test_v10_audio.gd
join_jobs
import_old() (
    local version="$1" old
    old="v$version"
    new_xdg "import-v$version"
    godot --headless --path "${!old}" --editor --import --quit > "$EVIDENCE/v0${version}-import.log" 2>&1
)
for version in 1 2 3 4 5 6 7 8; do queue_job import_old "$version"; done
join_jobs
generate_legacy() {
    local version="$1" prefix="$2"
    godot --headless --path "$v1" --script res://tests/test_save_restart.gd -- write > "$EVIDENCE/$prefix-v1.log" 2>&1
    if [ "$version" -ge 2 ]; then godot --headless --path "$v2" --script res://tests/test_v02_migration.gd -- migrate > "$EVIDENCE/$prefix-v2.log" 2>&1; fi
    if [ "$version" -ge 3 ]; then godot --headless --path "$v3" --script res://tests/test_v03_migration.gd -- migrate 2 > "$EVIDENCE/$prefix-v3.log" 2>&1; fi
    if [ "$version" -ge 4 ]; then godot --headless --path "$v4" --script res://tests/test_v04_migration.gd -- migrate 3 > "$EVIDENCE/$prefix-v4.log" 2>&1; fi
    if [ "$version" -ge 5 ]; then godot --headless --path "$v5" --script res://tests/test_v05_migration.gd -- migrate 4 > "$EVIDENCE/$prefix-v5.log" 2>&1; fi
    if [ "$version" -ge 6 ]; then godot --headless --path "$v6" --script res://tests/test_v06_migration.gd -- migrate 5 > "$EVIDENCE/$prefix-v6.log" 2>&1; fi
    if [ "$version" -ge 7 ]; then godot --headless --path "$v7" --script res://tests/test_v07_migration.gd -- migrate 6 > "$EVIDENCE/$prefix-v7.log" 2>&1; fi
    if [ "$version" -ge 8 ]; then godot --headless --path "$v8" --script res://tests/test_v08_migration.gd -- migrate 7 > "$EVIDENCE/$prefix-v8.log" 2>&1; fi
}
migrate_one() (
    local version="$1"
    new_xdg "migrate-$version"
    generate_legacy "$version" "v09-source-$version"
    for mode in migrate restart recover; do
        godot --headless --path "$PROJECT" --script res://tests/test_v09_migration.gd -- "$mode" "$version" > "$EVIDENCE/v09-migrate-$version-$mode.log" 2>&1
    done
)
legacy_title() (
    new_xdg legacy-title
    generate_legacy 8 legacy-title-source
    cp "$XDG_DATA_HOME/Fusheng/restart-isolated-test.save" "$XDG_DATA_HOME/Fusheng/fusheng_v01.save"
    godot --headless --path "$PROJECT" --script res://tests/test_v09_legacy_title.gd > "$EVIDENCE/legacy-title.log" 2>&1
)
for version in 1 2 3 4 5 6 7 8; do queue_job migrate_one "$version"; done
queue_job legacy_title
join_jobs
new_xdg legacy-v09
generate_legacy 8 legacy-v09-source
godot --headless --path "$v9" --script res://tests/test_v09_migration.gd -- migrate 8 > "$EVIDENCE/legacy-v09-source-v9.log" 2>&1
godot --headless --path "$PROJECT" --script res://tests/test_v10_v09_resume.gd -- resume > "$EVIDENCE/legacy-v09-resume.log" 2>&1
godot --headless --path "$PROJECT" --script res://tests/test_v10_v09_resume.gd -- reload > "$EVIDENCE/legacy-v09-reload.log" 2>&1
cp "$XDG_DATA_HOME/Fusheng/restart-isolated-test.save" "$XDG_DATA_HOME/Fusheng/fusheng_v01.save"
godot --headless --path "$PROJECT" --script res://tests/test_v10_legacy_title.gd > "$EVIDENCE/legacy-v09-title.log" 2>&1
new_xdg capture
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/capture_v09_v10.gd > "$EVIDENCE/capture.log" 2>&1

new_xdg window-live
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/test_v10_window_live_release.gd > "$EVIDENCE/window-live.log" 2>&1
new_xdg actual-menu-exit
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/test_v10_menu_exit.gd > "$EVIDENCE/menu-exit.log" 2>&1
new_xdg settings-restart
godot --headless --script res://tests/test_v10_settings_restart.gd -- write > "$EVIDENCE/settings-write.log" 2>&1
godot --headless --script res://tests/test_v10_settings_restart.gd -- read > "$EVIDENCE/settings-restart.log" 2>&1
new_xdg corrupt-config
godot --headless --script res://tests/test_v10_corrupt_cfg.gd > "$EVIDENCE/settings-corrupt-expected.log" 2>&1
new_xdg benchmark
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/benchmark_v10.gd > "$EVIDENCE/performance.log" 2>&1
new_xdg capture-final
FUSHENG_XDISPLAY=95 dev-tools/virtual-display.sh godot --rendering-method gl_compatibility --audio-driver Dummy --resolution 1280x720 --script res://tests/capture_v10.gd > "$EVIDENCE/capture-v10.log" 2>&1
