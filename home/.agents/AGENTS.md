# Machine (managed in ~/dotfiles)

Shared by Claude Code, Codex, OpenCode and Antigravity. Edit `home/.agents/AGENTS.md` in ~/dotfiles; the agents' own paths link to it.

- Ubuntu + zsh. Available: rg, fd, bat, jq, yq (YAML/TOML), ast-grep (structural search/replace), gh, sqlite3, ffmpeg, ImageMagick (`magick`; `convert` on 24.04), delta, difft (difftastic), sd, xh (HTTP), hyperfine, uv, pnpm, bun, cf (Cloudflare; `pnpm exec wrangler` in projects with wrangler.jsonc/toml), flyctl, tofu (OpenTofu; not terraform), docker (compose, buildx).
- Always give `rg` a path (`rg PATTERN .`). Without one it reads stdin when that is a pipe or socket, and waits until the timeout; Claude Code's Bash does this when the command has a heredoc.
- Browser work: agent-browser skill; Japanese pages: japanese-web skill. Machine setup lives in ~/dotfiles (mise); follow its AGENTS.md.

## Secrets (Bitwarden SM)

- Keys: FAL_KEY, OPENROUTER_API_KEY, RUNPOD_API_KEY. Never print, echo, log, or write secret values to files, and never pass them as CLI args.
- `genmedia` (FAL_KEY) and `runpodctl` (RUNPOD_API_KEY) get their key injected automatically. The fal skill runtime (falkit) resolves FAL_KEY via bws on its own.
- For anything else: `fnox exec --only FAL_KEY -- <cmd>` (comma-separate several keys; always pass `--only`). Check availability with `fnox exec --only FAL_KEY -- true` — never `fnox get` or `printenv`.
- If a key is missing or rejected, tell the user; don't go looking for it in files.
