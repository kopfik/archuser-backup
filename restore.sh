#!/usr/bin/env bash
# restore.sh — bring a freshly installed Arch back to the saved state.
#
#   ./restore.sh                     everything, for this machine's name
#   ./restore.sh all oldpc           everything, from hosts/oldpc
#   ./restore.sh dotfiles [host]     a single step
#
# Steps: packages, dotfiles, common, secrets
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

STEP="${1:-all}"
HOST="${2:-$(uname -n)}"

case "$STEP" in
  all|packages|dotfiles)
    if [[ ! -d "hosts/$HOST" ]]; then
      echo "!! no backup for '$HOST'. Available: $(ls hosts | tr '\n' ' ')" >&2
      echo "   usage: $0 $STEP <host>" >&2
      exit 1
    fi ;;
esac

case "$STEP" in
  all)
    ./scripts/install-packages.sh "$HOST"
    ./scripts/restore-dotfiles.sh "$HOST"
    ./scripts/link-common.sh
    ./scripts/setup-secrets.sh ;;
  packages) ./scripts/install-packages.sh "$HOST" ;;
  dotfiles) ./scripts/restore-dotfiles.sh "$HOST" ;;
  common)   ./scripts/link-common.sh ;;
  secrets)  ./scripts/setup-secrets.sh ;;
  *) echo "usage: $0 [all|packages|dotfiles|common|secrets] [host]" >&2; exit 1 ;;
esac

echo
echo "Done. Not restored on purpose: /etc and system services."
echo "Go through hosts/$HOST/etc/ and hosts/$HOST/packages/systemd-enabled.txt by hand."
