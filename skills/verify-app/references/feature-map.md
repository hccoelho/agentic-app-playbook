# Feature map format

The feature map lives in `verify-<app>/features/`: a README index plus one file per user-facing feature. It describes what a user does and what proves it worked, never how the code is built.

## The README

- **Baseline.** How to reach a known starting state: the build, a fresh simulator, the launch arguments or seed data, the sandbox account.
- **Conventions.** Start every recipe from the baseline. Prefer accessibility identifiers and deep links. Restore seeded data after a change.
- **Proof.** Capture the action and the resulting state. UI proof is a screenshot with the app identifiable, plus the accessibility tree where useful. A change that stores data is proven by reading it back from a second view. Record the feature and entry point with every artifact. Never report a skipped entry point as verified through a different one.
- **Features.** One line per feature file.

## A feature file

An H1 title and one paragraph on the user-visible behaviour, then exactly these four sections in order:

1. `Sub-features`: short IDs, one line each.
2. `How to get to it (user POV)`: every entry point (tab, button, deep link, widget, notification, share sheet).
3. `Driving it with <harness>`: starts with `Preconditions:`, then labelled steps pairing each user action with the exact command or identifier and the observable result.
4. `Gotchas`: traps that waste or invalidate a run.

## Example

```markdown
# Add a statement

A user imports a statement from Files and sees its holdings added to their total.

## Sub-features

- `import-file` adds holdings from a PDF chosen in Files.
- `import-reject` explains an unsupported file and saves nothing.

## How to get to it (user POV)

- Tap `+` on the home screen, then `Upload a document`.
- Share a PDF to the app from Files.

## Driving it with XCUITest

Preconditions:

- Fresh simulator, app launched with `-resetData -demoOff`.
- Fixtures `fixtures/statement-sample.pdf` and `fixtures/not-a-statement.png` copied into the simulator's Files.

- **Open import.** Tap `+`. Identifier `home.addButton`. The sheet `addSource.sheet` appears.
- **Choose file.** Tap `addSource.upload`, pick `statement-sample.pdf`. A review screen lists three holdings.
- **Save.** Tap `review.save`. The home total increases by the sample's total.
- **Read back.** Relaunch the app. The total and the three holdings are still there.
- **Proof.** Screenshot before, review, and after relaunch into `artifacts/import-file/`.
- **Share sheet entry.** From Files, share `statement-sample.pdf` to the app. The same review screen opens. Save and read back as above. Proof into `artifacts/import-share/`.
- **Reject a file.** Choose `fixtures/not-a-statement.png` from the upload sheet. The message `importError.unsupported` appears and the home total is unchanged after relaunch. Repeat by sharing the same file from Files. Proof into `artifacts/import-reject/`.

## Gotchas

- Files shows an empty picker until the fixture is copied; copy before launching.
- A success toast alone is not proof. Relaunch and read the total.
```
