# dotfiles

Ubuntu 24.04 / 26.04（x86_64 / aarch64）向けの、ターミナル中心の web 開発環境。

## セットアップ

```bash
git clone https://github.com/inovue/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh
exec zsh
./doctor.sh
```

その後のログイン: `gh auth login`（→ `./setup.sh git`）、`fly auth login`、`cf auth login`、`modal token new`、`claude`。`./doctor.sh --login` で順に案内される。

## フォルダ

```text
home/        $HOME と同じ配置。すべてリンクされる
merge/       $HOME と同じ配置。アプリも書き換える JSON に統合される
mise.toml    apt パッケージ、リンク、ログインシェル
setup.sh     入口。setup.d/ の手順を順に実行する
setup.d/     mise で宣言できない手順（Docker、Chrome、git など）
doctor.sh    動作確認
docs/        setup / secrets / herdr
```

## よくある変更

| したいこと | 編集する場所 | 反映 |
| --- | --- | --- |
| 設定を変える | `home/` の中のファイル | 不要（新規ファイルは `./setup.sh link`） |
| ツールを追加、更新する | `home/.config/mise/config.toml` | `./setup.sh mise` |
| Claude の権限、フック | `merge/.claude/settings.json` | `./setup.sh link` |
| 使わなくなった物を消す | — | `./setup.sh cleanup`（一覧）→ `--apply` |

詳細: [docs/setup.md](docs/setup.md) · [docs/secrets.md](docs/secrets.md) · [docs/herdr.md](docs/herdr.md)
