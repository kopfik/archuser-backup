#!/usr/bin/env bash
# save-dotfiles.sh — copy HOME_ITEMS (see config.sh) from ~ into the repo.
#
# Plain copies, no symlinks: many applications save by writing a temporary file
# and renaming it, which replaces a symlink with a regular file.
#
#   ./scripts/save-dotfiles.sh [host]
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"
pick_host "${1:-}"
make_stage
OUT="$STAGE/dotfiles"
mkdir -p "$OUT"

echo "[*] dotfiles"
saved=0 missing=0
for item in "${HOME_ITEMS[@]}"; do
  src="$HOME/$item"
  if [[ ! -e "$src" ]]; then
    missing=$((missing+1)); continue
  fi
  if [[ "$(readlink -f "$src")" == "$REPO"/common/* ]]; then
    echo "  =  $item (lives in common/)"; continue
  fi
  mkdir -p "$OUT/$(dirname "$item")"
  cp -aHT "$src" "$OUT/$item"
  echo "  ok $item"; saved=$((saved+1))
done

# A directory that is itself a git clone (typically ~/.config/nvim) would be
# committed as an empty submodule reference. Drop .git from the copy.
find "$OUT" -name .git -prune -exec rm -rf {} +

# git only remembers the executable bit, so 600/700 modes need their own list.
# Modes are read from ~, because parent directories were created here by mkdir.
while IFS= read -r rel; do
  printf '%s\t%s\n' "$(stat -L -c %a "$HOME/$rel")" "$rel"
done < <(cd "$OUT" && find . -mindepth 1 \( -type f -o -type d \) -printf '%P\n' | sort) > "$STAGE/modes"
mv "$STAGE/modes" "$OUT/MANIFEST.txt"

swap_in dotfiles
echo "    saved $saved, not on this machine: $missing"
review dotfiles
