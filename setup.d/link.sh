#!/usr/bin/env bash
# Link home/ into $HOME, and merge merge/ into files their apps also write.
# Both trees mirror $HOME, so there is no list to maintain.
set -euo pipefail
cd "$ROOT"
mise dot apply --yes

cd "$ROOT/merge"
find . -type f -name '*.json' -printf '%P\n' | while read -r file; do
  echo "$file: $(python3 "$ROOT/setup.d/merge_json.py" "$HOME/$file" "$file")"
done
