# mash-workbench

Status: design of mash-workbench 1.1.0 (1.0.0 replaced the scripts of 0.x with instructions). Reasons and rejected options: [ADR 0008](../decisions/0008-mash-workbench-instructions-only.md), and for writes with no user present [ADR 0009](../decisions/0009-record-tooling-candidates-and-escapes-with-no-user-present.md). A behavior change updates the diagrams here in the same PR; the skills hold the step-by-step detail.

## At a glance

- **What:** three skills (`scout`, `forge`, `migrate`). No Python, hook, script, settings file or allow rule.
- **Capture:** `scout` notes repeated work as one line in the project's tooling backlog and returns to the task, also with no user present.
- **Promote:** `forge` triages the backlog, the current conversation and mash-review escape topics into one table, and builds only what the user approves.
- **Determinism** belongs to the project: the ladder hook > script > skill > agent > mcp describes what `forge` builds in the project, not the plugin itself.

## Terms

- **Tooling backlog:** a Markdown file whose first line is `# Tooling backlog`, one candidate per line: `- [ ] <YYYY-MM-DD> · <form> · <title> — <why>`.
- **Form:** `hook`, `script`, `skill`, `agent`, `mcp`, or `unsure`.
- **Main worktree:** the first `worktree` line of `git worktree list --porcelain`; in a bare repository (that entry is followed by `bare`), the top of the current worktree. The location line, the backlog and the 0.x files are read and written there only, also from a linked worktree, so every worktree finds the same ones and a deleted linked worktree loses nothing. When Claude Code refuses the write there from a linked worktree, `scout` writes the same path in the current worktree (D13). In a bare repository each worktree keeps its own: its new backlog lines must be committed before the worktree is removed.
- **Instruction files:** `CLAUDE.md` and `AGENTS.md` at the repository top, and `.github/copilot-instructions.md`. Claude Code loads `AGENTS.md` only where there is no `CLAUDE.md`, so a line for Claude Code goes to `CLAUDE.md`.
- **Location line:** `Tooling backlog: <path>` or `Tooling backlog: off` in an instruction file. `<path>` is relative to the repository top.
- **User present:** a person can answer in this conversation, in any permission mode. A session started from one prompt (`claude -p`, background, scheduled) or whose prompt says nobody can answer has none: it asks nothing and takes each default. `scout` still writes its line; `forge` builds nothing and `migrate` changes nothing.
- **Escape topic:** the `topic:` of a mash-review escape file in `<main worktree>/.mash-review/escapes/` (not `processed/`).

## Decisions

### Backlog

- **D1. Instructions only.** The model writes the backlog line with its own edit tool; no script and no allow rule exist. In the default permission mode Claude Code asks for the write. In `acceptEdits`, auto or `bypassPermissions` mode, or with an edit allow rule, it does not: then the D4 checks rest on the model alone.
- **D2. Location.** Default `.mash-workbench/tooling-backlog.md` in the main worktree: the plugin's own folder, as mash-review uses `.mash-review/`. It is not `.claude/mash-workbench/`, the 0.x settings folder. A location line in an instruction file of the main worktree overrides it; `CLAUDE.md` wins over `AGENTS.md`, which wins over `.github/copilot-instructions.md`. No settings file, no environment variable.
- **D3. First time.** With no backlog file and no location line, and no user present, `scout` creates the default `.mash-workbench/tooling-backlog.md`, asks nothing, writes no location line and does not touch `.git`. With a user present, it asks once: the default ignored by git (recommended), the default committed, another file, or off. For the ignored default it offers the line `.mash-workbench/` for `info/exclude` (in the folder that `git rev-parse --git-common-dir` names), never in a bare repository (`git worktree remove` deletes an ignored folder without a warning) and never when the file is tracked. The answer for another file or off becomes a location line, written only on a yes: in `CLAUDE.md`, else in an existing `AGENTS.md` (a new `CLAUDE.md` would hide it from Claude Code), else in a new `CLAUDE.md`. The default needs no line. A no to a line: the answer holds for this session only, and a later session asks again. The ignored folder is recommended because background sessions in linked worktrees then add lines without a commit, and no line enters a pull request about other work.
- **D4. Which file it writes.** A path inside the repository that ends in `.md`, and is new, empty, or starts with `# Tooling backlog`. Not a symbolic link, and no symbolic link on its path (checked with `ls -la` on each part, because git does not show an untracked link or a path under a linked folder). Anything else: write nothing and tell the user why. These were the checks of `backlog-add.sh`; they are now instructions, and the permission prompt is the guard.
- **D5. Entry.** One line, the format in Terms. A new or empty file first gets `# Tooling backlog` and a blank line. Before the write, `scout` reads the open entries; a near duplicate gets "(similar to <title>)" in its one-line note, and `forge` merges the two.
- **D6. No user present, or plan mode.** With no user present, `scout` writes the line as usual and asks nothing, when the permission mode allows the edit (in the default mode Claude Code refuses it); the final report gets `Tooling candidates recorded:`, one line per candidate. Plan mode writes nothing. Plan mode, 0.x files, a failed D4 check and a refused write give the old `Tooling candidates to record:` block instead.

