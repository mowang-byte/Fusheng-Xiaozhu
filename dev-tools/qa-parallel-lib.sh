# Helpers: isolated XDG roots for parallel independent Godot test processes.
# Source from a bash script after setting PROJECT, QAROOT, EVIDENCE.
MAX_JOBS="${MAX_JOBS:-3}"
pids=()
new_xdg() {
    local label="$1"
    export XDG_DATA_HOME="$QAROOT/$label/data"
    export XDG_CONFIG_HOME="$QAROOT/$label/config"
    export XDG_CACHE_HOME="$QAROOT/$label/cache"
    mkdir -p "$XDG_DATA_HOME/Fusheng" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
}
run_job() (
    local label="$1"; shift
    new_xdg "$label"
    godot --headless --path "$PROJECT" "$@" > "$EVIDENCE/$label.log" 2>&1
)
join_jobs() {
    local failed=0
    for pid in "${pids[@]}"; do
        wait "$pid" || failed=1
    done
    pids=()
    if ((failed)); then
        echo "One or more tests exited nonzero. Inspect evidence logs." >&2
        return 1
    fi
}
queue_job() {
    "$@" &
    pids+=("$!")
    if ((${#pids[@]}>=MAX_JOBS)); then join_jobs; fi
}
run_restart_pair() (
    new_xdg restart
    godot --headless --path "$PROJECT" --script res://tests/test_save_restart.gd -- write > "$EVIDENCE/restart-write.log" 2>&1
    godot --headless --path "$PROJECT" --script res://tests/test_save_restart.gd -- read > "$EVIDENCE/restart-read.log" 2>&1
)
