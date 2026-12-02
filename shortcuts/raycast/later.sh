#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Later: Add Action
# @raycast.mode silent

# Optional parameters:
# @raycast.icon ⏳
# @raycast.packageName AI Skills
# @raycast.description Turn clipboard text into an action item in this week's note (supports CONTEXT: USE ABOVE)
# @raycast.shortcut ctrl+opt+l

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/later" --clipboard +ingest
