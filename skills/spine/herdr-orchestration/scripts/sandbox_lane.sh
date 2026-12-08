#!/usr/bin/env bash
# Sandbox for unattended lanes that handle untrusted input
# (external issues, third-party PR diffs, scraped HTML or data).
#
# Usage:
#   sandbox_lane.sh [--backend auto|bwrap|ai-jail] [--worktree DIR] [--rw PATH]... [--hide PATH]...
#                   [--allow PATH]... [--keep-env NAME]... [--ro-bind-to SRC DEST]...
#                   [--allow-host HOST]... [--secret NAME=HOST]... [--offline] [--print] -- CMD [ARGS...]
#
# Backends (--backend, or SANDBOX_BACKEND; default auto = ai-jail when installed, else bwrap):
#   ai-jail  Allow-list boundary (github.com/akitaonrails/ai-jail): private home, safe-env
#            allow-list, Landlock + seccomp, no network unless --allow-host names a host
#            (filtered egress proxy; nothing else, no registry defaults), and --secret keeps
#            a credential outside the jail (the jail sees a placeholder; the proxy adds the
#            real value only for requests to HOST). Saved ai-jail project policy is ignored.
#   bwrap    Deny-list boundary described below. --allow-host is ignored (the network is
#            shared unless --offline) and --secret passes the real value into the sandbox.
# Both backends: only the worktree and each --rw PATH are writable, the worktree's .git is
# read-only, and --offline removes all network access.
#
# Boundary (bwrap backend):
#   - The host filesystem is mounted read-only. /dev, /proc, and /tmp are fresh.
#   - Only the worktree and each --rw PATH are writable. The worktree's .git stays read-only.
#   - Credential locations are hidden (empty tmpfs for directories, /dev/null for files):
#     ~/.ssh ~/.aws ~/.gnupg ~/.config/gh ~/.config/gcloud ~/.azure ~/.kube ~/.docker
#     ~/.password-store ~/.netrc ~/.git-credentials ~/.npmrc ~/.pypirc $XDG_RUNTIME_DIR
#     and the Docker sockets. Add more with --hide PATH. --allow PATH keeps one visible
#     (read-only), for example ~/.aws when the agent authenticates through Amazon Bedrock.
#   - Credential environment variables are unset (GH_TOKEN, GITHUB_TOKEN, AWS_*, SSH_AUTH_SOCK, ...).
#     --keep-env NAME keeps one.
#   - PID, IPC, and UTS namespaces are private. --offline also unshares the network and
#     hides the host resolver and D-Bus sockets, so DNS lookups cannot leave the sandbox.
#
# Limits (bwrap backend): this is a deny-list. It does not hide every secret on the host, and it does not
# filter outbound traffic when the network is shared. The agent process needs network
# access to reach its model API, so use --offline for test and fix commands, and use an
# external sandbox (VM or allow-list proxy) for hostile input.
#
# --ro-bind-to SRC DEST mounts SRC read-only at DEST (applied last, over writable binds).
# --keep-env NAME keeps NAME in the environment (bwrap) or passes it in (ai-jail).
# --print writes the sandbox command line to stdout instead of running it.

set -euo pipefail

usage() {
  sed -n '5,8p' "$0" | sed 's/^# *//' >&2
  exit 2
}

backend="${SANDBOX_BACKEND:-auto}"
worktree="$PWD"
allow_hosts=()
secrets=()
offline=0
print_only=0
rw_paths=()
hide_extra=()
allow_paths=()
keep_env=()
ro_binds=()

while [ $# -gt 0 ]; do
  case "$1" in
    --backend) backend="$2"; shift 2 ;;
    --worktree) worktree="$2"; shift 2 ;;
    --allow-host) allow_hosts+=("$2"); shift 2 ;;
    --secret) secrets+=("$2"); shift 2 ;;
    --rw) rw_paths+=("$2"); shift 2 ;;
    --hide) hide_extra+=("$2"); shift 2 ;;
    --allow) allow_paths+=("$2"); shift 2 ;;
    --keep-env) keep_env+=("$2"); shift 2 ;;
    --ro-bind-to) ro_binds+=("$2" "$3"); shift 3 ;;
    --offline) offline=1; shift ;;
    --print) print_only=1; shift ;;
    --) shift; break ;;
    -h | --help) usage ;;
    *) echo "sandbox_lane.sh: unknown option: $1" >&2; usage ;;
  esac
done

[ $# -gt 0 ] || { echo "sandbox_lane.sh: missing command after --" >&2; usage; }
[ -d "$worktree" ] || { echo "sandbox_lane.sh: worktree not found: $worktree" >&2; exit 2; }
worktree="$(cd "$worktree" && pwd -P)"
case "$backend" in
  auto) if command -v ai-jail >/dev/null 2>&1; then backend=ai-jail; else backend=bwrap; fi ;;
  bwrap | ai-jail) ;;
  *) echo "sandbox_lane.sh: --backend must be auto, bwrap, or ai-jail" >&2; exit 2 ;;
esac

contains() {
  local needle="$1" item
  shift
  for item in "$@"; do [ "$item" = "$needle" ] && return 0; done
  return 1
}

for path in "${rw_paths[@]+"${rw_paths[@]}"}"; do
  [ -e "$path" ] || mkdir -p "$path"
done

run_or_print() {
  if [ "$print_only" -eq 1 ]; then
    printf '%q ' "$@"
    echo
    exit 0
  fi
  command -v "$1" >/dev/null 2>&1 || {
    echo "sandbox_lane.sh: $1 is not installed" >&2
    exit 127
  }
  cd "$worktree"
  exec "$@"
}

