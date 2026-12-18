# herdr

[herdr](https://herdr.dev) はコーディングエージェント向けのターミナルマルチプレクサ。Windows Terminal から直接 SSH するとき用で、Orca の中では使わない（Orca が同じ役割を持つ）。本体は mise、設定は `home/`。

## 設定

| パス | 内容 |
| --- | --- |
| `home/.config/herdr/config.toml` | キー・テーマ |
| `home/.config/mise/config.toml` | 本体のバージョン |

設定の反映は `herdr server reload-config`。更新後に動作がおかしければ `herdr server stop` のあと再 attach。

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

画像表示（`kitty_graphics = true` 済み）には、外側のターミナルが kitty graphics に対応している必要がある（Kitty、Ghostty、WezTerm など。Windows Terminal は非対応）。
