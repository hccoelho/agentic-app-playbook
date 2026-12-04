# CI checks

Specs for automated checks every app repo should adopt. **Not implemented yet.** Each check should fail with a message that says what to fix.

| Check | Spec | Severity |
|---|---|---|
| Secret and token scan | Scan the app target's source, resources, and plists for API keys, provider tokens, private keys, and high-entropy strings. The backend repo runs the same scan on code and config. | Blocking |
| Dead-code check | Run an unused-code detector on the app and backend; fail on new unused declarations introduced by the PR. | Blocking |
| PR size warning | Warn when a PR changes more than ~300 lines (excluding generated files and lockfiles). The author explains the exception in the PR. | Warning |
| Missing translations | Fail if any localized key is missing or empty in a supported language; if the PR changes a source string without updating, or marking as reviewed, that string in every supported language; or if the PR adds a user-visible string literal that bypasses localization (views, alerts, errors, notifications, widgets). Names and glossary terms allowed by ENGINEERING.md are exempt. | Blocking |
| Required screenshot section | Fail if the PR description's "Validation" section has no embedded before and after images when UI files changed, or the "Offline" section is empty when data-layer files changed (unless marked N/A with a reason). Path globs are defined in each app repo's CI config. | Blocking |
| Docs integrity | Fail when a link or a referenced file, skill or state id doesn't exist; when a playbook file is copied into the app repo instead of coming from the plugin (except the PR template, which must match the playbook's: AGENTS.md, "Staying on the playbook"); or when PROTOTYPE.md's state ids differ from the ids the app can open. An agent then reads CLAUDE.md, AGENTS.md and memory against FLOW.md and lists contradictions for the morning retro. | Blocking for broken references and copies; contradictions go to the retro |
| Contract compatibility | Run the server's contract tests against the contract snapshot of every app version still supported (`packages/contracts`, one snapshot per released build); fail on any removed, renamed or retyped field or endpoint an old version uses. | Blocking, by day and at night |
| Unit tests | Run the app's and the server's unit tests. | Blocking |
| Data integrity | Apply migrations to a copy of the current schema; check that app and server agree on `packages/contracts`; run `main`'s reader on data written by the candidate; check the app's data rules (no duplicates, no orphans, retention) on the test database. | Blocking |
| State capture and pixel regression | Build the candidate, open every state id in PROTOTYPE.md by its launch argument on each required simulator and text size, capture it, and compare with its last verified capture. Report the states that differ; the night check explains or fails them. | Blocking on unexplained differences |
| Flags | Fail when a PR changes user-visible code without adding or naming a feature flag, unless the PR says why none is needed. | Blocking |
| Dependency and privacy audit | Audit dependencies for known vulnerabilities; diff entitlements, permissions and the privacy manifest against the base. | Blocking |
| Performance and size budgets | Measure cold and warm launch, memory, hangs, frame rate while scrolling, download and install size (from an App Store export of the archive) and server latency against the budgets in `docs/DEV-FLOW.md` (defaults in skills/night-check); keep the trend. | Warning; blocking past a budget |
| Privacy manifest | Fail when the privacy manifest is missing, or a required-reason API is used without its declared reason. | Blocking |

The night check (skills/night-check) runs these as the deterministic layers of its gate.

## Adding a check
When the same mistake is caught twice in review or by the feedback loop, add a spec here, then implement it in each app repo.
