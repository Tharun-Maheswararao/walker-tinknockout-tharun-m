#!/bin/bash
# Movie Maker capture of the EXPORTED macOS app, launch only: no input of any kind, quits after N frames.
# App: build/macos/TinKnockout.zip (sha256 f60de182..., recorded for source 2c48f55), extracted with ditto
# into the scratchpad (byte-identical to build/macos/unzipped). Save: the scratch HOME, never the real one.
# 4K: the exported app ignores --resolution beyond the screen (the first export take recorded 1280x720), so this
# runs a copy of the app with one added file, Contents/MacOS/override.cfg, holding the same 3840x2160 window
# override the editor copy uses. The binary and the .pck are unchanged (hashes in command.txt).
run() {
REEL=/Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m/youtube/claude-liam-walker-tinknockout-tharun-m-a10-walkthrough
REPO=/Users/tharunmaheswararao/Documents/csye7270/walker-tinknockout-tharun-m
SH=/Users/tharunmaheswararao/Documents/csye7270/scratch-home-film1
FR=/private/tmp/claude-501/s/459297457493/scratchpad/frames
PRISTINE=/private/tmp/claude-501/s/459297457493/scratchpad/export-f60de182/walker-tinknockout.app
APP=/private/tmp/claude-501/s/459297457493/scratchpad/export-override/walker-tinknockout.app
local take=export n=${1:-300}
L=$REEL/evidence/runs/capture/$take; rm -rf $L $FR/$take; mkdir -p $L $FR/$take
U="$SH/Library/Application Support/Godot/app_userdata/walker-tinknockout"
local cmd=(env HOME=$SH "$APP/Contents/MacOS/walker-tinknockout" --resolution 3840x2160 --disable-vsync --always-on-top
  --write-movie $FR/$take/frame.png --fixed-fps 60 --quit-after $n)
{ echo "zip: $(shasum -a 256 $REPO/build/macos/TinKnockout.zip)"
  echo "binary (pristine): $(shasum -a 256 "$PRISTINE/Contents/MacOS/walker-tinknockout")"
  echo "binary (run):      $(shasum -a 256 "$APP/Contents/MacOS/walker-tinknockout")"
  echo "pck (pristine): $(shasum -a 256 "$PRISTINE/Contents/Resources/"*.pck)"
  echo "pck (run):      $(shasum -a 256 "$APP/Contents/Resources/"*.pck)"
  echo "diff -rq pristine run (the only difference must be override.cfg):"; diff -rq "$PRISTINE" "$APP"
  echo "override.cfg:"; cat "$APP/Contents/MacOS/override.cfg"
  echo "command (no input is sent; no driver; the exported binary and pack, plus override.cfg above):"; printf '%q ' "${cmd[@]}"; echo; } > $L/command.txt
{ echo "before $take: $(date -Iseconds)"; ls -la "$U"; [ -f "$U/tin_knockout_save.json" ] && { cat "$U/tin_knockout_save.json"; shasum -a 256 "$U/tin_knockout_save.json"; }; } > $L/save-before.txt 2>&1
"${cmd[@]}" > $L/capture-log.txt 2>&1
echo "exit $?" | tee $L/exit.txt
{ echo "after $take: $(date -Iseconds)"; ls -la "$U"; [ -f "$U/tin_knockout_save.json" ] && { cat "$U/tin_knockout_save.json"; shasum -a 256 "$U/tin_knockout_save.json"; }; } > $L/save-after.txt 2>&1
ls $FR/$take | grep -c png | sed 's/^/png frames: /'
grep -iE "movie|frames|error" $L/capture-log.txt | tail -8
}
run "$@"; exit $?
