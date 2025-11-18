#!/bin/bash

# Rofi theme (adjust path to where you placed the .rasi file)
rofi_theme="$HOME/.config/rofi/config-screenshot.rasi"

# Screenshot options
options="󰹑 Screen\n Window\n󰗆 Area\n Pick Color"

# Show rofi menu
chosen=$(echo -e "$options" | rofi -dmenu -i -p "Screenshot" -theme "$rofi_theme")

case "$chosen" in
"󰹑 Screen")
    # Get list of outputs from niri with both name and model
    outputs=$(niri msg -j outputs | jq -r '.[] | "\(.name)|\(.model)"')

    # Build menu options
    output_options=""
    declare -A output_map
    while IFS='|' read -r name model; do
        # Replace laptop panel model with friendly name
        if [[ "$model" == "0x0036" ]]; then
            display_name="Laptop Screen"
        else
            display_name="$model"
        fi

        output_options+="󰍹 $display_name\n"
        output_map["$display_name"]="$name"
    done <<< "$outputs"

    # Show menu to select output
    selected_output=$(echo -e "$output_options" | rofi -dmenu -i -p "Select Monitor" -theme "$rofi_theme")

    if [ -n "$selected_output" ]; then
        # Extract just the display name (remove icon)
        display_name=$(echo "$selected_output" | sed 's/^󰍹 //')

        # Get the actual output name from the map
        output_name="${output_map[$display_name]}"

        # Focus the monitor
        niri msg action focus-monitor "$output_name"

        # Small delay to ensure focus
        sleep 0.1

        # Screenshot the focused screen without mouse pointer
        niri msg action screenshot-screen -p false

        notify-send "ScreenShot" "Monitor '$display_name' captured"
    fi
    ;;



" Window")
    # Get list of windows from niri
    windows=$(niri msg -j windows | jq -r '.[] | "\(.id)|\(.title // "Untitled")|\(.app_id // "unknown")"')

    # Build menu options
    window_options=""
    while IFS='|' read -r id title app_id; do
        window_options+=" $title ($app_id)\n"
    done <<< "$windows"

    # Show menu to select window
    selected_window=$(echo -e "$window_options" | rofi -dmenu -i -p "Select Window" -theme "$rofi_theme")

    if [ -n "$selected_window" ]; then
        # Extract window ID - get the title and app_id to match
        window_title=$(echo "$selected_window" | sed 's/^  *//' | sed 's/ ([^)]*)$//')

        # Find the window ID by matching title
        window_id=$(echo "$windows" | grep -F "$window_title" | cut -d'|' -f1 | head -1)

        if [ -n "$window_id" ]; then
            # # Focus the window first, then screenshot
            # niri msg action focus-window --id "$window_id"
            # sleep 0.1  # Small delay to ensure focus
            niri msg action screenshot-window --id "$window_id"
            notify-send "ScreenShot" "Window '$window_title' captured"
        fi
    fi
    ;;

"󰗆 Area")
    # Screenshot a selected screen area
    niri msg action screenshot
    notify-send "ScreenShot" "Area captured"
    ;;
" Pick Color")
    # Run niri color picker (without -j to get formatted output with hex)
    color_output=$(niri msg pick-color 2>&1)

    # Check if color was picked (user didn't cancel)
    if [ $? -eq 0 ] && [ -n "$color_output" ]; then
        # Extract RGB (line with "Picked color: rgb(...)")
        color_rgb=$(echo "$color_output" | grep "Picked color:" | sed 's/Picked color: //')

        # Extract hex (line with "Hex: #...")
        color_hex=$(echo "$color_output" | grep "Hex:" | sed 's/Hex: //')

        # If we got valid values, copy and notify
        if [ -n "$color_hex" ]; then
            echo -n "$color_rgb" | wl-copy
            # Copy hex to clipboard (using wl-clipboard)
            echo -n "$color_hex" | wl-copy

            # Show notification with both formats
            notify-send "Color Picker" "Hex: $color_hex\nRGB: $color_rgb\n(Both copied to clipboard 'Super+V')"
        else
            notify-send "Color Picker" "No color picked or cancelled"
        fi
    else
        notify-send "Color Picker" "Cancelled"
    fi
    ;;

*)
    exit 0
    ;;
esac
