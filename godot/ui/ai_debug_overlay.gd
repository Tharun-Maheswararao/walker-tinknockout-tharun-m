extends CanvasLayer
## A9 debug view of Rivet's utility AI (CHANGE-BRIEF.md §4; plan D1). Written by Claude.
## F2 (`debug_ai`, game/controls.gd) shows or hides it; main.gd does the toggle,
## next to F1's hitboxes. Hidden by default.
##
## READ-ONLY: it reads the brain's telemetry (scores, choice, ties_broken, pop_cd,
## cooldown, retreating) and draws it. It never calls the brain, never writes a
## brain field, a Fighter field or an intent. With it on, a fight plays out exactly
## as with it off (test_a9_utility_rules.gd, B2).
##
## Each row: action, a bar for its score, the score. The chosen action is drawn in
## gold; actions within the brain's TIE of the best score are marked "~", because
## among those the seeded RNG picked.

var brain          # the real brain (main.gd sets it once; tests may wrap main.brain, not this)
var pane := Node2D.new()
var font: Font = ThemeDB.fallback_font

const ORIGIN := Vector2(246, 40)
const ROW := 11.0
const BAR_W := 70.0

func _ready() -> void:
	layer = 11            # above the HUD (ui/hud.gd uses 10)
	visible = false
	add_child(pane)
	pane.draw.connect(_draw_scores)

func _process(_dt: float) -> void:
	if visible:
		pane.queue_redraw()

func _draw_scores() -> void:
	if brain == null:
		return
	var scores: Dictionary = brain.scores
	var actions: Array = brain.ACTIONS
	if scores.is_empty():
		return
	var choice: String = brain.choice
	var best := 0.0
	for a in actions:
		best = maxf(best, scores.get(a, 0.0))
	var h := 18.0 + ROW * actions.size() + 26.0
	pane.draw_rect(Rect2(ORIGIN, Vector2(148, h)), Color(0.04, 0.04, 0.06, 0.82))
	var y := ORIGIN.y + 12.0
	pane.draw_string(font, Vector2(ORIGIN.x + 6, y), "RIVET AI   choice: " + choice.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#ffd27a"))
	y += 6.0
	for a in actions:
		var v: float = scores.get(a, 0.0)
		var chosen: bool = a == choice
		var near: bool = best >= brain.IDLE_FLOOR and v >= best - brain.TIE and not chosen
		var col := Color("#E8C35A") if chosen else Color(0.75, 0.75, 0.8)
		y += ROW
		pane.draw_string(font, Vector2(ORIGIN.x + 6, y), ("~" if near else " ") + a, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col)
		pane.draw_rect(Rect2(ORIGIN.x + 52, y - 7, BAR_W, 6), Color(0.2, 0.2, 0.24))
		pane.draw_rect(Rect2(ORIGIN.x + 52, y - 7, BAR_W * clampf(v, 0.0, 1.0), 6), col)
		pane.draw_string(font, Vector2(ORIGIN.x + 126, y), "%.2f" % v, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, col)
	y += ROW + 2.0
	pane.draw_string(font, Vector2(ORIGIN.x + 6, y), "ties %d   pop_cd %.1f   atk %.2f" % [brain.ties_broken, maxf(brain.pop_cd, 0.0), maxf(brain.cooldown, 0.0)],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.7))
	y += ROW
	pane.draw_string(font, Vector2(ORIGIN.x + 6, y), "retreating until wind 90" if brain.retreating else "", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#ff8a6a"))
