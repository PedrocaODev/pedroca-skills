---
id: adr-0002-tool-budget-by-execution-role
title: "Tool Budget by Execution Role: Minimal Act Tools, Targeted Discovery MCP"
type: Decision
status: active
valid_from: 2026-12-07
artifact: adr
scope:
  system: pedroca-skills
  env: production
relations:
  - type: relates_to
    target: ./0001-pedroca-skills-akashic-herdr-architecture.md
tags:
  - architecture
  - adr
  - context-engineering
  - tooling
---

# Tool Budget by Execution Role: Minimal Act Tools, Targeted Discovery MCP

Every MCP server attached to an agent loads its tool schemas into context on every turn, whether or not the agent calls them. Harnesses with four tools and a prompt under 1k tokens (`pi-mono`) and stateless bash runners (`mini-swe-agent`) now match heavy custom harnesses on implementation work. Rich retrieval still pays for itself when the job is to find structure. So the tool budget is set by **Execution Role**, not by agent or by repository:

| Execution Role | Members | Tool budget |
|---|---|---|
| **Act Role** | `fixer`, `craftsman`, Ralph Loop workers, Lanes running `/implement` | `read`, `write`, `edit`, `bash`. Structural lookups go through the CLI on demand (`akashic graph query`, `akashic graph explain`, `akashic graph blast-radius`). No MCP servers attached. |
| **Verify Role** | `runner`, `code-review` reviewers, `evaluator` | The Act Role budget minus mutating tools (`read`, `bash`). No MCP servers attached. |
| **Discovery Role** | `oracle`, `librarian`, `research`, `council`, `improve-codebase-architecture`, `diagnosing-bugs` RCA | Act or Verify budget plus the targeted MCP servers the question needs (`akashic`, `context7`, `rea`). Attach only the servers the task names. |

Rules:

1. An Act Role or Verify Role prompt that needs a fact from a Discovery tool gets it in one of two ways: it runs the equivalent CLI command, or a Discovery Role subagent returns a distilled answer. It never gets the server attached.
2. A skill run by an Act Role states its structural lookups as CLI commands. A skill run by a Discovery Role can name MCP tools (`graph_god_nodes`, `graph_blast_radius`).
3. The harness decides how to enforce the budget (agent-definition `tools:` lists, per-agent MCP configuration, Plan/Act mode tool removal). `setup-pedroca-skills` records the invariant, as ADR-0001 does for `akashic` MCP verification.

## Considered Options

- **One full toolset everywhere.** Rejected. Schema weight is paid on every Act Role turn, which pushes long implementation sessions toward the context degradation threshold (ADR-0003) for no benefit.
- **Bash only everywhere.** Rejected. Graph centrality, blast radius, and up-to-date library docs are hard to rebuild from `grep` output, and Discovery Role work is where that structure earns its tokens.

## Consequences

- Specialist Subagent definitions in target harnesses must declare tool lists per role. A `fixer` that inherits the session's MCP servers does not comply.
- `akashic` must stay usable as a plain CLI (`akashic graph ...`, `akashic lint --strict`), not only as an MCP server.

Source: research note `research-2026-12-07-agentic-engineering-2026-synthesis-and-roadmap`, sections 1.7, 1.11, and 2.2 (item 1). Benchmark figures there are reported second-hand and are not verified here.
