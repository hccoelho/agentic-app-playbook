---
name: night-check
description: "Run the night gate on the day's work: eleven layers (static, logic, data integrity, UI against the design, interaction, UI regression, harness, security and privacy, performance and size, App Store readiness, review with a slop judgment), each with a clear pass or block, then sort every finding into fix, decide and note, or hold for the human. Use after about 11 PM (FLOW.md step 4), by agents that did not build the work. The release guard reads its report."
---

# Night check

You are the chief of staff running the night, with a night checker and an independent reviewer (AGENTS.md). By day the work was built to be shown (FLOW.md steps 1 to 3). Tonight you harden it: prove it is built right, fix what is wrong against the agreed spec, decide small things yourself, and hold back only what the human must decide. Nobody waits for the human at night.

Validation here is mostly agents and CI. The human validates by using the app (FLOW.md step 3); this check proves what the human's eyes can't.

## The gate

The bar is high from night one: by day the bar is low on purpose, so `main` only gets work that passed every layer. A layer is skipped only when its subject doesn't exist yet (no server, no data pipeline, no purchases), and the report says so. Run every layer on the release candidate (the integration branch's head). CI runs the deterministic layers; agents run the judgment layers. A **blocking** layer that fails stops the release of the items it touches, not the whole night: hold those items and release the rest.

| # | Layer | What it proves | Runs it | Fails as |
|---|---|---|---|---|
| 1 | Static | Lint, format, type check, no unused code, no secrets, docs integrity (ci/README.md; AGENTS.md, "Staying on the playbook") | CI | Blocking |
| 2 | Logic | Unit tests pass; each logic line in PROTOTYPE.md has a test seen failing once by a deliberate break (skills/verify-states) | CI, agent for the break | Blocking |
| 3 | Data integrity (once there is a server or a data pipeline) | Migrations apply on a copy of the current schema and roll forward cleanly; app and server agree on `packages/contracts`; `main`'s reader reads the newer data; the data rules hold on the test database (no duplicates, no orphans, retention as in each flow's data table) | CI | Blocking |
| 4 | UI against the design | Each changed state, opened by its id in the real app, matches its artboard and its row in PROTOTYPE.md in content, layout and behaviour, at default and largest text, on the smallest and largest iPhone and iPhone Duo folded and unfolded, with an accessibility audit (VoiceOver labels, contrast, touch targets) (skills/verify-states) | Night checker captures; the design judge (AGENTS.md) judges every capture for completeness, looks, information and clarity, and draws any missing design (skills/verify-states) | Blocking |
| 5 | Interaction | In each changed flow, the agent taps every control and link and plays every transition: no dead taps or links, no dead ends, back and dismiss always work, every state in the flow is reachable by using the app, motion matches the design and respects Reduce Motion | Night checker, with captures of anything broken | Blocking |
| 6 | UI regression | Every state, changed or not, is captured by id and compared with its last verified capture. A classifier picks the states most likely affected: those behind today's changed files, those using a changed shared component or within the blast radius, and any whose pixels moved. Each picked state gets the agent's UI judgment, so regressions don't compound night after night. A change not explained by today's approved work is a regression | CI captures and flags; agent judges the picked states | Blocking on unexplained changes |
| 7 | Harness | New code paths log what happened (system logs) and what the person did (business events named by flow and state id); logs pass the scrubber; every user-visible change is behind a flag that defaults off for everyone but the human (ENGINEERING.md) | Agent, with a CI check for flags | Blocking |
| 8 | Security, privacy, compliance | Dependency audit; entitlements and permissions diff; the App Privacy labels and privacy text match every flow's data table; security, privacy and compliance reviews by fresh reviewers on the strongest model, on every night's release diff whatever it touches (AGENTS.md) | CI and agent | Blocking |
| 9 | Performance and reliability | Cold and warm launch, memory, hangs, download and install size, and server latency against the app's budgets (see "Budgets"); frame rate and hitches while scrolling every list and playing every transition in the changed flows (an `xctrace` Animation Hitches recording, plus the debug frame-rate overlay for the captures); measured values written back to the bets in PROTOTYPE.md | CI measures, agent writes back | Warning; blocking past a budget |
| 10 | App Store readiness | The build would pass review: the privacy manifest and required-reason APIs are complete, every permission prompt has a clear purpose string, accounts can be deleted in the app, purchases use in-app purchase, sign-in options follow the guidelines, the demo mode works for the reviewer, no placeholder content; the strongest model checks changes against the current App Review Guidelines (checklists/LAUNCH.md) | CI for the manifest, agent for the rest | Blocking for anything that would be rejected |
| 11 | Review | One independent review of the day's work by a different model from the builder (see "Reviewers"), starting with whether the change is the right size (FLOW.md step 4), and including a judgment on slop: code nobody needed, a second copy of a component or pattern, abstractions with one user, comments that narrate the code, dead flags and fallbacks, generic copy ("Something went wrong"), spacing, type or colour outside the design system, screens that look generated rather than designed. The chief of staff looks at the UI captures for it | Independent reviewer | Blocking findings block |

