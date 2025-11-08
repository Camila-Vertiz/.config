# Keybind viewer for Hyprland (auto-detect launcher)

# -----------------------------------------------------
# Get keybindings location
# -----------------------------------------------------
config_file="/home/$USER/.config/hypr/conf/keybindings/default.conf"

# -----------------------------------------------------
# Detect launcher from $menu variable
# -----------------------------------------------------
menu_line=$(grep '^\$menu' "$config_file" | head -n1)
launcher=""

if [[ "$menu_line" == *"wofi"* ]]; then
    launcher="wofi"
elif [[ "$menu_line" == *"rofi"* ]]; then
    launcher="rofi"
elif [[ "$menu_line" == *"walker"* ]]; then
    launcher="walker"
else
    launcher="wofi"  # default
fi

# -----------------------------------------------------
# Parse keybindings
# -----------------------------------------------------
keybinds=$(awk -F'[=#]' '
    $1 ~ /^bind/ {
        gsub(/\$mainMod/, "SUPER", $0)
        gsub(/^bind[[:space:]]*=+[[:space:]]*/, "", $0)
        split($1, kbarr, ",")
        printf "%-20s : %s\n", kbarr[1] " + " kbarr[2], $2
    }
' "$config_file")

sleep 0.2

# -----------------------------------------------------
# Show keybindings with the right launcher
# -----------------------------------------------------
case "$launcher" in
    wofi)
        echo -e "$keybinds" | wofi --dmenu --prompt "Keybinds" --width 600 --height 400 --hide-scroll --insensitive
        ;;
    rofi)
        echo -e "$keybinds" | rofi -dmenu -i -markup -eh 2 -replace -p "Keybinds"
        ;;
    walker)
        echo -n "$keybinds" | tr '\r' ':' | $HOME/.config/walker/launch.sh -d -N -H -p "Search Keybinds"
        ;;
esac

