#!/bin/bash
# The takes still owed after the 2026-12-18 interruptions (input from someone using this Mac reached the full-screen,
# always-on-top capture window: a click or key that ended a pause, CapsLock events, and a quit from outside the
# driver). Order: the export (reads the scratch save, 14.83), restart, save_corrupt, then main2 + relaunch2.
# Each take's driver fails it on any foreign key or click (modifier-only keys and mouse motion are logged and
# counted). Stops at the first take that does not PASS.
run() {
T=$(cd "$(dirname "$0")" && pwd)
C="$T/../evidence/runs/capture"
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
U="$SH/Library/Application Support/Godot/app_userdata/walker-tinknockout"
passed() { grep -q "FILM [a-z_]*: PASS" "$C/$1/capture-log.txt" && return 0
  echo "STOP: $1 did not PASS"
  # never leave the scratch save moved aside (main2 stopped before its win)
  [ -f "$U/tin_knockout_save.json" ] || mv "$SH/kept/after-main/tin_knockout_save.json" "$U/" 2>/dev/null
  exit 1; }
set -e
[ -f "$U/tin_knockout_save.json" ] || { echo "STOP: no scratch save for the export take"; exit 1; }
"$T/capture_export.sh" 240 && "$T/encode.sh" export
"$T/capture.sh" restart restart && passed restart && "$T/encode.sh" restart
f=$SH/savecases/corrupt/tin_knockout_save.json; b=$(shasum -a 256 "$f")
mv "$C/save_corrupt" "$C/save_corrupt-first-take"; mv "$T/../capture/save_corrupt-4k60.mp4" "$T/../capture/save_corrupt-first-take.mp4"
"$T/capture.sh" save_corrupt title_only --save-path="$f" && passed save_corrupt && "$T/encode.sh" save_corrupt
{ echo "save file before: $b"; echo "save file after:  $(shasum -a 256 "$f")"; ls -la "$(dirname "$f")"; } > "$C/save_corrupt/savecase-file.txt"
mkdir -p "$SH/kept/after-main"; mv "$U/tin_knockout_save.json" "$SH/kept/after-main/"
"$T/capture.sh" main2 main --film_open_pops=1 --film_push_to=0 --film_reach=64 --film_f3_on=300 --film_f3_off=760 \
  --film_pause_at=450 --film_f2_off=440 && passed main2 && "$T/encode.sh" main2
"$T/capture.sh" relaunch2 relaunch && passed relaunch2 && "$T/encode.sh" relaunch2
cmp "$U/tin_knockout_save.json" "$SH/kept/after-main/tin_knockout_save.json" && echo "main2's save is byte-identical to main's"
echo "FINAL DONE"
}
run "$@"; exit $?
