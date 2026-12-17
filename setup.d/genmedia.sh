#!/usr/bin/env bash
# fal.ai CLI. Not in mise: the x64 release needs AVX2 and dies with SIGILL
# without it, so those CPUs get a baseline build from the same tag.
set -euo pipefail
export GENMEDIA_VERSION=0.7.1
bin="$HOME/.genmedia/bin/genmedia"

if [[ "$("$bin" --version 2>/dev/null)" == *"$GENMEDIA_VERSION"* ]]; then
  echo "genmedia $GENMEDIA_VERSION already installed"
elif [[ "$(uname -m)" == x86_64 ]] && ! grep -qw avx2 /proc/cpuinfo; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  git clone -q --depth 1 --branch "v$GENMEDIA_VERSION" https://github.com/fal-ai-community/genmedia-cli "$tmp/src"
  cd "$tmp/src"
  bun install --frozen-lockfile --ignore-scripts
  bun run scripts/gen-version.ts
  mkdir -p "${bin%/*}"
  bun build --compile --minify --bytecode --target=bun-linux-x64-baseline \
    --define '__POSTHOG_KEY__=""' src/index.ts --outfile "$bin"
else
  curl -fsSL https://genmedia.sh/install | bash
fi
"$bin" --version
