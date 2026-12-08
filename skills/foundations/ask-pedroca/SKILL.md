---
name: ask-pedroca
description: Ask which skill or flow fits your situation. A workflow router over the pedroca-skills ecosystem.
disable-model-invocation: true
---

# Ask Pedroca

You do not need to memorize every skill — ask which workflow fits your current situation.

The `pedroca-skills` framework structures agentic engineering across a two-tier execution topology:
- **Tier 1 (Cross-Session / Multiplexer)**: Independent, concurrent workspaces or long-running workstreams coordinated via Herdr worktrees (`herdr-orchestration`) across isolated Git worktrees (`Lane`).
- **Tier 2 (In-Session Specialist Subagents)**: Bounded task delegation within a single workspace session using a `Specialist Subagent` (`fixer`, `craftsman`, `runner`, `integrator`, `librarian`, `evaluator`, `oracle`, `council`).

The core development lifecycle flows through the **Canonical Spine**, supported by entry **On-ramps**, ongoing **Upkeep**, architectural **Foundations**, and focused **Standalone / Utility** workflows.

---

## The Canonical Spine: Idea → Ship

The standard pipeline for designing, ticketing, implementing, and verifying features:

```text
grill-with-docs ──► to-spec ──► to-tickets ──► herdr-orchestration ──► implement ──► code-review
```

1. **`grill-with-docs`** — Requirements discovery and interview.
   Sharpen raw ideas into clear requirements through Socratic questioning within a repository working directory. Persists domain concepts into `CONTEXT.md` and records architectural decisions in `docs/adr/`.
2. **`to-spec`** — Specification synthesis.
   Synthesize the grilled conversation and domain models into a canonical `Spec` document (`docs/specs/<topic>.md`) registered in the repository's Akashic `Vault` using Open Knowledge Format (OKF v0.2).
3. **`to-tickets`** — Work breakdown and DAG compilation.
   Decompose the `Spec` into vertical tracer-bullet `Ticket` artifacts in `docs/tickets/<topic>/`. Each `Ticket` defines explicit acceptance criteria and `depends_on` blocking edges. Compiles the dependency graph into an execution DAG for orchestrating parallel work.
4. **`herdr-orchestration`** — Multi-lane coordination across isolated worktrees.
   The `Orchestrator` provisions an isolated Git worktree and Herdr workspace (`Lane`) for each independent workstream. For each `Lane`, the `Orchestrator` generates a `Kickoff Brief` (`/tmp/handoff-<session>-<lane>.md`) specifying scope, allowed paths, upstream dependencies, and Stage 1 verification commands.
5. **`implement`** — Workstream execution within a Lane.
   Executes a `Ticket` within its designated `Lane` using test-driven development (TDD). Employs in-session `Specialist Subagent` delegation (`fixer` for code modifications, `runner` for Stage 1 verification). Once Stage 1 verification passes (`VERDICT: PASSED`), the `Lane` emits a structured `Completion Receipt` (`/tmp/handoff-<session>-<lane>-result.md`).
6. **`code-review`** — Three-axis verification gate.
   Audits the diff against a fixed point across three independent axes: **Standards** (repository conventions and Fowler smell baseline), **Spec** (implementation fidelity against the originating `Spec` and `Ticket`), and **Complexity** (algorithmic time/space Big-O analysis). Ensures changes are verified before integration.

---

## On-ramps

Starting workflows that process raw inputs and merge onto the Canonical Spine:

- **Bugs, feature requests, or external contributions arriving** → **`triage`**.
  Moves raw issues and external PRs through a state machine of triage roles (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). Consults `config/akashic.toml` and `docs/tickets/` to produce durable, agent-ready briefs that feed into `implement`.
- **Hard bugs, regressions, or intermittent flakes** → **`diagnosing-bugs`**.
  A disciplined root-cause investigation flow. Refuses to theorize without first building a tight, deterministic, red-capable feedback loop that reproduces the exact symptom. Minimizes the reproduction scenario, instruments falsifiable predictions, and locks in regression tests respecting `docs/adr/` and `config/akashic.toml`. If missing architectural test seams prevent testing, it hands off to `improve-codebase-architecture`.
- **Large, foggy, or ambiguous initiatives** → **`wayfinder`**.
  Designed for greenfield efforts or massive epics too large for a single session. Charts a shared map of decision tickets in `docs/tickets/` within the `Vault`. Works decisions one at a time — producing decisions rather than code deliverables — pushing back the fog of war until the route is clear, then hands off to `to-spec`.

