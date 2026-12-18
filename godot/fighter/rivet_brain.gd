extends RefCounted
## Rivet's utility-AI controller (A9: CHANGE-BRIEF.md v1.3 §1 and §4; plan D1-D6 in
## evidence/a9/step2-plan.md). It replaces the A3 priority if/else. Written by Claude.
##
## Once per physics tick in FIGHT (main.gd:155), think(dt) does four things:
##   1. it turns the game state into considerations in [0, 1] (godot/ai/utility_curves.gd);
##   2. it multiplies them into one score per action, also in [0, 1];
##   3. it picks the highest score; when several are within TIE of the best, its OWN
##      RandomNumberGenerator, seeded SEED, picks among them (R5);
##   4. it writes me.intent.
## It writes ONLY me.intent and its own fields. `scores`, `choice` and `ties_broken`
## are read-only telemetry for the debug overlay and the tests (plan D1).

const C := preload("res://ai/utility_curves.gd")
const ACTIONS := ["retreat", "rewind", "block", "pop", "advance", "jab", "cutlass"]

const SEED := 4242            # plan D3: base seed 4242 + agent index 0
const TIE := 0.02             # R5: scores this close count as a tie
const IDLE_FLOOR := 0.1       # best score below this: nothing is worth doing, stand still
const LOW_WIND := 25.0        # R1: start retreating below this
const RECOVERED_WIND := 90.0  # plan D6: keep retreating or rewinding until this
const FINISH_HP := 7.0        # R1: one jab (7 damage, fighter.gd:42) finishes the foe
const STRIKE_GAP := 64.0      # R1, R4: close enough to hit
const SAFE_GAP := 170.0       # R1: far enough to rewind
const WALL_MARGIN := 12.0     # R1, plan D4: this close to the wall behind him, rewind
const THREAT_GAP := 90.0      # R2: a startup this close is a threat
const STARTUP_SEEN := 0.08    # R2: a startup is "just started" while state_t < this
const POP_GAP := 230.0        # R3
const POP_WIND := 50.0        # R3
const POP_COOLDOWN := 2.8     # R3
const ATTACK_COOLDOWN := 0.75 # plan D5, as the old brain
const CUTLASS_COST := 22.0    # fighter.gd:43
const JAB_COST := 12.0        # fighter.gd:42; R6 (A10): enough wind for one jab
const OPENING_GUARD := 0.6    # no attack in a round's first 0.6 s

var me: Fighter
var cooldown := OPENING_GUARD # no attack in the first 0.6 s, as the old brain
var combo := 0                # attacks so far; every third is the cutlass slot (D5)
var pop_cd := 1.5             # main.gd:116-117 also sets it to 1.5 every round
var retreating := false       # plan D6: committed to retreat/rewind until RECOVERED_WIND
var rng := RandomNumberGenerator.new()
var scores := {}              # action -> score in [0, 1], from the last think
var choice := "idle"          # the action the last think picked
var ties_broken := 0          # how many thinks used the RNG

func _init() -> void:
	reseed()

## Sets the RNG back to its start, so a fresh brain or a new round replays the same.
func reseed() -> void:
	rng.seed = SEED

## A10 (CHANGE-BRIEF.md revision 1, A; Tharun's decision after audit 1): every new
## round, whether a rematch, a restart or Start from the title, clears the retreat
## commitment and restores the opening guard, so a round no longer starts with a
## rewind at full wind carried over from the last one. `combo` still carries over,
## as A9 specified. main._reset_fighters() calls this.
func new_round() -> void:
	retreating = false
	cooldown = OPENING_GUARD

