#!/usr/bin/env bash
# setup-secrets.sh — install SSH and GPG keys from SECRETS_DIR (see config.sh).
# The keys are never stored in this repo.
#
#   SECRETS_DIR=/run/media/you/usb/keys ./scripts/setup-secrets.sh
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

echo "[*] SSH and GPG keys"
[[ -n "$SECRETS_DIR" ]] || { echo "  -  SECRETS_DIR is not set, skipping"; exit 0; }
[[ -d "$SECRETS_DIR" ]] || die "$SECRETS_DIR is not available; is it mounted?"

mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
for src in "$SECRETS_DIR"/ssh/*; do
  [[ -f "$src" ]] || continue
  dst="$HOME/.ssh/$(basename "$src")"
  if ! cmp -s "$src" "$dst"; then
    if [[ -e "$dst" || -L "$dst" ]]; then set_aside "$dst"; fi
    mode=600; [[ "$src" != *.pub ]] || mode=644
    install -m "$mode" "$src" "$dst"
  fi
  echo "  ok $dst"
done

for src in "$SECRETS_DIR"/gpg/*.asc; do
  [[ -f "$src" ]] || continue
  mkdir -p "$HOME/.gnupg" && chmod 700 "$HOME/.gnupg"
  gpg --batch --import "$src"
done
if [[ -f "$SECRETS_DIR/gpg/ownertrust.txt" ]]; then
  gpg --batch --import-ownertrust "$SECRETS_DIR/gpg/ownertrust.txt"
fi
