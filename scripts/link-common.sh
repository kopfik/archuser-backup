#!/usr/bin/env bash
# link-common.sh — hook up common/, the hand-written config shared by all your
# machines. Symlinks, so an edit is immediately a change in the repo.
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

link() {  # link <file in common/> <target>
  local src="$REPO/common/$1" dst="$2"
  [[ -e "$src" ]] || { echo "  -  common/$1 does not exist, skipping"; return 0; }
  if [[ "$(readlink -f "$dst")" == "$src" ]]; then echo "  =  $dst"; return 0; fi
  if [[ -e "$dst" || -L "$dst" ]]; then set_aside "$dst"; fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "  ok $dst"
}

echo "[*] common/"
mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
link gitconfig  "$HOME/.gitconfig"
link ssh-config "$HOME/.ssh/config"

loader="for f in '$REPO'/common/bashrc.d/*.sh; do [ -r \"\$f\" ] && . \"\$f\"; done"
if grep -qxF -- "$loader" "$HOME/.bashrc" 2>/dev/null; then
  echo "  =  ~/.bashrc already loads common/bashrc.d"
else
  printf '\n# archuser-backup\n%s\n' "$loader" >> "$HOME/.bashrc"
  echo "  ok ~/.bashrc now loads common/bashrc.d"
fi
