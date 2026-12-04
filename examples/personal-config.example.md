# EXAMPLE personal config

> **This is an example.** Copy it to your own private config (outside this repo) and replace every value in angle brackets. Nothing here is a default.

## Human
- The human: <your name> (approves everything listed under Escalation in PRINCIPLES.md)
- Playbook: `<owner>/agentic-app-playbook`, the source of truth. If a shorter copy (an agent skill, a prompt) disagrees with it, the playbook wins.

## Apps using this playbook
- **<App one>**
- **<App two>**
- New apps adopt the playbook from day one.

## Support inbox
- `<support@your-domain>` (one inbox can serve several apps)

## Model mapping
For the roles in AGENTS.md (the plugin's `agents/` sets defaults; override here):
- Chief of staff: the strongest model you have.
- Builders: a strong coding model.
- Night checker: a fast, cheaper model.
- Independent reviewer at night: a different model from the builder, such as another vendor's CLI. A second strong reviewer when a change touches money, alerts, sign-in or data. Never the builder's model.
- Art: an image model or human source files; the chief of staff writes the brief, the human approves final art.

## Build machine
- `<the Mac that runs the night>`: heavy agent work runs on the human's own model subscriptions there.

## Paywall reference
- `<an app whose paywall you like>` (free trial offered after the user has seen value).
