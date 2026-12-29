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

Use **Research → Plan → Implement → Verify** to identify the next missing outcome. Start from the evidence already available. Stop at the requested phase for research, planning or review alone.

- **Research** establishes intent, current behavior and uncertainty. Use `align-intent` for a read-only discussion.
- **Plan** connects acceptance criteria to checks. For non-trivial changes, use `verification-planning` before coding.
- **Implement** makes the scoped change and runs focused tests. Use Herdr only for multiple Lanes.
- **Verify** checks the final state independently against the Plan. Return to Research for a false premise, Plan for missing criteria or Implement for a defect.

The default skill sequence supports those phases. Select the relevant skills for this task.

```text
align-with-docs ──► to-spec ──► to-tickets ──► herdr-orchestration ──► implement ──► code-review
```

1. **`align-with-docs`** — Intent alignment and documentation.
   Clarify the intended outcome and boundaries. Record agreed terms in `CONTEXT.md` and architectural decisions in the configured Vault.
2. **`to-spec`** — Specification synthesis.
   Synthesize the intent, examples and decisions into a canonical `Spec` document (`docs/specs/<topic>.md`) registered in the repository's Akashic `Vault` using Open Knowledge Format (OKF v0.2).
3. **`to-tickets`** — Work breakdown and DAG compilation.
   Decompose the `Spec` into vertical tracer-bullet `Ticket` artifacts in `docs/tickets/<topic>/`. Each `Ticket` defines explicit acceptance criteria and `depends_on` blocking edges. Compiles the dependency graph into an execution DAG for orchestrating parallel work.
4. **`herdr-orchestration`** — Multi-lane coordination across isolated worktrees.
   The `Orchestrator` provisions an isolated Git worktree and Herdr workspace (`Lane`) for each independent workstream. For each `Lane`, the `Orchestrator` generates a `Kickoff Brief` (`/tmp/handoff-<session>-<lane>.md`) specifying scope, allowed paths, upstream dependencies, and Stage 1 verification commands.
5. **`implement`** — Bounded execution for one scope, with or without a Lane.
   Use TDD for each slice. A separate `runner` checks the completed change. In a Lane, record Stage 1 evidence in its `Completion Receipt`.
6. **`code-review`** — Independent review of the final change.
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
  Scans the repository for shallow modules, coupling leaks, and architectural friction to improve testability and AI-navigability. Uses deterministic Akashic Code Graph tools (`graph_god_nodes`, `graph_get_community`, `graph_blast_radius`, `akashic graph surprising`) as its primary discovery step before organic file exploration. Generates an interactive visual HTML report with before/after diagrams and walks through candidate refactors by clarifying the intended outcome and constraints.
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

- **`align-intent`** — Clarify the outcome and boundaries without editing files. `align-with-docs`, `triage`, `wayfinder` and `improve-codebase-architecture` use this skill.
- **`to-questionnaire`** — User-invoked only. When a decision depends on someone else's input, draft questions for that person. The user controls delivery.
- **`stress-test`** — User-invoked only. Challenge a plan with counterexamples and weigh the evidence for a change.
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
3. **Exploratory, ambiguous, or design-heavy work** → **Interactive Session**: `align-with-docs`, `diagnosing-bugs`, `wayfinder`, or `improve-codebase-architecture`, with the phase discipline below.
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

### Proportionate transitions

Keep a small change in one session. Reassess context use near 40%. For longer work, preserve findings, decisions and evidence in the current Spec, Ticket or Handoff. A context reset is useful when work changes hands or earlier exploration obscures the next step. Keep independent review separate from authoring.

### Context Rules
- **Compact errors**: tool output that comes back to an agent holds only the exit status and the smallest failing diagnostics. Passing output and full logs stay out of context; write them to a file and pass the path.
- **Primary Source Rule**: an agent that read a doc inherits the doc's staleness. Verify `Spec`, ADR, `Ticket`, and `Handoff` claims against live code, tests, and command output before acting on them. When they disagree, report the disagreement; the primary source wins unless the doc records a deliberate migration target.

### Phase Boundary Operations
Choose a transition that preserves the information the next step needs.

1. **Continue**: Keep the current session. Use when utilization is well below 40% and the next step builds directly on the conversation.
2. **Clear** (`/clear`) — Reset after saving the necessary state when the next task can proceed from a self-contained Ticket.
3. **Handoff** (`/handoff`): Write a structured transition document (`/tmp/handoff-*.md`). Use when moving work to a different worktree or harness, or when the `Orchestrator` produces a `Kickoff Brief` for a `Lane`.
4. **Compact** (`/compact`) — Within a phase, condense the conversation when context pressure rises and a handoff is premature.
5. **Specialist Subagent** (`invoke_subagent`): Delegate a self-contained, bounded task to an in-session `Specialist Subagent` (`fixer`, `craftsman`, `runner`, `integrator`, `librarian`, `evaluator`, `oracle`, `council`). The subagent returns a distilled result, which keeps the `Orchestrator` context lean.

---

## Domain Glossary Reference (`CONTEXT.md`)

When authoring documents or communicating within this ecosystem, strictly follow canonical terms:
- **`Orchestrator`**: The coordinating agent session managing intent, plans, and DAG execution without directly editing application code.
- **`Lane`**: A Tier-1 isolated Git worktree and Herdr workspace (`lane/<topic>-<lane>`) executing a bounded workstream.
- **`Specialist Subagent`**: A Tier-2 role-bounded in-session agent (`fixer`, `craftsman`, `runner`, `integrator`, `librarian`, `evaluator`, `oracle`, `council`).
- **`Vault`**: The repository's documentation store governed by Akashic, holding OKF v0.2 Markdown nodes with typed frontmatter and relational edges.
- **`Spec`**: A canonical design artifact (`docs/specs/<topic>.md`) defining requirements, user stories, and technical decisions.
- **`Ticket`**: A tracer-bullet work item (`docs/tickets/<topic>/`) with explicit dependencies and acceptance criteria.
- **`Kickoff Brief`**: The input contract (`/tmp/handoff-<session>-<lane>.md`) defining a `Lane`'s scope, allowed files, and verification criteria.
- **`Completion Receipt`** — A Lane records its outcome, changes, commits and Stage 1 evidence in `/tmp/handoff-<session>-<lane>-result.md`. The Orchestrator checks that evidence before accepting the Lane.
