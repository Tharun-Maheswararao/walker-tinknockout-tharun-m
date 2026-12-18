#!/bin/zsh
# Encode one Movie Maker take (PNG frames + WAV) into REEL/capture/<take>-4k60.mp4 and record its facts.
# Usage: encode_take.sh <take>   (frames in $CAP/<take>/, log in $CAP/<take>.log)
set -e
REEL=${0:A:h:h}
CAP=/private/tmp/claude-501/s/852967766329/scratchpad/film2/cap
t=$1
mkdir -p $REEL/capture $REEL/evidence/capture
n=$(ls $CAP/$t | grep -c '\.png$')
ffmpeg -v error -y -framerate 60 -i $CAP/$t/frame%08d.png -i $CAP/$t/frame.wav \
  -c:v libx264 -preset medium -crf 14 -pix_fmt yuv420p -r 60 -c:a aac -b:a 192k -shortest $REEL/capture/$t-4k60.mp4
d=$(ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames,width,height,r_frame_rate -of compact=p=0 $REEL/capture/$t-4k60.mp4)
echo "$t pngs=$n decoded: $d"
cp $CAP/$t.log $REEL/evidence/capture/$t-capture-log.txt
