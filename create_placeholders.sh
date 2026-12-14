#!/bin/bash
# Create minimal placeholder files for build

echo "Creating placeholder PNG icons..."

# Create minimal 1x1 pixel PNG files as placeholders
# These will prevent build failures, replace with real icons later

# Function to create minimal PNG
create_minimal_png() {
    local file=$1
    local size=$2
    # Create a simple colored square as placeholder
    convert -size ${size}x${size} xc:#0057B8 -fill #FFD700 -draw "circle $((size/2)),$((size/2)) $((size/2)),$((size/4))" \
        -fill white -gravity center -pointsize $((size/6)) -annotate 0 "UA" \
        "$file" 2>/dev/null || echo "ImageMagick not available, creating empty file"
    
    # If convert failed, create empty file
    if [ ! -f "$file" ]; then
        touch "$file"
        echo "Warning: Created empty placeholder for $file"
    fi
}

mkdir -p icons/86x86 icons/128x128 icons/172x172

# Try to create icons with ImageMagick if available
if command -v convert &> /dev/null; then
    create_minimal_png "icons/86x86/harbour-ua-alerts.png" 86
    create_minimal_png "icons/128x128/harbour-ua-alerts.png" 128
    create_minimal_png "icons/172x172/harbour-ua-alerts.png" 172
    echo "✓ Icons created with ImageMagick"
else
    # Create minimal valid PNG files (1x1 blue pixel)
    # PNG header for 1x1 blue pixel
    echo -ne '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02\x00\x00\x00\x90wS\xde\x00\x00\x00\x0cIDATx\x9cc\xf8\x0f\x00\x00\x01\x01\x00\x05\x18\xd8N\x00\x00\x00\x00IEND\xaeB`\x82' > icons/86x86/harbour-ua-alerts.png
    cp icons/86x86/harbour-ua-alerts.png icons/128x128/harbour-ua-alerts.png
    cp icons/86x86/harbour-ua-alerts.png icons/172x172/harbour-ua-alerts.png
    echo "✓ Minimal PNG placeholders created (replace with real icons!)"
fi

echo ""
echo "Placeholder files created. Please replace with real icons:"
ls -lh icons/*/harbour-ua-alerts.png

