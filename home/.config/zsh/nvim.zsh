#!/bin/zsh

# refuse to start nvim or lazygit inside an nvim :terminal; nvim exports its
# pid in AK_NVIM_TERMINAL_PID_453C94DE2539 (nvim config: init.lua). Only an
# ancestor pid counts, so a leaked copy (e.g. a tmux server started from that
# terminal) blocks nothing. `command nvim` / `command lazygit` force.
# Plain bash syntax: shellcheck and shfmt lint this file as bash.
_in_nvim_terminal() {
	local nvim_pid=${AK_NVIM_TERMINAL_PID_453C94DE2539-} pid=$PPID
	[[ -n $nvim_pid && $nvim_pid != *[^0-9]* ]] || return 1
	while ((pid > 1)); do
		((pid == nvim_pid)) && return 0
		pid=$(ps -o ppid= -p "$pid" 2>/dev/null)
		pid=${pid// /}
	done
	return 1
}

nvim() {
	local arg
	for arg; do
		case $arg in
		# headless and --remote clients open no UI, let them through
		--headless | --embed | --server | --remote*)
			command nvim "$@"
			return
			;;
		esac
	done
	if _in_nvim_terminal; then
		print -u2 "nvim: already inside an nvim terminal, not nesting (force: command nvim)"
		return 1
	fi
	command nvim "$@"
}

lazygit() {
	if _in_nvim_terminal; then
		print -u2 "lazygit: inside an nvim terminal, use <leader>gg (force: command lazygit)"
		return 1
	fi
	command lazygit "$@"
}
