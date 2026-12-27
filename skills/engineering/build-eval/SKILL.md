---
name: build-eval
description: Use only when the user explicitly invokes this skill. Build or repair a repeatable evaluation for a model-powered app or agent. Use when defining cases, calibrating a grader, setting up an eval runner, auditing eval health, or recording a first baseline.
license: Apache-2.0
disable-model-invocation: true
---

# Build an eval

Identify the app entry point, target behavior, and decision the eval must support. Reuse the project's data, runner, and graders where they measure that behavior. Record the target configuration and which dependencies run live, from fixtures, or as stubs.

## Choose cases and calibrate scoring

- Sample representative successes, costly failures, and edge cases. Give each case a stable ID and an expected outcome or rubric reference. Group near-duplicates and shared source material before assigning splits.
- Keep a holdout apart from prompt examples, grader calibration, and tuning. Limit sensitive data to the authorized runner and destinations. Use redacted or synthetic cases when those preserve the behavior under test.
- Prefer deterministic grading for observable outcomes. For judgment calls, write a concrete rubric and compare scores against human-labeled examples. If using a model judge, pin its configuration, hide variant labels, and check for position or verbosity bias where applicable.
- Pilot cases with known good and known bad outputs. Check whether scoring catches the target failure. Record disagreement and uncertainty before using the grader for regressions.

## Run and record the baseline

Use the real application entry point or document the gap introduced by a fixture. Keep app calls, grading, and reporting separable enough to diagnose failures. Check one path end to end locally before any paid pilot. A paid pilot needs an authorized scope and budget. Use existing approvals when they cover the run.

Record per-case results and aggregate metrics. If the eval will guide improvements, take the working baseline on the tuning split and reserve the holdout for final validation. Keep execution errors, timeouts, and truncations distinct from scored failures. Disclose how missing data affects the denominator. Use repeats for variable outputs and report the observed variation. Record the exact command, case split, rubric version, configuration, coverage, and baseline score.

When the project has no format, use [run records](references/run-records.md) to produce a portable handoff. For a health audit, return defects in cases, execution, scoring, and reporting with the evidence that each defect affects the decision.

Deliver the runnable eval, scoring contract, and baseline or the precise prerequisite that blocks it. Once the baseline can detect the desired change, it can support `improve-eval`.

Adapted from Anthropic's [build-eval and eval health workflows](https://github.com/anthropics/skills/tree/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/evals). This version changes the runner, storage, scoring, and reporting guidance for cross-harness use.