if [ "$backend" = "ai-jail" ]; then
  # Deterministic, non-interactive launch: no PTY proxy, no saved policy, no auto-save.
  args=(ai-jail --exec --clean --no-save-config --no-status-bar --no-agent-state
    --no-ssh --no-github --no-docker --no-display --protect-git-metadata --no-network)
  if [ "$offline" -eq 0 ]; then
    for spec in "${secrets[@]+"${secrets[@]}"}"; do
      contains "${spec#*=}" "${allow_hosts[@]+"${allow_hosts[@]}"}" || allow_hosts+=("${spec#*=}")
    done
    # --no-network with --allow-host means exactly these hosts, nothing automatic.
    for host in "${allow_hosts[@]+"${allow_hosts[@]}"}"; do args+=(--allow-host "$host"); done
    [ ${#allow_hosts[@]} -gt 0 ] || echo "sandbox_lane.sh: ai-jail without --allow-host has no network" >&2
  fi
  if [ -f "$worktree/.git" ]; then
    args+=(--worktree) # linked worktree: pass the shared git metadata through
  fi
  # ai-jail keeps the gitfile of a linked worktree writable; map .git read-only explicitly.
  [ -e "$worktree/.git" ] && args+=(--map "$worktree/.git")
  for path in "${rw_paths[@]+"${rw_paths[@]}"}"; do args+=(--rw-map "$path"); done
  for ((i = 0; i < ${#ro_binds[@]}; i += 2)); do args+=(--map "${ro_binds[i]}:${ro_binds[i + 1]}"); done
  for path in "${hide_extra[@]+"${hide_extra[@]}"}"; do args+=(--mask "$path"); done
  for path in "${allow_paths[@]+"${allow_paths[@]}"}"; do
    case "$path" in
      "$HOME/.aws") args+=(--aws) ;;
      "$HOME/.kube") args+=(--kube) ;;
      "$HOME/.config/gcloud") args+=(--gcloud) ;;
      *) args+=(--map "$path") ;;
    esac
  done
  for name in "${keep_env[@]+"${keep_env[@]}"}"; do
    [ -n "${!name+x}" ] && args+=(--env "$name")
  done
  for spec in "${secrets[@]+"${secrets[@]}"}"; do
    [ "$offline" -eq 1 ] && continue
    args+=(--env "${spec%%=*}" --secret "$spec")
  done
  args+=(--env RALPH_SANDBOX=1 -- "$@")
  run_or_print "${args[@]}"
fi

[ ${#allow_hosts[@]} -eq 0 ] || echo "sandbox_lane.sh: bwrap backend cannot filter egress; --allow-host ignored" >&2
for spec in "${secrets[@]+"${secrets[@]}"}"; do
  keep_env+=("${spec%%=*}")
  echo "sandbox_lane.sh: bwrap backend passes ${spec%%=*} into the sandbox unmasked" >&2
done

hide_paths=(
  "$HOME/.ssh" "$HOME/.aws" "$HOME/.gnupg" "$HOME/.config/gh" "$HOME/.config/gcloud"
  "$HOME/.azure" "$HOME/.kube" "$HOME/.docker" "$HOME/.password-store"
  "$HOME/.netrc" "$HOME/.git-credentials" "$HOME/.npmrc" "$HOME/.pypirc"
  /run/docker.sock /var/run/docker.sock
)
[ -n "${XDG_RUNTIME_DIR:-}" ] && hide_paths+=("$XDG_RUNTIME_DIR")
hide_paths+=("${hide_extra[@]+"${hide_extra[@]}"}")

secret_env=(
  GH_TOKEN GITHUB_TOKEN GITLAB_TOKEN GITEA_TOKEN NPM_TOKEN PYPI_TOKEN CARGO_REGISTRY_TOKEN
  AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
  GOOGLE_APPLICATION_CREDENTIALS AZURE_CLIENT_SECRET SSH_AUTH_SOCK GPG_AGENT_INFO
  DOCKER_HOST
)

args=(bwrap
  --ro-bind / /
  --dev /dev
  --proc /proc
  --tmpfs /tmp
  --unshare-pid --unshare-ipc --unshare-uts --unshare-cgroup-try
  --new-session --die-with-parent
)
# --unshare-net blocks TCP/UDP, but host resolver and bus sockets are unix sockets that
# reach the host network stack (DNS lookups can carry data out). Hide them too.
if [ "$offline" -eq 1 ]; then
  args+=(--unshare-net)
  hide_paths+=(/run/systemd/resolve /run/dbus /run/nscd /var/run/nscd)
fi

for path in "${hide_paths[@]}"; do
  contains "$path" "${allow_paths[@]+"${allow_paths[@]}"}" && continue
  if [ -d "$path" ]; then
    args+=(--tmpfs "$path")
  elif [ -e "$path" ]; then
    args+=(--ro-bind /dev/null "$path")
  fi
done

args+=(--bind "$worktree" "$worktree")
# Git metadata stays read-only: a rewritten .git or .git/config (core.fsmonitor, hooks)
# would run code on the host the next time host-side git touches this worktree.
[ -e "$worktree/.git" ] && args+=(--ro-bind "$worktree/.git" "$worktree/.git")
for path in "${rw_paths[@]+"${rw_paths[@]}"}"; do
  args+=(--bind "$path" "$path")
done

for ((i = 0; i < ${#ro_binds[@]}; i += 2)); do
  args+=(--ro-bind "${ro_binds[i]}" "${ro_binds[i + 1]}")
done

for name in "${secret_env[@]}"; do
  contains "$name" "${keep_env[@]+"${keep_env[@]}"}" && continue
  args+=(--unsetenv "$name")
done
args+=(--setenv RALPH_SANDBOX 1 --chdir "$worktree" -- "$@")
run_or_print "${args[@]}"
