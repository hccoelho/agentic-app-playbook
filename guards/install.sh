#!/bin/bash
# Installs guards/flow-guard.sh as ~/.claude/hooks/flow-guard.sh. Run by the owner only; agents never run it.
# Keeps a timestamped backup of the old guard, prints what changed, and never edits a settings file.
set -eu
src="$(cd "$(dirname "$0")" && pwd)/flow-guard.sh"
dst="$HOME/.claude/hooks/flow-guard.sh"
mkdir -p "$(dirname "$dst")"
if [ -f "$dst" ]; then
  if cmp -s "$src" "$dst"; then echo "Already up to date: $dst"; exit 0; fi
  backup="$dst.$(date +%Y%m%d-%H%M%S).bak"
  cp -p "$dst" "$backup"
  echo "Backed up the old guard to $backup. Changes:"
  diff -u "$backup" "$src" || true
fi
cp "$src" "$dst" && chmod 755 "$dst"
echo "Installed $dst."
if grep -qs 'flow-guard.sh' "$HOME/.claude/settings.json" && ! grep -qs '"onFailure"' "$HOME/.claude/settings.json"; then
  echo 'The hook is registered without "onFailure": "block", so a timeout or crash lets the command through. Add it to the flow-guard entry in ~/.claude/settings.json.'
fi
if ! grep -qs 'flow-guard.sh' "$HOME/.claude/settings.json"; then
  cat <<'SNIP'
The hook is not registered in ~/.claude/settings.json. Add this under "hooks" by hand:
  "PreToolUse": [{"matcher": "Bash", "hooks": [{"type": "command", "command": "~/.claude/hooks/flow-guard.sh", "timeout": 120, "onFailure": "block"}]}]
SNIP
fi
echo "Each app opts in with a .flow-guard.json at its repo root (see guards/README.md); without one the guard allows everything."
