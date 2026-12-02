#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Polish
# @raycast.mode silent

# Optional parameters:
# @raycast.icon ✏️
# @raycast.packageName AI Skills
# @raycast.description Light edit: fix clarity, keep structure and links
# @raycast.shortcut ctrl+opt+r

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/outcome" polish --clipboard
