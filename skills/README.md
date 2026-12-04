# Agent skills

Reusable skills that put the playbook into practice. Each is a folder with a `SKILL.md` (YAML frontmatter plus instructions). Automatic discovery is verified in Claude Code; other agents can use the instructions through their own project-instruction mechanism.

| Skill | Use it when |
|---|---|
| [understand](understand/SKILL.md) | Starting a new app or a large feature: take the owner's hypothesis to a confirmed `INTENT.md`, questioning until the owner confirms the agent can predict their answers, and challenging assumptions both ways. |
| [sketch](sketch/SKILL.md) | After the intent is confirmed: a quick shared picture from apps the owner likes, two or three directions, and a clickable sketch of the key flow. |
| [app-foundation](app-foundation/SKILL.md) | After the sketch: the stack from the owner's profile or a few questions, a monorepo with only the folders the app needs, ARCHITECTURE.md, environments, guards, CI, states openable by id, the status page. |
| [flow-spec](flow-spec/SKILL.md) | Just before a flow is built: its states with stable ids, its logic and data with numbers as bets, and the owner's approval. |
| [night-check](night-check/SKILL.md) | After about 11 PM: the night gate's layers on the day's work (including taps for dead links, frame rate, a slop judgment and a different-model review), cleanup of the machine,, and each finding sorted into fix, decide and note, or hold for the owner. |
| [verify-states](verify-states/SKILL.md) | In the night check: mark each changed screen state built and verified, from captures of the real app by state id, logic tests seen failing, and a record that goes stale when the code changes. |
| [release-and-operate](release-and-operate/SKILL.md) | At the night's integrate step and in production: modes (solo, beta, public), risk tiers, flag and phased rollouts, automatic stops, backward-compatible server deploys and rollback, and what agents may do alone in an incident. |
| [verify-app](verify-app/SKILL.md) | An app repo has no scripted way to prove a feature works, or its verification map has drifted from the app. |
| [blast-radius](blast-radius/SKILL.md) | In the night check (FLOW.md), on a change you don't fully trust, to find what it breaks outside the diff. |
| [correct](correct/SKILL.md) | Agents keep making the same mistake in a repo. Turns each repeat into a check that fails. |
| [decision-log](decision-log/SKILL.md) | Long, unattended, or multi-phase work that the owner reviews later. |
| [chief-of-staff](chief-of-staff/SKILL.md) | You coordinate builder agents for an owner who decides the product: questions to reason with and a few guardrails. |

## Install in an app repo

In Claude Code, install the plugin instead of copying (see the main [README](../README.md#install-the-skills)). It stays in step with this repo.

For other agents, or to pin one skill, copy the whole skill folder, including its licence file (`LICENSE-pstack` or `LICENSE-agent-skills`), into the agent's project skill directory:

- Claude Code: `.claude/skills/<skill>/`
- Cursor: `.cursor/skills/<skill>/` (not yet verified)
- Other agents: wherever they load project instructions, or reference the `SKILL.md` from `AGENTS.md`.

Keep the folder name and the frontmatter `name` the same. These are short copies of the playbook. When one conflicts with PRINCIPLES.md, ENGINEERING.md, or AGENTS.md, the playbook wins (see README.md).

## Credit

Adapted from five skills in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (`create-verification-skill`, `maintain-verification-skill`, `blast-radius`, `correct`, `show-me-your-work`), used under the MIT licence. Each skill folder carries the licence as `LICENSE-pstack`, so a copied skill keeps its notice. The adaptations remove Cursor-specific tooling and tie each skill to this playbook's escalation, review, and proof rules.

`understand` and `sketch` are adapted from `interview-me`, `spec-driven-development` and `idea-refine` in [agent-skills](https://github.com/addyosmani/agent-skills) v0.6.19 by Addy Osmani, used under the MIT licence; each folder carries the licence as `LICENSE-agent-skills`.
