#!/usr/bin/env bash
# Post-setup health check: tools, links, Docker, secret hygiene, agent shell,
# Claude hooks. Prints one line per check; exit 1 if anything failed.
# Never prints secret values. `--login` offers to run each missing tool login (needs a TTY).
set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fails=0
DO_LOGIN=0
[[ "${1:-}" == --login ]] && DO_LOGIN=1

ok() { printf '  \033[32mok\033[0m   %s\n' "$*"; }
ng() { printf '  \033[31mFAIL\033[0m %s\n' "$*"; fails=$((fails + 1)); }
warn() { printf '  \033[33mwarn\033[0m %s\n' "$*"; }

echo "== tools (versions: home/.config/mise/config.toml)"
if ! command -v mise >/dev/null 2>&1; then
  ng "mise missing (./setup.sh mise)"
elif ! missing="$(mise -C "$HOME" ls --missing 2>/dev/null)"; then
  ng "mise ls failed (try: mise doctor)"
elif [[ -n "$missing" ]]; then
  ng "not installed: $(awk '{print $1}' <<<"$missing" | paste -sd' ')"
else
  ok "every pinned tool is installed"
fi
for t in claude genmedia fnox gh node cf flyctl tofu agent-browser; do
  if command -v "$t" >/dev/null 2>&1; then ok "$t"; else ng "$t missing"; fi
done
if gh extension list 2>/dev/null | grep -q gh-workspace || [[ -d "$HOME/.local/share/gh/extensions/gh-workspace" ]]; then
  ok "gh-workspace"
else
  ng "gh-workspace missing (./setup.sh git)"
fi

echo "== links"
broken=0
while IFS= read -r file; do
  if [[ "$(readlink -f "$HOME/$file")" != "$ROOT_DIR/home/$file" ]]; then ng "$HOME/$file is not linked (./setup.sh link)"; broken=1; fi
done < <(cd "$ROOT_DIR/home" && find . -type f -printf '%P\n')
[[ "$broken" == 1 ]] || ok "home/ is linked"

if [[ -e "$HOME/.gitconfig" ]]; then
  ok "$HOME/.gitconfig exists (git writes there, not into the repo)"
else
  ng "$HOME/.gitconfig missing: git would write into the repo (./setup.sh git)"
fi

echo "== docker"
if ! command -v docker >/dev/null 2>&1; then
  ng "docker missing (WSL + Docker Desktop: Settings > Resources > WSL Integration)"
elif server="$(timeout 20 docker version --format '{{.Server.Platform.Name}}' 2>/dev/null)"; then
  ok "docker daemon reachable ($server)"
  docker compose version >/dev/null 2>&1 && ok "docker compose" || ng "docker compose plugin missing"
  docker buildx version >/dev/null 2>&1 && ok "docker buildx" || ng "docker buildx plugin missing"
else
  ng "docker daemon not reachable (Docker Desktop stopped, or log in again for the docker group)"
fi

echo "== secrets"
if [[ -n "${BWS_ACCESS_TOKEN:-}" ]]; then
  ng "BWS_ACCESS_TOKEN is exported in this shell (see docs/secrets.md)"
else
  ok "bws token not exported to the login shell"
fi
token_file="${BWS_ACCESS_TOKEN_FILE:-}"
if [[ -z "$token_file" ]]; then
  ng "BWS_ACCESS_TOKEN_FILE not set (home/.zshenv)"
elif [[ -f "$token_file" ]]; then
  mode="$(stat -c %a "$token_file")"
  [[ "$mode" == 600 ]] && ok "bws-token mode 600" || ng "bws-token mode $mode (want 600)"
  mode="$(stat -c %a "$HOME/.config/dotfiles/fnox.toml" 2>/dev/null)"
  [[ "$mode" == 600 ]] && ok "fnox.toml mode 600" || ng "fnox.toml mode ${mode:-missing} (./setup.sh secrets)"
  if (cd "$HOME" && timeout 30 fnox exec -- true) >/dev/null 2>&1; then
    ok "fnox resolves every key"
  else
    ng "a key is missing (details: fnox exec -- true)"
  fi
else
  warn "bws not configured (./setup.sh secrets)"
fi
for s in genmedia runpodctl; do
  [[ "$(command -v "$s")" == "$HOME/.local/share/dotfiles/shims/$s" ]] \
    && ok "$s resolves to secret shim" || ng "$s does not resolve to shim (PATH order?)"
done

echo "== agent shell (CLAUDECODE=1 zsh -ic)"
agent_out="$(CLAUDECODE=1 zsh -ic 'alias cd ls cat grep 2>/dev/null; print -r -- "BWS=${BWS_ACCESS_TOKEN:+set}"' 2>/dev/null)"
if grep -qE '^(cd|ls|cat|grep)=' <<<"$agent_out"; then
  ng "agent shell still has interactive aliases: $(grep -E '^(cd|ls|cat|grep)=' <<<"$agent_out" | tr '\n' ' ')"
else
  ok "no cd/ls/cat/grep aliases for agents"
fi
grep -q 'BWS=set' <<<"$agent_out" && ng "agent shell exports BWS_ACCESS_TOKEN" || ok "agent shell has no bws token"

echo "== Claude settings (merge/.claude/settings.json)"
grep -q 'rtk hook claude' "$HOME/.claude/settings.json" 2>/dev/null && ok "Claude RTK hook" || ng "Claude RTK hook missing"

echo "== tool auth (warn only; --login walks through the missing ones)"
# check_auth name "login cmd" url check_cmd...   (check exit 0 = logged in; output discarded)
auth_probe() { timeout 30 "$@" >/dev/null 2>&1; }
check_auth() {
  local name="$1" login="$2" url="$3" a
  shift 3
  if ! command -v "$1" >/dev/null 2>&1; then warn "$name: not installed"; return; fi
  if auth_probe "$@"; then ok "$name logged in"; return; fi
  warn "$name not logged in — $login  ($url)"
  [[ "$DO_LOGIN" == 1 && -t 0 ]] || return 0
  read -r -p "       run '$login' now? [y/N] " a
  [[ "$a" =~ ^[Yy]$ ]] || return 0
  $login || true
  if auth_probe "$@"; then ok "$name logged in"; else warn "$name still not logged in"; fi
}
check_auth gh "gh auth login" https://github.com/login/device gh auth status
check_auth fly "flyctl auth login" https://fly.io/app/sign-in flyctl auth whoami
check_auth modal "modal token new" https://modal.com/settings/tokens modal token info

echo "== git"
email="$(git config --global --get user.email || true)"
if [[ -z "$email" || "$email" == "$(id -un)@users.noreply.github.com" ]]; then
  ng "git user.email is a placeholder ($email) — ./setup.sh git"
else
  ok "git identity: $(git config --global --get user.name) <$email>"
fi

echo
if [[ "$fails" -gt 0 ]]; then echo "doctor: $fails check(s) failed"; exit 1; fi
echo "doctor: all good"
