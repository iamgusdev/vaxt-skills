#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
errors=0

for skill_dir in "$ROOT_DIR"/skills/*; do
  [ -d "$skill_dir" ] || continue
  skill_file="$skill_dir/SKILL.md"
  if [ ! -f "$skill_file" ]; then
    echo "ERROR: Missing SKILL.md in $skill_dir"
    errors=$((errors + 1))
    continue
  fi

  if ! awk 'NR==1 && $0=="---" {in_fm=1; next} in_fm && $0=="---" {found_end=1; exit} END {exit !found_end}' "$skill_file"; then
    echo "ERROR: Invalid or missing YAML frontmatter in $skill_file"
    errors=$((errors + 1))
  fi

  if ! grep -Eq '^name:[[:space:]]*[a-z0-9-]+$' "$skill_file"; then
    echo "ERROR: Missing or invalid lowercase-hyphenated name in $skill_file"
    errors=$((errors + 1))
  fi

  if ! grep -Eq '^description:' "$skill_file"; then
    echo "ERROR: Missing description in $skill_file"
    errors=$((errors + 1))
  fi

  while IFS= read -r link; do
    target="${link#](./}"
    target="${target%)}"
    if [ ! -e "$skill_dir/$target" ]; then
      echo "ERROR: Broken relative link './$target' in $skill_file"
      errors=$((errors + 1))
    fi
  done < <(grep -oE '\]\(\./[^)]+\)' "$skill_file" || true)

  echo "OK: $skill_file"
done

if [ "$errors" -gt 0 ]; then
  echo "Validation failed with $errors error(s)."
  exit 1
fi

echo "All skills validated successfully."
