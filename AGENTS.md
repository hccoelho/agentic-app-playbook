# Agents

Rules for AI agents (and the people running them) working on any app that uses this playbook. Read PRINCIPLES.md and ENGINEERING.md first.

## The flow

[FLOW.md](FLOW.md) is the only statement of when things happen: what runs by day, what runs at night, and who decides. This file holds roles and working rules only; where it seems to disagree with FLOW.md, FLOW.md wins.

## Roles

The table shows a typical mapping; teams may substitute equivalent models.

| Role | Does | Typical model |
|---|---|---|
| Human | Approves the canvas page, tests on the phone, signs off, decides everything under Escalation in PRINCIPLES.md | Human |
| Chief of staff | Sets up the project, aligns with the human on the canvas, briefs builders, keeps the board, merges to the integration branch, runs the night, reports with clear next steps (skills/chief-of-staff, "Your role") | Strongest reasoning model |
| Principal engineer | Owns architecture, budgets, debt and engineering health under [PRODUCT.md](PRODUCT.md). Blocks unsafe releases with the evidence, remedy and conditions for lifting the block. Cannot authorize release. | Senior technical lead independent of the builder |
| Builder | One task each, in its own worktree: implements the agreed outcome and demonstrates it | Fast coding model |
| Night checker | Runs tests, blast radius and screen validation on work it did not build | A smaller model is enough |
| Independent reviewer | One review of the day's work at night, starting with the change's size | A different model from the builder: Codex CLI, Claude Fable 5.2, or another model on the machine (skills/night-check) |
| Design judge | Looks at every capture at night as a demanding product designer would: is it complete, does it look good, is it informative, does it give the person clarity? Draws missing designs (skills/verify-states) | Strongest model with good visual judgment, never the builder's model |
| Art | Images and visual assets, from an art brief written by the chief of staff | Image model or human source files |

Roles are responsibilities. Assign them within the existing team, preserving reviewer independence. The chief of staff coordinates delivery and records technical blocks in the night report as blocking findings. Only independent evidence that the conditions are met clears a block. Bring material product or business trade-offs to the human.

## Personas: a jam before building, a review at night

The same expert personas look at work twice: before it is built, and at night. Each runs on a different model from the builder and never writes the code (`agents/`):

| Persona | Jam before building when the item touches | Reviews at night |
|---|---|---|
| ios-expert | a new pattern, shared components, navigation, persistence, performance | the iOS part of the diff |
| backend-expert | APIs, jobs, provider integrations, auth | the server part of the diff |
| data-expert | schema, migrations, sync, retention, analytics events | data integrity and privacy |
| product-analyst | a feature whose success needs measuring: which events and metric show it worked | the week's metrics, A/B test proposals and results (skills/release-and-operate) |
| design-judge | a screen with no artboard, or a new component | every capture (skills/verify-states) |

**The jam** is one short exchange, not a meeting: the builder states its plan in a few lines, the persona answers in at most ten (right approach? what would you do differently? what breaks? one question to answer first). The builder decides and notes the answer in the PR; a disagreement it can't settle goes to the chief of staff. Skip the jam for small changes inside an existing pattern: it costs tokens, and the retro checks whether jams catch anything.

Builder, night checker, design judge and reviewer ship as the plugin's subagents in `agents/`, each with its model fixed; the plugin's hooks (`hooks/hooks.json`) refuse to let the builder or the night checker stop without their evidence. Those hooks match only the plugin's subagents: a builder started as its own attached session is not held by them, so the chief of staff checks its evidence before relaying it.

The human approves final art and every decision listed under Escalation in PRINCIPLES.md.

## Review pairing

- The reviewer is always a **different model** from the author, and the checker is never the agent that built the change. The builder may demonstrate a change and run focused checks but never certifies it. Its model cannot serve in these roles for that change: not the night checker, not the design judge, not the reviewer.
- Every night's release diff also gets security, privacy and compliance reviews by fresh reviewers on the strongest model, in the same night check, not only auth, payments or hardware control: leaks often come from ordinary code (logs, analytics, a new field in a response).
- A piece that review has held twice stops and becomes a design question for the human. A review comment that repeats becomes an automatic check (see skills/correct).
- Agent review never replaces the human's approval for what is their call (Escalation in PRINCIPLES.md).

## Launching long jobs

- Start each long-running CLI job as its own background call. Never use `&` or `nohup` inside a foreground call.
- Report a job as **running** only with proof: a PID and a log that is non-empty or growing, checked about a minute after launch.
- Without that proof, say **"launched, not yet confirmed"**.
- **Where a background job's end is not reported** (the session looks idle once its turn ends): run a job that fits within the foreground time limit in the foreground, printing one status line per stage, so the session shows as working. A longer job runs in the background under the proof rule, with a scheduled check-in, never a polling loop.

## Throwaway checkouts and simulators

- Use a fresh checkout or worktree of the app repo per task, and delete it when the task is done. Read this playbook in place; check it out only when the task is to change the playbook.
- Never touch another agent's directories, simulators, keychains, or branches.
- One agent per simulator at a time. The human's attached simulator has one driver, the current builder; others wait or use their own.
- On a real account, read the screen before every tap, and never tap a destructive control (disconnect, delete, sign out) the task did not ask for. In one incident, three agents shared one simulator and one disconnected a connected service on the human's real account.

