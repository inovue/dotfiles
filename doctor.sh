#!/usr/bin/env bash
# Health check: one row per area, grouped by where it is defined, then a numbered
# list of what to do. ✓ fine  ! needs you (exit 0)  ✗ broken (exit 1).
# Never prints secret values. --login offers to run each missing login (needs a TTY).
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=setup.d/_ui.sh
. "$ROOT/setup.d/_ui.sh"

DO_LOGIN=0
case "${1:-}" in
  "") ;;
  --login) DO_LOGIN=1 ;;
  -h | --help) sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *) echo "error: unknown argument: $1 (try --help)" >&2; exit 1 ;;
esac

TODO=()   # "status<TAB>what<TAB>command", one per distinct command
LOGINS=() # login commands for --login
fails=0

# fix status "what to do" "command" (same command twice is listed once)
fix() {
  local t
  [[ "$1" == fail ]] && fails=$((fails + 1))
  for t in "${TODO[@]}"; do [[ -n "$3" && "${t##*$'\t'}" == "$3" ]] && return; done
  TODO+=("$1"$'\t'"$2"$'\t'"$3")
}

# Keys under a TOML section, grouped by the "# heading" comment above them:
# prints "heading<TAB>key" in file order. "# Heading (note)" is shown as "Heading".
by_heading() {
  awk -v sec="[$2]" '
    /^\[/ { in_sec = ($0 == sec); next }
    !in_sec { next }
    /^# / { heading = substr($0, 3); sub(/ *\(.*/, "", heading); next }
    /^[^#[:space:]]/ { key = $1; gsub(/"/, "", key); print heading "\t" key }
  ' "$1"
}

# ---------------------------------------------------------------- tools (mise)
ui_section "Tools" "home/.config/mise/config.toml → ./setup.sh mise"

bin_of() { # mise tool name -> the command it provides
  case "$1" in
    github-cli) echo gh ;;
    opentofu) echo tofu ;;
    ripgrep) echo rg ;;
    tealdeer) echo tldr ;;
    difftastic) echo difft ;;
    gemini-cli) echo gemini ;;
    bitwarden-secrets-manager) echo bws ;;
    *:*/*) echo "${1##*/}" ;;
    *:*) echo "${1#*:}" ;;
    *) echo "$1" ;;
  esac
}

declare -A version=()
if ! command -v mise >/dev/null 2>&1; then
  ui_row fail mise "not installed"
  fix fail "Install mise and every tool" "./setup.sh mise"
elif ! mise_json="$(mise -C "$HOME" ls --global --json 2>/dev/null)"; then
  ui_row fail mise "\`mise ls\` failed"
  fix fail "See what mise reports" "mise doctor"
