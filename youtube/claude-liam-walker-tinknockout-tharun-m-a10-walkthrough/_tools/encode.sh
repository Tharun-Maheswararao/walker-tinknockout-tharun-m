#!/bin/bash
# Encode a Movie Maker PNG+WAV take to H.264 (CRF 14, slow, yuv420p, 60 fps) + AAC 192k,
# then decode it back and check the frame count against the PNG count (film tool).
REEL=/Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m/youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough
FR=/private/tmp/claude-501/s/459297457493/scratchpad/frames
take=$1; out=$REEL/capture/$take-4k60.mp4; L=$REEL/evidence/runs/capture/$take
n=$(ls $FR/$take | grep -c '\.png$')
first=$(ls $FR/$take | grep '\.png$' | head -1 | sed -E 's/frame0*([0-9]+)\.png/\1/'); first=${first:-0}
ffmpeg -y -v error -framerate 60 -start_number $first -i $FR/$take/frame%08d.png -i $FR/$take/frame.wav \
  -c:v libx264 -crf 14 -preset slow -pix_fmt yuv420p -r 60 -c:a aac -b:a 192k $out 2>$L/encode-err.txt
dec=$(ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames,width,height -of csv=p=0 $out)
wavd=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $FR/$take/frame.wav)
sha=$(shasum -a 256 $out | cut -d' ' -f1)
{ echo "take $take"; echo "png frames $n (first index $first)"; echo "decoded (width,height,frames) $dec"; echo "wav duration $wavd"; echo "mp4 $out"; echo "sha256 $sha"; echo "bytes $(stat -f %z $out)"; } | tee $L/encode.txt
