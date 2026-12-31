# Dotfiles

[![nix](https://github.com/antonkesy/dotfiles/actions/workflows/nix.yml/badge.svg)](https://github.com/antonkesy/dotfiles/actions/workflows/nix.yml)
[![ansible](https://github.com/antonkesy/dotfiles/actions/workflows/ansible.yml/badge.svg)](https://github.com/antonkesy/dotfiles/actions/workflows/ansible.yml)
[![Pre-Commit](https://github.com/antonkesy/dotfiles/actions/workflows/pre-commit.yml/badge.svg)](https://github.com/antonkesy/dotfiles/actions/workflows/pre-commit.yml)
[![powershell](https://github.com/antonkesy/dotfiles/actions/workflows/powershell.yml/badge.svg)](https://github.com/antonkesy/dotfiles/actions/workflows/powershell.yml)

_Trying to achieve the best reproducible setup for my personal and professional use_

Automated setup for my various machines:

- **Home** (`home/`):
  Uses [Home Manager](https://github.com/nix-community/home-manager) to create me a reproducible terminal for my use on Arch and WSL2.
- **System** (`system/<System>/`): Automatically installs system specific packages.
  - Arch: [Ansible](https://github.com/ansible/ansible).
  - Ubuntu-26.04 in WSL2: Shell script.
  - Windows 11: PowerShell script per box (Gaming, Work), no `home/` half.
  - SteamOS on the Legion Go S: shell script, no `home/` half.

<img src="./docs/images/preview.png" width="800">

## TL;DR

Every Linux path clones this repo into `~/Projects/dotfiles` (load-bearing: home-manager
links `~/.config` into it) and ends in `homeConfigurations.ak`. Windows and SteamOS do neither.

**Arch**

```bash
# skip this block if connected with Ethernet
iwctl
station list                              # if required to find your wifi device
station wlan0 connect <your_wifi_ssid>
exit

# phase 1: archinstall with system/Arch/archinstall.json (GRUB, locale, NetworkManager,
# zram, the packages phase 2 needs). Set Disk configuration (+ encryption) and
# Authentication (root password, user ak with sudo) in the menu, then Install.
curl -fsSLO https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Arch/archinstall.json
archinstall --config archinstall.json

# reboot, pull the stick, log in as the new user

# skip this block if connected with Ethernet
nmcli radio wifi on
nmcli device wifi list
nmcli device wifi connect "<SSID>" --ask

# phase 2: ansible (system half, every role) then home-manager
curl -fsSL https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Arch/bootstrap.sh | bash
```

Copy `~/.ssh` over and import the gpg key; the first `git push` / signed commit
asks for each passphrase once, see [docs/keys.md](docs/keys.md).

Then rerun `make home`: it clones the private
[skills](https://github.com/antonkesy/skills) repo to `~/Projects/skills` and links every
`<name>/SKILL.md` folder, at any depth, into `~/.claude/skills` and `~/.agents/skills` (Codex, Antigravity).
Rerun it after adding a skill, too; edits to linked skills are live.

`tailscaled` is enabled by ansible; join the tailnet once:

```bash
sudo tailscale up
```

**Ubuntu-26.04 on WSL2**

```bash
curl -fsSL https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Ubuntu-26.04-WSL2/bootstrap.sh | bash
```

**Windows 11**

Win+X > Terminal (Admin), then run the one for the box.

Gaming:

```powershell
irm https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Windows-11-Gaming/bootstrap.ps1 | iex
```

Work:

```powershell
irm https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/Windows-11-Work/bootstrap.ps1 | iex
```

**SteamOS on Legion Go S**

```bash
# Desktop Mode > Konsole
curl -fsSL https://raw.githubusercontent.com/antonkesy/dotfiles/main/system/SteamOS-Legion-Go-S/bootstrap.sh | bash
```

## Prerequisites

### Arch

Write the install ISO to a USB stick and boot:

```bash
# 1. download the latest ISO
curl -LO https://geo.mirror.pkgbuild.com/iso/latest/archlinux-x86_64.iso
# 2. find the stick -- pick the whole disk (e.g. sdX), not a partition (sdX1)
lsblk -d -o NAME,SIZE,MODEL,TRAN
# 3. make sure it is not mounted, then write the image
sudo umount /dev/sdX* 2>/dev/null
sudo dd if=archlinux-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

### WSL

```bash
wsl --install -d Ubuntu-26.04
wsl
# setup user with name `ak`
```

### SteamOS

The `deck` user has no password and the script needs sudo. Set one once in
Desktop Mode (Steam > Power > Switch to Desktop), in Konsole:

```bash
passwd
```

## Targets

| target           | what it does                                             |
| ---------------- | -------------------------------------------------------- |
| `make home`      | build + activate `homeConfigurations.ak`                 |
| `make arch`      | system half of an Arch machine (ansible, every role)     |
| `make wsl`       | system half of Ubuntu on WSL2, then switch (re-runnable) |
| `make upgrade`   | system packages, flatpak, skills, flake, zinit, hyprpm   |
| `make shrink`    | WSL: free space in the distro, then run `shrink.ps1`     |
| `make lint`      | every pre-commit hook on every file                      |
| `make test`      | Arch playbook dry run in a container (docker)            |
| `make clean`     | build outputs, user-level nix garbage, AUR builds        |
| `make use-ssh`   | switch origin remote (and submodules) from https to ssh  |
| `make use-https` | switch origin remote (and submodules) from ssh to https  |

Per-directory targets: `make -C home help`, `make -C system/Arch help`.

## More docs

- [Keys](docs/keys.md): SSH/GPG keys, which the repo cannot carry
- [DMS plugins](docs/dms-plugins.md): pinned plugin lockfile
- [Troubleshooting](docs/troubleshooting.md): workarounds for known issues
- Per-system details: `system/<System>/README.md`

## Currently used with

- Arch / Ubuntu on WSL
- [tmux](https://github.com/tmux/tmux/wiki) + [zsh](https://www.zsh.org/) + [powerlevel10k](https://github.com/romkatv/powerlevel10k)
- [LazyVim](http://lazyvim.org/)
- [Hyprland](https://hyprland.org/) + [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) (DMS)
