# pedroca-skills

> **The Agentic Engineering Skills Framework for Autonomous Coding, Multi-Lane Herdr Worktrees, and Akashic Knowledge Graphs.**

`pedroca-skills` is a production-grade, battle-tested system of 77 composable agent skills designed for autonomous AI software engineering. It enforces rigorous software craft: deterministic verification gates, typed knowledge graphs (Open Knowledge Format v0.2), multi-lane parallel worktree dispatch, test-driven development (TDD), and disciplined subagent role boundaries.

---

## Table of Contents

- [Core Architecture & Execution Topology](#core-architecture--execution-topology)
  - [Tier 1: Cross-Session Worktree Multiplexer (Herdr Lanes)](#tier-1-cross-session-worktree-multiplexer-herdr-lanes)
  - [Tier 2: In-Session Specialist Subagents](#tier-2-in-session-specialist-subagents)
  - [Model Tier Allocation & Escalation Protocol](#model-tier-allocation--escalation-protocol)
- [Engineering lifecycle](#engineering-lifecycle)
- [Akashic OKF v0.2 Knowledge Vault](#akashic-okf-v02-knowledge-vault)
- [Layer Catalog](#layer-catalog)
  - [1. Spine (Core Lifecycle)](#1-spine-core-lifecycle)
  - [2. On-Ramps (Entry Points)](#2-on-ramps-entry-points)
  - [3. Upkeep (Codebase Health)](#3-upkeep-codebase-health)
  - [4. Foundations (Architecture & Governance)](#4-foundations-architecture--governance)
  - [5. Engineering (Deep Craft & Operations)](#5-engineering-deep-craft--operations)
  - [6. Android (Mobile & Embedded Systems)](#6-android-mobile--embedded-systems)
  - [7. Design (Frontend, Systems & Visual QA)](#7-design-frontend-systems--visual-qa)
  - [8. Utilities (Parsing & Analysis Helpers)](#8-utilities-parsing--analysis-helpers)
- [Installation & Quickstart](#installation--quickstart)
  - [1. Install via Skills CLI (skill.sh)](#1-install-via-skills-cli-skillsh)
  - [2. Navigate with ask-pedroca](#2-navigate-with-ask-pedroca)
  - [3. Onboard a Repository](#3-onboard-a-repository)
  - [4. Harness Integration](#4-harness-integration)
- [Verification Gates & Test Suite](#verification-gates--test-suite)
- [Standards & Conventions](#standards--conventions)
- [Architecture Decisions](#architecture-decisions)

---

## Core Architecture & Execution Topology

`pedroca-skills` operates on a deterministic **Two-Tier Topology** separating macro workflow orchestration from micro task execution.

```mermaid
flowchart TD
    User([User / Problem Input]) --> Orchestrator[Orchestrator Agent]
    
    subgraph Tier1["Tier 1: Cross-Session Multiplexer (Herdr)"]
        Orchestrator -->|Compiles DAG| HerdrMgr[Herdr Worktree Multiplexer]
        HerdrMgr -->|Dispatches Phase 1| LaneA[Lane A: Git Worktree]
        HerdrMgr -->|Dispatches Phase 1| LaneB[Lane B: Git Worktree]
        LaneA -->|Kickoff Brief / Receipt| Gate1{Stage 1 Lane checks}
        LaneB -->|Kickoff Brief / Receipt| Gate1
        Gate1 -->|PASSED| HerdrMgr
        HerdrMgr -->|Dispatches Phase 2| LaneC[Lane C: Integration Worktree]
    end

    subgraph Tier2["Tier 2: In-Session Specialist Subagents"]
        LaneA -.-> SubFixer[fixer / craftsman]
        LaneA -.-> SubRunner[runner]
        LaneA -.-> SubReviewer[integrator]
        SubFixer -->|Targeted Diff| SubRunner
        SubRunner -->|VERDICT: PASSED| SubReviewer
    end

    subgraph Vault["Akashic Knowledge Vault (docs/)"]
        ADR[ADRs: docs/adr/]
        Spec[Specs: docs/specs/]
        Ticket[Tickets: docs/tickets/]
        ADR --- Spec
        Spec --- Ticket
    end

    LaneC --> Gate2{Stage 2 Integration Gate}
    Gate2 -->|PASSED| Review([Independent review and human merge decision])
```

### Tier 1: Cross-Session Worktree Multiplexer (Herdr Lanes)
- **Isolated Worktrees**: Every major workstream runs inside its own Git worktree on an independent branch (`lane/<topic>-<lane>`).
- **Structured Artifact Handoffs**: Worktrees do not share uncommitted filesystem state. The Orchestrator issues an immutable **Kickoff Brief** (`/tmp/handoff-<session>-<lane>.md`), and each lane responds with a signed **Completion Receipt** (`/tmp/handoff-<session>-<lane>-result.md`).
- **DAG Phases** — `to-tickets/scripts/compile_dag.py` groups Tickets by dependency. Start the next group only when every Lane in the current group passes Stage 1 with supporting evidence.

### Tier 2: In-Session Specialist Subagents
Within any given workspace, the active session acts as an orchestrator and **does not edit code directly**. All mutations are delegated to role-bounded specialist subagents:

| Specialist Subagent | Lane Role | Default Model Tier | Primary Responsibilities |
|---|---|---|---|
| `fixer` | Bounded Implementation | Balanced Workhorse Tier | Produces minimal targeted code diffs, bugfixes, and TDD slice implementations. |
| `craftsman` | Advanced Implementation | Advanced Implementation Tier | Complex refactors, state machine redesigns, architectural decoupling. |
| `runner` | Verification Gate | Routine Execution Tier | Read-only deterministic test execution, build validation. Returns `VERDICT: PASSED\|FAILED\|BLOCKED`. |
| `integrator` | Git Delivery Gate | Balanced Workhorse Tier | Scoped Git status checks, staging, clean commit crafting, and branch delivery. |
| `librarian` | Research & Docs | Routine Execution Tier | Fast Context7 MCP / documentation lookups. |
| `evaluator` | Escalation Gatekeeper | Advanced Routing & Triage Tier | Read-only diagnostic triage after two failed implementation attempts. |
| `oracle` | Architecture & RCA | Frontier Reasoning Tier | Deep root cause analysis, complex system modeling, frontier reasoning via Akashic MCP. |
| `council` | Multi-Model Consensus | Frontier Reasoning Tier | Synthesizes opposing viewpoints on high-risk architectural trade-offs. |

### Model Tier Allocation & Escalation Protocol
- **Tier 1 (Routine Execution)**: Routine Execution Tier (`runner`, `librarian`) handles fast, lightweight checks.
- **Tier 2 (Balanced Workhorse & Advanced Implementation)**: Balanced Workhorse Tier (`fixer`, `integrator`) and Advanced Implementation Tier (`craftsman`, `evaluator`) handle code mutations, triage, and complex refactors.
- **Tier 3 (Exceptional Frontier Reasoning)**: Frontier Reasoning Tier (`oracle`, `council`) is reserved strictly for complex architectural deadlocks.
- **10-Step Automatic Escalation Protocol**: Direct fixes are strictly capped at two attempts. If two consecutive `runner` checks fail, control automatically transfers to `evaluator` for root cause triage before invoking `oracle` or `craftsman`.

---

## Engineering lifecycle

**Research → Plan → Implement → Verify** describes how to evaluate an engineering change. The six skills below form the default delivery workflow. Use only the steps the task needs. A small fix can stay in one session. A research or review request ends with its findings.

| Phase | What to establish | Typical work |
| --- | --- | --- |
| Research | What should change, what happens today and what remains uncertain? | Check sources, tests and earlier decisions. Use `align-with-docs` for intent and agreed terms. |
| Plan | Which outcomes count as success and what would disprove them? | Record scope, acceptance criteria and checks with `to-spec` and `to-tickets`. |
| Implement | What is the smallest change that meets the plan? | Use `implement` for one scope. Use `herdr-orchestration` for multiple Lanes. Run focused tests during each slice. |
| Verify | Does the final change satisfy the original criteria? | Run the project gate. Compare the diff and evidence with the plan in an independent `code-review`. |

For a defect, return to Implement. If the criteria are insufficient, return to Plan. If a premise is false, return to Research. Repeat affected checks after edits.

### Default skills

A DAG Phase groups Tickets by dependency. Stage 1 checks an individual Lane. Stage 2 checks the integrated change. Each check can expose a problem in any Lifecycle Phase.

1. **`align-with-docs`** aligns on the intended outcome and boundaries. It records agreed terms in `CONTEXT.md` and architectural decisions in the configured Vault.
2. **`to-spec`** synthesizes the intent, examples and decisions into an Open Knowledge Format v0.2 Spec under `docs/specs/<topic>.md`.
3. **`to-tickets`**: Decomposes the specification into vertical, tracer-bullet OKF v0.2 Ticket nodes under `docs/tickets/<topic>/` with forward-only blocking relations (`depends_on`). Compiles dependencies into a topological execution DAG via `compile_dag.py`.
4. **`herdr-orchestration`**: Reads the compiled DAG and dispatches parallel execution lanes across isolated Git worktrees under Herdr multiplexer workspaces.
5. **`implement`** produces a bounded change through test-driven slices. Focused checks give early feedback. A separate runner checks the complete change.
6. **`code-review`** evaluates standards, Spec conformance and complexity. A human reviews the diff and test seams before a merge to the default branch.

---

## Akashic OKF v0.2 Knowledge Vault

Every repository managed with `pedroca-skills` stores architectural state directly in the codebase using the **Open Knowledge Format (OKF v0.2)**, validated deterministically by `akashic lint`:

```toml
# config/akashic.toml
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
```

### Knowledge Vault Structure
```
docs/
├── adr/                      # Architectural Decision Records (artifact: adr)
│   └── 0001-<slug>.md
├── specs/                    # Feature Specifications (artifact: spec)
│   └── <topic>.md
└── tickets/                  # Tracer-Bullet Work Items (artifact: ticket)
    └── <topic>/
        ├── 01-<task>.md
        └── 02-<task>.md
```

### Typed Graph Edges
- `depends_on`: Declares prerequisite execution dependencies between tickets (e.g., ticket 02 cannot start until ticket 01 passes).
- `supported_by`: Links tickets back to their parent specification (`docs/specs/<topic>.md`).
- `supersedes`: Explicit lineage tracking between ADRs.

For Vault edits, require a successful command and a top-level JSON result of `valid: true`.
```bash
akashic lint --strict --vault docs --json
```

---

## Layer Catalog

All 77 skills are organized into 8 functional layers under `skills/`:

### 1. Spine (Core Lifecycle)
*The default skills support the four [Lifecycle Phases](#engineering-lifecycle).*

| Skill | Path | Description |
|---|---|---|
| `align-with-docs` | `skills/spine/align-with-docs` | Aligns on intent and records agreed domain terms and architectural decisions. |
| `to-spec` | `skills/spine/to-spec` | Synthesizes current conversation into a comprehensive OKF v0.2 specification document in `docs/specs/`. |
| `to-tickets` | `skills/spine/to-tickets` | Decomposes specifications into tracer-bullet tickets with explicit dependencies and compiles topological DAGs. |
| `herdr-orchestration` | `skills/spine/herdr-orchestration` | Coordinates multi-lane parallel implementation across isolated Git worktrees in Herdr multiplexer workspaces. |
| `implement` | `skills/spine/implement` | Implements bounded engineering work for a single scope using TDD slices, specialist subagents, and verification gates. |
| `code-review` | `skills/spine/code-review` | Evaluates pull requests and branches along three parallel axes: Coding Standards, Spec Conformance, and Complexity. |

### 2. On-Ramps (Entry Points)
*High-velocity entry points for unstructured incoming work, bug reports, and large-scale initiatives.*

| Skill | Path | Description |
|---|---|---|
| `triage` | `skills/on-ramps/triage` | Categorizes incoming issues and external PRs, reproduces defects, and drafts agent-ready execution briefs. |
| `diagnosing-bugs` | `skills/on-ramps/diagnosing-bugs` | Systematic diagnosis loop for hard-to-reproduce bugs, concurrency anomalies, and performance regressions. |
| `wayfinder` | `skills/on-ramps/wayfinder` | Breaks down massive multi-session initiatives into a shared map of decision tickets and frontiers. |

### 3. Upkeep (Codebase Health)
*Continuous architecture hygiene, module deepening, and debt elimination.*

| Skill | Path | Description |
|---|---|---|
| `improve-codebase-architecture` | `skills/upkeep/improve-codebase-architecture` | Analyzes codebases for deepening opportunities using Akashic Code Graph tools and generates visual HTML reports. |

### 4. Foundations (Architecture & Governance)
*Core mental models, repository bootstrapping, and code knowledge graph querying.*

| Skill | Path | Description |
|---|---|---|
| `ask-pedroca` | `skills/foundations/ask-pedroca` | Ecosystem workflow router guiding agents and users to the right skill or lifecycle flow. |
| `setup-pedroca-skills` | `skills/foundations/setup-pedroca-skills` | Bootstraps a repository with `config/akashic.toml`, `docs/` vault structure, OKF frontmatter helpers, and verification rules. |
| `domain-modeling` | `skills/foundations/domain-modeling` | Establishes domain terminology, ubiquitous language in `CONTEXT.md`, and ADRs for bounded contexts. |
| `codebase-design` | `skills/foundations/codebase-design` | Deep module design principles: interface design, abstraction seams, and testable boundaries. |
| `akashic-cli` | `skills/foundations/akashic-cli` | Manages and queries Akashic code knowledge graphs, runs strict vault lints, and executes root cause analysis. |

### 5. Engineering (Deep Craft & Operations)
*Developer tooling, TDD, Git operations, multiplexer control, and prompt engineering.*

| Skill | Path | Description |
|---|---|---|
| `tdd` | `skills/engineering/tdd` | Enforces disciplined Red-Green-Refactor test-driven development before writing application logic. |
| `verification-planning` | `skills/engineering/verification-planning` | Constructs robust, project-specific verification matrices and evidence paths before coding. |
| `simplify` | `skills/engineering/simplify` | Simplifies code structure and eliminates cognitive clutter while strictly preserving observable behavior. |
| `prototype` | `skills/engineering/prototype` | Builds throwaway prototypes to sanity-check complex state models, APIs, and UI ergonomics. |
| `research` | `skills/engineering/research` | Conducts deep investigations against high-trust primary sources, archiving findings in Markdown. |
| `clonedeps` | `skills/engineering/clonedeps` | Clones external dependency repositories into an isolated local workspace for direct source inspection. |
| `babysit-pr` | `skills/engineering/babysit-pr` | Monitors CI runs, diagnoses test failures, routes automated fixes, and auto-merges on green. |
| `resolving-merge-conflicts` | `skills/engineering/resolving-merge-conflicts` | Resolves complex Git merge, rebase, and cherry-pick conflicts safely without regressions. |
| `setup-pre-commit` | `skills/engineering/setup-pre-commit` | Wires any language's format, lint, static-analysis, typecheck, and test gates into git hooks (pre-commit framework, Husky, or lefthook). |
| `handoff` | `skills/engineering/handoff` | Serializes in-flight conversational and technical context into portable Markdown handoff files. |
| `herdr` | `skills/engineering/herdr` | Controls Herdr terminal multiplexer workspaces, panes, commands, and multi-agent coordination. |
| `wizard` | `skills/engineering/wizard` | Generates interactive bash wizards that guide humans through privileged credentials or cloud operations. |
| `teach` | `skills/engineering/teach` | Explains complex engineering mechanisms, invariants, and algorithms with clarity. |
| `to-questionnaire` | `skills/engineering/to-questionnaire` | Drafts a Markdown questionnaire focused on what one recipient can contribute to a decision. |
| `align-intent` | `skills/engineering/align-intent` | Clarifies intent without editing files. Asks only about choices that affect the outcome or boundaries. |
| `stress-test` | `skills/engineering/stress-test` | Challenges a plan with counterexamples on explicit request. Recommends a check that could change the verdict. |
| `wait-what` | `skills/engineering/wait-what` | Pauses execution when encountering suspicious patterns, asking clarifying sanity checks. |
| `writing-for-agents` | `skills/engineering/writing-for-agents` | Authoring guidelines for high-precision, unambiguous prompt contracts and agent specifications. |
| `prompt-audit` | `skills/engineering/prompt-audit` | Audits model-facing text and proposes changes backed by deployment evidence. |
| `harness-audit` | `skills/engineering/harness-audit` | Audits request assembly, tool execution, state, and model compatibility. |
| `build-eval` | `skills/engineering/build-eval` | Builds cases, calibrates a grader, and records a repeatable baseline. |
| `improve-eval` | `skills/engineering/improve-eval` | Tests one change at a time against a baseline and validates the chosen change on a holdout. |
| `optimize-llm-performance` | `skills/engineering/optimize-llm-performance` | Measures and reduces cost or latency per completed task against quality and reliability floors. |
| `reflect` | `skills/engineering/reflect` | Analyzes recent workflows, extracts recurring patterns, and suggests reusable agent skills. |
| `retro` | `skills/engineering/retro` | Conducts a retrospective on a coding session, suggesting environment, guardrail, and steering improvements. |
| `pr` | `skills/engineering/pr` | Environment-agnostic review submission and evidence formatting for Gerrit, GitHub PRs, and GitLab MRs. |

### 6. Android (Mobile & Embedded Systems)
*Production Android, Kotlin Multiplatform, Jetpack Compose, and system-level engineering.*

| Skill | Path | Description |
|---|---|---|
| `adaptive` | `skills/android/adaptive` | Builds responsive Jetpack Compose UIs adapting to phones, foldables, tablets, desktops, and XR. |
| `agp-9-upgrade` | `skills/android/agp-9-upgrade` | Migrates Android applications to Android Gradle Plugin 9.0 and built-in Kotlin compilation. |
| `android-cli` | `skills/android/android-cli` | Controls the official Android CLI tool for headless previews, device interaction, and builds. |
| `android-command-routing` | `skills/android/android-command-routing` | Intelligent routing between ADB, Android CLI, Gradle daemon, and emulator execution. |
| `android-intent-security` | `skills/android/android-intent-security` | Audits and remediates Intent Redirection, exported components, and IPC security vulnerabilities. |
| `android-profiler` | `skills/android/android-profiler` | Captures and analyzes Perfetto traces for UI jank, thread scheduling, IPC storms, and memory leaks. |
| `appfunctions` | `skills/android/appfunctions` | Exposes application capabilities to AI agents and system shortcuts via `androidx.appfunctions`. |
| `camerax` | `skills/android/camerax` | Implements camera captures, concurrent video recording, and ML Kit integrations using CameraX. |
| `display-glasses-with-jetpack-compose-glimmer` | `skills/android/display-glasses-with-jetpack-compose-glimmer` | Builds Android XR projected experiences for display glasses using Jetpack Compose Glimmer. |
| `edge-to-edge` | `skills/android/edge-to-edge` | Implements immersive edge-to-edge layouts, window insets, and system bar contrast handling. |
| `engage-sdk-integration` | `skills/android/engage-sdk-integration` | Integrates Google Play Engage SDK to publish personalized recommendations and clusters. |
| `leanback-to-compose-tv-migration` | `skills/android/leanback-to-compose-tv-migration` | Migrates Android TV applications from legacy Leanback fragments to Jetpack Compose for TV. |
| `media3-cast-integration` | `skills/android/media3-cast-integration` | Integrates Google Cast playback into Jetpack Media3 CastPlayer pipelines. |
| `migrate-xml-views-to-jetpack-compose` | `skills/android/migrate-xml-views-to-jetpack-compose` | Step-by-step conversion of legacy XML View layouts into idiomatic Jetpack Compose composables. |
| `navigation-3` | `skills/android/navigation-3` | Implements Jetpack Navigation 3 scenes, multi-stack state saving, and deep linking architectures. |
| `play-billing-library-version-upgrade` | `skills/android/play-billing-library-version-upgrade` | Upgrades legacy Google Play Billing integrations to the latest stable PBL specifications. |
| `play-policy-insights` | `skills/android/play-policy-insights` | Cross-references static code analysis against Google Play Policy compliance requirements. |
| `r8-analyzer` | `skills/android/r8-analyzer` | Audits ProGuard and R8 rules, strips redundant package-wide keeps, and minimizes APK size. |
| `restore-credentials` | `skills/android/restore-credentials` | Implements Android Restore Credentials API for silent user re-authentication across device setup. |
| `styles` | `skills/android/styles` | Configures and standardizes Jetpack Compose Styles API across custom design system components. |
| `testing-setup` | `skills/android/testing-setup` | Establishes testing infrastructure across unit tests, Roborazzi screenshot tests, and UI tests. |
| `verified-email` | `skills/android/verified-email` | Implements cryptographic zero-friction email retrieval via Credential Manager. |
| `wear-compose-m3` | `skills/android/wear-compose-m3` | Designs and migrates Wear OS watch apps to Wear Compose Material 3. |

### 7. Design (Frontend, Systems & Visual QA)
*Frontend craftsmanship, design tokens, visual testing, and executive presentation engineering.*

| Skill | Path | Description |
|---|---|---|
| `awesome-design-md` | `skills/design/awesome-design-md` | Selects and enforces brand-inspired design tokens (Apple, Stripe, Linear, Cursor, Raycast). |
| `design-prototype` | `skills/design/design-prototype` | Converts written specs into interactive, code-agnostic HTML/CSS/JS simulation prototypes. |
| `design-taste-frontend` | `skills/design/design-taste-frontend` | Anti-slop frontend engineering for landing pages, web apps, and modern responsive layouts. |
| `frontend-design` | `skills/design/frontend-design` | Intentional typographic, spatial, and aesthetic direction for modern user interfaces. |
| `web-design-guidelines` | `skills/design/web-design-guidelines` | Audits web interfaces for accessibility, responsiveness, and Web Interface Guidelines compliance. |
| `diagrams` | `skills/design/diagrams` | Renders Mermaid diagrams in the terminal via mmdflux and persists to knowledge graphs. |
| `presentations` | `skills/design/presentations` | 4-stage presentation deck engineering: SCQA storyboard, 1920x1080 stage, and Playwright visual QA. |
| `playwright-cli` | `skills/design/playwright-cli` | Automates headless browser interactions, screenshots, visual assertions, and web scraping. |

### 8. Utilities (Parsing & Analysis Helpers)
*Technical writing standards, document converters, network inspection, and library docs retrieval.*

| Skill | Path | Description |
|---|---|---|
| `asd-ste100` | `skills/utilities/asd-ste100` | Applies ASD-STE100 Simplified Technical English rules to eliminate ambiguity in agent contracts. |
| `context7-mcp` | `skills/utilities/context7-mcp` | Fetches up-to-date documentation and code samples directly via Context7 MCP. |
| `convert-documents-to-markdown` | `skills/utilities/convert-documents-to-markdown` | Converts Office documents, PDFs, presentations, and spreadsheets into GitHub-Flavored Markdown. |
| `find-skills` | `skills/utilities/find-skills` | Discovers and installs external agent skills matching required capabilities. |
| `tshark-network-analysis` | `skills/utilities/tshark-network-analysis` | Analyzes PCAP/PCAPNG network packet captures using Wireshark CLI for forensics and debugging. |

---

## Installation & Quickstart

### 1. Install via Skills CLI (skill.sh)
Install `pedroca-skills` into your project or agent environment using Vercel's [skills.sh](https://skills.sh):

```bash
npx skills add PedrocaODev/pedroca-skills
```

> [!NOTE]
> `npx skills add` **copies** skills into `~/.agents/skills/` (tracked in `~/.agents/.skill-lock.json`) rather than symlinking to a local checkout. After updating skills in this repository and pushing to `PedrocaODev/pedroca-skills`, refresh your installed copies with:
>
> ```bash
> npx skills update
> ```
>
> For local development testing before pushing, install from your local path (`npx skills add /path/to/pedroca-skills`).

### 2. Navigate with ask-pedroca
When uncertain where to start, invoke `ask-pedroca`:
```bash
/ask-pedroca
```
It uses your goal and constraints to recommend a skill or workflow.

### 3. Onboard a Repository
To initialize a project with the Pedroca Skills framework:
```bash
python3 skills/foundations/setup-pedroca-skills/scripts/okf_bootstrap.py init-config --repo-root . --vault-path docs
```

Scaffold OKF v0.2 artifacts deterministically:
```bash
# 1. Scaffold an ADR
python3 skills/foundations/setup-pedroca-skills/scripts/okf_bootstrap.py adr \
  --slug auth-strategy --title "JWT Authentication Strategy" --number 1

# 2. Scaffold a Spec
python3 skills/foundations/setup-pedroca-skills/scripts/okf_bootstrap.py spec \
  --topic user-auth --title "User Authentication System" --depends-on docs/adr/0001-auth-strategy.md

# 3. Scaffold a Ticket
python3 skills/foundations/setup-pedroca-skills/scripts/okf_bootstrap.py ticket \
  --topic user-auth --slug database-schema --ticket-num 1 --title "01 — Implement User Schema" \
  --supported-by docs/specs/user-auth.md
```

Compile Ticket DAGs into execution phases:
```bash
python3 skills/spine/to-tickets/scripts/compile_dag.py \
  --tickets-dir docs/tickets/user-auth \
  --output /tmp/compiled_dag.json
```

### 4. Harness Integration
`pedroca-skills` integrates natively across coding harnesses (such as Antigravity CLI, Cursor, Claude Code, Codex, OpenCode) and Herdr:
- **Skills CLI (skill.sh)**: Install directly into your agent environment using `npx skills add PedrocaODev/pedroca-skills`.
- **Core Global + On-Demand Skill Packs**: Keep `<= 20` universal workflow skills in `~/.agents/skills/` and link domain packs (`android`, `aws`, `design`, `engineering-extra`, `utilities`) per repository using `skills/foundations/setup-pedroca-skills/scripts/agent_skill_pack.py` to avoid global startup prompt bloat.
- **Global Context Budget & Guardrails**: Audit startup instruction/skill/MCP overhead with `skills/foundations/setup-pedroca-skills/scripts/verify_global_budget.sh`, keep heavy domain MCP servers in opt-in `~/.agents/mcp-profiles/*.json`, and wire `skills/foundations/setup-pedroca-skills/scripts/pretool_safety_guard.sh` alongside `stop_verify_gate.sh`.
- **Herdr Multiplexer**: Interacts natively via `herdr-orchestration` to spawn parallel worktrees under repository spaces.

---

## Verification Gates & Test Suite

Run the repository gate from the checkout root.

```bash
./tools/verify.sh
```

The gate runs the tests and checks the strict Akashic JSON report. A pass applies to the tested state. Record any untested acceptance criteria separately. The suite includes these checks.
- `test_compile_dag.py`: Topological phase sorting, branching, cycle detection, missing target validation, and CLI invocation.
- `test_herdr_orchestrator.py`: Lane classification, prompt generation, kickoff brief compilation, and receipt verification.
- `test_okf_bootstrap.py`: `config/akashic.toml` initialization, ADR/Spec/Ticket generation, and negative lint rejection.
- `test_repo_hygiene.py`: Zero retired skills, zero stale references, valid router contracts, and strict Akashic vault verification.
- `test_global_hygiene.py`: On-demand skill pack linking/unlinking/restoration, global startup budget reporting (with zero secret leakage), `pretool_safety_guard.sh` Bash guardrails, and `setup-pedroca-skills` global-hygiene contract.

---

## Standards & Conventions

1. **The Orchestrator Never Edits Code Directly**: The primary session plans, aligns on intent, and coordinates. All implementation diffs are executed by `fixer` or `craftsman` inside bounded worktrees or TDD loops.
2. **Verification Gates** — Require the command, result and checked state behind a passing verdict. A Ralph checkpoint may preserve a failed attempt. Only a passing run can advance.
3. **Strict Forward-Only Dependencies**: Tickets only declare blocking edges (`depends_on`) against completed or lower-phase prerequisites. Cycles are strictly forbidden.
4. **Unambiguous Specifications**: Text contracts, briefs, and error messages conform to ASD-STE100 principles for zero-hallucination agent interpretation.
5. **Tool Budget by Execution Role**: Act Role agents (`fixer`, `craftsman`, Ralph Loop workers) get `read`, `write`, `edit`, and `bash`, and reach the code graph through the `akashic graph` CLI. Only Discovery Role agents (`oracle`, `librarian`, `research`) attach MCP servers.
6. **Context hygiene** — Reassess near 40% utilization. Preserve findings, decisions and evidence before transferring work or resetting. Summarize failures and keep full logs separate.
7. **Verification Sovereignty**: The context that wrote a change never approves it. A human reads the diff and the test seams before merge.
8. **Substrate First**: Ralph Loops run only in repositories with a reproducible toolchain and a fast deterministic test wall, and no agent run combines private data, untrusted content, and an open network channel.

---

## Architecture Decisions

The framework's doctrine lives in the repository Vault as OKF v0.2 ADRs:

| ADR | Decision |
|---|---|
| [`0001`](docs/adr/0001-pedroca-skills-akashic-herdr-architecture.md) | Akashic Vault as artifact store; `herdr-orchestration` owns multi-lane work, `/implement` owns single-scope execution. |
| [`0002`](docs/adr/0002-tool-budget-by-execution-role.md) | Tool budget set by Execution Role: minimal Act tools, targeted Discovery MCP. |
| [`0003`](docs/adr/0003-context-hygiene-contract.md) | Context hygiene. Superseded by ADR-0006. |
| [`0004`](docs/adr/0004-execution-mode-routing-and-verification-sovereignty.md) | Execution modes and independent acceptance. Superseded by ADR-0006. |
| [`0005`](docs/adr/0005-substrate-first-onboarding.md) | Substrate readiness before autonomy, *Lehrwerkstatt* feedback, active un-learning, Lethal Trifecta boundary. |
| [`0006`](docs/adr/0006-engineering-lifecycle.md) | Four Lifecycle Phases, proportionate handoffs and evidence for delivery. |

---

<p align="center">
  <sub>Engineered for autonomous agent reliability. Governed by Akashic Knowledge Graphs. Powered by Herdr.</sub>
</p>
