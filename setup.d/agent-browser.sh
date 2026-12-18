#!/usr/bin/env bash
# Chrome for Testing and the agent-browser skill for every coding agent
# (https://github.com/vercel-labs/agent-browser). mise installs the CLI itself.
set -euo pipefail
browsers="$HOME/.agent-browser/browsers"
# Where `skills` puts the skill for each agent (-a name).
declare -A skill_dirs=(
  [claude-code]="$HOME/.claude/skills"
  [codex]="$HOME/.agents/skills"
  [opencode]="$HOME/.agents/skills" # also reads the shared ~/.agents/skills
  [antigravity]="$HOME/.gemini/config/skills"
)

# Upstream's `agent-browser install` rejects linux-arm64 although Chrome for
# Testing ships it, so mirror its cache layout by hand.
install_chrome_arm64() {
  local meta version url tmp
  meta="$(curl -fsSL https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json)"
  version="$(jq -er .channels.Stable.version <<<"$meta")"
  if [[ -x "$browsers/chrome-$version/chrome" ]]; then
    echo "Chrome $version is already installed"
    return
  fi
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

# Always the current stable Chrome: an old one misses security fixes.
if [[ "$(uname -m)" == aarch64 ]]; then
  install_chrome_arm64
else
  agent-browser install # no-op when current; runtime libraries come from mise.toml
fi
newest="$(find "$browsers" -maxdepth 1 -name 'chrome-*' -printf '%f\n' | sort -V | tail -1)"
find "$browsers" -mindepth 1 -maxdepth 1 -name 'chrome-*' ! -name "$newest" -exec rm -rf {} +

missing=()
for agent in "${!skill_dirs[@]}"; do
  [[ -f "${skill_dirs[$agent]}/agent-browser/SKILL.md" ]] || missing+=("$agent")
done
if [[ ${#missing[@]} -eq 0 ]]; then
  DISABLE_TELEMETRY=1 npx --yes skills update agent-browser -g -y
else
  DISABLE_TELEMETRY=1 npx --yes skills add vercel-labs/agent-browser -g -y -a "${missing[@]}"
  for agent in "${missing[@]}"; do
    [[ -f "${skill_dirs[$agent]}/agent-browser/SKILL.md" ]] || { echo "error: no skill for $agent in ${skill_dirs[$agent]}" >&2; exit 1; }
  done
fi
