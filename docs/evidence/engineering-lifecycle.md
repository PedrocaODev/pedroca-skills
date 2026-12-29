---
id: evidence-engineering-lifecycle
title: "Lifecycle and verification observations"
type: Evidence
status: active
valid_from: 2026-12-29
scope:
  system: pedroca-skills
  env: production
relations: []
---
# Lifecycle and verification observations

The December 29 review found three differences between the documented workflow and its execution.

- The README included `implement`. The project config and `init_config` both omitted it. Comparing the two configs alone missed the omission.
- The router permitted continuing a small task, while the context rule required a reset at each boundary.
- In `tests/test_lane_runtime.py`, `test_passes_on_promise_and_green_verify` checks two checkpoint commits. The first reports failure. The second passes. Only the successful run produces an accepted receipt.

Run `./tools/verify.sh` from the repository root to reproduce the workflow tests and strict Vault lint. The fixtures exercise scripted outcomes. They cannot establish how a live model will interpret the instructions.

The review also exposed failure cases that now have regression tests.

- The local Ticket template used a field the DAG compiler ignored. `test_ticket_template_preserves_stage1_command` compiles the template with a sample command.
- A success claim could omit evidence or contradict the recorded result. `test_rejects_missing_or_conflicting_evidence` exercises both cases.
- A hook can change the tested files and leave the worktree clean. `test_hook_cannot_change_the_verified_tree_and_still_pass` reproduces that change. The runner compares Git trees before it reports success.
- A run of two failed attempts must stop. `test_green_progress_resets_failure_count` also exercises alternating outcomes.
