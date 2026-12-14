# Keys

The SSH and GPG keys are the one thing this repo cannot carry, and nothing in it
installs them: copy `~/.ssh` and `~/.gnupg` across by hand, or re-import the gpg key
from a backup, then fix the modes -- `0700` on the directories, `0600` on the private
keys. Leave `gpg.conf` and `gpg-agent.conf` alone, home-manager owns those and
rewrites them on every `make home`.

## Keys unlocked at login

`gpg-agent` (home-manager, `home/modules/git.nix`) caches the passphrase and prompts
in its own window rather than over a TUI: `pinentry-gnome3`, or on WSL `pinentry-qt`
through WSLg (WSL has no gcr prompter, gnome3 would fall back to curses). The first
`git push` and the first signed commit after a login ask once each; `commit.gpgsign`
is on, so a missing signing key only shows up as a failure at the first commit --
`git config user.signingkey` says which one `git.nix` expects.

The cache drops a key 8 hours after its last use and 24 hours after the unlock at
the latest. `wsl --shutdown`, `gpgconf --kill gpg-agent` or a `make home` that
restarts the unit clears it sooner; whichever client signs next asks again.

## Nextcloud

`~/Nextcloud` is a streamed WebDAV mount of `http://lab:8080`, not a sync folder --
`home/modules/nextcloud.nix`, no desktop client. Like the keys, the app password is
not in this repo, and without it the mount stays skipped:

```bash
install -d -m700 ~/.config/rclone && read -s "pw?Nextcloud app password: " && echo && rclone obscure "$pw" > ~/.config/rclone/nextcloud-app-password && unset pw && chmod 600 ~/.config/rclone/nextcloud-app-password
```

Store it obscured: rclone misreads an app password as already-obscured otherwise.
