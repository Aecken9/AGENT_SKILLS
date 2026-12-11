#!/usr/bin/env bash
# Check every skill and agent file against the rules both CLIs share:
# frontmatter with only name and description, name matching the folder,
# a description under 1024 characters, and links to files that exist.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0
YAML_OK=$(python3 -c 'import yaml' 2>/dev/null && echo 1)
err() { echo "FAIL $*"; fail=1; }

for dir in "$ROOT"/skills/*/; do
  s=$(basename "$dir"); f="$dir/SKILL.md"
  [[ -f $f ]] || { err "$s: no SKILL.md"; continue; }
  [[ $(head -1 "$f") == "---" ]] || err "$s: must start with --- frontmatter"
  keys=$(awk 'NR==1{next} /^---$/{exit} /^[a-zA-Z_-]+:/{sub(/:.*/,"");print}' "$f" | tr '\n' ' ')
  [[ $keys == "name description " ]] || err "$s: frontmatter keys must be exactly 'name description', got '$keys'"
  name=$(awk 'NR==1{next} /^---$/{exit} /^name:/{sub(/^name: */,"");print}' "$f")
  [[ $name == "$s" ]] || err "$s: name '$name' does not match folder"
  [[ $s =~ ^[a-z0-9-]+$ ]] || err "$s: folder must be lowercase letters, digits, hyphens"
  desc=$(awk 'NR==1{next} /^---$/{exit} /^description:/{sub(/^description: */,"");print}' "$f")
  [[ $desc == \"*\" ]] || err "$s: description must be a double-quoted string (an unquoted ': ' breaks YAML parsers)"
  if [[ -n $YAML_OK ]]; then
    python3 -I -c 'import sys,yaml; t=open(sys.argv[1]).read().split("---")[1]; d=yaml.safe_load(t); assert set(d)=={"name","description"}' "$f" 2>/dev/null || err "$s: frontmatter is not valid YAML"
  fi
  (( ${#desc} >= 40 && ${#desc} <= 1024 )) || err "$s: description is ${#desc} chars (want 40-1024)"
  # relative markdown links inside the skill must resolve
  while IFS= read -r link; do
    [[ -e "$dir/$link" ]] || err "$s: broken link $link"
  done < <(grep -oE '\]\((references|scripts|assets)/[^)#]+' "$f" | sed 's/](//')
  lines=$(wc -l < "$f"); (( lines <= 400 )) || err "$s: SKILL.md is $lines lines; move detail into references/"
done

for f in "$ROOT"/agents/*.md; do
  for k in name role readonly description; do
    grep -qE "^$k: " "$f" || err "$(basename "$f"): missing $k"
  done
  role=$(awk -F': *' '$1=="role"{print $2;exit}' "$f")
  grep -qE "^$role:" "$ROOT/config/models.conf" || err "$(basename "$f"): role '$role' not in models.conf"
done

# every role line is "role: vendor model"
while IFS= read -r line; do
  [[ $line =~ ^[a-z]+:\ (claude|gemini)\ [^[:space:]]+$ ]] || err "models.conf: '$line' must be 'role: claude|gemini <model-id>'"
done < <(grep -E '^[a-z]+:' "$ROOT/config/models.conf")

# every skill the go router names in its playbooks must exist
for s in $(grep -oE '\*\*[a-z0-9-]+\*\*' "$ROOT/skills/go/SKILL.md" | tr -d '*' | sort -u); do
  [[ -d $ROOT/skills/$s ]] || err "go: names missing skill '$s'"
done

[[ $fail == 0 ]] && echo "All $(ls -d "$ROOT"/skills/*/ | wc -l | tr -d ' ') skills and $(ls "$ROOT"/agents/*.md | wc -l | tr -d ' ') agents valid."
exit $fail
