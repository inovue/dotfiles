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
3. CLI に自動で渡すなら `home/.local/share/inovue/shims/` に shim を作り（既存の `genmedia` をまねる）、`./setup.sh link`

プロジェクト専用のキーは、そのリポジトリの `fnox.toml` に書く（[fnox の設定ファイル](https://fnox.jdx.dev/guide/config-files)）。

## 新しいマシン

1. SM → **Machine accounts** → `inovue-workstation` でアクセストークンを発行する（`inovue-local-dev` の読み取りだけ、期限 90 日）
2. トークンを Bitwarden **Send** に入れる（閲覧 1 回、期限 1 日以内）
3. 新しいマシンで実行する

```bash
BWS_SEND_URL="https://send.bitwarden.com/#XXXXX/YYYYY" ./setup.sh secrets
fnox exec -- true   # 何も出なければ OK
```

トークンは `~/.config/inovue/` の `bws-token`（fal skills と `bws` 用）と `fnox.toml`（fnox 用）に、権限 600 で保存される。シェルにも、実行するコマンドにも渡らない。見えるプロジェクトが1つでないときは `BWS_PROJECT_ID=<id>` を付ける。

## 交換と漏えい

- キーの交換: プロバイダで再発行 → SM の値を更新 → 旧キーを失効。マシン側の作業はない。
- トークンの交換: SM で Revoke → 再発行 → `rm ~/.config/inovue/bws-token` → `./setup.sh secrets`。

## 何を守り、何を守らないか

- **守る**: 環境変数のダンプ、ログ、エージェントの会話記録からの漏えい。
- **守らない**: 同じユーザーで動く悪意あるコード。sudo がパスワードなしのマシンでは、エージェントは root と同じ。
- だから強い鍵（本番 DB、決済、デプロイ）は **このマシンに置かない**。Fly secrets や GitHub Actions secrets に直接入れる。置くのは、プロバイダ側で利用上限を付けたキーだけにする。
- Claude Code には `~/.config/inovue/` の読み書きと、`bws secret|run|project`、`fnox get|export|env` を禁止している（`merge/.claude/settings.json`）。
- 信頼しきれない作業には [`fnox proxy run --sandbox`](https://fnox.jdx.dev/guide/proxy) がある。エージェントには偽のキーだけを渡せる（未設定）。
