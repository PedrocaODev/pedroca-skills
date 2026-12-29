---
name: setup-pedroca-skills
description: Onboard a repository to Pedroca Skills (`config/akashic.toml`, OKF v0.2 vault, `AGENTS.md`, and global hygiene).
disable-model-invocation: true
---

# Setup Pedroca Skills

Onboard this repository to the Pedroca Skills framework and scaffold the per-repository configuration:

1. **Akashic OKF v0.2 Vault Configuration** (`config/akashic.toml`) — establishes `docs/` as the default local artifact store (`vault.path = "docs"`), creates `docs/adr/`, `docs/specs/`, and `docs/tickets/`, and configures OKF v0.2 lint rules (`L001`-`L012`).
2. **Akashic MCP Server Verification & Invariants** — explains why `akashic-mcp` must be enabled and verified, guiding the active harness to enforce it via native lifecycle hooks or fallback workspace rules (`AGENTS.md`) and Git `pre-commit` hooks.
3. **External Tracker & Docs Adapters (Opt-in)** — defaults to the local Akashic Vault (`docs/`); offers opt-in adapters for external issue trackers (GitHub Issues, GitLab, Linear, Jira) and documentation tools (Notion, Confluence) only when explicitly requested.
4. **Agent Guidelines Integration** — records the workflow spine and artifact pointers in `AGENTS.md` or `CLAUDE.md`.
5. **Substrate Readiness Checklist** — confirms the toolchain, test wall, feedback loop, and security boundary before autonomous Execution Modes (Ralph Loops) are enabled.
6. **Global Harness Hygiene & Skill Packs** — keeps global instruction files slim, moves heavy MCP servers to on-demand profiles, partitions global skills into a core set plus per-repo packs, and wires deterministic safety hooks.

---

## Process

### 1. Initialize Akashic Vault & Config

Run the deterministic OKF bootstrapper script:

```bash
python3 setup-pedroca-skills/scripts/okf_bootstrap.py init-config --repo-root . --vault-path docs
```

This creates `config/akashic.toml`:

```toml
[vault]
path = "docs"
db_path = ".akashic/vault_index.db"
okf_version = "0.2"

[lint]
enabled_rules = ["L001", "L002", "L003", "L004", "L005", "L006", "L007", "L008", "L009", "L010", "L011", "L012"]
strict_forward_only = true

[lint.custom_fields.artifact]
required = false
type = "string"
allowed_values = ["adr", "spec", "ticket"]
applies_to = ["decision", "architecture", "guide"]

[workflow]
default_spine = ["align-with-docs", "to-spec", "to-tickets", "herdr-orchestration", "implement", "code-review"]

[workflow.tracker]
adapter = "vault"
tickets_dir = "docs/tickets"

[workflow.review]
adapter = "vault"
remote = "origin"
base_branch = "main"

[workflow.docs]
adapter = "vault"
specs_dir = "docs/specs"
adr_dir = "docs/adr"
```

And ensures `docs/adr/`, `docs/specs/`, and `docs/tickets/` exist.

---

### 2. Akashic MCP Invariant & Harness Configuration

#### The "Why"
The Pedroca Skills workflow spine relies on deterministic, machine-readable code and knowledge graphs:
- **Code Graph (`akashic graph`)**: High-speed symbol resolution, blast-radius analysis before refactoring, and dependency-tree exploration without dumping thousands of lines into LLM contexts.
- **Knowledge Vault** — Store decisions and architecture in OKF v0.2. Validate typed relations (`depends_on`, `supported_by`, `supersedes`) with `akashic lint --strict --json`. Require exit zero and top-level `valid: true`.

#### Harness Integration
Rather than injecting ad-hoc checks into individual skills, configure enforcement natively in your coding harness:
- **Harnesses with MCP configuration (e.g. Claude Code, Cursor, Codex, Antigravity CLI)**: Ensure the `akashic` MCP server is registered in your harness settings:
  ```json
  {
    "mcpServers": {
      "akashic": {
        "command": "akashic",
        "args": ["mcp"]
      }
    }
  }
  ```
