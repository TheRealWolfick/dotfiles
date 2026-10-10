#!/bin/bash
# Run once at Hyprland startup: starts the wallpaper daemon and restores
# the last wallpaper. On a fresh install nothing's been picked yet, so
# next-wallpaper picks the first one instead — which also generates the
# pywal cache (~/.cache/wal) that zshrc and `wal -R` read from.

CUR_WALLPAPER=$(cat ~/.config/hypr/scripts/current_wallpaper 2>/dev/null)

awww-daemon &
sleep 0.5

if [ -f "$CUR_WALLPAPER" ]; then
    awww img "$CUR_WALLPAPER" --transition-step 200
else
    next-wallpaper
fi
