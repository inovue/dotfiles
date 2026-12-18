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
# Editing and completion
# ----------------------------------------
setopt auto_cd             # a directory name alone changes into it
setopt interactive_comments # `# notes` work at the prompt
setopt no_beep
WORDCHARS=${WORDCHARS//[\/.-]}  # Ctrl+W and Alt+B/F stop at / . -

# Keys that terminals send but zsh leaves unbound
bindkey '^[[1;5C' forward-word       # Ctrl+Right
bindkey '^[[1;5D' backward-word      # Ctrl+Left
bindkey '^[[H' beginning-of-line     # Home
bindkey '^[[F' end-of-line           # End
bindkey '^[[3~' delete-char          # Delete
bindkey '^H' backward-kill-word      # Ctrl+Backspace

eval "$(dircolors -b)" # LS_COLORS for ls and the completion list
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*' # case-insensitive, foo-b<Tab> -> foo-bar
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*:descriptions' format '[%d]' # group headers, used by fzf-tab
zstyle ':completion:*' menu no                    # fzf-tab draws the menu

# fzf-tab: preview what Tab is about to pick. < and > switch groups.
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cat|batcat|bat|less|head|tail|vi|vim|nvim|code|cp|mv|rm|ls|ll|la|source|.):*' fzf-preview \
  '[[ -d $realpath ]] && ls -1 --color=always -- $realpath
   [[ -f $realpath ]] && batcat --color=always --style=numbers --line-range=:200 -- $realpath 2>/dev/null'
zstyle ':fzf-tab:complete:(cd|__zoxide_z):*' fzf-preview 'ls -1 --color=always -- $realpath'

# fzf (Ctrl+R history, Ctrl+T files, Alt+C directories). fd skips .gitignore'd files.
export FZF_DEFAULT_OPTS='--height=50% --layout=reverse --border=rounded --info=inline-right'
export FZF_CTRL_R_OPTS="--preview='echo {2..}' --preview-window=down:3:wrap:hidden --bind='?:toggle-preview'"
if command -v fdfind >/dev/null 2>&1; then
  export FZF_CTRL_T_COMMAND='fdfind --type f --hidden --exclude .git'
  export FZF_ALT_C_COMMAND='fdfind --type d --hidden --exclude .git'
fi
export FZF_CTRL_T_OPTS="--preview='batcat --color=always --style=numbers --line-range=:200 -- {} 2>/dev/null'"
export FZF_ALT_C_OPTS="--preview='ls -1 --color=always -- {}'"

ZSH_AUTOSUGGEST_STRATEGY=(history completion) # suggest from history, then completions

# ----------------------------------------
# Tool Initializations
# ----------------------------------------
# Before sheldon: fzf-tab (loaded there) then takes over Tab from fzf.
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# Plugins and completions, in order: completions, compinit, carapace, fzf-tab,
# autosuggestions, syntax highlighting (home/.config/sheldon/plugins.toml).
if command -v sheldon >/dev/null 2>&1; then
  eval "$(sheldon source)"
fi

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# After compinit, so `cd` completes like zoxide.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh --cmd cd)"
fi
