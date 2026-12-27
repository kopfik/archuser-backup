# Keep the SSH key unlocked across shells (needs the `keychain` package).
# Run `sshkey` once after login to enter the passphrase.
if command -v keychain >/dev/null 2>&1 && [ -f "$HOME/.ssh/id_ed25519" ]; then
  eval "$(keychain --eval --quiet --noask "$HOME/.ssh/id_ed25519")"
  alias sshkey='eval "$(keychain --eval --quiet "$HOME/.ssh/id_ed25519")"'
fi
