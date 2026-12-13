#!/bin/bash
# Run from the repository root. No external calls or real sign-off.
set -eu
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
bash -n night/run-night.sh
jq -e . hooks/hooks.json >/dev/null
export APP_DIR="$PWD" NIGHT_MODEL=test NIGHT_REPO=test/test CLAUDE_CODE_OAUTH_TOKEN=stub NIGHT_MIN_FREE_GB=0
gh(){ return 0; }
git(){ [ "$1" = fetch ]; }
claude(){
 case "$2" in
  "Run the night check"*) echo "$payload"; return "$result" ;;
  "Follow FLOW"*) touch "$HOME/integrated"; echo '{}' ;;
  *) echo '{}' ;;
 esac
}
df(){ printf "disk\n1 2 3 100\n"; }
check(){
 local HOME="$scratch/$4" payload="$1" result="$2"
 (source night/run-night.sh)
 if [ -f "$HOME/integrated" ]; then outcome=yes; else outcome=no; fi
 [ "$outcome" = "$3" ] || exit 1
 echo "$4 passed"
}
valid='{"structured_output":{"release":["item"],"held":[],"report":"report.md"}}'
check "$valid" 0 yes green
check "$valid" 1 no failed-command
check "${valid/item/ }" 0 no blank
check "${valid/\[\]/[1]}" 0 no held
check '{"structured_output":{"release":[],"held":[],"report":"report"}}' 0 no empty
check '{"structured_output":{"release":["a"],"held":["b"],"report":"report"}}' 0 no mixed
check '{"structured_output":{"release":["a"],"held":[]}}' 0 no incomplete
check '{}' 0 no missing
check '{"is_error":true,"structured_output":{"release":["a"],"held":[],"report":"report"}}' 0 no error-result
check 'oops' 0 no malformed 2>"$scratch/expected-parse-error"
