# Workarounds & Possible Fixes

## `gcr-ssh-agent` spamming processes at 99% CPU

A private key it cannot read is retried in a loop. Its permissions are too open:

```bash
journalctl --user -u gcr-ssh-agent.service -b
chmod 600 ~/.ssh/<key>
```

## DMS does not start after login

DMS runs as `dms.service`, which uwsm pulls in via `graphical-session.target`.

```bash
systemctl --user is-active graphical-session.target   # inactive -> not a uwsm session
systemctl --user status dms.service
journalctl --user -u dms.service -b
```

The AUR package `dms` is a DLNA server, not DMS, and owns the same
`/usr/bin/dms`. If it is still installed, `sudo pacman -Rns dms` before `make arch`.

## `yay` fails with a `libalpm.so` error

`yay` is built from source (the AUR `yay`, not `yay-bin`) against the pacman of
the day, so a pacman update can leave it stale:

```
yay: error while loading shared libraries: libalpm.so.XX: cannot open shared object file
```

`make arch` skips anything `pacman -Q` already reports, so it will not rebuild
yay on its own. Remove it first and let ansible build it again:

```bash
sudo pacman -Rns yay && make arch
```

## Python CLI not in nixpkgs

Ubuntu's system Python refuses `pip install` (PEP 668), and `pipx` is not
installed. Use `uv` (from the Nix profile) instead: each tool gets its own venv,
the CLI is linked into `~/.local/bin`, no `sudo`:

```bash
uv tool install ffmpeg-quality-metrics
uv tool upgrade ffmpeg-quality-metrics
uv tool list
```

Prefer a nixpkgs package in `home/modules/` when one exists; `uv tool` installs
are not reproduced by `make home`.

## WSL Install Not Working

If you get:

```bash
E: Release file for http://archive.ubuntu.com/ubuntu/dists/resolute-updates/InRelease is not valid yet (invalid for another 1h 9min 10s). Updates for this repository will not be applied.
```

Check if your Windows time is up-to-date and sync if necessary.

## Shift+Enter does not insert a newline in Claude Code (WSL)

Windows Terminal sends a plain Enter for Shift+Enter, so multi-line input in
Claude Code submits instead. Bind it to send `ESC` + `CR`:

1. Open Windows Terminal, `Ctrl+Shift+,` to open `settings.json`.
2. Add to the `actions` array:

   ```json
   { "command": { "action": "sendInput", "input": "\u001b\r" }, "keys": "shift+enter" }
   ```

3. Save. Windows Terminal reloads the settings on its own.
