---
id: research-portable-claude-api-workflows
title: Portability analysis of Claude API workflows
type: Evidence
status: active
valid_from: 2026-12-26
scope:
  system: pedroca-skills
  env: dev
tags:
  - agent-skills
  - portability
  - evals
---

# Portability analysis of Claude API workflows

Start with `prompt-audit` in `skills/engineering/`. It can prove that a useful workflow runs across coding harnesses with only repository reads and a Markdown report. Port `build-eval` next, then use its output to exercise `improve-eval`.

## What the snapshot contains

The local `lab/anthropic/claude-api/` snapshot contains 132 files. It has 72 shared files and 60 language or cURL files. It contains no `SKILL.md` or license file. Git excludes `lab/` locally, so a fresh clone cannot rely on these files. Claude Code documents `/claude-api` as one bundled skill with subcommands and automatic activation on Anthropic SDK imports. The snapshot contains reference material and scripts, so the port needs its own entry points and routing. [Claude Code skill documentation](https://code.claude.com/docs/en/skills).

## Upstream license and source

Anthropic's donation announcement covers the Agent Skills standard and its project assets. Anthropic also documents the bundled Claude API skill as open source and links its public repository. The published `claude-api/SKILL.md` points to the Apache 2.0 license in its own directory. [Donation announcement](https://www.anthropic.com/news/donating-agent-skills-to-the-agentic-ai-foundation), [Claude API skill documentation](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/claude-api-skill), [Published skill license](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api/LICENSE.txt).

A byte comparison with the pinned public revision found 17 identical files and 113 files that share a path but differ in content. The public revision adds `SKILL.md` and `LICENSE.txt`. The local snapshot has two files absent from that revision and the public main-branch history checked by path, `shared/api-sign-in.md` and `shared/managed-agents-secure.md`. Use the pinned public revision as the source for adaptations. The local differences still have unverified provenance. [Pinned public source](https://github.com/anthropics/skills/tree/719bc4d770751e89b8937629f83a2f87bcdef070/skills/claude-api).

## What to port

| Proposed skill or reference | Source in `lab/anthropic/claude-api/` | Implication |
| --- | --- | --- |
| `prompt-audit` | `shared/prompt-audit.md` | Audit model-facing text and tool descriptions. Resolve the target from the project or the request. Treat assumed model behavior as a hypothesis and report it with a proposed diff. This fits alongside `writing-for-agents`, which teaches authoring and editing. |
| `harness-audit` | `shared/harness-audit.md` | Audit request assembly, tool loops, retries, budgets, state, and delegation. Map paths and capabilities to the harness under audit. Preserve permission checks, validators, security controls, and Verification Gates. |
| `build-eval` | `shared/evals/build-eval.md`, `shared/evals/eval-audit.md` | Reuse the project's runner when available. Define cases, scoring, and a baseline. Use the health checklist to assess coverage and grader calibration. Produce a repeatable evaluation of model behavior that complements `verification-planning`. |
| `improve-eval` | `shared/evals/eval-hillclimb.md`, `shared/evals/cost-hillclimb.md` | Require a runnable baseline. Change one variable per round. Fix the scoring contract and keep a holdout for final validation. Persist results by case and repetition, with a round or spend limit. |
| `optimize-llm-performance` | `shared/cost-optimization.md`, `shared/latency-optimization.md`, `shared/latency-optimization/` | Share the baseline and quality-bar workflow. Load cost or latency references as required. Compare cost per completed task, first useful output, and end-to-end time as applicable. Include failures and retries in the comparison. |
| Later migration and integration references | Model/API/SDK migrations, `shared/agent-design.md`, `shared/tool-use-concepts.md`, `shared/async-tools.md`, `shared/opentelemetry.md`, and language examples | Extract portable procedures such as compatibility checks, canaries, rollback, tool lifecycle design, and trace analysis. Use current provider docs for wire formats, version pins, events, and supported capabilities. |
| Provider-specific source material | Managed Agents, preserved-thinking probes, sign-in, Admin API, user profiles, Terraform, cloud platform guides, and language SDK recipes | Link to the exact provider documentation when relevant. Sessions, hosted environments, memory, identity, and billing controls depend on the product and deployment. Keep any future provider-specific helper opt-in. |

## Changes that affect behavior

1. **Skill discovery and invocation.** Use task-specific `name` and `description` fields. Use skill-relative paths for references. Replace `/claude-api <subcommand>` handoffs with standalone skill names and state the prerequisite in the workflow. Document actual dependencies with `compatibility` when useful. Claude Code and Codex offer different invocation controls. Use their optional settings where needed and enforce approval for paid or state-changing operations in the workflow regardless of how it starts. [Agent Skills specification](https://agentskills.io/specification), [Claude Code skills](https://code.claude.com/docs/en/skills), [Codex skill policy](https://developers.openai.com/plugins/deploy/submission-errors).
2. **Execution capabilities.** Replace `AskUserQuestion`, `Bash` with `run_in_background`, `Agent`, and the Claude Platform documentation MCP names with capability checks. Use a normal user question if a dedicated question tool is absent. Run a supported background job, a foreground command, or a resumable batch as the host permits. Make delegation optional. Without browsing or metrics, use available local evidence and mark unsupported findings as unverified. In headless mode, stop before work that requires a missing decision or approval. Source files include `shared/evals/eval-hillclimb.md`, `shared/latency-optimization.md`, and `shared/live-sources.md`.
3. **Model and provider selection.** Replace the implicit flagship fallback with the project's actual deployment or an explicit target. If the target remains unknown, report generic findings and defer model-specific conclusions. Distinguish the model running the skill from the model under test and any model used as a grader. Record requested and served IDs where available. Check aliases and features against the target provider and platform. Keep existing mitigations until measurements support a change. Source files include `shared/prompt-audit.md`, `shared/harness-audit.md`, and `shared/evals/build-eval.md`.
4. **Measurement and billing.** Use application telemetry first. Normalize usage via the existing client or a small provider-specific mapping. For example, Claude's `input_tokens` excludes cache reads and writes. OpenAI exposes cached input as a breakdown of input tokens. Copying the Claude formula into an OpenAI integration can double-count cached input. Include grader and retry costs when the data supports them. Use current price sources and label unavailable values explicitly. [Claude prompt caching](https://platform.claude.com/docs/en/build-with-claude/prompt-caching), [OpenAI prompt caching](https://developers.openai.com/api/docs/guides/prompt-caching).
5. **State and reporting.** Use the project's existing eval directory or choose a project-relative one such as `evals/runs/<run-id>/`. The scaffold accepts `--flow`, so changing the default path requires coordinated documentation and fixtures. Preserve stable case IDs, per-repetition resume, and distinct success and error records. The snapshot contains `build-report-lite.mjs`. It references a fuller `build-report.mjs` that the snapshot lacks. Start with the project's existing exports or a minimal report. Introduce a shared schema only when the build and improvement workflows exchange results. Source files are `shared/evals/report/SCHEMA.md`, `shared/evals/report/runner-scaffold.mjs`, and `shared/evals/report/build-report-lite.mjs`.
6. **Scripts and trust.** The latency probe parses Anthropic stream events and uses Anthropic credential and endpoint settings. The preserved-thinking and user-profile probes also encode Anthropic API behavior. These need provider-specific handling. If a portable runner becomes necessary, preserve its reviewed-harness check, output path containment, and safe rendering of model-generated text. Audit only files within scope. Keep secrets out of traces, reports, and proposed diffs. Reuse the project's authorization and credential flow. Source files include `shared/latency-optimization/latency_probe.py`, `shared/preserved-thinking-migration/drop_block_probe.py`, `shared/user-profiles/profile_check.py`, and `shared/evals/report/runner-scaffold.mjs`.
7. **Provenance and distribution.** Adapt the Apache-licensed public source where it saves work. Record the upstream revision. Include the license with each independently distributed adaptation, retain applicable notices, and mark modified files. If a source version includes a `NOTICE` file, carry forward the applicable notices as required. Use original wording for ideas drawn from files with unverified provenance. Installed skill folders must contain all their own required local files. Keep these specialized workflows in the engineering catalog and use the existing on-demand pack when needed. [Apache License 2.0, section 4](https://www.apache.org/licenses/LICENSE-2.0#redistribution).

## Verification for a future port

- Install a single skill from the checkout and check that its local references resolve with `lab/` absent. Check task activation and output in Claude Code and Codex. Test explicit invocation, implicit discovery where supported, and one adjacent request that should select another skill.
- Run a read-only audit against a local fixture with a prompt workaround, a required permission check, and a secret-bearing fixture file. Check that the report flags the workaround as a hypothesis, preserves the check, and excludes the secret from findings and diff context.
- Run eval workflows against a deterministic local fixture before any paid pilot. Check the baseline, repeatable scoring, resume after interruption, and an untouched holdout. Check a missing-capability path and a provider that reports usage in a different format.
- Run `./tools/verify.sh` for repository tests and Vault lint. Use the runtime checks above to check portability because the repository gate covers repository contracts.

## Implementation sequence

1. Add `prompt-audit` as a standalone, read-only workflow. Use the public source revision above for its audit criteria.
2. Add `build-eval` and `improve-eval`. Reuse existing runners and formats. Define optional project-relative run files for projects that lack an eval format.
3. Add `harness-audit` and `optimize-llm-performance`. Give the latter one baseline workflow and separate cost and latency references.
4. List the five skills in the engineering catalog. Check each package in isolation and exercise representative workflows on a local fixture. Follow with the repository Verification Gate.

Migration guides and provider integration recipes remain references for later work. This port covers the five named workflows.

## Port verification

- The Skills CLI installed all five packages for Codex and Claude Code in a disposable project. Each installed folder contained its license and all required local references. Installer discovery does not exercise runtime activation.
- An independent offline prompt audit found a conflicting output instruction. It preserved the approval check, marked a model workaround as unverified, and skipped the secret-bearing fixture file.
- An independent offline eval exercised the build-to-improvement handoff through the fixture's normal CLI. The run resumed after two records with no duplicates. The candidate improved from 3/5 to 5/5 on tuning cases and from 2/3 to 3/3 on holdout cases.
