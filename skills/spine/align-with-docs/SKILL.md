---
name: align-with-docs
description: Align on intent in a repository and record agreed domain terms and architectural decisions. Use for requirements discovery with documentation.
---

1. **Read the existing agreement.** Check `CONTEXT.md`, relevant Specs and ADRs, and the source or tests for the affected behavior. Use `vault.path` from `config/akashic.toml` to locate the Vault.
2. **Align on intent.** Apply `/align-intent` with that context. Reuse any existing summary and earlier answers. Keep statements provisional while a material choice remains open.
3. **Record only agreed changes.** For discussion-only requests, keep the result in the conversation. Otherwise, pass changed terms, settled trade-offs and permitted edits to `/domain-modeling`. Follow its glossary and ADR rules, including `setup-pedroca-skills/scripts/okf_bootstrap.py adr` and Vault lint. Reuse existing records when nothing changed.
4. **Return a short handoff.** Lead with the intent. Separate Research findings from the proposed Plan. Include any known behavior as an observable example. Link settled design decisions and list any unresolved choices separately. Report changed paths. Leave the handoff in the conversation for `/to-spec` unless the user requested another destination.

Example for a payment with an uncertain result

- **Intent** — Let the customer resume a payment without a second debit.
- **Behavior** — After a restart, the customer sees the status of the original payment. The app submits no second payment.
- **Design** — The storage mechanism remains open. No ADR is due.
