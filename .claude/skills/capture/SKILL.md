---
name: capture
description: Capture an event (Slack thread, PR, meeting, incident) from selected text as one dated line for the weekly note, plus the user's own note for the future.
disable-model-invocation: true
---

Input is `## Context` (read-only event text, optional), optional `## Fetched` (facts from linked Slack/docs), and `## Draft`.

- With `## Context`: the event is the Context; the Draft is the user's own note.
- Without it: the Draft is the event itself and there is no note.

Output exactly one bullet, nothing else:

```
- **<what happened, one short sentence>** [source](<url>) — Note: <user's note>
```

- Facts only from the input; never invent numbers, names, dates or links. No judgement, no "win"/"feedback" labelling.
- Source link: the best link present (Slack permalink, PR, doc, Jira), including links that appear only in Context or Fetched. Keep exact URLs. If none, omit the link.
- Keep the user's note verbatim (fix only obvious typos). Omit ` — Note: …` when there is no note.
