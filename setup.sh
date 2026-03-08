#!/bin/bash
# V60 Brew Assistant — one-command project setup
# Run this once to generate the Xcode project

set -e

echo "☕ V60 Brew Assistant — Project Setup"
echo "────────────────────────────────────"

# 1. Accept Xcode license if needed
if ! xcodebuild -license check 2>/dev/null; then
    echo "→ Accepting Xcode license (requires sudo)..."
    sudo xcodebuild -license accept
fi

# 2. Install xcodegen if missing
if ! command -v xcodegen &>/dev/null; then
    echo "→ Installing xcodegen..."
    brew install xcodegen
fi

# 3. Generate Xcode project
echo "→ Generating V60BrewAssistant.xcodeproj..."
xcodegen generate

echo ""
echo "✓ Done! Open the project:"
echo "  open V60BrewAssistant.xcodeproj"
echo ""
echo "Then select your simulator/device and press ▶ to run."
