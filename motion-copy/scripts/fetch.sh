#!/usr/bin/env bash
# usage: fetch.sh <url> <workdir> [extra yt-dlp args]  -> <workdir>/src.mp4  (YouTube, TikTok, X, or any site yt-dlp supports)
# e.g. YouTube asks "Sign in to confirm you're not a bot": fetch.sh <url> <dir> --cookies-from-browser chrome
set -euo pipefail
url="$1"; out="$2"; mkdir -p "$out"
# yt-dlp[default] adds yt-dlp-ejs (YouTube's JS challenges); curl-cffi lets TikTok requests look like a browser.
# An old yt-dlp (no --js-runtimes) gets most YouTube formats refused, so upgrade that too.
if ! yt-dlp --help 2>/dev/null | grep -- --js-runtimes >/dev/null; then  # not grep -q: it can SIGPIPE yt-dlp under pipefail
  python3 -m pip install -q -U "yt-dlp[default,curl-cffi]" \
    || { echo "fetch.sh: could not install yt-dlp; see https://github.com/yt-dlp/yt-dlp#installation" >&2; exit 1; }
fi
# YouTube needs a JS runtime: yt-dlp only enables deno by default, so name whichever one is installed.
js=(); for r in deno node bun; do command -v "$r" >/dev/null && { js=(--js-runtimes "$r"); break; }; done
[ ${#js[@]} -gt 0 ] || echo "fetch.sh: no deno/node/bun found; YouTube may offer few or no formats" >&2
# Highest resolution up to 1080p (frames are what get analysed), H.264 when there is a choice, always end as mp4.
# bv* also weighs combined formats (TikTok has H.264 combined beside H.265 video-only); YouTube's combined
# format 18 is skipped because it often answers 403 from cloud IPs.
yt-dlp -q --no-playlist ${js[@]+"${js[@]}"} -S 'res:1080,vcodec:h264,acodec:m4a' -f 'bv*[format_id!=18]+ba/b' \
  --merge-output-format mp4 --remux-video mp4 -o "$out/src.%(ext)s" "${@:3}" -- "$url"
ffprobe -v error -select_streams v:0 -show_entries format=duration:stream=width,height,r_frame_rate -of compact "$out/src.mp4"
