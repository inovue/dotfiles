# dotfiles

Ubuntu 24.04 / 26.04（x86_64 / aarch64）で、人とコーディングエージェント（Claude Code、Codex、OpenCode、Antigravity）が web 開発をするための環境。普段は Windows の Orca から SSH 先（OCI A1）で使う。WSL でも同じものが動く。

## 新しいマシン

```bash
git clone https://github.com/inovue/dotfiles.git ~/dotfiles
cd ~/dotfiles
./setup.sh      # 全ツールを最新版にして入れ、最後に ./doctor.sh で確認する
exec zsh
```

続けて:

1. `./doctor.sh` の最後の To do を上から片付ける。ログインは `./doctor.sh --login` が順に案内する（gh、codex、fly、modal）。ほかは `claude`、`opencode auth login`、`agy`、`cf auth login`。
2. API キーを使うなら `./setup.sh secrets`（[docs/secrets.md](docs/secrets.md)）。
3. ターミナルのフォントを Nerd Font（UDEV Gothic NF など）にする。Orca は Settings → Terminal、Windows Terminal はプロファイルで設定する。プロンプト、`ls`、lazygit、yazi のアイコンに使う。

`./doctor.sh` の記号: `✓` 正常、`!` 要対応（ログインなど。動作はする）、`✗` 壊れている（終了コード 1）。

## 毎日の操作

| キー | 動作 |
| --- | --- |
| `Tab` | 補完を fzf で選ぶ。右に中身のプレビュー、`<` `>` でグループ切替 |
| `Ctrl+R` | 履歴を検索（`?` で長いコマンドを全文表示） |
| `Ctrl+T` / `Alt+C` | ファイルを選んで挿入 / フォルダを選んで移動 |
| `→` | 薄く出ている候補（履歴か補完から）を確定 |
| `Ctrl+←` `Ctrl+→` / `Ctrl+W` | 単語単位で移動 / 削除（`/` `.` `-` で区切る） |
| フォルダ名だけ入力 | そこへ移動。`cd` は zoxide なので名前の一部でも飛べる |

| コマンド | 動作 |
| --- | --- |
| `ls` / `ll` / `la` / `lt` | 一覧 / 詳細（git の状態と相対時刻）/ 詳細＋隠しファイル / ツリー |
| `y` | ファイルマネージャー（yazi）。Orca では画像もプレビューでき、終了した場所へ移動する |
| `lg` | lazygit |
| `… \| copy` | 手元の PC のクリップボードへコピー（SSH 越しでも可） |
| `tldr <cmd>` | コマンドの使用例 |
| `git dft` | 構文単位の diff（difftastic） |
| `btop` / `hyperfine` / `xh` / `sd` | リソース監視 / ベンチマーク / HTTP / 置換 |

プロンプトは 1 行。左から、SSH 先のホスト（SSH 時のみ）、フォルダ、ブランチ、git の未処理の件数（`!` 変更、`+` ステージ、`?` 未追跡、`⇡` `⇣` push / pull 待ち）、プロジェクトの言語とバージョン。必要なときだけ、バックグラウンドジョブ、2 秒以上かかったコマンドの時間、失敗した終了コードが続く。

## 変えたいとき

`home/` と `merge/` は `$HOME` と同じ配置になっている（リポジトリのパス ＝ マシン上のパス）。

| したいこと | 編集する場所 | 反映 |
| --- | --- | --- |
| 設定を変える | `home/` のファイル（`$HOME` にリンクされる） | 不要。新しいファイルは `./setup.sh link` |
| アプリも書き換える JSON に設定を足す | `merge/` のファイル | `./setup.sh link` |
| CLI ツールを足す | `home/.config/mise/config.toml` の `# 見出し` の下 | `./setup.sh update mise` |
| apt パッケージを足す | `mise.toml` | `./setup.sh mise` |
| エージェント共通の指示 | `home/.agents/AGENTS.md` | 不要 |
| ツールを最新にする | — | `./setup.sh update`。差分を確認してコミット |
| 使わなくなった物を消す | — | `./setup.sh cleanup`（一覧）→ `--apply` |

詳しく: [仕組みと手順](docs/setup.md) · [API キー](docs/secrets.md) · [yazi](docs/yazi.md) · [herdr](docs/herdr.md) · エージェント向けの規則は [AGENTS.md](AGENTS.md)
