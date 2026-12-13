#!/bin/bash
# $1 = hold spec, $2 = tag
S=/private/tmp/claude-501/s/387308026315/scratchpad/film
L=$S/tieprobe/B_$2.log
cd $S/src-1561260/godot
godot --headless --path . --fixed-fps 60 --script res://film_a9_play.gd -- --scenario=low_wind_retreat --film_case=natural_tie --film_ticks=1000 --film_hold=$1 > $L 2>&1
t=$(grep -m1 -oE 'first tie F -?[0-9]+' $L | awk '{print $4}')
best=$(grep '^F ' $L | awk '$2>=650' | grep -E 'choice (jab|cutlass) ' | grep -oE 'jab=0\.60 cutlass=0\.[0-9]+' | sort -t= -k3 -r | head -1)
echo "$2 hold=$1 tie=$t best_slot=[$best]"
