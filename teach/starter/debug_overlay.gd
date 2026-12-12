extends CanvasLayer
## Exercise 3: a debug view of what the brain decided, toggled by the debug_ai
## action (F2 in Project Settings > Input Map). Hidden until toggled.
##
## READ-ONLY: it reads `source` (an object with last_action, scores and pop_cd,
## e.g. ScriptedBrainSnapshot) and shows text. It must never write to a fighter,
## to an intent, or to the brain: turning it on must not change the fight.

var source        # set by arena.gd; read, never written
var label: Label

func _ready() -> void:
	layer = 5
	visible = false
	label = Label.new()
	label.name = "Text"
	label.position = Vector2(8, 8)
	add_child(label)

## Provided: refresh the text every frame while visible, clear it while hidden.
func _process(_dt: float) -> void:
	label.text = format_debug_text(source) if visible and source != null else ""

# ---- Exercise 3: write these two ----------------------------------------------
# Until you write them, Godot's Debugger warns that `event` and `snapshot` are
# never used. The warnings go away once each function uses its parameter.

## Show or hide the overlay each time debug_ai is pressed.
func _unhandled_input(event: InputEvent) -> void:
	pass   # TODO (Exercise 3)

## The text to show: the chosen action, every score, and the pop cooldown.
## Read snapshot only. Return a String; change nothing.
func format_debug_text(snapshot) -> String:
	return ""   # TODO (Exercise 3)