- **Session hooks** — Check that `akashic` is available. For strict lint, require exit zero and a top-level JSON field `valid` equal to `true`.
- **Workspace rules** — In the root `AGENTS.md`, describe when to query `akashic graph` and how to evaluate the `akashic lint --strict --json` report.
- **Git pre-commit hook** — Apply the same check to `akashic lint --strict --json` on the staged Vault.
- **Tool Budget per Execution Role**: Every MCP server attached to an agent loads its tool schemas into context on every turn. Register MCP servers (`akashic`, `context7`, `rea`) only on Discovery Role agents (`oracle`, `librarian`, `research`, `council`). Give Act Role agents (`fixer`, `craftsman`, Ralph Loop workers) `read`, `write`, `edit`, and `bash` only; they reach the graph through the CLI (`akashic graph query|explain|blast-radius`). Give Verify Role agents (`runner`, `code-review`, `evaluator`) the same set without mutating tools. Use the harness's native mechanism (agent-definition `tools:` lists, per-agent MCP configuration, Plan/Act mode).

---

### 3. Artifact Bootstrapper CLI Reference

The deterministic helper `setup-pedroca-skills/scripts/okf_bootstrap.py` is available for both agents and humans to scaffold artifacts that adhere strictly to OKF v0.2:

#### Bootstrap an ADR
```bash
python3 setup-pedroca-skills/scripts/okf_bootstrap.py adr \
  --slug init \
  --title "Initialize Architecture" \
  --number 1 \
  --status active \
  --supersedes "../adr/0000-old.md"
```
Generates `docs/adr/0001-init.md` with:
- `id: adr-0001-init`
- `type: Decision`
- `artifact: adr`

#### Bootstrap a Specification
```bash
python3 setup-pedroca-skills/scripts/okf_bootstrap.py spec \
  --topic user-auth \
  --title "User Authentication Specification" \
  --status active \
  --depends-on "../adr/0001-init.md"
```
Generates `docs/specs/user-auth.md` with:
- `id: spec-user-auth`
- `type: Architecture`
- `artifact: spec`

#### Bootstrap a Ticket
```bash
python3 setup-pedroca-skills/scripts/okf_bootstrap.py ticket \
  --topic user-auth \
  --slug jwt-tokens \
  --ticket-num 1 \
  --title "Implement JWT Token Generation" \
  --status active \
  --supported-by "../../specs/user-auth.md" \
  --depends-on "./00-setup.md"
```
Generates `docs/tickets/user-auth/01-jwt-tokens.md` with:
- `id: ticket-01-jwt-tokens`
- `type: Architecture`
- `artifact: ticket`

---

### 4. External Tracker, Review, and Docs Adapters (Opt-in)

The framework defaults to the local vault (`adapter = "vault"`). If your team explicitly requests external issue tracking, code review hosting, or document management:

- **Review Adapters (`[workflow.review]`)**:
  - `adapter = "gerrit"`: Formats review submissions as standard Git commit messages (`Change-Id: I...`, `Bug: <KEY>`) delivered via `git review` or `git push origin HEAD:refs/for/<base_branch>`.
  - `adapter = "github"`: Uses the GitHub CLI (`gh pr create`).
  - `adapter = "gitlab"`: Uses the GitLab CLI (`glab mr create`).
  - `adapter = "vault"`: Conventional commits and local handoff receipts (`/tmp/handoff-*.md`).
  - Options include `remote = "origin"` and `base_branch = "main"` (or `"master"`).

- **Tracker Adapters (`[workflow.tracker]`)**:
  - **GitHub Issues**: Set `[workflow.tracker] adapter = "github"`. Skills will use the `gh` CLI for ticket creation and triage.
  - **GitLab Issues**: Set `[workflow.tracker] adapter = "gitlab"`. Skills will use the `glab` CLI.
  - **Linear / Jira**: Set `[workflow.tracker] adapter = "linear"` or `"jira"`. Specify team IDs and ticket prefix mapping.

