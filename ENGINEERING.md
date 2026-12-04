# Engineering

How we write code. PRINCIPLES.md explains why; this file says how.

## Code rules

- **PR size:** aim for under ~300 changed lines. Explain any exception in the PR.
- **One way to do things:** each app repo has an `ARCHITECTURE.md` listing the approved pattern for networking, state, persistence, navigation, and errors. Reviewers reject new patterns that aren't in it. To add one, change `ARCHITECTURE.md` in its own PR first.
- **No dead code:** no unused code, commented-out blocks, or "just in case" abstractions. CI flags unused code.
- **Naming:** names say what a thing is or does. Comments explain *why*, not *what*.
- **Feature flags:** every user-visible change ships behind a flag, off by default for everyone but the human, so the night can release what it verified and keep the rest dark. Tiny fixes, docs, tests, and refactors with no behaviour change don't need one; say so in the PR. Once the change is validated in production, remove the flag and the old path. This rule wins over FLOW.md's "replace means delete" for what reaches people: the old design lives on only as the flag's off side and goes with the flag; the new design never falls back to it.
- **Tests:** cover logic that maps, converts, or decides (provider mapping, staleness, pricing, permissions). Don't test the framework.

## From the first commit

By day the app is built to be shown; at night it is hardened. These make both possible, so every app has them from its first commit (skills/app-foundation):

- **Every screen state opens on demand:** a deep link (`<app>://state/<id>`) and a launch argument (`-state <id>`) for every state id in PROTOTYPE.md. Fixture states open only in debug and demo builds.
- **A demo mode that ships:** the release app has a "try with sample data" option, clearly labelled. It uses its own storage, never mixes with or sends real data, and doubles as the App Review demo. Every flow works in it.
- **Components, not copies:** a small design system in `apps/ios/Shared/DesignSystem/`: colour, type and spacing tokens, and the reusable pieces (buttons, cards, the empty, loading, offline and error states). Screens are built from them; a second version of a component is rejected like a second way of doing anything.
- **Logging and insight:** structured logging (below), crash and error reporting (Sentry), MetricKit for performance and hangs, and product events named by flow and state id. Analytics are privacy-first: no personal data in events, declared in the App Privacy labels, and any analytics provider is the human's call (Dependency policy).
- **Platform practice:** follow Apple's Human Interface Guidelines on iOS (and Material on Android when there is one) rather than inventing controls.
- **A frame-rate overlay (debug only):** a toggle that shows frames per second and hitches on screen, so captures and the human can see when scrolling or a transition drops frames. Never in a release build.
- **Every iPhone shape:** layouts adapt to size classes rather than fixed widths, so they work from the smallest iPhone to iPhone Duo, Apple's foldable, folded and unfolded (developer.apple.com/iphone-duo/prepare).

## Architecture

### Provider interface

Third-party data and device providers sit behind a backend interface.

- The backend translates each provider into **one internal format**. The app only ever reads that format.
- Adding or swapping a provider should change the backend only, unless it changes onboarding, permissions, privacy disclosures, or what the app promises users. Check each of those in the PR.
- Every value in the internal format carries its source, timestamp, and whether it is measured or estimated, so the app can be honest about it.

### The backend owns all tokens

- Provider credentials, API keys, and OAuth refresh tokens live only on the backend.
- The app holds just its own session credential, stored in the Keychain.
- Commands that change state are signed and verified on the backend before they reach a provider.

### Offline behaviour

- Show the last known data with its age ("Updated 2 h ago"). Never a blank screen or an endless spinner.
- Requests time out and fail into a clear, retryable state.
- Queued actions are visible to the user and either retried or explicitly abandoned, never silently dropped.
- Any PR that touches data includes an offline (airplane mode) screenshot.

## SwiftUI conventions

- Plain SwiftUI and Apple frameworks first; UIKit only where SwiftUI can't do the job, wrapped in one place.
- Views are small and stateless where possible. State and side effects live in observable models, not views.
- Swift concurrency (`async`/`await`, actors) for async work; no ad-hoc callback chains.
- Support Dynamic Type, VoiceOver labels, Dark Mode, and Reduce Motion in every screen.
- Every screen has previews for loading, empty, stale/offline, and error states.

## Localization

Translation is built in, like accessibility: a screen isn't done until it reads correctly in every supported language.

- Every user-visible string goes through the platform's localization system from its first commit: views, alerts, notifications, widgets and errors. No hard-coded copy.
- Product words (tier names, labels, statuses) are translated like any other string. Only the app's and the company's names stay as they are. Keeping any other word untranslated is the human's decision, recorded in the app's glossary.
- A PR that adds or changes a string updates, or explicitly reviews, that string in every supported language in the same PR.
- Numbers, currency, percentages and dates use the person's locale formatters, never string concatenation.
- Check layouts in the longest supported language and at the largest Dynamic Type size. Text may wrap or scroll, but never truncates meaning.

## Backend conventions

- Stateless request handlers; validate every input at the boundary.
- Least-privilege credentials per provider and environment; rotate on any suspected leak.
- Versioned API. The app tolerates unknown fields so the backend can ship first.
- Idempotent writes where clients may retry.

### Backend stack

One stack for every app backend, so code, tests and agents move between apps unchanged. An app that differs says why in its `ARCHITECTURE.md`.

