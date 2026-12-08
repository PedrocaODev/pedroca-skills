#!/usr/bin/env bash
set -euo pipefail

TARGET_HOME="${HOME}"
JSON_MODE=0

usage() {
  cat <<'EOF'
Usage: verify_global_budget.sh [--home <dir>] [--json]

Measures global agent instruction sizes, skill count, global MCP server keys,
and active Claude Code hook keys. Never prints env or secret values.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --home)
      TARGET_HOME="$2"
      shift 2
      ;;
    --json)
      JSON_MODE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

TARGET_HOME="${TARGET_HOME%/}"

python3 - "$TARGET_HOME" "$JSON_MODE" <<'PY'
import json
import os
import sys

target_home = sys.argv[1]
json_mode = sys.argv[2] == "1"

instruction_rel_paths = [
    ".agents/AGENTS.md",
    ".gemini/GEMINI.md",
    ".claude/CLAUDE.md",
    ".codex/AGENTS.md",
    ".config/opencode/AGENTS.md",
]

instructions = {}
for rel in instruction_rel_paths:
    full = os.path.join(target_home, rel)
    is_symlink = os.path.islink(full)
    target = os.readlink(full) if is_symlink else None
    exists = os.path.exists(full)
    if exists and os.path.isfile(full):
        with open(full, "rb") as f:
            data = f.read()
        byte_count = len(data)
        line_count = data.count(b"\n")
        if byte_count > 0 and not data.endswith(b"\n"):
            line_count += 1
    else:
        byte_count = 0
        line_count = 0
    instructions[f"~/{rel}"] = {
        "exists": exists,
        "is_symlink": is_symlink,
        "symlink_target": target,
        "lines": line_count,
        "bytes": byte_count,
    }

skills_dir = os.path.join(target_home, ".agents/skills")
skill_total = 0
skill_dirs = 0
skill_symlinks = 0
skill_model_invocable = 0
skill_user_invoked_only = 0
if os.path.isdir(skills_dir):
    for name in sorted(os.listdir(skills_dir)):
        if name.startswith("."):
            continue
        full = os.path.join(skills_dir, name)
        skill_total += 1
        if os.path.islink(full):
            skill_symlinks += 1
        elif os.path.isdir(full):
            skill_dirs += 1
        skill_md = os.path.join(full, "SKILL.md")
        user_only = False
        if os.path.isfile(skill_md):
            with open(skill_md, "r", encoding="utf-8", errors="ignore") as f:
                lines = f.read().splitlines()
            if lines and lines[0].strip() == "---":
                for line in lines[1:]:
                    if line.strip() == "---":
                        break
                    if line.strip().lower() == "disable-model-invocation: true":
                        user_only = True
                        break
        if user_only:
            skill_user_invoked_only += 1
        else:
            skill_model_invocable += 1

def read_mcp_keys(rel_path):
    full = os.path.join(target_home, rel_path)
    if not os.path.isfile(full):
        return []
    with open(full, "r", encoding="utf-8") as f:
        data = json.load(f)
    servers = data.get("mcpServers")
    if isinstance(servers, dict):
        return sorted(servers.keys())
    return []

claude_mcp = read_mcp_keys(".claude.json")
gemini_mcp = read_mcp_keys(".gemini/config/mcp_config.json")

settings_path = os.path.join(target_home, ".claude/settings.json")
hook_keys = []
if os.path.isfile(settings_path):
    with open(settings_path, "r", encoding="utf-8") as f:
        settings = json.load(f)
    hooks = settings.get("hooks")
    if isinstance(hooks, dict):
        hook_keys = sorted(hooks.keys())

report = {
    "instructions": instructions,
    "skills": {
        "total": skill_total,
        "directories": skill_dirs,
        "symlinks": skill_symlinks,
        "model_invocable": skill_model_invocable,
        "user_invoked_only": skill_user_invoked_only,
    },
    "mcp_servers": {
        "claude": claude_mcp,
        "gemini": gemini_mcp,
    },
    "claude_hooks": {
        "count": len(hook_keys),
        "keys": hook_keys,
    },
}

if json_mode:
    print(json.dumps(report, indent=2, sort_keys=True))
else:
    print("Global Context-Budget Metrics")
    print("=============================")
    print("Instruction Files:")
    for k, v in report["instructions"].items():
        sym = f" -> {v['symlink_target']}" if v["is_symlink"] else ""
        status = f"{v['lines']} lines, {v['bytes']} bytes" if v["exists"] else "MISSING"
        print(f"  {k}: {status}{sym}")
    print(
        f"Global Skills (~/.agents/skills/): {skill_total} total "
        f"({skill_model_invocable} model-invocable, {skill_user_invoked_only} user-invoked-only; "
        f"{skill_dirs} dirs, {skill_symlinks} symlinks)"
    )
    print(f"Claude MCP Servers (~/.claude.json): {', '.join(claude_mcp) if claude_mcp else '(none)'}")
    print(f"Gemini MCP Servers (~/.gemini/config/mcp_config.json): {', '.join(gemini_mcp) if gemini_mcp else '(none)'}")
    print(f"Claude Active Hooks (~/.claude/settings.json): {len(hook_keys)} ({', '.join(hook_keys) if hook_keys else 'none'})")
PY
