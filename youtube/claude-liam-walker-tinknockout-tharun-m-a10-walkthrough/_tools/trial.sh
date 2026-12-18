#!/bin/bash
# Headless trial of one take (film tool). Usage: trial.sh <name> <case> [driver args...]
# Same driver and copy as the capture; saves to a trial file in the scratch HOME, never user://.
COPY=/private/tmp/claude-501/s/459297457493/scratchpad/copy-2c48f55
REEL=/Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m/youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
name=$1; case=$2; shift 2
T=$REEL/evidence/runs/trial/$name; rm -rf $T; mkdir -p $T
cp $REEL/_tools/film_a10_play.gd $COPY/godot/film_a10_play.gd
HOME=$SH timeout 200 godot --headless --fixed-fps 60 --path $COPY/godot -- --film_case=$case --film_log=$T --save-path=${TRIAL_SAVE:-$SH/trial-save.json} "$@" > $T/log.txt 2>&1
echo "exit $?" | tee $T/exit.txt
grep -E "FILM|EVENT|SCRIPT ERROR|^ERROR" $T/log.txt | grep -v "resources still in use" 