## Proof requirements

Never claim work is done without evidence the human can check:
- **Builder:** the PR link and a narrated video of the approved page, at most 60 seconds, saying what changed (for example a `simctl io recordVideo` capture with a text-to-speech voice-over or captions); a screenshot only when nothing moves. Plus one line on what the builder checked against the canvas and on which screen sizes.
- **Night check:** the commands run with their results, CI status, validation records and the review verdict.
- **Fixes:** the reproduction before and the check after (the check runs at night).
- **Failures:** report them as failures, with the output. Don't round "mostly works" up to "done".

## Staying on the playbook

Agents drift when they read a stale or second copy of a rule, or lose the rule as the conversation grows (journal 2026-11-12). Five defences:

- **One source, no copies.** The playbook reaches app repos only as the `agentic-app-playbook` plugin. An app's CLAUDE.md and AGENTS.md hold a pointer and the app's own values, never a restated rule. Memory holds pointers (to the human's decisions in the decision log, among others) and facts, never a copy of a rule and never a rule an agent made up: a new rule goes to the human first, as a retro proposal (skills/chief-of-staff, "The retro"). When a rule changes, the memory that mentions it is rewritten, not appended to. The one exception is `.github/pull_request_template.md`: GitHub reads it only from the app repo, so the app commits an exact copy and the docs check compares it with the playbook's instead of flagging it.
- **Save state the moment it changes,** not at the end of a session: the session can end or be compacted first, and the next one starts from memory. Keep the memory index short enough to load whole, one line per subject, with the detail in notes it points to.
- **Re-read at the moments drift starts.** A SessionStart hook loads FLOW.md and the app's open decisions at every start, resume and after every context compaction (skills/app-foundation).
- **Enforce, don't remind.** A rule broken twice becomes a guard or a check (skills/correct, guards/).
- **Check the docs every night.** The night check's static layer includes a docs check (ci/README.md): links and referenced files resolve, no copies of playbook files, PROTOTYPE.md's ids match the app's, and an agent reads CLAUDE.md, AGENTS.md and memory against FLOW.md and lists any contradiction for the morning retro.

## Lessons and journal

The personas, reviewer and night checker keep project memory (`.claude/agent-memory/<agent>/`, committed): short notes on what they missed or caught that's specific to this app, written after an incident or a retro and reviewed like code. Memory holds lessons, never rules: a lesson that should bind every agent becomes a check or a playbook change.


A lesson that should change how all apps work becomes a small playbook PR that the human approves (see "How the playbook evolves" below); a lesson for one app goes into that app's docs. Notable moments go into `journal/<date>.md` here, written to be publishable, with no personal or customer data.

## How the playbook evolves

Apps and the playbook live in separate places (each app in its own repo and project), and they can't message each other. GitHub is the channel: lessons travel as PRs to the playbook, and changes reach apps through the plugin.

1. **In the app:** the morning retro (skills/chief-of-staff, "The retro") sorts each lesson the human accepted. If it's for this app only, it goes into the app's docs. If it might help every app, the chief of staff asks the app's human first: "Share this with every app?" Nothing leaves the app without that yes.
2. **The lesson PR:** one lesson per PR, using the lesson template (`.github/PULL_REQUEST_TEMPLATE/lesson.md`; title "Lesson: ...", branch `lesson/...`). It states the rule, the evidence (what went wrong, when, how often: at least twice, or once with real harm), why it's general (the cause, not the app), the one file it belongs in, and the check that could enforce it instead. It ends with the date the app's human approved sharing it. The lesson check (`.github/workflows/lesson-check.yml`) fails a PR with an empty section or no approval line.
   **Never share anything particular to the app.** That means no app or company names, people, customers, data, screenshots, code, file paths, URLs, account or device names, keys, or numbers that identify it. Describe the situation in general terms ("an iOS app with a server"). The lesson check also fails on emails, personal paths, keys and outside links. A lesson that can't be told without app details stays in the app.
3. **At the playbook:** a steward (the playbook project's chief of staff) reviews new lesson PRs every morning, with a different model from the one that wrote them. It asks five questions: is the evidence real? Is it general? Does anything particular to an app remain? Does it contradict or duplicate a rule? Could a check do it instead? It also checks the wording against PRINCIPLES.md and "the human". The human then decides each PR with one tap: merge, change, or decline. A decline is recorded with its reason, so the same lesson isn't proposed again.
4. **Back to every app:** the plugin installs from `main`, so every app gets a merged change at its next session. Each app's night docs check (ci/README.md) flags app docs that now contradict the playbook, and the next retro cleans them up.

A playbook that only grows gets ignored. Each month the steward proposes rules to delete: rules no app has needed, and rules a check now enforces.

## Skills

Use the skills in [skills/](skills/README.md) where they fit:
- **verify-app** to prove a feature through the real app, and to keep the verification map current.
- **blast-radius** in the night check, on a change you don't fully trust.
- **correct** when the same mistake has been caught twice.
- **decision-log** for long or unattended work the human reviews later.
- **chief-of-staff** when you coordinate builders for the human: reason within a few guardrails and decide what you may.

## Escalate, always

Escalate everything listed under Escalation in PRINCIPLES.md. Flag every trade-off in the PR description rather than deciding it quietly.
