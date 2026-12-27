# Latency per completed task

Define the wait the user actually experiences. For streaming, distinguish time to first event, first useful output, and completion. For agent workflows, include tool waits, retries, and time until the task is usable. Compare the median and a tail percentile when the sample supports it. Include failure and timeout rates.

Use application timing or traces to separate queueing, provider calls, response generation, tool execution, and application work. Attribute elapsed time along the critical path when operations overlap. Record workload, region, concurrency, and cold or warm state. Compare equivalent conditions and report sample size.

| Driver | Candidate change and tradeoff |
| --- | --- |
| Long time to first useful output | Stream useful partial results if supported. Check that the user sees usable progress and measure completion time independently. |
| Slow model calls | Reduce input or output work, check supported caching, or evaluate a different model or effort level. Check quality on the same tasks. |
| Long tool path | Run independent calls concurrently where permitted. Preserve order for dependent calls and bound concurrency to avoid queueing or throttling. |
| Retries or queueing dominate the tail | Fix the retry cause or adjust load and scheduling. Include failures and rate limits in the comparison. |
| Repeated warm-up work | Reuse resources where supported. Measure warm-up cost and cold traffic as well as steady state. |

Adapted from Anthropic's [latency optimization guide](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/shared/latency-optimization.md). This version measures from application telemetry and uses deployment capabilities to select changes.
