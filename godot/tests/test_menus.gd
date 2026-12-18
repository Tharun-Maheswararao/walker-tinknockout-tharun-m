extends SceneTree
## A10 Run 3: the front door by keyboard alone (CHANGE-BRIEF.md §4, §8 failure 1).
## Written by Claude.
##   ./scripts/run-test.sh test_menus.gd 60
## Drives the game ONLY with real key events (Input.parse_input_event): Up/Down,
## Enter, Esc, Left. Reads only (brief §2): the focus owner, each button's
## accessibility_name, round_state, paused, menu visibility, Bolt's x.
## Rivet gets a stand-in brain that does nothing, so only the menus act.
## Groups: F focus and names, T title menu, P pause menu, K KO screen.
## Exit code = number of failed checks.

var checks := 0
var failures := 0
var groups := {}
var main
var quit_calls := 0

func ok(cond: bool, msg: String, group: String) -> void:
	checks += 1
	if not groups.has(group):
		groups[group] = [0, 0]
	groups[group][0 if cond else 1] += 1
	print(("  PASS  " if cond else "  FAIL  ") + msg)
	if not cond:
		failures += 1

func _on_quit() -> void:
	quit_calls += 1

class Still:
	var me
	var pop_cd := 0.0
	func think(_dt): me.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}

func key(code: int, down: bool) -> void:
	var k := InputEventKey.new()
	k.keycode = code as Key
	k.physical_keycode = code as Key
	k.pressed = down
	Input.parse_input_event(k)

## One key press and release, then two frames for deferred focus calls.
func tap(code: int) -> void:
	key(code, true)
	await physics_frame
	key(code, false)
	await physics_frame
	await process_frame

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func focus() -> String:
	return main.menus.focused()

func until_state(s: int, limit := 400) -> void:
	var f := 0
	while main.round_state != s and f < limit:
		await physics_frame
		f += 1

func _initialize() -> void:
	print("test_menus: start, play, pause and quit by keyboard alone")
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	main.quit_hook = _on_quit     # a method, not a lambda: a lambda's `quit_calls += 1` did not reach this member (Run 3)
	await process_frame
	main.brain = Still.new()
	main.brain.me = main.rivet
	await frames(2)
	await title_menu()
	await pause_menu()
	await restart_and_title()
	await ko_screen()
	await quit_from_title()
	for g in groups:
		print("  group %-2s %d passed, %d failed" % [g, groups[g][0], groups[g][1]])
	print("\n%d checks, %d failed" % [checks, failures])
	quit(failures)

func title_menu() -> void:
	print("\nT title menu")
	var tm = main.menus.title_menu
	ok(main.round_state == main.R.TITLE and tm.visible, "T at launch the title menu is visible", "T")
	ok(focus() == "StartButton", "F focus is on Start fight when the scene starts, set in code: '%s'" % focus(), "F")
	for n in ["StartButton", "PropRoomButton", "QuitButton", "ResumeButton", "RestartButton", "TitleButton"]:
		var b: Button = main.menus.buttons[n]
		ok(b.accessibility_name != "" and b.accessibility_name == b.text, "F %s carries accessibility_name '%s'" % [n, b.accessibility_name], "F")
	await tap(KEY_DOWN)
	ok(focus() == "PropRoomButton", "T Down moves focus to Prop room: '%s'" % focus(), "T")
	await tap(KEY_DOWN)
	ok(focus() == "QuitButton", "T Down again: Quit: '%s'" % focus(), "T")
	await tap(KEY_UP)
	await tap(KEY_UP)
	ok(focus() == "StartButton", "T Up twice: back on Start fight: '%s'" % focus(), "T")
	await tap(KEY_ENTER)
	ok(main.round_state == main.R.INTRO and not tm.visible, "T Enter on Start fight starts the round (INTRO) and hides the menu", "T")
	ok(focus() == "", "T focus is released when the menu hides: '%s'" % focus(), "T")

