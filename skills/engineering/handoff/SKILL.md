---
name: handoff
description: Compact the current conversation into a handoff document for another agent to pick up.
argument-hint: "What will the next session be used for?"
---

Write a handoff document summarising the current conversation so a fresh agent can continue the work. Save to the temporary directory of the user's OS by default (not tracked in Git). When handing off an in-flight worktree across harnesses (`claude`, `agy`, `pi`, `opencode`), you may write it to `.akashic/handoff.md` (kept git-ignored and cleared on `/pr`) so the next CLI finds verified state without external memory daemons.

Include a "suggested skills" section in the document, which suggests skills that the agent should invoke.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Write a handoff at an R.P.I. phase boundary (Research → Plan → Implement) or when the session nears 40% context utilization, so the next phase starts in fresh context.

Mark every claim about the codebase as **verified** (name the file, line, or command that proved it) or **inferred**. The next agent re-checks inferred claims against live source before acting on them: an agent that reads a doc inherits the doc's staleness.

Record failures compactly: the exit status, the command, and the smallest failing diagnostics (failing test names, the first relevant error or stack frame). Leave out passing output and full logs; if a full log matters, save it to a file and give its path.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.
