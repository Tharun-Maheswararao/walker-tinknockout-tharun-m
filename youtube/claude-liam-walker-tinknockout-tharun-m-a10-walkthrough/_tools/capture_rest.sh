#!/bin/bash
# The takes after main and relaunch, one after another, each encoded and checked before the next starts.
# Order matters only for the save: none of these takes can set a new best (restart has no Bolt win, Rivet
# wins in extras, the save cases point the game at other files, the export only launches), so the scratch
# save keeps 14.83 s for the export take, which reads it.
run() {
T=$(cd "$(dirname "$0")" && pwd)
REEL=$(dirname "$T")
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
set -e
"$T/capture.sh" restart restart && "$T/encode.sh" restart
"$T/capture.sh" extras extras && "$T/encode.sh" extras
for c in corrupt newer; do
  f=$SH/savecases/$c/tin_knockout_save.json
  b=$(shasum -a 256 "$f")
  "$T/capture.sh" save_$c title_only --save-path="$f" && "$T/encode.sh" save_$c
  { echo "save file before: $b"; echo "save file after:  $(shasum -a 256 "$f")"; ls -la "$(dirname "$f")"; } \
    > "$REEL/evidence/runs/capture/save_$c/savecase-file.txt"
done
"$T/capture_export.sh" 240 && "$T/encode.sh" export
echo "ALL TAKES DONE"
}
run "$@"; exit $?
