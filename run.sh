#!/usr/bin/env bash
# ------------------------------------------------------------
# run.sh - one-command launcher for Scalable Node.js REST API (Node.js + Express + MongoDB)
#
# Usage:
#   ./run.sh          Install dependencies (if needed) and start with auto-reload (nodemon)
#   ./run.sh start    Start with plain node (production style)
# ------------------------------------------------------------
ENTRY="server.js"
set -euo pipefail
cd "$(dirname "$0")"

MODE="${1:-dev}"

# 1. Check Node.js
if ! command -v node >/dev/null 2>&1; then
  echo "Error: Node.js is not installed. Get it from https://nodejs.org" >&2
  exit 1
fi
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "Error: Node.js 18+ is required (found $(node -v))." >&2
  exit 1
fi

# 2. Make sure a .env file exists
if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example."
  echo "Edit .env and set MONGO_URI to your MongoDB connection string, then run ./run.sh again."
  exit 1
fi
if ! grep -q '^MONGO_URI=.\+' .env; then
  echo "Error: MONGO_URI is empty in .env" >&2
  exit 1
fi

# 3. Install dependencies on first run or when package.json changed
if [ ! -d node_modules ] || [ package.json -nt node_modules ]; then
  echo "Installing dependencies..."
  if [ -f package-lock.json ]; then npm ci; else npm install; fi
fi

# 4. Start the server
case "$MODE" in
  dev)   npx --yes nodemon "$ENTRY" ;;
  start) node "$ENTRY" ;;
  *) echo "Unknown mode: $MODE (use dev | start)" >&2; exit 1 ;;
esac
