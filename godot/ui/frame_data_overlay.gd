extends CanvasLayer
## A10 Run 5: frame-data overlay (pitch item 3, CHANGE-BRIEF.md §4). Written by Claude.
## F3 (`debug_frames`, game/controls.gd) shows or hides it; main does the toggle.
## Hidden by default.
##
## READ-ONLY: it reads each fighter's state, state_t, wind and hitstop and the attack
## table, and draws text. It never writes a fighter, the brain or an intent; with it
## on, a fight plays out exactly as with it off (test_frame_overlay.gd).
##
## Ticks: physics runs at 60 per game second. A phase boundary at b seconds falls on
## tick ceil(b * 60): an attack state starts its state_t at 0 and adds 1/60 per tick,
## so it leaves the phase on the first tick where state_t >= b. That gives the jab
## 5 / 6 / 10 and the cutlass 9 / 7 / 18 startup / active / recovery ticks that A7
## measured (evidence/a7/probes/probe_phase_ticks_60fps.txt).

var game
var pane := Node2D.new()
var font: Font = ThemeDB.fallback_font
const TPS := 60.0

func _ready() -> void:
	layer = 11
	visible = false
	add_child(pane)
	pane.draw.connect(_draw_rows)

func _process(_dt: float) -> void:
	if visible:
		pane.queue_redraw()

static func boundary_tick(seconds: float) -> int:
	return ceili(seconds * TPS - 1e-6)

## Phase name, ticks into the phase (1-based), and the phase's length in ticks, for
## an attack state; or ["", 0, 0] for any other state.
static func phase(f: Fighter) -> Array:
	if not Fighter.ATTACKS.has(f.state):
		return ["", 0, 0]
	var a: Dictionary = Fighter.ATTACKS[f.state]
	var t := roundi(f.state_t * TPS)
	var b1 := boundary_tick(a.startup)
	var b2 := boundary_tick(a.startup + a.active)
	var b3 := boundary_tick(a.startup + a.active + a.recovery)
	if t < b1:
		return ["startup", t + 1, b1]
	if t < b2:
		return ["active", t - b1 + 1, b2 - b1]
	return ["recovery", t - b2 + 1, b3 - b2]

## One text line per fighter (also what the overlay draws).
func line(f: Fighter, label: String) -> String:
	var s := "%-5s %-8s t%3d" % [label, Fighter.POSE[f.state], roundi(f.state_t * TPS)]
	var p := phase(f)
	if p[0] != "":
		s += "  %s %d/%d" % [p[0], p[1], p[2]]
	s += "  wind %3d" % roundi(f.wind)
	if f.hitstop > 0.0:
		s += "  hitstop %d" % ceili(f.hitstop * TPS - 1e-6)
	return s

func _draw_rows() -> void:
	if game == null or game.bolt == null:
		return
	pane.draw_rect(Rect2(8, 300, 300, 34), Color(0.04, 0.04, 0.06, 0.82))
	pane.draw_string(font, Vector2(14, 314), line(game.bolt, "BOLT"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#E8C35A"))
	pane.draw_string(font, Vector2(14, 327), line(game.rivet, "RIVET"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#D9A066"))
