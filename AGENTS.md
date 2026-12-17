# pedroca-skills

Repository instructions for developing and maintaining `pedroca-skills`.

## Verification & Integrity

- **Full verification gate**: Run `./tools/verify.sh` (runs `pytest tests/ -q` and `akashic lint --strict --vault docs`).
- **Domain glossary**: Use canonical terms from `CONTEXT.md` (`Orchestrator`, `Lane`, `Specialist Subagent`, `Vault`, `Spec`, `Ticket`, `Kickoff Brief`, `Completion Receipt`).
- **Invocation guards**: `tests/test_invocation_guards.py` pins which skills stay `disable-model-invocation: true` (`babysit-pr`) vs model-invocable (`implement`, `pr`); update the contract and cited spec/ticket deliberately if changing either.

## Installation & Update Rule

- Skills installed via `npx skills add PedrocaODev/pedroca-skills` are **copied** into `~/.agents/skills/` (tracked in `~/.agents/.skill-lock.json`), **not** symlinked to this checkout.
- After modifying skills here and pushing to `PedrocaODev/pedroca-skills`, refresh installed copies with `npx skills update`.
- When testing edits locally before pushing, sync the modified `SKILL.md` into `~/.agents/skills/<name>/SKILL.md` (or run `npx skills add /path/to/pedroca-skills`).
