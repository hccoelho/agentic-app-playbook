#!/bin/bash
# flow-guard: Claude Code PreToolUse(Bash) hook enforcing the playbook's release and change gates (guards/README.md).
# Applies only where an app opts in with .flow-guard.json; everywhere else it allows. Agents never edit or install it.
# Fail closed: without jq the guard cannot read the command, so it refuses everything (exit 2 blocks).
command -v jq >/dev/null 2>&1 || { echo "Flow guard: jq is not installed, so the guard cannot check this command. Install it (brew install jq)." >&2; exit 2; }
in=$(cat)
cmd=$(printf '%s' "$in" | jq -r '.tool_input.command // empty')
cwd=$(printf '%s' "$in" | jq -r '.cwd // empty')
deny() {
  jq -n --arg r "Flow guard: $1" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
  exit 0
}
W='[[:space:]]+'; PUSH="git${W}(-[^[:space:]]+${W}([^-[:space:]][^[:space:]]*${W})?)*push"
echo "$cmd" | grep -Eq "gh${W}(pr${W}merge|workflow${W}run|api)|$PUSH" || exit 0

# Find the app config: from the session cwd, every cd/pushd/git -C target, and every repo the command names.
# The committed copy on the production branch wins over the working tree, so an agent cannot weaken it locally.
cfgs=$(mktemp -d); trap 'rm -rf "$cfgs"' EXIT
dirs=$(printf '%s\n' "$cwd"; echo "$cmd" | grep -Eo "(^|[[:space:];&|(])(cd|pushd|git${W}-C)${W}[^[:space:];&|)]+" | awk '{print $NF}' | tr -d "\"'")
while IFS= read -r d; do
  [ -z "$d" ] && continue
  case "$d" in *'$'*|*'`'*) deny "the command changes into a directory the guard cannot read ($d); run it from that directory." ;; esac
  case "$d" in '~'*) d="$HOME${d#\~}" ;; /*) ;; *) d="$cwd/$d" ;; esac
  root=$(git -C "$d" rev-parse --show-toplevel 2>/dev/null) || continue
  c=$(cat "$root/.flow-guard.json" 2>/dev/null)
  p=$(printf '%s' "$c" | jq -r '.production_branch // "main"' 2>/dev/null); p=${p:-main}
  committed=$(git -C "$root" show "origin/$p:.flow-guard.json" 2>/dev/null) && c=$committed
  [ -z "$c" ] && continue
  r=$(printf '%s' "$c" | jq -r '.repo // empty' 2>/dev/null) || deny "$root/.flow-guard.json is not valid JSON."
  [ -z "$r" ] && deny "$root/.flow-guard.json has no \"repo\"."
  printf '%s' "$c" > "$cfgs/$(echo "$r" | tr / _)"; echo "$root" > "$cfgs/$(echo "$r" | tr / _).root"
done <<< "$dirs"
for r in $(echo "$cmd" | grep -Eo -- "(--repo|-R)(${W}|=)[^[:space:];&|]+|github\.com/[^/[:space:]]+/[^/[:space:]]+" | sed -E 's#^(--repo|-R)[= ]+##; s#^github\.com/##; s#\.git$##' | tr -d "\"'" | sort -u); do
  f="$cfgs/$(echo "$r" | tr / _)"; [ -f "$f" ] && continue
  out=$(gh api "repos/$r/contents/.flow-guard.json" -H 'Accept: application/vnd.github.raw' 2>&1 </dev/null)
  if [ $? -ne 0 ]; then echo "$out" | grep -q 'HTTP 404' && continue; deny "could not read $r's .flow-guard.json from GitHub ($out); retry when GitHub is reachable."; fi
  p=$(printf '%s' "$out" | jq -r '.production_branch // "main"' 2>/dev/null) || deny "$r's .flow-guard.json is not valid JSON."
  committed=$(gh api "repos/$r/contents/.flow-guard.json?ref=$p" -H 'Accept: application/vnd.github.raw' 2>/dev/null </dev/null) && out=$committed
  printf '%s' "$out" > "$f"
done
n=$(ls "$cfgs" | grep -vc '\.root$')
[ "$n" = 0 ] && exit 0
[ "$n" -gt 1 ] && deny "this command touches more than one app ($(ls "$cfgs" | grep -v '\.root$' | tr '\n' ' ')); run one app per command."
key=$(ls "$cfgs" | grep -v '\.root$'); cfg=$(cat "$cfgs/$key"); croot=$(cat "$cfgs/$key.root" 2>/dev/null)
conf() { printf '%s' "$cfg" | jq -r "$1"; }
REPO=$(conf .repo); PROD=$(conf '.production_branch // "main"'); INTEG=$(conf '.integration_branch // empty')
SIGNDIR=$(conf '.signoff_dir // "~/Documents/.flow-signoff"'); SIGNDIR="${SIGNDIR/#\~/$HOME}"
TESTBUILD=$(conf '.require_test_build // false'); VALIDATE=$(conf '.validate_command // empty')
MAXLINES=$(conf '.max_product_lines // 300'); TZONE=$(conf '.timezone // "America/Los_Angeles"')
PRODG=$(conf '(.product_paths // [])[]'); TESTG=$(conf '(.test_paths // [])[]')
day=$(TZ=$TZONE date -v-8H +%F 2>/dev/null || TZ=$TZONE date -d '-8 hours' +%F)  # before 8 AM counts as the previous day
SIGNOFF="$SIGNDIR/$day"

# Gate A: release (merge into or push to $PROD, gh workflow run). $1 = what, $2 = PR number for a merge.
release() {
  [ -f "$SIGNOFF" ] || deny "$1 needs the owner's sign-off for $day, and there is none. Ask the owner to sign off; it is recorded as $SIGNOFF."
  if [ "$TESTBUILD" = true ] && ! grep -Eq '^Test build: ([0-9]{6,}|none - .+)' "$SIGNOFF"; then
    deny "the sign-off for $day does not name a test build. Add 'Test build: <build number>' (or 'Test build: none - <why>') to $SIGNOFF only after the owner has had that build."
  fi
  if [ -n "$2" ]; then
    checks=$(gh pr checks "$2" --repo "$REPO" --json name,bucket 2>&1 </dev/null)
    printf '%s' "$checks" | jq -e 'type == "array" and length > 0' >/dev/null 2>&1 || deny "could not read the checks on PR #$2 ($checks); a release needs green checks on its head."
    bad=$(printf '%s' "$checks" | jq -r '[.[] | select(.bucket != "pass" and .bucket != "skipping") | "\(.name) (\(.bucket))"] | join(", ")')
    [ -n "$bad" ] && deny "PR #$2 has checks that are not green on its head: $bad. Wait for them or fix them."
  fi
  if [ -n "$VALIDATE" ]; then
    [ -n "$croot" ] || deny "$1 must run from a checkout of $REPO so the guard can run its validate command."
    if [ -n "$2" ] && [ "$(git -C "$croot" rev-parse HEAD 2>/dev/null)" != "$HEAD_OID" ]; then
      deny "$1: the checkout at $croot is not at PR #$2's head ($HEAD_OID); check out that commit so the validation reads what ships."
    fi
    vout=$(cd "$croot" && sh -c "$VALIDATE" 2>/dev/null </dev/null); vrc=$?
    [ $vrc -ne 0 ] && deny "the validate command failed (exit $vrc: $VALIDATE); fix it before releasing."
    stale=$(printf '%s' "$vout" | jq -r 'if (.states | type) == "array" then [.states[] | select(.reachable != false) | select(.stale == true or ([.sizes[]?.stale] | any)) | .id] | join(", ") else error end' 2>/dev/null) \
      || deny "the validate command's output is not the expected JSON ({\"states\": [...]}); fix it before releasing."
    [ -n "$stale" ] && deny "$1 would ship states nobody has looked at since they changed: $stale. Check them on the simulator and record them, then retry."
  fi
}
matches() {  # $1 path, $2 newline-separated globs; ** also matches zero leading directories
  local g; while IFS= read -r g; do [ -z "$g" ] && continue
    [[ "$1" == $g ]] && return 0; [[ "$g" == '**/'* && "$1" == ${g#\*\*/} ]] && return 0
  done <<< "$2"; return 1
}
# Gate B: every change into $INTEG that touches product code. Reads the PR JSON in $PR.
change() {
  local body files prod=0 docs=1 path a stated rounds
  body=$(printf '%s' "$PR" | jq -r '.body // ""' | tr -d '\r')
  [ "$(printf '%s' "$PR" | jq '.files | length')" -lt "$(printf '%s' "$PR" | jq '.changedFiles')" ] && deny "PR #$1 has more files than the guard can count; split it."
  files=$(printf '%s' "$PR" | jq -r '.files[] | "\(.additions + .deletions) \(.path)"')
  while read -r a path; do [ -z "$path" ] && continue
    matches "$path" "$PRODG" || continue; docs=0
    matches "$path" "$TESTG" || prod=$((prod + a))
  done <<< "$files"
  [ $docs = 1 ] && return 0
  stated=$(echo "$body" | grep -Eo 'Product code: expected [0-9]+, actual [0-9]+ lines' | head -1)
  [ -z "$stated" ] && deny "PR #$1 has no size line. Add 'Product code: expected <n>, actual $prod lines' to its body (the guard counts $prod)."
  a=$(echo "$stated" | sed -E 's/.*actual ([0-9]+) lines/\1/')
  [ $((a * 5)) -lt $((prod * 4)) ] && deny "PR #$1 states $a product lines but changes $prod; correct the size line."
  [ "$prod" -gt "$MAXLINES" ] && ! echo "$body" | grep -q '^Size reason:' && deny "PR #$1 changes $prod product lines, over the $MAXLINES limit; add a line 'Size reason: <why it cannot be smaller>' or split it."
  rounds=$(echo "$body" | grep -Eo 'Review rounds: [0-9]+' | head -1 | grep -Eo '[0-9]+$')
  [ -z "$rounds" ] && deny "PR #$1 has no 'Review rounds: <n>' line; add it."
  [ "$rounds" -ge 2 ] && ! echo "$body" | grep -q '^Owner decision:' && deny "PR #$1 took $rounds review rounds; a second round means the design is in question, so it needs a line 'Owner decision: <what the owner decided>'."
  return 0
}

