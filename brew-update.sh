#!/bin/bash

# Log file location
LOG_FILE="$HOME/Library/Logs/brew-update.log"

# Function to log messages with timestamp
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "Starting Homebrew update..."

# Set the correct PATH for Homebrew binaries
export PATH="/opt/homebrew/bin:$PATH" 

# Update Homebrew formulae and casks
log "Updating Homebrew..."
brew update >> "$LOG_FILE" 2>&1

# Create a temporary file to capture output for parsing
TEMP_LOG=$(mktemp)

# Upgrade all outdated packages (formulae)
log "Upgrading formulae..."
brew upgrade 2>&1 | tee -a "$LOG_FILE" "$TEMP_LOG" > /dev/null

# Upgrade all outdated casks (applications)
log "Upgrading casks..."
brew upgrade --cask --greedy 2>&1 | tee -a "$LOG_FILE" "$TEMP_LOG" > /dev/null

# Check if Ollama needs a restart
if grep -Fq "brew services restart ollama" "$TEMP_LOG"; then
    log "Ollama update detected. Restarting ollama service..."
    brew services restart ollama >> "$LOG_FILE" 2>&1
fi

# Remove temp file
rm "$TEMP_LOG"

# Clean up old versions
log "Cleaning up..."
brew cleanup >> "$LOG_FILE" 2>&1

log "Update complete."
