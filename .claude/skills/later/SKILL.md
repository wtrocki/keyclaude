---
name: later
description: Turn selected text (a Slack message, thread, idea, request) into one to-do line with its link, for a queue of tasks to come back to.
disable-model-invocation: true
---

Input is text to save for later. With `[context: above]` it has `## Context` (read-only thread/doc), optional `## Fetched`, and `## Draft`: the Draft is what the user wants to do; Context supplies the topic and links.

Return **one** line, nothing else — plain text, no code fence:

```
- [ ] <the task, short, in the user's own words> [source](<url>)
```

- Keep it to one line. Keep the user's wording; correct spelling and capitalisation (names, products) and make it clear enough to understand weeks later. No estimates, no rationale, no owner/due unless the user wrote them.
- Link: the best link that identifies the source (Slack permalink, Jira, PR, doc), from the text, Context or Fetched. Keep exact URLs. Extra links go after the first, as `[link](url)`. If none exists, omit the link.
- If the Draft is empty or only a link, name the task from Context.
- Never invent facts, names, dates or links.
