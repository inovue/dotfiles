# Secrets

値は Bitwarden Secrets Manager（SM）、名前は `home/.config/fnox/config.toml`、渡すのは [fnox](https://fnox.jdx.dev)。`.env` は置かず、必要なコマンドに必要なキーだけを渡す。

## 使い方

```bash
genmedia ...                                     # FAL_KEY が自動で渡る
runpodctl ...                                    # RUNPOD_API_KEY が自動で渡る
fnox exec --only FAL_KEY -- uv run script.py     # それ以外
fnox exec --only FAL_KEY,OPENROUTER_API_KEY -- pnpm dev
fnox exec -- true                                # 全キーが揃っているか確認（何も出なければ OK）
```

- `--only` を省くと全キーが渡るので、必ず付ける。
- キーがなければコマンドは実行されない。
- `fnox check` は使わない。トークンをファイルから渡すこの構成では、正常でも失敗と表示される。
- 出力をパイプやログに流すと、値は `[REDACTED]` になる（端末への直接表示は対象外）。
- 同じ名前の環境変数があっても、SM の値が優先される。

## キーを追加する

1. SM のプロジェクトに登録する
2. `home/.config/fnox/config.toml` の `[secrets]` に1行足す
3. CLI に自動で渡すなら `home/.local/share/dotfiles/shims/` に shim を作り（既存の `genmedia` をまねる）、`./setup.sh link`

プロジェクト専用のキーは、そのリポジトリの `fnox.toml` に書く（[fnox の設定ファイル](https://fnox.jdx.dev/guide/config-files)）。

## 新しいマシン

1. [Bitwarden](https://vault.bitwarden.com) → **Secrets Manager** → **Machine accounts** → 開発用のアカウント → **Access tokens** で、そのマシン用のトークンを作る（名前はマシン名、期限 90 日）
2. `./setup.sh secrets` を実行し、表示される入力欄に貼り付ける（画面には出ない）
3. `fnox exec -- true` で確認する（何も出なければ OK）

トークンは**マシンごとに作り、使い回さない**。紛失や漏えいのとき、そのマシンの分だけ失効できる。マシンアカウントの権限は、開発用プロジェクト1つの読み取りだけにする。

トークンは `~/.config/dotfiles/` の `bws-token`（fal skills 用）と `fnox.toml`（fnox 用）に、権限 600 で保存される。シェルにも、実行するコマンドにも渡らない。見えるプロジェクトが1つでないときは `BWS_PROJECT_ID=<id>` を付ける。

## 交換と漏えい

- キーの交換: プロバイダで再発行 → SM の値を更新 → 旧キーを失効。マシン側の作業はない。
- トークンの交換: SM で Revoke → 再発行 → `rm ~/.config/dotfiles/bws-token` → `./setup.sh secrets`。

## 何を守り、何を守らないか

- **守る**: 環境変数のダンプ、ログ、エージェントの会話記録からの漏えい。
- **守らない**: 同じユーザーで動く悪意あるコード。sudo がパスワードなしのマシンでは、エージェントは root と同じ。
- だから強い鍵（本番 DB、決済、デプロイ）は **このマシンに置かない**。Fly secrets や GitHub Actions secrets に直接入れる。置くのは、プロバイダ側で利用上限を付けたキーだけにする。
- Orca の「Secrets & environment」に API キーを入れない。そこの値は環境変数としてエージェントにも渡る。
- 信頼しきれない作業には [`fnox proxy run --sandbox`](https://fnox.jdx.dev/guide/proxy) がある。エージェントには偽のキーだけを渡せる（未設定）。

エージェントには、`bws secret|run|project` と `fnox get|export|env` の実行、`~/.config/dotfiles/` の読み取りを禁止している。`./doctor.sh` の「Agents」で確認できる。

| エージェント | 設定 | 備考 |
| --- | --- | --- |
| Claude Code | `merge/.claude/settings.json` | |
| OpenCode | `merge/.config/opencode/opencode.json` | |
| Antigravity | `merge/.gemini/antigravity-cli/settings.json` | |
| Codex | `home/.codex/rules/dotfiles.rules` | コマンドだけ。ファイルの読み取りは止められない |
