#!/bin/bash
# Runs flow-guard.sh against a fake HOME, a fake app repo and stubbed gh / validate commands (no network).
# Commands are built from fragments so a live guard scanning this script's command line never sees a real one.
set -u
GUARD="$(cd "$(dirname "$0")" && pwd)/flow-guard.sh"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME="$T/home" STUB="$T/stub"; mkdir -p "$HOME/signoff" "$STUB" "$T/bin" "$T/app" "$T/plain"
M="gh pr mer""ge"; WR="gh work""flow run"; P="git pu""sh"

cat > "$T/bin/gh" <<'EOF'
#!/bin/bash
case "$1 $2" in
  "pr view") cat "$STUB/pr-$3.json" 2>/dev/null || exit 1 ;;
  "pr checks") cat "$STUB/checks.json" ;;
  api*) echo "gh: Not Found (HTTP 404)" >&2; exit 1 ;;
  *) exit 1 ;;
esac
EOF
cat > "$T/bin/validate-stub" <<'EOF'
#!/bin/bash
[ -f "$STUB/validate.crash" ] && { echo boom >&2; exit 3; }
cat "$STUB/validate.out"
EOF
chmod +x "$T/bin/gh" "$T/bin/validate-stub"
export PATH="$T/bin:$PATH"

cat > "$T/app/.flow-guard.json" <<'EOF'
{ "repo": "acme/app", "production_branch": "main", "integration_branch": "preproduction",
  "signoff_dir": "~/signoff", "require_test_build": true, "validate_command": "validate-stub --json",
  "max_product_lines": 300, "product_paths": ["src/**"], "test_paths": ["**/test/**"] }
EOF
for d in app plain; do
  git -C "$T/$d" init -q -b work && git -C "$T/$d" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
done
HEAD_OID=$(git -C "$T/app" rev-parse HEAD)
DAY=$(TZ=America/Los_Angeles date -v-8H +%F 2>/dev/null || TZ=America/Los_Angeles date -d '-8 hours' +%F)

pr() {  # number base body "lines path"...
  local n=$1 base=$2 body=$3; shift 3
  { [ $# -gt 0 ] && printf '%s\n' "$@"; } | jq -R 'split(" ") | {additions: (.[0]|tonumber), deletions: 0, path: .[1]}' | jq -s \
    --arg b "$base" --arg body "$body" --arg h "$HEAD_OID" '{baseRefName: $b, headRefOid: $h, body: $body, files: ., changedFiles: length}' > "$STUB/pr-$n.json"
}
signoff() { rm -f "$HOME/signoff/$DAY"; [ $# -gt 0 ] && printf '%s\n' "$1" > "$HOME/signoff/$DAY"; return 0; }
checks() { echo "[{\"name\":\"Native tests\",\"bucket\":\"$1\"}]" > "$STUB/checks.json"; }
validate() { rm -f "$STUB/validate.crash"; case $1 in crash) touch "$STUB/validate.crash" ;; *) echo "$1" > "$STUB/validate.out" ;; esac; }
FRESH='{"states":[{"id":"home.today","reachable":true,"sizes":{"default":{"stale":false}}},{"id":"x","reachable":false,"sizes":{"default":{"stale":true}}}]}'
STALE='{"states":[{"id":"home.today","reachable":true,"sizes":{"default":{"stale":false},"ax5":{"stale":true}}}]}'

fail=0
run() {  # name expect(allow|deny) cwd command
  local out got=allow
  out=$(jq -n --arg c "$4" --arg d "$3" '{tool_input:{command:$c},cwd:$d}' | bash "$GUARD")
  echo "$out" | grep -q '"deny"' && got=deny
  if [ "$got" = "$2" ]; then echo "ok    $2  $1"; [ -n "${VERBOSE:-}" ] && [ -n "$out" ] && echo "        $(echo "$out" | jq -r .hookSpecificOutput.permissionDecisionReason)"; else echo "FAIL  expected $2, got $got  $1  ${out:+-> $(echo "$out" | jq -r .hookSpecificOutput.permissionDecisionReason)}"; fail=1; fi
}

pr 10 main "Release"
OK_BODY=$'Product code: expected 40, actual 50 lines\nReview rounds: 1'
pr 20 preproduction "no size line" "50 src/a.swift"
pr 21 preproduction $'Product code: expected 10, actual 10 lines\nReview rounds: 1' "50 src/a.swift"
pr 22 preproduction $'Product code: expected 300, actual 400 lines\nReview rounds: 1' "400 src/a.swift"
pr 23 preproduction $'Product code: expected 300, actual 400 lines\nSize reason: one table, cannot split\nReview rounds: 1' "400 src/a.swift" "900 src/test/a.swift"
pr 24 preproduction $'Product code: expected 40, actual 50 lines\nReview rounds: 2' "50 src/a.swift"
pr 25 preproduction "docs" "80 docs/a.md"
pr 26 preproduction "$OK_BODY" "50 src/a.swift"

signoff; checks pass; validate "$FRESH"
run "no config: allow"                          allow "$T/plain" "$M 10 --repo other/repo --squash"
run "release, no sign-off"                      deny  "$T/app"   "$M 10 --squash"
run "gh workflow run, no sign-off"              deny  "$T/app"   "$WR release.yml"
run "push to main, no sign-off"                 deny  "$T/app"   "$P origin HEAD:main"
run "cd into the app to merge, no sign-off"     deny  "$T/plain" "cd $T/app && $M 10 --squash"
signoff "Signed off: abc123"
run "sign-off without test build"               deny  "$T/app"   "$M 10 --squash"
signoff $'Signed off: abc123\nTest build: 20261116010101'; checks fail
run "test build named, a check failing"         deny  "$T/app"   "$M 10 --squash"
checks pending
run "test build named, a check still running"   deny  "$T/app"   "$M 10 --squash"
checks pass; validate "$STALE"
run "all green, a stale state"                  deny  "$T/app"   "$M 10 --squash"
validate crash
run "validate command crashing"                 deny  "$T/app"   "$M 10 --squash"
validate "not json"
run "validate output unparseable"               deny  "$T/app"   "$M 10 --squash"
validate "$FRESH"
run "everything satisfied: release allowed"     allow "$T/app"   "$M 10 --squash"
run "force push to main, even signed off"       deny  "$T/app"   "$P --force origin main"
run "merge with no PR number"                   deny  "$T/app"   "$M --squash"
signoff
run "change PR with no size line"               deny  "$T/app"   "$M 20 --squash"
run "size line understates the diff"            deny  "$T/app"   "$M 21 --squash"
run "over the limit without a reason"           deny  "$T/app"   "$M 22 --squash"
run "over the limit with a reason"              allow "$T/app"   "$M 23 --squash"
run "two review rounds, no owner decision"      deny  "$T/app"   "$M 24 --squash"
run "docs-only PR"                              allow "$T/app"   "$M 25 --squash"
run "good change PR"                            allow "$T/app"   "$M 26 --subject \"Add the day card\" --squash"
run "compound: change PR + release riding"      deny  "$T/app"   "$M 26 --squash && $M 10 --squash"
run "push of a work branch"                     allow "$T/app"   "$P -u origin work"
exit $fail
