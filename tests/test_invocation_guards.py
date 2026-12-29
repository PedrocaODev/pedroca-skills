"""Invocation-guard audit for destructive and delivery skills.

`disable-model-invocation: true` removes a skill from the agent's reach: only a human
typing `/<name>` can start it, and no other skill or agent can load it.

Decisions pinned here (change them deliberately, together with the cited contract):
- babysit-pr: user-invoked. It runs a long watch loop and owns the merge-on-green path.
  No skill or agent loads it.
- align-intent and align-with-docs: model-invocable. The default spine reuses read-only
  alignment before recording decisions (Spec story 8 and Ticket 05).
- stress-test: user-invoked. Critical review requires an explicit request.
- to-questionnaire: user-invoked. A missing fact alone does not request a document.
- handoff: model-invocable. Phase-boundary and context-limit workflows need it autonomously.
- implement:  model-invocable. Spec user story 12 (docs/specs/pedroca-skills-transition.md)
  and ticket 04 removed the guard so Lanes and the Orchestrator can reach it.
  herdr-orchestration still dispatches it as a typed `/implement` prompt.
- pr:         model-invocable. The `integrator` agent preloads it, and the delivery gate
  routes every commit through it.
"""

from __future__ import annotations

from pathlib import Path

import pytest

from test_repo_hygiene import parse_frontmatter

REPO_ROOT = Path(__file__).resolve().parent.parent

USER_INVOKED = {
    "babysit-pr": "skills/engineering/babysit-pr",
    "stress-test": "skills/engineering/stress-test",
    "to-questionnaire": "skills/engineering/to-questionnaire",
}
MODEL_INVOKABLE = {
    "align-intent": "skills/engineering/align-intent",
    "align-with-docs": "skills/spine/align-with-docs",
    "handoff": "skills/engineering/handoff",
    "implement": "skills/spine/implement",
    "pr": "skills/engineering/pr",
}


@pytest.mark.parametrize("name,path", sorted(USER_INVOKED.items()))
def test_user_invoked_skills_are_guarded(name: str, path: str) -> None:
    fm = parse_frontmatter((REPO_ROOT / path / "SKILL.md").read_text(encoding="utf-8"))
    assert fm.get("name") == name
    assert fm.get("disable-model-invocation") is True
    codex_policy = REPO_ROOT / path / "agents" / "openai.yaml"
    if codex_policy.is_file():
        assert "allow_implicit_invocation: true" not in codex_policy.read_text(encoding="utf-8")


@pytest.mark.parametrize("name,path", sorted(MODEL_INVOKABLE.items()))
def test_reachable_skills_stay_model_invocable(name: str, path: str) -> None:
    fm = parse_frontmatter((REPO_ROOT / path / "SKILL.md").read_text(encoding="utf-8"))
    assert fm.get("name") == name
    assert fm.get("disable-model-invocation") is not True
    codex_policy = REPO_ROOT / path / "agents" / "openai.yaml"
    if codex_policy.is_file():
        assert "allow_implicit_invocation: false" not in codex_policy.read_text(encoding="utf-8")


def test_babysit_pr_merge_requires_explicit_request() -> None:
    content = (REPO_ROOT / USER_INVOKED["babysit-pr"] / "SKILL.md").read_text(encoding="utf-8")
    assert "Never merge unless the user explicitly requested merge-on-green or automerge." in content
    assert "Never force-push." in content
