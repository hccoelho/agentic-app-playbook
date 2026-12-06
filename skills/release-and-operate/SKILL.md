---
name: release-and-operate
description: "Take verified work from main to people and keep it healthy: the app's mode (solo, beta, public), risk tiers that decide what the human approves by name, flag and phased rollouts, automatic stops, server deploys and rollback, migrations, monitoring, backups and keys, Apple's yearly cycle, and what agents may do alone in an incident. Use at the night's integrate step (FLOW.md step 5), when an app gains its first external tester or App Store release, and whenever production misbehaves."
---

# Release and operate

You are the chief of staff. The night gate (skills/night-check) decided what is built right; the human's sign-off decided it is the right thing. This skill gets it to people safely and keeps it working.

## Modes

The app is in one mode at a time. The chief of staff records the date it changes in the decision log.

| | Solo | Beta | Public |
|---|---|---|---|
| Starts | Today | First external tester | First App Store release |
| Before it starts | | The legal and privacy gate (checklists/LAUNCH.md, "Before the first outside tester") passes | Same, rechecked, plus the rest of checklists/LAUNCH.md |
| Release gate | The human's daily sign-off (FLOW.md) | Same, plus "What to Test" text they approve | Same, plus each App Store submission (Escalation) |
| Reach of a new change | The human | Flag on for the human, then the beta group | Flag on for the human, then beta, then a share of users; App Store builds use the 7-day phased release |
| Automatic stop | None | Crash-free sessions below the threshold stops that build in TestFlight | Crash-free sessions or error rate below the threshold pauses the phased release and turns the flag off |
| Feedback | The human's notes | Daily digest (checklists/FEEDBACK-LOOP.md) | Same, plus App Store reviews with a drafted, personal reply to each, approved by the human (checklists/FEEDBACK-LOOP.md, "Replying to reviews") |

Thresholds are bets in `docs/DEV-FLOW.md` (default: crash-free sessions under 99.5%, or a new error group affecting more than 1% of sessions in an hour), measured from Sentry and MetricKit.

## TestFlight rings

Two rings, in every mode (human, 2026-12-04):

| Ring | Who | Builds | When |
|---|---|---|---|
| Developer | The human's phone and internal testers | Local test builds from the integration branch | By day, at once (FLOW.md step 3) |
| Beta tester | Outside testers (in Solo, nobody yet) | The official build from `main` | After the night's merge (FLOW.md step 5) |

Main is never blocked by the rings. The night merges on the human's sign-off and the gate; it never waits for testers to try a build. What testers report comes back as board items for a later day, and a bad build is stopped as in Incidents.

## What the sign-off covers

The sign-off names a test build, so it covers the commit that build was made from. The release head may differ from it only in tests, docs or CI configuration, which can't change what ships; the night report names both commits and lists the paths between them. Any other difference needs a new test build and sign-off, so make the day's last test build after the day's last app merge to the integration branch; a build made before it does not cover what ships. (Not yet enforced: gate A checks that the sign-off exists, not its commit.)

A change to the day's sign-off (an extra release, a different build) is a new file beside it, `<YYYY-MM-DD>.<label>` (for example `<date>.extra-release`), never an edit of the original. The guard reads only the day's file.

## Risk tiers: what the human approves by name

The builder names the tier in its PR; the night confirms it. A change takes the highest tier anything in it touches.

| Tier | What | Human's part |
|---|---|---|
| 0 Internal | Docs, tests, tooling, refactors with no behaviour change | None beyond the night report |
| 1 Visible | Copy, layout, a new state | Sees it on the phone; daily sign-off |
| 2 Behaviour | A new flow, server logic, notifications, background work, a dependency | Approved the flow spec; daily sign-off |
| 3 Data and trust | Migrations, sync, deleting or moving data, what is collected or who receives it | Named in the sign-off, with the migration and rollback plan; tested on realistic data |
| 4 Escalation | PRINCIPLES.md, Escalation: auth, money, credentials, the store, anything in their name | Named in the sign-off; the store, legal and payments they do themselves |

## Server

