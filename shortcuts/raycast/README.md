# Raycast Shortcuts

Script Commands for outcome/status updates via the clipboard. Each reads the clipboard's **rich text** (so Slack links survive), calls `bin/outcome`, and writes plain text + HTML back (paste into Slack keeps links).

## Commands

| Command | Key | What it does |
|---------|-----|-------------|
| Polish | `⌃⌥R` | Proofread — typos, grammar, tidy sentences. Keeps structure and links |
| Shorten | `⌃⌥S` | Cut to the essence (~half length), same voice |
| Elaborate | `⌃⌥E` | Expand a terse draft; pulls context from linked Slack/docs via Glean (sourced facts only) |
| Outcome | `⌃⌥P` | Long-form rebuild: outcome, status, ask, next steps; looks up missing links (`+links +ingest`) |
| Outcome + Review | `⌃⌥⇧P` | Two-step: outline → Plannotator review → final |
| Later: Add Action | `⌃⌥L` | Selected text → one to-do line + link in this week's `## Later` |
| Capture | `⌃⌥G` | Event (thread, PR, meeting) + optional own note → one dated line in this week's `## Notes` |

## Setup

1. [Install Raycast](https://www.raycast.com/) if you haven't already.
2. Open **Raycast → Settings → Extensions → Script Commands**.
3. Click **Add Directories** and select this `shortcuts/raycast/` folder.
4. The commands appear immediately with keyboard shortcuts pre-configured.

Raycast picks up file changes live — pulling this repo updates the commands automatically.

## Usage

1. Copy the text you want to rewrite (`⌘C`)
2. Trigger the shortcut (the shortcut)
3. Paste the result (`⌘V`)

### With extra context
Paste the thread above your reply, add `CONTEXT: USE ABOVE as context - here is my reply:` on its own line, select everything and trigger any command above. Only the text below the marker is rewritten; the thread is read-only context. See the main README, "Give a rewrite more context".

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| Commands not appearing | Confirm `shortcuts/raycast/` is added in Raycast → Settings → Extensions → Script Commands |
| Permission denied | Run `chmod +x shortcuts/raycast/*.sh` from the repo root |
| Empty clipboard after trigger | Run `pbpaste \| bin/outcome polish --clipboard` in terminal to see the error |
| `claude: command not found` | Add `~/.local/bin` and `/opt/homebrew/bin` to `PATH` in your shell profile |
| Shortcut conflicts | Reassign in Raycast → Settings → Extensions → find "AI Skills" → edit shortcut |
