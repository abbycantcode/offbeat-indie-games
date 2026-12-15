#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
profile="$(mktemp -d "$PWD/logs/check.XXXXXXXX")"
trap 'rm -rf "$profile"' EXIT
export XDG_DATA_HOME="$profile" OSSUARY_CHECK=1
for name in combat depth hollow journal slough survival wings native; do
  script=../../tools/${name}_checks.gd
  [[ $name != native ]] || script=../tools/native_checks.gd
  log="logs/$name.log"
  if ! timeout 120 godot --headless --path game -s "$script" >"$log" 2>&1 || grep -E 'ERROR:|^FAIL |SCRIPT ERROR' "$log"; then
    tail -40 "$log"
    exit 1
  fi
  printf '%s  %d passes\n' "$name" "$(grep -c '^PASS ' "$log")"
done
