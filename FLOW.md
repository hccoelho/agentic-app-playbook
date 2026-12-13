# The flow

The only statement of how agents work, in the human's words, Nov 16 2026 (D135, D142). Every other file points here and does not restate it. It holds in every mode (solo, beta, public); what changes with real users is how far a release reaches, which skills/release-and-operate decides (human, 2026-12-03). The date an app changes mode goes in its decision log. App values (simulator names, scripts, times) live in the app repo's `docs/DEV-FLOW.md`.

## Why

Get the human's product feedback quickly. Catch obvious failures before asking them to try a build. Independent agents verify the release. Apply [the phase criteria](PRODUCT.md) using the evidence already produced by this flow.

## By day

Use the integration branch named in `.flow-guard.json` for daytime work. Only the night merges to main. In `docs/DEV-FLOW.md` record the human-approved build route, tester rings, release policy and sign-off arrangement. These settings fill in choices allowed by this flow. They cannot weaken the principles, independent checks or release authority. If the launcher, guard or instructions disagree, hold the affected release and surface the conflict.

1. **Align.** Choose the shortest applicable path for the existing board item.
   - **Explore** a new journey or changed behaviour. Agree on the outcome in one sentence. Use skills/flow-spec, show one question with its picture at a time and get human approval of the canvas and logic before building.
   - **Iterate** inside an approved experience. Use the existing state ids and the human's requested adjustment. Update the affected design, show the delta and refine it without reopening settled choices.
   - **Repair** a failure against agreed behaviour. Reproduce or document the conditions, diagnose, fix and demonstrate recovery. For work without a screen, name the observable result. If the intended behaviour changes, return to Explore.

   Keep the canvas and the flow's section in `docs/PROTOTYPE.md` current before implementing an agreed change. Risk determines the depth of technical work on every path. A small migration fix can require extensive recovery tests.

2. **Build.** One builder per task states the expected size and implements the smallest agreed change under ENGINEERING.md. For UI work install and run on the human's attached simulator. Open changed states by id or deep link, compare against the canvas on more than one screen size and fix evident problems. Show a narrated video of at most 60 seconds, or a screenshot if nothing moves. For work without UI show the observed effect before and after.

   Before sending a build, check launch and the changed journey end to end. Consider clean installs, upgrades and missing data. Exercise relevant conditions where possible and name any gaps in the notes. Run focused checks for the behaviour, including a failing case then a passing case for repairs where reproducible. Fix blocking failures before handoff. Full suites, mutation checks, independent review and validation marks belong to the night.

   Replace means delete: when a change replaces a design, the old one is removed in the same change, with no fallback to an old screen; behind a flag, it stays only as the flag's off side and is removed with the flag (ENGINEERING.md, "Feature flags", wins here). A case the new design does not cover (missing data, an error) gets its own state on the canvas.
3. **Phone.** The configured TestFlight build goes to the developer ring (the human's phone and internal testers; skills/release-and-operate, "TestFlight rings") at once, with notes: what's new, how to check, known issues. Confirm access to the identified build and distinguish pending processing from delivery. They say "looks good" or ask for another round. Each round is again look, then phone.

Steps 1 to 3 repeat as many times as needed, until everything for the day is lined up by about 11 PM.

## After about 11 PM

4. **Check.** The whole day's work is checked together, by agents that did not build it, through the night gate (skills/night-check): static checks, unit tests, data integrity, every changed screen state against the spec (skills/verify-states), taps through every changed flow for dead links and dead ends, every state captured and the ones most likely affected judged for regressions, logging and flags, security and privacy, performance and size against the app's budgets (cold and warm launch, frame rate, download size as small as it can be, well under the cellular limit), App Store readiness, a judgment on slop, and one independent review that also questions the size of the change. The reviewer is never the builder's model: Codex through its CLI when installed, otherwise Claude Fable 5.2 or another model on the machine, and the most capable Claude model as well when the change touches money, alerts, sign-in or data. Every night also runs a smoke pass over all live flows and tests wider than the change, out to its blast radius. The night ends by cleaning up the builds, simulators and caches it created. A blocking finding stops the candidate. By default hold the whole release. If the human explicitly allows partial releases, prepare a separate candidate excluding held items before testing it. After any change, including a fix or revert, run the full gate on the final candidate and obtain applicable sign-off for that build. If the launcher cannot do this, hold the release. If a check or a fix fails twice, or the agent cannot reason out how to validate something, it stops trying and brings it to the human.
5. **Integrate.** Match the source revision and build configuration to the passing report, record the resulting artifact and stop on drift. With the human's sign-off record naming the test build (or, under the human's standing yes for green nights, the record the night writes itself; PRINCIPLES.md, "Releases"), merge to main and make the official build for the beta-tester ring; main never waits on testers. Then release it as skills/release-and-operate says for the app's mode: flags, rollout, server deploys, and what agents may do alone if something breaks. At about 7 AM the chief of staff gives the human one morning debrief (skills/chief-of-staff, "The morning debrief").

## Always

- The human alone decides: security, privacy, compliance, payments and spend, customer wording, production data and settings, the App Store, and deeper product changes (and the rest of Escalation in PRINCIPLES.md).
- The chief of staff decides remaining matters within the technical and release gates. After about 30 minutes without an answer it proceeds and says what it chose and how to undo it.
- At night nobody waits for the human. For each problem ask: is it a product decision, or a security, privacy, compliance or cost issue? If yes, apply step 4 and bring it to the human in the morning. If no and the risk is minimal, open an item, keep going, and flag it to fix the next day.
- No test build tested by about 11 PM means the release waits a day.
- Corrections replace old text; they are never added beside it.
- Every morning the chief of staff runs a retro on the last day and night and proposes at most two changes to the process, with evidence; the human decides, and approved changes go into the app's docs or the playbook (skills/chief-of-staff, "The retro").
