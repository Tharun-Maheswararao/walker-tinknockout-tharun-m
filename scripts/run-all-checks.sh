#!/usr/bin/env bash
# scripts/run-all-checks.sh [summary-file]
# Runs every documented check through scripts/run-test.sh (the handout's wrapper,
# unchanged) and prints one line per run: test, time mode, exit code, number of
# ERROR lines in the log, and the test's own count line.
#
# Every run uses a scratch HOME, so user:// (and Godot's own logs) go to
# ../scratch-home instead of the player's real save folder (CHANGE-BRIEF.md §3,
# backstop; verified on macOS 2026-12-17). The save code's own rule (no saving
# under --script unless a test sets a path) is the primary protection.
#
# Teaching projects: every check must PASS (exit 0) on teach/solution and FAIL on
# an assertion (exit non-zero, no SCRIPT ERROR) on teach/starter.
# Written by Claude for A10.
set -u
cd "$(dirname "$0")/.."
scratch="$(cd .. && pwd)/scratch-home"
mkdir -p "$scratch"
out="${1:-/dev/stdout}"
: > /dev/null
bad=0

count_line() {  # the test's own result line, from its log
	grep -E "checks?, [0-9]+ failed|RESULT:|done, [0-9]+ setup problems|PASS|FAIL" "$1" | tail -1
}

run() {  # run <project> <test> <fps> [timeout] [expect: pass|fail]
	local project="$1" test="$2" fps="$3" to="${4:-120}" expect="${5:-pass}"
	local home="$scratch"; [ "${REAL_HOME_RUN:-0}" = 1 ] && home="$HOME"
	GODOT_PROJECT="$project" HOME="$home" ./scripts/run-test.sh "$test" "$fps" "$to" > /dev/null 2>&1
	local code=$?
	local tag; [ "$fps" = realtime ] && tag=realtime || tag="${fps}fps"
	local log="logs/$(basename "$project")_$(basename "$test" .gd)_${tag}.log"
	local errs; errs=$(grep -c "ERROR" "$log" 2>/dev/null || true)
	local script_errs; script_errs=$(grep -cE "SCRIPT ERROR|SHADER ERROR|Failed loading resource" "$log" 2>/dev/null || true)
	local errtxt; errtxt=$(grep -E "^ERROR:" "$log" 2>/dev/null | sed -E 's/^ERROR: //; s/[0-9]+ resources/N resources/' | sort -u | paste -sd ';' - || true)
	local verdict=ok
	if [ "$expect" = pass ] && [ "$code" -ne 0 ]; then verdict=UNEXPECTED; fi
	if [ "$expect" = fail ] && { [ "$code" -eq 0 ] || [ "$script_errs" -ne 0 ]; }; then verdict=UNEXPECTED; fi
	[ "$verdict" = ok ] || bad=$((bad + 1))
	local h=""; [ "${REAL_HOME_RUN:-0}" = 1 ] && h=" (real HOME)"
	printf '%s %s %s%s | expect %s | exit %d | ERROR lines %s | %s | %s\n' \
		"$project" "$test" "$fps" "$h" "$expect" "$code" "$errs" "$(count_line "$log")" "$verdict" >> "$out"
	[ -n "$errtxt" ] && printf '    ERROR text: %s\n' "$errtxt" >> "$out"
	return 0
}

{
	echo "# run-all-checks $(date '+%Y-%m-%d %H:%M') rev $(git rev-parse --short HEAD)$(git diff --quiet HEAD -- godot teach || echo '+uncommitted') | $(godot --version) | $(sw_vers -productName 2>/dev/null) $(sw_vers -productVersion 2>/dev/null)"
} >> "$out"

# --- the game (A2-A9)
run godot test_slice.gd 60
run godot check_props3d.gd 60
run godot test_rewind_tint.gd 30
run godot test_rewind_tint.gd 60
run godot test_rewind_tint.gd 144
run godot test_materials.gd 60
run godot test_impact_effect_config.gd 60
run godot test_impact_effect_state.gd 60
run godot test_wind_steam_config.gd 60
run godot test_wind_steam_state.gd 60
run godot test_a7_pins.gd 60
run godot test_a7_pins.gd 30
run godot test_a7_structure.gd 60
run godot test_a7_structure.gd 30
run godot test_a7_edges.gd 60
run godot test_jab_action_readback.gd 60
run godot test_wind_key_cycle_readback.gd 60
run godot test_rivet_legacy_pin.gd 60
run godot test_a9_utility_rules.gd 60
# --- A10 additions (each listed once it exists)
# test_save_isolation also runs once with the real HOME: it must leave the real save alone
[ -f godot/tests/test_save_isolation.gd ] && REAL_HOME_RUN=1 run godot test_save_isolation.gd 60
for t in test_a10_round_rules.gd test_save_store.gd test_save_isolation.gd test_menus.gd test_prop_room.gd test_frame_overlay.gd; do
	[ -f "godot/tests/$t" ] && run godot "$t" 60
done
# --- benchmarks (no pass/fail; exit = setup problems)
run godot cost_effects.gd 60 300
run godot cost_ai.gd 60 300
# --- A9 teaching projects
for t in test_ex1_considerations.gd test_ex2_selection.gd test_ex3_debug_boundary.gd; do
	run teach/solution "$t" 60 120 pass
	run teach/starter "$t" 60 120 fail
done

# CHANGE-BRIEF.md §8 predicted failure 2: did any suite write a save through game code?
stray=$(find "$scratch/Library/Application Support/Godot/app_userdata/walker-tinknockout" -name 'tin_knockout_save.json*' 2>/dev/null)
if [ -n "$stray" ]; then
	echo "save files written by the suites under the scratch HOME: $stray | UNEXPECTED" >> "$out"; bad=$((bad + 1))
else
	echo "save files written by the suites under the scratch HOME: none | ok" >> "$out"
fi
echo "unexpected results: $bad" >> "$out"
exit $bad
