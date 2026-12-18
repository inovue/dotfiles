# AGENTS.md — dotfiles

Ubuntu (x86_64 + aarch64) CLI environment for web development with coding agents.
Human onboarding: [README.md](README.md).

## Where things go

`home/` and `merge/` mirror `$HOME`: the path in the repo is the path on the machine.

| Change | Edit | Apply |
| --- | --- | --- |
| A config file | `home/<path>` (symlinked) | nothing; new files: `./setup.sh link` |
| Keys in JSON the app also writes (`~/.claude/settings.json`) | `merge/<path>` | `./setup.sh link` |
| CLI tool | `home/.config/mise/config.toml`, under a `# heading` (doctor groups by it) | `./setup.sh update mise` |
| Tool versions | nothing: a full `./setup.sh` bumps every pin to the newest release first (`setup.d/update.sh`) | commit the diff |
| apt package, login shell | `mise.toml`, under a `# heading` | `./setup.sh mise` |
| Anything mise cannot declare | `setup.d/<step>.sh`, listed in `STEPS` in `setup.sh` | `./setup.sh <step>` |
| Instructions for every agent | `home/.agents/AGENTS.md` (Claude, Codex, OpenCode, Antigravity link to it) | nothing |
| Secret rules for agents | `merge/.claude/settings.json`, `merge/.config/opencode/opencode.json`, `merge/.gemini/antigravity-cli/settings.json`, `home/.codex/rules/dotfiles.rules` | `./setup.sh link` |
| API key | name in `home/.config/fnox/config.toml`, value in Bitwarden SM | nothing |
| CLI that needs an API key | shim in `home/.local/share/dotfiles/shims/` | `./setup.sh link` |

Verify with `./doctor.sh` (a full `./setup.sh` runs it at the end). Shared output helpers: `setup.d/_ui.sh`; a step reports a follow-up with `setup_note "what" "command"`. CI lints and runs a real setup on both architectures.

## Do not

- Export secrets or `BWS_ACCESS_TOKEN` in shell rc files, or print secret values — use `fnox exec --only KEY -- cmd` / shims ([docs/secrets.md](docs/secrets.md))
- Hand-edit or `ln` files in `$HOME` that the repo owns — edit `home/`
- Put `~/.claude/settings.json` in `home/` (Claude rewrites it) — use `merge/`
- Add a tool without a pinned version (`update` bumps pins; it cannot bump `latest`), or one without a build for both architectures
- Add `mise activate` to the shell: tool directories would shadow the secret shims

## Good to know

- `.zshrc` returns early for coding agents (`CLAUDECODE`, `AGENT_SHELL`); PATH is set in `.zshenv`.
- The agents' browser (agent-browser) runs in Japanese: `--lang`/`--accept-lang` in `home/.agent-browser/config.json`, Noto CJK JP first in `home/.config/fontconfig/fonts.conf`. For inputs that wait for the IME, `agent-browser-ime` types like a Japanese keyboard; the `japanese-web` skill (`home/.agents/skills/`, linked for Claude and Antigravity) tells agents when to use it. CI checks all of this on both architectures.
- Main workflow: Orca on Windows, working on SSH hosts (OCI A1) where it starts `$SHELL -l` with `TERM_PROGRAM=Orca`. Its agent status hooks land in the agents' settings files; `merge/` keeps them. The terminal is assumed to use a Nerd Font (starship, eza, lazygit, yazi).
- `cf` in mise is Cloud Foundry; Cloudflare's CLI is `npm:cf`.
- `merge/` adds to lists and keeps unknown keys; `${HOME}` in its strings becomes the home directory. Deleting a key there does not remove it from the machine.
- Steps must be safe to re-run. Docs: [setup](docs/setup.md), [secrets](docs/secrets.md), [herdr](docs/herdr.md).
