# AGENTS.md — dotfiles

Ubuntu (x86_64 + aarch64) environment for web development by a human and coding agents (Claude Code, Codex, OpenCode, Antigravity). Mostly used from Orca over SSH on OCI A1; also WSL. Human docs: [README.md](README.md) (Japanese).

## Where things go

`home/` and `merge/` mirror `$HOME`: the path in the repo is the path on the machine.

| Change | Edit | Apply |
| --- | --- | --- |
| A config file | `home/<path>` (symlinked) | nothing; new files: `./setup.sh link` |
| Keys in a JSON file the app also writes | `merge/<path>` (merged in) | `./setup.sh link` |
| CLI tool | `home/.config/mise/config.toml`, under a `# heading` (doctor groups by it) | `./setup.sh update mise` |
| apt package, login shell | `mise.toml`, under a `# heading` | `./setup.sh mise` |
| Anything mise cannot declare | `setup.d/<step>.sh`, listed in `STEPS` in `setup.sh` | `./setup.sh <step>` |
| Instructions for every agent | `home/.agents/AGENTS.md` (each agent's own path links to it) | nothing |
| Agent secret rules | `merge/.claude/settings.json`, `merge/.config/opencode/opencode.json`, `merge/.gemini/antigravity-cli/settings.json`, `home/.codex/rules/dotfiles.rules` — keep all four in step | `./setup.sh link` |
| API key | name in `home/.config/fnox/config.toml`, value in Bitwarden SM | nothing |
| CLI that needs an API key | shim in `home/.local/share/dotfiles/shims/` | `./setup.sh link` |
| Human docs | `README.md`, `docs/` (Japanese) | — |

Tool versions need no edit: a full `./setup.sh` bumps every pin first (`setup.d/update.sh`); commit the diff.

## Verify

- `./doctor.sh`: one row per check, then a numbered To do list; exits 1 only on ✗.
- Lint the way CI does: the `lint` job in `.github/workflows/ci.yml` (shellcheck, JSON and TOML).
- CI runs a real setup on both architectures, including the Japanese browser test and an interactive zsh start.
- Script output stays in English. Shared helpers: `setup.d/_ui.sh`; a step reports a follow-up with `setup_note "what" "command"`.

## Do not

- Export secrets or `BWS_ACCESS_TOKEN` in shell rc files, or print secret values — use `fnox exec --only KEY -- cmd` or a shim ([docs/secrets.md](docs/secrets.md))
- Hand-edit or `ln` files in `$HOME` that the repo owns — edit `home/`
- Put a file the app rewrites (`~/.claude/settings.json`, ...) in `home/` — use `merge/`
- Add a tool without a pinned version (`update` cannot bump `latest`), or one without a build for both architectures
- Add `mise activate` to the shell: tool directories would shadow the secret shims

## Good to know

- PATH is set in `.zshenv`; `.zshrc` returns early for agents (`CLAUDECODE`, `AGENT_SHELL`, no TTY), so agents get no aliases.
- The interactive shell assumes a Nerd Font (starship, eza, lazygit, yazi). `doctor.sh` and `setup.sh` use plain symbols so CI logs stay readable.
- Orca starts `$SHELL -l` with `TERM_PROGRAM=Orca` on the SSH host. If it adds hooks to agent settings, `merge/` keeps them (it never deletes keys).
- `merge/` unions lists and keeps unknown keys; `${HOME}` in its strings becomes the home directory. Deleting a key there does not remove it from the machine.
- The agents' browser (agent-browser) runs in Japanese: `home/.agent-browser/config.json`, `home/.config/fontconfig/fonts.conf`. `agent-browser-ime` types like a Japanese keyboard; the `japanese-web` skill says when to use it.
- `cf` in mise is Cloud Foundry; Cloudflare's CLI is `npm:cf`.
- Steps must be safe to re-run. Docs: [setup](docs/setup.md), [secrets](docs/secrets.md), [herdr](docs/herdr.md).
