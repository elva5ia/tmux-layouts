#!/usr/bin/env bash
# CLI contract checks: listing, unknown layouts, missing arguments.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
UP="$ROOT/bin/tmux-up"
FAILED=0

fail() {
  printf 'FAIL %s\n' "$*"
  FAILED=$((FAILED + 1))
}

listed=$("$UP" -l)
printf '%s\n' "$listed" | grep -qx "nginx-logs" || fail "nginx-logs missing from -l"

set +e
"$UP" no-such-layout >/dev/null 2>&1
code=$?
set -e
[ "$code" -eq 1 ] || fail "unknown layout should exit 1, got $code"

set +e
"$UP" >/dev/null 2>&1
code=$?
set -e
[ "$code" -eq 2 ] || fail "missing argument should exit 2, got $code"

if [ "$FAILED" -ne 0 ]; then
  printf '%d checks failed\n' "$FAILED"
  exit 1
fi
printf 'cli checks passed\n'
