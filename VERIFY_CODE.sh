#!/bin/bash
# Verification script to check all planned code files exist

echo "==================================="
echo "harbour-ua-alerts Code Verification"
echo "==================================="
echo ""

# Define expected files
declare -a QML_FILES=(
    "qml/harbour-ua-alerts.qml"
    "qml/cover/CoverPage.qml"
    "qml/pages/MainPage.qml"
    "qml/pages/SettingsPage.qml"
    "qml/pages/RegionSelectPage.qml"
    "qml/pages/AboutPage.qml"
    "qml/components/UkraineMap.qml"
)

declare -a JS_FILES=(
    "qml/js/API.js"
    "qml/js/SettingsManager.js"
    "qml/js/TokenManager.js"
    "qml/js/NotificationManager.js"
    "qml/js/SoundManager.js"
)

declare -a PYTHON_FILES=(
    "src/api/alerts_client.py"
)

declare -a CONFIG_FILES=(
    "harbour-ua-alerts.pro"
    "harbour-ua-alerts.desktop"
    "launcher"
    ".gitignore"
)

declare -a DOC_FILES=(
    "README.md"
    "PLAN.md"
    "SECURITY_PLAN.md"
    "ALERT_SOUND_ARCHITECTURE.md"
    "API_REFERENCE.md"
    "DISCLAIMER.md"
    "LICENSE"
    "CHANGELOG.md"
    "STATUS.md"
    "ASSETS_NEEDED.md"
)

declare -a RESOURCE_FILES=(
    "icons/harbour-ua-alerts.svg"
    "resources/map/ukraine_regions.svg"
    "resources/map/ukraine_map_clean.svg"
    "resources/map/oblast_mapping.json"
)

declare -a SOUND_FILES=(
    "sounds/ATTRIBUTION.md"
    "sounds/README.md"
    "sounds/convert_sounds.sh"
)

# Check function
check_files() {
    local category=$1
    shift
    local files=("$@")
    local count=0
    local total=${#files[@]}
    
    echo "Checking $category..."
    for file in "${files[@]}"; do
        if [ -f "$file" ]; then
            echo "  ✓ $file"
            ((count++))
        else
            echo "  ✗ $file (MISSING)"
        fi
    done
    echo "  $count/$total files found"
    echo ""
}

# Run checks
check_files "QML Files" "${QML_FILES[@]}"
check_files "JavaScript Modules" "${JS_FILES[@]}"
check_files "Python Files" "${PYTHON_FILES[@]}"
check_files "Configuration Files" "${CONFIG_FILES[@]}"
check_files "Documentation" "${DOC_FILES[@]}"
check_files "Resources" "${RESOURCE_FILES[@]}"
check_files "Sound Files" "${SOUND_FILES[@]}"

# Summary
echo "==================================="
echo "Verification Complete!"
echo "==================================="

# Count totals
total_files=0
for arr in QML_FILES[@] JS_FILES[@] PYTHON_FILES[@] CONFIG_FILES[@] DOC_FILES[@] RESOURCE_FILES[@] SOUND_FILES[@]; do
    eval "files=(\"\${$arr}\")"
    total_files=$((total_files + ${#files[@]}))
done

echo "Total expected files: $total_files"
echo ""
