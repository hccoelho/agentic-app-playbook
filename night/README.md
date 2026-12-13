# Running the night

What starts the night check (skills/night-check) on the human's Mac, unattended. A template: prove it on the first app before relying on it. The same goes for every later fix to the launcher or a gate script: try it (a dry run by day, or one stage run by hand) and see it pass before a night depends on it.

## The launcher

`run-night.sh` runs one `claude -p` call per stage, in the app repo, after about 11 PM:

1. **Check:** the night gate, writing `docs/nights/<date>.md` and a JSON verdict (`--json-schema`), so the release decision reads data, not prose.
2. **Integrate:** only if the verdict says so and the human's sign-off exists; the release guard (guards/) still checks every merge. Follow [FLOW.md step 4](../FLOW.md) for holds. Never remove changes during integration. A different candidate requires a new check and applicable sign-off. This template supports whole releases only. A failed check command, incomplete verdict, empty release list or any held item skips integration. A nonempty list still requires the release guard and sign-off.
3. **Token table:** `costs.json` with each stage's cost, turns and token usage, from the `-p` results.
4. **Weekly, on Sundays:** a prompt audit (`/doctor prompt-audit`) of the app's instruction files, for the retro.
5. **Retro and debrief:** the morning debrief and the retro's proposals (skills/chief-of-staff).

Every call uses:

- `--permission-mode auto --permission-prompts none`: nothing waits for an answer at 3 AM; anything that would ask is refused and listed in the result's `permission_denials`.
- `--max-budget-usd`: a spending fuse per stage, from `NIGHT_BUDGET_USD`.
- `--model` with a full model id, not an alias, so the night doesn't change model silently.
- Never `--bare`: it switches off hooks (the guard), CLAUDE.md and skills.

Sign-in: a token from `claude setup-token` in `CLAUDE_CODE_OAUTH_TOKEN`, stored in the login keychain and read by the script, so the night works with the screen locked. It lasts a year: put the renewal in the human's calendar. It can't start Remote Control sessions, which the night doesn't need.

## The night's result

The Mac mini is a single point of failure: asleep, off, out of disk, offline or signed out, the night quietly doesn't run. Nothing polls it (human, 2026-12-04); the night writes its result and the morning debrief reads it once:

- **The launcher** writes `started`, then `finished` (or `low-disk`, when free space is under `NIGHT_MIN_FREE_GB`), as small files on the app repo's `night-status` branch on GitHub. Create that branch once, empty, at foundation; it is never merged.
- **The morning debrief** at about 7 AM the human's time (skills/chief-of-staff, "The morning debrief") reads that branch first, from a cloud scheduled task that only reads GitHub, so it works when the Mac is down. No `started`: the Mac didn't start the night (asleep, off, launchd job not loaded). `started` but no `finished`: it crashed, ran out of time or lost its sign-in (the logs in `~/Library/Logs/night/<date>/` say which). Either way the debrief opens with it, with the likely cause.
- **Two misses in a row** go on the board as a Bug, and the retro asks why.

## Hooks the plugin ships

`hooks/hooks.json`: the builder and the night checker can't stop without their evidence (SubagentStop), a task can't be marked complete without its evidence (TaskCompleted), the night session can't stop without its report and token table (Stop), FLOW.md is reloaded at every start, resume and compaction (SessionStart), and every instruction file a session loads is logged to `~/.claude/logs/instructions-loaded.log` (InstructionsLoaded), so drift can be traced to the file that caused it. Model-judged hooks cost tokens on every stop; the retro watches that cost.

For cost over time, Claude Code can export usage through OpenTelemetry; in short `-p` runs, lower `OTEL_METRIC_EXPORT_INTERVAL` so the numbers are sent before the run exits.

## Scheduling

`night.plist.example` is a launchd job that runs the launcher at 11:30 PM. Install it as the human (copy to `~/Library/LaunchAgents/`, then `launchctl bootstrap gui/$(id -u) <plist>`). The Mac must be awake: schedule a wake in System Settings, Energy, or with `pmset repeat wakeorpoweron`. Desktop scheduled tasks run only while the app is open, and cloud scheduled tasks run on Linux without Xcode, so neither runs the night.

## Managed settings on the night machine

On the machine that runs the night, the human registers the guard and the deny rules in Claude Code's managed settings (the macOS managed-settings file; see the settings docs), which no repo, user setting or agent can override. Include the guard hook with `"onFailure": "block"` and `permissions.deny` rules for `git push --force`, deleting branches, and anything under Escalation in PRINCIPLES.md that has a command form.
