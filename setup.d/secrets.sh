#!/usr/bin/env bash
# Store the Bitwarden Secrets Manager access token for fnox (docs/secrets.md).
# It arrives through a Bitwarden Send link, goes into 0600 files, and is never
# exported to the shell. To replace it: rm ~/.config/inovue/bws-token, re-run.
set -euo pipefail
umask 077
dir="$HOME/.config/inovue"
token_file="$dir/bws-token" # read by the bws shim and fal skills
fnox_file="$dir/fnox.toml"  # imported by ~/.config/fnox/config.toml
mkdir -p "$dir"

if [[ ! -s "$token_file" ]]; then
  url="${BWS_SEND_URL:-}"
  if [[ -z "$url" && -t 0 ]]; then read -rp "Bitwarden Send URL (Enter to skip): " url; fi
  if [[ -z "$url" ]]; then
    # fnox refuses to start when an imported file does not exist.
    if [[ ! -e "$fnox_file" ]]; then echo "[secrets]" >"$fnox_file"; fi
    echo "skipped; later: ./setup.sh secrets"
    exit 0
  fi
  [[ "$url" =~ ^https://[^#]+#.+/.+$ ]] || { echo "error: not a Bitwarden Send URL" >&2; exit 1; }
  token="$(BW_NOINTERACTION=true npx --yes @bitwarden/cli send receive "$url" 2>/dev/null | tr -d '[:space:]')" || true
  [[ -n "$token" ]] || { echo "error: could not read the Send (expired or already used?)" >&2; exit 1; }
  printf '%s\n' "$token" >"$token_file"
fi
chmod 600 "$token_file"

token="$(tr -d '[:space:]' <"$token_file")"
[[ "$token" =~ ^[A-Za-z0-9.:+/=_-]+$ ]] || { echo "error: unexpected characters in $token_file" >&2; exit 1; }
if grep -qsF "\"$token\"" "$fnox_file"; then
  echo "fnox already configured"
  exit 0
fi

project="${BWS_PROJECT_ID:-}"
if [[ -z "$project" ]]; then
  projects="$(BWS_ACCESS_TOKEN="$token" bws project list --output json)"
  if [[ "$(jq length <<<"$projects")" != 1 ]]; then
    echo "error: the token does not see exactly one project; choose with BWS_PROJECT_ID=<id>:" >&2
    jq -r '.[] | "  \(.id)  \(.name)"' <<<"$projects" >&2
    exit 1
  fi
  project="$(jq -r '.[0].id' <<<"$projects")"
fi
[[ "$project" =~ ^[A-Za-z0-9-]+$ ]] || { echo "error: invalid project id" >&2; exit 1; }

cat >"$fnox_file.tmp" <<TOML
# Written by ./setup.sh secrets. env = false keeps these out of every command.
[secrets]
BWS_ACCESS_TOKEN = { default = "$token", env = false }
BWS_PROJECT_ID = { default = "$project", env = false }
TOML
mv "$fnox_file.tmp" "$fnox_file"
echo "saved. Check with: fnox exec -- true"
