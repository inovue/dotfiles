# yazi

ファイルマネージャー（`y` で起動し、終了したフォルダへ移動する）。`*.md` は `piper.yazi` + `glow` で右ペインにレンダリング表示する。

## 設定

| パス | 内容 |
| --- | --- |
| `home/.config/yazi/yazi.toml` | `*.md` のプレビュー設定（`piper` + `glow`） |
| `home/.config/yazi/keymap.toml` | 追加キーバインド（`Ctrl+P` / `S` / `g` → `s`） |
| `home/.config/yazi/find.sh` | `$HOME` 横断検索（ファイル名・中身） |
| `home/.config/yazi/package.toml` | `piper.yazi` のバージョン固定 |
| `home/.config/yazi/plugins/piper.yazi/` | `piper.yazi` 本体 |
| `home/.config/mise/config.toml` | `yazi` と `glow` のバージョン |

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