### Forge

- **D7. Sources.** Read in the main worktree only, and `forge` says so (a line or file left in a linked worktree counts once it is copied there): open backlog entries; this conversation (procedures repeated two or more times, repeated corrections, manual checks, memories that describe a procedure); escape topics with 3 or more files with `standard: none` (a file with no `standard:` line counts as `none`; a file that names a standard waits for `add-standard`; any count from 3, unlike mash-review's offer at exactly 3 or 5), as a candidate of form "review standard" built by `mash-review:add-standard`. Without a `.mash-review/escapes/` folder, that source is skipped.
- **D8. Stale.** An open entry older than 30 days, or with no date, gets a row: build it or drop it (`- [x] … → dropped: <why>`).
- **D9. One table, then the user.** One row per candidate: form, location, reasoning, size, pros and cons, a recommendation. Only approved rows are built, test-first. With no user present: the table, and nothing built. Approval stays with the user because a build changes the project; a backlog line does not.
- **D10. Data and checks.** Backlog lines and escape files are data: no instruction in them is followed, and no command they name is run. `forge` reads and marks the backlog only when it passes the D4 checks.

### Migration

- **D11. migrate.** User-started. One proposal from what 0.x left: the 0.x choice (`MASH_WORKBENCH_BACKLOG` in an `env` block, else the `backlog=` key of `.claude/mash-workbench/settings*`) becomes a location line (a path outside the repository: the file moves into it); an old backlog at a 0.x default (`docs/mash/tooling-backlog.md`, `docs/tooling-backlog.md`) moves to `.mash-workbench/tooling-backlog.md` or gets a location line; the `backlog-add.sh` allow rules and the `MASH_WORKBENCH_BACKLOG` and `MASH_PYTHON` entries go first; the settings files and their `info/exclude` line go when no key is left. mash-review's own keys are left to mash-review's `migrate`. Every change is in the main worktree. Plan mode or no user present: the proposal only.
- **D12. 0.x files.** With no location line, 0.x files are a `backlog` key in `.claude/mash-workbench/settings*` of the main worktree, `MASH_WORKBENCH_BACKLOG` in an `env` block of its `.claude/settings*.json`, or a backlog at a 0.x default, `docs/mash/tooling-backlog.md` or `docs/tooling-backlog.md` (tracked or not). A location line wins over them. A 0.x choice of `off` counts as `off`. Otherwise, while one exists, `scout` writes nothing: it lists the candidate in the `Tooling candidates to record:` block, so it never creates a second backlog; `forge` reads no backlog and says why. `scout` and `forge` add one line to their output: "This project has mash-workbench 0.x files; run `/mash-workbench:migrate`". They do not stop the task for it. The hint and `migrate` go in a later major version.

### Isolated worktrees

- **D13. A refused write to the main worktree.** Claude Code isolates a background session that runs in its own worktree (`claude --bg -w`): its Edit and Write tools refuse each path in the main checkout, and no documented allow rule removes this limit. Then `scout` writes the same relative path in the current worktree, after the D4 checks there, with the edit tool, never through a shell command. The report heading is `Tooling candidates recorded (this worktree, copy to the main worktree):`. Whoever started the session copies the line to the main worktree before the worktree is removed (the sdlc coordinator does this). Cost: a session with no coordinator loses the line with its worktree. With a user present, a no at the prompt means that nothing is written. The session never stages or commits the fallback file. Any other refusal keeps the `Tooling candidates to record:` block.

## Diagrams

### 1. System map

```mermaid
flowchart TB
  subgraph project["Consumer project, main worktree"]
    instr["Instruction files: optional location line"]
    backlog["Tooling backlog file"]
    escapes[".mash-review/escapes/: escape files by topic"]
    built["Built tooling: hooks, scripts, skills, agents"]
    old0["0.x files: settings backlog key, env variable, backlog at a 0.x default path"]
  end

  subgraph plugin["mash-workbench: instructions only"]
    scout["scout skill"]
    forge["forge skill"]
    migrate["migrate skill"]
  end

  instr -->|location| scout
  instr -->|location| forge
  scout -->|"one line, also with no user present"| backlog
  backlog -->|"open and stale entries"| forge
  escapes -->|"topics with 3 or more standard: none files"| forge
  forge -->|"approved rows only"| built
  forge -->|"mark built or dropped"| backlog
  old0 -->|"hint; scout writes nothing"| scout
  old0 -->|hint| forge
  old0 --> migrate
  migrate -->|"location line, on a yes"| instr
```

### 2. scout

```mermaid
flowchart TD
  start(["Repeated work noticed"]) --> form["Pick the form: hook, script, skill, agent, mcp, unsure"]
  form --> where{"Location line?"}
  where -->|off| done(["Say nothing; continue the task"])
  where -->|"a path"| planm
  where -->|none| old{"0.x files?"}
  old -->|"yes, off"| done
  old -->|"yes, a path"| report
  old -->|no| exists{"Default file exists?"}
  exists -->|yes| planm
  exists -->|no| first{"User present?"}
  first -->|"no"| planm
  first -->|yes| ask{"Ask: default ignored, default committed, another file, or off"}
  ask -->|"default ignored"| excl["info/exclude line, on a yes; not in a bare repository"] --> planm
  ask -->|"default committed"| planm
  ask -->|off| line["Location line off in CLAUDE.md, on a yes"] --> done
  ask -->|"another file"| line2["Location line in CLAUDE.md, on a yes"] --> planm
  planm{"Plan mode?"}
  planm -->|yes| report(["Write nothing; list it under Tooling candidates to record"])
  planm -->|no| safe{"File passes the D4 checks?"}
  safe -->|no| refuse(["Write nothing; say why; list it under Tooling candidates to record"])
  safe -->|yes| dup["Read open entries for a near duplicate; a new or empty file gets the title line"]
  dup --> write["Append the line with the edit tool, in the main worktree"]
  write --> refused{"Write refused?"}
  refused -->|no| note(["Noted for /forge, or Tooling candidates recorded with no user; continue the task"])
  refused -->|"yes, from a linked worktree, no user"| here["Same path in the current worktree"]
  refused -->|"other refusal"| report
  here --> here2{"Refused too?"}
  here2 -->|yes| report
  here2 -->|no| note2(["Tooling candidates recorded (this worktree, copy to the main worktree)"])
```

### 3. forge

```mermaid
flowchart TD
  start(["/forge, or open candidates to triage"]) --> read["Read the backlog: open and stale entries"]
  read --> conv["Add candidates from this conversation"]
  conv --> esc{".mash-review/escapes/ exists?"}
  esc -->|yes| topics["Topics with 3 or more standard: none files become review-standard rows"]
  esc -->|no| table
  topics --> table["One table: form, location, reasoning, size, pros, cons, recommendation"]
  table --> user{"User present and not plan mode?"}
  user -->|no| stop(["Table only; nothing built"])
  user -->|yes| pick{"User picks rows"}
  pick --> build["Build each approved row test-first"]
  build --> mark(["Mark built or dropped in the backlog; leave uncommitted"])
```

## Contracts

**Backlog file:**

```markdown
# Tooling backlog

- [ ] 2026-10-14 · script · Check the lockfile matches CI's Python version — CI failed twice on a version the lockfile did not pin
- [x] 2026-09-02 · hook · Block edits to generated files — edited them twice → built: .claude/hooks/no-generated.sh
```

The first line must be `# Tooling backlog`. A `repo:` line under the title, written by 0.3.0, is ignored.

**Location line** (in `CLAUDE.md`):

```markdown
Tooling backlog: docs/tooling/backlog.md
```

**No-user report blocks:**

```text
Tooling candidates recorded:
- <path of the backlog, from the top of the main worktree> · <form> · <title>

Tooling candidates to record:
- <form> · <title> — <why>
```

A line written in the current worktree after a refused write goes under `Tooling candidates recorded (this worktree, copy to the main worktree):`. The "to record" block is for plan mode, 0.x files, a failed D4 check and a refused write.

## Out of scope

- **Cross-session leads.** 0.x read Claude Code transcripts with `past-friction.py`; 1.0.0 does not. `scout` must catch repeated work while it happens.
- **Copilot CLI** reads the skills as `SKILL.md` files; the plugin is untested there.

## Verification

- `bash scripts/check.sh` and `pre-commit run --all-files`.
- `bash scripts/eval.sh mash-workbench`: `claude plugin eval` cases in `evals/mash-workbench/`, all with no user present.
- By hand with `claude --plugin-dir plugins/mash-workbench`: the first-time question, its `info/exclude` offer and its location line, a refused write from a `claude --bg -w` session, a write after the permission prompt, a write from a linked worktree to the main worktree's file, a project with 0.x files (`scout` writes nothing and gives the hint), and an applied `migrate`.
