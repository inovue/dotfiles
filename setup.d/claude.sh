#!/usr/bin/env bash
# Claude Code updates itself, so it is installed once and never pinned.
set -euo pipefail
[[ -x "$HOME/.local/bin/claude" ]] || curl -fsSL https://claude.ai/install.sh | bash
"$HOME/.local/bin/claude" --version
