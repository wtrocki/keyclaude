#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Shorten
# @raycast.mode silent

# Optional parameters:
# @raycast.icon ✂️
# @raycast.packageName AI Skills
# @raycast.description Cut to the essence in your own voice (~half length)
# @raycast.shortcut ctrl+opt+s

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/outcome" shorten --clipboard