## The time limit

The night must finish by about 6 AM human time, on one Mac. Run the cheapest layers first and stop a branch of work at its first blocking failure (static, then logic, then the rest). Whatever isn't checked by then is held, not released unchecked, and the morning debrief says what ran out of time. Two nights in a row out of time means the gate is too big for the machine: bring the human a proposal to cut or move a layer.

## Regression: wider than the change, and a smoke run every night

Each night tests more than the change itself:

- **Around the change:** all unit tests (they are cheap, so always all of them), plus layers 4 and 5 for every flow the blast radius reaches (skills/blast-radius), not only the flows that were edited. A change to a shared component re-checks every flow that uses it.
- **The smoke run, every night, even with nothing changed:** in demo mode, tap through the happy path of every flow on the board marked Live or Working, open and capture every state by id, and run the canary on the human's real account when it is signed in, looking only (never a destructive control). If the account isn't there, the night doesn't fail and doesn't pretend: the smoke run stays in demo mode, the verdict records the real-account check as `not_run`, and the morning debrief asks the human in one line to sign it back in. A night with the check `not_run` can't release under a standing yes (PRINCIPLES.md, "Releases"). It answers "does the app still work?" and catches what changed outside the code (an OS update, a server, a partner).
- **Everything, once a week:** layer 5 on every flow, not only changed ones, and the performance layer on every screen.

A regression found by any of these goes on the board as a Regression item, with the test or capture that would have caught it added.

No XCUITest suites: they are slow and brittle on iOS. UI is checked by opening each state by its id (layer 4) and by comparing the app with itself (layer 6). A short scripted path between states is added only for a transition that broke twice (skills/correct).

**Why two UI layers.** The design canvas is drawn in HTML, so SwiftUI never matches it pixel for pixel. Matching the design is a judgment (layer 4); catching regressions is exact (layer 6), because the app is compared with its own last approved capture.

## Budgets

Every app keeps its budgets in `docs/DEV-FLOW.md`, set at foundation from these defaults and tightened as measurements come in. Each night measures them on the release candidate, on the oldest supported iPhone, and records the trend so a slow creep is seen before it crosses a line.

| Budget | Default | Why |
|---|---|---|
| Download size | as small as it can be; at most 50 MB | Above 200 MB the App Store asks before downloading on cellular, so the budget sits well under it |
| Install size | under 150 MB | People delete the biggest apps first |
| Cold launch to first useful frame | under 400 ms | Apple's guidance for launch; the first screen shows cached content (PRINCIPLES.md 5) |
| Warm launch and resume | under 200 ms | Coming back must feel instant |
| Frame rate while scrolling and in transitions | no hitches above the app's limit (default: hitch time ratio under 5 ms/s) | Scrolling is where people feel slowness |
| Memory | no growth across a smoke run; no memory warnings | Leaks show up as crashes days later |
| Hangs | none over 250 ms on the main thread | MetricKit reports them from real devices too |

Layer 9 blocks past a budget; a growth of more than 10% in one night is a warning that goes in the morning debrief.

**Size is reviewed, never accepted as it is** (human, 2026-12-04). A budget is a ceiling, not a target. Every night layer 9 lists the biggest parts of the download and asks what can be deleted (unused assets, code, fonts, dependencies, images larger than shown), and each new asset or dependency states its size and why it can't be smaller. Ways to get smaller: asset catalogues and app thinning, on-demand resources or background assets for large media, no unused dependencies (ENGINEERING.md), work moved off the launch path, and launch measured after every dependency added.

## Reviewers

The reviewer is always a different model from the one that built the change, and the stronger the reason for doubt, the more different it should be. Use what is installed on the machine running the night, in this order:

