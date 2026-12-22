#!/usr/bin/env bash
# Check that the target repository names do not appear outside the allowed places (reads HEAD).
# The names are read from sync/targets.txt. Usage: check-target-names.sh <repo root>
set -euo pipefail

root=${1:?usage: check-target-names.sh <repo root>}

mapfile -t names < <(git -C "$root" show HEAD:sync/targets.txt | grep -v '^[[:space:]]*$' || true)
if [ "${#names[@]}" -eq 0 ]; then
  echo 'sync/targets.txt has no target' >&2
  exit 1
fi

patterns=()
for name in "${names[@]}"; do
  patterns+=(-e "$name")
done

# Places where the names may appear: the list file, specs and plans (including those that move to docs/design/ later),
# the devcontainer feature reference, and the repos in the manifest delete and in its copy synced into this repository
# (remove after the first sync)
found=$(git -C "$root" grep -I -l -F "${patterns[@]}" HEAD -- . \
  ':(exclude)sync/targets.txt' \
  ':(exclude).claude/specs' \
  ':(exclude).claude/plans' \
  ':(exclude)docs/design' \
  ':(exclude).devcontainer.json' \
  ':(exclude).devcontainer-lock.json' \
  ':(exclude)files/all/.claude/shared-files.json' \
  ':(exclude).claude/shared-files.json' \
  | sed 's/^HEAD://') || true

if [ -n "$found" ]; then
  echo 'target repository names found outside the allowed places:' >&2
  printf '%s\n' "$found" >&2
  exit 1
fi
