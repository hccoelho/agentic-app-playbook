---
name: verify-states
description: "Mark a flow's screen states built and verified: capture each changed state by its id from the real app, compare it with the approved spec, prove each logic line with a test that once failed, write back measured bets, and keep the record stale-aware. Use in the night check (FLOW.md step 4), never by the agent that built the change. Defines the Built and Verified columns of PROTOTYPE.md's state table."
---

# Verify states

You are the night checker, or the chief of staff reviewing the night checker's work. The day's builds are done and the human has looked at them. Now prove that what was built matches the approved spec (`docs/PROTOTYPE.md`, written with skills/flow-spec), state by state, with evidence someone else can open.

You never verify your own build (AGENTS.md). A builder's screenshot from the day is a preview, not evidence.

## What "verified" means

A state is **verified** when all of these hold, for the commit being released:

1. **Captured from the real app.** The app was built from that commit, opened at the state by its id (the launch argument from app-foundation, for example `-state today.offline`), and captured at the default and the largest text size, on the smallest and the largest supported iPhone, and on iPhone Duo folded and unfolded. By day the builder checks more than one size; iPhone Duo is required only at night. Not a preview, a snapshot test or a mock-up.
2. **Looked at against the spec.** Someone other than the builder compared each capture with the state's artboard and its row in PROTOTYPE.md: content, layout and behaviour, not pixels. A checker's report is triage that says where to look, not evidence that it's right.
3. **Judged as a product.** The design judge (AGENTS.md) looks at every capture as a demanding product designer who knows INTENT.md would, and flags any state that is incomplete, doesn't look good, isn't informative, or doesn't make clear to the person what is going on and what to do next. A state that matches its artboard can still fail here; then the artboard is wrong too.
4. **The logic is proven.** Each logic line of the flow names its test, and each such test was once shown to fail by breaking the rule on purpose (flip the threshold, skip the branch), then shown to pass again. A test that has never failed proves nothing.
5. **Recorded.** The state's row in PROTOTYPE.md has the date, the commit and the path to the captures.

## Step 1: What to check tonight

Run the app's validate command (`.flow-guard.json`'s `validate_command`, for example `scripts/validate.py affected`). It lists every state whose code changed since its last verification. Check those, and nothing else: a state whose code didn't change keeps its record.

**Staleness is automatic.** A state goes stale when a file behind it changes after its verified commit: its screen folder (`apps/ios/Features/<screen>/`), the shared files and server code its flow lists, or its fixtures. A stale state counts as unverified, and the release guard refuses a release with a reachable stale state (guards/README.md, gate A). Never clear staleness by hand.

One way to build the validate command: per state id, the source globs that can affect it; an append-only ledger with one entry per capture or look; a capture records `looked: false`, and only a comparison against the spec records `looked: true` with its commit; a state is stale when it has no look or a source changed since that commit. The Verified column is written from the ledger (Wattful: `validate.py` and `record.json`).

## Step 2: Capture and compare

For each state on the list:

- Build once from the release commit; open each state by its id on a fresh simulator, with its fixture. Capture at default and largest text size, plus offline when the state shows data (AGENTS.md, proof).
- Put the captures where the app's verify skill says (skills/verify-app), one folder per state id.
- Compare with the spec. A mismatch is a finding: either the build is wrong (fix it tomorrow, or hold it from the release) or the spec is (bring it to the human; the spec changes before the code, skills/flow-spec).
- A state that can't be opened by its id is a finding, not a skip.

## When there is no design to check against

A state with no artboard can't be verified against one, so never skip it and never pass it. The design judge draws it:

- Draw the missing screen or variant on the canvas, in the direction at the top of PROTOTYPE.md, using the design system's components, to the same standard as the approved screens. Name the artboard by its state id and mark it "Drawn by agent, not approved".
- Verify the build against it as usual. The state counts as verified for the night, and its row in PROTOTYPE.md says the design is the agent's.
- If the standard can't be reached (the data doesn't exist, the layout can't hold the content, or the state needs a product decision), draw the best version, flag it, and treat it as a held item if it touches product behaviour (skills/night-check).
- List every agent-drawn design in the morning debrief; the human approves or corrects it on the canvas like any other.

## The tick on the canvas

Every artboard carries a status note the human sees where they look, updated by every night: **Verified** with the build, date and a link to the night report; **Changed since verified**; **Failed** with the reason; or **Drawn by agent, not approved**. PROTOTYPE.md's Verified column and the canvas note say the same thing; the night writes both.

## Step 3: Logic and bets

- For each logic line that changed, run its test, break the rule on purpose, see the test fail, restore. Record the break in the PR (one line: what was broken, which test failed).
- For each bet the build measured ("hourly, bet: measure battery"), write the measured value next to it in PROTOTYPE.md with the date. A measurement that misses the bet by a lot, or touches a line marked human's call, goes to the human in the morning debrief; it is not changed silently.

## Step 4: The human's real account

Once per flow, after its first build, open the flow on the human's real account through the read-only view set up at foundation. Fixtures passed on Wattful while the human's real homes were broken. A difference between fixtures and real data is a finding, and usually a missing state for the flow spec.

## The record

Two columns join PROTOTYPE.md's state table:

```
| State id | What it shows | Built | Verified |
|---|---|---|---|
| today.default | Today's readiness with its source and time | a1b2c3d | 2026-12-06 · a1b2c3d · captures/today.default/ |
| today.offline | Last known readiness, "Updated 2 h ago" | a1b2c3d | stale since e4f5a6b |
| today.estimate | As default, labelled "estimate" | — | — |
```

- **Built:** the commit where the state first opens by its id. The builder fills it.
- **Verified:** date, commit and capture path, filled only by the checker; or "stale since <commit>", which the validate command writes.

This table stays the one registry of state ids: the launch argument, the validate command and the release guard read the same list.

## Per flow, not per change

The day stays fast because nothing above runs by day (FLOW.md). At night, check per flow: a flow whose states are all verified is done until its code changes again. Report it in the morning debrief as one line per flow: verified, stale states left, or held.

## Red flags

- The builder's agent or model verifying, testing or judging its own work.
- A state with no artboard passed or skipped instead of drawn.
- A screen that matches its artboard but is unclear or unattractive, passed anyway.
- "Verified" from a checker's report without the chief of staff looking at the captures.
- A capture from a preview, a snapshot test or a mock instead of the running app.
- A logic test that was never seen failing.
- A Verified column edited by hand, or staleness cleared without a new capture.
- Only fixtures, never the human's real account.
- A bet's measured value changed in the spec without telling the human.
