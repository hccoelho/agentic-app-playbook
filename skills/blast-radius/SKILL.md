---
name: blast-radius
description: "Find what a change could break outside its own diff before it ships, and prove the one fact it's safe because of by running real code. Use for 'blast radius of X', 'what could this break', or in the night check (FLOW.md) on a change you don't fully trust."
---

# Blast radius

Find what a change breaks somewhere else, before it ships. Listing callers is not the job; any agent can search for those. The job is the breakage a search won't show.

## Don't trust the write-up

A blast-radius write-up reads as convincing whether or not it's true. So find the one or two facts the change's safety rests on, and prove them by running code.

For each fact, get as far down this list as is cheap, and say where you stopped:

1. You said so. Worth nothing on its own.
2. You pointed at the line: a real `file:line`, or the library's own source.
3. You walked the failure step by step and showed it can't happen.
4. You ran it: a script or test that calls the real code and fails loudly if you're wrong.
5. You reproduced it in the running app (see the `verify-app` skill).

## Steps

1. **Read the change.** The diff, what it adds, changes, and deletes, and what it now does differently, including what the diff doesn't spell out. Read the PR and commit messages.
2. **Find the one fact.** Most risky-looking changes are safe because of a single fact, such as "this only drops cache entries that are already dead". If it holds, most risks clear at once. Spend your time here, not on a long list of maybes.
3. **Look where search stops.** For mobile apps, check especially:
   - Data the user sees: totals, prices, dates, units, rounding, staleness labels.
   - Persisted data: model or schema changes, migrations, data written by older app versions still on devices.
   - Contracts between processes: app groups shared with widgets, watch apps, extensions, Live Activities.
   - The backend boundary: API fields, versions, and old app builds that still call it.
   - Timing: app launch and resume, background tasks, notifications, concurrency.
   - Privacy: anything that changes what data leaves the device (PRINCIPLES.md, user trust first).
   - Library behaviour at the pinned version, and any local patch.
   - Feature flags, localisation, Dynamic Type, accessibility.
4. **Rate each risk honestly.** A real chance of happening and a real cost if it does. Sort every risk into confirmed, cleared, or unresolved. Cite a real `file:line`. A search that finds nothing is still an answer. Never invent a caller or an API.
5. **Prove the one fact.** Write a script or test that runs the real code, run it, and paste the output.
6. **For a large or risky change,** hand this write-up to the night's one independent review (FLOW.md step 4) rather than starting another reviewer.

## Hand back

- **What it does.** What changed, including the part that isn't obvious.
- **The one fact it's safe because of.** State it, say how far down the list you got, and show the proof. If you couldn't prove it, write "unproven".
- **Risks.** Each with how it breaks, `file:line`, likelihood and cost, and how to check.
- **Cleared.** What you checked and why it's fine.
- **Unresolved.** Credible risks you could neither confirm nor clear, each with the missing evidence and the check or human decision needed before merging.
- **Before merging.** The cheapest test or reproduction that would catch the real bug, including any script you wrote.

Escalate any security or privacy risk to the human (PRINCIPLES.md). Strip anything private before the write-up goes anywhere shared.