- **Runtime:** Node 24 LTS (`engines`), ES modules (`"type": "module"`).
- **Language:** TypeScript, run by Node directly (type stripping, locally and in tests; no build step or `dist/` of our own, Vercel compiles `api/*.ts`). `tsconfig.json`: `module` and `moduleResolution` `nodenext`, `target` `es2023`, `types: ["node"]`, `strict`, `erasableSyntaxOnly` (no enums, namespaces or parameter properties), `verbatimModuleSyntax`, `noEmit`, `allowImportingTsExtensions` + `rewriteRelativeImportExtensions`. Relative imports name the `.ts` file.
- **Tests:** `node:test` on `.ts`. Test seams are explicit (a dependency passed in, or a small setter), never module-cache swapping. Database logic is tested against a real Postgres (PGlite with the real schema), not a mock.
- **CI:** `tsc` (no errors), `prettier --check .`, tests. All three run in the night check and block the release to production (FLOW.md).
- **Hosting:** Vercel. One function per entry point under `api/`; crons are separate entry points that check the cron secret first and fail closed.
- **Database:** Supabase Postgres, reached from the backend with `pg` and plain SQL over the pooled connection string, TLS verified against the provider's CA (never unverified). Schema changes are SQL migrations in the repo. The Data API (PostgREST) is not used by the backend: revoke public roles' access to its tables and enable RLS. Anything a public client must call (for example a sign-up function used by a website) is listed in `ARCHITECTURE.md` as an explicit exception.
- **Errors:** Sentry, pinned, initialised before anything else loads, with requests, headers, bodies and tokens scrubbed.
- **HTTP framework:** the app's choice (plain `node:http` router or one framework), recorded in `ARCHITECTURE.md`. Handlers stay thin; logic lives in plain modules.

Moving an existing backend onto this stack is a refactor: one step per PR (module system, then TypeScript, then data access), each proven behaviour-identical before merge (same responses for a fixed request set, same test names, and for type-only changes the same compiled output).

## Shared machine and CI budget

- **One Mac per human.** One heavy build at a time behind a machine build lock, at most two app builders. The lock is a wrapper every build and test command goes through, which says who holds it while you wait; never call the build tool around it, and stop a build by stopping the build tool, never the lock (for example `with-build-lock -- xcodebuild`). Fast incremental builds stay warm per worktree. Keep about 40 GB of disk free: that is the floor. Every run deletes what it created (simulators, worktrees, DerivedData, build products, old captures) when it ends; the night also clears DerivedData of merged or closed branches (skills/night-check, "Clean up after the night").
- **Own build outputs need no ask.** An agent deletes its own DerivedData, build products, worktrees and simulators it created by exact path, without asking: that is not a destructive action under Escalation. Otherwise the disk floor and "ask before deleting" deadlock at night. Anything it did not create still needs the human.
- **Xcode Cloud: about 25 free compute hours a month, shared by all apps.** Spend it only on the night's official archive and upload of the signed-off commit, about 15–20 min a night per app. Tests run on the Mac mini (a self-hosted runner). Read each run's duration through the App Store Connect API. Above 80% of the month's hours, switch the night archive to the Mac mini too. Never use Xcode Cloud for daytime builds.
- **Apple** TestFlight processing takes 10–20 min, and its servers time out sometimes. Release scripts retry reads; they never repeat an upload.
- **Test builds and the server.** A daytime test build needs its server half live, so the app's test server may change by day; production changes only at the night's merge to main.

## Logging and privacy scrubbing

- Use structured logging (`os.Logger` in the app) with levels and categories.
- Never log tokens, credentials, precise location, contact details, or raw user content. Mark dynamic values private by default.
- Before any log leaves the device (diagnostics bundle via share sheet or upload), run it through a scrubber that removes or hashes personal data. The scrubber has its own tests.
- Backend logs follow the same rules and have a defined retention period.

## Dependency policy

- Platform frameworks first.
- No new dependency without a written reason in the PR: what it does, why the platform can't, its maintenance status, licence, and size.
- No dependency that collects analytics or user data without the human's explicit approval (it's a privacy trade-off; see PRINCIPLES.md).
- A PR that adds or changes a processor, provider, or SDK that receives user data updates the privacy screen, privacy label, privacy manifest, and privacy policy in the same change or a linked PR.
- Pin versions and review updates like code.

### Dependency updates

Updates arrive as PRs from a **weekly Claude Code routine** (a cloud agent on a cron), not from Dependabot or Renovate. It needs no long-lived token and no runner of our own: each run is an isolated cloud session that opens PRs through the Claude GitHub app, and those PRs run normal CI.

- **Schedule:** weekly, off the top of the hour.
- **Scope:** npm for the backend and website, and the workflows' actions. Swift packages are updated by hand.
- **Batching:** one PR per area (backend, website, actions). Majors are listed in the PR body, not applied.
- **Release age:** security fixes (from `npm audit`) immediately; anything else only once the release is 14 days old.
- **Safety:** lockfiles regenerated with `--ignore-scripts`; the agent runs the area's typecheck, format check and tests before opening the PR, and never merges.
- **Dependabot:** keep its alerts; turn its update PRs off.
- **CI on the agent's PRs:** every PR on a persistent self-hosted runner installs with `npm ci --ignore-scripts` (no `npm install` fallback) and checks out with `persist-credentials: false`. A bad release then can't run code on the runner just because a PR exists.