- **Docs Adapters (`[workflow.docs]`)**:
  - **Notion / Confluence**: Set `[workflow.docs] adapter = "notion"` or `"confluence"`.

#### Enterprise Decoupled Setup: Gerrit + Jira Example

Real production environments frequently decouple code review hosting (Gerrit) from issue tracking (Jira). Configure `config/akashic.toml`:

```toml
[workflow.review]
adapter = "gerrit"
remote = "origin"
base_branch = "main"

[workflow.tracker]
adapter = "jira"
project_key = "PROJ"
tickets_dir = "docs/tickets"
```

In this setup, `pr` coordinates two distinct deliverables:
1. **Package A (Git Review)**: Clean Gerrit commit message with imperative summary, architectural diff-sketch, `Bug: PROJ-123`, and `Change-Id: I...`.
2. **Package B (Tracker Evidence)**: Rich Jira comment with Before/After test runs, visual evidence, risk profile, and Gerrit change link.

---

### 5. Update Agent Guidelines

Add the Pedroca Skills section to `AGENTS.md` (or `CLAUDE.md`):

```markdown
## Pedroca Skills & Akashic Spine

This repository uses the Pedroca Skills framework:
- **Engineering lifecycle** — Research → Plan → Implement → Verify. Check sources and intent, plan acceptance checks, make the change, then evaluate the final result against those checks.
- **Default Spine**: `align-with-docs` -> `to-spec` -> `to-tickets` -> `herdr-orchestration` -> `implement` -> `code-review`.
- Use `herdr-orchestration` for multiple Lanes. A single Ticket can go directly to `implement`. Stop at the requested phase for a partial task.
- **Artifact Store**: OKF v0.2 in `docs/` (`docs/adr/`, `docs/specs/`, `docs/tickets/<topic>/`).
- **Scaffolding**: Deterministic scaffolding via `python3 setup-pedroca-skills/scripts/okf_bootstrap.py {adr,spec,ticket}`.
- **Integrity Gate** — Run `akashic lint --strict --json`. Require exit zero and top-level `valid: true`.
- **Architecture & Symbol Queries**: Query `.akashic/code_graph.db` using the `akashic graph` CLI before wide codebase reads; Discovery Role agents may use the `akashic` MCP tools instead.
- **Context hygiene** — Small changes can stay in one session. Reassess near 40% context use. Preserve findings, decisions and evidence before a handoff or reset.
- **Verification** — Keep focused tests in Implement. In Verify, run the project gate and report the command, checked state, results and gaps. Require independent acceptance and human review of the diff and test seams before merge.
```

Keep this section short. When an agent repeats a mistake, prefer a lint rule, test, or directory rule over a new line here (see step 6).

---

### 6. Substrate Readiness Checklist

Agent reliability comes mostly from the substrate the agent runs on. Before you enable Ralph Loops or other unattended Execution Modes, confirm each item and report the ones that fail:

1. **Reproducible toolchain** — one pinned, documented command installs the toolchain and one runs the build (`mise`, `nix`, `uv`, lockfile, or devcontainer). Agent, CI, and human run the same commands.
2. **Fast deterministic test wall** — the test gate runs locally without network flakiness, is fast enough to run on every iteration, and its failures can be compacted to exit status plus failing diagnostics. A repository that fails this item is not eligible for Ralph Loops.
3. **Lehrwerkstatt feedback** — every recurring agent mistake becomes a durable artifact the next run reads: a lint rule, a test, a directory rule, or a skill edit. The debugging trail stays in shared artifacts (Vault, PR threads), not in private chat.
4. **Active un-learning** — when guidance is reversed, the successor ADR declares `supersedes` and the predecessor gets `status: superseded`. Guidance retired with no successor gets `status: deprecated`. OKF has no `archived` status.
5. **Lethal Trifecta broken** — no agent run combines private data, untrusted content (issue text, fetched pages, third-party binaries), and an external network channel. Remove at least one of the three at the OS or network layer (sandbox, allow-list proxy, credential replacement), not with a prompt instruction.

