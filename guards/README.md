# Guards

A guard is a check that refuses, instead of a rule an agent has to remember. `flow-guard.sh` is a Claude Code PreToolUse hook: before an agent runs a shell command, Claude Code hands it the command, and it either lets it through or refuses with one sentence saying what is missing and how to fix it.

**Agents never edit or install guards; the human does.**

## The gates

| Gate | When | Refused unless |
|---|---|---|
| A. Release | a merge into, or push to, the production branch; `gh workflow run` | the human's sign-off for the work day exists (`<signoff_dir>/<YYYY-MM-DD>`; before 8 AM counts as the previous day); it names the test build (`Test build: <number>` or `Test build: none - <why>`) if the app requires it; every check on the release PR's head is green (none failing, none still running); and the app's validate command, run on that head, reports no reachable stale state |
| B. Change | a `gh pr merge` into the integration branch that touches product code | the PR body has `Product code: expected <n>, actual <m> lines`, and `<m>` is no more than 20% under what the guard counts itself; over `max_product_lines` it also has a line starting `Size reason:`; it has `Review rounds: <n>`, and from 2 rounds a line starting `Human decision:` |

Always: merges by literal PR number only; a PR whose base cannot be read is refused; no force push to, or deletion of, the production branch; every merge in a compound command is checked; a command that touches two apps, merges through `gh api`, or changes into a directory the guard cannot read is refused. If anything cannot be determined (GitHub unreachable, the validate command fails or prints something else), the guard refuses.

## How an app opts in

Commit a `.flow-guard.json` at the app repo's root. Without one the guard allows everything, so it is safe to install for all projects. Once the file is on the production branch, that committed copy is the one the guard reads, so a local edit cannot weaken it.

```json
{
  "repo": "owner/app",
  "production_branch": "main",
  "integration_branch": "preproduction",
  "signoff_dir": "~/Documents/.flow-signoff",
  "require_test_build": true,
  "validate_command": "python3 scripts/validate.py affected --base origin/main --json",
  "max_product_lines": 300,
  "product_paths": ["App/**", "server/lib/**"],
  "test_paths": ["**/test/**", "**/*Tests*/**"],
  "timezone": "America/Los_Angeles"
}
```

`validate_command` is optional. It runs at the repo root of the release checkout (which must be at the PR's head) and must exit 0 and print `{"states": [{"id": "...", "reachable": true, "stale": false}]}`; instead of `stale` a state may carry `"sizes": {"<size>": {"stale": bool}}`. A state is stale if any size is; states with `"reachable": false` are skipped. Paths match as shell globs in which `*` also crosses `/`.

## Install or update (the human only)

Run `guards/install.sh`. The guard fails closed: it is registered with `"onFailure": "block"` (Claude Code 2.1.295 or later), so a timeout or crash refuses the command instead of letting it through, and it refuses everything when `jq` is missing. It copies the guard to `~/.claude/hooks/flow-guard.sh`, keeps a timestamped backup of the old one, prints the difference, and edits no settings; on a new machine it prints the one settings line to add by hand. Run `guards/test.sh` first if you like: it uses stubs, no network.

## What the guards do not cover

Anything done outside Claude Code: a merge on GitHub's website, a terminal you type in yourself, another tool. Locking the production branch (required checks, no force push, no deletion) is strongly recommended: it is the only automatic gate for cloud sessions and project threads, which don't run the human's local hooks. On a private repo it may need a paid plan; that is the human's call (spend), so explain what it protects and ask at foundation. If the human decides not to lock it, the chief of staff's merge check before every merge is the gate (skills/chief-of-staff, "Holding agents to the playbook"). For a machine that runs the night unattended, also register the guard in managed settings, which no other settings file can override (see `night/README.md`).
