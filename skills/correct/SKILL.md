---
name: correct
description: "Find the mistakes agents keep repeating in a repo and make each one impossible: architecture first, then types, then a lint or CI check whose error names the fix, then a test, and written rules last. Prove each check fails on a real past mistake. Use after the human corrects the same thing twice, or for a periodic clean-up."
---

# Correct

The human keeps correcting agents for the same mistakes. Change the repo so the next agent can't make them. This is the playbook's "a mistake caught twice becomes a rule and an automated check" (README.md), done as a routine.

Assume every contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. Design the repo so a change that looks right from one file is right for the whole repo.

## Find the mistake classes

Read recent commits, reverts, review comments, PR feedback, the feedback-loop digests (checklists/FEEDBACK-LOOP.md), agent instruction files, and comments explaining workarounds. Group the mistakes into classes. A class counts once it has happened twice. Keep the evidence for each: commits, PRs, or review comments.

## Fix each class at the highest level that works

1. **Remove it with architecture.** Give each piece of state one owner and each task one supported way, recorded in the app's `ARCHITECTURE.md`. Hide internals so the wrong import fails. Replace hand-synced lists with one source of truth. Delete old paths and dead code an agent would copy.
2. **Block it with types,** so the bad state can't be written.
3. **Catch it with a lint or CI check** whose error names the file, type, or function to use instead. If the pattern is already common, fail only when a change adds more. Add the spec to `ci/README.md` in the playbook when other apps would benefit.
4. **Test the behaviour.** Fix or delete any test that would still pass if every function it calls returned nothing.
5. **Write a rule last,** and only for judgment calls. Nothing fails when an agent skips a written rule.

## Fix and prove

Fix the most frequent classes first, one small PR each (PRINCIPLES.md, small and reversible). Prove each new check fails on a real past mistake and passes on the corrected code, and paste both outputs in the PR. Run the same command locally and in CI. Exceptions go on the offending line with a reason, an expiry date, and the human's approval.

## Keep the rule table

Keep a table in the app repo's `AGENTS.md` pairing each rule with what enforces it (an architecture boundary, a type, a check, a test, or "written rule only"). When the human corrects an agent, fix the mistake and add the rule. If the rule was already there and nothing enforces it, it's a repeat: fix it at a higher level in the same change. Remove a rule once its mistake can't happen.

A lesson that applies to every app goes to this playbook as a small PR, following AGENTS.md, "How the playbook evolves". Changes to PRINCIPLES.md need the human's explicit sign-off.

## Reply

Each class with its evidence, the level you chose, and why a higher level didn't work.
