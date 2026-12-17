# ----------------------------------------
# Shared by humans and coding agents
# ----------------------------------------
# Node version follows .node-version/.nvmrc on cd; quiet so agents don't pay tokens for it.
if [ -x "$HOME/.local/share/fnm/fnm" ]; then
  eval "$(fnm env --use-on-cd --version-file-strategy=recursive --log-level=quiet)"
fi

# ----------------------------------------
# Coding agents stop here: Claude Code (CLAUDECODE) or anything exporting
# INOVUE_AGENT_SHELL=1.
# They get plain POSIX tools — no `cd`→zoxide fuzzy jumps,
# no prompt/plugin startup cost in their shell snapshots.
# ----------------------------------------
if [[ -n "${CLAUDECODE:-}${INOVUE_AGENT_SHELL:-}" ]]; then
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
if [ -f "$HOME/.local/bin/sheldon" ]; then
  eval "$("$HOME/.local/bin/sheldon" source)"
fi

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi

if command -v uv >/dev/null 2>&1; then
  eval "$(uv generate-shell-completion zsh)"
fi

# Ctrl+R history, Ctrl+T files, Alt+C cd. Tab completion is fzf-tab (sheldon).
[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# bun shell completions (installed by ansible node role → ~/.bun)
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
