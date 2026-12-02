# KeyClaude

![KeyClaude Logo](slides/examples/data/logo.png)

**Engineering Personal Assistant**

A personal productivity layer for engineers that uses keyboard shortcuts to trigger AI agents directly from the desktop. Agents perform scheduled tasks, weekly planning, and message rewriting — without breaking your flow.

---

## Why KeyClaude

Engineers spend significant time on two things that shouldn't require much effort:

**Writing.** Slack messages, PR replies, doc comments — you write a draft, it's rough, and you either spend five minutes polishing it or send it rough. KeyClaude lets you select any text, hit a key, and get a rewritten version in your clipboard in seconds, from any app.

**Context switching.** Fetching relevant data before replying, pulling up last week's notes before a meeting, surfacing what matters before a 1:1 — each lookup is a small tax that compounds. KeyClaude agents do the fetch automatically, injecting context before you act.

---

## Core Capabilities

### Rewrite
Keyboard shortcuts rewrite a draft message in four formats — **Polish** (typos and sentence tidy), **Shorten** (cut to the essence), **Elaborate** (expand a terse draft with sourced context from linked Slack/docs via MCP) and **Outcome** (rebuild around outcome, ask and next steps as a short plain message with no section headings, links pulled via MCP). Slack links are preserved. Writing insights surface inline so you improve over time — not just in this message.

### Native Mac Shortcuts
Agent skills are bound to system-level shortcuts for low-friction access from any app. Select text, hit the key, get the result. No alt-tabbing, no copy-paste workflow.

### Raycast Integration
Extensions expose agent skills as Raycast actions, composable with existing Raycast workflows. Use KeyClaude skills anywhere Raycast is already in your muscle memory.

### Context-Aware Enrichment
Skills can fetch and inject relevant data from MCP servers (Glean, GitHub, Slack, and others) before sending. Your messages arrive with the right context already attached.

### Scheduled Learning Sessions
Agents deliver scheduled lessons based on user-triggered sessions — coaching that adapts to your cadence and what you're actually working on.

### Slide Deck Creator
Type `/slides <topic>` in your AI CLI to generate a complete reveal.js presentation. The skill writes a Markdown source file and builds a standalone HTML deck via pandoc. Includes a MongoDB-branded CSS theme; works with any reveal.js theme. Edit the Markdown and rebuild with the printed pandoc command.

---

## Quick Start

### 3 Daily Actions

