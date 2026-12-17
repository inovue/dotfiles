# herdr

[herdr](https://herdr.dev) ターミナルマルチプレクサ。Ansible で本体、Stow で設定。

## 設定

| パス | 内容 |
| --- | --- |
| `stow/herdr/.config/herdr/config.toml` | キー・テーマ |
| Ansible `tools` | herdr |

```bash
./stow.sh restow herdr
herdr server reload-config
```

## キー設計

主軸は **`Ctrl+Alt`**（prefix-free）。直感は VS Code の文字ニュアンス:

| VS Code | → `Ctrl+Alt` |
| --- | --- |
| Sidebar `Ctrl+B` | `B` |
| Settings `Ctrl+,` | `,` |
| Quick Open `Ctrl+P` | `P` |
| SCM `Ctrl+Shift+G` | `G`（lazygit） |
| Split `Ctrl+\` | `\` |
| Close `Ctrl+W` | `W` |
| New `Ctrl+N` | `N` |
| Keybindings | `S`（help） |

ペイン移動: **`H J K L`**. ヘルプ: **`Ctrl+Alt+S`** または `Ctrl+B` `?`

### Direct（`Ctrl+Alt`）

| キー | 動作 |
| --- | --- |
| `H` `J` `K` `L` | ペイン focus |
| `N` | 新タブ |
| `\` / `-` | 縦 / 横分割 |
| `W` / `X` | ペイン / タブ閉じ |
| `Z` | zoom |
| `B` / `A` / `P` | サイドバー / WS picker / goto |
| `G` | lazygit |

### Prefix（`Ctrl+B` のあと）

| キー | 動作 |
| --- | --- |
| `Shift+H/J/K/L` | ペイン swap |
| `Shift+R` | reload config |

画像表示（`kitty_graphics = true` 済み）には、外側ターミナルの kitty graphics 対応が必要（Kitty / Ghostty / WezTerm 等）。

## トラブル

| 症状 | 確認 |
| --- | --- |
| 設定反映 | `./stow.sh restow herdr` → `herdr server reload-config` |
| バイナリ更新後おかしい | `herdr server stop` のあと再 attach |
