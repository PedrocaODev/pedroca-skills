---
id: adr-0004-execution-mode-routing-and-verification-sovereignty
title: "Execution Mode Routing and Verification Sovereignty"
type: Decision
status: superseded
valid_from: 2026-12-07
artifact: adr
scope:
  system: pedroca-skills
  env: production
relations:
  - type: depends_on
    target: ./0003-context-hygiene-contract.md
tags:
  - architecture
  - adr
  - workflow
  - verification
---

# Execution Mode Routing and Verification Sovereignty

Before work starts, pick an **Execution Mode** with the first matching rule. Pay for the latency and nondeterminism of an agent loop only when the work needs open-ended judgment.

1. **Deterministic Workflow.** The steps and their order are known in advance and each step has a checkable output (scaffold an artifact, compile a DAG, run a lint, regenerate a file). Run a script or a fixed chain of commands. Use no agent loop, or one bounded agent call per step.
2. **Ralph Loop.** The work is a queue of well-specified Tickets, each with acceptance criteria and a test gate (bugfix queues, repetitive migrations, data authoring). Run one Ticket per fresh process. State lives only on disk (git, Tickets, plan file). Every iteration must pass the test gate before it commits. Cap the iteration count.
3. **Interactive Session.** The work is exploratory, ambiguous, or design-heavy (`align-with-docs`, `diagnosing-bugs`, `wayfinder`, `improve-codebase-architecture`). Run a human-in-the-loop session that follows ADR-0003: `/compact` inside the phase, `/handoff` or a Spec at the phase boundary.

When no rule matches cleanly, the work is under-specified: route it to an Interactive Session until it can be written as Tickets.

## Verification Sovereignty

1. **No self-approval.** The context that wrote a change never approves it. Approval comes from deterministic exit codes (compiler, types, linter, tests) and a fresh-context Verify Role (`runner`, then `code-review`). Agent self-assessment ("looks correct") is not evidence.
2. **Human diff and test-seam sign-off.** Before a merge to the default branch, a human reads the diff and the test seams. The human confirms that the tests exercise real behavior at a public seam, not a mock of the code under test. Automated gates remove the mechanical review work; they do not replace this sign-off. It is mandatory for security boundaries, parsers, and hot paths.
3. Ralph Loops and Lanes may commit to their own branches after their gates pass. Only the human sign-off authorizes the merge.

## Considered Options

- **Fully autonomous verifier swarms with no human gate.** Rejected for this framework's solo-owner scale. Agents that write both code and tests can make the gate pass with circular mocks (test theater), and only a human seam check catches that reliably.
- **Human review of every iteration.** Rejected. It moves mechanical checking back onto the human and removes the throughput a Ralph Loop provides.

Source: research note `research-2026-12-07-agentic-engineering-2026-synthesis-and-roadmap`, Executive Summary item 2 and sections 1.4, 1.6, 1.9, 1.10, and 2.2 (items 2 and 3). The Ralph Loop runtime (`scripts/`) is owned by the sibling hardening workstream.
