#!/usr/bin/env bash
# Check what AGENT_SKILLS needs and what is installed.
#   scripts/doctor.sh          check tools, installs and the role table
#   scripts/doctor.sh --live   also send a one-line test brief to every role (uses tokens)
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ok() { printf '  ok    %s\n' "$*"; }
no() { printf '  MISS  %s\n' "$*"; }
opt() { printf '  --    %s\n' "$*"; }

has() { command -v "$1" >/dev/null 2>&1; }

# Under WSL, Windows tools leak onto PATH (/mnt/c/...). They read Windows config, not ~/.claude here.
wsl=0; grep -qi microsoft /proc/version 2>/dev/null && wsl=1
winbin() { [[ $wsl == 1 && $(command -v "$1" 2>/dev/null) == /mnt/* ]]; }
check_native() { # tool fix
  winbin "$1" && no "$1 is the Windows install ($(command -v "$1")). It cannot see this WSL setup. Fix: $2"
}

echo "Agents"
has claude && ok "claude $(claude --version 2>/dev/null | head -1)" || no "claude CLI: npm i -g @anthropic-ai/claude-code"
has gemini && ok "gemini $(gemini --version 2>/dev/null | head -1)" || opt "gemini CLI: npm i -g @google/gemini-cli   (only needed for dispatch.sh outside T3 Code)"
has agy && ok "agy (Antigravity) $(agy --version 2>/dev/null | head -1)" || opt "agy: not on PATH (fine if T3 Code manages Antigravity for you)"

check_native claude "curl -fsSL https://claude.ai/install.sh | bash, then open a new terminal"
check_native agy "install Antigravity inside WSL"

echo "Required tools"
has node && ok "node $(node --version)" || no "node 20+: both CLIs and the guard need it"
has git && ok "git" || no "git"
check_native npm "install Node inside WSL (nvm install --lts)"
[[ $wsl == 1 ]] && ok "running in WSL: in T3 Code, pick this distro under Settings > Sharing & access"

echo "Recommended tools (skills fall back without them, with less checking)"
has playwright-cli && ok "playwright-cli (qa, design-review)" || opt "playwright-cli: npm i -g @playwright/cli@latest   used by qa and design-review to see the UI"
has python3 && ok "python3 $(python3 --version 2>&1 | cut -d' ' -f2)" || opt "python3: needed for experiment-analysis"
has uv && ok "uv" || opt "uv: curl -LsSf https://astral.sh/uv/install.sh | sh   fast Python envs for analysis"

echo "Optional tools"
has graphify && ok "graphify (codebase-map)" || opt "graphify: uv tool install graphifyy   only worth it on large repos"
has npx && ok "npx (impeccable detect, archify run through npx on demand)" || opt "npx"

echo "Installs"
for h in claude:.claude:CLAUDE.md gemini:.gemini:GEMINI.md; do
  IFS=: read -r name dir ctx <<<"$h"
  n=$(find "$HOME/$dir/skills" -maxdepth 1 -type l -lname "$ROOT/skills/*" 2>/dev/null | wc -l | tr -d ' ')
  total=$(ls -d "$ROOT"/skills/*/ | wc -l | tr -d ' ')
  [[ $n == "$total" ]] && ok "$name: $n/$total skills linked" || no "$name: $n/$total skills linked. Run scripts/install.sh"
  grep -q "AGENT_SKILLS:BEGIN" "$HOME/$dir/$ctx" 2>/dev/null && ok "$name: core rules imported" || no "$name: core rules not imported. Run scripts/install.sh"
  grep -q "guard.js" "$HOME/$dir/settings.json" 2>/dev/null && ok "$name: guard hook on" || opt "$name: guard hook off (scripts/install.sh --guard)"
done

n=$(find "$HOME/.gemini/antigravity-cli/skills" -maxdepth 1 -type l -lname "$ROOT/skills/*" 2>/dev/null | wc -l | tr -d ' ')
[[ $n == "$total" ]] && ok "antigravity: $n/$total skills linked" || opt "antigravity: $n/$total skills linked (scripts/install.sh --antigravity)"

echo "Roles (config/models.conf)"
"$ROOT/scripts/dispatch.sh" --roles | sed 's/^/  /'

if [[ ${1:-} == --live ]]; then
  echo "Live role check"
  for role in $("$ROOT/scripts/dispatch.sh" --roles | awk '{print $1}'); do
    r=$(timeout 180 "$ROOT/scripts/dispatch.sh" "$role" "Reply with exactly: ROLE-OK. Do not read any files." 2>&1 | tail -3)
    [[ $r == *ROLE-OK* ]] && ok "$role" || no "$role: $(echo "$r" | tr '\n' ' ' | cut -c1-160)"
  done
fi
