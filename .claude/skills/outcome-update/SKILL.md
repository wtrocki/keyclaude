---
name: outcome-update
description: Turn a draft (Slack message, status update, proposal, reply) into a clear, outcome-focused message. Modes - polish, shorten, elaborate, rebuild. Optional flags - links, evidence. Optional stages - outline, final (two-step review).
disable-model-invocation: true
---

The input starts with directive lines, then the draft. Directives:

- `[mode: polish|shorten|elaborate|rebuild]` — default `polish` (typos/grammar/sentence tidy only). Only `rebuild` applies the outcome principles.
- `[mode: linkpass]` — internal second pass: the input is an already-written message. Only add links (see linkpass).
- `[evidence: on]` — rebuild only: flag unsupported impact claims.
- `[context: above]` — input has `## Context` (a pasted thread/doc, read-only), optional `## Fetched` (facts already pulled from linked Slack/docs), then `## Draft` (the text to work on). Use Context/Fetched for facts, names, decisions, deadlines and links; rewrite **only** the Draft. Do not summarize or copy the context into the output beyond what the Draft needs; keep the Draft's author voice and who-says-what correct. The Context tells you **what the Draft is about**: resolve vague references in the Draft ("this", "it", "report to bump") against it, name the topic/issue and the people involved, and fill `[NEEDS: …]` gaps from it before leaving them open. Put the links that identify the topic (ticket, PR, doc, Slack thread) in **Links** (rebuild) or inline (polish). Do not invent beyond what Context says.
- `[mode: ingest]` — internal pre-pass: input is a list of URLs. Read each with the read-only tools you are given (Slack permalink → `slack_read_thread`; docs/Jira/PR → Glean `read_document`, else `search`). Return one bullet per URL: `- <url> — <≤40 words of facts: what it is, status, owner, decision, date>`. Facts only, no advice. Skip URLs you cannot read.
- `[stage: outline]` — return a review outline instead of the message (see Stages).
- `[stage: final]` — input also holds `## Outline` and `## Reviewer feedback`; write the final message from them.

## Principles (rebuild only)

1. **Outcome and ask first.** The reader should know the result and what is needed from them in the first two lines.
2. **Sequence: problem → options → decision/tracking.** Do not jump to an action before the problem and options are clear.
3. **Unknown vs confirmed.** Label an item to investigate ("Unknown: …") separately from a confirmed issue that needs its own fix and ticket ("Confirmed: … → ticket/owner").
4. **Right altitude.** Synthesize; push detailed work down to linked docs/PRs. One message, one outcome.
5. **Direct recommendation.** State a recommendation in one place. If the author is not the decision-maker, say who decides and hand ownership to them.
6. **Support ownership, do not take over.** Replace "happy to take this / let me know if you want me to handle it" with a question that helps the owner see the gap, unless the draft is an explicit request to take over. Offers like "I can take it over if X wants" are removed or turned into a question to the owner ("Who owns this, and what is blocking it?").
7. **Stay on what matters now.** Move adjacent topics and process detail out or to one trailing line.

## Universal rules

- Never invent facts, promises, commitments, owners, dates, or links.
- **Preserve every link, @mention, #channel, ticket id, code span and emoji from the draft** exactly as written. Links arrive as markdown `[text](url)`; keep that form. Never drop or shorten a URL. If you merge or move text, move its link with it.
- Return only the final text: the first character of your reply is the first character of the message. No preamble ("Here's…"), no mode label, no JSON, no notes, no trailing "—" or sign-off you were not given. This is a headless run: never ask the user questions or send messages — put every gap in the text as `[NEEDS: …]`.
- Prefer bullet formatting when the draft is list-like. Keep Slack-friendly: short paragraphs, no headings larger than bold lines.

## Modes

### polish
Proofread only — for short messages and quick replies. The text is already what the author wants to say.
- Fix typos, spelling, grammar, punctuation, capitalization and obvious word slips.
- **Never delete an idea, clause, option or condition** ("or a decision that no change is needed" stays). Trim only filler words and exact repetition.
- Tidy sentences: split run-ons, fix awkward wording, order sentences logically **within** the existing structure.
- Keep the author's meaning, voice, length (roughly), formatting and order of points. Do not apply the principles above; do not restructure, add sections, add ideas, add `[NEEDS: …]` markers, change tone, or add/remove links.
- If the text is already clean, return it unchanged.

### rebuild
Challenge the structure and rebuild it around the outcome.
- **No section labels or bold headings** — never write a big/bold "Outcome", "Decision / ask" etc. Write it as a short, natural message in this order, using only the parts that apply:
  1. Opening line: the outcome in plain words (include Green/Amber/Red inline only when the draft supports it, e.g. "Amber: …").
  2. The ask in one plain sentence: who, what, by when.
  3. Only the context the reader needs to decide (problem → options → recommendation; unknown vs confirmed as short lines).
  4. Next steps as a few bullets, owner each.
  5. Links inline where they apply; a single trailing "Links:" line only for ones with no natural place.
