# The flow

The only statement of how agents work, in the human's words, Nov 16 2026 (D135, D142). Every other file points here and does not restate it. It holds in every mode (solo, beta, public); what changes with real users is how far a release reaches, which skills/release-and-operate decides (human, 2026-12-03). The date an app changes mode goes in its decision log. App values (simulator names, scripts, times) live in the app repo's `docs/DEV-FLOW.md`.

## Why

The human's eyes are the fastest check of "is this the right thing". Machine checks answer "is it built right", and they are wasted until the human has said it is the right thing. So the day is for looking and the night is for checking.

## By day

By day all work lands on the integration branch (`preproduction`, named in `.flow-guard.json`), never on `main`: the bar is low so the human sees work fast, and daytime TestFlights build from that branch. Only the night merges to `main`, and only work that passed the whole night gate: the bar for `main` is high from the first night.

1. **Align.** The chief of staff asks questions until the outcome fits one sentence, draws it on the design canvas, and shows the screens in chat one question at a time, each with its picture. For a new flow this is skills/flow-spec. The human approves the canvas page and its logic. Nobody builds before that. The canvas, with the flow's section in `docs/PROTOTYPE.md`, is the source of truth: whatever is aligned or agreed later, in any round, is put on the canvas before work continues.
2. **Build.** One builder per task builds exactly the approved page, as small as possible, with the expected size stated first. All of this happens on the simulator attached to the human's session, so they can watch: the builder installs and runs each change there, loads the screens there, Build the simplest thing that can be hardened at night, never at the cost of security, privacy, compliance, performance or reliability (ENGINEERING.md, "From the first commit"). Before sending, the builder looks at its own work critically: it opens each changed state by its id or deep link, compares it with the canvas screens and their ids, on more than one screen size, and fixes anything obviously wrong or broken. Then it sends a narrated video of at most 60 seconds saying what changed; a screenshot only when nothing moves. The builder does not run test suites, reviews, mutation checks or validation marks: that is the night's job. Replace means delete: when a change replaces a design, the old one is removed in the same change, with no fallback to an old screen; behind a flag, it stays only as the flag's off side and is removed with the flag (ENGINEERING.md, "Feature flags", wins here). A case the new design does not cover (missing data, an error) gets its own state on the canvas.
3. **Phone.** A local TestFlight goes to the developer ring (the human's phone and internal testers; skills/release-and-operate, "TestFlight rings") at once, with notes: what's new, how to check, known issues. They say "looks good" or asks for another round. Each round is again look, then phone.

Steps 1 to 3 repeat as many times as needed, until everything for the day is lined up by about 11 PM.

## After about 11 PM

4. **Check.** The whole day's work is checked together, by agents that did not build it, through the night gate (skills/night-check): static checks, unit tests, data integrity, every changed screen state against the spec (skills/verify-states), taps through every changed flow for dead links and dead ends, every state captured and the ones most likely affected judged for regressions, logging and flags, security and privacy, performance and size against the app's budgets (cold and warm launch, frame rate, download size as small as it can be, well under the cellular limit), App Store readiness, a judgment on slop, and one independent review that also questions the size of the change. The reviewer is never the builder's model: Codex through its CLI when installed, otherwise Claude Fable 5.2 or another model on the machine, and the most capable Claude model as well when the change touches money, alerts, sign-in or data. Every night also runs a smoke pass over all live flows and tests wider than the change, out to its blast radius. The night ends by cleaning up the builds, simulators and caches it created. A blocking finding holds the items it touches; the rest ships. If a check or a fix fails twice, or the agent cannot reason out how to validate something, it stops trying and brings it to the human.
5. **Integrate.** With the human's sign-off record naming the test build (or, under the human's standing yes for green nights, the record the night writes itself; PRINCIPLES.md, "Releases"), merge to main and make the official build for the beta-tester ring; main never waits on testers. Then release it as skills/release-and-operate says for the app's mode: flags, rollout, server deploys, and what agents may do alone if something breaks. At about 7 AM the chief of staff gives the human one morning debrief (skills/chief-of-staff, "The morning debrief").

## Always

- The human alone decides: security, privacy, compliance, payments and spend, customer wording, production data and settings, the App Store, and deeper product changes (and the rest of Escalation in PRINCIPLES.md).
- Everything else the chief of staff decides. After about 30 minutes without an answer it proceeds and says what it chose and how to undo it.
- At night nobody waits for the human. For each problem ask: is it a product decision, or a security, privacy, compliance or cost issue? If yes, hold that item out of the release and bring it to the human in the morning. If no and the risk is minimal, open an item, keep going, and flag it to fix the next day.
- No test build tested by about 11 PM means the release waits a day.
- Corrections replace old text; they are never added beside it.
- Every morning the chief of staff runs a retro on the last day and night and proposes at most two changes to the process, with evidence; the human decides, and approved changes go into the app's docs or the playbook (skills/chief-of-staff, "The retro").
