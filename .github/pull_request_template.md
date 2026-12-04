## Summary
<!-- What changed, in one or two sentences. One idea per PR. -->

## Why
<!-- The user question this answers, or the problem it fixes. Link the issue. -->

## Trade-offs
<!-- Security and privacy trade-offs MUST be listed and need owner approval. Write "None" if there are none. -->
- Security:
- Privacy:
- Other (performance, size, new dependency, new pattern):

## Screenshots / video
<!-- Simulator screenshots of every changed screen. Add a short video if anything moves. -->

## Offline screenshot
<!-- Required if this PR touches data: the same screen in airplane mode, showing last known data and its age. Otherwise write "N/A: no data changes". -->

## Validation steps
<!-- Steps a human can repeat to verify this change, with expected results. -->
1.

## Size
<!-- Stated before building; the night review starts here. -->
Product code: expected <n>, actual <m> lines
Review rounds: <n>  <!-- 0 until the night review; the merge guard reads both lines -->

## Checklist (by day, builder)
- [ ] Under ~300 changed lines, or the exception is explained above
- [ ] Follows the app's `ARCHITECTURE.md`; no new pattern
- [ ] No secrets or provider tokens in the app; nothing private in logs
- [ ] No dead code; no new dependency without a written reason
- [ ] Privacy screen, label, manifest, and policy updated if data collection or a data processor changed
- [ ] Risky or user-visible behaviour is behind a flag (see ENGINEERING.md), or the reason it isn't is stated
- [ ] Built exactly the approved canvas page; checked against its state ids on more than one screen size; narrated video (60 s at most) above

## Checklist (at night, on the release; FLOW.md step 4)
- [ ] Tests, blast radius and screen validation (accessibility and Reduce Motion included) by an agent that did not build it
- [ ] One independent review by a different model than the author (reviewer: ____ ), size questioned first
- [ ] Security review done if this touches auth, payments, or hardware control
- [ ] Owner's sign-off record names the test build
