---
name: decision-log
description: "Keep a reviewable decision trail for long, unattended, or multi-phase work: a TSV log with one row per decision (what, why, evidence, result), checked against what actually happened and reviewed by a different model before hand-back. Use when the human steps away and reviews the work later."
---

# Decision log

Keep one log per piece of work, so the human can see what was decided, why, and what proves it, without reading the whole session.

## Format

A tab-separated file, one row per decision. Cells stay on one line. Evidence is a pointer, never a paragraph.

| Column | What goes in it |
|---|---|
| `ts` | UTC timestamp, ISO 8601. |
| `phase` | The phase or workstream. |
| `decision` | What was chosen or done, in one line. |
| `why` | The reason, in plain words. |
| `evidence` | Commit SHA, PR number, `file:line`, or an artifact, log, or screenshot path. |
| `result` | The outcome: `tests pass`, `reverted`, `screenshot matches`, `inconclusive`, `open`. |

```
ts	phase	decision	why	evidence	result
2026-05-24T09:02:00Z	scope	counted the screens first, 14 in total	to size the work before starting	commit 3a9f1c2	found 2 screens with no tests
2026-05-24T11:15:00Z	settings	moved the toggle into its own view without changing behaviour	keep the change small and reviewable	PR 41, artifacts/settings/after.png	screenshot matches, tests pass
2026-05-24T12:30:00Z	settings	discarded a helper's change because its screenshots were blank	checked the files instead of trusting its summary	branch reset	reverted, instructions tightened
```

## Logging a row

Use `scripts/log.sh <logfile> <phase> <decision> <why> <evidence> <result>`. It adds the timestamp, writes the header on first use, keeps cells on one line, and prefixes a quote to any cell that starts with `=`, `+`, `-`, or `@` (after leading spaces or quote marks).

Log decisions and checkpoints, not every action: a fork chosen, a unit finished with its verification result, a change of direction and what triggered it, a blocker, an escalation to the human. In a loop, one row per iteration.

When a new session continues an existing log, its first row has phase `start`, names the time range of rows it didn't write, and identifies the session. Read the last rows first to see whether another session wrote since.

## Where it lives

While working, keep it as `decisions.tsv` in the task worktree, or `.audit/<task>.tsv` when several efforts run at once, ignored by git. Task worktrees are deleted when the task ends (AGENTS.md), so before cleanup, save the log and the evidence it points to somewhere that lasts: commit it, attach it to the PR, or copy it to the location the personal config names. Give that location in the hand-back.

## The human's decisions

Every decision the human makes goes in the app repo's decision log the moment they make it: their words quoted exactly, the time, and where they said it (a link to the message or PR). Memory may point to the row but is never the evidence: a decision that is only in memory can't be checked, and memory gets rewritten.

Log it at exactly the scope they approved. A yes to one build, one flow or one night is logged as that, never widened to "always" or to similar cases; a wider scope is a new question.

## Rules

- Append only. A wrong call gets a new row that supersedes it. Never edit or delete history.
- Prefer evidence from committed scripts over one-off checks.
- Never log secrets, tokens, or personal data (ENGINEERING.md, logging and privacy scrubbing).

## Before handing back

1. **Check the log against what happened.** Read this session's own history, and nothing else's. Every row maps to a real decision or action, and every evidence pointer resolves and shows what the row claims. Add rows for any fork or change of direction that shaped the work but wasn't logged. Never edit a wrong row; add one that corrects it.
2. **Give the trail to the night's independent review** (FLOW.md step 4) with the day's work. The reviewer flags what the human should look at: decisions with weak evidence, verification claimed without proof, risky or scope-creeping choices, and anything a quick skim would miss.
3. **End the hand-back with an "Attention" section.** Name the reviewer's model on its own line, then each flag with the rows it refers to. "No flags" is a valid answer; a missing reviewer is not.

Read the log with `column -s$'\t' -t decisions.tsv`, or open it on GitHub, which renders TSV as a table.
