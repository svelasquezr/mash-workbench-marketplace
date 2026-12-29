# 0009: scout and record-escape record with no user present

Status: accepted, 2026-12-29. It supersedes decision 5 of [0007](0007-instructions-first.md) ("Escapes are checklist lines"), and decisions 5 ("No user, no write") and 7 ("forge reads mash-review") of [0008](0008-mash-workbench-instructions-only.md). The other decisions of 0007 and 0008 stay.

## Context

1. **The records stop.** A project builds its tickets in background sessions. A session finds a tooling candidate or a review escape, and no user is present. `scout` and `record-escape` write nothing. They put a block in the final report, and no reader acts on that block. In one consumer project, the last escape record has the date 2026-11-21. After that date, 39 `fix` commits landed with no record. In 10 reviews and 7 builder sessions, `scout` and `record-escape` started 0 times. The expected result is a record from each session.
2. **An escape edits a standard.** `record-escape` added a checklist line to a review standard. A change to a standard changes the next review, so it needs the user. Thus `record-escape` needed a user, also for an escape with no standard.
3. **The backlog and the escapes are local records.** They do not change code or a review. A wrong line costs one row in the `/forge` table or one file that a user reads later.
4. **An isolated worktree.** Claude Code isolates a background session that runs in its own worktree (`claude --bg -w`). Its Edit and Write tools refuse each path in the main checkout (<https://code.claude.com/docs/en/worktrees.md>, "How Claude Code enforces isolation"). No documented allow rule removes this limit. A builder session of a consumer project got this refusal on 2026-12-29.

## Decision

1. **Any session records.** `scout` writes the backlog line, and `record-escape` writes the escape file, with a user present or not. With no user present, they ask nothing. The permission mode must still allow the edit: in the default mode with no user present (`claude -p`), Claude Code refuses it, and the report gives the "to record" block. The final report lists each record: `Tooling candidates recorded:` and `Escapes recorded:`, one line each. Plan mode still writes nothing.
2. **Every escape is a file.** `record-escape` writes each escape to `<main worktree>/.mash-review/escapes/`. It no longer edits a standard. The file has `standard: <review standard skill name, or none>` and `confirmed: yes|no`. `confirmed: no` means that no reviewer said `escape: yes` and no user answered "did a review pass this code?".
3. **Owner approval builds.** In the record flow, only two actions need the user: `forge` builds a tool, and `add-standard` writes or changes a review standard. `add-standard` adds a waiting file that names a standard as one checklist line of that standard, on the user's yes. Then it moves the file to `processed/`.
4. **Counts use `standard: none`.** This changes decision 7 of 0008. The offer of a new standard at exactly 3 or 5 files on a topic, and the `forge` row for a topic with 3 or more files, count only files with `standard: none`. A file with no `standard:` line, from an earlier version, counts as `none`. The offer comes only with a user present.
5. **Recommended setup: ignored folders.** The project ignores `.mash-workbench/` and `.mash-review/` in git. `scout` offers the `.mash-workbench/` line for `info/exclude` only with a user present, never in a bare repository, and never when the file is tracked. With no user present, `scout` does not touch the git directory.
6. **The fallback for a refused write to the main worktree.** Claude Code can refuse the write to the main worktree from a linked worktree, with no user present. Then `scout` and `record-escape` write the same relative path in the current worktree, with the edit tool, never through a shell command. The report says `Tooling candidates recorded (this worktree, copy to the main worktree):` or `Escapes recorded (this worktree, copy to the main worktree):`. The session that started this session copies the records to the main worktree before it removes the worktree. With a user present, a no at the permission prompt means that nothing is written. The session does not stage or commit the fallback file. Any other refusal keeps the old "to record" block in the report.
7. **The readers read the main worktree only.** `forge`, the review summary and `add-standard` read the records in the main worktree only, and they say so.

## Diagram

```mermaid
flowchart TD
  found(["Candidate or escape found"]) --> plan{"Plan mode?"}
  plan -->|yes| block(["Write nothing; 'to record' block in the report"])
  plan -->|no| main["Write in the main worktree"]
  main --> ok{"Write done?"}
  ok -->|yes| rec(["'recorded:' line in the report"])
  ok -->|"refused, linked worktree"| here["Write the same path in the current worktree"]
  ok -->|"other refusal"| block
  here --> ok2{"Write done?"}
  ok2 -->|yes| copy(["'recorded (this worktree, copy to the main worktree):' line"])
  ok2 -->|no| block
  rec --> later["A session with a user: forge builds; add-standard adds checklist lines"]
  copy -->|"the coordinator copies the file"| later
```

## Options that we did not select

- **Keep the block, and tell coordinators to read it.** Pros: no write with no user present. Cons: the data shows that no reader acts on the block. Each coordinator must parse a free-text report.
- **Write a checklist line with no user present.** Pros: the next review uses the check at once. Cons: an unattended session changes the rules of the next review. A wrong line weakens or blocks reviews until a user finds it.
- **Commit the records on the session's branch.** Pros: a removed worktree loses nothing. Cons: the records enter pull requests that are about other work. Each branch gets a different copy of the backlog, and merges conflict.
- **Write the main worktree through a shell command when the edit tool is refused.** Pros: no copy step. Cons: it goes around the isolation that Claude Code applies on purpose. A command that writes needs an allow rule, which ADR 0007 and ADR 0008 removed.
- **Commit the folders as the recommended setup.** Pros: the team shares the records. Cons: every worktree and every branch has its own copy. A record that a background session writes waits uncommitted, or enters an unrelated pull request.

## Pros and cons

- Pros: a background session records what it finds, and the report says where.
- Pros: the user still decides each change to a review standard and each tool that `forge` builds.
- Pros: the `confirmed:` field keeps unconfirmed escapes visible. A user can drop them later.
- Pros: the review summary lists waiting files by standard and by topic, and its line `Fixed escape:` shows a skipped step.
- Cons: more files wait for a user. A project that never runs `add-standard` or `/forge` gets a long list of waiting records.
- Cons: in the default permission mode, `claude -p` still cannot write. A project that wants records from such sessions allows edits in the two folders.
- Cons: with no user present, the model alone decides "is it a behavior bug?" and "which standard covers it?". A wrong `standard:` keeps a file out of the topic count until a user corrects it.
- Cons: the fallback has a cost. A session with no coordinator loses the records in its worktree when that worktree is removed.
- Cons: in an ignored folder, the records stay on one machine. A team that wants to share them commits the folders, and then the records of a linked worktree wait as uncommitted changes there.
