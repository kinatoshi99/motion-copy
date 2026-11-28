#!/usr/bin/env bash
# usage: frames.sh <video> <workdir>  -> frames/NNN.png (all frames) + sheet.png (10fps contact sheet)
set -euo pipefail
v="$1"; out="$2"; mkdir -p "$out/frames"
ffmpeg -v error -y -i "$v" "$out/frames/%03d.png"
n=$(ls "$out/frames" | wc -l); dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$v")
tiles=$(python3 -c "import math;print(max(1,math.ceil(float('$dur')*10)))"); cols=8; rows=$(( (tiles+cols-1)/cols ))
ffmpeg -v error -y -i "$v" -vf "fps=10,scale=270:-1,drawtext=text='%{pts\:hms}':x=4:y=4:fontsize=16:fontcolor=red,tile=${cols}x${rows}" -frames:v 1 "$out/sheet.png"
echo "frames: $n  duration: ${dur}s  sheet: $out/sheet.png"