else
  while IFS=$'\t' read -r key ver; do version[$key]="$ver"; done \
    < <(jq -r 'to_entries[] | [.key, (.value[0] | select(.installed) | .version) // ""] | @tsv' <<<"$mise_json")

  tools_row() { # heading key...
    local heading="$1" key bin items=() missing=() offpath=() status=ok text=""
    shift
    for key in "$@"; do
      bin="$(bin_of "$key")"
      if [[ -z "${version[$key]:-}" ]]; then
        missing+=("$bin")
      elif ! command -v "$bin" >/dev/null 2>&1; then
        offpath+=("$bin")
      else
        items+=("$bin"$'\t'"${version[$key]}")
      fi
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
      status=fail text="${RED}missing: ${missing[*]}${N}"$'\n'
      fix fail "Install missing tools" "./setup.sh mise"
    fi
    if [[ ${#offpath[@]} -gt 0 ]]; then
      status=fail text+="${RED}not on PATH: ${offpath[*]}${N}"$'\n'
      fix fail "Open a new shell so PATH comes from home/.zshenv" "exec zsh"
    fi
    ui_row "$status" "$heading" "$text$(ui_wrap "${items[@]}")"
  }

  heading="" keys=()
  while IFS=$'\t' read -r h key; do
    if [[ "$h" != "$heading" && ${#keys[@]} -gt 0 ]]; then tools_row "$heading" "${keys[@]}"; keys=(); fi
    heading="$h" keys+=("$key")
  done < <(by_heading "$ROOT/home/.config/mise/config.toml" tools)
  [[ ${#keys[@]} -gt 0 ]] && tools_row "$heading" "${keys[@]}"
fi

# ---------------------------------------------------------------- apt packages
ui_section "Packages" "mise.toml (apt) → ./setup.sh mise"

declare -A apt_state=()
if apt_json="$(cd "$ROOT" && mise bootstrap packages status --json 2>/dev/null)"; then
  while IFS=$'\t' read -r pkg state; do apt_state[$pkg]="$state"; done \
    < <(jq -r '.apt.packages[] | [.package, .state] | @tsv' <<<"$apt_json")
fi
pkg_row() { # heading package...
  local heading="$1" p ok=() missing=()
  shift
  for p in "$@"; do
    if [[ "${apt_state[$p]:-}" == installed ]]; then ok+=("$p"); else missing+=("$p"); fi
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    ui_row fail "$heading" "${RED}missing: ${missing[*]}${N}"
    fix fail "Install missing apt packages" "./setup.sh mise"
  elif [[ $# -gt 20 ]]; then
    ui_row ok "$heading" "$# packages"
  else
    ui_row ok "$heading" "$(ui_wrap "${ok[@]}")"
  fi
}
heading="" pkgs=()
while IFS=$'\t' read -r h key; do
  if [[ "$h" != "$heading" && ${#pkgs[@]} -gt 0 ]]; then pkg_row "$heading" "${pkgs[@]}"; pkgs=(); fi
  heading="$h" pkgs+=("${key#apt:}")
done < <(by_heading "$ROOT/mise.toml" bootstrap.packages)
[[ ${#pkgs[@]} -gt 0 ]] && pkg_row "$heading" "${pkgs[@]}"

# ---------------------------------------------------------------- setup.d
ui_section "Installed by setup.d/" "./setup.sh <step>"

if v="$(claude --version 2>/dev/null)"; then
  ui_row ok claude "${v%% *}  ${D}updates itself${N}"
else
  ui_row fail claude "missing"
  fix fail "Install Claude Code" "./setup.sh claude"
fi

if v="$(opencode --version 2>/dev/null)"; then
  ui_row ok opencode "${v#opencode }  ${D}updates itself${N}"
else
  ui_row fail opencode "missing"
  fix fail "Install OpenCode" "./setup.sh opencode"
fi

if v="$("$HOME/.genmedia/bin/genmedia" --version 2>/dev/null)"; then
  ui_row ok genmedia "$(jq -r .version <<<"$v" 2>/dev/null || echo "$v")"
else
  ui_row fail genmedia "missing"
  fix fail "Install genmedia" "./setup.sh genmedia"
fi

manifest="$HOME/.local/share/gh/extensions/gh-workspace/manifest.yml"
if [[ -f "$manifest" ]]; then
  ui_row ok gh-workspace "$(sed -n 's/^tag: *v\{0,1\}//p' "$manifest" | head -1)"
else
  ui_row fail gh-workspace "missing"
  fix fail "Install gh-workspace" "./setup.sh git"
fi

chrome="$(find "$HOME/.agent-browser/browsers" -maxdepth 1 -name 'chrome-*' -printf '%f\n' 2>/dev/null | sort -V | tail -1)"
if [[ -n "$chrome" ]]; then
  ui_row ok Chrome "${chrome#chrome-}  ${D}for agent-browser${N}"
else
  ui_row fail Chrome "missing"
  fix fail "Install Chrome for agent-browser" "./setup.sh agent-browser"
fi

if ! command -v docker >/dev/null 2>&1; then
  if grep -qi microsoft /proc/sys/kernel/osrelease; then
    ui_row fail docker "missing"
    fix fail "Docker Desktop > Settings > Resources > WSL Integration: turn on this distro" ""
  else
    ui_row fail docker "missing"
    fix fail "Install Docker Engine" "./setup.sh docker"
  fi
elif server="$(timeout 20 docker version --format '{{.Server.Platform.Name}}' 2>/dev/null)"; then
  missing=()
  docker compose version >/dev/null 2>&1 || missing+=(compose)
  docker buildx version >/dev/null 2>&1 || missing+=(buildx)
  if [[ ${#missing[@]} -gt 0 ]]; then
    ui_row fail docker "$server  ${RED}missing plugin: ${missing[*]}${N}"
    fix fail "Install the Docker plugins" "./setup.sh docker"
  else
    ui_row ok docker "$server  ·  compose  ·  buildx"
  fi
else
  ui_row fail docker "daemon not reachable"
  fix fail "Start Docker Desktop, or log in again to join the docker group" ""
fi

# ---------------------------------------------------------------- config
ui_section "Config" "home/ and merge/ → ./setup.sh link"

broken=()
total=0
while IFS= read -r file; do
  total=$((total + 1))
  [[ "$(readlink -f "$HOME/$file")" == "$ROOT/home/$file" ]] || broken+=("$file")
done < <(cd "$ROOT/home" && find . -type f -printf '%P\n')
if [[ ${#broken[@]} -eq 0 ]]; then
  ui_row ok links "home/ → ~  ${D}$total files${N}"
else
  more=""
  [[ ${#broken[@]} -gt 3 ]] && more=" +$((${#broken[@]} - 3)) more"
  ui_row fail links "${RED}not linked into ~: ${broken[*]:0:3}$more${N}"
  fix fail "Link home/ into ~ (a real file in the way is reported, not replaced)" "./setup.sh link"
fi


email="$(git config --global --get user.email || true)"
if [[ ! -e "$HOME/.gitconfig" ]]; then
  ui_row fail git "${RED}~/.gitconfig missing: git would write into the repo${N}"
  fix fail "Create ~/.gitconfig and set your git identity" "./setup.sh git"
elif [[ -z "$email" || "$email" == "$(id -un)@users.noreply.github.com" ]]; then
  ui_row fail git "${RED}no commit email${N}${email:+ (placeholder $email)}"
  fix fail "Set your git name and email" "./setup.sh git"
else
  ui_row ok git "$(git config --global --get user.name) <$email>"
fi

# ---------------------------------------------------------------- agents
ui_section "Agents" "home/.agents/ (instructions, skills) and their secret rules"

# agent_row name command instructions rules-file rules-pattern skills-dir
agent_row() {
  local name="$1" cmd="$2" instr="$3" rules="$4" pattern="$5" skills="$6" missing=() s
  if ! command -v "$cmd" >/dev/null 2>&1; then
    ui_row fail "$name" "missing"
    fix fail "Install the coding agents" "./setup.sh mise"
    return
  fi
  [[ "$(readlink -f "$instr")" == "$ROOT/home/.agents/AGENTS.md" ]] || missing+=(instructions)
  grep -qsF -- "$pattern" "$rules" || missing+=("secret rules")
  for s in agent-browser japanese-web; do [[ -f "$skills/$s/SKILL.md" ]] || missing+=("$s skill"); done
  if [[ ${#missing[@]} -eq 0 ]]; then
    ui_row ok "$name" "instructions  ·  secret rules  ·  browser skills"
  else
    ui_row fail "$name" "${RED}missing: $(IFS=,; echo "${missing[*]}" | sed 's/,/, /g')${N}"
    fix fail "Link agent instructions and merge their settings" "./setup.sh link"
    [[ "${missing[*]}" == *agent-browser* ]] && fix fail "Install the agent-browser skill" "./setup.sh agent-browser"
  fi
}
agent_row "Claude Code" claude "$HOME/.claude/CLAUDE.md" "$HOME/.claude/settings.json" 'Bash(fnox get *)' "$HOME/.claude/skills"
agent_row Codex codex "$HOME/.codex/AGENTS.md" "$HOME/.codex/rules/dotfiles.rules" '"fnox", ["get"' "$HOME/.agents/skills"
agent_row OpenCode opencode "$HOME/.config/opencode/AGENTS.md" "$HOME/.config/opencode/opencode.json" '"fnox get *"' "$HOME/.agents/skills"
agent_row Antigravity agy "$HOME/.gemini/AGENTS.md" "$HOME/.gemini/antigravity-cli/settings.json" 'command(fnox get)' "$HOME/.gemini/config/skills"

# ---------------------------------------------------------------- secrets
ui_section "Secrets" "Bitwarden SM via fnox (docs/secrets.md)"

token_file="${BWS_ACCESS_TOKEN_FILE:-}"
if [[ -z "$token_file" ]]; then
  ui_row fail Bitwarden "${RED}BWS_ACCESS_TOKEN_FILE not set${N}"
  fix fail "Open a new shell so home/.zshenv is loaded" "exec zsh"
elif [[ ! -f "$token_file" ]]; then
  ui_row todo Bitwarden "no token on this machine  ${D}secret shims will not work${N}"
  fix todo "Store a Bitwarden token" "./setup.sh secrets"
else
  bad=()
  [[ "$(stat -c %a "$token_file")" == 600 ]] || bad+=("bws-token is not mode 600")
  [[ "$(stat -c %a "$HOME/.config/dotfiles/fnox.toml" 2>/dev/null)" == 600 ]] || bad+=("fnox.toml missing or not mode 600")
  if [[ ${#bad[@]} -gt 0 ]]; then
    ui_row fail Bitwarden "${RED}$(printf '%s; ' "${bad[@]}")${N}"
    fix fail "Rewrite the token files" "./setup.sh secrets"
  elif (cd "$HOME" && timeout 30 fnox exec -- true) >/dev/null 2>&1; then
    ui_row ok Bitwarden "token stored  ·  every key resolves"
  else
    ui_row fail Bitwarden "${RED}a key does not resolve${N}"
    fix fail "See which key is missing in Bitwarden" "fnox exec -- true"
  fi
fi

shims=() bad=()
while IFS= read -r s; do
  if [[ "$(command -v "$s")" == "$HOME/.local/share/dotfiles/shims/$s" ]]; then shims+=("$s"); else bad+=("$s"); fi
done < <(find "$ROOT/home/.local/share/dotfiles/shims" -type f -printf '%f\n' | sort)
if [[ ${#bad[@]} -eq 0 ]]; then
  ui_row ok shims "$(ui_wrap "${shims[@]}")  ${D}get their key injected${N}"
else
  ui_row fail shims "${RED}not first on PATH: ${bad[*]}${N}"
  fix fail "Open a new shell so PATH comes from home/.zshenv" "exec zsh"
fi

# Two ways .zshrc recognises an agent: CLAUDECODE, or no terminal at all (any agent).
agent_probe='alias cd ls cat grep 2>/dev/null; print -r -- "BWS=${BWS_ACCESS_TOKEN:+set}"'
agent_out="$(CLAUDECODE=1 zsh -ic "$agent_probe" </dev/null 2>/dev/null; env -u CLAUDECODE -u AGENT_SHELL zsh -ic "$agent_probe" </dev/null 2>/dev/null)"
leaks=()
[[ -n "${BWS_ACCESS_TOKEN:-}" ]] && leaks+=("token exported in this shell")
grep -q 'BWS=set' <<<"$agent_out" && leaks+=("token exported to agents")
grep -qE '^(cd|ls|cat|grep)=' <<<"$agent_out" && leaks+=("agents get cd/ls/cat/grep aliases")
if [[ ${#leaks[@]} -eq 0 ]]; then
  ui_row ok hygiene "token not exported  ·  agent shell has no aliases"
else
  ui_row fail hygiene "${RED}$(printf '%s; ' "${leaks[@]}")${N}"
  fix fail "Remove the export/alias from shell rc files (docs/secrets.md)" ""
fi

# ---------------------------------------------------------------- logins
ui_section "Logins" "./doctor.sh --login walks through them"

# login name "login command" url probe...   (probe exit 0 = logged in)
login() {
  local name="$1" cmd="$2" url="$3"
  shift 3
  if ! command -v "$1" >/dev/null 2>&1; then
    ui_row skip "$name" "${D}not installed${N}"
  elif timeout 30 "$@" >/dev/null 2>&1; then
    ui_row ok "$name" "logged in"
  else
    ui_row todo "$name" "not logged in  ${D}$url${N}"
    fix todo "Log in to $name" "$cmd"
    LOGINS+=("$name"$'\t'"$cmd"$'\t'"$*")
  fi
}
login gh "gh auth login" https://github.com/login/device gh auth status
login codex "codex login" https://chatgpt.com codex login status
login fly "flyctl auth login" https://fly.io/app/sign-in flyctl auth whoami
login modal "modal token new" https://modal.com/settings/tokens modal token info

# ---------------------------------------------------------------- summary
echo
if [[ ${#TODO[@]} -eq 0 ]]; then
  printf ' %s✓ All good.%s\n' "$GRN$B" "$N"
  exit 0
fi

printf ' %sTo do%s\n' "$B" "$N"
w=0
for t in "${TODO[@]}"; do
  IFS=$'\t' read -r _ what _ <<<"$t"
  [[ ${#what} -gt $w ]] && w=${#what}
done
i=0
for status in fail todo; do # broken first
  for t in "${TODO[@]}"; do
    IFS=$'\t' read -r s what cmd <<<"$t"
    [[ "$s" == "$status" ]] || continue
    i=$((i + 1))
    printf '  %d %s %-*s  %s%s%s\n' "$i" "$(ui_icon "$s")" "$w" "$what" "$CYN" "$cmd" "$N"
  done
done
echo
if [[ "$fails" -gt 0 ]]; then
  printf ' %s✗ %d check(s) broken.%s Work down the list from 1; one fix often clears several.\n' "$RED$B" "$fails" "$N"
else
  printf ' %s! Working; %d left to do.%s\n' "$YEL$B" "${#TODO[@]}" "$N"
fi

if [[ "$DO_LOGIN" == 1 && -t 0 && ${#LOGINS[@]} -gt 0 ]]; then
  echo
  for l in "${LOGINS[@]}"; do
    IFS=$'\t' read -r name cmd probe <<<"$l"
    read -r -p " Run '$cmd' now? [y/N] " a
    [[ "$a" =~ ^[Yy]$ ]] || continue
    $cmd || true
    # shellcheck disable=SC2086 # probe is a command line
    if timeout 30 $probe >/dev/null 2>&1; then ui_row ok "$name" "logged in"; else ui_row todo "$name" "still not logged in"; fi
  done
fi

[[ "$fails" -eq 0 ]]
