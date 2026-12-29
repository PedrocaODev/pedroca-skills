#!/usr/bin/env bash
# Claude Code `Stop` / `SubagentStop` hook: block "done" until deterministic checks pass.
#
# Checks (run from the project root):
#   1. STOP_GATE_VERIFY (default: tools/verify.sh) exits 0.
#   2. When config/akashic.toml exists (or STOP_GATE_AKASHIC=1):
#      `akashic lint --strict --json --vault <STOP_GATE_VAULT>` exits 0 and reports "valid": true.
#
# Behavior:
#   - All checks pass: no output, exit 0 (Claude stops). The block counter resets.
#   - A check fails:   prints {"decision":"block","reason":"<compact failure>"} and exits 0,
#                      so Claude continues and receives the reason.
#   - After STOP_GATE_MAX_BLOCKS consecutive blocks (default: 1) the gate lets Claude stop
#     and prints a systemMessage, so a failure that the agent cannot fix does not loop.
#   - RALPH_ITERATION is set (a ralph_lane.sh iteration): exit 0. The loop runner owns
#     backpressure for stateless iterations.
#
# Register in .claude/settings.json (timeout is in seconds):
#   {"hooks": {"Stop": [{"hooks": [{"type": "command",
#     "command": "\"$CLAUDE_PROJECT_DIR\"/tools/stop-verify-gate.sh", "timeout": 600}]}]}}

set -uo pipefail

input="$(cat)"
[ -n "${RALPH_ITERATION:-}" ] && exit 0

field() {
  printf '%s' "$input" | python3 -c '
import json, sys
try:
    value = json.load(sys.stdin).get(sys.argv[1], "")
except Exception:
    value = ""
print(value if isinstance(value, str) else json.dumps(value))' "$1"
}

session_id="$(field session_id)"
agent_id="$(field agent_id)"
cwd="$(field cwd)"
root="${CLAUDE_PROJECT_DIR:-${cwd:-$PWD}}"
cd "$root" || exit 0

max_blocks="${STOP_GATE_MAX_BLOCKS:-1}"
state_dir="${STOP_GATE_STATE_DIR:-${TMPDIR:-/tmp}}"
# SubagentStop carries agent_id: each subagent gets its own block counter.
counter="$state_dir/stop-gate-${session_id:-unknown}${agent_id:+-$agent_id}.count"
verify_cmd="${STOP_GATE_VERIFY:-tools/verify.sh}"
vault="${STOP_GATE_VAULT:-docs}"
max_lines="${STOP_GATE_MAX_LINES:-60}"

failures=""

if [ "$verify_cmd" = "tools/verify.sh" ] && [ ! -x tools/verify.sh ]; then
  failures+="Verification command \`$verify_cmd\` is missing or not executable. Create it from herdr-orchestration/scripts/verify_template.sh."$'\n'
else
  out="$(bash -c "$verify_cmd" 2>&1)"
  code=$?
  if [ "$code" -ne 0 ]; then
    failures+="Verification failed: \`$verify_cmd\` exited $code."$'\n'
    failures+="$(printf '%s\n' "$out" | head -n "$max_lines")"$'\n'
  fi
fi

if [ -f config/akashic.toml ] || [ "${STOP_GATE_AKASHIC:-0}" = "1" ]; then
  if command -v akashic >/dev/null 2>&1; then
    lint_json="$(akashic lint --strict --json --vault "$vault" 2>/dev/null)"
    lint_code=$?
    lint_report="$(printf '%s' "$lint_json" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
except Exception:
    print("akashic lint did not return JSON")
    sys.exit(1)
if not isinstance(data, dict):
    sys.exit("Expected an Akashic JSON object")
if data.get("valid") is True:
    sys.exit(0)
for issue in data.get("issues", [])[:10]:
    print("-", json.dumps(issue, ensure_ascii=False))
sys.exit(1)')"
    if [ $? -ne 0 ] || [ "$lint_code" -ne 0 ]; then
      failures+="Vault lint failed: \`akashic lint --strict --json --vault $vault\` requires exit 0 and top-level valid=true (exit $lint_code)."$'\n'
      failures+="$lint_report"$'\n'
    fi
  else
    failures+="config/akashic.toml exists but the \`akashic\` CLI is not on PATH."$'\n'
  fi
fi

if [ -z "$failures" ]; then
  rm -f "$counter"
  exit 0
fi

count=0
[ -f "$counter" ] && count="$(cat "$counter" 2>/dev/null || echo 0)"
case "$count" in '' | *[!0-9]*) count=0 ;; esac

if [ "$count" -ge "$max_blocks" ]; then
  rm -f "$counter"
  printf '%s' "Stop gate released after $max_blocks blocked stops. Stop direct fixes and report VERDICT: FAILED with this evidence.
$failures" |
    python3 -c 'import json, sys; print(json.dumps({"systemMessage": sys.stdin.read()}))'
  exit 0
fi

mkdir -p "$state_dir"
echo $((count + 1)) >"$counter"
printf '%s' "Do not stop yet (stop gate block $((count + 1))/$max_blocks). Diagnose the failure. Revisit assumptions or criteria if needed, then rerun the checks:
$failures" | python3 -c 'import json, sys; print(json.dumps({"decision": "block", "reason": sys.stdin.read()}))'
exit 0
