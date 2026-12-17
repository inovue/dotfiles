# AGENTS.md — inovue/dotfiles

Ubuntu (x86_64 + aarch64) CLI environment for web development with coding agents.
Human onboarding: [README.md](README.md).

## Where things go

`home/` and `merge/` mirror `$HOME`: the path in the repo is the path on the machine.

| Change | Edit | Apply |
| --- | --- | --- |
| A config file | `home/<path>` (symlinked) | nothing; new files: `./setup.sh link` |
| Keys in JSON the app also writes (`~/.claude/settings.json`) | `merge/<path>` | `./setup.sh link` |
| CLI tool or its version | `home/.config/mise/config.toml` | `./setup.sh mise`, then `mise lock --global` |
| apt package, login shell | `mise.toml` | `./setup.sh mise` |
| Anything mise cannot declare | `setup.d/<step>.sh`, listed in `STEPS` in `setup.sh` | `./setup.sh <step>` |
| API key | name in `home/.config/fnox/config.toml`, value in Bitwarden SM | nothing |
| CLI that needs an API key | shim in `home/.local/share/inovue/shims/` | `./setup.sh link` |

Verify with `./doctor.sh`. CI lints and runs a real setup on both architectures.

## Do not

- Export secrets or `BWS_ACCESS_TOKEN` in shell rc files, or print secret values — use `fnox exec --only KEY -- cmd` / shims ([docs/secrets.md](docs/secrets.md))
- Hand-edit or `ln` files in `$HOME` that the repo owns — edit `home/`
- Put `~/.claude/settings.json` in `home/` (Claude rewrites it) — use `merge/`
- Add a tool without a pinned version, or one without a build for both architectures
- Add `mise activate` to the shell: tool directories would shadow the secret shims

## Good to know

- `.zshrc` returns early for coding agents (`CLAUDECODE`, `INOVUE_AGENT_SHELL`); PATH is set in `.zshenv`.
- `cf` in mise is Cloud Foundry; Cloudflare's CLI is `npm:cf`.
- `merge/` adds to lists and keeps unknown keys. Deleting a key there does not remove it from the machine.
- Steps must be safe to re-run. Docs: [setup](docs/setup.md), [secrets](docs/secrets.md), [herdr](docs/herdr.md).
