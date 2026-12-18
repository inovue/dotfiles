# 仕組みと手順

## setup.sh

- `./setup.sh` は全手順、`./setup.sh docker claude` は指定した手順だけ。一覧は `./setup.sh --help`。
- どの手順も再実行してよい。sudo のパスワードは必要になったときに聞かれる。
- 引数なしのときだけ、最初の `update` で固定版をすべて最新にする（mise 本体、`config.toml` のツール、`setup.d/` の genmedia と gh-workspace、zsh プラグイン）。`mise.lock` も更新されるので、差分を確認してコミットする。固定版のまま入れたいとき（CI など）は手順を指定する。
- 手順が失敗すると、残りを再開するコマンドが表示される。

## 仕組み

- `setup.d/mise.sh` が mise を入れ、`mise bootstrap` で apt、リンク、ログインシェル、ツールをまとめて適用する。mise で宣言できないもの（Docker、Chrome、git の名前など）は `setup.d/` の各手順が入れる。
- ツールは mise の shims から使う。PATH の順は、API キーを渡す shim → mise → `~/.local/bin`（`home/.zshenv`）。
- プロジェクトに `.nvmrc` / `.node-version` / `mise.toml` があれば、そのフォルダではその版が使われる。
- Claude Code は自分で更新するので版を固定しない。
- `.zshrc` はエージェントのシェルでは最初に終わる。エージェントにはエイリアスもプラグインも効かず、素の `ls` や `cat` が動く。

## Orca と SSH 先

- Orca は SSH 先で `$SHELL -l`（ログインシェルの zsh）を開くので、ここの設定がそのまま効く。初回接続時に Orca が自分のサーバーを入れる。aarch64 では部品をビルドすることがあり、そのための `build-essential` は `mise.toml` に入っている。
- Orca のターミナルは画像（kitty / Sixel）、リンク、SSH 越しのコピー（OSC 52）に対応している。yazi のプレビューと `copy` はこれを使う。
- Orca の中では herdr を使わない（分割、セッション維持、エージェントの状態表示は Orca が持つ）。herdr は Windows Terminal から直接 SSH するとき用。
- Orca の「Secrets & environment」に API キーを入れない（[理由](secrets.md#何を守り何を守らないか)）。

## エージェント

- 指示は `home/.agents/AGENTS.md` の 1 ファイル。Claude Code、Codex、OpenCode、Antigravity がそれぞれの場所からリンクで読む。
- API キーを読み出すコマンドは 4 つとも禁止している（[secrets.md](secrets.md#何を守り何を守らないか)）。
- ブラウザ操作は agent-browser（Chrome）。日本語で動き（`ja-JP`、Noto CJK JP）、Shift_JIS や EUC-JP のページも文字化けしない。IME の確定を待つ入力欄には `agent-browser-ime` で入力する。いつどちらを使うかは `japanese-web` スキルがエージェントに教える。
- `./doctor.sh` の「Agents」で、指示、禁止ルール、スキルが揃っているかを確認できる。

## リンクの衝突

`home/` のリンク先に実ファイルがあると、上書きせずに止まって一覧を出す。中身を確認し、退避するか消してから `./setup.sh link`。

## Docker

- WSL + Docker Desktop: 何も入れない（公式は同じ distro への Engine 併存を非推奨）。
- それ以外（OCI A1 など）: [公式手順](https://docs.docker.com/engine/install/ubuntu/)どおり Docker の apt リポジトリから入れる。競合する `docker.io` などは外す。`/var/lib/docker` のイメージとボリュームは残るが、稼働中のコンテナは止まる。
- docker グループは root 相当。入れない場合は `DOCKER_GROUP=0 ./setup.sh docker`。
- 公開ポートは ufw を素通りする。公開しないものは `127.0.0.1:5432:5432` のように書く。

## git の名前とメール

初回の `./setup.sh` で聞かれる。候補は GitHub のユーザー名（`gh` にログイン済みならそのアカウント、なければ PC のユーザー名）と、そこから作る匿名アドレス `<番号>+<ユーザー名>@users.noreply.github.com`。Enter で決定、入力すれば変更できる。

- 後から変える: `./setup.sh git`
- 端末なし: `GIT_NAME="..." GIT_EMAIL="..." ./setup.sh git`
- PC のユーザー名が GitHub と違うとき（OCI の `ubuntu` など）は、必ず自分の GitHub ユーザー名を入力する。番号のないアドレスや他人の名前では、他人のコミットとして表示される。
