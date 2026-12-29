---
name: domain-modeling
description: Clarify domain terminology, maintain a project's glossary and record agreed architectural decisions for the user or a calling skill.
---

# Domain Modeling

Use the project's language to distinguish concepts that change behavior. Reuse settled terms and decisions. Respect the caller's write permissions. For a discussion or review, keep proposed changes in the conversation.

## File structure

Most repos have a single context:

```
/
├── CONTEXT.md
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

If a `CONTEXT-MAP.md` exists at the root, the repo has multiple contexts. The map points to where each one lives:

```
/
├── CONTEXT-MAP.md
├── docs/
│   └── adr/                          ← system-wide decisions
├── src/
│   ├── ordering/
│   │   ├── CONTEXT.md
│   │   └── docs/adr/                 ← context-specific decisions
│   └── billing/
│       ├── CONTEXT.md
│       └── docs/adr/
```

These examples assume a Vault under `docs/`. Check `vault.path` in `config/akashic.toml` and the context map for the actual paths. Create files only when there is an agreed change to record.

## Resolve differences in meaning

1. Check the relevant glossary, ADRs, examples and tests. If two terms describe the same concept, use the established name.
2. If a term has two plausible meanings, compare the outcomes in one concrete scenario. Use `/align-intent` only when the difference matters and the user owns the decision. Reuse any answer the caller already obtained.
3. Distinguish a requested change from a dispute about current behavior. For example, code that cancels whole orders can coexist with a request for partial cancellation. The open question might be whether a customer can cancel a shipped item. Check existing policy first.

## Record agreed terms

For an authorized glossary change, update the owning context's `CONTEXT.md` using [the glossary format](./CONTEXT-FORMAT.md). Keep the glossary limited to domain definitions. Keep hypotheses, test scenarios and implementation details separate.

## Offer ADRs sparingly

Only offer to create an ADR when all three are true:

1. **Hard to reverse** — the cost of changing your mind later is meaningful
2. **Surprising without context** — a future reader will wonder "why did they do it this way?"
3. **The result of a real trade-off** — there were genuine alternatives and you picked one for specific reasons

If any condition is missing, skip the ADR. Check for a prior decision before creating a new record. If the Vault lacks configuration, return the proposed text and point to `/setup-pedroca-skills`.

For an authorized ADR, use `setup-pedroca-skills/scripts/okf_bootstrap.py adr` with the next free number. Follow [the ADR format](./ADR-FORMAT.md). After Vault edits, run `akashic lint --strict --json` and check that `valid` is true.