func pause_menu() -> void:
	print("\nP pause menu")
	await until_state(main.R.FIGHT)
	await tap(KEY_ESCAPE)
	var pm = main.menus.pause_menu
	ok(main.paused and pm.visible, "P Esc in FIGHT pauses and shows the pause menu", "P")
	ok(focus() == "ResumeButton", "P focus is on Resume: '%s'" % focus(), "P")
	var x0: float = main.bolt.position.x
	key(KEY_LEFT, true)
	await frames(10)
	key(KEY_LEFT, false)
	await frames(2)
	ok(main.bolt.position.x == x0, "P while paused, holding Left does not move Bolt (x %.1f)" % main.bolt.position.x, "P")
	await tap(KEY_DOWN)
	ok(focus() == "RestartButton", "P Down: Restart round: '%s'" % focus(), "P")
	await tap(KEY_DOWN)
	ok(focus() == "TitleButton", "P Down: Quit to title: '%s'" % focus(), "P")
	await tap(KEY_UP)
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	ok(not main.paused and not pm.visible and main.round_state == main.R.FIGHT, "P Enter on Resume: unpaused, menu hidden, still FIGHT", "P")
	ok(focus() == "", "P focus is released after Resume: '%s'" % focus(), "P")
	# predicted failure 1: a focused button would eat the arrow keys
	var x1: float = main.bolt.position.x
	key(KEY_LEFT, true)
	await frames(20)
	key(KEY_LEFT, false)
	await frames(2)
	ok(main.bolt.position.x < x1 - 10.0, "P after Resume, Left moves Bolt again: x %.1f -> %.1f" % [x1, main.bolt.position.x], "P")
	await tap(KEY_ESCAPE)
	await tap(KEY_ESCAPE)
	ok(not main.paused and not pm.visible and focus() == "", "P Esc twice: paused, then resumed by Esc; menu hidden, no focus", "P")

func restart_and_title() -> void:
	print("\nP restart round, quit to title")
	main.bolt.hp = 50.0     # SETUP: a visible change the restart must undo
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	ok(main.round_state == main.R.INTRO and not main.paused, "P Restart round: back to INTRO, unpaused", "P")
	ok(main.bolt.hp == 100.0 and main.bolt.position.x == 200.0 and main.rivet.position.x == 440.0,
		"P the restart reset the fighters: Bolt hp %.0f, x %.0f / %.0f" % [main.bolt.hp, main.bolt.position.x, main.rivet.position.x], "P")
	await until_state(main.R.FIGHT)
	ok(main.fight_ticks <= 2, "P the new round's fight clock starts again (%d ticks)" % main.fight_ticks, "P")
	await tap(KEY_ESCAPE)
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	ok(main.round_state == main.R.TITLE and main.menus.title_menu.visible and not main.paused, "P Quit to title: TITLE, title menu shown", "P")
	ok(focus() == "StartButton", "P focus is back on Start fight: '%s'" % focus(), "P")

func ko_screen() -> void:
	print("\nK KO screen")
	await tap(KEY_ENTER)
	await until_state(main.R.FIGHT)
	main.rivet.hp = 0.5          # SETUP: Bolt's next jab ends the round
	main.rivet.position.x = main.bolt.position.x + 44.0
	await tap(KEY_J)
	await until_state(main.R.KO)
	ok(main.round_state == main.R.KO and not main.menus.title_menu.visible and not main.menus.pause_menu.visible, "K KO reached; no menu over the KO screen", "K")
	await tap(KEY_ESCAPE)
	ok(main.round_state == main.R.TITLE and focus() == "StartButton", "K Esc on the KO screen goes to the title, focus on Start fight", "K")

func quit_from_title() -> void:
	print("\nT quit")
	await tap(KEY_DOWN)
	await tap(KEY_DOWN)
	await tap(KEY_ENTER)
	ok(quit_calls == 1, "T Enter on Quit asks main to quit (intercepted: %d call)" % quit_calls, "T")
