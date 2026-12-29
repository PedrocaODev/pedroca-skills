---
id: adr-0003-context-hygiene-contract
title: "Context Hygiene Contract: 40% Ceiling, Phase Resets, Error Compaction, Primary Source Rule"
type: Decision
status: superseded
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
---

# Context Hygiene Contract: 40% Ceiling, Phase Resets, Error Compaction, Primary Source Rule

We treat the context window as a budget that runs out, not as a log we keep adding to. Reasoning quality drops well before the window is full, so a fixed token number (the earlier "~150k smart zone" in `ask-pedroca`) is the wrong unit: it means different things on a 200k window and on a 1M window. The contract has four rules.

1. **40% ceiling.** Keep an active session below about **40% context utilization**. Above that line is the **Dumb Zone**. The heuristic comes from practitioners, not from a measured threshold for each model, so treat 40% as a trigger to act, not as a hard limit.
2. **Reset at R.P.I. phase boundaries.** Research → Plan → Implement are separate phases. At each boundary, write the phase output to a durable artifact (research note, Spec, Ticket, Handoff), then start the next phase in fresh context: `/clear`, a new Lane, or a Specialist Subagent. Use `/compact` only inside a phase that cannot yet be written down.
3. **Error compaction (12-Factor Agents, Factor 9).** Tool output sent back to an agent holds only the exit status and the smallest failing diagnostics: failing test names, the first relevant assertion or stack frame, compiler errors. Passing output, progress bars, and full logs never enter context. When the full log matters, write it to a file and return the path.
4. **Primary Source Rule.** An agent that read a doc inherits the doc's staleness. Specs, ADRs, Tickets, Handoffs, and research notes describe intent, while live source code, tests, configuration, and command output describe behavior. Before a doc claim drives a code change, verify it against the primary source. When they disagree, the primary source wins unless the doc records a deliberate migration target. Report the disagreement; do not silently follow either one.

## Consequences

- `ask-pedroca` routes phase transitions by utilization, not by token count. `handoff` writes compact, verified-versus-inferred state.
- `runner` and any Verify Role output follow rule 3. The runtime mechanics (output filters, `Stop` hooks) belong to the sibling hardening workstream and are out of scope for this ADR.
- A Handoff or Kickoff Brief marks which claims the author verified against live source and which are inferred, so the next session knows what to re-check.

Source: research note `research-2026-12-07-agentic-engineering-2026-synthesis-and-roadmap`, Executive Summary item 1 and sections 1.6, 1.8, and 1.10.
