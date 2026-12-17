#!/usr/bin/env bash
# Uninstall tools that used to be provisioned by this repo and no longer are:
# gcloud, slack-cli, wrangler, terminal-browser, hunk, trzsz, glow, glab,
# btop, eza, libvips-tools, postgresql-client.
#
# Usage:
#   ./scripts/cleanup_removed_tools.sh           # dry run: list what would go
#   ./scripts/cleanup_removed_tools.sh --apply   # remove it (sudo for apt, /usr/local/bin)
#
# Only touches paths the playbook installed to. Credentials and user config
# (~/.config/gcloud, ~/.config/glab-cli, ...) are kept.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APPLY=0
FOUND=0
case "${1:-}" in
  "") ;;
  --apply) APPLY=1 ;;
  -h | --help) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *) echo "error: unknown argument: $1 (try --help)" >&2; exit 1 ;;
esac

run() {
  FOUND=1
  if [[ "$APPLY" -eq 1 ]]; then
    echo "==> $*"
    "$@"
  else
    echo "would run: $*"
  fi
}
remove() { if [[ -e "$1" || -L "$1" ]]; then run rm -rf -- "$1"; fi; }

# herdr plugins (before the tools they call)
if command -v herdr >/dev/null 2>&1; then
  plugins="$(herdr plugin list 2>/dev/null || true)"
  for p in jhochenbaum.hunkdiff zenbu-labs.terminal-browser; do
    if grep -qF "$p" <<<"$plugins"; then run herdr plugin uninstall "$p"; fi
  done
fi

# npm globals under fnm's default Node
node_bin="$HOME/.local/share/fnm/aliases/default/bin"
export PATH="$node_bin:$PATH"
for p in hunkdiff wrangler; do
  if [[ -d "$node_bin/../lib/node_modules/$p" ]]; then
    run npm uninstall -g "$p"
  fi
done

# apt packages
for p in glow trzsz btop eza libvips-tools postgresql-client; do
  if [[ "$(dpkg-query -W -f='${db:Status-Status}' "$p" 2>/dev/null || true)" == installed ]]; then
    run sudo apt-get remove -y "$p"
  fi
done

# standalone binaries
if [[ -e /usr/local/bin/glab ]]; then run sudo rm -f /usr/local/bin/glab; fi
remove "$HOME/.local/bin/slack"
remove "$HOME/.local/bin/gcloud"
remove "$HOME/.local/share/google-cloud-sdk"
remove "$HOME/.local/bin/terminal-browser"
remove "$HOME/.local/share/terminal-browser"
remove "$HOME/.config/inovue/tool-pins/herdr-hunkdiff"
remove "$HOME/.config/inovue/tool-pins/herdr-terminal-browser"

# stow links whose source left the repo (only links that point into this repo)
for rel in \
  .config/hunk/config.toml \
  .config/herdr/plugins/config/jhochenbaum.hunkdiff/config.toml; do
  link="$HOME/$rel"
  if [[ -L "$link" && "$(readlink -m "$link")" == "$ROOT_DIR/"* ]]; then run rm -f -- "$link"; fi
done

if [[ "$FOUND" -eq 0 ]]; then
  echo "nothing to clean up"
elif [[ "$APPLY" -eq 0 ]]; then
  echo "dry run only; re-run with --apply to remove"
fi
