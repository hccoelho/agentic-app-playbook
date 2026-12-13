# Agentic App Playbook

How one person builds and runs mobile apps with autonomous AI agents doing most of the work, written down so agents can follow it and other people can reuse it. iOS first; the ideas are meant to carry to other platforms.

**Status: early.** It comes out of building real apps with Claude Code agents, and every rule was added for a failure that actually happened (see [journal/](journal/)). Parts of it, such as the unattended night run, are templates that haven't been proven yet. Expect it to change.

## The idea in one minute

**The human** is the one person accountable for an app. They decide what gets built and whether it's right, use it on their own phone, sign off each release, and do or approve anything that can't be undone or speaks in their name: the App Store, money, legal, user data and messages to users. Agents do everything else. Each app has exactly one: on a team, many people can contribute, but one named person is "the human" here and signs off.

- **The human decides what is right; agents prove it's built right.** The human's time goes to product calls and to using the app; agents do the building, checking and reporting.
- **Look by day, check by night.** By day, work lands fast on an integration branch and goes straight to the human's phone for feedback. At night, agents run a strict gate (CI, design matching, regression, performance, security, App Store readiness, and review by a different model than the builder), and only what passes is merged to `main`. See [FLOW.md](FLOW.md).
- **The builder demonstrates the result. Independent agents certify it.** Reviews, design judgment and validation come from other agents and other models.
- **Rules the machine enforces, not rules agents must remember.** Hooks and a guard script block releases without the human's sign-off, and re-inject the flow after every compaction, because agents drift.
- **The human approves anything that can't be undone:** releases, data changes, money, the store, anything public in their name ([PRINCIPLES.md](PRINCIPLES.md), Escalation).
- **The process improves itself.** A daily retro proposes at most two changes, including a token saving each week, and the human picks.

## What's here

| | |
|---|---|
| [PRODUCT.md](PRODUCT.md) | Phase exit criteria, evidence and engineering health. |
| [FLOW.md](FLOW.md) | The daily flow: align, build, phone by day; check and integrate at night. Start here. |
| [MACHINES.md](MACHINES.md) | Where work runs (a default you can change): the cloud for thinking and Linux work, the Mac for Apple tools and anything signed in as the human. |
| [PRINCIPLES.md](PRINCIPLES.md) | Ranked principles, and what always goes to the human. |
| [KICKOFF.md](KICKOFF.md) | Starting a new app: alignment with the human, a sketch, the foundation, then a spec per flow. |
| [AGENTS.md](AGENTS.md) | Agent roles, expert personas, proof, review pairing, and the defences against drift. |
| [ENGINEERING.md](ENGINEERING.md) | Code and architecture rules, and what every app has from its first commit. |
| [skills/](skills/README.md) | Claude Code skills for each phase: understand, sketch, flow spec, foundation, verify states, night check, release and operate, chief of staff, and more. |
| [agents/](agents/), [hooks/](hooks/hooks.json) | Subagent definitions (builder, night checker, design judge, reviewer, experts, product analyst) and the hooks that hold them to the flow. |
| [guards/](guards/README.md) | The release guard: a hook that refuses merges and releases the human hasn't signed off. |
| [night/](night/README.md) | The unattended night run on a Mac: launcher, schedule, and the result it writes for the morning debrief. |
| [ci/](ci/README.md), [checklists/](checklists/) | Automated checks each app adopts; launch and feedback-loop checklists. |
| [examples/](examples/) | An example personal config to copy and fill in. |

## Install the skills

In Claude Code, run:

```
/plugin install agentic-app-playbook --marketplace hccoelho/agentic-app-playbook
```

This installs every skill in `skills/` as one plugin, so app repos don't need their own copies. The plugin has no version number on purpose: each update takes the latest commit here. To update, run `/plugin marketplace update agentic-app-playbook`, or turn on auto-update for it in `/plugin`. It needs Claude Code 2.1.275 or later. On older versions, run `/plugin marketplace add hccoelho/agentic-app-playbook` first, then `/plugin install agentic-app-playbook@agentic-app-playbook`.

The plugin's SessionStart hook prints FLOW.md. Remove any older SessionStart hook of your own that prints FLOW.md or a skill from another clone, or two versions load at every start.

## How to use it

- **Humans:** read PRINCIPLES.md once, then use the PR template and checklists as you work.
- **Agents:** read FLOW.md, PRINCIPLES.md, ENGINEERING.md, and AGENTS.md before any task. The playbook is read-only reference; do the work in a task worktree of the app repo (see AGENTS.md). Load the personal config (a private copy of `examples/personal-config.example.md`, at the path the human specifies) for app-specific values.
- **Each app repo** keeps its own `ARCHITECTURE.md` (the one approved way to do each thing) and links back here. If an app repo and this playbook disagree, raise it; don't silently diverge.
- **Short copies** of this playbook (agent skills, prompts) must defer to this repo when they conflict.

## Contributing

Issues and PRs are welcome, especially lessons from your own agent-built apps. Lessons arrive and are reviewed the way [AGENTS.md, "How the playbook evolves"](AGENTS.md#how-the-playbook-evolves) describes. The bar for a new rule: a failure that happened at least twice, the rule in plain words, one line of why, and where possible an automated check instead (see `ci/README.md`). Rules that only add process without a demonstrated failure are declined.

## Licence

MIT (see [LICENSE](LICENSE)). Skills adapted from [pstack](https://github.com/cursor/plugins/tree/main/pstack) and [agent-skills](https://github.com/addyosmani/agent-skills) keep their own MIT notices in their folders (`LICENSE-pstack`, `LICENSE-agent-skills`); see [skills/README.md](skills/README.md#credit).
