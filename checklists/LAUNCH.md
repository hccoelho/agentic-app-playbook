# Launch checklist

"Before the first outside tester": once, before the app reaches anyone but the human, then whenever what it collects changes. Apple review readiness, privacy parity, and TestFlight diagnostics: before every external TestFlight and App Store submission. External TestFlight submission: before each external TestFlight build. The rest: before the first public release and whenever it changes. App-specific values (support inbox, web page URL) come from the personal config; see `examples/`.

## Before the first outside tester
A hard gate for the Beta mode (skills/release-and-operate). The chief of staff prepares each item; legal choices are the human's (PRINCIPLES.md, Escalation).
- [ ] **Privacy policy and terms** are published at a stable URL and match what the app collects (Privacy parity below).
- [ ] **Deleting and exporting data:** a person can delete their account and data in the app, and ask for a copy of it; both are handled within 30 days, and how is written in `docs/DEV-FLOW.md`. Deletion reaches backups and processors within their retention.
- [ ] **Where people live:** the human has decided which regions the app is offered in, and the policy covers their rules (for example GDPR in the EU and UK, CCPA in California): the legal basis for what is collected, the processors, and data retention.
- [ ] **Age rating** answered in App Store Connect, and whether the app is meant for children; if it might be, the human decides before anything else.
- [ ] **Backups:** a restore has been rehearsed (skills/release-and-operate, "Backups, restore and keys").

## Apple review readiness
- [ ] The strongest available model has checked the build against the current [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) and [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/). Findings are fixed or written up for the human.
- [ ] App Review notes explain any login, hardware, or account the reviewer needs, and point to demo mode or a demo account; for hardware-dependent features, include a demo video.
- [ ] Every permission prompt has a clear purpose string and is requested only when needed.
- [ ] If users can create an account, they can delete it in the app (guideline 5.1.1(v)).

## External TestFlight submission
Complete before inviting external testers; the build goes through Beta App Review first. Text shown to testers is published in the human's name, so the human approves it.
- [ ] **Beta app description** (what the app does) and per-build **What to Test**. The chief of staff drafts; human approves.
- [ ] **Feedback email:** the support inbox from the personal config. **Privacy policy URL:** the policy checked under Privacy parity. Human verifies both.
- [ ] **Beta App Review information:** contact details and review notes covering any login, hardware, or account the reviewer needs (as for App Review above). The chief of staff checks; human approves.
- [ ] **Demo credentials:** a demo account verified to sign in on the submitted build, or a note that demo mode needs none. Entered only in App Store Connect, never in a repo, PR, or log. The chief of staff tests; human provides.
- [ ] **Export compliance:** `ITSAppUsesNonExemptEncryption` set in Info.plist and the encryption answers match what the app and its dependencies actually use; supply documentation if non-exempt encryption is used. The chief of staff reviews; human decides (it's a legal declaration).

## Privacy parity
- [ ] The in-app privacy screen is plain language and states what is collected, why, which processors and providers receive it, and that user data is never sold, and never shared for tracking or advertising.
- [ ] The App Store privacy label and the privacy policy match the privacy screen.
- [ ] All of these match what the code and every dependency actually collect (check network calls and SDKs, not just intent).
- [ ] The privacy manifest is present and accurate.

## Languages
- [ ] Every screen checked in each supported language, including alerts, notifications and widgets: nothing truncated or overlapping, and nothing untranslated except the names and glossary terms ENGINEERING.md allows.

## Web page (30 seconds)
- [ ] One page per app that a visitor understands in 30 seconds: what it does, a short video, the privacy promise, and a download or TestFlight link.
- [ ] Support contact and privacy policy links work.

## Demo mode
- [ ] Sample data lets anyone try the app with no account, hardware, or payment.
- [ ] Demo data is clearly labelled as sample data and never mixed with real data.

## Paywall
- [ ] The free trial is offered only after the user has seen real value, not on first launch.
- [ ] Price, trial length, and renewal terms are clear before purchase; restore purchases works.
- [ ] Paid plans go live only after TestFlight feedback has been reviewed by the human.

## TestFlight diagnostics
- [ ] A hidden diagnostics screen shows recent logs and connection state.
- [ ] One tap shares a scrubbed log bundle (share sheet or upload) and shows a short diagnostic ID testers paste into their TestFlight feedback comment.
- [ ] Logs are scrubbed of private data before leaving the device (see ENGINEERING.md).
- [ ] One gate decides whether diagnostics are on: `DEBUG` build flag, or a runtime check that the App Store environment is sandbox (e.g. a StoreKit `AppTransaction` that verifies and reports `.sandbox`), since TestFlight and the App Store ship the same binary. Anything else (production, unverified, error, or no answer) means off. Run the check lazily from the hidden entry point, never on the launch path, and cache the result.
- [ ] Don't gate on the receipt path (`sandboxReceipt`); `appStoreReceiptURL` is deprecated. For the TestFlight check, read the environment from StoreKit's verified `AppTransaction` instead.
- [ ] The diagnostics entry point, screen, share, and upload all check that gate. An automated test proves that when the gate reports App Store (production) or fails, diagnostics can't be opened and nothing is shared or uploaded.

## Support
- [ ] The support inbox from the personal config is shown in the app and on the web page; the App Store Connect Support URL points to that page.
- [ ] The inbox is wired into the daily feedback digest (see FEEDBACK-LOOP.md).

## Sign-off
- [ ] Human approves the release.
