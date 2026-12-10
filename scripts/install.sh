#!/usr/bin/env bash
# Install AGENT_SKILLS for Claude Code, Gemini CLI and Antigravity. Safe to rerun;
# rerun after editing config/models.conf or adding a skill.
#
#   scripts/install.sh [--claude] [--gemini] [--antigravity] [--guard] [--dry-run] [--uninstall]
#
# With no agent flag, installs for every agent it finds.
# Antigravity (Google's agent in T3 Code) gets the skills in ~/.gemini/antigravity-cli/skills;
# it reads the core rules through each project's AGENTS.md (see setup-project).
# What it changes (and nothing else):
#   ~/.claude/skills/<skill>  and  ~/.gemini/skills/<skill>   symlinks to skills/<skill>
#   ~/.claude/agents/as-*.md  and  ~/.gemini/agents/as-*.md   generated from agents/
#   ~/.claude/CLAUDE.md  and  ~/.gemini/GEMINI.md             a marked block that imports core/AGENTS.md
#   --guard: a shell-command hook in ~/.claude/settings.json and ~/.gemini/settings.json (backed up first)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/config/models.conf"
BEGIN="<!-- AGENT_SKILLS:BEGIN -->"
END="<!-- AGENT_SKILLS:END -->"

want_claude=0 want_gemini=0 want_agy=0 guard=0 dry=0 uninstall=0
for a in "$@"; do
  case $a in
    --claude) want_claude=1 ;; --gemini) want_gemini=1 ;; --antigravity) want_agy=1 ;; --guard) guard=1 ;;
    --dry-run) dry=1 ;; --uninstall) uninstall=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "unknown option $a" >&2; exit 2 ;;
  esac
done
if [[ $want_claude == 0 && $want_gemini == 0 && $want_agy == 0 ]]; then
  { command -v claude >/dev/null || [[ -d $HOME/.claude ]]; } && want_claude=1
  { command -v gemini >/dev/null || [[ -f $HOME/.gemini/settings.json ]]; } && want_gemini=1
  { command -v agy >/dev/null || [[ -d $HOME/.gemini/antigravity-cli ]]; } && want_agy=1
  [[ $want_claude == 0 && $want_gemini == 0 && $want_agy == 0 ]] && { echo "Found no agent. Pass --claude, --gemini or --antigravity." >&2; exit 1; }
fi

run() { if [[ $dry == 1 ]]; then echo "  would: $*"; else "$@"; fi; }
say() { echo "$*"; }

