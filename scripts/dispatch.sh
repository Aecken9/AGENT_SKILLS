#!/usr/bin/env bash
# Run a brief on the model assigned to a role, on either vendor's CLI, headless.
#
#   dispatch.sh <role> --brief FILE [--write] [--out FILE] [--cwd DIR] [--dry-run]
#   dispatch.sh <role> "inline brief text" [...]
#   dispatch.sh --roles            # print the role table
#
# --write   let the agent edit files (default is read-only)
# --out     also save the reply to FILE
# --cwd     directory the agent works in (default: current directory)
#
# The role table lives in config/models.conf. AGENT_SKILLS_MODELS overrides its path.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="${AGENT_SKILLS_MODELS:-$ROOT/config/models.conf}"

die() { echo "dispatch: $*" >&2; exit 2; }

roles() { awk -F': *' '/^[a-z_-]+:/ { split($2, a, /[ \t]+/); printf "%-14s %-8s %s\n", $1, a[1], a[2] }' "$CONF"; }

[[ $# -ge 1 ]] || die "usage: dispatch.sh <role> --brief FILE | \"text\" [--write] [--out FILE] [--cwd DIR] [--dry-run]"
if [[ $1 == --roles ]]; then roles; exit 0; fi

role=$1; shift
brief="" write=0 out="" cwd="$PWD" dry=0
while [[ $# -gt 0 ]]; do
  case $1 in
    --brief) [[ -f ${2:-} ]] || die "brief file not found: ${2:-}"; brief=$(cat "$2"); shift 2 ;;
    --write) write=1; shift ;;
    --out) out=$2; shift 2 ;;
    --cwd) cwd=$2; shift 2 ;;
    --dry-run) dry=1; shift ;;
    -*) die "unknown flag $1" ;;
    *) brief=$1; shift ;;
  esac
done
[[ -n $brief ]] || die "empty brief"

line=$(grep -E "^$role:" "$CONF" | head -1) || die "unknown role '$role'. Roles: $(roles | awk '{printf "%s ", $1}')"
read -r vendor model <<<"${line#*:}"
[[ -n ${model:-} ]] || die "role '$role' has no model in $CONF"

prompt="Read $ROOT/core/WORKER.md first and follow it.

$brief"

case $vendor in
  claude)
    mode=plan; [[ $write == 1 ]] && mode=acceptEdits
    cmd=(claude -p --model "$model" --permission-mode "$mode" --add-dir "$ROOT")
    ;;
  gemini)
    mode=plan; [[ $write == 1 ]] && mode=auto_edit
    cmd=(gemini -m "$model" --approval-mode "$mode" --include-directories "$ROOT" -p "")
    ;;
  *) die "role '$role' has unknown vendor '$vendor' (use claude or gemini)" ;;
esac

if [[ $dry == 1 ]]; then
  printf 'role=%s vendor=%s model=%s cwd=%s\ncmd:' "$role" "$vendor" "$model" "$cwd"
  printf ' %q' "${cmd[@]}"; printf '\n'; exit 0
fi
command -v "${cmd[0]}" >/dev/null || die "${cmd[0]} CLI not found on PATH. Install it or move role '$role' to another vendor in $CONF."

cd "$cwd"
# The prompt goes in on stdin so long briefs are never cut by argument limits.
err=$(mktemp); trap 'rm -f "$err"' EXIT
set +e
if [[ -n $out ]]; then
  mkdir -p "$(dirname "$out")"
  printf '%s' "$prompt" | "${cmd[@]}" 2>"$err" | tee "$out"
else
  printf '%s' "$prompt" | "${cmd[@]}" 2>"$err"
fi
status=${PIPESTATUS[1]}
set -e
cat "$err" >&2
if [[ $vendor == gemini ]] && grep -q "not running in a trusted directory" "$err"; then
  echo "dispatch: Gemini has not trusted $cwd yet. Open \`gemini\` in that folder once and choose to trust it, then rerun." >&2
fi
exit "$status"
