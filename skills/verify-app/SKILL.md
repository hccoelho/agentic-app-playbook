---
name: verify-app
description: "Create or maintain a project-local verification skill that launches an app, drives a feature the way a user does, and captures proof. Use when a repo has no scripted way to prove app behaviour, when asked to 'make a verify skill', or to audit an existing verification map against the app."
---

# Verify app

Every app needs a scripted way to prove a feature works: launch the real app, use the feature the way a user would, and capture evidence. This skill builds that as a project-local skill, `verify-<app>`, and keeps it honest as the app changes. Write the generated skill for the next agent, who will read it cold in the middle of a task.

Pick the mode: **create** when the repo has no verification skill, **maintain** when one exists. If several exist, ask which one.

## Create

### 1. Learn the repo, not the user

Answer these from the code. Ask the owner only what you can't observe.

- **Surface.** What does a user touch? iOS app, widget, watch app, web page, backend API, CLI. Pick the primary one and list the rest.
- **Build and run.** The repo's own documented command first (Makefile, scripts, README). For iOS: scheme, destination, `xcodebuild` flags, any config or secrets stub the build needs (stubs only, never real keys).
- **Drive.** Existing harnesses first: UI tests, launch arguments, debug deep links, curl-able endpoints. For iOS that usually means an XCUITest target driven by accessibility identifiers, plus `xcrun simctl` for install, launch, open URL, push, status bar, and screenshots.
- **State.** How to start from a known state: demo or seed data, launch arguments that reset storage, a sandbox account. Never a real user's data.
- **Observe.** What proof is possible: screenshots, screen recordings, the accessibility tree, logs, response bodies, stored values read back through a second view.
- **Isolate.** Can two runs work side by side? For iOS, use a dedicated simulator per run, created and deleted by the run. Never drive another agent's simulator, device, keychain, or account (AGENTS.md).

If the checkout doesn't build or start, fix that first or report exactly what fails. A skill written against a broken base teaches wrong steps.

### 2. Write the skill

Create `verify-<app>/SKILL.md` in the agent's project skill directory, with frontmatter (`name: verify-<app>` and a `description` naming the app, the surface, and when to use it). Fill every section from what step 1 found, with no placeholders left:

- **Launch.** The exact commands to build, install, and start the app for verification, and how to tell it's ready. Include teardown.
- **Doctor.** One read-only check that answers "is this instance worth driving?": right build, right simulator or port, app running, signed in to the sandbox account if needed. Run it first, and again whenever something looks off.
- **Drive.** The real recipe with this repo's identifiers and commands, not examples. Prefer stable handles (accessibility identifiers, deep links, route paths) over coordinates.
- **Evidence.** What to capture and where it goes. Proof standards:
  - Use the real user path, not internal setters or test-only shortcuts.
  - Capture the action and the resulting state, not only the final screen.
  - Check side effects through a second view (reopen the screen, relaunch the app, read the stored value).
  - Mock only where a production boundary already isolates an external system.
  - Meet the playbook's proof requirements (AGENTS.md): screenshots, a short video when anything moves, and an offline (airplane mode) screenshot when the feature touches data.
- **Cleanup.** Delete what this run created: its simulator, processes, scratch data. Never kill by process name. Cleanup never deletes the evidence, which survives in a location the skill names.
- **Helpers.** Any script the skill ships is executable and its exact invocation is in the skill body.

Never verify against production systems, real purchases (use the StoreKit sandbox or test config), real notifications to real users, or anything listed under Escalation in PRINCIPLES.md.

### 3. Seed the feature map

Create `verify-<app>/features/README.md` and one file per user-facing feature, starting with the top three to five. Follow [references/feature-map.md](references/feature-map.md). The map is the repo's verification source: a proof that drives one convenient entry point is incomplete when the map lists others.

### 4. Prove it before handing it over

Run the new skill end to end once: launch, doctor, drive one mapped feature, capture evidence, clean up. Then confirm the evidence still exists. Run cleanup after every failed attempt too. A verification skill that was never run is a draft.

### 5. Hand over

Report what the skill covers, what it can't reach and why, and the evidence from step 4. Suggest a maintenance cadence only if asked.

## Maintain

A feature map goes stale as soon as the app changes. The unit of rigour is the feature: cover every feature file from source and drive every feature live.

**Edit scope.** Only edit the verification skill's own folder. Never change product code here. A behaviour the map describes that the app no longer does is either map drift (fix the map) or a product regression (report it to the owner, keep it out of this change).

1. **Index.** Read the feature map README and list its files. Fix missing, extra, duplicate, or dead entries.
2. **Source pass.** For each feature file, read the code behind it, in parallel helpers where available. Each returns: what the feature does, its source entry points, likely drift with `file:line`, and one live recipe. Helpers never drive the app or edit files.
3. **Reconcile.** Merge recipes into as few app states as practical. Spot-check cited drift. Check recent changes for user-facing features missing from the map, and require a source path before calling one missing.
4. **Live pass.** Required even when the source looks clean. One coordinator does all driving, following the skill's own Launch section. Drive every mapped sub-feature through every listed entry point, or report the ones left uncovered and why. Throughout:
   - Run doctor before the first drive and after anything surprising. If doctor can't see the problem, reset or relaunch.
   - Evidence survives every cleanup, checked at its named location.
   - Nothing a drive started outlives it.
   - A feature that can't be reached is reported as unreachable with the missing prerequisite (account, entitlement, OS version, hardware) and the route tried.
5. **Triage.** Wrong or missing description: fix the map. Working behaviour the harness can't drive: fix the harness and drive it again before shipping. Broken app behaviour: report it to the owner.
6. **Outcome.** Say which:
   - **clean:** every feature covered, nothing to change, no PR.
   - **changed:** one small PR of proven corrections to the verification skill.
   - **blocked:** say exactly what stopped coverage.
