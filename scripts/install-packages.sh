#!/usr/bin/env bash
# install-packages.sh — install the saved package lists. Removes nothing.
#
#   ./scripts/install-packages.sh [host]
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"
pick_host "${1:-}"
PKG="$HOST_DIR/packages"
[[ -d "$PKG" ]] || die "no package lists in hosts/$HOST/packages"

echo "[*] full system upgrade first (Arch does not support partial upgrades)"
sudo pacman -Syu

# One unknown name makes pacman refuse the whole list, and over time packages
# do get renamed or dropped from the repos. Install the rest and report those.
mapfile -t want  < <(comm -12 <(sort -u "$PKG/repo.txt") <(pacman -Slq | sort -u))
mapfile -t gone  < <(comm -23 <(sort -u "$PKG/repo.txt") <(pacman -Slq | sort -u))

echo "[*] repo packages (${#want[@]})"
[[ ${#want[@]} -eq 0 ]] || sudo pacman -S --needed "${want[@]}"

if [[ ${#gone[@]} -gt 0 ]]; then
  echo "!! not in your enabled repos, skipped (is [multilib] on in /etc/pacman.conf?):"
  printf '     %s\n' "${gone[@]}"
fi

if [[ -s "$PKG/aur.txt" ]]; then
  helper="$(command -v yay || command -v paru || true)"
  [[ -n "$helper" ]] || die "AUR packages skipped: install yay or paru, then run this again"
  mapfile -t aur < "$PKG/aur.txt"
  echo "[*] AUR packages (${#aur[@]}) using $(basename "$helper")"
  "$helper" -S --needed "${aur[@]}"
fi
