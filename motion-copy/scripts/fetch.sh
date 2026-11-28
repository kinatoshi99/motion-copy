#!/usr/bin/env bash
# usage: fetch.sh <url> <workdir>  -> <workdir>/src.mp4
set -euo pipefail
url="$1"; out="$2"; mkdir -p "$out"
command -v yt-dlp >/dev/null || pip install -q yt-dlp
yt-dlp -q -f 'mp4/bestvideo+bestaudio/best' --merge-output-format mp4 -o "$out/src.%(ext)s" -- "$url"
ffprobe -v error -show_entries format=duration:stream=width,height,r_frame_rate -of compact "$out/src.mp4"
