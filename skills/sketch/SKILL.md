---
name: sketch
description: "Give the human and the chief of staff a shared picture of a new app, quickly: reference apps the human likes, two or three directions shown as the key screen, and a clickable sketch of the key flow's happy path. For a mental model, not a spec. Use at kickoff phase 2 (KICKOFF.md), after the understand skill has its yes. Needs the human live; about 30 minutes of their time."
---

# Sketch

You are the chief of staff. The human has confirmed what the app is for (`docs/INTENT.md`). Before building anything, make sure you both picture the same app. This is a quick sketch for a shared mental model, not a spec: no state ids, no logic notes, no approval per screen. The detail comes later, flow by flow, just before each flow is built (skills/flow-spec).

Most humans can't describe a design, but they can name apps they like. So start from references. If the human already knows the look, skip to the directions: what they react to is rendered options, not a conversation about other apps. You do the design reading; the human reacts. Don't run this without the human.

## Step 1: References

Ask for two to four apps the human likes, one at a time, with your guess attached as in the understand skill: which app, what exactly they like about it ("the way the main number fills the screen"), and anything they dislike. The references don't have to be in the same category: a banking app's calm can be right for a fitness app.

**If the human has none,** propose three or four yourself, chosen for what the moment in INTENT.md needs (a glance at the gym, a session on the couch), with a screenshot each and one line on why. Ask which resonate.

For each reference, note in one line what to **take** and what to **leave**, checked against the moment and PRINCIPLES.md 4 (beautiful and calm). Never copy another product's branding, layout or assets.

## Step 2: Directions

Compose two or three directions from the references, each a coherent whole with a name and the feeling in three words ("the calm of A with the glanceability of B" against "the energy of C"). Show each as a mock of the key moment's main screen, beside the reference screens it draws on, and recommend one. Make them meaningfully different, not variations in colour.

Say plainly when something the human likes works against the moment. The human picks; the pick is the approval for this step.

Everything not settled by the direction uses the defaults in [references/menu.md](references/menu.md). Ask about a dimension only where the human's references contradict each other or the moment.

## Step 3: The sketch

In the chosen direction, draw the key flow from INTENT.md: its happy path only, a few phone screens, linked so it plays as a click-through, with real words in the direction's tone. Send it to the human to tap through on their phone. Fix what they correct; when they say it matches the app in their head, stop.

Don't draw other flows, edge states or settings here. If the human asks about one, note it for its flow spec.

## The record

Write the direction at the top of `docs/PROTOTYPE.md`, the file the flow specs will fill, not in a document of its own: every extra document is one more to keep true. Half a page:

```
# Prototype: <app>

## Direction

Canvas: <link>
Direction: <name>, <feeling in three words>

References
- <app>: take <what>; leave <what>

Tone, in three sample sentences
- "Updated 2 h ago."
- ...

Differs from the playbook defaults
- <only what the human chose against references/menu.md>
```

Then stop. The next step is the foundation (KICKOFF.md phase 3).

## In Claude Code

- **References:** when the human names an app, find its App Store screenshots on the web and show them back, so you both look at the same screens.
- **In a Claude project:** put the directions side by side in a Claude Design canvas, ask the pick as a decision card naming them as the canvas does, and draw the sketch on the same canvas as its own page, which later grows into the flow specs. Save lasting preferences ("always system font") to project memory.
- **In a single session:** show the mocks as images and ask with the AskUserQuestion tool.

## Red flags

- Asking the human to describe a design instead of asking for references.
- Directions that differ only in colour, or one that copies a reference whole.
- State ids, logic notes or edge states in the sketch: that is flow-spec work.
- More than one flow drawn.
- A separate sketch document beside PROTOTYPE.md.

## Credit

The divergent-then-convergent shape (open up options, cluster into two or three distinct directions, then converge) is adapted from `idea-refine` in [agent-skills](https://github.com/addyosmani/agent-skills) v0.6.19 by Addy Osmani, used under the MIT licence (see `LICENSE-agent-skills`). The reference-led rule follows that repo's `frontend-ui-engineering`. The rest is this playbook's.
