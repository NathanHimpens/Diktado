#!/bin/bash

# Diktado Installation Script
# Installs dependencies for the Hammerspoon voice-to-text extension

set -e

echo "=== Diktado Installation ==="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Homebrew is installed
if ! command -v brew &> /dev/null; then
    echo -e "${RED}Homebrew is not installed.${NC}"
    echo "Install it from: https://brew.sh"
    exit 1
fi

echo -e "${GREEN}✓${NC} Homebrew found"

# Install sox (for audio recording)
echo ""
echo "Installing sox (audio recording)..."
if command -v rec &> /dev/null; then
    echo -e "${GREEN}✓${NC} sox already installed"
else
    brew install sox
    echo -e "${GREEN}✓${NC} sox installed"
fi

# Install whisper-cpp
echo ""
echo "Installing whisper-cpp..."
if command -v whisper-cli &> /dev/null; then
    echo -e "${GREEN}✓${NC} whisper-cpp already installed"
else
    brew install whisper-cpp
    echo -e "${GREEN}✓${NC} whisper-cpp installed"
fi

# Download whisper model
MODEL_DIR="$HOME/.config/whisper-cpp/models"
MODEL_FILE="$MODEL_DIR/ggml-small.bin"

echo ""
echo "Setting up whisper model..."
mkdir -p "$MODEL_DIR"

if [ -f "$MODEL_FILE" ]; then
    echo -e "${GREEN}✓${NC} Whisper small model already exists"
else
    echo "Downloading whisper small model (~466MB)..."
    echo "This may take a few minutes..."
    
    # Download from Hugging Face
    curl -L "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin" \
        -o "$MODEL_FILE" \
        --progress-bar
    
    echo -e "${GREEN}✓${NC} Model downloaded to $MODEL_FILE"
fi

# Check if Hammerspoon is installed
echo ""
echo "Checking Hammerspoon..."
if [ -d "/Applications/Hammerspoon.app" ]; then
    echo -e "${GREEN}✓${NC} Hammerspoon found"
else
    echo -e "${YELLOW}!${NC} Hammerspoon not found in /Applications"
    echo "  Install from: https://www.hammerspoon.org/"
    echo "  Or run: brew install --cask hammerspoon"
fi

# Setup Hammerspoon config
HAMMERSPOON_DIR="$HOME/.hammerspoon"
SPOONS_DIR="$HAMMERSPOON_DIR/Spoons"
DIKTADO_SPOON="$SPOONS_DIR/Diktado.spoon"

echo ""
echo "Setting up Hammerspoon configuration..."
mkdir -p "$SPOONS_DIR"

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create/update the Diktado spoon
mkdir -p "$DIKTADO_SPOON"
cp "$SCRIPT_DIR/init.lua" "$DIKTADO_SPOON/init.lua"
echo -e "${GREEN}✓${NC} Diktado spoon installed to $DIKTADO_SPOON"

# Check if init.lua exists and add Diktado loading
INIT_FILE="$HAMMERSPOON_DIR/init.lua"
if [ ! -f "$INIT_FILE" ]; then
    echo "-- Hammerspoon configuration" > "$INIT_FILE"
    echo "" >> "$INIT_FILE"
fi

# Check if Diktado is already configured
if grep -q "Diktado" "$INIT_FILE"; then
    echo -e "${GREEN}✓${NC} Diktado already configured in init.lua"
else
    echo "" >> "$INIT_FILE"
    echo "-- Diktado: Voice-to-Text" >> "$INIT_FILE"
    echo "hs.loadSpoon(\"Diktado\")" >> "$INIT_FILE"
    echo "spoon.Diktado:bindHotkeys()" >> "$INIT_FILE"
    echo "spoon.Diktado:start()" >> "$INIT_FILE"
    echo -e "${GREEN}✓${NC} Added Diktado to Hammerspoon init.lua"
fi

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Usage:"
echo "  • Press ${YELLOW}Cmd+Shift+R${NC} to start recording"
echo "  • Press ${YELLOW}Cmd+Shift+R${NC} again to stop and transcribe"
echo "  • Press ${YELLOW}Cmd+Shift+T${NC} to toggle between auto-paste and clipboard-only mode"
echo ""
echo "Next steps:"
echo "  1. Open Hammerspoon (or reload config if already running)"
echo "  2. Grant microphone access when prompted"
echo "  3. Grant accessibility access for auto-paste feature"
echo ""
echo -e "${GREEN}Enjoy voice-to-text! 🎤${NC}"
