#!/usr/bin/env bash
# backup.sh — save the current state of this machine into hosts/<host>/.
# Changes nothing outside this repo.
#
#   ./backup.sh [host]      host defaults to this machine's name
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

./scripts/save-system.sh "$@"
./scripts/save-dotfiles.sh "$@"

echo
echo "Done. Read 'git status' and 'git diff' for anything private, then commit"
echo "and push to your own PRIVATE repo."
