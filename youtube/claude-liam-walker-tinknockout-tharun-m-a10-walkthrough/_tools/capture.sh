#!/bin/bash
# Windowed Movie Maker capture of one take (film tool). Usage: capture.sh <take> <case> [driver args...]
# Game: the git-archive copy of 2c48f55 (window override + FilmDriver autoload only).
# Save: the game's own user:// file, moved into the scratch HOME by HOME=...; never the real one.
# The whole body is one function, read before it runs, so editing this file mid-capture cannot
# change what a running capture does (a 2026-12-17 edit mid-run clobbered main's capture-log.txt).
run() {
COPY=/private/tmp/claude-501/s/459297457493/scratchpad/copy-2c48f55
REEL=/Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m/youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
FR=/private/tmp/claude-501/s/459297457493/scratchpad/frames
local take=$1 case=$2; shift 2
L=$REEL/evidence/runs/capture/$take; rm -rf $L $FR/$take; mkdir -p $L $FR/$take
cp $REEL/_tools/film_a10_play.gd $COPY/godot/film_a10_play.gd
cp $COPY/godot/film_a10_play.gd $L/driver-used.gd; shasum -a 256 $L/driver-used.gd > $L/driver.sha256
U="$SH/Library/Application Support/Godot/app_userdata/walker-tinknockout"
{ echo "before $take: $(date -Iseconds)"; ls -la "$U"; [ -f "$U/tin_knockout_save.json" ] && { cat "$U/tin_knockout_save.json"; shasum -a 256 "$U/tin_knockout_save.json"; }; } > $L/save-before.txt 2>&1
HOME=$SH godot --path $COPY/godot --resolution 3840x2160 --disable-vsync --always-on-top \
  --write-movie $FR/$take/frame.png --fixed-fps 60 -- --film_case=$case --film_log=$L "$@" > $L/capture-log.txt 2>&1
echo "exit $?" | tee $L/exit.txt
{ echo "after $take: $(date -Iseconds)"; ls -la "$U"; [ -f "$U/tin_knockout_save.json" ] && { cat "$U/tin_knockout_save.json"; shasum -a 256 "$U/tin_knockout_save.json"; }; } > $L/save-after.txt 2>&1
ls $FR/$take | grep -c png | sed 's/^/png frames: /'
grep -E "FILM|Movie|movie|frames" $L/capture-log.txt | tail -8
}
run "$@"; exit $?
