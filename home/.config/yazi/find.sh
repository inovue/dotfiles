#!/bin/sh
set -eu

if [ "${1:-}" = "--content" ]; then
  root="${2:-$HOME}"
  case "$root" in
    [\~]) root="$HOME" ;;
    [\~]/*) root="$HOME/${root#*/}" ;;
    ".") root="$PWD" ;;
  esac
  rg_cmd='rg --hidden --follow --line-number --no-heading --color=always --smart-case --glob "!.git" --glob "!node_modules" --glob "!.cache" --glob "!.local/share" --glob "!.npm" --glob "!.bun" --glob "!.venv" --glob "!__pycache__" --glob "!.mozilla" --glob "!.config/google-chrome" --glob "!.config/chromium"'
  line=$(
    fzf --height=100% --ansi --disabled --layout=reverse --delimiter=: \
      --prompt="Grep ($root) > " \
      --bind "change:reload:$rg_cmd {q} \"$root\" || true" \
      --preview='bat --style=numbers --color=always --highlight-line {2} {1} 2>/dev/null' \
      --preview-window='right,60%,wrap,+{2}/2' \
      < /dev/null
  ) || exit 0
  sel=$(printf '%s\n' "$line" | cut -d: -f1)
else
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
fi

[ -n "$sel" ] && printf '%s\n' "$sel"
