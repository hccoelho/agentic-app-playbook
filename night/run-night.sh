#!/bin/bash
# The night launcher (night/README.md). Template: set the variables, prove it on one app, then schedule it.
set -euo pipefail
APP_DIR="${APP_DIR:?set APP_DIR to the app repo}"
MODEL="${NIGHT_MODEL:?set NIGHT_MODEL to a full model id}"
BUDGET="${NIGHT_BUDGET_USD:-20}"
DATE=$(date +%F); LOG_DIR="$HOME/Library/Logs/night/$DATE"; mkdir -p "$LOG_DIR"
export CLAUDE_CODE_OAUTH_TOKEN="${CLAUDE_CODE_OAUTH_TOKEN:-$(security find-generic-password -s claude-night-token -w)}"
REPO="${NIGHT_REPO:?set NIGHT_REPO to owner/repo}"
cd "$APP_DIR"

night_result() { # state: started, low-disk or finished. Written to the night-status branch on GitHub,
  # so the morning debrief can tell when the night didn't run (night/README.md, "The night's result").
  local body; body=$(jq -nc --arg d "$DATE" --arg s "$1" --arg t "$(date -u +%FT%TZ)" --arg free "$FREE_GB" \
    '{date: $d, state: $s, at: $t, free_gb: $free}' | base64)
  gh api -X PUT "repos/$REPO/contents/nights/$DATE-$1.json" -f message="night $DATE: $1" \
    -f content="$body" -f branch=night-status >/dev/null 2>&1 || true
}

# Disk: stop early and say why, rather than fail halfway through a build.
FREE_GB=$(df -g "$APP_DIR" | awk 'NR==2 {print $4}')
night_result started
if [ "$FREE_GB" -lt "${NIGHT_MIN_FREE_GB:-40}" ]; then
  echo "Only ${FREE_GB} GB free; the night didn't run. Clear space (night-check, 'Cleanup')." > "$LOG_DIR/summary.txt"
  night_result low-disk; exit 1
fi
git fetch --quiet origin

stage() { # name, prompt, extra args
  local name=$1 prompt=$2; shift 2
  claude -p "$prompt" --model "$MODEL" --permission-mode auto --permission-prompts none \
    --max-budget-usd "$BUDGET" --output-format json "$@" > "$LOG_DIR/$name.json" 2> "$LOG_DIR/$name.err"
}

VERDICT='{"type":"object","required":["release","held","report"],"properties":{"release":{"type":"array","items":{"type":"string"}},"held":{"type":"array","items":{"type":"string"}},"report":{"type":"string"}}}'
if stage check "Run the night check (skills/night-check) on the integration branch. Write the night report with the tested revision. Return the items to release, items held and report path. This launcher holds the entire candidate on any block." --json-schema "$VERDICT" &&
  jq -e '
    .is_error != true and (.structured_output |
      (.release | type == "array" and length > 0 and all(.[]; type == "string" and test("\\S"))) and
      .held == [] and (.report | type == "string" and test("\\S")))
  ' "$LOG_DIR/check.json" >/dev/null 2>&1; then
  stage integrate "Follow FLOW.md step 5 using $LOG_DIR/check.json. Confirm sign-off and the exact passing revision in the report. Stop on drift. Never edit the candidate during integration." || true
else
  echo "No complete, unblocked release verdict. Skipping integration." > "$LOG_DIR/summary.txt"
fi
# Token and cost table for the retro: one line per stage from the -p results.
for f in "$LOG_DIR"/check.json "$LOG_DIR"/integrate.json; do
  [ -f "$f" ] && jq -c --arg s "$(basename "$f" .json)" '{stage: $s, cost_usd: .total_cost_usd, turns: .num_turns, usage: .usage}' "$f"
done | jq -s . > "$LOG_DIR/costs.json" 2>/dev/null || true
if [ "$(date +%u)" = 7 ]; then
  stage audit "Run /doctor prompt-audit on this repo's instruction files (CLAUDE.md, AGENTS.md, rules, skills, agents) and list stale, contradictory or broken instructions for the retro. Change nothing." || true
fi
stage summary "Write the morning debrief (skills/chief-of-staff, 'The morning debrief') and the retro ('The retro') from tonight's report and $LOG_DIR, including the token analysis from $LOG_DIR/costs.json." || true
night_result finished
