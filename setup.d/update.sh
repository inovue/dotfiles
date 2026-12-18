#!/usr/bin/env bash
# Start from the newest releases: update mise, then bump every pinned version in
# this repo (mise tools, genmedia, gh-workspace) and re-lock; update zsh plugins. The steps after this
# install exactly those versions. Review the diff and commit it.
set -euo pipefail
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"
config="$ROOT/home/.config/mise/config.toml"

command -v curl >/dev/null && command -v jq >/dev/null \
  || { sudo apt-get update -qq; sudo apt-get install -y curl ca-certificates jq; }

if [[ -x "$HOME/.local/bin/mise" ]]; then
  mise self-update --yes
else
  curl -fsSL https://mise.run | MISE_INSTALL_HELP=0 sh
fi

changed=()

# mise tools: rewrite `name = "1.2.3"` or `name = { version = "1.2.3", ... }`.
outdated="$(cd / && mise outdated --bump --json)" # / : no project config in the way
while IFS=$'\t' read -r name old new; do
  python3 - "$config" "$name" "$old" "$new" <<'PY'
import re, sys
path, name, old, new = sys.argv[1:]
lines = open(path).read().split("\n")
key = re.compile(r'^"?' + re.escape(name) + r'"?\s*=')
for i, line in enumerate(lines):
    if key.match(line):
        lines[i] = line.replace(f'"{old}"', f'"{new}"', 1)
        break
else:
    sys.exit(f"error: {name} not found in {path}")
open(path, "w").write("\n".join(lines))
PY
  changed+=("$name $old → $new")
done < <(jq -r 'to_entries[] | .value | select(.bump != null and .bump != .requested) | [.name, .requested, .bump] | @tsv' <<<"$outdated")
if [[ ${#changed[@]} -gt 0 ]]; then (cd / && mise lock --global); fi

# Versions pinned inside setup.d/ steps: VAR=1.2.3 <- latest GitHub release.
bump_step() { # file VAR owner/repo
  local file="$ROOT/setup.d/$1" old new
  old="$(sed -n "s/^\(export \)\{0,1\}$2=//p" "$file")"
  new="$(curl -fsSL "https://api.github.com/repos/$3/releases/latest" | jq -er .tag_name)"
  new="${new#v}"
  if [[ "$new" != "$old" ]]; then
    sed -i "s/^\(\(export \)\{0,1\}$2=\)$old\$/\1$new/" "$file"
    changed+=("${3#*/} $old → $new")
  fi
}
bump_step genmedia.sh GENMEDIA_VERSION fal-ai-community/genmedia-cli
bump_step git.sh GH_WORKSPACE_VERSION inovue/gh-workspace

# zsh plugins are unpinned: move them to their newest commits. On a new machine
# sheldon is not installed yet, and its first run fetches the newest anyway.
if command -v sheldon >/dev/null 2>&1 && [[ -e "$HOME/.config/sheldon/plugins.toml" ]]; then
  sheldon lock --update
fi

if [[ ${#changed[@]} -eq 0 ]]; then
  echo "every pinned version is the newest"
else
  printf '  %s\n' "${changed[@]}"
  setup_note "${#changed[@]} version(s) bumped: review and commit" "git -C $ROOT diff --stat"
fi