# Check every segment of the command; anything the guard cannot determine is refused.
while IFS= read -r seg; do
  echo "$seg" | grep -Eq "gh${W}workflow${W}run" && release "gh workflow run" ""
  echo "$seg" | grep -Eq "gh${W}api" && echo "$seg" | grep -Eq '/merges?([^a-zA-Z]|$)|mergePullRequest' && deny "merge pull requests with gh pr merge <number> so the guard can check them."
  if echo "$seg" | grep -Eq "$PUSH"; then
    args=$(echo "$seg" | sed -E "s/.*${PUSH}//")
    toprod=0; echo "$args" | grep -Eq "([[:space:]:+]|refs/heads/)${PROD}([[:space:]]|$)|--all|--mirror" && toprod=1
    words=$(echo "$args" | tr ' ' '\n' | grep -v '^-' | grep -c .)
    if [ "$words" -le 1 ] || echo "$args" | grep -Eq '(^|[[:space:]])\+?HEAD([[:space:]:]|$)'; then
      [ "$(git -C "${croot:-$cwd}" branch --show-current 2>/dev/null)" = "$PROD" ] && toprod=1
    fi
    if [ $toprod = 1 ]; then
      echo "$args" | grep -Eq "(^|[[:space:]])(-[a-zA-Z]*[fd][a-zA-Z]*|--force[^[:space:]]*|--delete|--mirror)([[:space:]]|$)|\+[^[:space:]]*${PROD}|[[:space:]]:${PROD}" \
        && deny "never force-push to or delete $PROD."
      release "a push to $PROD" ""
    fi
  fi
  echo "$seg" | grep -Eq "gh${W}pr${W}merge" || continue
  # Replace quoted strings so option values with spaces stay one word, then find the one positional PR number.
  args=$(echo "$seg" | sed -E "s/.*gh${W}pr${W}merge//; s/\"[^\"]*\"/Q/g; s/'[^']*'/Q/g")
  num=""; skip=0; npos=0
  for w in $args; do
    if [ $skip = 1 ]; then skip=0; continue; fi
    case "$w" in -R|--repo|-t|--subject|-b|--body|-F|--body-file|--match-head-commit|-A|--author-email) skip=1 ;; -*) ;; *) num=$w; npos=$((npos + 1)) ;; esac
  done
  [ "$npos" = 1 ] && [[ "$num" =~ ^[0-9]+$ ]] || deny "merge a pull request by its literal number, one per command segment (could not read the PR number in: $seg)."
  PR=$(gh pr view "$num" --repo "$REPO" --json baseRefName,headRefOid,body,files,changedFiles 2>/dev/null </dev/null)
  base=$(printf '%s' "$PR" | jq -r '.baseRefName // empty' 2>/dev/null); HEAD_OID=$(printf '%s' "$PR" | jq -r '.headRefOid // empty' 2>/dev/null)
  [ -z "$base" ] || [ -z "$HEAD_OID" ] && deny "could not read PR #$num in $REPO, so it is treated as a release and refused; retry when GitHub is reachable."
  [ "$base" = "$PROD" ] && release "merging PR #$num into $PROD" "$num"
  [ -n "$INTEG" ] && [ "$base" = "$INTEG" ] && change "$num"
done <<< "$(printf '%s' "$cmd" | tr ';&|' '\n\n\n')"
exit 0
