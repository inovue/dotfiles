# Setup

`./setup.sh` は全手順、`./setup.sh docker claude` のように書くと指定した手順だけを実行する。どれも再実行してよい。一覧は `./setup.sh --help`。

sudo のパスワードは必要になったときに端末で聞かれる。

## 仕組み

- `setup.d/mise.sh` が mise を入れ、`mise bootstrap` で apt、リンク、ログインシェル、ツールをまとめて適用する。
- ツールは mise の shims（`~/.local/share/mise/shims`）から使う。PATH の順は、秘密情報の shim → mise → `~/.local/bin`。
- プロジェクトに `.nvmrc` / `.node-version` / `mise.toml` があれば、そのフォルダではその版が使われる。
- Claude Code だけは自分で更新するので固定しない。

## ツールの更新

1. `home/.config/mise/config.toml` の版を変える
2. `./setup.sh mise`
3. `mise lock --global`（x86_64 と arm64 の URL とチェックサムを `mise.lock` に記録）
4. `./doctor.sh` の後、`config.toml`、`mise.lock`、`locks/` をまとめてコミットする

新しい版の確認は `mise outdated --bump`。mise 自体の版は `setup.d/mise.sh` にある。

## リンクの衝突

`home/` のリンク先に実ファイルがあると、上書きせずに止まって一覧を出す。中身を確認し、退避するか消してから `./setup.sh link`。

## Docker

- WSL + Docker Desktop: 何も入れない（公式は同じ distro への Engine 併存を非推奨）。
- それ以外（OCI A1 など）: [公式手順](https://docs.docker.com/engine/install/ubuntu/)どおり Docker の apt リポジトリから入れる。競合する `docker.io` 等は外す。`/var/lib/docker` のイメージとボリュームは残るが、稼働中のコンテナは止まる。
- docker グループは root 相当。入れない場合は `DOCKER_GROUP=0 ./setup.sh docker`。
- 公開ポートは ufw を素通りする。公開しないものは `127.0.0.1:5432:5432` のように書く。

## git の名前とメール

初回の `./setup.sh` で聞かれる。候補は GitHub のユーザー名（`gh` にログイン済みならそのアカウント、なければ PC のユーザー名）と、そこから作る匿名アドレス `<番号>+<ユーザー名>@users.noreply.github.com`。Enter で決定、入力すれば変更できる。

- 後から変える: `./setup.sh git`
- 端末なし: `GIT_NAME="..." GIT_EMAIL="..." ./setup.sh git`
- PC のユーザー名が GitHub と違うとき（OCI の `ubuntu` など）は、必ず自分の GitHub ユーザー名を入力する。番号のないアドレスや他人の名前では、他人のコミットとして表示される。
