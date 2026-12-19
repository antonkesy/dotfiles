#!/bin/bash

# check for arguments
if [ $# -eq 0 ]; then
	echo "Download YouTube Music Song: $0 <youtube-video-link>"
	exit 1
fi
youtube_link="$1"

# download single song
yt-dlp \
	--format bestaudio \
	--extract-audio \
	--audio-format mp3 \
	--audio-quality 160K \
	--output "%(title)s.%(ext)s" \
	--no-playlist \
	--restrict-filenames \
	"${youtube_link}"
