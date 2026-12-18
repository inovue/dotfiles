---
name: japanese-web
description: Use with agent-browser on Japanese web pages, when typed Japanese does not register (search boxes, autocomplete or forms that wait for the IME to commit), or when page text is garbled (ISO-2022-JP).
---

# Japanese pages with agent-browser

The browser already runs in Japanese (`ja-JP`, Japanese Accept-Language, Noto CJK JP
fonts). Shift_JIS and EUC-JP pages read and submit correctly, declared or not.

## Typing Japanese

1. Use `agent-browser fill <sel> <text>` first. It works for plain inputs, React and
   forms submitted with Enter.
2. If the page does not react (no suggestions, value not taken, button stays
   disabled), the field waits for the IME to commit. Focus it, then type like an IME:

   ```bash
   agent-browser click <sel>
   agent-browser-ime 東京都渋谷区        # add --session <name> if you use one
   agent-browser press Enter            # if the page submits on Enter
   ```

   This sends compositionstart/update/end, the way a Japanese keyboard does. It also
   works in contenteditable editors.

## Garbled text

If text looks like `$B...(B` and `document.characterSet` is `windows-1252`, the page is
ISO-2022-JP without a declaration (browsers never guess it). Decode it yourself:

```bash
agent-browser eval "fetch(location.href).then(r => r.arrayBuffer()).then(b => new TextDecoder('iso-2022-jp').decode(b))"
```
