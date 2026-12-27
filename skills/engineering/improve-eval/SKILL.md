---
name: improve-eval
description: Use only when the user explicitly invokes this skill. Improve a model-powered task against an existing runnable eval. Use for eval hill-climbing or controlled changes to prompts, models, tools, or workflows with a baseline and measurable target.
license: Apache-2.0
disable-model-invocation: true
---

# Improve a task against an eval

Require a runnable eval, a baseline, and a grader that can detect the target change. If any is missing, identify the prerequisite and use `build-eval` when available. Run an authorized local slice when needed to check runner wiring, baseline variation, and sensitivity to a relevant known failure.

## Fix the comparison

Record the objective, quality floors, allowed changes, evaluation slice, stopping condition, and any spend ceiling. Use the project's current runner and run records. Freeze case IDs, splits, grading, and metrics for the comparison. If the rubric or dataset must change, start a new comparison and rerun the baseline under the new contract.

Keep the final holdout out of candidate selection. Record the baseline variant and relevant configuration. Check that the parameter under test reaches the application and every downstream call that should use it. Get authorization before paid or external runs outside the current approval. Apply the same rule if the runner changes what it sends or where it sends it.

## Iterate and measure

1. State one hypothesis tied to a measured failure. Make one scoped change for the candidate variant.
2. Compare against the baseline and the current best variant on the same tuning cases. Use matched repeats if scores vary. Keep grades, failed attempts, and measured cost or latency. Report incomplete runs with their counts.
3. Keep the candidate only if it improves on the current best and clears the agreed thresholds and guardrails. If a change fails, undo only the edits for that round. Record the evidence for either decision.
4. Resume by variant, case ID, and repetition. Check run identity and expected counts before treating a completion message as success. Use the available job runner or a foreground command.

For cost or latency objectives, include retries and grader overhead where applicable. Keep quality and failure rates within the agreed limits. Read `optimize-llm-performance` if profiling is also requested and that skill is available.

Stop at the agreed bound, when improvement stalls, or when the next run needs new authorization. Use the final holdout for one comparison of the chosen candidate and the original baseline, with the planned repeats. If the holdout fails, report it and restore the baseline by undoing only the experiment's edits.

Return the winning or retained variant, exact run command, baseline and candidate results, coverage, variation, cost where available, and unresolved regressions. Link saved run artifacts. State whether you applied the chosen change.

Adapted from Anthropic's [eval improvement and cost search workflows](https://github.com/anthropics/skills/tree/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/evals). This version changes run control, state, and provider assumptions for cross-harness use.
