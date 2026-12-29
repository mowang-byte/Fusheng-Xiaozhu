#!/bin/bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
fixtures="$(cd "$1" && pwd)"
evidence="$project/evidence/v14-migrations"
mkdir -p "$evidence"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
for v in {1..12}; do
 export XDG_DATA_HOME="$tmp/$v/data" XDG_CONFIG_HOME="$tmp/$v/config" XDG_CACHE_HOME="$tmp/$v/cache"
 mkdir -p "$XDG_DATA_HOME/Fusheng" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
 cp "$fixtures/schema$v.save" "$XDG_DATA_HOME/Fusheng/restart-isolated-test.save"
 for mode in migrate restart; do
  godot --headless --path "$project" --script res://tests/test_v14_migrate_all.gd -- "$mode" "$v" > "$evidence/$v-$mode.log" 2>&1
 done
done
grep -h '^RESULT' "$evidence"/[0-9]*-*.log
