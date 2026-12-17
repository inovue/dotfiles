# Machine (managed in ~/dotfiles — edit home/.claude there, not ~/.claude)

- Ubuntu + zsh. Available: rg, fd (`fdfind`), jq, yq (YAML/TOML), ast-grep (structural search/replace), gh, sqlite3, ffmpeg, ImageMagick (`magick`; `convert` on 24.04), delta, uv, pnpm, bun, cf (Cloudflare; `pnpm exec wrangler` in projects with wrangler.jsonc/toml), flyctl, tofu (OpenTofu; not terraform), docker (compose, buildx).
- Bash output is compressed by RTK automatically; use `rtk proxy <cmd>` only when you need raw output.
- RTK also reformats `ls` inside pipelines (adds sizes). To feed file names into other commands, use `find -printf` or `command ls`.
- Browser work: agent-browser skill. Machine setup lives in ~/dotfiles (mise); follow its AGENTS.md.

## Secrets (Bitwarden SM)

- Keys: FAL_KEY, OPENROUTER_API_KEY, RUNPOD_API_KEY. Never print, echo, log, or write secret values to files, and never pass them as CLI args.
- `genmedia` (FAL_KEY) and `runpodctl` (RUNPOD_API_KEY) get their key injected automatically. The fal skill runtime (falkit) resolves FAL_KEY via bws on its own.
- For anything else: `fnox exec --only FAL_KEY -- <cmd>` (comma-separate several keys; always pass `--only`). Check availability with `fnox exec --only FAL_KEY -- true` — never `fnox get` or `printenv`.
- If a key is missing or rejected, tell the user; don't go looking for it in files.
