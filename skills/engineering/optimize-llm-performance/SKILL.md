---
name: optimize-llm-performance
description: Use only when the user explicitly invokes this skill. Reduce model application cost or latency per completed task while preserving quality. Use for measuring and tuning model calls, cache behavior, or agent loops. Covers spend, time to useful output, and end-to-end runtime.
license: Apache-2.0
disable-model-invocation: true
---

# Optimize model application performance

Identify the workload, the metric the user wants to move, and the quality and reliability floors. Check whether the user wants a diagnosis or measured changes. If both cost and latency matter, agree which one governs adoption and what regression the other may tolerate.

1. Measure a representative baseline through the normal entry point. Use current application traces, billing, or evals first. Identify the actual provider, model, deployment, traffic shape, and success criteria. Label estimates and gaps when only code or partial telemetry is available.
2. Attribute the baseline to stages or billable components. Read [cost](references/cost.md) for spend or [latency](references/latency.md) for time. Rank changes by measured contribution and likely tradeoff.
3. Test one change at a time against comparable cases and settings. Use existing approvals for covered work. Before an uncovered paid run, agree on traffic, destination, duration, and a spend ceiling. Use fixtures or available telemetry when a live run lacks authorization.
4. Keep changes only when the measured result clears the objective and the agreed floors. Restore changes that fail. If the user requested a diagnosis, return candidates and the checks needed to test them.

Report the baseline, candidate result, sample size, failure rate, quality metric, and tradeoffs. State the deployment and workload conditions under which the result applies. Link the evidence and note missing measurements. Check provider features and pricing against official documentation before relying on them.

Adapted from Anthropic's [cost](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/cost-optimization.md) and [latency](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/latency-optimization.md) workflows. This version combines baseline and verification steps and changes provider assumptions.
