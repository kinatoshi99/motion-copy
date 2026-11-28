#!/usr/bin/env bash
# usage: range.sh <workdir> <startFrame(1-based)> [count=24]  -> range_<start>.png (numbered tiles)
set -euo pipefail
d="$1"; s="$2"; c="${3:-24}"; cols=6; rows=$(( (c+cols-1)/cols ))
ffmpeg -v error -y -start_number "$s" -i "$d/frames/%03d.png" \
  -vf "scale=360:-1,drawtext=text='%{eif\:n+$s\:d}':x=4:y=4:fontsize=22:fontcolor=red,tile=${cols}x${rows}" \
  -frames:v 1 "$d/range_$s.png"
echo "$d/range_$s.png"
