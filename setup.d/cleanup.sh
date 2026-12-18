#!/usr/bin/env bash
# Uninstall what this repo used to provision: dropped tools (gcloud, slack-cli,
# wrangler, hunk, glow, glab, rtk, ...), apt or ~/.local/bin copies that mise replaced, broken links.
#
# Usage:
#   ./setup.sh cleanup           # dry run: list what would go
#   ./setup.sh cleanup --apply   # remove it (sudo for apt, /usr/local/bin)
#
# One-off migration: delete this file (and `cleanup` in setup.sh) once every
# machine has run it. Only touches paths older versions installed to. Credentials and user config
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
# fzf, bat, fd-find, ripgrep, git-delta: mise provides newer ones under their real names.
for p in glow trzsz btop eza libvips-tools postgresql-client fzf bat fd-find ripgrep git-delta; do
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
remove "$HOME/.config/inovue/tool-pins"

# Copies from before mise, each only once mise provides the replacement.
shims="$HOME/.local/share/mise/shims"
for t in zoxide sheldon ast-grep yq uv uvx herdr runpodctl tofu; do
  if [[ -e "$shims/$t" ]]; then remove "$HOME/.local/bin/$t"; fi
done
for t in starship lazygit bws; do
  if [[ -e "$shims/$t" && -e "/usr/local/bin/$t" ]]; then run sudo rm -f "/usr/local/bin/$t"; fi
done
if [[ -e "$shims/modal" ]]; then remove "$HOME/.local/share/uv/tools/modal"; remove "$HOME/.local/bin/modal"; fi
if [[ -e "$shims/node" ]]; then remove "$HOME/.local/share/fnm"; fi
if [[ -e "$shims/bun" ]]; then remove "$HOME/.bun/bin"; remove "$HOME/.bun/_bun"; fi
if [[ -e "$shims/flyctl" ]]; then remove "$HOME/.fly/bin"; fi

# rtk (dropped). merge/ only adds keys, so its Claude hook has to be taken out here.
remove_rtk_hook() {
  local f="$HOME/.claude/settings.json"
  jq '.hooks.PreToolUse |= map(.hooks |= map(select(.command != "rtk hook claude")) | select(.hooks | length > 0))
      | if .hooks.PreToolUse == [] then del(.hooks.PreToolUse) else . end
      | if .hooks == {} then del(.hooks) else . end' "$f" >"$f.tmp" && mv "$f.tmp" "$f"
}
if grep -qs 'rtk hook claude' "$HOME/.claude/settings.json"; then run remove_rtk_hook; fi
remove "$HOME/.local/bin/rtk"
if [[ -d "$HOME/.local/share/mise/installs/rtk" ]]; then run mise uninstall --all rtk; fi

# Broken links into this repo (files that moved or were deleted)
while IFS= read -r link; do
  if [[ "$(readlink -m "$link")" == "$ROOT_DIR/"* && ! -e "$link" ]]; then run rm -f -- "$link"; fi
done < <(find "$HOME" -maxdepth 1 -type l; find "$HOME/.config" "$HOME/.claude" "$HOME/.agent-browser" "$HOME/.local/bin" "$HOME/.local/share/inovue" "$HOME/.local/share/dotfiles" -type l 2>/dev/null)

if [[ "$FOUND" -eq 0 ]]; then
  echo "nothing to clean up"
elif [[ "$APPLY" -eq 0 ]]; then
  echo "dry run only; re-run with --apply to remove"
fi
