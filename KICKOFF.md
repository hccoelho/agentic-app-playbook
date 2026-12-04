# Kickoff: starting a new app

A new app starts from the human's hypothesis. The kickoff spends its effort on alignment (do the human and the chief of staff mean the same thing?) and gives both a quick shared picture. Detail comes later, one flow at a time, just before each flow is built. Target: about an hour and a half of the human's time, in two or three sittings (the first real run took 35 minutes for six questions).

```mermaid
flowchart LR
    A["1. Alignment<br/>intent, the moment,<br/>foundation bets"] --> B["2. Sketch<br/>references, direction,<br/>key flow happy path"]
    B --> C["3. Foundation<br/>repo, stack, guards"]
    C --> D["4. Runway<br/>READY work"]
    D --> E["Daily flow, per flow:<br/>flow spec, build,<br/>verify, phone"]
```

| Phase | Human | Chief of staff | Leaves behind | Gate | Skill |
|---|---|---|---|---|---|
| 1. Alignment | States the hypothesis, answers six to eight questions, challenges | Restates, asks only the gaps, challenges, records foundation bets, and asks whether a fully green night may merge without the daily sign-off (PRINCIPLES.md, "Releases") | `docs/INTENT.md` | Explicit yes to the intent | [understand](skills/understand/SKILL.md) |
| 2. Sketch | Names apps they like, picks a direction, taps through the sketch | Reads the references, composes directions, sketches the key flow | The direction at the top of `docs/PROTOTYPE.md`, the sketch | Human picks a direction; sketch matches their picture | [sketch](skills/sketch/SKILL.md) |
| 3. Foundation | Creates accounts and keys | Sets up the monorepo, stack, environments, guards, CI, status page, and the project's standing instructions (skills/chief-of-staff, "Holding agents to the playbook") | The repo, `ARCHITECTURE.md`, the status page | Fresh clone builds, opens a state by id; CI green; status page live | [app-foundation](skills/app-foundation/SKILL.md) |
| 4. Runway | Approves the order | Splits the first flows into READY items | The board | Human approves | [chief-of-staff](skills/chief-of-staff/SKILL.md) |
| Per flow, in the daily flow | Taps through the flow, its logic and data, says yes | States with ids, logic and data with bets, approval date | A section of `docs/PROTOTYPE.md` | Explicit yes to the flow | [flow-spec](skills/flow-spec/SKILL.md) |

Every phase now has a skill; none has yet been run end to end on a real app.

## Phase 1: Alignment

Before anyone designs or builds, the human and the chief of staff must mean the same thing. Alignment runs both ways: the agent challenges the human's assumptions, and the human strikes the agent's. Decisions that shape the foundation (who shares an account, data volume and retention, outside services and their limits, environments, offline, notifications, money) are captured now as bets, because they are expensive to discover late.

```mermaid
flowchart TD
    H["Human states the problem and hypothesis,<br/>however rough"] --> R["Chief of staff restates it in one sentence,<br/>and what is missing"]
    R --> Q["One question about a gap, with the agent's guess"]
    Q --> A["Human answers"]
    A --> C{"Answer rests on<br/>an untested belief?"}
    C -- yes --> CH["Agent challenges, in one line"]
    CH --> U
    C -- no --> U["Agent updates its read"]
    U --> T{"Human marks the agent's three<br/>predicted answers: all right?"}
    T -- no --> Q
    T -- yes --> S["Restate: outcome, person, moment, success,<br/>constraints, features, not doing, bets"]
    S --> O{"Human: explicit yes?"}
    O -- "strikes an assumption<br/>or corrects a line" --> S
    O -- "unclear: 'sounds good'" --> S
    O -- yes --> I["INTENT.md saved"]
    I --> N["Phase 2: Sketch"]
```

The skill is [skills/understand](skills/understand/SKILL.md); its checklist of questions is in [references/questions.md](skills/understand/references/questions.md).

## Phase 2: Sketch

A quick shared picture, not a spec. Humans rarely describe a design but can name apps they like, so the sketch starts from references and ends with the key flow's happy path, clickable, in the chosen direction.

```mermaid
flowchart TD
    I["INTENT.md, confirmed"] --> R{"Human names apps they like?"}
    R -- yes --> L["Human: what they like and dislike in each"]
    R -- no --> P["Agent proposes 3-4 references<br/>suited to the moment"]
    P --> L
    L --> D["Agent composes 2-3 directions,<br/>each the key screen beside its references"]
    D --> K["Human picks a direction"]
    K --> S["Agent sketches the key flow's happy path,<br/>clickable"]
    S --> T{"Human: matches the app<br/>in their head?"}
    T -- corrections --> S
    T -- yes --> E["Direction saved at the top<br/>of PROTOTYPE.md"]
    E --> N["Phase 3: Foundation"]
```

The skill is [skills/sketch](skills/sketch/SKILL.md); the defaults for anything the direction doesn't settle are in [references/menu.md](skills/sketch/references/menu.md).

## Per flow, during development

Each flow is specified in detail just before it is built, in the daily flow's plan step. The spec is what builders build to and checkers verify against; validation gets stricter as the app nears production.

```mermaid
flowchart TD
    F["Next flow on the runway"] --> S["Agent: states that look different, an id for each,<br/>logic and data in plain words, numbers as bets"]
    S --> W["Human taps through the flow,<br/>comments on screens and logic"]
    W --> Y{"Human: explicit yes?"}
    Y -- comments --> S
    Y -- yes --> P["PROTOTYPE.md: flow section, Design approved date"]
    P --> B["Build"]
    B --> V["Night check: each changed state captured by id,<br/>compared with the spec, logic tests seen failing<br/>(verify-states)"]
    V --> D["Human on the phone<br/>(defined with the validation phase)"]
```

The skill is [skills/flow-spec](skills/flow-spec/SKILL.md).

## Phase 3: Foundation

Agents set up the repo while the human does the few things only they can: accounts, keys, anything that costs money. Only the folders and services the intent needs are created.

```mermaid
flowchart TD
    I["INTENT.md bets, the direction"] --> P{"Human has a saved<br/>stack profile?"}
    P -- yes --> U["Use it; ask only what<br/>the bets need beyond it"]
    P -- no --> Q["Propose defaults; at most four questions,<br/>each with its default"]
    Q --> SV["Save the profile for the next app"]
    U --> O
    SV --> O["Human's checklist: Apple IDs, App Store Connect,<br/>keys, paid services with monthly cost"]
    U --> R
    SV --> R["Agents: private monorepo, only needed folders,<br/>ARCHITECTURE.md, environments, guards, CI,<br/>open any state by its id, human's real account,<br/>status page"]
    R --> G{"Fresh clone builds, opens a state by id,<br/>CI green, status page live?"}
    O --> G
    G -- no --> R
    G -- yes --> N["Phase 4: Runway"]
```

The skill is [skills/app-foundation](skills/app-foundation/SKILL.md).
