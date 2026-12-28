"""Command builder for Herdr terminal multiplexing and generic Agent CLI operations."""

import os
import subprocess

from .resolver import RoleConfig


class CommandBuilder:
    """Builds CLI command arrays for Herdr pane and agent operations."""

    @staticmethod
    def resolve_agent_kind() -> tuple[str, bool]:
        override = os.getenv("HERDR_AGENT_KIND")
        if override:
            if override == "agent":
                raise ValueError("HERDR_AGENT_KIND must name a concrete Herdr runtime")
            return override, True
        try:
            default = subprocess.run(
                ["omarchy-default-agent"], check=True, capture_output=True, text=True
            ).stdout.strip()
        except (FileNotFoundError, subprocess.CalledProcessError) as exc:
            raise RuntimeError("Cannot read the Omarchy default agent. Set HERDR_AGENT_KIND.") from exc
        if not default:
            raise RuntimeError("Select an Omarchy default agent or set HERDR_AGENT_KIND.")
        if default == "local":
            raise RuntimeError(
                "Omarchy's local recipe requires its launcher. Select a Herdr runtime with HERDR_AGENT_KIND."
            )
        return ("cursor" if default == "cursor-agent" else default), False

    @classmethod
    def build_agent_start_command(
        cls,
        role_config: RoleConfig,
        pane_id: str,
        extra_args: list[str] | None = None,
        skip_permissions: bool = True,
        *,
        runtime: tuple[str, bool] | None = None,
    ) -> list[str]:
        """Build the command to launch an isolated agent CLI subagent process in a Herdr pane.

        Args:
            role_config: Subagent role configuration with model and effort settings.
            pane_id: Herdr pane ID where the agent process will run.
            extra_args: Optional extra arguments to pass to the agent process after '--'.
            skip_permissions: Whether to bypass permissions on the explicit override route.
            runtime: Resolved Herdr kind and whether to forward legacy role arguments.

        Returns:
            Command argument list suitable for subprocess execution.
        """
        agent_kind, use_role_args = runtime if runtime is not None else cls.resolve_agent_kind()
        cmd = [
            "herdr",
            "agent",
            "start",
            role_config.name,
            "--kind",
            agent_kind,
            "--pane",
            pane_id,
        ]
        agent_args = []
        if use_role_args:
            agent_args.extend(["--model", role_config.model, "--effort", role_config.effort])
            if skip_permissions:
                agent_args.append("--dangerously-skip-permissions")
        agent_args.extend(extra_args or [])
        if agent_args:
            cmd.extend(["--", *agent_args])
        return cmd

    @classmethod
    def build_pane_split_command(
        cls,
        cwd: str | None = None,
        direction: str = "right",
    ) -> list[str]:
        """Build the command to split and allocate a new terminal pane.

        Args:
            cwd: Optional working directory for the new pane. Defaults to os.getcwd().
            direction: Split direction (default: 'right').

        Returns:
            Command argument list.
        """
        resolved_cwd = cwd if cwd is not None else os.getcwd()
        return [
            "herdr",
            "pane",
            "split",
            "--current",
            "--direction",
            direction,
            "--cwd",
            resolved_cwd,
            "--no-focus",
        ]

    @classmethod
    def build_prompt_command(
        cls,
        role_name: str,
        prompt: str,
        wait: bool = True,
        timeout_ms: int | None = None,
    ) -> list[str]:
        """Build the command to dispatch a prompt to a running Herdr agent.

        Args:
            role_name: Target agent identifier.
            prompt: Text prompt to dispatch.
            wait: Whether to block waiting for completion.
            timeout_ms: Optional timeout in milliseconds.

        Returns:
            Command argument list.
        """
        cmd = ["herdr", "agent", "prompt", role_name, prompt]
        if wait:
            cmd.append("--wait")
        if timeout_ms is not None:
            cmd.extend(["--timeout", str(timeout_ms)])
        return cmd

    @classmethod
    def build_pane_close_command(cls, pane_id: str) -> list[str]:
        """Build the command to cleanly close a Herdr terminal pane.

        Args:
            pane_id: Identifier of the pane to terminate.

        Returns:
            Command argument list.
        """
        return ["herdr", "pane", "close", pane_id]
