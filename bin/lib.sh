# lib.sh — shared helpers for KeyClaude bin scripts
#
# Provides an `ai` command supporting both Claude Code (`claude`) and OpenCode 2.0 (`opencode`).
# Prefers `claude` (Claude Code 2.x) by default for clean and fast piped execution,
# falling back to OpenCode 2.0. Can be configured via KEYCLAUDE_AI_BACKEND in
# ~/.config/keyclaude/config (claude|opencode).

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$HOME/.opencode/bin:${PATH:-}"

_ENV_DATA_REPO="${KEYCLAUDE_DATA_REPO:-}"   # explicit env override beats config
CONFIG_FILE="$HOME/.config/keyclaude/config"
if [[ -f "$CONFIG_FILE" ]]; then
  source "$CONFIG_FILE"
fi
[[ -n "$_ENV_DATA_REPO" ]] && KEYCLAUDE_DATA_REPO="$_ENV_DATA_REPO"
export KEYCLAUDE_DATA_REPO="${KEYCLAUDE_DATA_REPO:-$HOME/notes/data}"
# Optional model override: KEYCLAUDE_MODEL (all scripts) and/or KEYCLAUDE_MODEL_<MODE>
# (bin/outcome only: POLISH, SHORTEN, ELABORATE, REBUILD). Unset = CLI default.
# claude: alias or id (haiku, sonnet, claude-haiku-5-5); opencode: provider/model.
[[ -n "${KEYCLAUDE_MODEL:-}" ]] && export KEYCLAUDE_MODEL
export KEYCLAUDE_AI_BACKEND="${KEYCLAUDE_AI_BACKEND:-${KEYCLAUDE_AI:-auto}}"

_resolve_weekly() {
  local week="${1:-$(date +"%Y-W%V")}"
  local dir="${2:-$KEYCLAUDE_DATA_REPO/weekly}"
  if [[ -f "$dir/${week}.md" ]]; then
    echo "$week"; return 0
  fi
  if [[ -z "${1:-}" ]]; then
    local latest; latest=$(ls -r "$dir"/????-W??.md 2>/dev/null | head -1)
    [[ -n "$latest" ]] && { basename "$latest" .md; return 0; }
    echo "$week"; return 1
  fi
  echo "$week"; return 1
}

_run_with_timeout() {
  local sec="$1"
  shift
  if command -v timeout &>/dev/null; then
    timeout "$sec" "$@"
  else
    "$@"
  fi
}

_find_claude() {
  if command -v claude &>/dev/null; then
    command -v claude
    return 0
  fi
  for dir in "$HOME/.local/bin" "/opt/homebrew/bin" "/usr/local/bin"; do
    if [[ -x "$dir/claude" ]]; then
      echo "$dir/claude"
      return 0
    fi
  done
  return 1
}

_find_opencode() {
  if command -v opencode &>/dev/null; then
    command -v opencode
    return 0
  fi
  for dir in "$HOME/.opencode/bin" "$HOME/.local/bin" "/opt/homebrew/bin" "/usr/local/bin"; do
    if [[ -x "$dir/opencode" ]]; then
      echo "$dir/opencode"
      return 0
    fi
  done
  return 1
}

_CLAUDE=$(_find_claude || true)
_OPCODE=$(_find_opencode || true)

_BACKEND="$KEYCLAUDE_AI_BACKEND"
if [[ "$_BACKEND" == "auto" ]]; then
  if [[ -n "$_CLAUDE" ]]; then
    _BACKEND="claude"
  elif [[ -n "$_OPCODE" ]]; then
    _BACKEND="opencode"
  fi
fi

if [[ "$_BACKEND" == "claude" && -n "$_CLAUDE" ]]; then
  # disableAllHooks: user-level hooks (mode/inbox hooks) corrupt headless output.
  # Do NOT use --setting-sources project: it hides ~/.claude/skills, so
  # /outcome-update is "not installed" whenever cwd is not this repo.
  ai() {
    local input
    input=$(cat)
    local attempt=0
    until printf '%s' "$input" | _run_with_timeout "${KEYCLAUDE_AI_TIMEOUT:-60}" "$_CLAUDE" -p --settings '{"disableAllHooks":true}' ${KEYCLAUDE_MODEL:+--model "$KEYCLAUDE_MODEL"} "$@" 2>/dev/null; do
      attempt=$((attempt + 1))
      [[ $attempt -ge 3 ]] && return 1
      sleep 2
    done
  }
elif [[ "$_BACKEND" == "opencode" && -n "$_OPCODE" ]]; then
  ai() {
    local input
    input=$(cat)
    local attempt=0
    local raw=""
    until raw=$(printf '%s' "$input" | _run_with_timeout "${KEYCLAUDE_AI_TIMEOUT:-60}" "$_OPCODE" run --format json ${KEYCLAUDE_MODEL:+--model "$KEYCLAUDE_MODEL"} "$@" 2>/dev/null); do
      attempt=$((attempt + 1))
      [[ $attempt -ge 3 ]] && return 1
      sleep 2
    done

    if command -v jq &>/dev/null; then
      printf '%s\n' "$raw" | jq -r -s '[.[] | select(.type=="text") | .part.text] | join("")'
    else
      python3 -c '
import sys, json
out = []
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        obj = json.loads(line)
        if obj.get("type") == "text":
            out.append(obj.get("part", {}).get("text", ""))
    except Exception:
        pass
print("".join(out), end="")
' <<< "$raw"
    fi
  }
else
  echo "Error: neither claude nor opencode found (or selected backend '$_BACKEND' unavailable)" >&2
  exit 1
fi

