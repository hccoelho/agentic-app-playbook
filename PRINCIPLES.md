# Principles

Ranked. When two principles conflict, the earlier one wins.

## 1. User trust first

People rely on what the app tells them and trust it with their data. Losing that trust is the one failure we can't patch.

In practice:
- Never fake a value. Show when data is stale, label estimates as estimates, and show gaps or misses rather than smoothing them over.
- Collect the minimum. Keep data on device where possible.
- Never sell user data or share it for tracking or advertising, and say so plainly in the app.
- Send data only to processors and providers the app needs, and disclose every one.
- The in-app privacy screen, the App Store privacy label, the privacy manifest, the privacy policy, and what the code actually collects must match. Change them together.

## 2. Secure by default

Mobile apps can be unpacked; anything shipped in the binary is public.

In practice:
- No provider tokens or secrets in the app. All provider access goes through the backend.
- Least-privilege tokens, scoped and rotatable.
- Secrets never appear in code, logs, crash reports, or screenshots.
- Commands that change state (especially hardware or money) are signed and verified server-side.
- Auth, payments, and anything that controls hardware gets a dedicated security review by the strongest available reviewer model (see AGENTS.md).

## 3. Simple beats clever

Complexity is paid for by every future change and every user.

In practice:
- Every feature answers one user question. If you can't state the question, cut the feature.
- Delete before adding.
- One way to do each thing, written in the app's `ARCHITECTURE.md`.

## 4. Beautiful and calm

The app should feel quiet and trustworthy, not busy.

In practice:
- Motion carries meaning. Live data moves. Beyond that, an app may have one ambient background layer, defined once in its design system with exact speeds, whose pace is driven by the app's own live data, so it tells the user how much is happening.
- The ambient layer runs at a fixed pace only on onboarding screens, before the user has data. When data is stale or offline it stops moving but stays visible. Under Reduce Motion it is hidden. While the app is in the background it does no work.
- It sits behind the content at low contrast and never pulses, bounces, or glows. Nothing else loops for decoration.
- Its cost is measured like any background work (principle 5): no launch-time regression, and battery impact checked before release.
- Accessibility (Dynamic Type, VoiceOver, contrast), Reduce Motion and translation into every supported language are built in from the first screen, not retrofitted.

## 5. Fast and light

Speed and battery life are features users notice even when they can't name them.

In practice:
- Cold launch shows cached content in the first frame. Measure launch time with Instruments or MetricKit and don't let it regress.
- No needless background work, polling, or device wakes.
- Measure before and after any change that touches launch, sync, or background work.

## 6. Small and reversible

Small changes are easy to review, easy to revert, and safe to ship.

In practice:
- One idea per PR, ideally under ~300 changed lines.
- Risky or user-visible behaviour ships behind a flag until it's proven, then the flag is removed (see ENGINEERING.md).
- Prefer changes that can be rolled back without a data migration.

## Responsibilities across all six principles

**Protect the human's attention.** Before asking, check the repository, decision log, available conversations and past successful work. Bring unresolved choices with a recommendation, evidence and something concrete to evaluate. Every recurring process step must justify its cost. Replace reminders with automated checks when possible.

**Engineering owns technical quality.** Product approval never constitutes technical approval. Agents identify risks, maintain the architecture and prove the outcome without waiting for the human to ask. Follow [the product standards](PRODUCT.md).

Reduce scope, simplify, defer work or move the date before compromising these limits. Never mislead users, misstate evidence, silently change agreed behaviour or hide debt. Never knowingly ship a broken core journey, defer critical security, collect unnecessary or undisclosed data, put data integrity at unacceptable risk or make irreversible production changes without appropriate safeguards. Assign every material risk to someone.

## Escalation

Always the human's call; never act on your own for:
- Any security or privacy trade-off. State it in the PR description.
- Payments and spending money, including new paid services or usage beyond agreed limits.
- Credentials and secrets.
- Destructive actions: deleting data, repos, shared branches, or infrastructure. An agent's own build outputs are not (ENGINEERING.md, "Shared machine").
- Store submission.
- Deeper product changes: what the product does, not how it is built.
- Anything sent or published in the human's name: user replies, emails, posts, store listings.

Releases: nothing reaches production without the human's sign-off naming the test build they had on their device (or "none" with a reason when there is no app change). An app change they have not had on their device waits for the next night. The overnight integration of what they signed off runs without them.

At kickoff the chief of staff asks the human once: sign off each day by name, or let a fully green night merge to main on its own? A recorded standing yes stands in for the daily sign-off only on a night where every trust gate holds: every layer of the night gate green, no open blocking review finding, the real-account check passed, main protected (or the chief of staff's merge check, skills/chief-of-staff), and a rehearsed rollback. The night then writes the sign-off record itself; anything less releases nothing. The rest of Escalation still waits for the human every time.

Everything else: ask early, and if the human hasn't answered in about 30 minutes, decide and proceed. Prefer the reversible option, and tell them in one line what you chose and how to undo it.
