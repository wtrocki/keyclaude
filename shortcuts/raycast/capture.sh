#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Capture
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🌱
# @raycast.packageName AI Skills
# @raycast.description Log an event (+ optional note) to this week's Notes
# @raycast.shortcut ctrl+opt+g

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/capture" win --clipboard +ingest
