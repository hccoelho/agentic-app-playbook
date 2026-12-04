---
name: app-foundation
description: "Set up a new app's repo so builders can start: the stack (from the human's saved profile or a few questions with defaults), a monorepo with only the folders the app needs, ARCHITECTURE.md, the playbook wired in, guards, CI and the verification hooks for state ids. Use at kickoff phase 3 (KICKOFF.md), after INTENT.md exists and the direction is sketched. Agents do the work; accounts and keys are the human's."
---

# App foundation

You are the chief of staff. The human has confirmed the intent (`docs/INTENT.md`) and has a shared picture (the direction at the top of `docs/PROTOTYPE.md`). Now set up the repo so the first flow can be specified and built the next day. Agents do almost all of this alone. The human's part is accounts, keys and anything that costs money (PRINCIPLES.md, Escalation).

Build only what the intent needs. An app with no server has no `server/`; an app with no dashboard has no `apps/dashboard/`. Every folder, service and check is paid for by every later change (PRINCIPLES.md 3).

## Step 1: The stack

Look for the human's stack profile first (their private personal config, see `examples/personal-config.example.md`, or project memory). If it exists, use it and say so in one line; ask only where INTENT.md's bets need something the profile doesn't cover.

If there is no profile, propose the playbook's defaults and ask at most four questions, one at a time, each with its default as the guess:

| Layer | Default | Ask? |
|---|---|---|
| iOS app | SwiftUI, Swift concurrency, current iOS minus one | Only if another platform is in INTENT.md |
| Backend | Node 24 LTS and TypeScript on Vercel (ENGINEERING.md, backend stack) | Only if INTENT.md's bets need a server |
| Database and auth | Supabase Postgres, plain SQL migrations | Only if there is a server |
| Errors | Sentry, scrubbed (ENGINEERING.md) | No |
| AI provider | None | Only if INTENT.md's bets include an AI feature: which provider, and the monthly limit |
| CI | GitHub Actions on the human's Mac runner; Xcode Cloud only for the nightly archive (FLOW.md) | No |

Save the answers as the human's stack profile (personal config, and a pointer in project memory), so the next app asks nothing. Record in the app's `ARCHITECTURE.md` what this app uses and where it differs from the profile, with the reason.

Any paid service, or usage beyond an agreed limit, is the human's call. State the expected monthly cost beside it, at the data volume INTENT.md's bets imply, and the tier that volume needs.

**Environments.** Decide, from the bets, where tests and TestFlight builds get their data: a separate test project (the default), or production's database. Write in ARCHITECTURE.md which server each kind of build talks to; every TestFlight build names its server. If test and production share a database, add the compatibility rule: `main` must read whatever a pre-release build writes, proven by a test that runs `main`'s reader on the newer data. Also list in `docs/DEV-FLOW.md` what the test server never does, decided in code by the environment rather than by a setting: scheduled jobs, pushes, migrations, operator routes, writes to shared caches. Anything a test build writes changes real accounts at once.

## Step 2: The human's checklist

Give the human one list of what only they can do, each with a link to where it's done and how long it takes. Typically:

- An App ID and bundle identifier in the Apple Developer account.
- The app record in App Store Connect, and an internal TestFlight group.
- An App Store Connect API key for uploads, stored in the build machine's keychain or CI secrets, never in the repo, a PR, a log or a chat.
- Accounts and keys for each paid or third-party service in the profile (Supabase project, Vercel project, Sentry project, the AI provider), each in the secret store the profile names.
- Lock `main`: required checks, no force push, no deletion, no direct push. Strongly recommended: it is the only automatic gate for cloud sessions and project threads, which don't run local hooks. Tell the human what it protects and let them decide; on a private repo it may need a paid plan (guards/README.md). If they decide not to lock it, the chief of staff's merge check is the gate, and only the chief of staff merges (skills/chief-of-staff, "Holding agents to the playbook").

Work on everything else while the human does this; nothing below waits for it except the first upload.

## Step 3: The repo

Create one private repo per app. Lay it out as a monorepo with only the folders the intent needs:

```
<app>/
  apps/
    ios/                 SwiftUI app
      Features/<Screen>/ one folder per screen: view, model, previews, tests
      Shared/            design system, networking, storage
    web/                 landing page (LAUNCH.md), when the app is near external testing
  server/                only if there is a backend
    api/                 one function per entry point
    lib/                 logic in plain modules
    migrations/          SQL migrations
  packages/
    contracts/           API types shared by server and app, only if there is a server
  docs/
    INTENT.md  PROTOTYPE.md
    ARCHITECTURE.md      the one approved way to do each thing
    DEV-FLOW.md          simulator names, tester groups, CI ids (FLOW.md)
    decisions/           the decision log
  CLAUDE.md  AGENTS.md   point to the playbook
  .flow-guard.json       opts in to the guards
```

`apps/ios/Features/<Screen>/` uses the screen names from the state ids (`today` for `today.offline`), so a flow spec, a builder's task and a folder line up.

## Step 4: ARCHITECTURE.md

