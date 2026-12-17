#!/usr/bin/env bash
# Set up this machine. Safe to re-run; every step skips what is already done.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT

# Order matters: `mise` provides the packages and tools the rest use.
STEPS=(mise link docker claude agent-browser genmedia git secrets)

usage() {
  cat <<'USAGE'
Usage: ./setup.sh [step...]     (no arguments: every step, in this order)

  mise           apt packages, config links, login shell, pinned tools
  link           only re-link home/ and re-merge merge/ (after editing configs)
  docker         Docker Engine (skipped when Docker Desktop provides it)
  claude         Claude Code
  agent-browser  Chrome and the Claude skill for agent-browser
  genmedia       fal.ai CLI
  git            git name and private email (asks), gh-workspace
  secrets        Bitwarden Secrets Manager token (hidden prompt)

  cleanup        list leftovers of removed tools; add --apply to remove them
USAGE
}

case "${1:-}" in
  -h | --help) usage; exit 0 ;;
  cleanup) shift; exec bash "$ROOT/setup.d/cleanup.sh" "$@" ;;
esac

# shellcheck source=/dev/null
. /etc/os-release
[[ "$ID" == ubuntu && "${VERSION_ID%%.*}" -ge 24 ]] || { echo "error: needs Ubuntu 24.04+" >&2; exit 1; }

# Read tool versions from the repo even before home/ is linked.
export MISE_GLOBAL_CONFIG_FILE="$ROOT/home/.config/mise/config.toml"
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$PATH"

# Without this file, `git config --global` and `gh auth login` would write into
# ~/.config/git/config, which is a link into this repo.
[[ -e "$HOME/.gitconfig" ]] || : >"$HOME/.gitconfig"

if [[ $# -gt 0 ]]; then
  STEPS=("$@")
  export SETUP_STEP_REQUESTED=1 # lets a step ask again instead of keeping settings
fi
for step in "${STEPS[@]}"; do
  [[ "$step" =~ ^[a-z-]+$ && -f "$ROOT/setup.d/$step.sh" ]] || { echo "error: unknown step: $step" >&2; usage >&2; exit 1; }
done
for step in "${STEPS[@]}"; do
  printf '\033[1m==> %s\033[0m\n' "$step"
  bash "$ROOT/setup.d/$step.sh"
done
echo "Done. Next: exec zsh && ./doctor.sh"