# ai_data: like `ai`, but runs inside the data repo so the AI CLI picks up its
# AGENTS.md (the contract for everything under $KEYCLAUDE_DATA_REPO). Claude Code
# reads it through the repo's CLAUDE.md (`@AGENTS.md`); OpenCode reads it natively.
# Use for any call that reads or writes the data repo.
ai_data() {
  if [[ -f "$KEYCLAUDE_DATA_REPO/AGENTS.md" ]]; then
    ( cd "$KEYCLAUDE_DATA_REPO" && ai "$@" )
  else
    ai "$@"
  fi
}

_KEYCLAUDE_LIB_DIR="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]:-$0}")")" && pwd)"

# ── clipboard helpers (rich text so Slack links survive) ─────────────────────

# Print the clipboard as markdown. Uses the HTML flavor when present (keeps
# hyperlinks), otherwise falls back to plain text.
clipboard_markdown() {
  local html=""
  html=$(osascript -e 'the clipboard as «class HTML»' 2>/dev/null \
    | perl -ne 'if (/^«data HTML([0-9A-Fa-f]+)»/) { print pack("H*", $1) }' 2>/dev/null || true)
  if [[ -n "$html" ]] && command -v pandoc &>/dev/null; then
    local md
    md=$(printf '%s' "$html" | pandoc -f html -t gfm --wrap=none 2>/dev/null || true)
    if [[ -n "$md" ]]; then printf '%s' "$md"; return 0; fi
  fi
  pbpaste
}

# Put text on the clipboard as plain text plus HTML (markdown links → anchors).
clipboard_set() {
  local text="$1" html=""
  if command -v pandoc &>/dev/null; then
    html=$(printf '%s' "$text" | pandoc -f gfm -t html --wrap=none 2>/dev/null || true)
  fi
  if [[ -n "$html" ]]; then
    OUTCOME_TEXT="$text" OUTCOME_HTML="$html" osascript -l JavaScript "$_KEYCLAUDE_LIB_DIR/clip-set.js" >/dev/null && return 0
  fi
  printf '%s' "$text" | pbcopy
}

# ── context marker + input helpers ───────────────────────────────────────────
#
# Select a whole thread, then type a marker line and your own text below it:
#
#     <pasted thread / doc excerpt>
#     CONTEXT: USE ABOVE as context - here is my reply:
#     <your draft / note / action>
#
# Everything above the marker is read-only context; everything below is the
# text the command works on. Without a marker the whole input is the body.

CONTEXT_MARKER_RE='^[[:space:]]*(CONTEXT|CTX)[[:space:]]*:[[:space:]]*(USE[[:space:]]+)?ABOVE'

# split_context "<input>"  → sets CONTEXT, BODY (CONTEXT empty when no marker)
split_context() {
  CONTEXT=""; BODY="$1"
  local out
  out=$(printf '%s' "$1" | python3 -I -c '
import re, sys
rx = re.compile(r"^\s*(?:CONTEXT|CTX)\s*:\s*(?:USE\s+)?ABOVE", re.I)
lines = sys.stdin.read().split("\n")
idx = None
for i, l in enumerate(lines):
    if rx.match(l):
        idx = i  # last marker wins
if idx is None:
    sys.stdout.write("N" + "\n".join(lines))
else:
    after = lines[idx]
    # text after the first ":" following the marker phrase on the same line belongs to the body
    m = re.match(r"^\s*(?:CONTEXT|CTX)\s*:\s*(?:USE\s+)?ABOVE[^:\n]*?(?:-|:|—)\s*(.*)$", after, re.I)
    tail = m.group(1) if m else ""
    # drop the instruction phrase itself ("as context - here is my reply:")
    tail = re.sub(r"^(?:as\s+context\s*[-:—]?\s*)?(?:here\s+is\s+my\s+[a-z ]+:?\s*)?", "", tail, flags=re.I)
    body = ([tail] if tail.strip() else []) + lines[idx+1:]
    sys.stdout.write("C" + "\n".join(lines[:idx]).strip() + "\x1e" + "\n".join(body).strip())
')
  if [[ "${out:0:1}" == "C" ]]; then
    out="${out:1}"
    CONTEXT="${out%%$'\x1e'*}"
    BODY="${out#*$'\x1e'}"
  else
    BODY="${out:1}"
  fi
}

# build_payload  → prints the model input from $CONTEXT / $BODY / $FETCHED
build_payload() {
  if [[ -n "${CONTEXT:-}" ]]; then
    printf '[context: above]\n## Context\n%s\n' "$CONTEXT"
    [[ -n "${FETCHED:-}" ]] && printf '\n## Fetched\n%s\n' "$FETCHED"
    printf '\n## Draft\n%s' "$BODY"
  else
    [[ -n "${FETCHED:-}" ]] && printf '## Fetched\n%s\n\n' "$FETCHED"
    printf '%s' "$BODY"
  fi
}

# ingest_context  → sets FETCHED: concise facts from URLs in context/body,
# read with read-only Slack/Glean tools. No-op when there are no URLs.
ingest_context() {
  FETCHED=""
  local urls
  urls=$(printf '%s\n%s' "${CONTEXT:-}" "${BODY:-}" | grep -Eo 'https?://[^ )>"]+' | sort -u | head -8 || true)
  [[ -z "$urls" ]] && return 0
  FETCHED=$(printf '[mode: ingest]\n%s\n' "$urls" | KEYCLAUDE_AI_TIMEOUT="${KEYCLAUDE_AI_TIMEOUT:-180}" \
    ai "/outcome-update" --allowedTools "mcp__glean_default__read_document,mcp__glean_default__search,mcp__claude_ai_Slack__slack_read_thread,mcp__claude_ai_Slack__slack_read_channel" \
    2>/dev/null || true)
}
