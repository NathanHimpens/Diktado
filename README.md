# Diktado

A Hammerspoon extension for local voice-to-text transcription using whisper.cpp.

## Features

- **Toggle recording**: Press `Cmd+Shift+R` to start recording, press again to stop and transcribe
- **Local transcription**: Uses whisper.cpp for fast, private, offline transcription
- **Auto-paste**: Automatically pastes transcribed text into your active application
- **Clipboard mode**: Toggle to clipboard-only mode with `Cmd+Shift+T`
- **Multi-language**: Supports French, English, and many other languages
- **No cloud**: Everything runs locally on your Mac

## Requirements

- macOS
- [Hammerspoon](https://www.hammerspoon.org/)
- [whisper.cpp](https://github.com/ggerganov/whisper.cpp) (installed via Homebrew)
- [sox](http://sox.sourceforge.net/) (for audio recording)

## Quick Install

Run the installation script:

```bash
cd /path/to/diktado
chmod +x install.sh
./install.sh
```

This will:
1. Install `sox` and `whisper-cpp` via Homebrew
2. Download the whisper small model (~466MB)
3. Set up the Hammerspoon spoon
4. Configure your `~/.hammerspoon/init.lua`

## Manual Installation

### 1. Install Dependencies

```bash
# Install Homebrew if needed
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install sox (for recording)
brew install sox

# Install whisper-cpp
brew install whisper-cpp
```

### 2. Download Whisper Model

```bash
mkdir -p ~/.config/whisper-cpp/models
curl -L "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.bin" \
    -o ~/.config/whisper-cpp/models/ggml-small.bin
```

### 3. Install the Spoon

```bash
mkdir -p ~/.hammerspoon/Spoons/Diktado.spoon
cp init.lua ~/.hammerspoon/Spoons/Diktado.spoon/
```

### 4. Configure Hammerspoon

Add to your `~/.hammerspoon/init.lua`:

```lua
-- Diktado: Voice-to-Text
hs.loadSpoon("Diktado")
spoon.Diktado:bindHotkeys()
spoon.Diktado:start()
```

### 5. Reload Hammerspoon

Click the Hammerspoon menu bar icon → "Reload Config"

## Usage

| Hotkey | Action |
|--------|--------|
| `Cmd+Shift+R` | Start recording (press once) |
| `Cmd+Shift+R` | Stop and transcribe (press again) |
| `Cmd+Shift+T` | Toggle auto-paste / clipboard-only |

## Configuration

You can customize Diktado in your `init.lua`:

```lua
local diktado = require('Spoons.Diktado.init')

-- Use a different model (tiny, base, small, medium, large)
diktado.modelPath = os.getenv("HOME") .. "/.config/whisper-cpp/models/ggml-base.bin"

-- Set language (or "auto" for auto-detect)
diktado.language = "fr"  -- French by default

-- Start in clipboard-only mode
diktado.autoPaste = false

-- Custom hotkeys
diktado:bindHotkeys({
    record = {{"cmd", "alt"}, "r"},      -- Change recording hotkey
    toggleMode = {{"cmd", "alt"}, "t"}   -- Change toggle hotkey
})

diktado:start()
```

### Available Models

| Model | Size | Speed | Accuracy |
|-------|------|-------|----------|
| tiny | ~75MB | Fastest | Basic |
| base | ~142MB | Fast | Good |
| small | ~466MB | Medium | Better |
| medium | ~1.5GB | Slow | Great |
| large | ~3GB | Slowest | Best |

Download other models:
```bash
# Example: download base model
curl -L "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin" \
    -o ~/.config/whisper-cpp/models/ggml-base.bin
```

## Permissions

Diktado needs the following macOS permissions:

1. **Microphone Access**: For recording audio
2. **Accessibility Access**: For auto-paste feature (simulating Cmd+V)

Grant these in System Preferences → Security & Privacy → Privacy.

## Troubleshooting

### "whisper-cpp not found"
Make sure whisper-cpp is installed and in your PATH:
```bash
brew install whisper-cpp
which whisper-cpp
```

### "Model not found"
Download the model to the expected location:
```bash
ls ~/.config/whisper-cpp/models/
```

### "sox not found"
Install sox:
```bash
brew install sox
```

### No audio recorded
- Check microphone permissions in System Preferences
- Ensure your microphone is working

### Auto-paste not working
- Grant Accessibility access to Hammerspoon in System Preferences
- Try clipboard-only mode with `Cmd+Shift+T`

## How It Works

```
┌─────────────────────────────────────────────────────────────┐
│                         Diktado                              │
├─────────────────────────────────────────────────────────────┤
│  1. User presses Cmd+Shift+R                                │
│     └─> sox (rec) starts recording to /tmp/diktado.wav      │
│                                                             │
│  2. User presses Cmd+Shift+R again                          │
│     └─> Recording stops                                     │
│                                                             │
│  3. whisper-cpp transcribes audio                           │
│     └─> Local, offline, private                             │
│                                                             │
│  4. Text is pasted (or copied to clipboard)                 │
│     └─> Ready to use in any application                     │
└─────────────────────────────────────────────────────────────┘
```

## License

MIT
