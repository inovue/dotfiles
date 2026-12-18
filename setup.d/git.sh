#!/usr/bin/env bash
# Git identity (machine-local ~/.gitconfig) and the gh-workspace extension.
# Asks on the first setup and on `./setup.sh git`. Without a terminal, set
# GIT_NAME and GIT_EMAIL.
set -euo pipefail
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"
GH_WORKSPACE=inovue/gh-workspace # public extension, not tied to your account
GH_WORKSPACE_VERSION=0.1.3

manifest="$HOME/.local/share/gh/extensions/gh-workspace/manifest.yml"
if ! grep -qsF "$GH_WORKSPACE_VERSION" "$manifest"; then
  rm -rf "${manifest%/*}"
  gh extension install "$GH_WORKSPACE" --pin "v$GH_WORKSPACE_VERSION"
fi

# Drop the version-specific helper that `gh auth login` writes; the shared config
# already has one that survives gh upgrades.
for host in https://github.com https://gist.github.com; do
  if git config --file "$HOME/.gitconfig" --get-all "credential.$host.helper" 2>/dev/null | grep -qF "/mise/installs/"; then
    git config --file "$HOME/.gitconfig" --remove-section "credential.$host"
  fi
done

# GitHub's private address is <id>+<login>@users.noreply.github.com. Without the
# id it can belong to someone else, so names that are not a personal account
# (cloud images log in as `ubuntu`, which is an organization) are refused.
noreply_email() { # login -> address, or fail unless it is a personal account
  local id
  [[ "$1" =~ ^[A-Za-z0-9-]{1,39}$ ]] || return 1
  id="$(curl -fsS --max-time 10 "https://api.github.com/users/$1" 2>/dev/null | jq -er 'select(.type == "User").id')" || return 1
  echo "$id+$1@users.noreply.github.com"
}
ask() { # prompt, default -> REPLY
  read -rp "$1${2:+ [$2]}: " REPLY
  REPLY="${REPLY:-$2}"
}

name="$(git config --global --get user.name || true)"
email="$(git config --global --get user.email || true)"
# Placeholder that older versions of this repo wrote.
if [[ "$email" == "$(id -un)@users.noreply.github.com" ]]; then name="" email=""; fi

if [[ -n "${GIT_NAME:-}${GIT_EMAIL:-}" ]]; then
  name="${GIT_NAME:-$name}" email="${GIT_EMAIL:-$email}"
elif [[ -n "$name" && -n "$email" && -z "${SETUP_STEP_REQUESTED:-}" ]]; then
  : # keep what is there during a full setup
elif [[ -t 0 ]]; then
  if [[ -z "$email" ]]; then
    login="$(gh api user --jq .login 2>/dev/null)" || login="$(id -un)"
    while true; do
      ask "GitHub username" "$login"
      login="$REPLY"
      if email="$(noreply_email "$login")"; then break; fi
      email=""
      echo "  '$login' is not a personal GitHub account (or GitHub is unreachable)"
      ask "  try another username? (y/n)" y
      [[ "$REPLY" == [Yy]* ]] || break
    done
    name="${name:-$login}"
  fi
  ask "Commit name" "$name"
  name="$REPLY"
  while true; do
    ask "Commit email" "$email"
    [[ "$REPLY" =~ ^[^[:space:]@]+@[^[:space:]@]+$ ]] && break
    echo "  not an email address"
  done
  email="$REPLY"
fi

if [[ -z "$name" || -z "$email" ]]; then
  echo "git identity not set; later: ./setup.sh git"
  setup_note "Set your git name and email" "./setup.sh git"
  exit 0
fi
git config --global user.name "$name"
git config --global user.email "$email"
echo "git identity: $name <$email>   (change: ./setup.sh git)"
