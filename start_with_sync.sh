#!/bin/bash

set -e

# Configuration
export DATA_DIR="${DATA_DIR:-/app/data}"
export HF_STORAGE_REPO="${HF_STORAGE_REPO:-your-username/open-webui-storage}"
export SYNC_INTERVAL="${SYNC_INTERVAL:-300}"  # 5 minutes

echo "Starting Open WebUI with HF Dataset persistence..."
echo "Data directory: $DATA_DIR"
echo "HF Repository: $HF_STORAGE_REPO"

# Create data directory
mkdir -p "$DATA_DIR"

# Download existing data on startup
echo "Syncing data from Hugging Face..."
python3 /app/sync_storage.py download

# Function to handle graceful shutdown
cleanup() {
    echo "Shutting down gracefully..."
    
    # Upload final data state
    echo "Uploading final data state..."
    python3 /app/sync_storage.py upload
    
    # Kill background processes
    kill $SYNC_PID 2>/dev/null || true
    kill $WEBUI_PID 2>/dev/null || true
    
    exit 0
}

# Set up signal handlers
trap cleanup SIGTERM SIGINT

# Background sync function
background_sync() {
    while true; do
        sleep $SYNC_INTERVAL
        echo "Periodic sync to Hugging Face..."
        python3 /app/sync_storage.py upload
    done
}

# Start background sync
background_sync &
SYNC_PID=$!

# Start Open WebUI
echo "Starting Open WebUI..."

# Set environment variables for Open WebUI
export WEBUI_SECRET_KEY="${WEBUI_SECRET_KEY:-$(openssl rand -hex 32)}"
export DATA_DIR="$DATA_DIR"

# Start Open WebUI in background
/app/backend/start.sh &
WEBUI_PID=$!

# Wait for Open WebUI process
wait $WEBUI_PID
