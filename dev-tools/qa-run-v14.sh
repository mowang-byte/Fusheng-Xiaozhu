#!/usr/bin/env bash
# Full current build headless replay; historical save fixtures from original released versions optional.
set -u
P="$(cd "$(dirname "$0")/.." && pwd)"; cd "$P"
E="$P/evidence/v14-regression"; mkdir -p "$E"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
run() (
 label="$1"; shift
 export XDG_DATA_HOME="$T/$label/data" XDG_CONFIG_HOME="$T/$label/config" XDG_CACHE_HOME="$T/$label/cache"
 mkdir -p "$XDG_DATA_HOME/Fusheng" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
 timeout 180 godot --headless --path "$P" "$@" > "$E/$label.log" 2>&1
 code=$?
 echo "$code" > "$E/$label.exit"
 if ((code));then printf 'FAIL %s (%s)\n' "$label" "$code"; else printf 'PASS %s\n' "$label";fi
 exit 0
)
export -f run
# Import once. Individual test files are immutable originals or explicit fixture copies.
export XDG_DATA_HOME="$T/import/data" XDG_CONFIG_HOME="$T/import/config" XDG_CACHE_HOME="$T/import/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
timeout 100 godot --headless --path "$P" --editor --import --quit > "$E/import.log" 2>&1 || exit 1
jobs=()
queue(){
 run "$@" & jobs+=("$!")
 if (("${#jobs[@]}">=4));then for pid in "${jobs[@]}";do wait "$pid";done;jobs=();fi
}
for v in {01..10}; do queue "core-$v" --script "res://tests/test_v${v}_state_legacy_v14.gd";done
if [ -f tests/test_v11_core_regression_v14.gd ];then queue v11-core --script res://tests/test_v11_core_regression_v14.gd;else queue v11-core --script res://tests/test_v11_core_regression_v13.gd;fi
if [ -f tests/test_v12_crops_regression_v14.gd ];then queue new-crops --script res://tests/test_v12_crops_regression_v14.gd;else queue new-crops --script res://tests/test_v12_crops.gd;fi
queue balance --script res://tests/test_v12_balance.gd
queue stress --script res://tests/test_v12_stress.gd
queue old-world-v12 --script res://tests/test_v12_world.gd
if [ -f tests/test_v13_core_regression_v14.gd ];then queue v13-core --script res://tests/test_v13_core_regression_v14.gd;else queue v13-core --script res://tests/test_v13_core.gd;fi
queue v14-natural-garden --script res://tests/test_v14_natural_garden.gd
queue v14-garden-stress --script res://tests/test_v14_garden_stress.gd
queue v14-audio --script res://tests/test_v14_garden_audio.gd
for n in test_v14_core test_v14_core_garden test_v14_capacity test_v14_garden test_v14_main test_v14_main_garden test_v14_world; do if [ -f "tests/$n.gd" ];then queue "$n" --script "res://tests/$n.gd";fi;done
if [ -f tests/test_v14_hud.tscn ];then queue v14-hud res://tests/test_v14_hud.tscn;fi
queue new-narrative --script res://tests/test_v13_natural_narrative.gd
queue new-homestead --script res://tests/test_v13_homestead.gd
queue new-title-v13 --script res://tests/test_v13_main_regions_regression_v14.gd
queue new-audio-v13 --script res://tests/test_v13_audio.gd
if [ -f tests/test_v13_world.gd ];then queue new-world --script res://tests/test_v13_world.gd;fi
queue world-v11 --script res://tests/test_v11_world.gd
if [ -f tests/test_v13_hud.tscn ];then queue new-hud res://tests/test_v13_hud.tscn;fi
if [ -f tests/legacy_v14_hud/test_v12_hud.tscn ];then queue old-hud-v12 res://tests/legacy_v14_hud/test_v12_hud.tscn;else queue old-hud-v12 res://tests/test_v12_hud.tscn;fi
if [ -f tests/test_v11_hud_regression_v12.tscn ];then queue hud-v11 res://tests/test_v11_hud_regression_v12.tscn;fi
queue new-audio --script res://tests/test_v11_audio.gd
queue new-title --script res://tests/test_v11_main_menu.gd
if [ -f tests/test_v12_market.gd ];then queue new-market --script res://tests/test_v12_market.gd;fi
queue old-audio --script res://tests/test_v10_audio_legacy_v11.gd
hd=tests/legacy_v13_hud; if [ -d tests/legacy_v14_hud ];then hd=tests/legacy_v14_hud;fi;for t in "$hd"/*.tscn; do name="$(basename "$t" .tscn)";queue "hud-$name" "res://$t";done
for t in tests/test_v*_world*legacy_v11.gd tests/test_v*_visual*legacy_v11.gd;do name="$(basename "$t" .gd)";alt13="${t%legacy_v11.gd}legacy_v13.gd"; alt="${t%legacy_v11.gd}legacy_v12.gd"; alt14="${t%legacy_v11.gd}legacy_v14.gd"; if [ -f "$alt14" ];then t="$alt14";elif [ -f "$alt13" ];then t="$alt13";elif [ -f "$alt" ];then t="$alt";fi;queue "$name" --script "res://$t";done
queue world-smoke res://tests/world_smoke_legacy_v11.tscn
for name in test_menu_flow test_integration test_ambience test_v03_map_menu test_v04_map_menu test_v05_yard_menu test_v06_shop_menu test_v07_calendar_menu test_v08_estate_menu test_v09_shrine_menu test_v10_settings_menu test_v10_corrupt_cfg;do
 test="tests/legacy_v11_main/$name.gd"; if [ -f "tests/legacy_v14_main/$name.gd" ];then test="tests/legacy_v14_main/$name.gd";elif [ -f "tests/legacy_v13_main/$name.gd" ];then test="tests/legacy_v13_main/$name.gd";elif [ -f "tests/legacy_v12_main/$name.gd" ];then test="tests/legacy_v12_main/$name.gd";fi;queue "$name" --script "res://$test"
done
for pid in "${jobs[@]}";do wait "$pid";done
pair() (
 name="$1";file="$2"
 export XDG_DATA_HOME="$T/$name/data" XDG_CONFIG_HOME="$T/$name/config" XDG_CACHE_HOME="$T/$name/cache"
 mkdir -p "$XDG_DATA_HOME/Fusheng" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
 timeout 180 godot --headless --path "$P" --script "$file" -- write > "$E/$name-write.log" 2>&1
 a=$?; timeout 180 godot --headless --path "$P" --script "$file" -- read > "$E/$name-read.log" 2>&1
 b=$?; echo "$((a+b))" > "$E/$name.exit"
)
pair save-restart res://tests/legacy_v11_main/test_save_restart.gd
pair settings-restart res://tests/legacy_v11_main/test_v10_settings_restart.gd
printf '\nSummary:\n'
grep -H -E 'RESULT |SMOKE |^[A-Z_]+ [0-9]+/[0-9]+|FAIL |SCRIPT ERROR' "$E"/*.log | sed "s|$E/||" || true
if grep -qvx '0' "$E"/*.exit;then exit 1;fi
