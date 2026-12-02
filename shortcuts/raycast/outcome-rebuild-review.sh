#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Outcome + Review
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🔍
# @raycast.packageName AI Skills
# @raycast.description Two-step: outline → Plannotator review → final (with link lookup)
# @raycast.shortcut ctrl+opt+shift+p

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/outcome" rebuild +links +ingest +review --clipboard
