#!/usr/bin/env bash
# Run every offline workflow suite in parallel (no model/API calls) and print one line per suite.
# Each suite keeps the real tree clean, so they can share the working copy.
# test-codex-delegate needs a clean tree (it runs the real wrapper): commit your edits first.
# Usage: bash scripts/test-all.sh    Exit: 0 when every suite passes, 1 otherwise.
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
logs="$(mktemp -d)"
trap 'rm -rf "$logs"' EXIT
suites=(validate-workflow)
for t in scripts/test-*.sh; do
  name="$(basename "$t" .sh)"
  [[ "$name" == test-all ]] || suites+=("$name")
done
before="$(git status --porcelain --untracked-files=normal)"
pids=()
for s in "${suites[@]}"; do
  bash "scripts/$s.sh" > "$logs/$s.log" 2>&1 &
  pids+=("$!")
done
failed=0
i=0
for s in "${suites[@]}"; do
  if wait "${pids[$i]}"; then
    echo "PASS  $s"
  else
    echo "FAIL  $s (exit $?); last lines:"
    tail -n 15 "$logs/$s.log" | sed 's/^/      /'
    failed=1
  fi
  i=$((i + 1))
done
if [[ "$(git status --porcelain --untracked-files=normal)" != "$before" ]]; then
  echo 'FAIL  a suite changed the working tree:'; git status --short | sed 's/^/      /'
  failed=1
fi
exit "$failed"