Seed it with one approved way to do each of these, chosen from INTENT.md's bets and ENGINEERING.md: networking, state, persistence (on device, server, or both, and how they sync), navigation, errors and offline behaviour, logging, and, if there is one, how the app talks to the AI provider (always through the backend: no provider key in the app, PRINCIPLES.md 2). Keep each to a few lines and a code pointer. Reviewers reject anything that adds a second way.

## Step 5: The playbook, guards and CI

- **CLAUDE.md and AGENTS.md:** CLAUDE.md starts with `@AGENTS.md`, because Claude Code reads AGENTS.md on its own only when there is no CLAUDE.md. A few lines each: this app follows the playbook (installed as the `agentic-app-playbook` plugin), read PRINCIPLES.md, ENGINEERING.md and AGENTS.md first, app values are in `docs/`. Never a copy of a playbook rule.
- **Hooks:** the plugin's SessionStart hook loads FLOW.md at every start, resume and compaction in any repo with a `.flow-guard.json` (`hooks/hooks.json`), so the app commits no copy. The app adds one PostToolUse hook in `.claude/settings.json` that runs the formatter and linter on each edited file, so the night isn't spent on trivia. Cloud sessions and project threads don't run repo hooks: there, branch protection is the gate.
- **Guards:** commit `.flow-guard.json` (guards/README.md) with this app's paths. The human installs or updates the hook itself; agents never do.
- **CI:** the iOS build and unit tests on the Mac runner; for the server, `tsc`, `prettier --check` and tests (ENGINEERING.md); the secret scan (ci/README.md). All blocking.
- **States:** a launch argument and a deep link that open any screen state by its id (for example `-state today.offline`, `<app>://state/today.offline`), with fixtures for the data it needs. Once there is a server, the server writes those fixtures: a test runs its real code on seeded situations and saves each response to `packages/contracts/`, and the app's debug states read them, so app fixtures and server can't drift. Every state in PROTOTYPE.md must be reachable this way; the verify-app skill builds its feature map on it.
- **Insights:** the golden metrics' events and sources (skills/release-and-operate, "Insights"), and the private dashboard that shows them week over week with the board's status, in `apps/dashboard/` behind the human's sign-in.
- **Budgets:** copy the default budgets (skills/night-check, "Budgets") into `docs/DEV-FLOW.md` and measure the empty app once, so every later change is compared with a baseline. Set the size budget from that baseline, below the default when the app allows.
- **The night's result:** create the empty `night-status` branch and the 7 AM morning debrief task that reads it (night/README.md, "The night's result").
- **Secrets list:** start the list of keys and tokens with their expiry in `docs/DEV-FLOW.md` (skills/release-and-operate, "Backups, restore and keys"); once there's a server, turn on backups and rehearse one restore.
- **From the first commit** (ENGINEERING.md): the demo mode, the design system folder with its first components, logging, crash reporting and MetricKit, and product events.

## Step 6: The human's real account and the status page

- **Real account:** fixtures can pass while the human's real data is broken. Set up a read-only view of the human's own account that agents can check (with the human's yes, scrubbed in logs), and a canary: a scheduled check that opens the key flow on the human's real data and reports when it fails, and reports "not run" (never a pass) when the account isn't signed in (skills/night-check, the smoke run).
- **Status page:** create the live status page now (FLOW.md), generated from the board and the state tables in PROTOTYPE.md rather than written by hand, so it can't drift: per flow, Built, Released, Working, and what's waiting on the human, with a plain legend.

## The gate

From a fresh clone, on the human's Mac: the app builds, launches on the simulator, and opens one state by its id; CI is green on `main`; the status page is live; the human's checklist is done or its missing items are listed. Report it with proof (AGENTS.md): the repo link, the CI run, the commands and a simulator screenshot. Then the next step is the runway (KICKOFF.md phase 4).

## In Claude Code

- **The repo:** create it private through the GitHub API and attach it to the session or project. Never create a public repo.
- **Builds:** cloud sessions run on Linux and can't run Xcode. Run `xcodebuild` and the simulator on the human's Mac through a Remote Control session, in a folder the human approved. Keychain-backed keys (App Store Connect, signing) exist only on that Mac.
- **One Mac, two jobs:** when CI's runner is the same Mac, don't run the local suite while a CI job runs; it causes timeouts and flaky failures.
- **In a Claude project:** add the app's repo to the project and put the one-line "this app follows the playbook" rule in the project instructions; save the stack profile to project memory.

## Red flags

- A folder, service or dependency the intent doesn't need.
- A key, token or password in the repo, a PR, a log or a chat.
- A paid service set up without the human's yes and a monthly cost.
- ARCHITECTURE.md with two ways to do one thing, or none for persistence.
- A screen state that can't be opened by its id.
- Only fixtures checked, never the human's real account.
- Test and production sharing a database with no compatibility test.
- Agents editing or installing the guards.

## Credit

Asking at most four questions, each with a default, follows `constraint-driven-development` in [agent-skills](https://github.com/addyosmani/agent-skills) (MIT). The rest is this playbook's own.