---

## Upkeep

Ongoing architectural hygiene and code health:

- **`improve-codebase-architecture`** — Codebase deepening and friction reduction.
  Scans the repository for shallow modules, coupling leaks, and architectural friction to improve testability and AI-navigability. Uses deterministic Akashic Code Graph tools (`graph_god_nodes`, `graph_get_community`, `graph_blast_radius`, `akashic graph surprising`) as its primary discovery step before organic file exploration. Generates an interactive visual HTML report with before/after diagrams and walks through candidate refactors via structured grilling.
- **Single-session post-mortem and environment tuning** → **`retro`**.
  Conducts a focused retrospective on a coding session (session transcript, Herdr lane handoff, or Git history). Diagnoses immediate friction, auditing navigation pointers, mechanical guardrails, reviewer standards in `CODING_STANDARDS.md`, steering files (`AGENTS.md`), tool economy, and information access to tune future agent runs.

---

## Foundations

Core configuration, domain modeling, and knowledge graph infrastructure:

- **`setup-pedroca-skills`** — Repository bootstrapping.
  Configures `config/akashic.toml`, bootstraps the OKF v0.2 `Vault` (`docs/adr/`, `docs/specs/`, `docs/tickets/`), installs required agent configs, and sets up project-level tracker bindings.
- **`domain-modeling`** — Ubiquitous language definition.
  Extracts and sharpens project domain terminology into `CONTEXT.md` and records architectural decision records in `docs/adr/`.
- **`codebase-design`** — Architectural vocabulary and principles.
  Provides a shared vocabulary (**module**, **interface**, **depth**, **seam**, **adapter**, **leverage**, **locality**) and design principles (the deletion test, interface as test surface, dual adapter rule) for creating deep modules with small interfaces.
- **`akashic-cli`** — Vault and code graph management.
  CLI and MCP toolkit for querying multi-language code graphs, validating `Vault` OKF v0.2 frontmatter via `akashic lint`, running root cause analysis (RCA), and managing embeddings.

---

## Standalone / Utility

Specialized tools and procedures that operate outside the main linear flow:

- **`grill-me`** — Stateless Socratic interview for refining plans, designs, or prose without modifying local files or creating `CONTEXT.md`.
- **`grilling`** — The underlying interview primitive driving `grill-with-docs`, `triage`, `wayfinder`, and `improve-codebase-architecture`.
- **`prototype`** — Fast, throwaway implementation to resolve state model or UI questions. Prototypes are retained on `prototype/<name>` branches as primary source artifacts.
- **`research`** — Background research agent that queries authoritative external docs and APIs, capturing findings in a cited Markdown report.
- **`resolving-merge-conflicts`** — Intent-based Git merge and rebase conflict resolution, reconciling conflicting hunks against their original commits.
- **`handoff`** — Creates a portable session-transition document (`/tmp/handoff-*.md`) for transferring state across sessions, harnesses, or directories.
- **`pr`** — Environment-agnostic commit, review submission, and evidence formatting.
  Invoked before commits, merges, PRs, MRs, or Gerrit pushes and executed via `integrator`. Prepares coordinated delivery packages decoupling code review hosting (Gerrit changes, GitHub PRs, GitLab MRs, local Vault) from project management and verification tracking (Jira, Linear, GitHub Issues, Vault). Formats commit messages with Change-Ids, visual diff sketches, risk assessments, and test execution evidence packages.
- **`wizard`** — Interactive terminal assistant for tasks that require human authorization or manual execution (provisioning cloud secrets, third-party auth, one-off migrations).

---

## Execution Mode Routing

Before starting work, pick the **Execution Mode** with the first matching rule:

1. **Steps and order known in advance, each with a checkable output** (scaffold an artifact, compile a DAG, run a lint) → **Deterministic Workflow**: run the script or command chain (`okf_bootstrap.py`, `compile_dag.py`). Use no agent loop.
2. **A queue of well-specified Tickets, each with acceptance criteria and a test gate** (bugfix queue, repetitive migration) → **Ralph Loop**: one Ticket per fresh process, state only on disk, a test gate before every commit, and an iteration cap.
3. **Exploratory, ambiguous, or design-heavy work** → **Interactive Session**: `grill-with-docs`, `diagnosing-bugs`, `wayfinder`, or `improve-codebase-architecture`, with the phase discipline below.
4. **None of the rules match cleanly** → the work is under-specified. Run an Interactive Session until it can be written as Tickets.

