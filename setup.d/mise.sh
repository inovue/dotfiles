#!/usr/bin/env bash
# Install mise (newest; `update` keeps it current), then apply mise.toml: apt
# packages, links, login shell, and the tool versions pinned in config.toml.
set -euo pipefail

command -v curl >/dev/null || { sudo apt-get update -qq; sudo apt-get install -y curl ca-certificates; }
if [[ ! -x "$HOME/.local/bin/mise" ]]; then
  curl -fsSL https://mise.run | MISE_INSTALL_HELP=0 sh
fi
cd "$ROOT"
mise trust --quiet mise.toml
# A stale apt index points at versions the mirrors have already dropped (404), so
# refresh it first, but only when something has to be installed.
if ! mise bootstrap packages status --missing >/dev/null; then
  mise bootstrap packages apply --update --yes
fi
mise bootstrap --yes
