#!/usr/bin/env bash
# Install mise, then apply mise.toml: apt packages, links, login shell, tools.
set -euo pipefail
MISE_VERSION=2026.12.10

command -v curl >/dev/null || { sudo apt-get update -qq; sudo apt-get install -y curl ca-certificates; }
if [[ "$("$HOME/.local/bin/mise" --version 2>/dev/null)" != "$MISE_VERSION "* ]]; then
  curl -fsSL https://mise.run | MISE_VERSION="v$MISE_VERSION" MISE_INSTALL_HELP=0 sh
fi
cd "$ROOT"
mise trust --quiet mise.toml
mise bootstrap --yes
