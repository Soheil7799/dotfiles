#!/usr/bin/env bash
#
#   Rofi File Generator (Noctalia Hook Version)
#
# This script is designed to be used as a noctalia wallpaper hook.
# It receives the wallpaper path as the first parameter ($1) and
# generates the processed image and .rasi file needed by Rofi.
#
# Usage: Called automatically by noctalia when wallpaper changes
#        noctalia passes: $1 = wallpaper path, $2 = screen name
#


# ---------------------------------------------------------------------
# 📍 CONFIGURATION
# ---------------------------------------------------------------------

# Choose your desired effect:
# Options: "off", "blackwhite", "blackwhite-blur", "blur1", "blur2", "negate",
#          "blackwhite-brightness40", "blackwhite-brightness60", "blackwhite-brightness80",
#          "blur1-brightness40", "blur1-brightness60", "blur1-brightness80",
#          "negate-brightness40", "negate-brightness60", "negate-brightness80"
DESIRED_EFFECT="off"

# Speed optimization: Resize image before processing?
# Options: "100" (full quality, slowest), "75" (recommended), "50" (fast, lower quality)
# Set to "100" to disable resizing
RESIZE_PERCENT="75"

# Paths
CACHE_DIR="$HOME/.cache/wallpaper-rofi"
DEFAULT_WALLPAPER="/etc/xdg/quickshell/noctalia-shell/Assets/Wallpaper/noctalia.png"

# ---------------------------------------------------------------------
# ⚙️ EFFECT FUNCTIONS
# ---------------------------------------------------------------------

# Helper function to apply resize if needed
maybe_resize() {
    local input="$1"
    local output="$2"

    if [ "$RESIZE_PERCENT" != "100" ]; then
        magick "$input" -resize "${RESIZE_PERCENT}%" "$output"
    else
        cp "$input" "$output"
    fi
}

apply_effect_off() {
    # No effect - just resize if needed
    maybe_resize "$1" "$2"
}

apply_effect_blackwhite() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -set colorspace Gray -separate -average "$2"
}

apply_effect_blackwhite_blur() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -set colorspace Gray -separate -average -blur "50x30" "$2"
}

apply_effect_blur1() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -blur "50x30" "$2"
}

apply_effect_blur2() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -blur "10x30" "$2"
}

apply_effect_negate() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -negate "$2"
}

apply_effect_blackwhite_brightness40() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -set colorspace Gray -separate -average -brightness-contrast -60% "$2"
}

apply_effect_blackwhite_brightness60() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -set colorspace Gray -separate -average -brightness-contrast -40% "$2"
}

apply_effect_blackwhite_brightness80() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -set colorspace Gray -separate -average -brightness-contrast -20% "$2"
}

apply_effect_blur1_brightness40() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -blur "50x30" -brightness-contrast -60% "$2"
}

apply_effect_blur1_brightness60() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -blur "50x30" -brightness-contrast -40% "$2"
}

apply_effect_blur1_brightness80() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -blur "50x30" -brightness-contrast -20% "$2"
}

apply_effect_negate_brightness40() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -negate -brightness-contrast -60% "$2"
}

apply_effect_negate_brightness60() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -negate -brightness-contrast -40% "$2"
}

apply_effect_negate_brightness80() {
    local resize_arg=""
    [ "$RESIZE_PERCENT" != "100" ] && resize_arg="-resize ${RESIZE_PERCENT}%"
    magick "$1" $resize_arg -negate -brightness-contrast -20% "$2"
}

# ---------------------------------------------------------------------
# 🔧 HELPER FUNCTIONS
# ---------------------------------------------------------------------

_log() {
    echo ":: $1"
}

_error() {
    echo "❌ ERROR: $1" >&2
}

_fatal() {
    _error "$1"
    exit 1
}

# Get file hash for cache validation
get_file_hash() {
    md5sum "$1" | cut -d' ' -f1
}

# ---------------------------------------------------------------------
# 📋 MAIN SCRIPT
# ---------------------------------------------------------------------

_log "Starting Rofi wallpaper generator (Hook Version)..."

# Create cache directories
mkdir -p "$CACHE_DIR"

# Define output paths
output_image="$CACHE_DIR/rofi_wallpaper.png"
rasifile="$CACHE_DIR/current_wallpaper.rasi"

# --- 1. Check dependencies ---
if ! command -v magick &> /dev/null; then
    _fatal "'imagemagick' is not installed. Please install it for image processing."
fi

# --- 2. Get wallpaper path from parameter ---
wallpaper="$1"

# Validate wallpaper parameter
if [ -z "$wallpaper" ]; then
    _log "No wallpaper path provided as parameter, using default wallpaper"
    wallpaper="$DEFAULT_WALLPAPER"
fi

if [ ! -f "$wallpaper" ]; then
    _error "Wallpaper file not found at: $wallpaper"
    _log "Falling back to default wallpaper"
    wallpaper="$DEFAULT_WALLPAPER"

    if [ ! -f "$wallpaper" ]; then
        _fatal "Default wallpaper also not found at: $wallpaper"
    fi
fi

_log "Source wallpaper: $wallpaper"

# Log screen name if provided (optional parameter $2)
if [ -n "$2" ]; then
    _log "Screen name: $2"
fi

# --- 3. Prepare cache ---
wallpaper_basename=$(basename "$wallpaper")
wallpaper_hash=$(get_file_hash "$wallpaper")

# Cache file naming: hash_effect_resize_basename.png
cache_key="${wallpaper_hash}_${DESIRED_EFFECT}_${RESIZE_PERCENT}_${wallpaper_basename}"
cached_image="$CACHE_DIR/cache_${cache_key}"

# --- 4. Check cache ---
if [ -f "$cached_image" ]; then
    _log "✓ Cache hit! Using cached image."
    cp "$cached_image" "$output_image"
else
    _log "Cache miss. Generating new image..."

    # Apply selected effect (with resize built-in)
    effect_function="apply_effect_${DESIRED_EFFECT//-/_}"

    if declare -f "$effect_function" > /dev/null; then
        _log "Applying effect: $DESIRED_EFFECT (resize: ${RESIZE_PERCENT}%)"
        $effect_function "$wallpaper" "$output_image"
    else
        _error "Unknown effect: $DESIRED_EFFECT, using original image"
        maybe_resize "$wallpaper" "$output_image"
    fi

    # Save to cache
    cp "$output_image" "$cached_image"

    _log "✓ Image generated and cached"
fi

# --- 5. Create Rasi file ---
echo "* { current-image: url(\"$output_image\", height); }" > "$rasifile"

# --- 6. Cleanup old cache files (keep last 10) ---
ls -t "$CACHE_DIR"/cache_* 2>/dev/null | tail -n +11 | xargs -r rm --

_log "✅ Done!"
_log "Output image: $output_image"
_log "Rasi file: $rasifile"
