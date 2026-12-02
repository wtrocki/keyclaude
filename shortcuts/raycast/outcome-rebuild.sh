#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Outcome
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🎯
# @raycast.packageName AI Skills
# @raycast.description Rebuild outcome-first, look up missing links via Glean/Slack
# @raycast.shortcut ctrl+opt+p

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/outcome" rebuild +links +ingest --clipboard
