#!/usr/bin/env bash
# save-system.sh — record packages, enabled units and selected /etc files
# into hosts/<host>/. Only reads the system.
#
#   ./scripts/save-system.sh [host]
set -euo pipefail
. "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"
pick_host "${1:-}"
make_stage
mkdir -p "$STAGE/packages" "$STAGE/etc"

echo "[*] packages"
# pacman exits with 1 when there is nothing to list (e.g. no AUR packages).
# *-debug packages are makepkg by-products and cannot be installed from the AUR.
pacman -Qqen > "$STAGE/packages/repo.txt" || true
{ pacman -Qqem || true; } | { grep -v -- '-debug$' || true; } > "$STAGE/packages/aur.txt"
echo "    $(wc -l < "$STAGE/packages/repo.txt") from repos, $(wc -l < "$STAGE/packages/aur.txt") from the AUR"

echo "[*] enabled systemd units"
systemctl list-unit-files --state=enabled --no-legend --no-pager \
  | awk '{print $1}' > "$STAGE/packages/systemd-enabled.txt"
{ systemctl --user list-unit-files --state=enabled --no-legend --no-pager 2>/dev/null || true; } \
  | awk '{print $1}' > "$STAGE/packages/systemd-enabled-user.txt"

echo "[*] /etc"
# LC_ALL=C because "[modified]" is translated in other locales.
{ LC_ALL=C pacman -Qii 2>/dev/null || true; } \
  | awk '/\[modified\]/{print $(NF-1)}' | sort -u > "$STAGE/etc/MODIFIED.txt"

for f in "${ETC_FILES[@]}"; do
  if [[ -r "$f" ]]; then
    mkdir -p "$STAGE/etc/$(dirname "${f#/etc/}")"
    cp -aH "$f" "$STAGE/etc/${f#/etc/}"
    echo "  ok $f"
  else
    echo "  -  $f (missing or not readable)"
  fi
done

if compgen -G '/etc/pacman.d/hooks/*.hook' >/dev/null; then
  echo "[*] pacman hooks"
  mkdir -p "$STAGE/etc/pacman.d/hooks"
  cp -aL /etc/pacman.d/hooks/*.hook "$STAGE/etc/pacman.d/hooks/"
fi

echo "[*] your own systemd units and drop-ins"
# Regular files only. The symlinks in there are made by `systemctl enable`;
# that state is already in systemd-enabled.txt.
while IFS= read -r f; do
  rel="${f#/etc/}"
  mkdir -p "$STAGE/etc/$(dirname "$rel")"
  cp -a "$f" "$STAGE/etc/$rel"
  echo "  ok $f"
done < <(find /etc/systemd/system -type f -readable 2>/dev/null)

if [[ -n "$DOCKER_DIR" ]]; then
  echo "[*] docker compose files"
  for f in "$DOCKER_DIR"/*/{docker-compose,compose}.{yml,yaml}; do
    [[ -f "$f" ]] || continue
    rel="${f#"$DOCKER_DIR"/}"
    mkdir -p "$STAGE/docker/$(dirname "$rel")"
    cp -aH "$f" "$STAGE/docker/$rel"
    echo "  ok $f"
  done
fi

echo "[*] disk layout (for reference)"
lsblk -o NAME,SIZE,FSTYPE,LABEL,UUID,MOUNTPOINTS > "$STAGE/etc/lsblk.txt"

for sub in packages etc docker; do swap_in "$sub"; done
review packages etc docker
