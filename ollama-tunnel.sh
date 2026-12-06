#!/usr/bin/env bash
set -euo pipefail

# Usage: ./ollama-tunnel.sh user@your-server
REMOTE="${1:?Usage: $0 user@your-server}"
LOCAL_PORT="${LOCAL_PORT:-11434}"
REMOTE_PORT="${REMOTE_PORT:-11434}"

echo "Opening SSH tunnel to $REMOTE (Ctrl+C to stop)..."
ssh -N \
  -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  -L "127.0.0.1:${LOCAL_PORT}:127.0.0.1:${REMOTE_PORT}" \
  "$REMOTE"
