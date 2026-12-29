#!/usr/bin/env bash
# Reproducible local export. Requires official Godot 4.8 stable Windows
# x86_64 release template installed via Editor > Manage Export Templates.
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$project/../Fusheng-v1.1-Windows}"
mkdir -p "$out/licenses"
out="$(cd "$out" && pwd)"
godot_bin="${GODOT_BIN:-godot}"
"$godot_bin" --version
"$godot_bin" --path "$project" --headless --editor --import --quit >"$out/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$out/import.log";then exit 1;fi
"$godot_bin" --path "$project" --headless --export-release "Windows Desktop" "$out/Fusheng.exe" >"$out/export.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:' "$out/export.log";then exit 1;fi
cp "$project"/licenses/*.txt "$out/licenses/"
sha256sum "$out/Fusheng.exe"
printf 'Exported %s\n' "$out/Fusheng.exe"
printf 'Native Windows behavior still needs native testing.\n'
