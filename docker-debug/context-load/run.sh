#!/bin/bash
# Minimal reproducer for duplicated load-build-context vertices in a multi-target
# bake where targets share the same local context but reference different context
# paths via read-only bind mounts.

set -euo pipefail
cd "$(dirname "$0")"

BUILDER="${BUILDER:-default}"
LOG="${LOG:-/tmp/bake-context-load-repro.log}"

printf '=== config ===\n'
printf '  builder: %s\n' "$BUILDER"
printf '  log:     %s\n' "$LOG"

printf '=== bake ===\n'
docker buildx bake --builder "$BUILDER" --progress=plain 2>&1 | tee "$LOG"

printf '\n=== load build context vertices ===\n'
vertices=$(awk '
  /^#[0-9]+ \[[^]]+ internal\] load build context$/ {
    line=$0
    sub(/^#[0-9]+ /, "", line)
    print line
  }
' "$LOG" | sort -u)

if [ -n "$vertices" ]; then
  printf '%s\n' "$vertices"
else
  printf '  (none)\n'
fi

count=$(printf '%s\n' "$vertices" | awk 'NF { n++ } END { print n+0 }')
printf '\ncontext load vertex count: %s\n' "$count"

if [ "$count" -gt 1 ]; then
  printf 'BUG: shared local context was loaded through multiple filtered vertices.\n'
  exit 1
fi

printf 'OK: shared local context used one load vertex.\n'
