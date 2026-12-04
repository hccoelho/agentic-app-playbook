# Feedback loop

A daily routine turns user signals into a short digest for the human and draft fixes from agents. Nothing reaches a user without human approval.

## Sources
- TestFlight feedback (screenshots and comments, including any diagnostic IDs), plus log bundles testers shared from the diagnostics screen.
- Crash reports (Xcode Organizer / App Store Connect, plus any crash tool the app uses).
- The support inbox named in the personal config.
- App Store ratings and written reviews, from every storefront, read through the App Store Connect API (customer reviews), with ratings tracked over time.

## Daily routine
1. **Collect** everything new since the last digest from each source.
2. **Scrub** personal data before it enters any agent prompt or shared tool.
3. **Cluster** items by underlying issue, not by source. Count affected users and builds.
4. **Rank** clusters by principle: trust and privacy issues first, then security, crashes, then everything else.
5. **Digest:** send the human a short summary, one line per cluster, with severity, count, a sample, and a proposed action.
6. **Draft fixes:** for clusters the human approves, agents open small PRs following AGENTS.md.
7. **Draft replies:** agents may draft user replies. The human approves every reply before it is sent.
8. **Reviews:** every written review gets a drafted reply within a day, in the reviewer's language. See "Replying to reviews".

## Replying to reviews

A reply is public and in the human's name (PRINCIPLES.md, Escalation), so it reads like them, not like a support macro:

- **Personal:** answer what this person actually said, use the words they used for the problem, and thank them for something specific. No templates, no "We're sorry for any inconvenience".
- **Honest and useful:** if it's a bug, say it's known and what to try now; if it's fixed, name the version. Never promise a date or a feature without the human's sign-off. Never ask for a better rating.
- **Short:** three to five sentences, in the tone of the app (the sketch's tone samples).
- **Private stays private:** no account details, no diagnostics in public; point to the support inbox instead.
- **Closes the loop:** when a fix ships for something a review reported, draft an update to that reply ("Fixed in 1.4, thanks for flagging it").

The human approves replies in one batch in the morning summary, one tap each, editing any they want; approved replies are posted through the API. Every review is also a feedback item: it is clustered with the rest, and a theme in reviews (three or more on the same issue in a week, or any review about privacy, data loss or money) goes to the top of the digest and the board.

## Rules
- Missing a day is fine; silently dropping an item is not. Every item is either in a cluster or explicitly ignored with a reason.
- Never promise a fix date or feature in a reply without human sign-off.
- A problem seen twice becomes a test or an automated check (see `ci/README.md`).
- A privacy or security report goes to the human immediately, not the next digest.
