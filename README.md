# Agentic App Playbook

Shared principles, engineering rules, agent workflow, and launch checklists for building mobile apps. It is designed to be reused across teams and apps: the core docs are generic, and owner-specific values live in `examples/`.

## Contents

| File | Purpose |
|---|---|
| [PRINCIPLES.md](PRINCIPLES.md) | Ranked principles and escalation rules. Read first. |
| [ENGINEERING.md](ENGINEERING.md) | Code, architecture, SwiftUI, backend, logging, dependencies. |
| [AGENTS.md](AGENTS.md) | Agent roles and working rules: jobs, proof, review pairing. |
| [KICKOFF.md](KICKOFF.md) | Starting a new app: alignment with the owner, a quick sketch, foundation, runway; then a spec per flow. |
| [FLOW.md](FLOW.md) | The flow, the only statement of it: look by day (align, build, phone), check by night (check, integrate). |
| [.github/pull_request_template.md](.github/pull_request_template.md) | What every PR must contain. |
| [checklists/LAUNCH.md](checklists/LAUNCH.md) | Before external TestFlight, App Store, and first public releases. |
| [checklists/FEEDBACK-LOOP.md](checklists/FEEDBACK-LOOP.md) | Daily triage of feedback, crashes, and support mail. |
| [ci/README.md](ci/README.md) | Automated checks each app repo should adopt. |
| [skills/](skills/README.md) | Agent skills that put the playbook into practice: verify an app, check a change's blast radius, turn repeat mistakes into checks, keep a decision log. |
| [examples/](examples/) | Example owner config. Copy and fill in; never treat as defaults. |

## Install the skills

In Claude Code, run:

```
/plugin install agentic-app-playbook --marketplace hccoelho/agentic-app-playbook
```

This installs every skill in `skills/` as one plugin, so app repos don't need their own copies. The plugin has no version number on purpose: each update takes the latest commit here. To update, run `/plugin marketplace update agentic-app-playbook`, or turn on auto-update for it in `/plugin`. It needs Claude Code 2.1.275 or later. On older versions, run `/plugin marketplace add hccoelho/agentic-app-playbook` first, then `/plugin install agentic-app-playbook@agentic-app-playbook`.

The plugin's SessionStart hook prints FLOW.md. Remove any older SessionStart hook of your own that prints FLOW.md or a skill from another clone, or two versions load at every start.

## How to use it

- **Humans:** read PRINCIPLES.md once, then use the PR template and checklists as you work.
- **Agents:** read FLOW.md, PRINCIPLES.md, ENGINEERING.md, and AGENTS.md before any task. The playbook is read-only reference; do the work in a task worktree of the app repo (see AGENTS.md). Load the owner config (a private copy of `examples/owner-config.example.md`, at the path the owner specifies) for app-specific values.
- **Each app repo** keeps its own `ARCHITECTURE.md` (the one approved way to do each thing) and links back here. If an app repo and this playbook disagree, raise it; don't silently diverge.
- **Short copies** of this playbook (agent skills, prompts) must defer to this repo when they conflict.

## Adding a lesson

1. A mistake caught twice becomes a rule here and, where possible, an automated check (see `ci/README.md`).
2. Open a small PR: the rule, one line of why, and the incident or PR that prompted it.
3. Update any short copies in the same change.
4. The owner approves every merge; changes to PRINCIPLES.md need explicit owner sign-off.

## Licence

MIT (see [LICENSE](LICENSE)). Skills adapted from [pstack](https://github.com/cursor/plugins/tree/main/pstack) and [agent-skills](https://github.com/addyosmani/agent-skills) keep their own MIT notices in their folders (`LICENSE-pstack`, `LICENSE-agent-skills`); see [skills/README.md](skills/README.md#credit).
