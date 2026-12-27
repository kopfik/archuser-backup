# archuser-backup

Save what makes an Arch Linux install *yours*, and put it back after a reinstall
or on a new machine. A few small bash scripts and git, nothing else.

It saves:

- the list of installed packages (repo and AUR)
- your dotfiles, including file permissions
- selected files from `/etc`, your own systemd units, the list of enabled services

It does **not** save documents, games, browser profiles or other application
data. Use a real backup tool (restic, borg, ...) for those.

## Setup

> **Your copy must be private.** A backup contains host names, disk IDs, network
> shares and whatever else is in your configs. Do not use GitHub's *Fork* button:
> forks of a public repo are public.

1. Create an empty **private** repo on your git host.
2. Clone this one and point it at yours:

   ```
   git clone <url-of-this-repo> ~/archuser-backup
   cd ~/archuser-backup
   git remote set-url origin <url-of-your-private-repo>
   ```

3. Look through `config.sh`. It is the only file you need to edit: the lists of
   what to save. Entries you do not have are skipped.

## Back up

```
./backup.sh
git add -A && git status
git diff --cached
git commit -m "backup" && git push -u origin main
```

This only writes into `hosts/<hostname>/`. At the end it points out files that
look like they contain a password. That is a rough filter, so read the diff
yourself, especially the first time.

## Restore

On a fresh install with a working network, your normal user, `sudo` and `git`:

```
git clone <url-of-your-private-repo> ~/archuser-backup
cd ~/archuser-backup
./scripts/restore-dotfiles.sh --dry-run    # optional preview
./restore.sh
```

If the new machine has a different name, say which backup to use:
`./restore.sh all oldname`.

Steps can also be run one at a time: `./restore.sh packages`, `dotfiles`,
`common`, `secrets`.

- **Nothing is deleted.** Files that get replaced are moved to
  `~/.archuser-backup/<date>/`, with the same paths as in your home.
- **32-bit packages** (Steam, Wine, ...) need `[multilib]` enabled in
  `/etc/pacman.conf` first.
- **AUR packages** need `yay` or `paru` installed first. You will be asked to
  confirm, as usual.

### What is left to you

`/etc` and system services are saved but never restored automatically. An old
`fstab` has the old disk UUIDs, and copying it over blindly gives you a system
that does not boot. Compare and take what you want:

```
diff hosts/<host>/etc/pacman.conf /etc/pacman.conf
cat hosts/<host>/packages/systemd-enabled.txt
```

## Layout

| Path | What | Who writes it |
|---|---|---|
| `config.sh` | what to save | you |
| `common/` | config shared by all your machines (optional) | you |
| `hosts/<host>/` | saved state of one machine | `backup.sh`; do not edit, it gets overwritten |
| `scripts/` | the individual steps | |

`common/` is for things you write by hand and want on every machine. It is
**symlinked** into your home, so edits land in the repo right away:

- `common/bashrc.d/*.sh` is loaded from `~/.bashrc`
- `common/gitconfig` and `common/ssh-config`: copy the `.example` files to use
  them, otherwise your existing files are backed up like any other dotfile

## Keys

SSH and GPG private keys must never be committed, not even to a private repo:
git history is permanent. Keep them on an encrypted USB stick or similar:

```
keys/
├── ssh/    id_ed25519  id_ed25519.pub  ...
└── gpg/    private.asc  ownertrust.txt
```

The GPG files come from:

```
gpg --export-secret-keys --armor > private.asc
gpg --export-ownertrust > ownertrust.txt
```

Then set `SECRETS_DIR` in `config.sh`, or pass it once:

```
SECRETS_DIR=/run/media/you/usb/keys ./restore.sh secrets
```

## License

MIT
