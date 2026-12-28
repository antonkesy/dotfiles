#!/bin/zsh

alias yt-music-download='~/.config/zsh/scripts/youtube-download-music.sh'
alias yt-music-list-download='~/.config/zsh/scripts/youtube-download-music-playlist.sh'
alias yt-video-list-download='~/.config/zsh/scripts/youtube-download-video-playlist.sh'
alias replace='~/.config/zsh/scripts/replace.zsh'

# text from stdin, or a file, to the home server's pastebin; prints the link
paste-lab() {
	local field='content=<-'
	[ $# -eq 0 ] || field="file=@$1"
	curl -sS -F "$field" -o /dev/null -w '%{redirect_url}\n' https://paste.antonkesy.de/upload
}
