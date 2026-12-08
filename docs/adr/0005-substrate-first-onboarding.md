---
id: adr-0005-substrate-first-onboarding
title: "Substrate-First Onboarding and Lehrwerkstatt Feedback"
type: Decision
status: active
valid_from: 2026-12-07
artifact: adr
scope:
  system: pedroca-skills
  env: production
relations:
  - type: depends_on
    target: ./0004-execution-mode-routing-and-verification-sovereignty.md
tags:
  - architecture
  - adr
  - onboarding
  - security
---

# Substrate-First Onboarding and Lehrwerkstatt Feedback

Agent reliability comes mostly from the substrate the agent runs on, not from the model choice. Shopify reports that River's merge rate rose from 36% to 77% through feedback and skill refinement alone, with no model change. Its gains in mobile work came after it added build and simulator sandboxes. So `setup-pedroca-skills` checks the substrate before it enables autonomous Execution Modes (ADR-0004):

1. **Reproducible toolchain.** One pinned, documented command installs the toolchain and one runs the build (`mise`, `nix`, `uv`, a lockfile, a devcontainer). Agent, CI, and human run the same commands.
2. **Fast deterministic test wall.** The test gate runs locally, without network flakiness, fast enough to run on every iteration, and its failures can be compacted (ADR-0003 rule 3). A repository without this wall is not eligible for Ralph Loops.
3. **Lehrwerkstatt feedback.** Every recurring agent mistake becomes a durable artifact that the next run reads: a lint rule, a test, a directory rule, or a skill edit. Prefer an executable check over a new prose line in `AGENTS.md`. The debugging trail stays in shared artifacts (Vault, PR threads), not in private chat.
4. **Active un-learning.** When guidance is reversed, retire it in the Vault: the successor declares `supersedes` and the predecessor gets `status: superseded`. Guidance with no successor gets `status: deprecated`. Stale guidance is not left `active`, because agents follow what they read.
5. **Break the Lethal Trifecta.** Any agent run that combines (a) private data, (b) untrusted content, and (c) an external network or exfiltration channel must remove at least one of the three at the OS or network layer (sandbox, allow-list proxy, credential replacement), not with a prompt instruction. Untrusted input (issue text, fetched pages, third-party binaries) never reaches an agent that holds credentials and open network access.

`archived` is not an OKF status value. Use `superseded` or `deprecated`. Sandbox and runner mechanics are owned by the sibling hardening workstream.

Source: research note `research-2026-12-07-agentic-engineering-2026-synthesis-and-roadmap`, Executive Summary items 3 and 4 and sections 1.3, 1.11, and 1.12.
