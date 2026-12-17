#!/bin/bash
# Free space inside the distro, then trim so the ext4.vhdx can be compacted
# from Windows with shrink.ps1. Only removes caches, trash and stale temp files.
set -uo pipefail

have() { command -v "$1" >/dev/null 2>&1; }
step() { printf '\n==> %s\n' "$*"; }

df_before="$(df -h --output=used / | tail -1)"

step "apt: cache and orphaned packages"
sudo apt-get clean
sudo apt-get autoremove --purge -y

step "systemd: journal older than 3 days, coredumps, stale temp files"
if [ -d /run/systemd/system ]; then
	sudo journalctl --vacuum-time=3d
	sudo systemd-tmpfiles --clean
fi
sudo rm -rf /var/lib/systemd/coredump/* /var/crash/*

step "rotated logs"
sudo find /var/log -type f \( -name '*.gz' -o -name '*.[0-9]' -o -name '*.old' \) -delete

step "temp files untouched for 2+ days"
sudo find /tmp /var/tmp -mindepth 1 -xdev -atime +2 -delete 2>/dev/null

step "trash"
rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/Trash/"{files,info,expunged}/* 2>/dev/null
sudo rm -rf /root/.local/share/Trash/* 2>/dev/null

step "user cache entries unused for 30+ days"
# Whole top-level entries only: tools rebuild a missing cache, but not one with
# holes (pre-commit, nix and uv index their files and break on partial deletes).
# Directories are skipped in the check since this find refreshes their atime.
find "${XDG_CACHE_HOME:-$HOME/.cache}" -mindepth 1 -maxdepth 1 -print0 2>/dev/null |
	while IFS= read -r -d '' entry; do
		[ -n "$(find "$entry" ! -type d -atime -31 -print -quit 2>/dev/null)" ] || rm -rf "$entry"
	done

step "nix: old generations and unreferenced store paths"
if have nix-collect-garbage; then
	nix-collect-garbage -d
fi

step "docker: dangling images and build cache (containers and volumes kept)"
if have docker && docker info >/dev/null 2>&1; then
	docker image prune -f
	docker builder prune -f
fi

step "tool caches"
have npm && npm cache clean --force
have pip3 && pip3 cache purge 2>/dev/null
have go && go clean -cache
have cargo-cache && cargo-cache --autoclean
have uv && uv cache prune
have pre-commit && pre-commit gc

step "fstrim"
sudo fstrim -av

printf '\nused on /: %s -> %s\n' "$df_before" "$(df -h --output=used / | tail -1)"
echo "Now run system/Ubuntu-26.04-WSL2/shrink.ps1 from an elevated Windows PowerShell."
