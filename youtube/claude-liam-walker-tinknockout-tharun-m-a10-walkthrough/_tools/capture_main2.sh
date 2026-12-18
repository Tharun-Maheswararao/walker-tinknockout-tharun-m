#!/bin/bash
# restart (again), then main2 + relaunch2: the main take again, with F2 pressed off at FIGHT tick 440 (after R6, before the pause),
# because in `main` the F2 panel covers the centre banners (EMPTY!, PAUSED, K.O.) and stays over the title.
# Same inputs otherwise; the headless trial's FIGHT rows match main's exactly (evidence/runs/trial/main2-f2off).
# The scratch save from `main` is moved aside first (kept, not deleted), so main2 launches to "No best yet"
# like main did; relaunch2 then reads what main2 wrote.
run() {
T=$(cd "$(dirname "$0")" && pwd)
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
U="$SH/Library/Application Support/Godot/app_userdata/walker-tinknockout"
set -e
# restart again first, now with the foreign-input guard (the first restart take was resumed by an unsent input)
"$T/capture.sh" restart restart && "$T/encode.sh" restart
mkdir -p "$SH/kept/after-main"
[ -f "$U/tin_knockout_save.json" ] && mv "$U/tin_knockout_save.json" "$SH/kept/after-main/"
"$T/capture.sh" main2 main --film_open_pops=1 --film_push_to=0 --film_reach=64 --film_f3_on=300 --film_f3_off=760 \
  --film_pause_at=450 --film_f2_off=440 && "$T/encode.sh" main2
"$T/capture.sh" relaunch2 relaunch && "$T/encode.sh" relaunch2
cmp "$U/tin_knockout_save.json" "$SH/kept/after-main/tin_knockout_save.json" && echo "main2's save is byte-identical to main's"
# the export (4K window override, reads the scratch save main2 wrote) and the two save files again: their
# first takes' Movie Maker summaries stopped counting when the window lost OS focus
mv "$T/../evidence/runs/capture/export" "$T/../evidence/runs/capture/export-1280x720-superseded"
mv "$T/../capture/export-4k60.mp4" "$T/../capture/export-1280x720-superseded.mp4"
"$T/capture_export.sh" 240 && "$T/encode.sh" export
for c in corrupt newer; do
  mv "$T/../evidence/runs/capture/save_$c" "$T/../evidence/runs/capture/save_$c-first-summary-short"
  mv "$T/../capture/save_$c-4k60.mp4" "$T/../capture/save_$c-first-summary-short.mp4"
  f=$SH/savecases/$c/tin_knockout_save.json
  b=$(shasum -a 256 "$f")
  "$T/capture.sh" save_$c title_only --save-path="$f" && "$T/encode.sh" save_$c
  { echo "save file before: $b"; echo "save file after:  $(shasum -a 256 "$f")"; ls -la "$(dirname "$f")"; } \
    > "$T/../evidence/runs/capture/save_$c/savecase-file.txt"
done
echo "REDO DONE"
}
run "$@"; exit $?
