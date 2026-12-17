#!/usr/bin/env bash
# Store the Bitwarden Secrets Manager access token, received through a Bitwarden
# Send link (docs/secrets.md). The token is written to a 0600 file and never
# exported to the shell.
set -euo pipefail
token_file="$HOME/.config/inovue/bws-token"

if [[ -s "$token_file" ]]; then
  echo "bws token already configured"
  exit 0
fi

url="${BWS_SEND_URL:-}"
if [[ -z "$url" && -t 0 ]]; then read -rp "Bitwarden Send URL (Enter to skip): " url; fi
if [[ -z "$url" ]]; then
  echo "skipped; later: ./setup.sh secrets"
  exit 0
fi
[[ "$url" =~ ^https://[^#]+#[^/]+/.+$ || "$url" =~ ^https://[^#]+#/send/[^/]+/.+$ ]] \
  || { echo "error: not a Bitwarden Send URL" >&2; exit 1; }

token="$(BW_NOINTERACTION=true npx --yes @bitwarden/cli send receive "$url" 2>/dev/null | tr -d '[:space:]')" || true
[[ -n "$token" ]] || { echo "error: could not read the Send (expired or already used?)" >&2; exit 1; }

mkdir -p "${token_file%/*}"
(umask 077 && printf '%s\n' "$token" >"$token_file")
chmod 600 "$token_file"
echo "saved $token_file. Check with: with-secrets --check FAL_KEY"
