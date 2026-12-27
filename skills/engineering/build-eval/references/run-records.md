# Portable eval run records

Use the project's existing run format first. For a new eval, a small directory such as `evals/runs/<run-id>/` can hold a manifest, per-variant results, and a summary. Keep cases and rubrics in the project's normal test or eval directories. Store trace data only where the project permits it.

- **Manifest**. Record the runner command, dataset and rubric versions, case IDs and splits, target configuration, grader configuration, and planned repetitions. If a model endpoint returns a served model ID, record it on each corresponding result and explain any expected alias resolution.
- **Results**. Use one terminal result for each `(variant, case_id, repetition)`. Record the status and grade when scored. Keep retry attempts in a separate error log with their class and any measured cost. Record missing measurements as absent. Record zero only when the measurement reports zero.
- **Summary**. Report the metric definition, scored and expected counts, error and truncation counts, aggregate score, and variation when measured. Include a baseline ID and the change under test for each non-baseline variant.

Use `results.jsonl` per variant when appendable records simplify resume. Resume only when case, rubric, and configuration match the saved run. Skip completed records. Retain failed attempt history so retries still count against the budget. Regenerate the summary from saved results and check counts for missing or duplicate records.

Use raw provider usage as provenance when permitted. Normalize units and cache accounting before comparing providers. Record spend for app calls and graders when available. Label each cost as billed or estimated.

Adapted from Anthropic's [eval report contracts](https://github.com/anthropics/skills/tree/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/evals/report). This version changes the layout and fields for projects that lack a run format.
