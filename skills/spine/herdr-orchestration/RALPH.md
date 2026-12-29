# Stateless Ralph Lanes and Lane Gates

Reference for unattended lanes. A Ralph lane drains one `ready-for-agent` Ticket or GitHub issue with **one fresh agent process per iteration**. Disk is the only memory: git history, the worktree, and the state directory. Use it for well-specified, test-gated work (bugfix queues, data authoring, repetitive migrations). Use an interactive `/implement` lane for exploratory work.

All scripts live in `scripts/` next to this file. Each prints its full contract with `--help` or in its header comment; that header is the source of truth for flags.

| Script | Role |
| :--- | :--- |
| `scripts/verify_template.sh` | Template for the target repo's `tools/verify.sh` (silent-on-pass gate). |
| `scripts/ralph_lane.sh` | The loop runner. |
| `scripts/sandbox_lane.sh` | Bubblewrap boundary for untrusted input. |
| `scripts/stop_verify_gate.sh` | Claude Code `Stop` hook for interactive lanes. |

## 1. Prerequisite: `tools/verify.sh`

1. Copy `scripts/verify_template.sh` to `tools/verify.sh` in the target repo and make it executable.
2. In the `STEPS` block, use one `step <name> <command>` line per check. For the Vault, use `step vault verify_vault --vault docs` with the configured Vault path.
3. Run it. A green run prints exactly `VERDICT: PASSED (<n> steps)`. A red run prints the failing step, the first failing block (at most 60 lines), and the path of the full log.

The gate is fail-closed: an empty `STEPS` block fails. This compact output (12-Factor Agents, Factor 9) is what `runner`, the Stop hook, and the next Ralph iteration receive. The full log stays on disk for on-demand reading.

## 2. Run a Ralph lane

```bash
SKILL_DIR="${HERDR_ORCHESTRATION_DIR:-$(find "${PWD}" "${HOME}/.agents/skills" -maxdepth 3 -type d -name "herdr-orchestration" 2>/dev/null | head -n 1)}"
"${SKILL_DIR}/scripts/ralph_lane.sh" --ticket docs/tickets/<topic>/<NN>-<slug>.md \
  --worktree "$WORKTREE_DIR" --session "$SESSION_ID" --lane "$LANE" --max-iterations 8
```

