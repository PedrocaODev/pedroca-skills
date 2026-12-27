# Cost per completed task

Measure total spend for the workload and divide by the number of tasks that meet the success criteria. Always report the success rate with this ratio. If no task succeeds, report spend and failures and mark the ratio undefined.

Attribute spend to app calls, retries, fallbacks, grader calls, tools, and other metered resources as applicable. Prefer provider billing or observed usage. Keep raw counters for provenance when permitted. Translate each provider's counters to the cost categories its pricing defines. Check whether the provider includes cached counts in input totals. Label each figure as billed or estimated, with the pricing date and deployment.

Choose changes based on the measured cost driver.

| Driver | Candidate change and tradeoff |
| --- | --- |
| Large repeated input | Stabilize shared prefixes or use caching if the deployment supports it. Compare cold and warm traffic and include cache writes or storage. |
| Large unique input or tool results | Retrieve or expose only the needed context. Measure answer quality and tool selection on cases that need the removed material. |
| Repeated calls or failed attempts | Remove redundant requests or correct retry causes. Include any added routing or verification costs. |
| Excess output or model effort | Tune the budget on a representative eval. Track truncation, incomplete tasks, and any rework. |
| Flexible completion time | Evaluate batching if supported. Include queue time and any effect on deadlines. |
| Model choice | Compare actual served models and fallback behavior. Measure total task cost and quality, including additional calls. |

Adapted from Anthropic's [cost optimization guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/cost-optimization.md). This version uses provider-specific billing evidence and selects changes from the measured workload.
