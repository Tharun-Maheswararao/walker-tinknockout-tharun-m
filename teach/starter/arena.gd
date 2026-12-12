extends Node2D
## One greybox fight: the agent (utility AI) against the foe (you, or a check's
## key presses). Each scene in scenes/ is this arena with its own start values.
## Controls for the foe: A/D move, J jab, K cutlass, I block, S rewind. F2: debug view.
##
## Each physics tick, in order: read the foe's keys, let the agent think, step both
## fighters, keep them apart. The fight stops at a KO.
## You do not need to change this file for the exercises.

const FIGHTER := preload("res://fighter.gd")
const AGENT := preload("res://agent.gd")
const OVERLAY := preload("res://debug_overlay.gd")
const FLOOR_Y := 292.0
const MIN_GAP := 44.0

@export var agent_x := 440.0
@export var agent_wind := 100.0
@export var agent_hp := 100.0
@export var foe_x := 200.0
@export var foe_hp := 100.0
@export var foe_wind := 100.0
@export_enum("scorer", "table", "scripted") var brain_mode := "scorer"
@export var table_name := ""
@export var rng_seed := 4242
@export var foe_player := true

var agent_fighter: Node2D
var foe: Node2D
var agent
var overlay
var tick := -1        # the number of the tick being run; -1 before the first
var over := false

func _ready() -> void:
	foe = _fighter("Foe", foe_x, foe_hp, foe_wind, Color(0.85, 0.75, 0.35))
	agent_fighter = _fighter("Agent", agent_x, agent_hp, agent_wind, Color(0.7, 0.45, 0.3))
	foe.foe = agent_fighter
	agent_fighter.foe = foe
	foe.facing = foe.toward_foe()
	agent_fighter.facing = agent_fighter.toward_foe()
	agent_fighter.label_y = -126.0
	agent = AGENT.new()
	agent.me = agent_fighter
	agent.foe = foe
	agent.mode = brain_mode
	agent.table_name = table_name
	agent.rng.seed = rng_seed
	overlay = OVERLAY.new()
	overlay.name = "DebugOverlay"
	overlay.source = agent.scripted if brain_mode == "scripted" else agent
	add_child(overlay)

func _fighter(n: String, x: float, hp: float, wind: float, c: Color) -> Node2D:
	var f := FIGHTER.new()
	f.name = n
	f.position = Vector2(x, FLOOR_Y)
	f.hp = hp
	f.wind = wind
	f.color = c
	add_child(f)
	return f

func _physics_process(dt: float) -> void:
	if over:
		return
	tick += 1
	if foe_player:
		foe.intent = {
			"move": int(Input.get_axis("move_left", "move_right")),
			"jab": Input.is_action_just_pressed("jab"),
			"cutlass": Input.is_action_just_pressed("cutlass"),
			"pop": false,
			"block": Input.is_action_pressed("block"),
			"rewind": Input.is_action_pressed("rewind"),
		}
	agent.think(tick, dt)
	foe.step(dt)
	agent_fighter.step(dt)
	var d := agent_fighter.position.x - foe.position.x
	if absf(d) < MIN_GAP:
		var side := signf(d) if d != 0.0 else 1.0
		var fix := (MIN_GAP - absf(d)) / 2.0
		foe.position.x -= side * fix
		agent_fighter.position.x += side * fix
	if foe.hp <= 0.0 or agent_fighter.hp <= 0.0:
		over = true
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0.12, 0.14, 0.18))
	draw_rect(Rect2(92, FLOOR_Y, 448, 6), Color(0.5, 0.45, 0.35))
	draw_rect(Rect2(86, 120, 6, FLOOR_Y - 114), Color(0.4, 0.5, 0.6))
	draw_rect(Rect2(540, 120, 6, FLOOR_Y - 114), Color(0.4, 0.5, 0.6))
	if over:
		draw_string(ThemeDB.fallback_font, Vector2(0, 60), "KO", HORIZONTAL_ALIGNMENT_CENTER, 640, 32)
