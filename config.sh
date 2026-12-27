# config.sh — the one file you are expected to edit.
# Sourced by the scripts, so it is plain bash. Entries that do not exist on a
# machine are skipped, so one list can serve several machines.

# ── What to save from your home directory (paths relative to $HOME) ──
#
# List a directory only if you know what is in it. Do NOT add things that
# applications write for themselves (browser profiles, Discord, caches, sqlite
# databases): that is data and wants a real backup tool, not git.
HOME_ITEMS=(
  # shell, git, ssh (the config only, never keys)
  .bashrc
  .bash_profile
  .zshrc
  .zprofile
  .profile
  .gitconfig
  .ssh/config
  .gnupg/gpg-agent.conf
  .config/fish/config.fish
  .config/starship.toml

  # terminal tools
  .screenrc
  .tmux.conf
  .vimrc
  .config/nvim
  .config/alacritty
  .config/kitty
  .config/foot

  # KDE Plasma
  .config/kdeglobals
  .config/kglobalshortcutsrc
  .config/kwinrc
  .config/kwinrulesrc
  .config/kwinoutputconfig.json
  .config/kscreenlockerrc
  .config/kcminputrc
  .config/kxkbrc
  .config/dolphinrc
  .config/konsolerc
  .config/plasmarc
  .config/plasmashellrc
  .config/plasma-org.kde.plasma.desktop-appletsrc
  .config/powerdevilrc
  .config/kdedefaults
  .local/share/konsole

  # tiling window managers
  .config/hypr
  .config/sway
  .config/i3
  .config/waybar

  # desktop in general
  .config/gtk-3.0/settings.ini
  .config/gtk-3.0/gtk.css
  .config/gtk-4.0/settings.ini
  .config/gtk-4.0/gtk.css
  .config/fontconfig
  .config/mimeapps.list
  .config/user-dirs.dirs
  .config/autostart
  .config/systemd/user
  .local/share/applications
  .local/bin
)

# ── What to save from /etc (absolute paths) ──────────────────────────
#
# An explicit list on purpose: /etc also holds credentials. After a backup, see
# hosts/<host>/etc/MODIFIED.txt for package configs you have changed; those are
# good candidates to add here.
#
# Leave out passwd, group, shadow, subuid, hosts, resolv.conf (system state, not
# configuration) and pam.d (restoring it wrong can lock you out).
ETC_FILES=(
  /etc/fstab
  /etc/mkinitcpio.conf
  /etc/pacman.conf
  /etc/makepkg.conf
  /etc/locale.gen
  /etc/locale.conf
  /etc/vconsole.conf
  /etc/default/grub
  /etc/tlp.conf
  /etc/plymouth/plymouthd.conf
  /etc/timeshift/timeshift.json
)

# ── Optional: docker compose files ───────────────────────────────────
# Directory with one subdirectory per stack, e.g. /srv/docker. Only the compose
# files are taken, never .env files or container data. Empty = off.
DOCKER_DIR=""

# ── Optional: SSH and GPG keys ───────────────────────────────────────
# A directory OUTSIDE this repo (USB stick, encrypted disk, network share) that
# restore.sh installs your keys from. See "Keys" in README.md. Empty = off.
SECRETS_DIR="${SECRETS_DIR:-}"
