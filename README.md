# dotfiles

Ubuntu 24.04 / 26.04（x86_64 / aarch64）向けの、ターミナル中心の web 開発環境。

## セットアップ

```bash
git clone https://github.com/inovue/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh      # 最後に ./doctor.sh まで実行される
exec zsh
```

`./doctor.sh` は「どこで定義されているか」ごとに状態を 1 行ずつ出し、最後に番号付きの To do（直すコマンド付き）を出す。`✓` 正常、`!` 要対応（ログインなど。壊れてはいない）、`✗` 壊れている（終了コード 1）。

その後のログイン: `claude`、`codex login`、`opencode auth login`、`agy`、`gh auth login`、`fly auth login`、`cf auth login`、`modal token new`。`./doctor.sh --login` で順に案内される。

## シェルの操作

ターミナルのフォントは Nerd Font（UDEV Gothic NF など）にする。プロンプト、`ls`、lazygit、yazi がアイコンで表示される。Orca は Settings → Terminal のフォント、Windows Terminal はプロファイルのフォント。

| キー | 動作 |
| --- | --- |
| `Tab` | 補完を fzf で選ぶ（ファイルとフォルダは右に中身のプレビュー、`<` `>` でグループ切替） |
| `Ctrl+R` | 履歴を検索（`?` で長いコマンドを全文表示） |
| `Ctrl+T` / `Alt+C` | ファイルを選んで挿入 / フォルダを選んで移動 |
| `→` | 薄く出ている候補（履歴か補完から）を確定 |
| `Ctrl+←` `Ctrl+→` / `Ctrl+W` | 単語単位で移動 / 削除（`/` `.` `-` で区切る） |
| フォルダ名だけ入力 | そこへ移動（`cd` は zoxide なので、名前の一部でも飛べる） |

| コマンド | 動作 |
| --- | --- |
| `ls` / `ll` / `la` / `lt` | 一覧 / 詳細（git の状態つき）/ 隠しファイルも / ツリー（eza） |
| `y` | ファイルマネージャー（yazi）。画像もプレビューでき、終了した場所へ移動する |
| `lg` | lazygit |
| `… \| copy` | 手元の PC のクリップボードへコピー（SSH 越しでも可） |
| `tldr <cmd>` | コマンドの使用例 |
| `btop` / `hyperfine` / `xh` / `sd` / `difft` | リソース監視 / ベンチマーク / HTTP / 置換 / 構文単位の diff（`git dft`） |

プロンプトは 1 行で、左から SSH 先のホスト、フォルダ、ブランチ、git の未処理の件数（`!` 変更、`+` ステージ、`?` 未追跡、`⇡⇣` push/pull 待ち）、プロジェクトの言語とバージョン、そして必要なときだけバックグラウンドジョブ、2 秒以上かかったコマンドの時間、失敗した終了コード。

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
| エージェント共通の指示 | `home/.agents/AGENTS.md` | 不要 |
| エージェントの権限 | `merge/` の各設定、Codex は `home/.codex/rules/` | `./setup.sh link` |
| 使わなくなった物を消す | — | `./setup.sh cleanup`（一覧）→ `--apply` |

詳細: [docs/setup.md](docs/setup.md) · [docs/secrets.md](docs/secrets.md) · [docs/herdr.md](docs/herdr.md)