role_of() { awk -F': *' -v r="$1" '$1==r {print $2; exit}' "$CONF"; } # -> "vendor model"
fm() { awk -v k="$2" 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f&&index($0,k": ")==1{sub(k": ","");print;exit}' "$1"; }
body() { awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{f=0;b=1;next} b' "$1"; }

# Writes or replaces the marked block in a context file.
write_block() {
  local file=$1 content=$2
  run mkdir -p "$(dirname "$file")"
  [[ $dry == 1 ]] && { echo "  would: update block in $file"; return; }
  touch "$file"
  local tmp; tmp=$(mktemp)
  awk -v b="$BEGIN" -v e="$END" '$0==b{s=1;next} $0==e{s=0;next} !s' "$file" > "$tmp"
  if [[ -n $content ]]; then printf '%s\n%s\n%s\n' "$BEGIN" "$content" "$END" >> "$tmp"; fi
  # drop trailing blank lines left by removal
  sed -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$tmp" > "$file"; rm -f "$tmp"
}

link_skills() { # dest_dir
  local dest=$1 n=0 skipped=()
  run mkdir -p "$dest"
  for dir in "$ROOT"/skills/*/; do
    local name; name=$(basename "$dir"); local target="$dest/$name"
    if [[ -e $target && ! -L $target ]]; then skipped+=("$name"); continue; fi
    run ln -sfn "${dir%/}" "$target"; n=$((n+1))
  done
  # remove links to skills that no longer exist here
  for l in "$dest"/*; do
    [[ -L $l ]] || continue
    local t; t=$(readlink "$l")
    [[ $t == "$ROOT"/skills/* && ! -d $t ]] && run rm "$l"
  done
  say "  linked $n skills into $dest"
  [[ ${#skipped[@]} -gt 0 ]] && say "  skipped (a non-link with that name exists): ${skipped[*]}"
  return 0
}

unlink_skills() { # dest_dir
  local dest=$1
  [[ -d $dest ]] || return 0
  for l in "$dest"/*; do
    [[ -L $l && $(readlink "$l") == "$ROOT"/skills/* ]] && run rm "$l"
  done
  say "  removed skill links from $dest"
}

gen_agents() { # host dest_dir
  local host=$1 dest=$2
  run mkdir -p "$dest"
  for src in "$ROOT"/agents/*.md; do
    local name role ro desc vendor model out
    name=$(fm "$src" name); role=$(fm "$src" role); ro=$(fm "$src" readonly); desc=$(fm "$src" description)
    read -r vendor model <<<"$(role_of "$role")"
    if [[ $vendor != "$host" ]]; then
      desc="$desc Role '$role' is set to $vendor ($model): prefer scripts/dispatch.sh $role. Use this native agent only as a same-vendor fallback."
      model=""
    fi
    out="$dest/$name.md"
    [[ $dry == 1 ]] && { echo "  would: write $out (model: ${model:-inherit})"; continue; }
    {
      echo "---"
      echo "name: $name"
      echo "description: \"${desc//\"/\\\"}\""
      if [[ $host == claude ]]; then
        [[ -n $model ]] && echo "model: $model"
        [[ $ro == true ]] && echo "tools: Read, Grep, Glob, Bash, WebFetch, WebSearch"
      else
        echo "kind: local"
        [[ -n $model ]] && echo "model: $model"
        if [[ $ro == true ]]; then
          echo "tools: [read_file, read_many_files, grep_search, glob, list_directory, run_shell_command, web_fetch, google_web_search]"
          echo "max_turns: 40"
        else
          echo "max_turns: 80"
          echo "timeout_mins: 30"
        fi
      fi
      echo "---"
      body "$src" | sed "s#<AGENT_SKILLS>#$ROOT#g"
    } > "$out"
  done
  say "  wrote $(ls "$ROOT"/agents/*.md | wc -l | tr -d ' ') agents into $dest"
}

remove_agents() { # dest_dir
  for src in "$ROOT"/agents/*.md; do run rm -f "$1/$(fm "$src" name).md"; done
  say "  removed agents from $1"
}

merge_guard() { # host settings_file remove(0/1)
  local host=$1 file=$2 remove=$3
  [[ $dry == 1 ]] && { echo "  would: $( [[ $remove == 1 ]] && echo remove || echo add ) guard hook in $file"; return; }
  mkdir -p "$(dirname "$file")"
  [[ -f $file ]] && cp "$file" "$file.bak-agent-skills"
  HOST=$host FILE=$file REMOVE=$remove GUARD="$ROOT/scripts/guard.js" node -e '
    const fs = require("fs");
    const { HOST, FILE, REMOVE, GUARD } = process.env;
    const s = fs.existsSync(FILE) && fs.readFileSync(FILE, "utf8").trim() ? JSON.parse(fs.readFileSync(FILE, "utf8")) : {};
    const ev = HOST === "claude" ? "PreToolUse" : "BeforeTool";
    const matcher = HOST === "claude" ? "Bash" : "run_shell_command";
    const command = `node "${GUARD}" --host ${HOST}`;
    s.hooks = s.hooks || {};
    const groups = (s.hooks[ev] || []).filter(g => !(g.hooks || []).some(h => (h.command || "").includes("guard.js") && (h.command || "").includes("--host")));
    if (REMOVE !== "1") groups.push({ matcher, hooks: [{ type: "command", command, timeout: HOST === "claude" ? 10 : 10000 }] });
    if (groups.length) s.hooks[ev] = groups; else delete s.hooks[ev];
    if (!Object.keys(s.hooks).length) delete s.hooks;
    fs.writeFileSync(FILE, JSON.stringify(s, null, 2) + "\n");
  '
  say "  $( [[ $remove == 1 ]] && echo removed || echo installed ) guard hook in $file"
}

block_text() {
  printf '%s\n' "AGENT_SKILLS is installed at $ROOT. In any skill, <AGENT_SKILLS> means that path." "@$ROOT/core/AGENTS.md"
}

do_host() { # host home_dir context_file
  local host=$1 home=$2 ctx=$3
  say "$host:"
  if [[ $uninstall == 1 ]]; then
    unlink_skills "$home/skills"; remove_agents "$home/agents"; write_block "$home/$ctx" ""
    say "  removed core block from $home/$ctx"
    [[ -f $home/settings.json ]] && merge_guard "$host" "$home/settings.json" 1
    return
  fi
  link_skills "$home/skills"
  gen_agents "$host" "$home/agents"
  write_block "$home/$ctx" "$(block_text)"; say "  core rules imported in $home/$ctx"
  [[ $guard == 1 ]] && merge_guard "$host" "$home/settings.json" 0
  return 0
}

chmod +x "$ROOT"/scripts/*.sh 2>/dev/null || true
[[ $want_claude == 1 ]] && do_host claude "$HOME/.claude" CLAUDE.md
[[ $want_gemini == 1 ]] && do_host gemini "$HOME/.gemini" GEMINI.md
if [[ $want_agy == 1 ]]; then
  say "antigravity:"
  if [[ $uninstall == 1 ]]; then unlink_skills "$HOME/.gemini/antigravity-cli/skills"
  else link_skills "$HOME/.gemini/antigravity-cli/skills"; say "  core rules: loaded through each project's AGENTS.md (run setup-project)"; fi
fi

if [[ $uninstall == 0 ]]; then
  echo
  echo "Done. Restart your CLI sessions (and T3 Code) to load the changes."
  echo "Next: scripts/doctor.sh checks tools and model ids."
fi
