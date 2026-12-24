#!/usr/bin/env bash
# Set up this machine. Safe to re-run; every step skips what is already done.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT

# Order matters: `update` bumps the pinned versions to the newest releases, and
# `mise` provides the packages and tools the rest use.
STEPS=(update mise link docker claude opencode agent-browser genmedia git secrets)

# step  what it does   (also the --help text)
STEP_INFO="\
update         bump every pinned version to the newest release (then commit the diff)
mise           apt packages, config links, login shell, pinned tools
link           only re-link home/ and re-merge merge/ (after editing configs)
docker         Docker Engine (skipped when Docker Desktop provides it)
claude         Claude Code
opencode       OpenCode
agent-browser  Chrome, and the agent-browser skill for every coding agent
genmedia       fal.ai CLI
git            git name and private email (asks), gh-workspace
secrets        Bitwarden Secrets Manager token (hidden prompt)"
describe() { awk -v s="$1" '$1 == s { sub(/^[^ ]+ +/, ""); print }' <<<"$STEP_INFO"; }

usage() {
  echo "Usage: ./setup.sh [step...]     (no arguments: every step, in this order, then ./doctor.sh)"
  echo
  sed 's/^/  /' <<<"$STEP_INFO"
  echo
  echo "  cleanup        list leftovers of removed tools; add --apply to remove them"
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
export PATH="$HOME/.local/share/mise/shims:$HOME/.local/bin:$HOME/.opencode/bin:$PATH"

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
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"
SETUP_NOTES="$(mktemp -d)" # steps leave follow-ups here (setup_note in _ui.sh)
export SETUP_NOTES
trap 'rm -rf "$SETUP_NOTES"' EXIT

duration() { if [[ $1 -ge 60 ]]; then printf '%dm%02ds' $(($1 / 60)) $(($1 % 60)); else printf '%ds' "$1"; fi; }

# Summary of the steps so far: status, time, and each note with its command.
RESULTS=() # "status<TAB>step<TAB>seconds"
summary() {
  local r status step secs what cmd
  printf '\n %sSummary%s\n' "$B" "$N"
  for r in "${RESULTS[@]}"; do
    IFS=$'\t' read -r status step secs <<<"$r"
    ui_row "$status" "$step" "$D$(duration "$secs")$N"
    [[ -s "$SETUP_NOTES/$step" ]] || continue
    while IFS=$'\t' read -r what cmd; do
      printf '%*s%s! %s%s  %s%s%s\n' $((UI_LABEL + 5)) '' "$YEL" "$what" "$N" "$CYN" "$cmd" "$N"
    done <"$SETUP_NOTES/$step"
  done
}

total=${#STEPS[@]}
for i in "${!STEPS[@]}"; do
  step="${STEPS[$i]}"
  printf '\n%s━━ [%d/%d] %s%s  %s%s%s\n' "$CYN$B" $((i + 1)) "$total" "$step" "$N" "$D" "$(describe "$step")" "$N"
  start=$SECONDS
  SETUP_STEP="$step" bash "$ROOT/setup.d/$step.sh" && rc=0 || rc=$?
  secs=$((SECONDS - start))
  if [[ "$rc" -ne 0 ]]; then
    RESULTS+=("fail"$'\t'"$step"$'\t'"$secs")
    summary
    printf '\n %s✗ %s failed (exit %d).%s Fix the error above, then resume:\n' "$RED$B" "$step" "$rc" "$N"
    printf '   %s./setup.sh %s%s\n' "$CYN" "${STEPS[*]:$i}" "$N"
    exit "$rc"
  fi
  status=ok
  [[ -s "$SETUP_NOTES/$step" ]] && status=todo
  RESULTS+=("$status"$'\t'"$step"$'\t'"$secs")
  printf '%s %s %s%s%s\n' "$(ui_icon "$status")" "$step" "$D" "$(duration "$secs")" "$N"
done

summary
if [[ -n "${SETUP_STEP_REQUESTED:-}" ]]; then
  printf '\n Next: %s./doctor.sh%s\n' "$CYN" "$N"
  exit 0
fi
# A full run ends with the health check, through zsh so PATH comes from home/.zshenv.
printf '\n%s━━ doctor%s\n' "$CYN$B" "$N"
zsh -c 'exec "$0"' "$ROOT/doctor.sh" || true
printf '\n Open a new shell to pick up the new config: %sexec zsh%s\n' "$CYN" "$N"