- **Server deploys go with the night:** by day, server changes go live only on the test server that daytime test builds use (ENGINEERING.md, "Test builds and the server"). Production's server changes only at the night's merge to main, bundled with the app and everything else that passed the gate, whatever the tier. Every deploy keeps the previous one ready: rollback is one command to the last good deploy, rehearsed once at foundation.
- **Always backward compatible.** App builds reach people at different times, and old versions stay installed for months, so the server never breaks a version still in use. In practice:
  - API changes are additive: add fields and endpoints; never rename, remove or change the meaning or type of one an older app reads. A breaking change is a new endpoint or version, and the old one stays until no supported version uses it.
  - Every app build records the contract it was built against (`packages/contracts`, snapshotted per released build). CI runs the server against every snapshot still supported and fails on any break: the contract-compatibility check (ci/README.md).
  - The server tolerates what old apps send: unknown fields ignored, missing new fields defaulted.
  - The minimum supported app version is in `docs/DEV-FLOW.md`; raising it, or forcing an upgrade, is the human's call.
  - A server change never depends on an app release landing first; when both must change, the server ships first and works with both.
- **Migrations, expand then contract:** a migration only adds (columns, tables) in one release, the code moves to the new shape in the next, and the old shape is removed only when no supported app version reads it. The night's data layer proves `main`'s reader reads the new data (skills/night-check, layer 3).
- **Old app versions:** the server keeps working for every app version still in use; the minimum supported version is a bet in `docs/DEV-FLOW.md`.

## Backups, restore and keys

Rollback undoes a bad deploy; it doesn't bring back lost data. From the first real user (Beta), and for the human's own data in Solo:

- **Backups:** the database is backed up automatically, at least daily, with point-in-time recovery where the provider offers it, kept 30 days, in a different account or region from production. A migration in tier 3 takes a fresh backup first.
- **Restore is rehearsed, not assumed:** once at foundation (when the server first exists), then every quarter, an agent restores the latest backup into a scratch environment, and the night's data layer (skills/night-check, layer 3) runs against it. The result, with the time it took, goes in the night report. A backup that has never been restored doesn't count. Running the restore into production is the human's call (Incidents).
- **On-device data:** if the app keeps data only on the phone, say so in the privacy screen, and make sure iCloud backup or sync covers it; a reinstall must not lose what the person can't recreate.
- **Keys and tokens:** every secret is listed by name, owner and expiry in `docs/DEV-FLOW.md` (never the value): API keys, signing certificates, push keys, the night's sign-in token, server credentials. The chief of staff puts each renewal on the board 30 days ahead; a leaked secret is rotated at once (an incident). The human renews anything in their name.

## Apple's year

Apple changes the ground every year, on a known calendar. Standing items on the board:

| When | What |
|---|---|
| June (WWDC) | A Maintenance item: read what changed for this app (deprecations, new privacy rules, design changes). Weekly at night, a build with the Xcode beta on a side branch and the smoke run on the iOS beta simulator; breakage goes on the board, never onto main. |
| July to August | Fix what the betas broke, behind flags where it shows. The human tries the app on the beta on a spare device or partition if they have one. |
| September (release) | Build with the release candidate Xcode, run the full weekly suite on the new iOS, and ship any fixes before most people update. |
| Spring | Apple's deadline to build with the new SDK; by then main already does. |
| Yearly | The Apple Developer Program renewal, agreements in App Store Connect, certificates and push keys (see "Keys and tokens"). |

## Monitoring

Every morning the night report includes, per mode: crash-free sessions, new error groups (Sentry), hangs and launch time from MetricKit, server error rate and latency, the canary on the human's real account, and cost against budget. An alert fires outside the night when a threshold is crossed: see Incidents.

## Insights: the golden metrics

Every app tracks the same core metrics from its first release, so apps can be compared and the human learns one vocabulary; each app adds its own from INTENT.md's "Success" line. All of it aggregate and privacy-first: no personal data in events (ENGINEERING.md, "Logging and insight").