| Action | When | How |
|--------|------|-----|
| **Rewrite** | Before sending anything important | Select text → `⌃⌥R` Polish, `⌃⌥S` Shorten, `⌃⌥E` Elaborate, `⌃⌥P` Outcome (or copy → Raycast for link-safe rich text) |
| **Later** | Save a task from Slack or anywhere | Select text → `⌃⌥L` (adds to this week's note) |
| **Capture** | After a notable outcome, 1:1, or review | Select the event text → `⌃⌥G` (or `pbpaste \| keyclaude-capture`) |

### Weekly Actions

| Action | When | How |
|--------|------|-----|
| **Weekly note** | Monday create, Friday review | `keyclaude-weekly-init` / `keyclaude-weekly-review` |

NOTE: Weekly review is an advanced feature. Start with Rewrite, Later, and Capture. 

### Install

```bash
# 1. Clone
git clone https://github.com/wtrocki/keyclaude.git
cd keyclaude

# 2. Run setup (config, macOS shortcuts, brew deps)
./install.sh
```

The bin scripts support both **Claude Code 2.x** and **OpenCode 2.0**. By default, it prefers Claude Code and falls back to OpenCode. You can explicitly configure the backend via `KEYCLAUDE_AI_BACKEND=claude` or `opencode` in `~/.config/keyclaude/config` (or `keyclaude config set KEYCLAUDE_AI_BACKEND=claude`).

Alternatively, install globally via npm to get all commands on PATH:

```bash
npm install -g .
keyclaude install
```

Suggested key bindings:

| Action | Key |
|--------|-----|
| Polish | `⌃⌥R` |
| Shorten | `⌃⌥S` |
| Elaborate | `⌃⌥E` |
| Outcome | `⌃⌥P` |
| Outcome + Review (two-step, Plannotator) | `⌃⌥⇧P` |
| Capture | `⌃⌥G` |
| Later: Add Action | `⌃⌥L` |

Each key maps 1:1 to an Automator Service (Services → Text) and a Raycast command of the same name. Services take plain text only; Raycast keeps Slack links.

### Give a rewrite more context (all commands)

A short reply ("bump", "this is blocked on it") means nothing without the thread it answers. Hand the thread to the command as read-only context.

**How**
1. Select and copy the whole thread, doc excerpt or email (`⌘C`).
2. Paste it into the composer where you write your reply.
3. Under it, add the marker line, then your own text:

   ```
   <pasted thread / doc excerpt>
   CONTEXT: USE ABOVE as context - here is my reply:
   <your draft, action, or note>
   ```
4. Select **everything** (`⌘A`) and trigger the command (Raycast, so Slack links survive).
5. The result is only your rewritten reply. The pasted thread is never in the output.

#### What the context does, per command

[Polish](#context-polish) · [Shorten](#context-shorten) · [Elaborate](#context-elaborate) · [Outcome](#context-outcome) · [Capture](#context-capture) · [Later](#context-later)

##### Context: Polish
Resolves vague words ("it", "this", "the report") and keeps names, ticket ids and links right. Your wording is not changed beyond typo and sentence fixes.

##### Context: Shorten
Same as Polish: resolves vague references and keeps names, ids and links, while cutting to about half the length in your voice.

##### Context: Elaborate
Primary source of facts. Expands your terse reply using the thread plus linked Slack/docs/tickets; every added fact carries its link. Gaps stay as inline `[NEEDS: …]`.

##### Context: Outcome
Fills `[NEEDS: …]` gaps (owner, date, decision-maker), names the topic, and links the ticket/PR/thread inline. The result stays a short plain message, with no section headings.

##### Context: Capture
The text above the marker is the event; the text below is your own note for the future. The result is one dated line with the source link and your note, added to this week's `## Notes`.

##### Context: Later
Takes the topic and the source link for the to-do line. The result is one `- [ ]` line in this week's `## Later`.

**Rules**
- Marker is case-insensitive; `CTX: ABOVE` also works. It must be on its own line.
- No text below the marker → the command stops with an error.
- `+ingest` (set by the Raycast Outcome, Later and Capture commands) first reads Slack/doc links found in the text through Glean/Slack and adds the facts as extra context. Use it when you paste only a permalink instead of the whole thread.
- Context is read-only: nothing above the marker is rewritten, summarized or copied into the output beyond what your reply needs.
- Mac **Services** (the Automator shortcuts) only receive plain text, so Slack links in the pasted thread are lost there. Use the Raycast commands when links matter.

---

## Skills

Skills are stateless — they transform input into structured output.

| Skill | What it does |
|-------|-------------|
| `outcome-update` | Outcome/status update from a draft: `polish` (proofread only: typos, grammar, tidy sentences — default), `shorten` (cut to the essence, ~half length, same voice), `elaborate` (expand a terse draft; always ingests linked Slack/docs and may search Glean/Slack read-only, adds only sourced facts), `rebuild` = the Outcome format (long-form; `+links` pulls links via Glean/Slack, `+evidence` flags claims, `+review` = outline → Plannotator → final). Keeps Slack links |
| `weekly-review` | Synthesize a weekly note into five bullets: Focus, Cross-team Quality, Priority Shift, Priority Judgment, Mentorship Signal |
| `capture` | Log an event from selected text as one dated line in this week's `## Notes`; add your own note for the future below a `CONTEXT: USE ABOVE … here is my note:` line |
| `later` | Save selected text as one to-do line with its link in this week's `## Later` |
| `monthly-review` | Summarise a period's weekly notes into a snapshot: impact stories, what closed, draft next period. Judged against the `## Review context` section of the data repo's `AGENTS.md`, if present |
| `slides` | Generate a reveal.js slide deck from a topic: `/slides <topic>` — outputs editable Markdown + standalone HTML |

---

## CLI

The `keyclaude` command manages installation, configuration, and review:

```bash
keyclaude install                # Run full setup
keyclaude config                 # Show current config
keyclaude config set KEYCLAUDE_DATA_REPO=/path/to/data   # Change data directory
keyclaude review weekly          # Open current week in Plannotator
```

Individual commands are also available directly:

```bash
keyclaude-outcome rebuild +links # Outcome/status update from clipboard/stdin
keyclaude-later                  # Add action to this week's note
keyclaude-capture                # Log an event to this week's Notes
```

## Plannotator

KeyClaude integrates with [Plannotator](https://github.com/wtrocki/plannotator) for browser-based annotation of your data files. Use it to review and annotate your backlog, weekly notes, and work log without leaving your flow.

```bash
# Review and annotate any data file:
keyclaude review backlog         # Annotate your task backlog
keyclaude review work-log        # Annotate your work evidence log
keyclaude review weekly          # Annotate current week's note
keyclaude review weekly 2026-W33 # Annotate a specific week
keyclaude review writing         # Annotate writing insights

# Or open any file directly:
plannotator annotate ~/Projects/engineering-notes/data/weekly/2026-W33.md
```

## Data repo contract (`AGENTS.md`)

Every AI call that touches your data folder (`capture`, `later`, `monthly-review`, `weekly-review`, the writing-insights step of `outcome`) runs **inside** `$KEYCLAUDE_DATA_REPO`. The folder's own `AGENTS.md` is the contract: layout, weekly-note headings, entry formats, and rules for agents (never invent facts, keep links, append only what was asked).

- Claude Code reads it through a one-line `CLAUDE.md` in the data folder: `@AGENTS.md`. OpenCode reads `AGENTS.md` natively.
- Missing `AGENTS.md` = no change: the call just runs where it was.
- Change the contract by editing that file. No script edits needed.
- Side effect: those AI sessions are stored under the data repo, not in the KeyClaude repo.
- Outcome rewrites (`polish`, `shorten`, `elaborate`, `rebuild`) don't touch your data and don't use it.

Starter (`$KEYCLAUDE_DATA_REPO/AGENTS.md`):

```markdown
# Data repo contract
## Layout
weekly/YYYY-WNN.md (one note per ISO week) · growth/reviews/<cutoff>.md · writing-insights.md
## Weekly note
Headings in order: Planned, Done, Blockers / Risks, Cross-team, Notes, Impact Items, Later. Never rename or delete one.
## Rules for agents
Never invent facts or links. Keep links exact. Append only what was asked. Treat content as private.
## Review context (optional)
Goals, themes and expectations the monthly review is judged against.
```

---

## Config

All configuration lives in `~/.config/keyclaude/config`. This file is sourced by every script — no env vars, no LaunchAgents, no `.zshrc` changes needed.

| Key | Default | Purpose |
|-----|---------|---------|
| `KEYCLAUDE_DATA_REPO` | `$HOME/notes/data` | Where weekly notes, growth logs, and later tasks are stored |
| `KEYCLAUDE_MODEL` | unset (CLI default) | Model for every AI call. Claude: alias or id (`haiku`, `sonnet`); OpenCode: `provider/model` |
| `KEYCLAUDE_MODEL_<MODE>` | unset | Per-mode override for `bin/outcome`: `_POLISH`, `_SHORTEN`, `_ELABORATE`, `_REBUILD`. Beats `KEYCLAUDE_MODEL` |

```bash
# View:   keyclaude config
# Change: keyclaude config set KEYCLAUDE_DATA_REPO=/Users/you/wherever
# Cheap model for quick edits, stronger for rebuild:
keyclaude config set KEYCLAUDE_MODEL=haiku
keyclaude config set KEYCLAUDE_MODEL_REBUILD=sonnet
```

The config file is a simple shell snippet — you can edit it directly: `vim ~/.config/keyclaude/config`

---

## Architecture

### Two-repo model

`keyclaude` is the **engine**: skills, agents, bin scripts, and shortcuts. No personal data lives here.

Your data directory (`$KEYCLAUDE_DATA_REPO`) is the **data layer**: weekly notes, leadership log, and work-specific context. The engine reads from it and writes back to it.

```
keyclaude/                    $KEYCLAUDE_DATA_REPO/
  bin/weekly-init      ──writes──▶   weekly/YYYY-WNN.md
  bin/weekly-review    ──reads ──▶   weekly/YYYY-WNN.md
                       ──writes──▶   weekly/YYYY-WNN.md (## Weekly Review appended)
  bin/outcome          ──writes──▶   writing-insights.md
  bin/later            ──writes──▶   weekly/YYYY-WNN.md (## Later)
  bin/capture          ──writes──▶   weekly/YYYY-WNN.md (## Notes)
  bin/monthly-review   ──reads ──▶   weekly/*.md (+ data repo AGENTS.md)
                       ──writes──▶   growth/reviews/YYYY-MM-DD.md
```

### Bin Scripts

| Script | Usage |
|--------|-------|
| `bin/outcome` | `echo "text" \| bin/outcome [polish\|shorten\|elaborate\|rebuild] [+links] [+evidence] [+review] [--clipboard]` — `--clipboard` reads rich text so Slack links survive |
| `bin/later` | `echo "text" \| bin/later [--clipboard] [+ingest]` — to-do line + link into the weekly note |
| `bin/capture` | `echo "text" \| bin/capture [--clipboard] [+ingest]` — dated event line (+ your note) into the weekly note |
| `bin/weekly-init` | `bin/weekly-init [YYYY-WNN]` — create a new weekly note |
| `bin/weekly-review` | `bin/weekly-review [YYYY-WNN]` — synthesize into five bullets |
| `bin/monthly-review` | `bin/monthly-review [YYYY-MM-DD]` — snapshot the period since the last cutoff into `growth/reviews/<cutoff>.md` |

---

## Status

This project is in active development. Planned work includes:

- [ ] Scheduled agent sessions (lesson delivery, weekly prompts)
- [ ] Deeper MCP integration for context enrichment (Glean, GitHub, Slack)
- [ ] Custom data source injection for domain-specific workflows
- [ ] Expanded Raycast extension surface

Contributions and feedback welcome.