Preconditions the runner enforces: a clean worktree on a lane branch (not `main`/`master`), an executable `tools/verify.sh`, a `ready-for-agent` marker (Ticket text) or label (issue), and allowed paths (the Ticket's `**Allowed paths:**` line, or `--path`).

Each iteration:
1. Writes a slim worker brief: rules, allowed paths, tool budget, the previous iteration's compact failure, progress notes, and the task text fenced as data.
2. Spawns one fresh agent process with that brief on stdin.
3. Stages in-scope changes, records the Git tree and runs the verification command.
4. Commits in-scope changes to the lane branch as a checkpoint: `ralph(<lane>): iteration i/N (verify: PASSED|FAILED)`. Pre-commit hooks run and count as backpressure (except under `--sandbox`, see section 4). The runner is the only committer: it undoes commits the agent makes and feeds them back as a failure.

The run **passes** when one iteration has all of these: the agent printed `<promise>COMPLETE</promise>`, verification exited 0, no changed file is outside the allowed paths, the agent made no commits, and the clean checkpoint matches the tested Git tree. A hook that changes the tree requires fresh verification. Out-of-scope changes stay uncommitted and are fed back. After two consecutive failed verification runs, the runner records failure and stops for diagnosis. A green run resets that count. The overall `--max-iterations` limit also applies to progress without a completion promise.

The pass condition is backpressure, not proof: the agent controls the code that verification runs (tests inside the allowed paths, ignored files such as caches). The Owner diff review and the fresh-context `/code-review` stay the acceptance gate.

The brief fences the task text, progress notes, and failure output in a random per-run `data-<hex>` tag, so that text cannot close its own fence and pose as rules.

Both outcomes write the Completion Receipt (`/tmp/handoff-<session>-<lane>-result.md`) with `WORKFLOW: ralph`. `LaneOrchestrator.verify_lane_receipt` accepts `ralph` for implementation lanes. Checkpoint commits are lane-branch WIP: deliver the lane through Stage 2, a fresh-context `/code-review`, and `integrator` with `/pr`, as for any lane.

## 3. Routing and tool budget

| `--route` | Spends | Worker command |
| :--- | :--- | :--- |
| `session` (default) | The current Claude Code configuration (Claude Max login or Bedrock). | `claude -p --model sonnet` |
| `api` | Claude Platform API credits. Needs `ANTHROPIC_API_KEY`; resolve it at runtime (for example with `asm-exec`). Overrides Bedrock/Vertex settings for the worker only. | `claude -p --model claude-sonnet-5-5` (+ `--budget-usd`) |
| `gemini` | Google AI Pro through the Gemini CLI. Pass the Hydrogen model ID with `--model`. | `gemini --approval-mode yolo -p ...` |

Unattended runs on `api` or `gemini` keep the interactive Claude Max 5-hour window free for `align-with-docs`, `oracle`, and `code-review`.

The worker is slim by construction: built-in tools `Read,Edit,Write,Glob,Grep,Bash`, `--strict-mcp-config` with no MCP servers, and no session persistence. Code-graph questions go through the `akashic graph ...` CLI on demand. Keep MCP servers in discovery, architecture, and RCA sessions.

## 4. Sandbox for untrusted input

Pass `--sandbox` whenever the task text or data comes from outside the repo: GitHub issues (required; or pass `--trust-input`), third-party PR diffs, scraped HTML. `--sandbox-backend` picks the boundary; `auto` (the default) uses `ai-jail` when it is installed, else `bwrap`.

| Backend | Boundary | Agent network |
| :--- | :--- | :--- |
| `ai-jail` (preferred) | Allow-list: private home, safe-env allow-list, Landlock + seccomp. Saved `ai-jail` project policy is ignored (`--clean`). | Filtered egress to exactly the route's model API hosts plus `--sandbox-allow-host`. On `--route api` the key stays outside the jail (`--secret`): the worker sees a placeholder and the proxy adds the real key only for `api.anthropic.com`. |
| `bwrap` | Deny-list: host read-only, known credential paths and token variables hidden. | Shared and unfiltered; the API key is inside the sandbox. |

Route hosts under `ai-jail`: `api` and Claude Max use `api.anthropic.com`. Bedrock uses `bedrock-runtime`, `portal.sso`, and `oidc` in `AWS_REGION` (default `us-east-1`; add others with `--sandbox-allow-host`). `gemini` uses `generativelanguage`, `cloudcode-pa`, and `oauth2` on `googleapis.com`; that list was not tested against a live Gemini run.

On both backends the runner:

- keeps only the worktree and the state directory writable;
- runs verification with `--offline`: no network, no DNS;
- keeps the worktree's `.git` read-only (for a linked worktree, the gitfile too). It stops the run without running host-side git if git metadata changed anyway, and commits with `--no-verify`, so no agent-edited hook, `core.fsmonitor`, or git config runs on the host. Put hook checks in `tools/verify.sh`, which runs inside the sandbox;
- runs the resolved `claude` binary, not a version-manager shim (a mise shim resolves `@latest` over the network);
- gives Claude a scratch `CLAUDE_CONFIG_DIR` in the state directory, with the user `settings.json` passed read-only through `--settings` (session route). The host `~/.claude` (hooks, skills, `CLAUDE.md`) stays read-only.

Auth inside the sandbox:

- `--route api` is the cleanest option: no host credential files enter the sandbox, and under `ai-jail` the key itself stays outside.
- Bedrock needs `--sandbox-allow ~/.aws --sandbox-keep-env AWS_PROFILE`, which exposes AWS credentials read-only. The runner refuses a sandboxed Bedrock run without them. A cached SSO session that has expired cannot refresh inside the sandbox; run `aws sso login` first.
- A Claude Max login works only on `bwrap` (its `.credentials.json` is mounted read-only into the scratch dir), and a token that needs a refresh fails.
- On `--route gemini`, `~/.gemini` is writable, so an injected worker can change Gemini settings for later sessions.

Offline verification has no package downloads and a read-only home: install toolchains and dependencies before the lane starts (for Python, a `.venv` in the worktree).

For hostile input, also fetch and sanitize payloads in a separate non-LLM step (for example `akashic sanitize`) and commit them as static fixtures before the lane starts.

## 5. Stop hook for interactive lanes

`stop_verify_gate.sh` runs `tools/verify.sh`. With `config/akashic.toml`, it also requires `akashic lint --strict --json --vault docs` to exit zero and return top-level `"valid": true`. On the first failure it returns a block with compact evidence. By default it allows one correction (`STOP_GATE_MAX_BLOCKS=1`). On the next failure it releases the session with a failure message. During a Ralph iteration the loop owns the retry count.

Install it in the target repo:

1. Copy `scripts/stop_verify_gate.sh` to `tools/stop-verify-gate.sh` and make it executable.
2. Add to `.claude/settings.json` (`timeout` is in seconds):

```json
{
  "hooks": {
    "Stop": [
      { "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/tools/stop-verify-gate.sh", "timeout": 600 } ] }
    ]
  }
}
```

Register the same command under `SubagentStop` to gate subagents. Keep full verification out of `PostToolUse`: it runs after every tool call, and a fast formatter or single-file linter fits there better.
