#!/usr/bin/env bash
# Silent-on-pass verification gate (12-Factor Agents, Factor 9: compact errors).
#
# Copy this file to `tools/verify.sh` in the target repository, then edit only the
# block between the BEGIN STEPS and END STEPS markers.
#
# Output contract:
#   exit 0     One line: `VERDICT: PASSED (<n> steps)`.
#   exit != 0  `VERDICT: FAILED step=<name> exit=<code>`, then the first failing block of
#              that step (at most VERIFY_MAX_LINES lines), then the path of the full log.
# Steps run in order. The first failing step stops the run.
#
# Environment:
#   VERIFY_MAX_LINES      Maximum lines in the failure excerpt (default: 60).
#   VERIFY_LOG_DIR        Directory for full step logs (default: ${TMPDIR:-/tmp}/verify-<repo>-<uid>).
#   VERIFY_FAIL_PATTERN   Extended regex that marks the start of a failing block.

set -uo pipefail

VERIFY_MAX_LINES="${VERIFY_MAX_LINES:-60}"
VERIFY_FAIL_PATTERN="${VERIFY_FAIL_PATTERN:-FAIL|ERROR|[Ee]rror(\[|:)|Traceback|panicked|Exception|AssertionError|^not ok}"
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
VERIFY_LOG_DIR="${VERIFY_LOG_DIR:-${TMPDIR:-/tmp}/verify-$(basename "$ROOT")-$(id -u)}"
STEP_COUNT=0

# Print the first failing block of a log: from 3 lines before the first failure-pattern
# match, capped at VERIFY_MAX_LINES. Without a match, print the last VERIFY_MAX_LINES lines.
compact() {
  local log="$1" clean start total
  clean="$(sed -E 's/\x1b\[[0-9;]*[A-Za-z]//g' "$log")"
  total="$(printf '%s\n' "$clean" | wc -l)"
  start="$(printf '%s\n' "$clean" | grep -n -m1 -E -- "$VERIFY_FAIL_PATTERN" | cut -d: -f1)"
  if [ -n "$start" ]; then
    start=$((start > 3 ? start - 3 : 1))
  else
    start=$((total > VERIFY_MAX_LINES ? total - VERIFY_MAX_LINES + 1 : 1))
  fi
  printf '%s\n' "$clean" | tail -n "+$start" | head -n "$VERIFY_MAX_LINES"
  if [ $((total - start + 1)) -gt "$VERIFY_MAX_LINES" ]; then
    echo "[excerpt capped at $VERIFY_MAX_LINES lines]"
  fi
}

# step <name> <command> [args...]: run one check from the repository root.
step() {
  local name="$1"
  shift
  local log="$VERIFY_LOG_DIR/$name.log"
  STEP_COUNT=$((STEP_COUNT + 1))
  mkdir -p "$VERIFY_LOG_DIR"
  (cd "$ROOT" && "$@") >"$log" 2>&1
  local code=$?
  if [ "$code" -ne 0 ]; then
    echo "VERDICT: FAILED step=$name exit=$code"
    compact "$log"
    echo "full log: $log"
    exit "$code"
  fi
}

# Akashic can exit successfully with an invalid report. pipefail also catches CLI errors.
verify_vault() {
  akashic lint --strict --json "$@" | python3 -c '
import json, sys
try:
    report = json.load(sys.stdin)
except ValueError:
    sys.exit("Invalid Akashic JSON report")
if not isinstance(report, dict) or report.get("valid") is not True:
    print(json.dumps(report, indent=2))
    sys.exit("Akashic did not confirm vault validity")
'
}

# --- BEGIN STEPS (edit for this repository) ---
# Generated from skills/spine/herdr-orchestration/scripts/verify_template.sh.
# Prefer a worktree .venv: sandboxed (read-only, offline) runs cannot populate the uv cache.
if [ -x "$ROOT/.venv/bin/python" ] && "$ROOT/.venv/bin/python" -c 'import pytest, yaml' >/dev/null 2>&1; then
  PYTEST=("$ROOT/.venv/bin/python" -m pytest)
elif python3 -c 'import pytest, yaml' >/dev/null 2>&1; then
  PYTEST=(python3 -m pytest)
else
  PYTEST=(uvx --with pyyaml pytest)
fi
step tests "${PYTEST[@]}" tests/ -q
step vault verify_vault --vault docs
# --- END STEPS ---

if [ "$STEP_COUNT" -eq 0 ]; then
  echo "VERDICT: FAILED step=none exit=1"
  echo "No verification steps are configured. Edit the STEPS block in $0."
  exit 1
fi
echo "VERDICT: PASSED ($STEP_COUNT steps)"
