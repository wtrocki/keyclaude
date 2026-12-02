#!/usr/bin/env bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Elaborate
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🔎
# @raycast.packageName AI Skills
# @raycast.description Expand a terse draft; pull missing context from linked Slack/docs via Glean
# @raycast.shortcut ctrl+opt+e

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$(dirname "$SCRIPT_DIR")")"
"$REPO_ROOT/bin/outcome" elaborate --clipboard