Before choosing a Ralph Loop, confirm the repository has a fast deterministic test wall (`setup-pedroca-skills` substrate checklist).

### Verification Sovereignty

- **No self-approval**: the context that wrote a change never approves it. Approval comes from exit codes and a fresh-context Verify Role (`runner`, then `code-review`).
- **Human sign-off**: before a merge to the default branch, a human reads the diff and checks that the tests exercise real behavior at a public seam, not a mock of the code under test.

### Tool Budget

- **Act Role** (`fixer`, `craftsman`, Ralph Loop workers): `read`, `write`, `edit`, `bash`. Structural lookups go through the CLI (`akashic graph query|explain|blast-radius`). No MCP servers attached.
- **Verify Role** (`runner`, `code-review`, `evaluator`): the Act Role budget minus mutating tools.
- **Discovery Role** (`oracle`, `librarian`, `research`, `council`): may attach the targeted MCP servers (`akashic`, `context7`, `rea`) the question needs.

---

## Context Hygiene & Phase Boundaries

### The 40% Ceiling
Reasoning quality drops well before the context window is full. Keep a session below about **40% context utilization**; above it is the **Dumb Zone**. Measure utilization as a fraction of the window, not as a fixed token count.

Work in **R.P.I.** phases: Research → Plan → Implement. At each phase boundary, write the output to a durable artifact (research note, `Spec`, `Ticket`, `Handoff`) and start the next phase in fresh context. Once Tickets exist, clear the session or delegate execution to isolated `Lane`s.

### Context Rules
- **Compact errors**: tool output that comes back to an agent holds only the exit status and the smallest failing diagnostics. Passing output and full logs stay out of context; write them to a file and pass the path.
- **Primary Source Rule**: an agent that read a doc inherits the doc's staleness. Verify `Spec`, ADR, `Ticket`, and `Handoff` claims against live code, tests, and command output before acting on them. When they disagree, report the disagreement; the primary source wins unless the doc records a deliberate migration target.

### Phase Boundary Operations
At a phase boundary, or when the session nears the 40% ceiling, transition using one of five deliberate operations:

1. **Continue**: Keep the current session. Use when utilization is well below 40% and the next step builds directly on the conversation.
2. **Clear** (`/clear`): Reset the session. Use when moving from planning to implementation (`to-tickets` → `implement`); the Tickets in the `Vault` are self-contained and the prior conversation is disposable.
3. **Handoff** (`/handoff`): Write a structured transition document (`/tmp/handoff-*.md`). Use when moving work to a different worktree or harness, or when the `Orchestrator` produces a `Kickoff Brief` for a `Lane`.
4. **Compact** (`/compact`): Condense the conversation to recover headroom when a design session nears the 40% ceiling but its output cannot yet be written into a `Spec` or `Ticket`.
5. **Specialist Subagent** (`invoke_subagent`): Delegate a self-contained, bounded task to an in-session `Specialist Subagent` (`fixer`, `craftsman`, `runner`, `integrator`, `librarian`, `evaluator`, `oracle`, `council`). The subagent returns a distilled result, which keeps the `Orchestrator` context lean.

---

## Domain Glossary Reference (`CONTEXT.md`)

When authoring documents or communicating within this ecosystem, strictly follow canonical terms:
- **`Orchestrator`**: The coordinating agent session managing plans, interviews, and DAG execution without directly editing application code.
- **`Lane`**: A Tier-1 isolated Git worktree and Herdr workspace (`lane/<topic>-<lane>`) executing a bounded workstream.
- **`Specialist Subagent`**: A Tier-2 role-bounded in-session agent (`fixer`, `craftsman`, `runner`, `integrator`, `librarian`, `evaluator`, `oracle`, `council`).
- **`Vault`**: The repository's documentation store governed by Akashic, holding OKF v0.2 Markdown nodes with typed frontmatter and relational edges.
- **`Spec`**: A canonical design artifact (`docs/specs/<topic>.md`) defining requirements, user stories, and technical decisions.
- **`Ticket`**: A tracer-bullet work item (`docs/tickets/<topic>/`) with explicit dependencies and acceptance criteria.
- **`Kickoff Brief`**: The input contract (`/tmp/handoff-<session>-<lane>.md`) defining a `Lane`'s scope, allowed files, and verification criteria.
- **`Completion Receipt`**: The output contract (`/tmp/handoff-<session>-<lane>-result.md`) certifying completion, commit hashes, modified files, and Stage 1 test verdicts.
