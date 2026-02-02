-- Diktado: Voice-to-Text for Hammerspoon using whisper.cpp
-- Hold Cmd+Shift+R to record, release to transcribe and paste

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "Diktado"
obj.version = "1.0"
obj.author = "Diktado"
obj.license = "MIT"

-- Configuration (can be overridden)
obj.whisperPath = "/opt/homebrew/bin/whisper-cli"
obj.modelPath = os.getenv("HOME") .. "/.config/whisper-cpp/models/ggml-small.bin"
obj.tempAudioFile = "/tmp/diktado_recording.wav"
obj.soxPath = "/opt/homebrew/bin/rec"
obj.language = "fr"  -- Set to your preferred language, or "auto" for auto-detect
obj.autoPaste = true -- true = auto-paste, false = clipboard only

-- Internal state
obj.isRecording = false
obj.recordingTask = nil

-- Logging helper
local function log(msg)
    print("[Diktado] " .. msg)
end

-- Check if a file exists
local function fileExists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

-- Check dependencies
function obj:checkDependencies()
    -- Check whisper-cpp
    if not fileExists(self.whisperPath) then
        -- Try alternative path
        local altPath = "/usr/local/bin/whisper-cli"
        if fileExists(altPath) then
            self.whisperPath = altPath
        else
            hs.alert.show("whisper-cpp not found. Please install it first.")
            log("whisper-cpp not found at: " .. self.whisperPath)
            return false
        end
    end
    
    -- Check model
    if not fileExists(self.modelPath) then
        hs.alert.show("Whisper model not found at: " .. self.modelPath)
        log("Model not found at: " .. self.modelPath)
        return false
    end
    
    -- Check sox (rec command)
    if not fileExists(self.soxPath) then
        -- Try alternative path
        local altPath = "/usr/local/bin/rec"
        if fileExists(altPath) then
            self.soxPath = altPath
        else
            hs.alert.show("sox not found. Install with: brew install sox")
            log("sox (rec) not installed")
            return false
        end
    end
    
    return true
end

-- Start recording audio
function obj:startRecording()
    if self.isRecording then
        log("Already recording")
        return
    end
    
    if not self:checkDependencies() then
        return
    end
    
    self.isRecording = true
    log("Starting recording...")
    hs.alert.show("🎤 Recording... (press again to stop)", 2)
    
    -- Remove old recording if exists
    os.remove(self.tempAudioFile)
    
    -- Start recording with sox (rec command) directly via hs.task
    -- -c 1: mono, -r 16000: 16kHz sample rate (required by whisper)
    self.recordingTask = hs.task.new(self.soxPath, function(exitCode, stdOut, stdErr)
        log("Recording stopped with exit code: " .. tostring(exitCode))
    end, {"-c", "1", "-r", "16000", "-b", "16", self.tempAudioFile})
    self.recordingTask:start()
end

-- Stop recording and transcribe
function obj:stopRecording()
    if not self.isRecording then
        log("Not recording")
        return
    end
    
    self.isRecording = false
    log("Stopping recording...")
    
    -- Terminate the recording task
    if self.recordingTask and self.recordingTask:isRunning() then
        self.recordingTask:terminate()
    end
    
    -- Small delay to ensure file is written
    hs.timer.doAfter(0.5, function()
        self:transcribe()
    end)
end

-- Transcribe the recorded audio
function obj:transcribe()
    if not fileExists(self.tempAudioFile) then
        hs.alert.show("No recording found")
        log("Recording file not found")
        return
    end
    
    log("Transcribing...")
    hs.alert.show("⏳ Transcribing...", 1)
    
    -- Build whisper command
    local langArg = ""
    if self.language and self.language ~= "auto" then
        langArg = string.format("-l %s", self.language)
    end
    
    local cmd = string.format(
        "'%s' -m '%s' -f '%s' %s -nt -np 2>/dev/null",
        self.whisperPath,
        self.modelPath,
        self.tempAudioFile,
        langArg
    )
    
    -- Run transcription asynchronously
    hs.task.new("/bin/bash", function(exitCode, stdOut, stdErr)
        if exitCode == 0 and stdOut and stdOut ~= "" then
            -- Clean up the output (remove leading/trailing whitespace)
            local text = stdOut:gsub("^%s+", ""):gsub("%s+$", "")
            
            if text ~= "" then
                self:handleTranscription(text)
            else
                hs.alert.show("No speech detected")
                log("Empty transcription")
            end
        else
            hs.alert.show("Transcription failed")
            log("Transcription error: " .. (stdErr or "unknown"))
        end
        
        -- Clean up temp file
        os.remove(self.tempAudioFile)
    end, {"-c", cmd}):start()
end

-- Handle the transcribed text
function obj:handleTranscription(text)
    log("Transcription: " .. text)
    
    -- Copy to clipboard
    hs.pasteboard.setContents(text)
    
    if self.autoPaste then
        -- Auto-paste into active application
        hs.alert.show("✓ " .. text:sub(1, 50) .. (text:len() > 50 and "..." or ""), 2)
        hs.timer.doAfter(0.1, function()
            hs.eventtap.keyStroke({"cmd"}, "v")
        end)
    else
        -- Just show notification
        hs.alert.show("📋 Copied: " .. text:sub(1, 50) .. (text:len() > 50 and "..." or ""), 2)
    end
end

-- Toggle auto-paste mode
function obj:toggleAutoPaste()
    self.autoPaste = not self.autoPaste
    local mode = self.autoPaste and "Auto-paste" or "Clipboard only"
    hs.alert.show("Diktado: " .. mode)
    log("Mode changed to: " .. mode)
end

-- Toggle recording (start/stop)
function obj:toggleRecording()
    if self.isRecording then
        self:stopRecording()
    else
        self:startRecording()
    end
end

-- Bind hotkeys
function obj:bindHotkeys(mapping)
    mapping = mapping or {
        record = {{"cmd", "shift"}, "r"},
        toggleMode = {{"cmd", "shift"}, "t"}
    }
    
    -- Main recording hotkey (toggle mode: press to start, press again to stop)
    hs.hotkey.bind(mapping.record[1], mapping.record[2], function()
        self:toggleRecording()
    end)
    
    -- Toggle auto-paste mode hotkey
    if mapping.toggleMode then
        hs.hotkey.bind(mapping.toggleMode[1], mapping.toggleMode[2], function()
            self:toggleAutoPaste()
        end)
    end
    
    log("Hotkeys bound: " .. mapping.record[1][1] .. "+" .. mapping.record[1][2] .. "+" .. mapping.record[2] .. " (toggle recording)")
    log("Toggle paste mode: cmd+shift+t")
    
    return self
end

-- Start the extension
function obj:start()
    log("Starting Diktado...")
    
    if self:checkDependencies() then
        hs.alert.show("Diktado ready! Press Cmd+Shift+R to record", 2)
        log("Diktado started successfully")
    else
        log("Diktado started with missing dependencies")
    end
    
    return self
end

-- Stop the extension
function obj:stop()
    if self.isRecording then
        self:stopRecording()
    end
    log("Diktado stopped")
    return self
end

return obj
