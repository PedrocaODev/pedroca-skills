---
name: code-review
description: Review the changes since a fixed point (commit, branch, tag, or merge-base) along three axes — Standards (does the code follow this repo's documented coding standards?), Spec (does the code match what the originating issue/spec asked for?), and Complexity (what time and space costs do the changed algorithmic paths have?). Runs all three reviews in parallel sub-agents; Spec skips when no spec is available, while Complexity always runs. Reports them side by side. Use when the user wants to review a branch, a PR, work-in-progress changes, or asks to "review since X".
---

Review the changes against a fixed point along three axes.

- **Standards** — does the code conform to this repo's documented coding standards?
- **Spec** — does the code faithfully implement the originating issue / spec?
- **Complexity** — what time and peak auxiliary-space costs do the changed algorithmic paths have, before and after the change?

All three axes run as **parallel sub-agents** so they don't pollute each other's context. Spec skips only when no spec is available; Complexity always runs. This skill aggregates their findings and assessments separately.

In Verify, review the final diff independently of its author. Compare reported commands and results with the planned criteria and the actual revision. Identify missing, stale or inconclusive evidence. A favorable review cannot substitute for an unrun check.

The repository configuration and issue tracker conventions are defined in `config/akashic.toml` — run `/setup-pedroca-skills` if `config/akashic.toml` is missing.

## Process

### 1. Pin the fixed point

Use the requested comparison. For an uncommitted change or pre-commit review, default to the current `HEAD` as the baseline. For a branch review, use the agreed base ref. Ask only if the baseline is unclear.

- **Working tree** — Capture `git diff HEAD --` and `git ls-files --others --exclude-standard`. Include staged, unstaged and in-scope new files. Inspect new files as additions. For a staged-only request use `git diff --cached --` and the index versions.
- **Committed changes** — Capture `git diff <fixed-point>...HEAD` and `git log <fixed-point>..HEAD --oneline`. Use the merge base for the comparison.

Resolve the baseline and check that the selected changes exist. A new file alone can be the entire change. Give all three reviewers the same scope, commands, new files and commit list. For an empty scope, report that there is nothing to review.

### 2. Identify the spec source

Look for the originating spec, in this order:

1. Issue or ticket references in the commit messages (`#123`, `Closes #45`, GitLab `!67`, etc.) — fetch via `docs/tickets/` or the tracker configured in `config/akashic.toml`.
2. A path the user passed as an argument.
3. A spec file under `docs/specs/` (or `docs/`) matching the branch name or feature.
4. If nothing is found, ask the user where the spec is. If they say there isn't one, the **Spec** sub-agent will skip and report "no spec available".

### 3. Identify the standards sources

Anything in the repo that documents how code should be written, such as `CODING_STANDARDS.md` or `CONTRIBUTING.md`.

On top of whatever the repo documents, the Standards axis always carries the **smell baseline** below — a fixed set of Fowler code smells (_Refactoring_, ch.3) that applies even when a repo documents nothing. Two rules bind it:

- **The repo overrides.** A documented repo standard always wins; where it endorses something the baseline would flag, suppress the smell.
- **Always a judgement call.** Each smell is a labelled heuristic ("possible Feature Envy"), never a hard violation — and, like any standard here, skip anything tooling already enforces.

Each smell reads *what it is* → *how to fix*; match it against the diff:

- **Mysterious Name** — a function, variable, or type whose name doesn't reveal what it does or holds. → rename it; if no honest name comes, the design's murky.
- **Duplicated Code** — the same logic shape appears in more than one hunk or file in the change. → extract the shared shape, call it from both.
- **Feature Envy** — a method that reaches into another object's data more than its own. → move the method onto the data it envies.
- **Data Clumps** — the same few fields or params keep travelling together (a type wanting to be born). → bundle them into one type, pass that.
- **Primitive Obsession** — a primitive or string standing in for a domain concept that deserves its own type. → give the concept its own small type.
- **Repeated Switches** — the same `switch`/`if`-cascade on the same type recurs across the change. → replace with polymorphism, or one map both sites share.
- **Shotgun Surgery** — one logical change forces scattered edits across many files in the diff. → gather what changes together into one module.
- **Divergent Change** — one file or module is edited for several unrelated reasons. → split so each module changes for one reason.
- **Speculative Generality** — abstraction, parameters, or hooks added for needs the spec doesn't have. → delete it; inline back until a real need shows.
- **Message Chains** — long `a.b().c().d()` navigation the caller shouldn't depend on. → hide the walk behind one method on the first object.
- **Middle Man** — a class or function that mostly just delegates onward. → cut it, call the real target direct.
- **Refused Bequest** — a subclass or implementer that ignores or overrides most of what it inherits. → drop the inheritance, use composition.

### 4. Spawn all three sub-agents in parallel

**Standards sub-agent prompt** — include:

- The full diff command and commit list.
- The list of standards-source files you found in step 3, **plus the smell baseline from step 3** pasted in full — the sub-agent has no other access to it.
- The brief: "Report — per file/hunk where relevant — (a) every place the diff violates a documented standard: cite the standard (file + the rule); and (b) any baseline smell you spot: name it and quote the hunk. Distinguish hard violations from judgement calls — documented-standard breaches can be hard, but baseline smells are always judgement calls, and a documented repo standard overrides the baseline. Skip anything tooling enforces. Under 400 words."

**Spec sub-agent prompt** — include:

- The diff command and commit list.
- The path or fetched contents of the spec.
- The brief: "Report: (a) requirements the spec asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec line for each finding. Under 400 words."

**Complexity sub-agent prompt** — include:

- The captured comparison from step 1, including new files. Use its baseline for the before version.
- The brief: "Inspect every changed algorithmic path, plus relevant callers and callees, against its merge-base version. For each changed path, give a compact assessment even when there is no finding: define input sizes such as `n` and `m`; state before and after worst-case, expected, or amortized time and peak auxiliary-space Big-O, labelling the assumption; account separately for output size and retained memory such as caches, allocations/copies, and recursion depth. Consider nested or repeated scans, sorting, library-operation costs, and per-item DB/network calls; distinguish call counts from latency. Mark unavailable baselines, nonalgorithmic changes, and other unknowns explicitly as unknown or not applicable. For each actionable finding, cite file and line, explain the changed cost and why it matters at a realistic scale supported by repository constraints, propose the smallest behavior-preserving improvement, and state its time/space tradeoff. Do not call every O(n²) bound or inferred bound a measured regression, and do not invent workloads or benchmarks. Keep all changed-path assessments; do not use a word cap that can drop them."

If the spec is missing, skip the Spec sub-agent and note this in the final report. Complexity is never skipped for lack of a spec.

### 5. Aggregate

Present the three reports under `## Standards`, `## Spec`, and `## Complexity` headings, verbatim or lightly cleaned. Do **not** merge or rerank findings — the three axes are deliberately separate (see _Why three axes_). For Complexity, retain its compact assessment rows even when they contain no finding. Counts are counts of actionable findings only: do not count pass, unknown, skipped, not-applicable, or no-finding assessment rows. Keep unknown and skipped distinct from pass, and mark the Spec axis skipped when no spec exists.

End with a one-line summary: total actionable findings per axis, each axis's status (`pass`, `fail`, `unknown`, or `skipped` as applicable), and the worst issue _within each axis_ (if any). Don't pick a single winner across axes — that is the reranking the separation exists to prevent.

For each blocking finding, identify the next action. Revisit Research for a false assumption, Plan for a missing criterion, or Implement for a defect. Require new evidence for affected checks after edits.

### 6. Ratchet repeats

After the summary, add a `## Ratchet` section. A **ratchet** turns a repeated mistake into a deterministic check. Mark a hard Standards violation a **repeat** when a prose rule in `AGENTS.md`, `CLAUDE.md`, or `CODING_STANDARDS.md` already covers it, or when git history shows an earlier fix for it (`git log --grep "<keyword>"`, `git log -S "<pattern>"`). For each repeat, name the check that would have caught it (a linter rule, a `tools/verify.sh` step, a pre-commit hook, an `akashic lint` constraint, or a structural test) and the prose line that the check replaces. Judgement-call smells are never repeats: they stay review findings. With no repeats, write `Ratchet: none`.

The ratchet is a recommendation list. It does not change the axis counts or statuses, and the review does not implement it; `/retro` or a follow-up ticket does.

## Why three axes

A change can pass some axes and fail another:

- Code that follows every standard but implements the wrong thing → **Standards pass, Spec fail.**
- Code that does exactly what the issue asked but breaks the project's conventions → **Spec pass, Standards fail.**
- Code that satisfies the standards and spec but makes a changed path too slow or memory-hungry at a realistic scale → **Standards pass, Spec pass, Complexity fail.**

Reporting them separately stops one axis from masking another.
