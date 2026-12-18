#!/usr/bin/env bash
# Store this machine's Bitwarden Secrets Manager access token for fnox
# (docs/secrets.md). It is pasted into a hidden prompt, checked, and written to
# 0600 files; it never reaches the shell history, environment or arguments.
# To replace it: rm ~/.config/dotfiles/bws-token, then re-run.
set -euo pipefail
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"
umask 077
dir="$HOME/.config/dotfiles"
token_file="$dir/bws-token" # read by fal skills
fnox_file="$dir/fnox.toml"  # imported by ~/.config/fnox/config.toml
mkdir -p "$dir"

# Where older versions of this repo kept the token.
old="$HOME/.config/inovue/bws-token"
if [[ ! -e "$token_file" && -s "$old" ]]; then mv "$old" "$token_file"; fi

token=""
if [[ -s "$token_file" ]]; then
  token="$(tr -d '[:space:]' <"$token_file")"
elif [[ -t 0 ]]; then
  echo "Create a token for this machine ($(uname -n)): https://vault.bitwarden.com"
  echo "  Secrets Manager > Machine accounts > (yours) > Access tokens"
  read -rsp "Paste it here (hidden, Enter to skip): " token
  echo
  token="${token//[[:space:]]/}"
fi
if [[ -z "$token" ]]; then
  # fnox refuses to start when an imported file does not exist.
  if [[ ! -e "$fnox_file" ]]; then echo "[secrets]" >"$fnox_file"; fi
  echo "skipped; later: ./setup.sh secrets"
  setup_note "Store a Bitwarden token" "./setup.sh secrets"
  exit 0
fi
[[ "$token" =~ ^0\.[A-Za-z0-9.:+/=_-]+$ ]] || { echo "error: not a bws access token (expected 0.…)" >&2; exit 1; }

if [[ -s "$token_file" ]] && grep -qsF "\"$token\"" "$fnox_file"; then
  echo "already configured"
  exit 0
fi

# Nothing is saved unless Bitwarden accepts the token.
projects="$(BWS_ACCESS_TOKEN="$token" bws project list --output json)" \
  || { echo "error: Bitwarden rejected the token; nothing was saved" >&2; exit 1; }
project="${BWS_PROJECT_ID:-}"
if [[ -z "$project" ]]; then
  if [[ "$(jq length <<<"$projects")" != 1 ]]; then
    echo "error: the token does not see exactly one project; choose with BWS_PROJECT_ID=<id>:" >&2
    jq -r '.[] | "  \(.id)  \(.name)"' <<<"$projects" >&2
    exit 1
  fi
  project="$(jq -r '.[0].id' <<<"$projects")"
fi
[[ "$project" =~ ^[A-Za-z0-9-]+$ ]] || { echo "error: invalid project id" >&2; exit 1; }

printf '%s\n' "$token" >"$token_file"
chmod 600 "$token_file"
cat >"$fnox_file.tmp" <<TOML
# Written by ./setup.sh secrets. env = false keeps these out of every command.
[secrets]
BWS_ACCESS_TOKEN = { default = "$token", env = false }
BWS_PROJECT_ID = { default = "$project", env = false }
TOML
mv "$fnox_file.tmp" "$fnox_file"
echo "saved. Check with: fnox exec -- true"
