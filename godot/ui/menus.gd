extends CanvasLayer
## A10 front door (CHANGE-BRIEF.md §4). Written by Claude, Run 3.
## Two keyboard menus made of real Button nodes, so each carries an accessible name
## (Button text drawn by the theme, plus accessibility_name; text drawn with
## draw_string, like the HUD's, has none):
##   TitleMenu  (round TITLE):  Start fight / Prop room / Quit
##   PauseMenu  (FIGHT, paused): Resume / Restart round / Quit to title
## Up/Down (or Tab) move focus, Enter/Space press. Focus is set IN CODE whenever a
## menu appears (grab_focus.call_deferred), and released whenever it hides, so the
## arrow keys go back to Bolt (brief §8, predicted failure 1).
## The menus only call main's methods; main owns round state and the pause flag.

signal start_pressed
signal prop_room_pressed
signal quit_pressed
signal resume_pressed
signal restart_pressed
signal title_pressed

var game
var title_menu := VBoxContainer.new()
var pause_menu := VBoxContainer.new()
var buttons := {}      # node name -> Button

const W := 170.0

func _ready() -> void:
	layer = 12        # above the HUD (10) and the AI overlay (11)
	_build(title_menu, "TitleMenu", Vector2(320 - W / 2, 176), [
		["StartButton", "Start fight", "Start a round against Rivet", start_pressed],
		["PropRoomButton", "Prop room", "Open the 3D prop room", prop_room_pressed],
		["QuitButton", "Quit", "Quit the game", quit_pressed],
	])
	_build(pause_menu, "PauseMenu", Vector2(320 - W / 2, 150), [
		["ResumeButton", "Resume", "Resume the fight", resume_pressed],
		["RestartButton", "Restart round", "Restart this round from the start", restart_pressed],
		["TitleButton", "Quit to title", "Leave the fight and go back to the title menu", title_pressed],
	])
	refresh()

func _build(box: VBoxContainer, box_name: String, pos: Vector2, rows: Array) -> void:
	box.name = box_name
	box.position = pos
	box.custom_minimum_size = Vector2(W, 0)
	box.add_theme_constant_override("separation", 4)
	box.visible = false
	add_child(box)
	for r in rows:
		var b := Button.new()
		b.name = r[0]
		b.text = r[1]
		b.accessibility_name = r[1]
		b.accessibility_description = r[2]
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Vector2(W, 20)
		b.add_theme_font_size_override("font_size", 12)
		var sig: Signal = r[3]
		b.pressed.connect(func(): sig.emit())
		box.add_child(b)
		buttons[r[0]] = b

## Shows the menu that fits main's state, focusing its first button; hides the
## other and releases focus. Main calls this whenever round state or pause changes.
func refresh(focus := "") -> void:
	var want_title: bool = game != null and game.round_state == game.R.TITLE and not game.in_prop_room
	var want_pause: bool = game != null and game.round_state == game.R.FIGHT and game.paused
	var changed := want_title != title_menu.visible or want_pause != pause_menu.visible
	title_menu.visible = want_title
	pause_menu.visible = want_pause
	if not changed and focus == "":
		return
	if want_title or want_pause:
		var first: String = focus if focus != "" else ("StartButton" if want_title else "ResumeButton")
		buttons[first].grab_focus.call_deferred()
	else:
		get_viewport().gui_release_focus()

## The focused button's node name, or "" (for tests and the film).
func focused() -> String:
	var f := get_viewport().gui_get_focus_owner()
	return String(f.name) if f != null else ""
