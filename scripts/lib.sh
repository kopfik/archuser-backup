# lib.sh — shared by all scripts; sourced, not executed.

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
UNDO_DIR="$HOME/.archuser-backup/$STAMP"   # files that restore moves out of the way

die() { echo "!! $*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "run this as your normal user, not root (sudo is called where needed)"

. "$REPO/config.sh"

# Host name = directory under hosts/. It ends up in an rm -rf, so be strict.
pick_host() {
  HOST="${1:-$(uname -n)}"
  [[ "$HOST" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || die "invalid host name: '$HOST'"
  HOST_DIR="$REPO/hosts/$HOST"
}

# Everything is collected in a staging directory and swapped into place at the
# end. If a script dies halfway, you keep the previous backup instead of a
# gutted one.
make_stage() {
  STAGE="$HOST_DIR/.stage-$$"
  trap 'rm -rf "$STAGE"' EXIT
  mkdir -p "$STAGE"
}

swap_in() {  # swap_in <subdirectory>
  rm -rf "${HOST_DIR:?}/$1"
  [[ ! -d "$STAGE/$1" ]] || mv "$STAGE/$1" "$HOST_DIR/$1"
}

# Move an existing file out of the way, keeping its path relative to $HOME.
set_aside() {
  local rel="${1#"$HOME"/}"
  mkdir -p "$UNDO_DIR/$(dirname "$rel")"
  mv "$1" "$UNDO_DIR/$rel"
  echo "  !  $rel existed -> $UNDO_DIR/$rel"
}

# Point out things worth a look before committing. Only a rough filter.
review() {  # review <subdirectory>...
  local sub hits
  cd "$HOST_DIR"
  for sub in "$@"; do
    [[ -d "$sub" ]] || continue
    hits="$(grep -rIlEi 'PRIVATE KEY|(passw(or)?d|passphrase|secret|token|api_?key)[a-z_]*"? *[=:]' "$sub" || true)"
    [[ -z "$hits" ]] || printf '\n!! may contain a password or token, check before committing:\n%s\n' "$hits"
    hits="$(find "$sub" -type f -size +5M)"
    [[ -z "$hits" ]] || printf '\n!! larger than 5 MB, does it belong in git?\n%s\n' "$hits"
    hits="$(find "$sub" \( -type f -o -type l \) | git check-ignore --stdin 2>/dev/null || true)"
    [[ -z "$hits" ]] || printf '\n!! matched by .gitignore, will NOT be committed:\n%s\n' "$hits"
  done
}
