#!/bin/bash
# Sound Conversion Script for harbour-ua-alerts
# Converts the downloaded FLAC file to WAV format for all alert types

set -e

SOUNDS_DIR="$(dirname "$0")"
FLAC_FILE="$SOUNDS_DIR/alert_original.flac"

echo "==================================="
echo "harbour-ua-alerts Sound Converter"
echo "==================================="
echo ""

# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo "❌ ffmpeg is not installed!"
    echo ""
    echo "Please install ffmpeg:"
    echo "  Ubuntu/Debian: sudo apt install ffmpeg"
    echo "  Fedora: sudo dnf install ffmpeg"
    echo "  Arch: sudo pacman -S ffmpeg"
    echo ""
    exit 1
fi

# Check if FLAC file exists
if [ ! -f "$FLAC_FILE" ]; then
    echo "❌ FLAC file not found: $FLAC_FILE"
    echo ""
    echo "Please download the FLAC file first:"
    echo "  cd sounds/"
    echo "  curl -L 'https://cdn.freesound.org/sounds/263/263621.flac?...' -o alert_original.flac"
    echo ""
    exit 1
fi

echo "✓ ffmpeg found"
echo "✓ FLAC file found: $FLAC_FILE"
echo ""

# Convert to WAV (44.1kHz, mono, 16-bit)
echo "Converting FLAC to WAV..."
ffmpeg -i "$FLAC_FILE" -ar 44100 -ac 1 -sample_fmt s16 "$SOUNDS_DIR/air_raid.wav" -y
echo "✓ Created: air_raid.wav"

# Create copies for other alert types
for sound_type in drone missile artillery notification; do
    cp "$SOUNDS_DIR/air_raid.wav" "$SOUNDS_DIR/${sound_type}.wav"
    echo "✓ Created: ${sound_type}.wav"
done

echo ""
echo "==================================="
echo "✓ All sounds converted successfully!"
echo "==================================="
echo ""
echo "Sound files created:"
ls -lh "$SOUNDS_DIR"/*.wav
echo ""
echo "Sound attribution:"
echo "  Source: Freesound.org"
echo "  Sound ID: 263621"
echo "  Author: deleted_user_2906614"
echo "  License: CC0 (Public Domain)"
echo "  URL: https://freesound.org/people/deleted_user_2906614/sounds/263621/"
echo ""
