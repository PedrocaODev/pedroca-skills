---
name: stress-test
description: Challenge a plan or decision with counterexamples and identify what evidence would change the recommendation.
disable-model-invocation: true
---

Keep the review read-only. Start from the user's intended outcome and constraints. If ambiguity changes the verdict, use `/align-intent` to resolve it.

1. Identify the assumption whose failure would most affect the outcome. Check the available evidence, including evidence that supports the plan.
2. Give a concrete counterexample. Trace what would fail, who would notice and which requirement would break. Distinguish a demonstrated failure from a hypothetical risk.
3. Compare the plan and the smallest viable correction against the same constraints. If the plan holds, say why. Do not invent objections to fill a list.
4. Recommend keeping, revising or testing the plan. Name the smallest check that could change your recommendation.

Lead with the verdict. Include only findings that affect the decision. Ask a question only when the answer could change the verdict.
