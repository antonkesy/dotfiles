.PHONY: help home arch wsl upgrade shrink lint test clean use-ssh use-https

help:
	@echo "  home      - build and activate home (home/)"
	@echo "  arch      - system half of an Arch machine (system/Arch)"
	@echo "  wsl       - system half of Ubuntu on WSL2, then switch (system/Ubuntu-26.04-WSL2)"
	@echo "  upgrade   - system packages, flatpak, skills, flake inputs + switch, zinit, hyprpm"
	@echo "  shrink    - WSL: drop caches/trash/temp, fstrim; then run shrink.ps1 on Windows"
	@echo "  lint      - every pre-commit hook on every file"
	@echo "  test      - Arch playbook dry run in a container (docker)"
	@echo "  clean     - build outputs, nix garbage, AUR builds"
	@echo "  use-ssh   - origin remote (and submodules) from https to ssh (github.com/antonkesy/*)"
	@echo "  use-https - origin remote (and submodules) from ssh to https (github.com/antonkesy/*)"
	@echo "More: make -C home help, make -C system/Arch help"

home:
	$(MAKE) -C home switch

arch:
	$(MAKE) -C system/Arch arch

wsl:
	bash system/Ubuntu-26.04-WSL2/bootstrap.sh

# zinit runs without -i: an interactive shell on WSL would attach to tmux
upgrade:
	if command -v pacman >/dev/null 2>&1; then sudo pacman -Syu --noconfirm; \
	elif command -v apt-get >/dev/null 2>&1; then sudo apt-get update && sudo apt-get upgrade -y; fi
	if command -v flatpak >/dev/null 2>&1; then sudo flatpak update -y; fi
	-git -C ~/Projects/skills pull --ff-only
	$(MAKE) -C home update switch
	zsh -c 'source ~/.zinit/bin/zinit.zsh && zinit update --all'
	if command -v hyprpm >/dev/null 2>&1; then hyprpm update; fi

shrink:
	bash system/Ubuntu-26.04-WSL2/shrink.sh

lint:
	pre-commit run --all-files

test:
	$(MAKE) -C system/Arch test

clean:
	$(MAKE) -C home clean
	$(MAKE) -C system/Arch clean

HTTPS := https://github.com/
SSH := git@github.com:

# Rewrite origin from prefix $(1) to prefix $(2) for github.com/antonkesy/*;
# $(3) names the target scheme. Run here and in every submodule.
define switch_remote
url=$$(git remote get-url origin 2>/dev/null) || exit 0; \
case "$$url" in \
$(1)antonkesy/*) \
	repo=$${url#$(1)}; repo=$${repo%.git}; new=$(2)$$repo.git; \
	git remote set-url origin "$$new"; echo "$$PWD: origin -> $$new" ;; \
$(2)antonkesy/*) echo "$$PWD: origin already uses $(3)" ;; \
*) echo "$$PWD: origin is not an antonkesy/* GitHub URL: $$url" ;; \
esac
endef

use-ssh:
	@$(call switch_remote,$(HTTPS),$(SSH),SSH)
	@git submodule foreach --recursive --quiet '$(call switch_remote,$(HTTPS),$(SSH),SSH)'

use-https:
	@$(call switch_remote,$(SSH),$(HTTPS),HTTPS)
	@git submodule foreach --recursive --quiet '$(call switch_remote,$(SSH),$(HTTPS),HTTPS)'
