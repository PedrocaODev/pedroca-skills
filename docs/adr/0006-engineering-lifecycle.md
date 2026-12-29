---
id: adr-0006-engineering-lifecycle
title: "Research, Plan, Implement and Verify"
type: Decision
status: active
valid_from: 2026-12-29
artifact: adr
scope:
  system: pedroca-skills
  env: production
relations:
  - type: supersedes
    target: ./0003-context-hygiene-contract.md
  - type: supersedes
    target: ./0004-execution-mode-routing-and-verification-sovereignty.md
  - type: supported_by
    target: ../evidence/engineering-lifecycle.md
tags:
  - architecture
  - adr
---
# Research, Plan, Implement and Verify

We used to require a fresh session at every phase boundary. This separated planning from execution but made even small changes depend on a handoff. Verification also lacked a distinct outcome. A passing test during implementation could conceal a gap in the original plan.

## Decision

Use four Lifecycle Phases for engineering changes. A request for a single phase ends with that phase's output. Reuse valid work from earlier phases.

| Phase | Responsibility | Ready to advance when |
| --- | --- | --- |
| Research | Compare intent, behavior, constraints and assumptions with source, tests and configuration. | The facts and remaining uncertainties are clear enough to choose an approach. |
| Plan | Define scope, acceptance criteria, test seams and the expected result of each test or observation. | The next person can implement and evaluate the change within the agreed boundaries. |
| Implement | Make the scoped change. Run focused tests during each slice. | The change and its known limitations are available for independent evaluation. |
| Verify | Run the planned tests, builds and linters on the final state. Record any agreed manual observations. Compare the results and diff with the plan. | The evidence supports each required outcome. The reviewer finds no unresolved material issues. |

Return to Implement for a defect, Plan for an inadequate criterion, or Research for a false assumption. Repeat affected tests and observations after changes. Count consecutive gate failures across attempts. A passing run resets the count. After two consecutive failures, stop direct fixes and escalate. Report missing evidence as blocked.

## Context and execution

- Keep a small change in one session. For larger work, preserve findings, decisions and evidence in the existing Spec, Ticket, Handoff or Completion Receipt. A phase transition alone requires no new file.
- Reassess around 40% context use. Save state before a reset or transfer. Use compaction within a phase when a handoff is premature. Keep only the exit status, relevant diagnostics and full log path in working context.
- Compare guidance with primary sources. Distinguish an intentional migration from a mistaken assumption about current behavior.
- Use a Deterministic Workflow for known steps with predictable results. Use a bounded Ralph Loop for eligible Tickets with runnable tests. Use an Interactive Session for open decisions. These Execution Modes share the lifecycle.
- A DAG Phase schedules independent Tickets. Stage 1 evaluates each Lane. Stage 2 evaluates the combined change. The integration result can differ from every individual Lane result.

## Acceptance and delivery

An author can run local tests, builds and linters. Independent acceptance requires deterministic evidence and a fresh Verify Role or human review. Code review examines the diff and test coverage. A checklist or a completion claim alone cannot establish that commands passed.

Ralph may checkpoint a failed attempt on its own branch. The checkpoint preserves work for a retry. Only a passing run on the same Git tree can advance. Delivery also requires authorization. A human reviews the diff and test seams before a merge to the default branch.
