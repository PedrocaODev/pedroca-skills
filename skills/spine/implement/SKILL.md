---
name: implement
description: "Implement bounded engineering work for a single scope (spec, ticket, or kickoff brief) using TDD slices, specialist subagents, verification gates, and code review."
argument-hint: "[spec-or-ticket-path | kickoff-brief-path]"
---

# Single-Scope Implementation Skill

Implement bounded engineering work for a single scope—such as an engineering specification, a ticket, or a Herdr Kickoff Brief.

> [!NOTE]
> Multi-worktree, parallel initiatives across isolated Git worktrees are managed by `herdr-orchestration`. The `/implement` workflow is dedicated strictly to single-scope execution within the current workspace or assigned Herdr Lane.

---

## Workflow Overview

The stages below describe one skill. Research → Plan → Implement → Verify describes the wider lifecycle. Reuse earlier findings and the approved Plan in stages 0–1. Stage 2 implements the change. Stages 3–4 verify it. Delivery depends on authorization and the Lane receipt applies only in Herdr.

```mermaid
flowchart TD
    A["Stage 0: Input & Base Verification"] --> B["Stage 1: Scope & File Boundaries"]
    B --> C["Stage 2: TDD Vertical Slices (Tier-2 Subagents)"]
    C --> D["Stage 3: Verification Gate (Runner)"]
    D --> E["Stage 4: Independent Review (/code-review)"]
    E --> F["Stage 5: Git Delivery Gate (Integrator)"]
    F --> G["Stage 6: Completion Receipt (if in Herdr Lane)"]
```

---

## Stage 0: Input Ingestion & Base Branch Verification

1. **Resolve Input Target**:
   - **Ticket or Spec**: Read the designated specification or ticket (e.g. `docs/tickets/...` or `docs/specs/...`).
   - **Kickoff Brief**: If passed a Kickoff Brief path (e.g. `/tmp/handoff-<session>-<lane>.md`), read the brief to extract session ID, lane name, file boundaries, dependencies, and Stage 1 test criteria.
2. **Verify Base Branch & Clean State**:
   - Verify that the working tree is clean (`git status --porcelain` is empty).
   - Verify the current branch is rooted on the intended base branch:
     ```bash
     git rev-parse --abbrev-ref HEAD
     ```
   - In a Herdr Lane, ensure the current branch matches the assigned branch specified in the Kickoff Brief (e.g., `lane/<topic>-<lane>`).
3. **Inspect Upstream Contracts**:
   - If upstream dependencies are declared, verify that prerequisite contracts or predecessor receipts (e.g. `/tmp/handoff-<session>-<dep>-result.md`) exist and are satisfied.

---

## Stage 1: Scope & File Boundaries

1. **Define Bounded Responsibility**:
   - Pinpoint the exact behaviors, APIs, or bug fixes required.
   - Do not touch unrelated code. Report unrelated defects separately.
2. **Establish Strict File Boundaries**:
   - Enforce the allowed paths designated in the ticket or Kickoff Brief.
   - Match acceptance criteria to observable results and commands before editing. Use `/verification-planning` if a non-trivial change lacks a way to check the intended behavior.
   - All additions, modifications, and deletions must remain strictly within assigned paths.

---

## Stage 2: TDD Vertical Slices & Tier-2 Specialist Subagents

Implement the work in incremental, test-driven vertical slices following `AGENTS.md` Tier-2 Specialist Subagent delegation rules:

1. **Role Boundary — Orchestrator Does Not Edit Code**:
   - The session orchestrator directs research, strategy, planning, and delegation.
   - All code, test, and configuration modifications MUST be delegated to specialist subagents.
2. **Vertical Slice Loop**:
   For each discrete vertical slice (unit of behavior or interface contract):
   - **RED Phase**: Delegate creation of failing tests to `fixer` (or `craftsman` for complex state logic).
   - **GREEN Phase**: Delegate minimal implementation diffs to `fixer`.
   - **REFACTOR Phase**: Simplify and clean code while maintaining tests green.
3. **Subagent Delegation Protocol**:
   - Bounded diffs and fixes: Delegate to `fixer` (Tier: Balanced Workhorse Tier).
   - Complex refactoring or advanced state logic: Delegate to `craftsman` (Tier: Advanced Implementation Tier).
   - Each delegation must specify the exact file boundaries and objective.

---

## Stage 3: Verification Gate & Escalation Protocol

