#!/bin/bash
# Run once at Hyprland startup: starts the wallpaper daemon and restores
# the last wallpaper. On a fresh install nothing's been picked yet, so
# next-wallpaper picks the first one instead — which also generates the
# pywal cache (~/.cache/wal) that zshrc and `wal -R` read from.

CUR_WALLPAPER=$(cat ~/.config/hypr/scripts/current_wallpaper 2>/dev/null)

awww-daemon &
sleep 0.5

if [ -f "$CUR_WALLPAPER" ]; then
    case "${CUR_WALLPAPER,,}" in
        *.mp4|*.webm|*.mkv|*.mov)
            # awww can't play video; show the cached frame under mpvpaper
            awww img "$HOME/.cache/wallpaper-video-frame.png" -o eDP-1 --transition-type none
            mpvpaper -f -p -o "no-audio loop hwdec=auto panscan=1.0" eDP-1 "$CUR_WALLPAPER" >/dev/null 2>&1
            ;;
        *)
            awww img "$CUR_WALLPAPER" --transition-step 200
            ;;
    esac
else
    next-wallpaper
fi
