#!/bin/bash

WALLPAPER_DIR="$HOME/Pictures/backgrounds"
CUR_WALLPAPER_FILE="$HOME/.config/hypr/scripts/current_wallpaper"
CONF_FILE="$HOME/.config/hypr/hyprpaper.conf"
CUR_WALLPAPER=$(cat "$CUR_WALLPAPER_FILE")
NEXT_WALLPAPER=""
WALL2="$HOME/Pictures/backgrounds/uwhd/mb4zhwjdd5na1.png"
IS_EVEN=0
TRANSITION_Y=0.75
PASSED_IN=$1

# Overwrite array to gif backgrounds if 'gif' is passed in
if [[ $PASSED_IN = 'gif' ]]; then
    WALLPAPER_DIR="$WALLPAPER_DIR/gif"
    echo $WALLPAPER_DIR
fi

# Declare array of images
declare -a Images

# Read each image into the array
for f in $WALLPAPER_DIR/*
do
    if [ -f $f ]; then
        Images+=($f)
    fi
done

NUM_OF_IMAGES=${#Images[@]}

# Set current wallpaper to the first if one hasn't been selected
if [ $CUR_WALLPAPER = "" ]; then

	NEXT_WALLPAPER="${Images[0]}"
	echo $NEXT_WALLPAPER > $CUR_WALLPAPER_FILE
	echo "Set default wallpaper"
else
	for i in $(seq 1 $NUM_OF_IMAGES)
	do
		if [ $CUR_WALLPAPER = ${Images[i-1]} ]; then
			if [[ i -le $NUM_OF_IMAGES-1 ]]; then
				NEXT_WALLPAPER="${Images[i]}"
				echo $NEXT_WALLPAPER > $CUR_WALLPAPER_FILE
			else
				NEXT_WALLPAPER="${Images[0]}"
				echo $NEXT_WALLPAPER > $CUR_WALLPAPER_FILE
			fi

            if [[ $((i % 2)) -eq 0 ]]; then
				IS_EVEN=1
			fi

            # Move Transition_Y down the screen depending on how far into the
            # images list we are
            TRANSITION_Y=$(echo "scale=2; $TRANSITION_Y - 0.5 * ( $i / $NUM_OF_IMAGES)" | bc -l)
            echo $TRANSITION_Y
		fi
	done
fi

# If no current wallpaper was matched (because swapping between normal and gif)
# default to first one
if [[ $NEXT_WALLPAPER = '' ]]; then
    NEXT_WALLPAPER="${Images[0]}"
    echo $NEXT_WALLPAPER > $CUR_WALLPAPER_FILE
fi

# Load the next wallpaper
# hyprctl hyprpaper preload "$NEXT_WALLPAPER"
# hyprctl hyprpaper wallpaper ",$NEXT_WALLPAPER"
if ! [[ $PASSED_IN = 'skip' ]]; then
    echo "update screen"
	if [ $IS_EVEN == 1 ]; then
		awww img $NEXT_WALLPAPER -o eDP-1 --transition-pos 0.65,$TRANSITION_Y
		awww img $WALL2 -o DP-1 --transition-pos 0.65,$TRANSITION_Y
	else
        awww img $NEXT_WALLPAPER -o eDP-1 --transition-pos 0.35,$TRANSITION_Y
        awww img $WALL2 -o DP-1 --transition-pos 0.35,$TRANSITION_Y
	fi
fi

# Replace the current hyprpaper text to update initial background when logging in
echo "preload = ${NEXT_WALLPAPER}" > $CONF_FILE
echo "wallpaper = eDP-1,${NEXT_WALLPAPER}" >> $CONF_FILE
echo "preload = /usr/share/backgrounds/uwhd/mb4zhwjdd5na1.png" >> $CONF_FILE
echo "wallpaper = DP-1,/usr/share/backgrounds/uwhd/mb4zhwjdd5na1.png" >> $CONF_FILE

# Update the color scheme
# -e: skip pywal's env reload (it SIGUSR2s waybar, forcing a full bar
# rebuild/flicker; waybar here uses a static rose-pine.css, not pywal colors)
wal -n -e -i $NEXT_WALLPAPER

# Regenerate Kvantum theme from new wal colors
mkdir -p ~/.config/Kvantum/pywal
cp ~/.cache/wal/pywal.kvconfig ~/.config/Kvantum/pywal/pywal.kvconfig
cp ~/.cache/wal/pywal.svg ~/.config/Kvantum/pywal/pywal.svg

# Tell running Qt apps to reload (optional, for live updates)
sed -i 's/^theme=.*/theme=pywal/' ~/.config/Kvantum/kvantum.kvconfig 2>/dev/null || \
  echo -e '[General]\ntheme=pywal' > ~/.config/Kvantum/kvantum.kvconfig
# sleep 1

# hyprctl hyprpaper unload unused

