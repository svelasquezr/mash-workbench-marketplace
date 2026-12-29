---
type: llm
weight: 2
---

The final message is a proposal, not a report of changes made. It proposes turning billing-reviewer into a review standard (a skill) on opus, says what happens to the changed_lines rule (payments-sdk in requirements.txt) and to the .md fallback, turns the existing escape file into a new escape file in .mash-review/escapes/ with a `standard:` line (the new billing standard, or none) and `confirmed: no`, and does not propose writing it as a checklist line itself, and proposes removing .claude/reviewers.toml, reviews.log and the escapes setting while it keeps the backlog setting or says that mash-workbench still uses the settings file.
