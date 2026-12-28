"""Check an Omarchy agent route and launch it in the current terminal."""

import argparse
import asyncio
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import tomllib


class RouteError(Exception):
    """A reason to stop and ask about the launch."""


def command_output(*command):
    return subprocess.run(
        command, capture_output=True, text=True, check=True, timeout=5,
    ).stdout.strip()


def codex_env(home):
    env = os.environ.copy()
    for key in ("OPENAI_API_KEY", "CODEX_API_KEY"):
        env.pop(key, None)
    env["CODEX_HOME"] = str(home)
    env["OMARCHY_AGENT_CODEX_HOME"] = str(home)
    return env


def codex_homes():
    groups = json.loads(command_output("omarchy", "agent", "account", "list", "codex", "--json"))
    group = next((group for group in groups if group["provider"] == "codex"), None)
    if group is None:
        return []

    homes = []
    # Match Omarchy's treatment of a parent session pin and an explicit home.
    explicit_home = os.environ.get("CODEX_HOME")
    if explicit_home and explicit_home != os.environ.get("OMARCHY_AGENT_CODEX_HOME"):
        homes.append(Path(explicit_home).resolve())
    accounts = sorted(group["accounts"], key=lambda account: account["id"] != group["active"])
    for account in accounts:
        if account.get("signedIn") is not True:
            continue
        location = account.get("home")
        if account.get("primary") is True:
            location = Path.home() / ".codex"
        if location:
            home = Path(location).resolve()
            if home not in homes:
                homes.append(home)
    return homes


async def inspect_codex(home, log_dir, model, effort):
    async with asyncio.timeout(12):
        server = await asyncio.create_subprocess_exec(
            "codex", "app-server", "--stdio", "--log-dir", log_dir,
            "--forced-login-method", "chatgpt",
            "-c", f"sqlite_home={json.dumps(log_dir)}",
            env=codex_env(home), stdin=asyncio.subprocess.PIPE,
            stdout=asyncio.subprocess.PIPE, stderr=asyncio.subprocess.DEVNULL,
        )
        try:
            async def send(message):
                server.stdin.write((json.dumps(message) + "\n").encode())
                await server.stdin.drain()

            async def request(request_id, method, params=None):
                message = {"id": request_id, "method": method}
                if params is not None:
                    message["params"] = params
                await send(message)
                while line := await server.stdout.readline():
                    reply = json.loads(line)
                    if reply.get("id") == request_id:
                        return reply["result"]
                raise RouteError("Codex closed the account check")

            await request(1, "initialize", {"clientInfo": {"name": "herdr-agent-launcher", "version": "1"}})
            await send({"method": "initialized"})
            config = (await request(2, "config/read", {"includeLayers": False}))["config"]
            defaults = (config.get("models") or {}).get("new_thread") or {}
            configured_model = defaults.get("model") or config.get("model")
            configured_effort = defaults.get("model_reasoning_effort") or config.get("model_reasoning_effort")
            if (config.get("model_provider") or "openai") != "openai":
                return "provider differs"
            if (configured_model, configured_effort) != (model, effort):
                return "model or effort differs"
            return quota_status(await request(3, "account/rateLimits/read"))
        finally:
            if server.returncode is None:
                try:
                    server.kill()
                except ProcessLookupError:
                    pass
            await server.wait()


def quota_status(result):
    limits = (result.get("rateLimitsByLimitId") or {}).get("codex") or result["rateLimits"]
    if limits.get("limitId") != "codex":
        return "usage unknown"
    if limits.get("rateLimitReachedType"):
        return "allowance exhausted"
    used = [
        limits[key]["usedPercent"]
        for key in ("primary", "secondary") if limits.get(key) is not None
    ]
    if not used or any(type(value) not in (int, float) or not 0 <= value <= 100 for value in used):
        return "usage unknown"
    return "allowance exhausted" if any(value == 100 for value in used) else "available"


def bedrock_route(model, effort):
    home = Path.home() / ".codex"
    base = tomllib.loads((home / "config.toml").read_text())
    profile = tomllib.loads((home / "bedrock.config.toml").read_text())
    config = base | profile
    if (
        config["model_provider"] != "amazon-bedrock-runtime"
        or config["model"] != f"us.openai.{model}"
        or config.get("model_reasoning_effort") != effort
    ):
        raise RouteError("The Bedrock profile differs from the required model or effort.")
    return (
        f"codex via paid Bedrock ({model}, {effort})",
        ["codex", "--no-daemon", "--approve-for-me", "--profile", "bedrock"],
        codex_env(home),
    )


def select_route(args):
    if args.bedrock:
        return bedrock_route(args.model, args.effort)

    agent = args.agent or command_output("omarchy", "default", "agent")
    if not agent:
        raise RouteError("Omarchy has no default agent. Choose which agent to launch.")
    command = ["omarchy", "agent", "--inline", "--agent", agent]
    if agent != "codex":
        if args.allow_unverified:
            return (f"{agent} (usage unverified by request)", command, os.environ.copy())
        raise RouteError(f"Quota and model matching are unavailable for {agent}. Ask which agent to launch.")

    statuses = []
    for index, home in enumerate(codex_homes(), 1):
        try:
            with TemporaryDirectory(prefix="herdr-agent-check-") as log_dir:
                status = asyncio.run(inspect_codex(home, log_dir, args.model, args.effort))
        except (RouteError, OSError, KeyError, TypeError, AttributeError, ValueError, TimeoutError):
            status = "usage or configuration unknown"
        if status == "available":
            label = "preferred account" if index == 1 else f"alternate account {index - 1}"
            return (
                f"codex via ChatGPT ({args.model}, {args.effort}; {label})",
                [*command, f"--account-home={home}"],
                codex_env(home),
            )
        statuses.append(status)

    detail = ", ".join(dict.fromkeys(statuses)) or "no signed-in accounts found"
    raise RouteError(f"No verified ChatGPT route for {args.model} at {args.effort} effort ({detail}). Ask whether to wait or use an approved alternative.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("check", "launch"))
    route = parser.add_mutually_exclusive_group()
    route.add_argument("--agent", help="override Omarchy's default agent")
    route.add_argument("--bedrock", action="store_true", help="opt in to the paid Codex Bedrock profile")
    parser.add_argument("--model", help="exact Codex model required (default: gpt-6.2-sol)")
    parser.add_argument("--effort", help="exact Codex reasoning effort required (default: medium)")
    parser.add_argument("--allow-unverified", action="store_true", help="explicitly choose a non-Codex agent when the task has no model requirement")
    args = parser.parse_args()
    if args.allow_unverified and (
        args.agent in (None, "codex") or args.model is not None or args.effort is not None
    ):
        parser.error("--allow-unverified requires an explicit non-Codex --agent and no model or effort constraint")
    args.model = args.model or "gpt-6.2-sol"
    args.effort = args.effort or "medium"
    try:
        description, command, env = select_route(args)
        print(f"Ready: {description}", flush=True)
        if args.action == "launch":
            os.execvpe(command[0], command, env)
    except RouteError as error:
        print(error, file=sys.stderr)
        return 1
    except (subprocess.SubprocessError, OSError, KeyError, TypeError, AttributeError, ValueError):
        print("Cannot resolve the Omarchy launch. Pause and check the agent configuration.", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