Begin Verify on the final diff. Focused checks from Stage 2 can guide the runner. They cannot replace final evidence.

1. **Read-Only Verification Gate (`runner`)**:
   - Delegate test and build execution to the `runner` subagent (Tier: Routine Execution Tier).
   - Run the planned checks and full project gate. Compare each actual result with its expected result. Record the tested state, commands, outcomes and gaps.
   - When the repo has `tools/verify.sh` (template: `herdr-orchestration/scripts/verify_template.sh`), it is the full-suite command. Pass its compact output to `fixer` as-is: it is silent on pass and prints only the first failing block on failure.
   - Require `VERDICT: PASSED` with supporting output. Report `VERDICT: BLOCKED` for missing prerequisites or unavailable evidence. Neither a failed nor a blocked check permits delivery.
2. **Two-Attempt Remediation Limit**:
   - After the first failed gate, identify the cause. Return to Research for a false premise or Plan for an inadequate criterion.
   - For a defect, send the diagnostic to the implementer for one correction. After a second consecutive failed gate, stop direct fixes and escalate. An expected red test during TDD is part of Implement.
3. **Escalation Protocol**:
   - Delegate failure logs, diff history, and unresolved issues to `evaluator` (Tier: Advanced Routing & Triage Tier).
   - If `evaluator` issues `DECISION: RESOLVED`, route remediation instructions back to `fixer` (or `craftsman`).
   - If `evaluator` issues `DECISION: ESCALATE`, escalate to `oracle` (Tier: Frontier Reasoning Tier) for architectural root-cause analysis before applying the fix.

---

## Stage 4: Independent review (`/code-review`)

Use a fresh reviewer for the final diff and the runner's evidence. If review prompts another edit, return to Implement and recheck the resulting state.

1. **Standards**: Verify adherence to repository coding standards, project structure, naming conventions, and linting rules.
2. **Spec**: Verify exact adherence to requirements and acceptance criteria in the originating spec, ticket, or Kickoff Brief. Confirm that no out-of-scope files were touched.
3. **Complexity**: Check time/space complexity, unnecessary abstractions, and redundant code. Simplify where possible without changing behavior.

---

## Stage 5: Git Delivery Gate (`integrator`)

1. **Delegate authorized delivery to `integrator` with `/pr`**. Without delivery authorization, skip this stage. In a Lane, proceed to Stage 6 even for local-only, failed or blocked work.
   - Delegate all Git delivery operations (staging, committing, amending, pushing, PR/MR creation) to the `integrator` subagent (Tier: Balanced Delivery Tier).
   - Pass the `runner` `VERDICT: PASSED` evidence, allowed file boundaries, and originating ticket/spec path so `integrator` executes the `/pr` workflow.
2. **Scoped Staging & `/pr` Packages**:
   - `integrator` resolves `[workflow.review]` and `[workflow.tracker]` from `config/akashic.toml` (or workspace heuristics) via `/pr`.
   - Stage strictly within assigned file boundaries (never `git add .` or `git add -A`).
   - Record Package B verification evidence in the configured tracker (or Vault ticket) and commit/submit Package A.

---

## Stage 6: Herdr Completion Receipt (When in a Lane)

If the implementation was triggered by a Herdr Kickoff Brief (`/tmp/handoff-<session>-<lane>.md`), write the final Completion Receipt to:
`/tmp/handoff-<session>-<lane>-result.md`

Adhere strictly to the required schema:

```markdown
# Lane Completion Receipt: <lane>

- **Session**: <session-id>
- **Lane**: <lane>
- **Topic**: <topic>
- **VERDICT**: <PASSED | FAILED | BLOCKED>
- **WORKFLOW**: /implement
- **COMMITS**:
  - <commit-sha and message, or none>
- **FILES_MODIFIED**:
  - <path/to/modified/file>
- **STAGE_1_VERIFICATION**:
  - State: <tested revision or worktree snapshot>
  - Command: <command or manual procedure>
  - Expected: <planned outcome>
  - Result: exit <code> - <observed outcome>
  - Gaps: <missing evidence or none>
- **EXPORTED_CONTRACTS**:
  - <exported-interfaces-types-or-apis>
```

> [!IMPORTANT]
> Record the actual outcome, even on failure. Implementation Lanes declare `WORKFLOW: /implement`. Only `VERDICT: PASSED` with supporting evidence permits advancement. For an agreed manual observation without a test command, use `Result: observed - <outcome>`.
