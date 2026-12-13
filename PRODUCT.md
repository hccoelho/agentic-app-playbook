# Product development standards

Use these questions in the existing brief, pull request, night report and weekly report. [FLOW.md](FLOW.md) sets the timing. Reuse evidence while it still applies. An icon adjustment can cite the approved design and show the result. A new sync engine needs evidence for conflicts, interrupted writes and recovery. Explain any material omission. No separate meetings or eight new approvals.

## What must be true at each phase?

| Phase and lead | Evidence needed to move on |
|---|---|
| 1. Discovery · Chief of staff with product analyst | Name the user, the problem, existing alternatives and why this approach helps. Agree on scope, exclusions, constraints (technical, commercial and regulatory), a measurable outcome, when to evaluate it and what result would change the decision. The human sets direction. |
| 2. Design · Design lead | Walk the complete journey, including entry, exit, empty, loading, error, offline and recovery states where relevant. Check feasibility, accessibility, device sizes and the product's design language. Resolve meaningful product choices with the human so the builder can implement without guessing. |
| 3. Technical foundation · Principal engineer | Identify component owners, dependency choices, data lifecycle through deletion, privacy, security, failure modes and recovery. Set performance and operating cost budgets. Plan tests, monitoring and analytics. Prove risky assumptions with a small experiment before committing to the approach. Explain material trade-offs. |
| 4. Implementation · Builder | Follow the agreed architecture, reuse existing capabilities and remove superseded paths when safe. Avoid speculative abstractions. Handle failures visibly, keep secrets and fabricated production values out, add relevant logs, analytics and automated tests for changed behaviour. Record any debt with its impact, owner and review date. Demonstrate the outcome end to end. |
| 5. Verification · Independent checker and reviewer | Compare with the approved experience. Run regression, performance, security, data integrity and affected-flow checks. Exercise relevant installs, upgrades, interruptions, failures and recovery. Prove hardware-dependent behaviour on real devices. Assess outstanding uncertainty explicitly. |
| 6. Release · Chief of staff | Trace the artifact to the verified source and build settings. Prove compatibility with older clients or a controlled migration. Check monitoring, rehearsed mitigation or rollback, accurate notes and disclosures, release authority and absence of critical defects. Confirm availability to the intended audience. |
| 7. Operation · Chief of staff with principal engineer | While live, monitor crashes, errors, performance, costs, adoption and outcomes. Triage feedback, maintain dependencies and security, and test restoration where applicable. Review incidents and assign preventive work. Revisit architecture and debt regularly. |
| 8. Evaluation · Product analyst with the human | Compare results with the original target, user friction and maintenance and operating costs. Recommend continuing, improving, simplifying or retiring. The human decides investment. Schedule removal of failed experiments, stale flags and obsolete infrastructure under the usual approvals. |

## Proof of delivery

For each material claim record the scope (build, environment and scenario), evidence and one status. Keep the release decision separate from confidence in the evidence.

- **Verified** means the stated result was observed or measured. Link the capture, test result or record.
- **Inferred** means evidence supports an explanation but the target condition remains untested. Identify the missing observation.
- **Unknown** means evidence is missing or conflicting. State the risk and the next check.

Give unresolved risks an owner and a next action. An unmet required check blocks release. A persuasive explanation or a deadline cannot turn it green.

| Claim | Evidence that closes it |
|---|---|
| A first-launch crash is fixed | A clean install reaches the intended screen under the original conditions. A warm launch on a device with cached resources leaves the fix inferred. |
| Internal build delivered | The intended tester group can access the identified build. An upload receipt proves only upload. |
| Store metadata saved | Read the fields back from the intended version and locale. Public visibility requires a separate observation. |
| Icon delivered | Inspect the source in its editor and the installed result. |
| Sharing works | Observe the recipient opening the expected content with its behaviour intact. |

## Engineering health

The principal engineer maintains a small table in the app's architecture docs. For each applicable area name the owner, threshold or pass condition, verification method, frequency and evidence location. Automate repeatable checks. Use the app's actual constraints to set numbers.

| Area | Example measure or check |
|---|---|
| Architecture and maintainability | Dependency boundaries, duplicate paths, complexity trends, obsolete code, overdue debt and unsupported dependencies |
| Reliability and recovery | Crash rate, clean install and upgrade, offline recovery, timed restore and rollback drills |
| Data integrity | Reconcile counts and invariants after migration, retries and conflicting writes |
| Security and privacy | Denied access across accounts, secret scanning, deletion and disclosure checks |
| Performance and scale | Launch, responsiveness, memory, energy and cost at representative load, then the first bottleneck at ten times current demand |
| Observability | A controlled failure reaches the right responder and can be diagnosed without sensitive logs |

Review the daily changes against these standards. Weekly, look across changes for drift, duplicated implementations, fragile dependencies and accumulating debt. Monthly, ask what architecture you would choose today and where growth breaks it. Use a model or an isolated load test within approved spending limits. Assign fixes in the existing backlog.

Include a compact table in the weekly report with area, measured result against target, evidence status, trend and action owner. Lead with decisions needed, then significant risks and work already planned. Link the evidence. For example, “Recovery — restore took 14 minutes against a 10-minute target, verified, slower than last week. Storage lead to retest Friday. No human decision needed.”
