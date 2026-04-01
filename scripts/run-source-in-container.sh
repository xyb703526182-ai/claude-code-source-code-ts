#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

IMAGE="${CLAUDE_SOURCE_RUN_IMAGE:-oven/bun:1.3.11}"
STATE_ROOT="${CLAUDE_SOURCE_STATE_DIR:-${REPO_ROOT}/.container-home}"
NETWORK_MODE="none"
WORKSPACE_MODE="ro"
PERSIST_STATE="true"
CLI_ARGS=()

print_runner_help() {
  cat <<'EOF'
Usage:
  ./scripts/run-source-in-container.sh [runner options] [claude args...]

Runner options:
  --online            Enable container network access.
  --offline           Disable container network access (default).
  --rw-workspace      Mount the repo read-write.
  --ro-workspace      Mount the repo read-only (default).
  --ephemeral-state   Keep Claude/container state in tmpfs only.
  --persist-state     Persist isolated state under .container-home (default).
  --runner-help       Show this help.

Examples:
  ./scripts/run-source-in-container.sh --help
  ./scripts/run-source-in-container.sh
  ./scripts/run-source-in-container.sh --online
  ./scripts/run-source-in-container.sh --online --rw-workspace
EOF
}

while (($# > 0)); do
  case "$1" in
    --online)
      NETWORK_MODE="bridge"
      shift
      ;;
    --offline)
      NETWORK_MODE="none"
      shift
      ;;
    --rw-workspace)
      WORKSPACE_MODE="rw"
      shift
      ;;
    --ro-workspace)
      WORKSPACE_MODE="ro"
      shift
      ;;
    --ephemeral-state)
      PERSIST_STATE="false"
      shift
      ;;
    --persist-state)
      PERSIST_STATE="true"
      shift
      ;;
    --runner-help)
      print_runner_help
      exit 0
      ;;
    --)
      shift
      CLI_ARGS+=("$@")
      break
      ;;
    *)
      CLI_ARGS+=("$1")
      shift
      ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required but was not found in PATH." >&2
  exit 1
fi

DOCKER_ARGS=(
  --rm
  --init
  --network "${NETWORK_MODE}"
  --security-opt no-new-privileges:true
  --cap-drop ALL
  --user "$(id -u):$(id -g)"
  -e HOME=/home/bun
  -e XDG_CACHE_HOME=/home/bun/.cache
  -e TERM="${TERM:-xterm-256color}"
  -e COLORTERM="${COLORTERM:-truecolor}"
  -e LANG="${LANG:-C.UTF-8}"
  -w /app
  -v "${REPO_ROOT}:/app:${WORKSPACE_MODE}"
)

if [[ -t 0 && -t 1 ]]; then
  DOCKER_ARGS=(-it "${DOCKER_ARGS[@]}")
fi

if [[ "${PERSIST_STATE}" == "true" ]]; then
  mkdir -p \
    "${STATE_ROOT}/claude" \
    "${STATE_ROOT}/cache" \
    "${STATE_ROOT}/bun-install-cache"
  DOCKER_ARGS+=(
    -v "${STATE_ROOT}/claude:/home/bun/.claude"
    -v "${STATE_ROOT}/cache:/home/bun/.cache"
    -v "${STATE_ROOT}/bun-install-cache:/home/bun/.bun/install/cache"
  )
else
  DOCKER_ARGS+=(
    --tmpfs /home/bun/.claude:exec,mode=1777
    --tmpfs /home/bun/.cache:exec,mode=1777
    --tmpfs /home/bun/.bun/install/cache:exec,mode=1777
  )
fi

DOCKER_ARGS+=(
  --tmpfs /tmp:exec,mode=1777
)

DOCKER_CMD=(
  bun
  src/entrypoints/cli.tsx
)

if ((${#CLI_ARGS[@]} > 0)); then
  DOCKER_CMD+=("${CLI_ARGS[@]}")
fi

exec docker run \
  "${DOCKER_ARGS[@]}" \
  "${IMAGE}" \
  "${DOCKER_CMD[@]}"