---

### 7. Global Harness Hygiene & Skill Packs

Global instruction files, global skill catalogs, and global MCP server configs are loaded on every turn across every repository. Keep that fixed startup budget lean so sessions stay out of the **Dumb Zone** (ADR-0002, ADR-0003):

1. **Two-Axis Skill Placement (`disable-model-invocation: true` + `scripts/agent_skill_pack.py`):**
   - **User-invoked slash commands (`disable-model-invocation: true`):** Keep globally in `~/.agents/skills/` — they load **0 prompt tokens** in compliant harnesses while remaining one `/<name>` keystroke away in every repository (`ask-pedroca`, `babysit-pr`, `to-spec`, `to-tickets`, `triage`, `research`, `retro`, `setup-pedroca-skills`, `stress-test`, `teach`, `wayfinder`, etc.).
   - **Model-invocable core skills:** Keep these 16 skills in `~/.agents/skills/` for use across repositories. `align-with-docs` calls `align-intent` and uses `domain-modeling`. Keep all three available to the model.
     - `akashic-cli`, `align-intent`, `align-with-docs`, `asd-ste100`, `code-review`, `context7-mcp`, `diagnosing-bugs`, `domain-modeling`, `handoff`, `herdr`, `herdr-orchestration`, `implement`, `pr`, `tdd`, `verification-planning`, `writing-for-agents`.
   - **Model-invocable domain packs:** Store domain-specific skills that agents *should* auto-load inside matching repositories (`android`, `aws`, `design`, `engineering-extra`) under `~/.agents/skill-packs/` so they cost 0 tokens outside those repos and link them per repository only where needed:
     ```bash
     python3 setup-pedroca-skills/scripts/agent_skill_pack.py list
     python3 setup-pedroca-skills/scripts/agent_skill_pack.py link android /path/to/repo
     python3 setup-pedroca-skills/scripts/agent_skill_pack.py unlink android /path/to/repo
     ```
2. **On-Demand MCP Profiles:**
   - Remove heavy domain MCP servers (such as `rea` or `aws-mcp`) from global harness configs (`~/.claude.json`, `~/.gemini/config/mcp_config.json`).
   - Store them as `0600` opt-in profiles under `~/.agents/mcp-profiles/*.json` and load them per session (`claude --mcp-config ~/.agents/mcp-profiles/claude-rea.json`) or via a repository `.mcp.json`.
3. **Slim Global Instructions & Harness Isolation:**
   - Keep `~/.agents/AGENTS.md` to `<= 60` lines of cross-harness rules only (Main Clauses, Instruction Precedence, Engineering lifecycle, 2-Attempt Verification Gate, Tooling Hygiene, Communication).
   - Keep harness-specific deltas (Claude Code inference/subagent routing in `~/.claude/CLAUDE.md`, Antigravity Hydrogen routing in `~/.gemini/GEMINI.md`) isolated so Claude-only rules do not leak into Codex or OpenCode.
   - Move large domain rule blocks (such as AWS Agent Toolkit guidance) into on-demand skills (`~/.agents/skill-packs/aws/aws-core/SKILL.md`).
4. **Global Safety Hooks & Quota Defaults (`scripts/pretool_safety_guard.sh`):**
   - Wire `pretool_safety_guard.sh` on `PreToolUse` (`Bash`) alongside `stop_verify_gate.sh` (`Stop`, opt-in via `CLAUDE_VERIFY_ON_STOP=1`) and Herdr's `SessionStart` state hook.
   - Default routine interactive coding sessions to a balanced workhorse model (`sonnet`) while keeping `code-reviewer` and `Plan` on frontier reasoning (`opus`) and `runner`/`librarian` on fast tiers (`haiku`).
5. **Measure Global Budget (`scripts/verify_global_budget.sh`):**
   - Snapshot before global edits and verify reductions deterministically without printing env or secret values:
     ```bash
     bash setup-pedroca-skills/scripts/verify_global_budget.sh --json
     ```
