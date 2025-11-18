#!/usr/bin/env bash

BASE_CONFIG="$HOME/.config/niri/base.kdl"
GENERATED_COLORS="$HOME/.config/niri/matugen-generated.kdl"
FINAL_CONFIG="$HOME/.config/niri/config.kdl"
TEMP_CONFIG="/tmp/niri_config_temp.kdl"

# Check if required files exist
if [[ ! -f "$BASE_CONFIG" ]]; then
    echo "Error: base.kdl not found at $BASE_CONFIG"
    exit 1
fi

if [[ ! -f "$GENERATED_COLORS" ]]; then
    echo "Error: matugen-generated.kdl not found at $GENERATED_COLORS"
    exit 1
fi

# Combine base config with generated colors
cat "$BASE_CONFIG" > "$TEMP_CONFIG"
echo "" >> "$TEMP_CONFIG"
echo "// ===== Colors from matugen =====" >> "$TEMP_CONFIG"
cat "$GENERATED_COLORS" >> "$TEMP_CONFIG"

# Validate the generated config
if niri validate -c "$TEMP_CONFIG" 2>/dev/null; then
    mv "$TEMP_CONFIG" "$FINAL_CONFIG"
    echo "✓ Niri config.kdl updated successfully"
    # Niri auto-reloads, but you can force it if needed
    # niri msg action reload-config
else
    echo "✗ Error: Generated config is invalid"
    niri validate -c "$TEMP_CONFIG"
    rm -f "$TEMP_CONFIG"
    exit 1
fi
