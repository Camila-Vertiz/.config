#!/bin/bash
# by Stephan Raabe (adapted for Wofi + ~/.config/waybar)
# -----------------------------------------------------

# Default theme folder
themes_path="$HOME/.config/waybar/themes"

# Initialize arrays
listThemes=()
listNames=""
listNames2=""

# Read theme folder
sleep 0.2
options=$(find "$themes_path" -maxdepth 2 -type d)
for value in $options; do
    if [[ "$value" != "$themes_path" && "$value" != "$themes_path/assets" ]]; then
        if [[ $(find "$value" -maxdepth 1 -type d | wc -l) == 1 ]]; then
            result="${value#$themes_path}"
            IFS='/' read -ra arrThemes <<< "$result"
            listThemes+=("/${arrThemes[1]};$result")
            if [ -f "$themes_path$result/config.sh" ]; then
                source "$themes_path$result/config.sh"
                listNames+="$theme_name\n"
                listNames2+="$theme_name~"
            else
                listNames+="/${arrThemes[1]};$result\n"
                listNames2+="/${arrThemes[1]};$result~"
            fi
        fi
    fi
done

# Show menu (use Wofi if you're on Wayland)
listNames=${listNames::-2}
choice=$(echo -e "$listNames" | wofi --dmenu --prompt "Themes" --width 400 --height 300)
IFS="~" read -ra array <<< "$listNames2"

# Set new theme by writing to ~/.cache/.themestyle.sh
if [ "$choice" ]; then
    echo "Loading Waybar theme..."
    # find matching theme index
    index=$(echo "$listNames" | grep -n "^$choice$" | cut -d: -f1)
    selected=${listThemes[$((index-1))]}
    echo "$selected" > ~/.cache/.themestyle.sh
    ~/.config/waybar/launch.sh
    notify-send "Waybar Theme changed" "to $choice"
fi
