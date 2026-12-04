# Where work runs

**This is a default you can change, not a rule.** Each person decides what runs in the cloud and what stays on their own machine. The only hard limit is Apple's: iOS builds, the simulator and signing need macOS. The baseline below suits someone who wants a light Mac and no personal credentials in the cloud.

Two places, joined by GitHub. Work moves between them only as commits, PRs and files; if it isn't there, the other side can't see it.

## The baseline

- **The cloud does the thinking and everything that runs on Linux.** That means planning, specs, the board, the retro, backend and web code with their tests, code review, scheduled checks, the heartbeat and incident triage. It runs while the human's computer is off. A Claude project is the home for this: one coordinator, a thread per piece of work, and shared memory and files.
- **The human's Mac does two things only:**
  1. **Apple's tools:** building the iOS app, the simulator (screenshots, videos, tap-throughs, the night's UI checks), performance capture, and signing. They only run on macOS.
  2. **Anything signed in as the human:** their apps, browser sessions, keychain, Apple ID and personal accounts. By default, the human's credentials never go to the cloud.

A project thread hands a Mac step to the Mac through a Remote Control session, which the human approves once per folder. That session's subagents run on the Mac too. The night run is started by launchd on the Mac (night/README.md).

## Credentials

| Kind | Where it lives |
|---|---|
| The human's own sign-ins: Apple ID, App Store Connect login, email, banking, personal apps | The Mac only, and never in a repo, prompt or log |
| Signing certificates and provisioning | The Mac's keychain, or Xcode Cloud (which Apple manages) |
| Service connections the cloud needs, such as GitHub, Sentry or calendar | Claude connectors, which use sign-in tokens that can be revoked. The human never pastes a password |
| API keys a cloud job truly needs | Only if the human decides so: the narrowest role, an expiry date, listed with the other secrets (skills/release-and-operate, "Backups, restore and keys"). If in doubt, the job runs on the Mac |

## Keeping the Mac light

- **Official builds go to Xcode Cloud** (ENGINEERING.md), so the Mac mini isn't held up archiving.
- **Keep app logic in a plain Swift package that doesn't import SwiftUI or UIKit,** so its unit tests and linting run on Linux.
- **Simulators run in parallel, one per agent.** Each agent gets its own simulator, cloned with `xcrun simctl clone` and named after its task, so nothing is shared. The human's own simulator is reserved for the agent showing them work. The 2026-11-12 journal records what happened when two agents shared one.
- **Build once, run on many.** A build is the heavy part. Build the app once, then install the same app on every simulator that needs it in parallel (iPhone, iPhone Duo folded and unfolded, a small screen).
- **Cap it by the machine, not by habit.** Watch CPU, memory and disk. Start with two builds and about four simulators running at once on a Mac mini, then adjust from the night's timings.
