# pedroca-skills

Repository instructions for developing and maintaining `pedroca-skills`.

## Engineering lifecycle

Follow Research → Plan → Implement → Verify. Use [CONTEXT.md](CONTEXT.md) for terms and [ADR-0006](docs/adr/0006-engineering-lifecycle.md) for phase transitions.
Check the affected skills, callers and tests. Define expected behavior before edits. For workflow changes, compare generated files with the repository defaults.

## Verification & Integrity

- **Full verification gate** — Run `./tools/verify.sh` on the final changes. It runs the tests and checks the strict Akashic JSON report for `docs/`. Record the verdict and any limits on what the tests establish.
- **Domain glossary**: Use canonical terms from `CONTEXT.md` (`Orchestrator`, `Lane`, `Specialist Subagent`, `Vault`, `Spec`, `Ticket`, `Kickoff Brief`, `Completion Receipt`).
- **Invocation guards** — `tests/test_invocation_guards.py` pins `babysit-pr`, `stress-test` and `to-questionnaire` to explicit user invocation. It keeps `align-intent`, `align-with-docs`, `handoff`, `implement` and `pr` available to the model. Keep the SKILL.md flag and Codex `allow_implicit_invocation` policy aligned. Update the contract and cited spec/ticket deliberately if changing the pinned skills.

## Installed Skills and `npx skills`

Edit skill source under `skills/<layer>/<name>/` in this checkout. On the maintainer's machine, global installs from GitHub are copies under `~/.agents/skills/<name>/`. The CLI records the repository and source path for each installed skill in `~/.agents/.skill-lock.json`. Refresh the installed files to test edits through a runtime that uses a global copy.

- To install a published skill globally, run `npx skills add PedrocaODev/pedroca-skills -g --skill <name>`. Select the runtimes that should receive it.
- After a skill change reaches GitHub, run `npx skills update -g --source PedrocaODev/pedroca-skills` to refresh this repository's installed skills. Append the skill name to update only that skill.
- To test unpublished changes in Codex, run this command from a test project.

  ```sh
  npx skills add /path/to/pedroca-skills -p --skill <name> -a codex
  ```

  This copies the skill into that project's `.agents/skills/`. Run the command again after changes. Include scripts, references, and runtime metadata when you compare copies.

- To list global installs, run `npx skills list -g`. To list installs for the current project, run `npx skills list`. See the [Skills CLI reference](https://github.com/vercel-labs/skills/blob/main/docs/commands.md) for available flags.

## Omarchy Agent Runtime Setup

On the maintainer's Omarchy machine, `~/.agents/AGENTS.md` contains shared global instructions and `~/.agents/skills/` contains shared user skills. Read the shared instructions for host-wide conventions. Check the current paths against the table. For other runtimes or config overrides, inspect the installed `omarchy-agent-instructions` script.

| Runtime | Global instruction symlink to `~/.agents/AGENTS.md` | Shared skill access |
| --- | --- | --- |
| Codex | `~/.codex/AGENTS.md` | Individual links in `~/.codex/skills/` point to skills in `~/.agents/skills/`. |
| Claude Code | `~/.claude/CLAUDE.md` | Individual links in `~/.claude/skills/` point to skills in `~/.agents/skills/`. |
| OpenCode | `~/.config/opencode/AGENTS.md` | `~/.config/opencode/skills` points to `~/.agents/skills/`. |
| Pi | `~/.pi/agent/AGENTS.md` | Check `~/.pi/agent/skills/` or the path under `PI_CODING_AGENT_DIR`. |

`~/.config/agents/skills` also points to `~/.agents/skills/`. The `omarchy*` skill links in Codex and Claude Code point to Omarchy's packaged skills under `/usr/share/omarchy/default/agents/skills/`. Optional skill packs live under `~/.agents/skill-packs/` and can be linked into individual projects.

### Troubleshoot a stale, missing, or duplicated skill

1. Check which runtime and project the session uses. Check its skill catalog and the project's `.agents/skills/` or runtime-specific skill directory.
2. Inspect the runtime's skill path with `ls -ld`. Resolve the target with `realpath -e`. For a global install from this repository, use the lock entry's source path to locate the skill in this checkout.
3. Compare the file the runtime resolves with the source file. After you correct the copy or link, check discovery in a new session of the same runtime.
