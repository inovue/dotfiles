#!/usr/bin/env bash
# OpenCode updates itself (`opencode upgrade` / `update`), so it is installed once and never pinned.
set -euo pipefail
[[ -x "$HOME/.opencode/bin/opencode" ]] || curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path
"$HOME/.opencode/bin/opencode" --version
