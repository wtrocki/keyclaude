#!/usr/bin/env bash
# install.sh — symlink Quick Action workflows from this repo into ~/Library/Services/.
#
# Run once to install; the workflows in shortcuts/ are the source of truth.
# Re-run to update after pulling changes.
#
# After installing:
#   1. Select text in any app
#   2. Right-click → Services → choose a workflow
#   3. Result lands in your clipboard; Glass sound plays
#   Note: Services receive plain text only (Slack links are lost). For link-safe
#   rewrites copy first and use the Raycast commands in shortcuts/raycast/.
#
# Assign keyboard shortcuts:
#   System Settings → Keyboard → Keyboard Shortcuts → Services → Text
#   Suggested (same as Raycast): ⌃⌥R Polish  ⌃⌥S Shorten  ⌃⌥E Elaborate  ⌃⌥P Outcome
#              ⌃⌥⇧P Outcome + Review  ⌃⌥G Capture  ⌃⌥L Later: Add Action
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICES_DIR="$HOME/Library/Services"

# Remove stale entries for known prefixes before re-linking
for stale in "$SERVICES_DIR"/Rewrite:\ *.workflow "$SERVICES_DIR"/Outcome:\ *.workflow "$SERVICES_DIR"/Action:\ *.workflow "$SERVICES_DIR"/TLDR.workflow; do
  [[ -e "$stale" || -L "$stale" ]] && rm -rf "$stale" && echo "Removed: $stale"
done

link_workflow() {
  local name="$1"
  local src="$SCRIPT_DIR/${name}.workflow"
  local dst="$SERVICES_DIR/${name}.workflow"

  if [[ ! -d "$src" ]]; then
    echo "Error: source not found: $src" >&2
    exit 1
  fi

  # Remove previous copy or symlink if present
  if [[ -e "$dst" || -L "$dst" ]]; then
    rm -rf "$dst"
  fi

  ln -s "$src" "$dst"
  echo "Linked: $dst → $src"
}

link_workflow "Polish"
link_workflow "Shorten"
link_workflow "Elaborate"
link_workflow "Outcome"
link_workflow "Outcome + Review"
link_workflow "Capture"
link_workflow "Later: Add Action"

echo ""
echo "Done. Shortcuts are installed but inert until you assign keys manually."
echo "  System Settings → Keyboard → Keyboard Shortcuts → Services → Text"
echo "  Suggested: ⌃⌥R Polish  ⌃⌥S Shorten  ⌃⌥E Elaborate  ⌃⌥P Outcome  ⌃⌥⇧P Outcome + Review"
echo "             ⌃⌥G Capture  ⌃⌥L Later: Add Action"
