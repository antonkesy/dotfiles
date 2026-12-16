# Windows-11-Gaming

## Installs

`bootstrap.ps1`, in order:

- winget, bootstrapped via the `Microsoft.WinGet.Client` module if App
  Installer is missing
- runtimes: .NET 10 and 8 Desktop Runtimes, VC++ 2015+ and 2013 redists (x64,
  x86), WebView2, the DirectX June 2010 and XNA 4.0 runtimes for older games
- apps: PowerShell 7, 7-Zip, PowerToys, Chrome, Steam, Epic, Ubisoft Connect,
  Rockstar, Discord, Alacritty, VS Code, G HUB, Tailscale
- the Alacritty config from `home/.config/alacritty` into `~\.config\alacritty`,
  under a `%APPDATA%\alacritty\alacritty.toml` that imports it with window
  decorations (all overwritten on every run)
- the Fanatec App from a pinned vendor zip, because Fanatec ships nothing to
  winget
- last, Pi-hole on lab (`192.168.0.29`) as the only DNS server of every
  connected physical adapter, with any IPv6 DNS the router hands out (DHCPv6
  and router advertisements) cleared, so the `*.antonkesy.de` names resolve.
  Skipped with an error when Pi-hole does not answer for `lab.antonkesy.de`

## Run

Needs an elevated PowerShell; the Fanatec installer is interactive. Reboot once
after the first run.

## Notes

Games box only: unlike the Linux systems this clones nothing and never runs
`make home`; the Alacritty config comes from `main` on GitHub, its theme from
the commit pinned in the script (bump it with the `themes` submodule).

Overrides, for a single run:

- `$env:PIHOLE`: DNS server instead of `192.168.0.29`
- `$env:FANATEC_URL`: Fanatec zip instead of the pinned `$FANATEC_URL`. When
  the pinned zip 404s, take the new link from
  <https://www.fanatec.com/us/en/s/download-apps-driver> and bump
  `$FANATEC_URL` in the script.

Lab down means no DNS here. Undo the DNS change per adapter:

```powershell
Set-DnsClientServerAddress -InterfaceIndex <n> -ResetServerAddresses
netsh interface ipv6 set dnsservers <n> source=dhcp
```
