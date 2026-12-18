# Tools come from mise's shims (.zshenv). No `mise activate`: it would put tool
# directories ahead of the secret shims, and shims follow .nvmrc etc. anyway.

# ----------------------------------------
# Coding agents stop here: Claude Code (CLAUDECODE), anything exporting
# AGENT_SHELL=1, and any interactive shell with no terminal on either end
# (how agents snapshot a shell; a person always has one).
# They get plain POSIX tools — no `cd`→zoxide fuzzy jumps,
# no prompt/plugin startup cost in their shell snapshots.
# ----------------------------------------
if [[ -n "${CLAUDECODE:-}${AGENT_SHELL:-}" ]] || [[ ! -t 0 && ! -t 1 ]]; then
  return 0
fi

# ----------------------------------------
# History (zsh saves nothing unless HISTFILE/SAVEHIST are set)
# ----------------------------------------
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt share_history hist_ignore_all_dups hist_reduce_blanks
setopt hist_ignore_space   # a leading space keeps a command out of history

# Best effort: lines that look like they carry a credential stay in this
# session (up-arrow works) but are never written to HISTFILE.
zshaddhistory() {
  emulate -L zsh
  [[ "${1:l}" =~ '(token|secret|passw(or)?d|api_?key|access_?key|_key)[a-z0-9_]*=|--(token|password|api-key|secret)[= ]|bearer ' ]] && return 2
  return 0
}

# ----------------------------------------
# Modern CLI Aliases (interactive humans only)
# ----------------------------------------
if command -v batcat >/dev/null 2>&1; then
  alias cat="batcat --style=plain"
  alias bat="batcat"
fi

if command -v fdfind >/dev/null 2>&1; then
  alias fd="fdfind"
fi

alias ls="ls --color=auto"
alias ll="ls -lh"
alias la="ls -lAh"

if command -v lazygit >/dev/null 2>&1; then
  alias lg="lazygit"
fi

# ----------------------------------------
# Tool Initializations
# ----------------------------------------
# Ctrl+R history, Ctrl+T files, Alt+C cd. Tab completion is fzf-tab (sheldon).
[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# uv's completion as a cached file: generating it on every start costs ~0.1 s.
# Rebuilt when the tool versions change. compinit (in sheldon) picks it up.
if command -v uv >/dev/null 2>&1; then
  _uv_comp="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions/_uv"
  _mise_cfg="$HOME/.config/mise/config.toml"
  if [[ ! -s "$_uv_comp" || "$_uv_comp" -ot "${_mise_cfg:A}" ]]; then
    mkdir -p "${_uv_comp:h}" && uv generate-shell-completion zsh >|"$_uv_comp"
  fi
  fpath=("${_uv_comp:h}" $fpath)
  unset _uv_comp _mise_cfg
fi

if command -v sheldon >/dev/null 2>&1; then
  eval "$(sheldon source)"
fi

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi

