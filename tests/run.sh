#!/usr/bin/env bash
# Run every check: skill and agent validation, guard tests, and an install/uninstall
# round trip into a throwaway home directory.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
step() { echo "== $1"; shift; "$@" || fail=1; }

step "validate skills and agents" "$ROOT/scripts/validate.sh"
step "guard" "$ROOT/tests/guard.test.sh"

install_roundtrip() {
  local h; h=$(mktemp -d)
  mkdir -p "$h/.claude" "$h/.gemini"
  echo "# keep me" > "$h/.claude/CLAUDE.md"
  echo '{"theme":"dark"}' > "$h/.gemini/settings.json"
  HOME=$h "$ROOT/scripts/install.sh" --claude --gemini --antigravity --guard >/dev/null || return 1
  HOME=$h "$ROOT/scripts/install.sh" --claude --gemini --antigravity --guard >/dev/null || return 1   # rerun is idempotent
  local n; n=$(ls "$ROOT"/skills | wc -l | tr -d ' ')
  [[ $(ls "$h/.claude/skills" | wc -l | tr -d ' ') == "$n" ]] || { echo "claude skills not linked"; return 1; }
  [[ $(ls "$h/.gemini/skills" | wc -l | tr -d ' ') == "$n" ]] || { echo "gemini skills not linked"; return 1; }
  [[ $(ls "$h/.gemini/antigravity-cli/skills" | wc -l | tr -d ' ') == "$n" ]] || { echo "antigravity skills not linked"; return 1; }
  [[ $(grep -c AGENT_SKILLS:BEGIN "$h/.claude/CLAUDE.md") == 1 ]] || { echo "core block missing or duplicated"; return 1; }
  [[ $(grep -o guard.js "$h/.claude/settings.json" | wc -l | tr -d ' ') == 1 ]] || { echo "guard hook missing or duplicated"; return 1; }
  m=$(awk '$1=="builder:"{print $3}' "$ROOT/config/models.conf"); grep -q "^model: $m$" "$h/.claude/agents/as-builder.md" || { echo "builder model not set"; return 1; }
  HOME=$h "$ROOT/scripts/install.sh" --claude --gemini --antigravity --uninstall >/dev/null || return 1
  [[ -z $(ls "$h/.gemini/antigravity-cli/skills") ]] || { echo "antigravity links left behind"; return 1; }
  [[ $(cat "$h/.claude/CLAUDE.md") == "# keep me" ]] || { echo "uninstall changed user content"; return 1; }
  [[ $(node -e 'console.log(JSON.stringify(require(process.argv[1])))' "$h/.gemini/settings.json") == '{"theme":"dark"}' ]] || { echo "uninstall left settings changed"; return 1; }
  [[ -z $(ls "$h/.claude/skills") ]] || { echo "skill links left behind"; return 1; }
  rm -rf "$h"; echo "install round trip ok"
}
step "install round trip" install_roundtrip

dispatch_check() {
  "$ROOT/scripts/dispatch.sh" --roles >/dev/null || return 1
  "$ROOT/scripts/dispatch.sh" builder x --write --dry-run | grep -q -- '--permission-mode acceptEdits' || return 1
  ! "$ROOT/scripts/dispatch.sh" no-such-role x 2>/dev/null || return 1
  echo "dispatch ok"
}
step "dispatch" dispatch_check

[[ $fail == 0 ]] && echo "ALL PASSED" || echo "FAILURES ABOVE"
exit $fail
