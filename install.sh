#!/usr/bin/env bash
# install.sh — install all KeyClaude dependencies and macOS shortcuts.
#
# Run once after cloning. Safe to re-run.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ── helpers ──────────────────────────────────────────────────────────────────

check() { command -v "$1" &>/dev/null; }

require_brew() {
  if ! check brew; then
    echo "Homebrew is required but not installed."
    echo "Install it: https://brew.sh"
    exit 1
  fi
}

install_if_missing() {
  local bin="$1" formula="${2:-$1}"
  if check "$bin"; then
    echo "  ok  $bin"
  else
    echo "  installing $formula..."
    brew install "$formula"
  fi
}

# ── 1. Homebrew tools ─────────────────────────────────────────────────────────

echo "==> Checking required tools"
require_brew
install_if_missing pandoc        # slides: markdown → reveal.js HTML
# Support both Claude Code 2.x and OpenCode 2.0
if check claude; then
  echo "  ok  claude (Claude Code)"
elif check opencode; then
  echo "  ok  opencode (OpenCode 2.0)"
else
  echo "  No AI CLI found. Install claude or opencode manually."
  echo "  - claude:   npm install -g @anthropic-ai/claude-code"
  echo "  - opencode: brew install opencode"
fi

# ── 2. KeyClaude config ──────────────────────────────────────────────────────

echo ""
echo "==> Creating keyclaude config"
KEYCLAUDE_CONFIG="$HOME/.config/keyclaude/config"
mkdir -p "$(dirname "$KEYCLAUDE_CONFIG")"

# Symlink bin directory into ~/.config/keyclaude/bin for direct shortcut access
ln -sfn "$REPO_DIR/bin" "$HOME/.config/keyclaude/bin"

# Source existing config if present, so install respects prior settings
[[ -f "$KEYCLAUDE_CONFIG" ]] && source "$KEYCLAUDE_CONFIG"

KEYCLAUDE_DATA_REPO="${KEYCLAUDE_DATA_REPO:-$HOME/notes/data}"
KEYCLAUDE_AI_BACKEND="${KEYCLAUDE_AI_BACKEND:-${KEYCLAUDE_AI:-auto}}"
KEYCLAUDE_REPO_DIR="${KEYCLAUDE_REPO_DIR:-$REPO_DIR}"
cat << EOF > "$KEYCLAUDE_CONFIG"
KEYCLAUDE_DATA_REPO=$KEYCLAUDE_DATA_REPO
KEYCLAUDE_AI_BACKEND=$KEYCLAUDE_AI_BACKEND
KEYCLAUDE_REPO_DIR=$KEYCLAUDE_REPO_DIR
EOF
# Preserve optional model overrides (KEYCLAUDE_MODEL, KEYCLAUDE_MODEL_<MODE>)
for _k in $(compgen -v | grep '^KEYCLAUDE_MODEL' || true); do
  printf '%s=%s\n' "$_k" "${!_k}" >> "$KEYCLAUDE_CONFIG"
done
echo "  ok  $KEYCLAUDE_CONFIG → KEYCLAUDE_DATA_REPO=$KEYCLAUDE_DATA_REPO, KEYCLAUDE_AI_BACKEND=$KEYCLAUDE_AI_BACKEND, KEYCLAUDE_REPO_DIR=$KEYCLAUDE_REPO_DIR"

# ── 3. Data directories ──────────────────────────────────────────────────────

echo ""
echo "==> Creating data directories"
mkdir -p "$KEYCLAUDE_DATA_REPO/weekly" "$KEYCLAUDE_DATA_REPO/growth/reviews"
echo "  ok  $KEYCLAUDE_DATA_REPO"

# ── 4. AI agent skills ───────────────────────────────────────────────────────

echo ""
echo "==> Installing AI agent skills"
SKILLS_SRC="$REPO_DIR/.claude/skills"

install_skills() {
  local dst="$1"
  mkdir -p "$dst"
  for src in "$SKILLS_SRC"/*/; do
    [[ -f "$src/SKILL.md" ]] || continue
    skill_name="$(basename "$src")"
    dst_dir="$dst/$skill_name"
    mkdir -p "$dst_dir"
    cp "$src/SKILL.md" "$dst_dir/SKILL.md"
    echo "  ok  $dst/$skill_name"
  done
}

install_skills "$HOME/.claude/skills"
install_skills "$HOME/.opencode/skills"

# ── 5. macOS Shortcuts (Outcome Quick Actions) ────────────────────────────────

echo ""
echo "==> Installing macOS Service shortcuts"
"$REPO_DIR/shortcuts/install.sh"

# ── 6. Done ───────────────────────────────────────────────────────────────────

echo ""
echo "Done."
echo ""
echo "Next steps:"
echo "  1. Assign keyboard shortcuts in:"
echo "     System Settings → Keyboard → Keyboard Shortcuts → Services → Text"
echo "     Suggested: ⌃⌥R Polish  ⌃⌥S Shorten  ⌃⌥E Elaborate  ⌃⌥P Outcome"
echo ""
echo "  2. Try it: select any text → hit ⌃⌥R (Polish)"
echo ""
echo "  3. Use /slides in your AI CLI to generate a new slide deck"