func think(dt: float) -> void:
	cooldown -= dt
	pop_cd -= dt
	scores = {}
	for a in ACTIONS:
		scores[a] = 0.0
	var foe := me.opponent
	if foe == null or foe.is_out() or me.is_out():
		choice = "idle"
		me.intent = _intent(choice, 0)
		return
	var dx := foe.position.x - me.position.x
	var gap := absf(dx)
	var toward := int(signf(dx))
	if me.wind < LOW_WIND:
		retreating = true

	# ---- considerations, each in [0, 1]
	var low := C.flag(retreating)
	var facing := C.flag(me.facing == toward)
	var free := C.flag(me.state == Fighter.S.IDLE or me.state == Fighter.S.WALK)
	var close := C.flag(gap <= STRIKE_GAP)
	var far := C.flag(gap >= SAFE_GAP)
	var wall_x := me.arena_min if toward > 0 else me.arena_max   # plan D4: the wall behind him
	var at_wall := C.flag(absf(me.position.x - wall_x) <= WALL_MARGIN)
	var has_wind := C.above(me.wind, 0.0)                         # fighter.gd:207
	var finisher := C.flag(foe.hp <= FINISH_HP) * close * has_wind
	# R6 (A10, revision 1 B; Tharun's decision after audit 2): a defenceless foe (EMPTY)
	# in reach, with wind for a jab, is worth striking even while retreating.
	var helpless := C.flag(foe.state == Fighter.S.EMPTY) * close * C.flag(me.wind >= JAB_COST)
	var threat := _threat(foe, gap)
	var attack_ready := C.flag(cooldown <= 0.0)
	var pop_ready := C.flag(pop_cd <= 0.0)
	var third := C.flag(combo % 3 == 2)
	var afford := C.linear(me.wind, CUTLASS_COST, 60.0)          # R4: attack cost

	# ---- one score per action
	# Retreat: low wind, unless a finisher is on, he is at the wall, or already far.
	scores["retreat"] = 0.95 * low * (1.0 - finisher) * (1.0 - helpless) * (1.0 - at_wall) * (1.0 - far)
	# Rewind: low wind and far or at the wall, with no attack coming (R1). No wind < 90
	# factor: `retreating` already ends the tick after he sees 90, as the old brain.
	scores["rewind"] = 0.95 * low * (1.0 - finisher) * (1.0 - helpless) * maxf(at_wall, far) * (1.0 - threat)
	# Block: an attack is coming and he faces it (fighter.gd:265). Below retreat (D6).
	scores["block"] = 0.9 * threat * facing
	# Pop: far, wound up, cooled down, facing; worth more the more wind he has.
	scores["pop"] = (0.6 + 0.3 * C.linear(me.wind, POP_WIND, 100.0)) * C.above(gap, POP_GAP) \
		* C.above(me.wind, POP_WIND) * pop_ready * facing * free * (1.0 - low)
	# Advance: out of reach; or in reach, ready, but facing away (a step turns him, fighter.gd:215).
	var turn := close * (1.0 - facing) * attack_ready
	scores["advance"] = 0.5 * (1.0 - low) * maxf(C.above(gap, STRIKE_GAP), turn)
	# Jab and cutlass: in reach, facing, free, ready, some wind. Jab, jab, cutlass (D5);
	# on the cutlass slot the cutlass is worth less the less wind he can spare for it,
	# and near 45 wind the two tie. A finishing jab beats retreat even at low wind (R1).
	var strike := close * facing * free * attack_ready * has_wind
	scores["jab"] = strike * maxf((1.0 - low) * (0.7 - 0.1 * third), maxf(0.97 * finisher, 0.97 * helpless * low))
	scores["cutlass"] = strike * (1.0 - low) * (0.3 + 0.5 * third * afford)

	# ---- pick
	var best := 0.0
	for a in ACTIONS:
		best = maxf(best, scores[a])
	if best < IDLE_FLOOR:
		choice = "idle"
	else:
		var tied: Array = ACTIONS.filter(func(a): return scores[a] >= best - TIE)
		if tied.size() > 1:
			ties_broken += 1
			choice = tied[rng.randi_range(0, tied.size() - 1)]
		else:
			choice = tied[0]

	# ---- the brain's own bookkeeping
	if choice == "jab" or choice == "cutlass":
		combo += 1
		cooldown = ATTACK_COOLDOWN
	elif choice == "pop":
		pop_cd = POP_COOLDOWN
	if retreating and me.wind >= RECOVERED_WIND:
		retreating = false
	me.intent = _intent(choice, toward)

## 1 while an attack is coming: the foe's jab or cutlass has just started within
## THREAT_GAP (R2), or he is already blocking it and its active window is not over
## (Tharun, 2026-12-11: hold the block, so a cutlass's 9-tick startup is covered).
func _threat(foe: Fighter, gap: float) -> float:
	if foe.state != Fighter.S.JAB and foe.state != Fighter.S.CUTLASS:
		return 0.0
	var a: Dictionary = Fighter.ATTACKS[foe.state]
	var just_started := foe.state_t < STARTUP_SEEN and gap < THREAT_GAP
	var still_live: bool = me.state == Fighter.S.BLOCK and foe.state_t < a.startup + a.active
	return C.flag(just_started or still_live)

func _intent(c: String, toward: int) -> Dictionary:
	var i := {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}
	match c:
		"retreat":
			i.move = -toward
		"advance":
			i.move = toward
		"rewind":
			i.rewind = true
		"block":
			i.block = true
		"pop", "jab", "cutlass":
			i[c] = true
	return i
