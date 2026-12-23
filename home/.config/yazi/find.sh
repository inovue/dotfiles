#!/bin/sh
set -eu
sel=$(
  fd --type f --hidden --follow \
    --exclude .git --exclude node_modules --exclude .cache \
    --exclude .local/share --exclude .npm --exclude .bun \
    --exclude .venv --exclude __pycache__ --exclude .mozilla \
    --exclude .config/google-chrome --exclude .config/chromium \
    . "$HOME" \
  | fzf --height=100% --layout=reverse --prompt="Find file > " \
    --preview='case {} in *.md|*.MD) CLICOLOR_FORCE=1 glow -w="${FZF_PREVIEW_COLUMNS:-80}" -s=dark {} ;; *) bat --style=numbers --color=always --line-range=:200 {} ;; esac' \
    --preview-window=right,60%,wrap
) || exit 0

[ -n "$sel" ] && ya emit reveal "$sel"
