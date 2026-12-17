#!/usr/bin/env bash
# Git identity (machine-local ~/.gitconfig) and the gh-workspace extension.
# Override with GIT_NAME / GIT_EMAIL; otherwise taken from the GitHub account.
set -euo pipefail
GH_WORKSPACE_VERSION=0.1.3

manifest="$HOME/.local/share/gh/extensions/gh-workspace/manifest.yml"
if ! grep -qsF "$GH_WORKSPACE_VERSION" "$manifest"; then
  rm -rf "${manifest%/*}"
  gh extension install inovue/gh-workspace --pin "v$GH_WORKSPACE_VERSION"
fi

name="$(git config --global --get user.name || true)"
email="$(git config --global --get user.email || true)"
if [[ -n "${GIT_NAME:-}${GIT_EMAIL:-}" ]]; then
  name="${GIT_NAME:-$name}" email="${GIT_EMAIL:-$email}"
elif [[ -z "$name" || -z "$email" ]]; then
  if account="$(gh api user --jq '[.name // .login, "\(.id)+\(.login)@users.noreply.github.com"] | @tsv' 2>/dev/null)"; then
    IFS=$'\t' read -r gh_name gh_email <<<"$account"
    name="${name:-$gh_name}" email="${email:-$gh_email}"
  else
    echo "git identity not set. Run: gh auth login && ./setup.sh git"
    exit 0
  fi
fi
[[ -z "$name" ]] || git config --global user.name "$name"
[[ -z "$email" ]] || git config --global user.email "$email"
echo "git identity: $name <$email>"
