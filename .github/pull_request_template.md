<!--
Write the top four sections for the human, who often reads them on a phone.
Use plain words with no code, file or function names. Spell out acronyms.
Describe what a person using the app sees or gets.
Technical detail goes under "For reviewers", below.
-->

## Why
<!-- One to three sentences: the problem a person had, or what they asked for. Link the issue. -->

## How
<!-- One to three sentences: what is different now, in everyday words.
Say what someone will notice. If nothing visible changes, say so and say where it shows up later. -->

## Validation
<!-- Before and after screenshots of EVERY area the change touches, embedded so they show inline (not file paths).
Label each pair: commit, base branch, device, text size. Mark sample or fictional data as SAMPLE.
Add a large text size (AX5) row for any changed screen. Add a narrated video (60 s at most) if anything moves.
For a change with no screen (server, data), show the observable effect before and after instead:
the screen it feeds, a notification, or a response. Say plainly how you checked it. -->

| Area | Before | After |
|---|---|---|
|  |  |  |

**How I checked it:**
1.

## Risks
<!-- Plain words: what could go wrong for a person using the app, how likely it is, how we would notice, and how we would undo it.
List any security or privacy trade-off here; it needs the human's approval. Write "None found" only if you looked. -->
- What could go wrong:
- How we would notice:
- How we undo it:
- Security or privacy trade-off: None
- Other trade-offs (performance, size, new dependency, new pattern):

---

<details>
<summary>For reviewers (technical)</summary>

### What changed
<!-- Files, design, data, compatibility with older app versions and with production code that shares the same database. -->

### Offline
<!-- Required if this PR touches data: the same screen in airplane mode, showing last known data and its age. Otherwise write "N/A: no data changes". -->

### Tests
<!-- What ran, pass and fail counts. Separate Verified, Inferred and Unknown claims. Give each material gap or debt an owner and next check. -->

### Size
<!-- Stated before building; the night review starts here. -->
Product code: expected <n>, actual <m> lines
Review rounds: <n>  <!-- 0 until the night review; the merge guard reads both lines -->

### Checklist (by day, builder)
- [ ] Under ~300 changed lines, or the exception is explained above
- [ ] Follows the app's `ARCHITECTURE.md`; no new pattern
- [ ] No secrets or provider tokens in the app; nothing private in logs
- [ ] No dead code; no new dependency without a written reason
- [ ] Privacy screen, label, manifest, and policy updated if data collection or a data processor changed
- [ ] Risky or user-visible behaviour is behind a flag (see ENGINEERING.md), or the reason it isn't is stated
- [ ] Demonstrated the agreed result under FLOW.md step 2, including launch and relevant installation conditions for app builds

### Checklist (at night, on the release; FLOW.md step 4)
- [ ] Tests, blast radius and screen validation (accessibility and Reduce Motion included) by an agent that did not build it
- [ ] One independent review by a different model than the author (reviewer: ____ ), size questioned first
- [ ] Security review done if this touches auth, payments, or hardware control
- [ ] Final candidate matches the passing report, all technical blocks cleared and required sign-off recorded

</details>
