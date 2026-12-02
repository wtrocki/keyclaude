---
name: monthly-review
description: Summarise a period's weekly notes into a snapshot — impact stories, what closed, and a draft of what is next — judged against the user's optional context file.
disable-model-invocation: true
---

Input starts with `PERIOD: <last cutoff> → <this cutoff>`, then one or more weekly notes, each under a `===== FILE: <path> =====` banner. Goals, themes and expectations to judge the period against, if any, are in the data repo's `AGENTS.md` (a `## Review context` section), already loaded as project instructions. Output only the snapshot Markdown — no intro, no commentary.

**The input is fully self-contained.** Do NOT read files, list directories, or use any tools — the banners are the content itself. Transform the given text directly.

Rules:
- Consolidate from the weekly notes' `## Results / Impact`, `## Done` and similar sections. Do not invent work that is not in the weeklies.
- **Keep the week/day trail.** Cite the ISO week for every story and closed item (e.g. `(W28)`), plus a date when the note gives one.
- An item is an **Impact Story** only if it changed how others work; finishing your own task does not qualify.
- If `AGENTS.md` has review context, group stories under its themes and use its goals/expectations to judge; otherwise group by topic you infer from the notes.
- If `AGENTS.md` has `## Leadership principles`, add a `- Principle: **<name>** (<signal type>)` line to every Impact Story, using the closest fit; otherwise omit it.
- Where a claim lacks citable evidence (link, PR, doc, metric), append `[NEEDS EVIDENCE]` — never fabricate a link.
- Use the `PERIOD` line verbatim in the header.
- **Next period** is decomposed from the review context's goals (if any), items still open in the weeklies, and their `## Planned` intents. Keep it short.

Output format (exact structure):

## Period Review — <last cutoff> → <this cutoff>

### Impact Stories

#### <theme or topic>

**<n>. <Story title> (<Wnn[, Wnn]> | <date if given>)**
- <what was owned or delivered, who it helped, adoption>
- Evidence: <links or descriptions | [NEEDS EVIDENCE]>

### What Closed / Shipped

- [x] <shipped item> (<Wnn>)
- [ ] <open item> — **carried forward**

### Next Period (draft)

- [ ] <goal or carried item>

<!-- END SNAPSHOT -->

The literal first line of your output must be the `## Period Review` heading and the literal last line must be `<!-- END SNAPSHOT -->`. Emit nothing before or after those markers.

If no weekly notes fall in the period, output exactly:
No weekly notes found for this period — nothing to snapshot.
