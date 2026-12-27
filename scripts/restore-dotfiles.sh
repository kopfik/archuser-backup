#!/usr/bin/env bash
# restore-dotfiles.sh — copy saved dotfiles back into ~ and fix their modes.
# Deletes nothing: files it replaces are moved to ~/.archuser-backup/<date>/.
#
#   ./scripts/restore-dotfiles.sh [--dry-run] [host]
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"
DRY=0
if [[ "${1:-}" == "--dry-run" || "${1:-}" == "-n" ]]; then DRY=1; shift; fi
pick_host "${1:-}"
SRC="$HOST_DIR/dotfiles"
[[ -d "$SRC" ]] || die "nothing saved in hosts/$HOST/dotfiles"

same() {  # same content, or same symlink target
  if [[ -L "$1" || -L "$2" ]]; then
    [[ -L "$1" && -L "$2" && "$(readlink "$1")" == "$(readlink "$2")" ]]
  else
    cmp -s "$1" "$2"
  fi
}

echo "[*] dotfiles from hosts/$HOST"
while IFS= read -r rel; do
  dst="$HOME/$rel"
  if same "$SRC/$rel" "$dst"; then continue; fi
  if [[ $DRY == 1 ]]; then
    if [[ -e "$dst" || -L "$dst" ]]; then echo "  would replace $rel"; else echo "  would create  $rel"; fi
    continue
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then set_aside "$dst"; fi
  mkdir -p "$(dirname "$dst")"
  cp -a "$SRC/$rel" "$dst"
  echo "  ok $rel"
done < <(cd "$SRC" && find . \( -type f -o -type l \) ! -path ./MANIFEST.txt -printf '%P\n' | sort)

if [[ $DRY == 1 ]]; then echo "(dry run, nothing was written)"; exit 0; fi

while IFS=$'\t' read -r mode rel; do
  if [[ -e "$HOME/$rel" ]]; then chmod "$mode" "$HOME/$rel"; fi
done < "$SRC/MANIFEST.txt"
echo "    done; log out and back in so the desktop picks it up"
