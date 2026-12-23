# yazi

ファイルマネージャー（`y` で起動し、終了したフォルダへ移動する）。`*.md` は `piper.yazi` + `glow` で右ペインにレンダリング表示する。

## 設定

| パス | 内容 |
| --- | --- |
| `home/.config/yazi/yazi.toml` | レイアウト（`ratio = [0, 1, 4]`）と `*.md` プレビュー設定（`piper` + `md-preview.py`） |
| `home/.config/yazi/md-preview.py` | ```` ```mermaid ```` を `mermaid-ascii` でローカル変換して `glow` に渡す（失敗時は原文のまま） |
| `home/.config/yazi/keymap.toml` | 追加キーバインド（`Ctrl+P` / `S` / `g` → `s`） |
| `home/.config/yazi/find.sh` | `$HOME` / 現在フォルダ横断検索（ファイル名・中身） |
| `home/.config/yazi/plugins/find.yazi/` | `find.sh` を呼び出して `ya.emit("reveal", ...)` で遷移 |
| `home/.config/yazi/package.toml` | `piper.yazi` のバージョン固定 |
| `home/.config/yazi/plugins/piper.yazi/` | `piper.yazi` 本体 |
| `home/.config/mise/config.toml` | `yazi` / `glow` / `mermaid-ascii` のバージョン |

## 検索・移動キー

| キー | 動作 |
| --- | --- |
| `Ctrl+P` | `$HOME` 全体（隠しフォルダ含む）を全画面であいまい検索（カスタム）。`fzf` 内でも `.md` は `glow`、その他は `bat` でプレビューし、Enter で `yazi` の右ペインに表示 |
| `S` | 今のフォルダ配下を全画面で中身検索（カスタム、`rg` + `fzf`）。該当行を `bat` でプレビューし、Enter で `yazi` の右ペインに表示 |
| `g` → `s` | `$HOME` 全体（隠しフォルダ含む）を全画面で中身検索（カスタム、`rg` + `fzf`）。使い心地は `S` と同じ |
| `s` | 今のフォルダ配下でファイル名検索（`fd`） |
| `Z` / `z` | 今のフォルダ配下で `fzf` / よく行くフォルダへ `zoxide` |
| `f` | 今のフォルダ内を絞り込み |
| `.` | 隠しファイルの表示切り替え |
| `g` → `h` | ホーム（`~`）へ移動 |

ほかのキーバインドは yazi 内で `~`（help）を押して確認できる。
