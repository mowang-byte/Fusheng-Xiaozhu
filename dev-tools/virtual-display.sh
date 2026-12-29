#!/usr/bin/env bash
# Linux CI only: isolated software OpenGL X server; launch test and display in same command/namespace.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
display_num="${FUSHENG_XDISPLAY:-98}"
scratch="$(mktemp -d)"
# Require an ephemeral authorization cookie even in the isolated QA namespace.
export XAUTHORITY="$scratch/xauthority"
touch "$XAUTHORITY"
chmod 600 "$XAUTHORITY"
xauth -f "$XAUTHORITY" add "127.0.0.1:${display_num}" MIT-MAGIC-COOKIE-1 "$(mcookie)"
Xorg ":${display_num}" -auth "$XAUTHORITY" -noreset -nolisten local -nolisten unix -listen tcp -config "$here/xorg-dummy.conf" -logfile "$scratch/xorg.log" -novtswitch -sharevts >"$scratch/stdout.log" 2>&1 &
xpid=$!
trap 'kill "$xpid" 2>/dev/null || :; wait "$xpid" 2>/dev/null || :; rm -rf "$scratch"' EXIT
export DISPLAY="127.0.0.1:${display_num}" LIBGL_ALWAYS_SOFTWARE=1
for i in {1..40}; do
 if xdpyinfo >/dev/null 2>&1; then break; fi
 sleep .1
done
if ! xdpyinfo >/dev/null 2>&1; then cat "$scratch/stdout.log"; cat "$scratch/xorg.log"; exit 1; fi
"$@"