| System | Business |
|---|---|
| Crash-free users and sessions | Active people: daily, weekly, monthly, and daily ÷ monthly |
| Hang rate and hangs over 250 ms | Activation: share of new people who reach the key flow's first value |
| Cold and warm launch (p50, p90) | Retention: day 1, day 7, day 30 |
| Download and install size | The key flow: completions per active person per week (INTENT.md's success) |
| Server error rate and p95 latency | Drop-off at each step of the key flow |
| Canary on the human's real account | Adoption of each flagged feature |
| Cost: per night, per active person, per month | Feedback: reports, ratings, sentiment from the daily digest; revenue and conversion if paid |

Sources: Sentry, MetricKit, App Store Connect analytics, the server's logs, product events named by flow and state id, and the night's cost table. The thresholds that stop a rollout come from the system column; the business column decides what to build next.

**Decisions from metrics.** A metric that moves more than its normal range week over week gets one line in the morning debrief with a likely cause; a fall in a golden metric after a release is treated as a regression (skills/night-check) and can turn the feature's flag off as an incident action.

**The weekly report.** Every Monday morning the chief of staff sends the human one page: the golden metrics week over week with a one-line reading each, what shipped, what was held, cost and tokens, and at most three suggestions, each with its evidence.

**The dashboard.** A private private dashboard, set up at foundation, shows the golden metrics and the app's own week over week, plus the board's status: read-only, behind the human's sign-in, never public.

**A/B tests (public mode, once traffic allows).** A test is a flag with variants. The product-analyst persona (AGENTS.md) proposes tests from the metrics, each with a hypothesis, the metric it should move, guardrail metrics it must not hurt, the sample size and how long it runs; the human picks which run (a product decision). No test touches price, privacy or anything under Escalation without their explicit yes. Results go in the decision log, and the losing variant is deleted.

## Incidents

An incident is a threshold crossed, the canary failing, or a report from the human or a user that something is broken, lost or exposed.

Agents may make things **safer** on their own, never riskier (human, 2026-12-03):

| Action | Who |
|---|---|
| Roll the server back to the last good deploy | Agent, then tells the human at once |
| Turn off a feature flag | Agent, then tells the human |
| Pause a phased release or stop a TestFlight build | Agent, then tells the human |
| Draft a fix | Agent; it ships through the normal flow and tiers |
| Repair or restore user data | Human approves first |
| Tell users anything (reply, status, release notes) | Human approves first |
| Expedited review, pulling the app, anything with Apple | Human does it |
| A privacy or security report | Human told immediately, whatever the hour |

**Triage starts itself.** A Sentry alert, a failed canary or a crash-rate stop fires a Claude Code cloud scheduled task through its API trigger (`/fire`, the alert's text passed as untrusted context). It reads the issue with the Sentry tools, checks the last deploys, takes a safer-only action if one fits, and drafts a fix and the write-up for the human. It runs on Linux, so anything that needs Xcode waits for the Mac.

**The postmortem.** Every incident gets a blameless write-up in `docs/incidents/<date>.md`: what happened, who was affected, what was done, why every layer of the night check missed it, and the check that would have caught it. The lesson then lands in three places, so the same thing can't happen twice:

1. **A check:** the missing test, capture or guard (skills/correct), added before the incident is closed.
2. **The persona that should have caught it:** a short note in that agent's project memory (`.claude/agent-memory/<agent>/`, committed and reviewable), so the reviewer, design judge or expert looks for it next time.
3. **The playbook,** when it applies to every app: a small PR the human approves (AGENTS.md, "Lessons and journal").

The morning retro tracks incidents and whether their checks were added (skills/chief-of-staff, "The retro").

## The human's decisions

1. Decided 2026-12-04, replacing the 2026-12-03 tier split: server changes reach production only at the night's merge to main, bundled with the app; by day they go only to the test server.
2. Decided 2026-12-03: with real users, the daily sign-off plus tiers; no per-merge approval. A fully green night may stand in for the sign-off only under the human's recorded standing yes (PRINCIPLES.md, "Releases").
3. Decided 2026-12-03: in an incident, agents may roll back, turn off a flag or pause a rollout alone and tell the human at once; everything else waits for them.
4. Decided 2026-12-04: two TestFlight rings, developer by day and beta tester from `main`; main never waits on testers.

## Red flags

- A backup that has never been restored, or a secret with no expiry on the list.
- An outside tester invited before the legal and privacy gate passed.
- A new iOS released with no run of the app on it.

- A change reaching users without a flag, or a flag turned on for everyone in one step.
- A migration that removes or renames in the same release that stops using it.
- A deploy with no tested rollback.
- A server change that breaks any app version still supported, or that needs an app release to land first.
- An agent repairing data, messaging users, or contacting Apple without the human.
- An incident with no write-up, or a write-up with no new check.
- A golden metric missing from an app, or a metric with personal data in it.
- An A/B test without a guardrail metric or a sample size, or one the human didn't pick.
