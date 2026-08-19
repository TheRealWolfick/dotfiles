#!/bin/bash

CUR_WALLPAPER_FILE=~/.config/hypr/scripts/current_wallpaper

CUR_WALLPAPER=$(cat ~/.config/hypr/scripts/current_wallpaper)

awww-daemon & sleep 0.1 & awww img $CUR_WALLPAPER --transition-step 200
