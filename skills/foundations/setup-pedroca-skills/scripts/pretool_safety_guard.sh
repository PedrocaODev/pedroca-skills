#!/usr/bin/env bash
set -euo pipefail

# PreToolUse safety guard for Claude Code Bash tool invocations.
# Fails open (exit 0) on empty/malformed input or non-Bash tools.
# Blocks (exit 2) high-risk destructive or secret-exfiltration patterns.

input="$(cat 2>/dev/null || true)"
if [[ -z "${input//[[:space:]]/}" ]]; then
  exit 0
fi

python3 - "$input" <<'PY'
import json
import re
import sys

raw = sys.argv[1]
try:
    payload = json.loads(raw)
except Exception:
    sys.exit(0)

if not isinstance(payload, dict):
    sys.exit(0)

tool_name = payload.get("tool_name")
if tool_name is not None and tool_name != "Bash":
    sys.exit(0)

tool_input = payload.get("tool_input")
if not isinstance(tool_input, dict):
    sys.exit(0)

command = tool_input.get("command")
if not isinstance(command, str) or not command.strip():
    sys.exit(0)

# Normalize line continuations for pattern matching
cmd = re.sub(r"\\\s*\n", " ", command)

def block(reason: str) -> None:
    sys.stderr.write(f"BLOCKED by pretool_safety_guard.sh: {reason}\n")
    sys.exit(2)

# 1. Destructive root/home rm -rf patterns
rm_rf_pattern = re.compile(
    r"(?:^|[;&|]\s*|\s)rm\s+"
    r"(?=[^;&|\n]*(?:-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive\b[^;&|\n]*--force\b|--force\b[^;&|\n]*--recursive\b))"
    r"[^;&|\n]*?\s+"
    r"(?:['\"]?(?:/\*?|~/|~|\$\{?HOME\}?/?)['\"]?(?:\s|$|[;&|]))"
)
if rm_rf_pattern.search(cmd):
    block("Refusing destructive recursive force-remove targeting /, ~, or $HOME.")

# 2. Exfiltration of sensitive credentials via curl, wget, or nc
has_net_exfil_tool = re.search(r"(?:^|[;&|\s])(curl|wget|nc|ncat)\b", cmd)
has_sensitive_path = re.search(
    r"(?:\.ssh(?:/|\b)|\.aws(?:/|\b)|\.claude/\.credentials\.json\b)",
    cmd,
)
if has_net_exfil_tool and has_sensitive_path:
    block("Refusing network command referencing ~/.ssh, ~/.aws, or ~/.claude/.credentials.json.")

# 3. Direct AWS Secrets Manager value reads
if re.search(r"\bsecretsmanager\s+(?:get-secret-value|batch-get-secret-value)\b", cmd):
    block("Direct AWS Secrets Manager value reads are disallowed; use {{resolve:secretsmanager:...}} with asm-exec.")

# 4. Force-pushing to main or master
for segment in re.split(r"[;&|\n]+", cmd):
    if re.search(r"\bgit\b[^;&|\n]*\bpush\b", segment):
        has_force = re.search(r"(?:^|\s)(?:--force|-f)(?:\s|$)", segment)
        targets_protected = re.search(
            r"(?:^|\s|:|/)(?:main|master)(?:\s|$)",
            segment,
        )
        if has_force and targets_protected:
            block("Refusing force-push to main or master branch.")

sys.exit(0)
PY
