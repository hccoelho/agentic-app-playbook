# Agents

Rules for AI agents (and the people running them) working on any app that uses this playbook. Read PRINCIPLES.md and ENGINEERING.md first.

## The flow

[FLOW.md](FLOW.md) is the only statement of when things happen: what runs by day, what runs at night, and who decides. This file holds roles and working rules only; where it seems to disagree with FLOW.md, FLOW.md wins.

## Roles

The table shows a typical mapping; teams may substitute equivalent models.

| Role | Does | Typical model |
|---|---|---|
| Human | Approves the canvas page, tests on the phone, signs off, decides everything under Escalation in PRINCIPLES.md | Human |
| Chief of staff | Aligns with the human on the canvas, briefs builders, decides what it may, runs the night, reports | Strongest reasoning model |
| Builder | One task each, in its own worktree: builds the approved page and shows it running | Fast coding model |
| Night checker | Runs tests, blast radius and screen validation on work it did not build | A smaller model is enough |
| Independent reviewer | One review of the day's work at night, starting with the change's size | A different model from the builder: Codex CLI, Claude Fable 5.2, or another model on the machine (skills/night-check) |
| Design judge | Looks at every capture at night as a demanding product designer would: is it complete, does it look good, is it informative, does it give the person clarity? Draws missing designs (skills/verify-states) | Strongest model with good visual judgment, never the builder's model |
| Art | Images and visual assets, from an art brief written by the chief of staff | Image model or human source files |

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

- The reviewer is always a **different model** from the author, and the checker is never the agent that built the change. The model that built a screen never checks, tests or validates it: not the night checker, not the design judge, not the reviewer.
- Security-sensitive changes (auth, payments, hardware control) also get a security review by the strongest model, in the same night check.
- A piece that review has held twice stops and becomes a design question for the human. A review comment that repeats becomes an automatic check (see skills/correct).
- Agent review never replaces the human's approval for what is their call (Escalation in PRINCIPLES.md).

## Launching long jobs

- Start each long-running CLI job as its own background call. Never use `&` or `nohup` inside a foreground call.
- Report a job as **running** only with proof: a PID and a log that is non-empty or growing, checked about a minute after launch.
- Without that proof, say **"launched, not yet confirmed"**.

## Throwaway checkouts and simulators

- Use a fresh checkout or worktree of the app repo per task, and delete it when the task is done. Read this playbook in place; check it out only when the task is to change the playbook.
- Never touch another agent's directories, simulators, keychains, or branches.
- One agent per simulator at a time. The human's attached simulator has one driver, the current builder; others wait or use their own.
- On a real account, read the screen before every tap, and never tap a destructive control (disconnect, delete, sign out) the task did not ask for. Incident, Wattful, Dec 4 2026: three agents shared one simulator and one tapped "Disconnect Tesla" on the human's account; history was kept.

## Proof requirements

Never claim work is done without evidence the human can check:
- **Builder:** the PR link and a narrated video of the approved page, at most 60 seconds, saying what changed (for example a `simctl io recordVideo` capture with a text-to-speech voice-over or captions); a screenshot only when nothing moves. Plus one line on what the builder checked against the canvas and on which screen sizes.
- **Night check:** the commands run with their results, CI status, validation records and the review verdict.
- **Fixes:** the reproduction before and the check after (the check runs at night).
- **Failures:** report them as failures, with the output. Don't round "mostly works" up to "done".

## Staying on the playbook

Agents drift when they read a stale or second copy of a rule, or lose the rule as the conversation grows (journal 2026-11-12). Four defences:

- **One source, no copies.** The playbook reaches app repos only as the `agentic-app-playbook` plugin. An app's CLAUDE.md and AGENTS.md hold a pointer and the app's own values, never a restated rule. Memory holds decisions and pointers, never a copy of a rule; when a rule changes, the memory that mentions it is rewritten, not appended to. The one exception is `.github/pull_request_template.md`: GitHub reads it only from the app repo, so the app commits an exact copy and the docs check compares it with the playbook's instead of flagging it.
- **Re-read at the moments drift starts.** A SessionStart hook loads FLOW.md and the app's open decisions at every start, resume and after every context compaction (skills/app-foundation).
- **Enforce, don't remind.** A rule broken twice becomes a guard or a check (skills/correct, guards/).
- **Check the docs every night.** The night check's static layer includes a docs check (ci/README.md): links and referenced files resolve, no copies of playbook files, PROTOTYPE.md's ids match the app's, and an agent reads CLAUDE.md, AGENTS.md and memory against FLOW.md and lists any contradiction for the morning retro.

## Lessons and journal

The personas, reviewer and night checker keep project memory (`.claude/agent-memory/<agent>/`, committed): short notes on what they missed or caught that's specific to this app, written after an incident or a retro and reviewed like code. Memory holds lessons, never rules: a lesson that should bind every agent becomes a check or a playbook change.


A lesson that should change how all apps work becomes a small playbook PR that the human approves (see "Adding a lesson" in README.md); a lesson for one app goes into that app's docs. Notable moments go into `journal/<date>.md` here, written to be publishable, with no personal or customer data.

## Skills

Use the skills in [skills/](skills/README.md) where they fit:
- **verify-app** to prove a feature through the real app, and to keep the verification map current.
- **blast-radius** in the night check, on a change you don't fully trust.
- **correct** when the same mistake has been caught twice.
- **decision-log** for long or unattended work the human reviews later.
- **chief-of-staff** when you coordinate builders for the human: reason within a few guardrails and decide what you may.

## Escalate, always

Escalate everything listed under Escalation in PRINCIPLES.md. Flag every trade-off in the PR description rather than deciding it quietly.
