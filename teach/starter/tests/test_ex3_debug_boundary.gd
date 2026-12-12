extends "res://tests/check.gd"
## Exercise 3 (LO3): a debug view toggled by debug_ai (F2) that only reads.
## Presses F2 through Input.parse_input_event during the real loop, reads the
## overlay, and replays the same 120 ticks without F2 to prove the view changed
## nothing. The brain is a ScriptedBrainSnapshot, so this check does not depend on
## Exercises 1 and 2.

func _initialize() -> void:
	call_deferred("run")

func end_state(a) -> Array:
	var out := []
	for f in [a.agent_fighter, a.foe]:
		out.append_array([snappedf(f.position.x, 0.001), snappedf(f.hp, 0.001), snappedf(f.wind, 0.001)])
	return out

func run() -> void:
	print("Exercise 3: toggleable read-only debug overlay (debug_overlay.gd)\n")
	var a = open("res://scenes/ex3_debug.tscn")
	var ov = a.overlay
	tap(a, 10, KEY_F2)
	tap(a, 50, KEY_F2)
	await run_ticks(a, 5)
	ok(not ov.visible and ov.label.text == "",
		"EX3: before F2 the overlay is hidden and its text is empty",
		"EX3: expected the overlay hidden with empty text before F2 is pressed, got visible=%s text='%s' — start hidden (visible = false in _ready())" % [ov.visible, ov.label.text.left(40)])

	await run_ticks(a, 30)
	var shown: bool = ov.visible
	var text: String = ov.label.text
	var snap = a.agent.scripted
	ok(ov.visible,
		"EX3: after F2 (debug_ai) the overlay is visible",
		"EX3: expected the overlay to be visible after pressing F2 (debug_ai), got hidden — in DebugOverlay._unhandled_input(), flip visible when event.is_action_pressed(\"debug_ai\") (Exercise 3).")
	var missing := []
	if not text.contains(snap.last_action):
		missing.append("the action '%s'" % snap.last_action)
	for k in snap.scores:
		if not text.contains(k):
			missing.append("the score '%s'" % k)
	ok(text != "" and missing.is_empty(),
		"EX3: the debug text shows the action '%s' and all %d scores" % [snap.last_action, snap.scores.size()],
		("EX3: debug text stayed empty after toggling debug view on — implement read-only formatting in DebugOverlay.format_debug_text() (Exercise 3)." if text == ""
			else "EX3: the debug text is missing %s — list the chosen action and every score in DebugOverlay.format_debug_text() (Exercise 3)." % ", ".join(missing)))

	await run_ticks(a, 60)
	ok(shown and not ov.visible and ov.label.text == "",
		"EX3: a second F2 hides the overlay again",
		("EX3: expected a second F2 to hide the overlay, got visible=%s — toggle (visible = not visible), do not only show it" % ov.visible) if shown
			else "EX3: cannot test hiding yet: the first F2 never showed the overlay — fix the toggle first (see above)")
	await run_ticks(a, 120)
	var with_toggle := end_state(a)
	await close(a)

	var b = open("res://scenes/ex3_debug.tscn")
	await run_ticks(b, 120)
	var without := end_state(b)
	await close(b)
	ok(with_toggle == without,
		"EX3: the same 120 ticks end identically with and without the overlay (positions, hp, wind of both fighters)",
		"EX3: toggling the overlay changed the fight: with %s vs without %s (x, hp, wind per fighter) — the overlay must only read the snapshot, never write a fighter or the brain" % [with_toggle, without])
	finish("test_ex3_debug_boundary")
