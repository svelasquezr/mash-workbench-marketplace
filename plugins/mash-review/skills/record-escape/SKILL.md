---
name: record-escape
description: Use when a bug turns up in code that a review passed - in a review comment, an issue, CI, a user correction, or an `escape: yes` finding from a mash review - or when the user confirms escapes listed in an earlier report
---

# Record a review escape

An escape is a behavior bug in code that a review passed. Every escape becomes a file in `<main worktree>/.mash-review/escapes/`, with a user present or not. Later, with a user, `add-standard` turns it into a checklist line, or a topic of files into a new standard. This skill never edits a standard. Fix and answer the feedback with whatever other skill applies. Details: `reference.md` next to this file.

**Plan mode:** do steps 1–3 by reading only, and write nothing. Put the `Escapes to record:` block ("Report" in the reference) in the final report.

**No user present** (a session that started from one prompt with no conversation, such as `claude -p` or a background session, or whose prompt says nobody can answer; an interactive session in auto mode has a user): do the steps and ask nothing. Put the "Report" lines in the final report, then go back to the skill that called this one (or stop, when none did).

## Steps

For each bug, stop at the first "no":

1. **Did a review pass this code?** An `escape: yes` finding, or the user's own words in this conversation or its prompt, answer yes: `confirmed: yes`. Otherwise ask the user; a no means it is not an escape. With no user present: `confirmed: no`, and go on.
2. **Is it a behavior bug?** A wrong result, data lost, a guard bypassed. Style, naming and preference are not.
3. **Which standard covers it?** Match the bug against the `description` of the project's `review-*` skills and of its builder skills that have a "Review checklist" section. Look in `.claude/skills/`, `.github/skills/` and `.agents/skills/`. Only a skill of the project counts: a plugin update overwrites another plugin's skill, so name its companion skill in the project, or `none`. The result is `standard: <skill name>` or `standard: none`.
4. **Write the file** in `<main worktree>/.mash-review/escapes/` from `escape-template.md` next to this file. Find the main worktree as `../review/reference.md` "Main worktree" says, the bare-repository rule and the refused-write fallback included. First read the folder and `processed/`: a file that describes the same bug (the same conditions and incorrect result; a shared `source:` link alone is not enough, since one pull request or issue can hold several bugs) is already the record; write nothing, and report `already recorded: <path>`. Reuse an existing `topic:` for the same subject (not from `processed/`). Write the text as "The text" in the reference says.
5. **Count the topic**, only with a user present and only for a file with `standard: none`: the files with that `topic:` and `standard: none` (no `standard:` line counts as `none`), not in `processed/`. When this file brings it to exactly 3, or exactly 5, ask: "<topic> has N escapes. Create a review standard from them (add-standard)?" Yes: run `add-standard` with the topic. No: nothing is stored; the review summary keeps the topic in its list.
6. **Tell the user** in one line: "Escape recorded: <path>". A file that names a standard adds "(waits for add-standard to add it to <standard>)".
