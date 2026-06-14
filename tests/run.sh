#!/usr/bin/env bash
# Smoke tests for the layout reader and the dry-run planner.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
# shellcheck source=../lib/layouts.sh
. "$ROOT/lib/layouts.sh"

CONFIG="$ROOT/config/layouts.json"
FAILED=0

check() {  # check NAME EXPECTED ACTUAL
  local name=$1 want=$2 got=$3
  if [ "$want" = "$got" ]; then
    printf 'ok   %s\n' "$name"
  else
    printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$name" "$want" "$got"
    FAILED=$((FAILED + 1))
  fi
}

contains() {  # contains NAME NEEDLE HAYSTACK
  local name=$1 needle=$2 hay=$3
  case $hay in
    *"$needle"*) printf 'ok   %s\n' "$name" ;;
    *)
      printf 'FAIL %s\n  missing: %s\n' "$name" "$needle"
      FAILED=$((FAILED + 1))
      ;;
  esac
}

names=$(layout_names "$CONFIG")
check "layout count" "3" "$(printf '%s\n' "$names" | grep -c .)"
check "first layout" "nginx-logs" "$(printf '%s\n' "$names" | sed -n 1p)"

windows=$(layout_windows "$CONFIG" nginx-logs)
check "window count" "2" "$(printf '%s\n' "$windows" | grep -c '^W')"
check "pane count" "3" "$(printf '%s\n' "$windows" | grep -c '^P')"
want_pane=$(printf 'P\troot\t100\ttail -F access.log')
check "root pane row" "$want_pane" "$(printf '%s\n' "$windows" | sed -n 2p)"

plan=$("$ROOT/bin/tmux-up" -n nginx-logs logs)
contains "new session" "tmux new-session -d -s logs -n access" "$plan"
contains "vertical split" "tmux split-window -t logs:access -v -l 30%" "$plan"
contains "second window" "tmux new-window -t logs -n status" "$plan"

if [ "$FAILED" -ne 0 ]; then
  printf '%d checks failed\n' "$FAILED"
  exit 1
fi
printf 'all checks passed\n'