1. **Codex** through its CLI, when it is installed and signed in.
2. **Claude Fable 5.2**, when the builder was another Claude model.
3. Any other model available through a CLI on the machine.

The independent review is joined by the persona for each area the diff touches: ios-expert, backend-expert, data-expert (AGENTS.md, "Personas").

When the change touches money, alerts, sign-in or data, add a second review by the most capable Claude model that did not build it. Record each reviewer's model and cost in the night report.

Layer 8's security, privacy and compliance reviews each start from a prompt kept in the app repo (`docs/review/<area>.md`): what the app is, the house rules not to flag, and the order to read the callers and tables around every changed line, not the diff alone (for example `docs/review/security.md`, `privacy.md`, `compliance.md`).

The roles run as the plugin's subagents (`agents/`): builder, night checker, design judge and reviewer each have a fixed model, so "never the builder's model" is configuration, not a promise. Codex can't be a Claude Code subagent; the reviewer calls its CLI. In headless runs Fable is billed to usage credits without asking, so the night has a spending cap (night/README.md) and the retro reports reviewer cost.

The night is started by `night/run-night.sh` (night/README.md), never by a session that happens to be open.

## Clean up after the night

The night ends by leaving the machine as it found it, so the next day's builds are fast (ENGINEERING.md, "Shared machine"):

- Delete the simulators, worktrees, DerivedData folders and build products the night created, and DerivedData for branches that have merged or closed.
- Keep only the latest verified capture per state id and the evidence the night report links; delete older captures and recordings.
- Clear package and tool caches only when free disk is under the floor in ENGINEERING.md.
- Never touch the human's files, other apps' folders, or another running agent's simulator or worktree; delete only what a run created, by path, never by process name.
- Report free disk before and after in the night report.

## Sorting the findings

Every finding from every layer gets one of three outcomes. When unsure between two, take the one further down.

| Outcome | When | What you do |
|---|---|---|
| **Fix** | The build is wrong against the approved spec, the agreed plan or ENGINEERING.md | Fix it tonight, with the check that caught it passing after. If a fix fails twice, hold the item. |
| **Decide and note** | A small call the spec didn't cover, reversible, inside the agreed plan, touching one flow | Make the call (prefer the reversible, smaller option), record it in the decision log with how to undo it, list it in the morning debrief. |
| **Hold** | It touches product behaviour, security, privacy, compliance, money, data or credentials (PRINCIPLES.md, Escalation); or its blast radius goes beyond the flow (shared components, migrations, more than one flow, server behaviour other apps use); or you cannot reason out how to validate it | Keep that item out of the release, release the rest, and bring it to the human in the morning with options and a recommendation. |

Use skills/blast-radius to decide the reach of anything you don't fully trust.

Which findings hold a release is agreed with the human ahead of time, in this table and the app's decision log, never decided on the night by the reviewer that raised it. A finding about the gate's own scripts (the launcher, a guard, a check) can't reach users, so it holds the release only when a second, independent reviewer agrees it could let a bad release through; otherwise it becomes a board item for the day. This stops one reviewer's doubt about the tooling from holding every night's release.

## The report

Write one night report per run, in the app repo at `docs/nights/<YYYY-MM-DD>.md`:

- The gate table with each layer's result, the commands or CI run behind it, and links to the evidence. The machine record of each run is **green** (every step ran here and passed), **partial** (a step was skipped and none failed; the report links the earlier proof of each skipped step) or **red**, and a rerun adds a record, never overwrites one.
- Fixed, decided and held items, one line each.
- How long each layer took, and anything that ran out of time, for the morning retro (skills/chief-of-staff, "The retro").
- What the morning debrief needs (skills/chief-of-staff, "The morning debrief"): what shipped, what was held and why, the trade-offs decided, and what needs the human's yes, ranked. Held items past the top one wait their turn on the board.

The release guard (guards/README.md, gate A) already refuses a release with failing checks or a stale state. Every layer that CI runs is a required check on the release PR, so it is in that list.

## Red flags

- A layer skipped because it was slow, or marked passed without its evidence.
- A reviewer from the same model as the builder.
- A night with no smoke run because nothing changed.
- Free disk lower after the night than before it, with nothing new kept.
- The builder's agent or model checking its own work.
- A held item released because the rest of the night depended on it.
- A "decide and note" that touches data, privacy or money.
- Pixel differences waved through without saying which approved change explains them.
- A user-visible change with no flag, or a flag on by default for everyone.
