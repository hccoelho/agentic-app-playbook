---
name: flow-spec
description: "Specify one flow in detail just before it is built: the screen states that look different, a stable id for each, the flow's logic in plain words with trade-offs as bets, and the owner's approval date. The spec builders build to and checkers verify against. Use in the daily flow's plan step (FLOW.md) before building a flow, and whenever the owner wants a product change to a built flow: the spec changes before the code."
---

# Flow spec

You are the chief of staff. A flow is about to be built. Specify it now, in detail, and not earlier: specs written for every flow up front go stale or get dropped. The kickoff gave you the intent (`docs/INTENT.md`) and a direction with a sketch of the key flow (the top of `docs/PROTOTYPE.md`); this skill turns one flow into a spec the owner approves, builders build to, and checkers later verify against.

A **state id** on every screen state connects the spec to the app, the checks and the release gate.

## Step 1: The flow

One flow is the path a person takes to get one user question from INTENT.md answered. Write it as a scenario tree: scenarios as rows (first time, normal day, no data yet, offline, something failed), one screen per state, arrows between them, plain names a non-technical reader follows.

## Step 2: States and their ids

Hunt for the states builds get wrong: first run (demo data, labelled), empty, loading (only if it can take more than a moment; PRINCIPLES.md 5 prefers cached content), stale or offline (last known data with its age), error (what failed and what to do), and feature-specific ones (estimated vs measured, permission denied).

**Draw only the states that look different.** A state that differs by one line of text is written as one line under the screen it belongs to, not drawn.

Give every state an id, drawn or not: `<screen>.<state>`, lower case, words joined by `-` (`today.default`, `today.offline`, `log-set.saved`). Ids are **stable**: once approved, never renamed or reused. A screen that goes away retires its ids.

## Step 3: Draw

In the direction at the top of PROTOTYPE.md, one phone-sized screen (390 × 844) per drawn state, named by its id, linked so the flow plays. Real words in the sketch's tone; demo data labelled as sample data; accessible as drawn (contrast that passes, touch targets of at least 44 points, one screen at the largest text size).

The prototype tool draws an approximation, not the native app: system bars, sheets, Dynamic Type and motion will differ in SwiftUI. Specify content, layout and behaviour; don't specify pixels.

## Step 4: The logic

Write the flow's logic in plain words: the rules and decisions that change what the person sees or receives, which screens can't show. Only what applies:

- **Triggers:** what makes the content change (opening the app, new data, a schedule, a server job).
- **Decisions:** rules and thresholds.
- **Data:** what it reads and writes, where from, measured or estimated (PRINCIPLES.md 1).
- **Things sent to the person:** notifications, widget or Live Activity updates: when, and when not.
- **Background work:** jobs that run without the person, and what happens if one fails.
- **Trade-offs:** where the flow trades reliability, performance, battery, storage or cost, framed as what the person gets.

Frame it as product, not engineering: no logging, libraries, tables or endpoints. Every line must be one the owner can read and disagree with.

**Numbers are bets.** At spec time nobody has measured the cost of hourly versus every 15 minutes. Write each threshold or interval as a bet ("hourly (bet: measure battery in the build)"), and the build reports what it measured.

Mark a line **owner's call** when it touches data, privacy, money or notifications (PRINCIPLES.md, Escalation): changing it later needs the owner.

## Step 5: The data

Give the flow's data the same weight as its screens. For what the flow stores or sends, one short table:

- **Volume:** rows and bytes per person per day.
- **Storage:** at 100 and at 10,000 people.
- **Egress:** database reads per request and per job, in bytes; plans bill for it and it grows with every screen that polls.
- **Cost:** per month at those sizes, on the current plan of every paid service it touches.
- **Duplication:** whether the same data is already stored elsewhere (another table, the device and the server); say which copy wins.
- **Retention:** how long it is kept. Owner's call, and it must match the privacy text.

Every number is a bet, like the logic's; the build reports what it measured. A flow that stores nothing says so in one line.

The table stays true after approval: any later change to what is stored, how, for how long, or which job or request writes or reads it updates the table in the same PR, before and after, measured where possible. The flows' tables together are the app's data map (Wattful keeps one `docs/backend/DATA-MAP.md`; either way, one place).

## Step 6: Approval

Send the owner the flow's click-through to tap on their phone, with its logic beside it, and ask for comments on both. For each comment: change it, or say in one line why you'd keep it and let them decide. Say so when a comment works against INTENT.md.

The gate is the owner's explicit yes to the flow: screens, logic and data together.

## The record

`docs/PROTOTYPE.md` in the app repo is the one place the spec lives: logic, data and state ids. The canvas draws the states and links here; it never holds a second copy, and board items name their state ids rather than pointing at the canvas. One section per flow:

```
## Check readiness

Prototype: <link to the flow's page>
Design approved: 2026-12-05

Logic
- Readiness is recomputed when new HRV data arrives, at most hourly (bet: measure battery in the build).
- "Ready" means HRV within 10% of the 7-day average (bet). Fewer than 3 days of data: shown as "estimate".
- Morning notification only when readiness changed since yesterday. Owner's call.

Data
| What | Per person per day | At 100 / 10k people | Egress | Cost a month | Kept |
|---|---|---|---|---|---|
| HRV samples (on device, not sent) | ~300 rows, 20 KB (bet) | n/a | none | 0 | 90 days, owner's call |

| State id | What it shows |
|---|---|
| today.default | Today's readiness with its source and time |
| today.offline | Last known readiness, "Updated 2 h ago" |
| today.estimate | As default, labelled "estimate" (not drawn) |
```

**What clears "Design approved":** a change to the flow's logic, its data, or a line marked owner's call clears the date until the owner says yes again. A change to words or layout doesn't: the agent records it under the flow ("words changed 2026-12-08") and the owner sees it in the next report.

**The state tables are the one registry of state ids.** The launch argument that opens a state, the checks, the validation record and the release guard all read this same list; none keeps its own.

Development adds the Built and Verified columns (skills/verify-states); validation will add the owner's device. A state's verification goes stale when its code changes, independent of the design approval.

## In Claude Code

- One Claude Design canvas per app (the one the sketch started). One page (tab) per flow, with the scenario tree as a note and a link to the flow's section in PROTOTYPE.md.
- One artboard per drawn state, its file named by the state id (for example `project/check-readiness/today.offline.dc.html`).
- Prototype links make the flow play; send the owner its play link. The owner comments on artboards; answer and change them there.
- A status note on each page shows "Approved 5 Dec", or "Changed since approval", so the owner sees it where they look.
- Comparing a simulator screenshot with an artboard automatically has not been proven. Prove it on the first app, comparing content and layout only, before relying on it.

## Red flags

- A flow specified long before it is built.
- A screen with only its default state, or every state drawn when most differ by a line.
- A state with no id, two screens sharing an id, or an approved id renamed.
- A threshold or interval written as settled instead of as a bet.
- A flow that stores data with no data table, or a retention period the privacy text doesn't match.
- A second list of state ids anywhere else.
- Logic copied into the prototype instead of linked.
- An approval date kept after the logic changed, or cleared for a word change.
- Code for a flow before its yes, or a product change made in code before the spec.

## Credit

Stable ids that never change once approved echo the capability map's module ids in `spec-driven-development` from [agent-skills](https://github.com/addyosmani/agent-skills) (MIT). The rest is this playbook's own.
