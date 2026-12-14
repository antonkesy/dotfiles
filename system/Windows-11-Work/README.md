# Windows-11-Work

## Installs

`bootstrap.ps1`, in order:

- winget, bootstrapped via the `Microsoft.WinGet.Client` module if App
  Installer is missing
- runtimes: .NET 10 and 8 Desktop Runtimes, VC++ 2015+ redists (x64, x86),
  WebView2
- apps: PowerShell 7, 7-Zip, PowerToys, Chrome, Alacritty, VS Code, Node.js LTS
  (for `npx`), the .NET 10 SDK (for `dnx`), MediaInfo, TightVNC
- the Alacritty config from `home/.config/alacritty` into `~\.config\alacritty`,
  under a `%APPDATA%\alacritty\alacritty.toml` that imports it with window
  decorations and a WSL shell (all overwritten on every run)

## Run

Needs an elevated PowerShell. Reboot once after the first run.

## Notes

Unlike the Linux systems this clones nothing and never runs `make home`; the
Alacritty config comes from `main` on GitHub, its theme from the commit pinned
in the script (bump it with the `themes` submodule).
