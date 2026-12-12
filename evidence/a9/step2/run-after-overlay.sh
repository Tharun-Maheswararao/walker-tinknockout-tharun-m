#!/usr/bin/env bash
# Runs every documented test through the A9 wrapper and writes one summary line per run.
cd ~/Documents/csye7270/walker-tinknockout-tharun-m || exit 1
out=evidence/a9/step2/after_overlay; mkdir -p "$out"
sum="$out/SUMMARY.txt"
{ echo "# A9 after the 2.5 debug view (working tree, not committed), $(date '+%Y-%m-%d %H:%M'), rev $(git rev-parse --short HEAD), $(godot --version), wrapper scripts/run-test.sh (A9)"; } > "$sum"
runs=(
"test_slice.gd 60" "check_props3d.gd 60" "test_rewind_tint.gd 30" "test_rewind_tint.gd 60" "test_rewind_tint.gd 144"
"test_materials.gd 60" "test_impact_effect_config.gd 60" "test_impact_effect_state.gd 60" "test_wind_steam_config.gd 60"
"test_wind_steam_state.gd 60" "test_a7_pins.gd 60" "test_a7_pins.gd 30" "test_a7_structure.gd 60" "test_a7_structure.gd 30"
"test_a7_edges.gd 60" "test_jab_action_readback.gd 60" "test_wind_key_cycle_readback.gd 60" "cost_effects.gd 60 300")
for r in "${runs[@]}"; do
  set -- $r
  ./scripts/run-test.sh "$@" > /dev/null 2>&1; st=$?
  log="logs/godot_$(basename "$1" .gd)_${2}fps.log"
  cp "$log" "$out/"
  errs=$(grep -cE "SHADER ERROR|SCRIPT ERROR|Failed loading resource" "$log")
  last=$(grep -E "checks, [0-9]+ failed|RESULT:|setup problems|passed|PASS|FAIL" "$log" | tail -1)
  echo "$r | exit $st | error lines $errs | $last" | tee -a "$sum"
done
