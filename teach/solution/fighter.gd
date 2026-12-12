extends Node2D
## A greybox tin fighter: a rectangle with hp, wind (its spring) and a small state
## machine. A controller writes `intent` each physics tick; step(dt) carries it out.
## The numbers follow Tin Knockout's fighter, simplified for teaching.
## You do not need to change this file for the exercises.

enum S { IDLE, WALK, JAB, CUTLASS, POP, BLOCK, REWIND, KO }

const SPEED := 110.0          # px per second walking
const WALK_DRAIN := 3.0       # wind per second while walking
const REWIND_RATE := 40.0     # wind per second while rewinding
const BLOCK_CHIP := 0.2       # a blocked hit still does 20% damage
## Attack table. Times in seconds; reach in px from feet to feet.
const ATTACKS := {
	S.JAB: {"cost": 12.0, "startup": 0.07, "active": 0.10, "recovery": 0.18, "dmg": 7.0, "reach": 80.0},
	S.CUTLASS: {"cost": 22.0, "startup": 0.14, "active": 0.12, "recovery": 0.30, "dmg": 13.0, "reach": 100.0},
	S.POP: {"cost": 30.0, "startup": 0.10, "active": 0.0, "recovery": 0.35, "dmg": 10.0, "reach": 10000.0},
}

var hp := 100.0
var wind := 100.0
var state: int = S.IDLE
var state_t := 0.0
var facing := 1
var foe: Node2D
var arena_min := 132.0
var arena_max := 500.0
var color := Color(0.8, 0.6, 0.3)
var intent := {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}
var _has_hit := false

func toward_foe() -> int:
	return 1 if foe.position.x > position.x else -1

func step(dt: float) -> void:
	if state == S.KO:
		return
	state_t += dt
	match state:
		S.IDLE, S.WALK:
			_neutral(dt)
		S.JAB, S.CUTLASS, S.POP:
			_attack()
		S.BLOCK:
			if not intent.block:
				_enter(S.IDLE)
		S.REWIND:
			if not intent.rewind:
				_enter(S.IDLE)
			else:
				wind = minf(100.0, wind + REWIND_RATE * dt)
	position.x = clampf(position.x, arena_min, arena_max)
	queue_redraw()

func _neutral(dt: float) -> void:
	if intent.rewind:
		_enter(S.REWIND)
		return
	if intent.block:
		facing = toward_foe()
		_enter(S.BLOCK)
		return
	for st in [S.JAB, S.CUTLASS, S.POP]:
		var key: String = S.keys()[st].to_lower()
		if intent[key] and wind > 0.0:
			wind = maxf(0.0, wind - ATTACKS[st].cost)
			facing = toward_foe()
			_enter(st)
			return
	var mv: int = intent.move
	if mv != 0 and wind > 0.0:
		facing = mv
		position.x += mv * SPEED * dt
		wind = maxf(0.0, wind - WALK_DRAIN * dt)
		if state != S.WALK:
			_enter(S.WALK)
	elif state != S.IDLE:
		_enter(S.IDLE)

func _attack() -> void:
	var a: Dictionary = ATTACKS[state]
	if not _has_hit and state_t >= a.startup:
		_has_hit = true
		var gap := absf(foe.position.x - position.x)
		if gap <= a.reach and facing == toward_foe():
			foe.receive_hit(self, a.dmg)
	if state_t >= a.startup + a.active + a.recovery:
		_enter(S.IDLE)

## Called by the attacker. A block stops most of a hit only if facing the attacker.
func receive_hit(attacker: Node2D, dmg: float) -> void:
	var from := 1 if attacker.position.x > position.x else -1
	var blocked := state == S.BLOCK and facing == from
	hp -= dmg * (BLOCK_CHIP if blocked else 1.0)
	if hp <= 0.0:
		hp = 0.0
		_enter(S.KO)

func _enter(s: int) -> void:
	state = s
	state_t = 0.0
	_has_hit = false

## Height of the hp/wind label; arena.gd sets the agent's higher so close labels do not overlap.
var label_y := -112.0

func _draw() -> void:
	var c := color
	match state:
		S.BLOCK: c = c.lightened(0.5)
		S.REWIND: c = c.darkened(0.4)
		S.JAB, S.CUTLASS, S.POP: c = Color(1.0, 0.3, 0.2)
		S.KO: c = Color(0.3, 0.3, 0.3)
	draw_rect(Rect2(-20, -100, 40, 100), c)
	draw_rect(Rect2(10 * facing - 4, -80, 8, 8), Color.BLACK)   # the eye shows facing
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(-30, label_y), "%s  hp %d  wind %d" % [String(name).to_lower(), hp, wind], HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
