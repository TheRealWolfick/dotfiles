#!/usr/bin/env bash
# Screen recording toggle + Waybar status, using gpu-screen-recorder.
#
#   screenrecord.sh          toggle recording (start/stop) on the focused monitor
#   screenrecord.sh status   print JSON for the Waybar custom module
#
# Waybar module "custom/screenrecording-indicator" listens on signal RTMIN+8.

OUT_DIR="$HOME/Videos/Recordings"
STATE="${XDG_RUNTIME_DIR:-/tmp}/screenrecord.file"
SIGNAL=8
FPS=60

refresh_bar() { pkill -RTMIN+$SIGNAL waybar 2>/dev/null; }

status() {
    local pid secs
    pid=$(pgrep -xo gpu-screen-reco) || { echo '{"text":"","class":"idle"}'; return; }
    secs=$(ps -o etimes= -p "$pid" | tr -d ' ')
    printf '{"text":"󰑊 %02d:%02d","class":"active","tooltip":"Recording to %s\\nClick or Super+Shift+R to stop"}\n' \
        $((secs / 60)) $((secs % 60)) "$(basename "$(cat "$STATE" 2>/dev/null)")"
}

stop() {
    pkill -INT -x gpu-screen-reco
    # wait (max ~5s) for the file to be finalized
    for _ in $(seq 50); do pgrep -x gpu-screen-reco >/dev/null || break; sleep 0.1; done
    refresh_bar
    local file; file=$(cat "$STATE" 2>/dev/null)
    notify-send -a "Screen Recorder" -i media-record "Recording saved" "$file"
}

start() {
    mkdir -p "$OUT_DIR"
    local monitor file
    monitor=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
    file="$OUT_DIR/rice-$(date +%Y-%m-%d_%H-%M-%S).mp4"
    echo "$file" > "$STATE"

    gpu-screen-recorder -w "${monitor:-screen}" -f "$FPS" -k h264 -q very_high \
        -a default_output -c mp4 -o "$file" >/dev/null 2>&1 &
    disown

    sleep 0.5
    if pgrep -x gpu-screen-reco >/dev/null; then
        notify-send -a "Screen Recorder" -i media-record -t 2000 "Recording started" "$monitor → $(basename "$file")"
    else
        notify-send -a "Screen Recorder" -u critical "Recording failed to start" \
            "Run gpu-screen-recorder manually to see the error."
    fi
    refresh_bar
}

case "$1" in
    status) status ;;
    *) if pgrep -x gpu-screen-reco >/dev/null; then stop; else start; fi ;;
esac
