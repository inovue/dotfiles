#!/usr/bin/env bash
# Chrome for Testing and the Claude discovery skill for agent-browser
# (https://github.com/vercel-labs/agent-browser). mise installs the CLI itself.
set -euo pipefail
browsers="$HOME/.agent-browser/browsers"
skill="$HOME/.claude/skills/agent-browser/SKILL.md"

# Upstream's `agent-browser install` rejects linux-arm64 although Chrome for
# Testing ships it, so mirror its cache layout by hand.
install_chrome_arm64() {
  local meta version url tmp
  meta="$(curl -fsSL https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json)"
  version="$(jq -er .channels.Stable.version <<<"$meta")"
  url="$(jq -er '.channels.Stable.downloads.chrome[] | select(.platform == "linux-arm64").url' <<<"$meta")"
  tmp="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" EXIT
  curl -fL --progress-bar -o "$tmp/chrome.zip" "$url"
  unzip -q "$tmp/chrome.zip" -d "$tmp/chrome"
  ln -s chrome-linux-arm64/chrome "$tmp/chrome/chrome"
  [[ -x "$tmp/chrome/chrome" ]] || { echo "error: no chrome binary in $url" >&2; exit 1; }
  mkdir -p "$browsers"
  mv "$tmp/chrome" "$browsers/chrome-$version"
}

if compgen -G "$browsers/chrome-*" >/dev/null; then
  echo "Chrome already installed"
elif [[ "$(uname -m)" == aarch64 ]]; then
  install_chrome_arm64
else
  agent-browser install # runtime libraries come from mise.toml
fi

if [[ -f "$skill" ]]; then
  echo "skill already installed"
else
  DISABLE_TELEMETRY=1 npx --yes skills add vercel-labs/agent-browser -g -y -a claude-code
  [[ -f "$skill" ]] || { echo "error: skill install did not create $skill" >&2; exit 1; }
fi
