# Architecture

Ubuntu CLI only. Procedures → [setup-stow.md](setup-stow.md).

## Layers

| Layer | Path | Owns |
| --- | --- | --- |
| Provisioning | `ansible/` | apt packages, pinned installs, git identity |
| Config links | `stow/` | `$HOME`-mirroring symlinks (1 app = 1 package; every dir is linked) |
| Managed JSON | `managed/` | keys merged into app-owned JSON (`~/.claude/settings.json`) by `scripts/json_merge.py` |
| Secrets | `stow/secrets/` | `with-secrets`, per-tool shims ([bws.md](bws.md)) |
| Bootstrap | `setup.sh` | Ansible + optional bws token |
| Day-to-day | `stow.sh` | `stow` / `unstow` / `restow` (conflicts → `~/.local/state/inovue/stow-backup/`) |
| Health | `doctor.sh` | versions vs pins, secret hygiene, agent shell, hooks |

## Ansible roles

| Role | Tags | Notes |
| --- | --- | --- |
| base | `base`, `apt` | CLI + web dev apt packages, Chrome runtime libs (agent-browser) |
| shell | `shell` | zsh login shell, starship, zoxide, sheldon |
| node | `node` | fnm + Node LTS, pnpm, bun, cf |
| tools | `tools`, `herdr`, `agent-browser` | everything else |
| git | `git` | identity only (from `-e` vars or `gh api user`) |
| docker | `docker` | Docker Engine from Docker's apt repo + Compose/Buildx, `local` log driver; skipped on WSL with Docker Desktop |
| dotfiles | `dotfiles`, `stow`, `claude` | `stow.sh restow` + managed JSON merge |

## Pin policy (`ansible/group_vars/all.yml`)

- **Exact**: each installer has a `check` command; setup (re)installs when the reported version ≠ pin, then verifies. Installers run under `set -euo pipefail`.
- **Bootstrap**: tools that update themselves (claude, herdr, flyctl) are installed only when missing; setup never downgrades them.
- Tools without a version command can omit `check`; a stamp in `~/.config/inovue/tool-pins/` is used instead (none at present).
- Supported architectures: x86_64 and aarch64 (OCI A1). A new release-archive tool needs an asset for both.

## Shell model

- `.zshenv` (every zsh): PATH only — secret shims first, then `~/.local/bin`, fnm default Node, etc. No secrets.
- `.zshrc`: fnm, then **returns early for coding agents** (`CLAUDECODE`, `INOVUE_AGENT_SHELL`). Humans get history, aliases, zoxide `cd`, starship, sheldon, fzf.
- History goes to `~/.zsh_history`; commands with a leading space, or that look like they carry a credential, are not written.
- `compinit` runs from sheldon's `plugins.toml`, after zsh-completions and before fzf-tab.
