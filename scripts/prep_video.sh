#!/usr/bin/env bash
# 将手机竖屏/横屏口播原片预处理为 HyperFrames 友好的无旋转、密关键帧、统一响度素材
# 用法: ./prep_video.sh <input.mp4> <output.mp4>
set -euo pipefail
IN="$1"
OUT="$2"
ffmpeg -y -loglevel error -i "$IN" \
  -c:v libx264 -preset fast -crf 17 -pix_fmt yuv420p \
  -g 30 -keyint_min 30 -movflags +faststart \
  -af "loudnorm=I=-16:TP=-1.5:LRA=11" -c:a aac -b:a 192k -ar 48000 \
  "$OUT"
echo "Prepared: $OUT"
ffprobe -v error -show_entries format=duration:stream=codec_type,width,height,r_frame_rate -of compact "$OUT"
