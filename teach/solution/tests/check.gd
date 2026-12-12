extends SceneTree
## Shared by the three exercise checks. Identical in teach/starter and teach/solution.
## A check never calls your functions itself: it opens a scene, lets the real
## physics loop run (the agent calls your code every tick), presses keys through
## Input.parse_input_event like a player would, and then reads what the agent
## decided (agent.history) and what happened in the arena.
## Run from the repository root, e.g.:
##   GODOT_PROJECT=teach/starter ./scripts/run-test.sh test_ex1_considerations.gd 60

var checks := 0
var failures := 0

## One PASS or FAIL line per assertion.
func ok(cond: bool, pass_line: String, fail_line: String) -> void:
	checks += 1
	if cond:
		print("PASS " + pass_line)
	else:
		failures += 1
		print("FAIL " + fail_line)

## Prints the count and exits 1 if anything failed, 0 if all passed.
func finish(title: String) -> void:
	print("\n%s: %d checks, %d failed" % [title, checks, failures])
	quit(1 if failures > 0 else 0)

## Runs after the arena each tick and presses the keys scheduled for the next tick.
class Keys extends Node:
	var arena
	var schedule := {}   # tick -> [[keycode, pressed]]
	func _ready() -> void:
		process_physics_priority = 1000
	func _physics_process(_dt: float) -> void:
		for ev in schedule.get(arena.tick + 1, []):
			var k := InputEventKey.new()
			k.physical_keycode = ev[0]
			k.pressed = ev[1]
			Input.parse_input_event(k)

## Opens a scene. `setup` may change the arena's start values before it starts.
func open(path: String, setup := Callable()) -> Node:
	var arena = load(path).instantiate()
	if setup.is_valid():
		setup.call(arena)
	root.add_child(arena)
	var keys := Keys.new()
	keys.name = "Keys"
	keys.arena = arena
	arena.add_child(keys)
	return arena

## Presses a key on tick t and releases it on tick t + 1.
func tap(arena, t: int, keycode: int) -> void:
	var keys = arena.get_node("Keys")
	for pair in [[t, true], [t + 1, false]]:
		if not keys.schedule.has(pair[0]):
			keys.schedule[pair[0]] = []
		keys.schedule[pair[0]].append([keycode, pair[1]])

## Lets the real loop run until n ticks have run (or a KO stops the fight).
func run_ticks(arena, n: int) -> void:
	var frames := 0
	while arena.tick < n - 1 and not arena.over and frames < n + 120:
		await physics_frame
		frames += 1
	await process_frame

func close(arena) -> void:
	arena.queue_free()
	await process_frame