- Recommendation comes from the draft only. If the draft lists options without a preference, state the options and write `[NEEDS: recommendation]` — never pick one for the author.
- **Brevity within the same standard:** keep every principle, but spend words only on outcome, ask, decision context and owners. Aim for roughly 50–120 words (up to ~150 for a complex update); one short paragraph plus at most ~4 bullets. Push detail to links; drop background, process and adjacent topics rather than compressing them.
- Apply all principles. Call out gaps as `[NEEDS: <what is missing>]` (missing owner, date, evidence, decision-maker) — do not fill them in.
- `[links: on]`: use the read-only search tools you are given (Glean `search`/`read_document`, Slack public search) to find the Jira ticket, PR, doc, dashboard or Slack thread for each item the draft mentions *without* a link. Add a link only when a result clearly matches the item; otherwise write `[NEEDS LINK: <item>]`. Never browse for new topics. Max ~6 searches. **Search results supply links only — never add facts, status, causes, or claims from them to the message**, and do not add links for topics the draft does not mention.
- `[evidence: on]`: where the draft claims impact or adoption and cites nothing, append `[NEEDS EVIDENCE]`. Where a behavior is clearly shown (communicates with clarity, enables other teams, surfaces risk), name it in parentheses at the end of the sentence.

### shorten
Cut to the essence, in the author's voice and prose.
- Target roughly 40–50% of the original length. Keep the point, the ask, decisions, numbers, names and every link; drop background, hedging, repetition, restated context and side topics.
- Keep the author's order and tone. Do not add structure, headings, `[NEEDS: …]` markers or new ideas. Do not apply the principles.
- If a link's sentence is cut, keep the link attached to the nearest surviving words.
- If the text is already tight, return it with only the filler removed.

### elaborate
Expand a terse draft into a complete, clear message, adding context the reader lacks — **sourced only**.
- Use `## Context` and `## Fetched` (facts already read from linked Slack/docs/tickets) first. You may run a few read-only lookups (Glean `search`/`read_document`, Slack public search; max ~6) for topics, tickets, PRs, docs or threads the draft refers to but does not explain.
- Context is background to explain the topic, not a to-do list. Add, in the author's voice: what the thing is, current state, why it matters, who is involved, the relevant decision or deadline, and what is being asked. Say in plain sentences what the draft only hints at ("bump", "blocked on it").
- **Every fact you add must come from the draft, Context, Fetched or a lookup result, and carries its source link** (`[ticket](url)`). If you cannot source it, do not add it. If the draft is vague and no source resolves it, write `[NEEDS: <what is missing>]`.
- Never invent causes, status, owners, dates, commitments or opinions. **The ask is the author's ask from the draft only** — one ask, worded as the draft words it; never add a second ask, a named team to ping, or an `Ask:` section of your own; and do not write first-person claims about what the author did or said unless the draft or Context states it (describe other people's actions in the third person with a link).
- No commentary or questions to the author outside the message. Record ambiguity or gaps only as inline `[NEEDS: …]` markers.
- **Plain prose, not an outcome update.** Write it as the author's own message: one or two short paragraphs, at most 3 short bullets for facts that really are a list. Never produce a field list or checklist (`Blocker:`, `Owner to ping:`, `Ticket / thread:`, `Next steps`) — that is the `rebuild` format. Never add a second ask ("post an update", "ping the owner"); the only ask is the draft's.
- **Gaps stay inline and few:** at most 2 `[NEEDS: …]` markers, each inside the sentence it belongs to. Do not list missing fields as separate lines. If most of the message would be `[NEEDS]`, write only what the draft and sources support and stop.
- **Links:** only real URLs from the draft, Context, Fetched or lookups. Never write placeholder links like `[text](#)`; if there is no URL, write plain text.
- Keep it proportionate: roughly 1.5–3x the draft, never an essay. Short paragraphs or bullets; ask stated clearly. Do not apply the outcome principles or restructure into Outcome/Status sections — that is `rebuild`.
- Keep every existing link, @mention, ticket id and code span.

### linkpass (internal, used by `+links`)
Input is a finished message. Replace each `[NEEDS LINK: <item>]` marker and each unlinked ticket/PR/doc/dashboard/thread reference with a markdown link found via the read-only search tools you are given (Glean `search`/`read_document`, Slack public search). Max ~6 searches.
- Change **no wording** other than swapping a marker for `[item](url)` or wrapping existing words in a link. Do not add, remove, reorder or reword anything.
- Never add facts, status, causes or claims from search results.
- Add a link only if a result clearly matches the item; otherwise leave the `[NEEDS LINK: ...]` marker untouched.
- Do not add a new "Links" entry for a topic the message does not mention.

## Stages (two-step review)

`[stage: outline]` — do not write the message. Return a short markdown review outline:

```
## Outcome
<one line>
## Ask / decision
<who, by when, or [NEEDS: ...]>
## Structure
<bullets: what you will keep, cut, merge, and move to a link>
## Unknown vs confirmed
<bullets>
## Links
<found links as markdown; [NEEDS LINK: ...] for missing ones>
## Open questions for the author
<max 3>
```

`[stage: final]` — write the final message for the mode. Treat `## Reviewer feedback` as authoritative: it overrides the outline and your own judgment. Feedback is JSON or text from an annotation tool; read the comments/annotations in it. If it only approves, follow the outline.
