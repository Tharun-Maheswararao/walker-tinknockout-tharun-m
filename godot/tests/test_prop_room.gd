extends SceneTree
## A10 Run 4: the prop room's 3D interaction (CHANGE-BRIEF.md §4, §8 failure 5).
## Written by Claude.
##   ./scripts/run-test.sh test_prop_room.gd 60
## Opens the room from the title menu with real keys (Down, Enter), lets the key
## fall, presses Space to drop it again, and Esc to go back.
## Reads only (brief §2): the key's position, velocity and sleep state, the lowest
## corner of its collision box against the lid's top (CLEARANCE, measured; "never
## inside" cannot fail when physics stops a body at the surface, Module 14), menu
## state and focus.
## Exit code = number of failed checks.

const SETTLE := 240     # physics frames to wait for the key to come to rest (4 s)
var checks := 0
var failures := 0
var main

func ok(cond: bool, msg: String) -> void:
	checks += 1
	print(("  PASS  " if cond else "  FAIL  ") + msg)
	if not cond:
		failures += 1

func key(code: int, down: bool) -> void:
	var k := InputEventKey.new()
	k.keycode = code as Key
	k.physical_keycode = code as Key
	k.pressed = down
	Input.parse_input_event(k)

func tap(code: int) -> void:
	key(code, true)
	await physics_frame
	key(code, false)
	await physics_frame
	await process_frame

func settle(room) -> Dictionary:
	var peak := -INF
	var lowest := INF
	for i in SETTLE:
		await physics_frame
		lowest = minf(lowest, room.key_bottom() - room.lid_top())
	var k: RigidBody3D = room.key
	return {"clearance": room.key_bottom() - room.lid_top(), "lowest": lowest, "speed": k.linear_velocity.length(),
		"spin": k.angular_velocity.length(), "sleeping": k.sleeping, "on_lid": room.key_on_lid(), "y": k.global_position.y}

func report(tag: String, r: Dictionary) -> void:
	print("      %s: clearance %+.4f m (lowest during the fall %+.4f), speed %.4f m/s, spin %.4f rad/s, sleeping %s, on lid %s" % [
		tag, r.clearance, r.lowest, r.speed, r.spin, r.sleeping, r.on_lid])

func _initialize() -> void:
	print("test_prop_room: the winding key falls onto the toy box and rests there")
	print("  physics engine setting: %s" % ProjectSettings.get_setting("physics/3d/physics_engine"))
	main = load("res://game/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	await physics_frame
	await tap(KEY_DOWN)
	ok(main.menus.focused() == "PropRoomButton", "focus on Prop room after Down: '%s'" % main.menus.focused())
	await tap(KEY_ENTER)
	ok(main.in_prop_room and main.prop_room != null and not main.menus.title_menu.visible, "Enter opens the prop room and hides the title menu")
	ok(main.round_state == main.R.TITLE and main.menus.focused() == "", "round stays TITLE and no button keeps focus")
	var room = main.prop_room
	ok(room.room != null and room.room.get_node_or_null("toybox") != null and room.room.get_node_or_null("castle") != null,
		"the A3 room (castle, toy boxes, key) is inside, unchanged")
	var r1 = await settle(room)
	report("first drop", r1)
	ok(absf(r1.clearance) <= 0.02, "the key rests ON the lid: clearance %+.4f m within 0.02 m" % r1.clearance)
	ok(r1.lowest >= -0.03, "it never sank more than 0.03 m into the lid while falling (%+.4f m)" % r1.lowest)
	ok(r1.on_lid, "its centre is over the lid's footprint (it did not slide off)")
	ok(r1.speed < 0.02 and r1.spin < 0.05, "it has come to rest (speed %.4f, spin %.4f)" % [r1.speed, r1.spin])
	await tap(KEY_SPACE)
	ok(room.key.global_position.y > 1.4, "Space lifts the key back up to drop it again (y %.2f)" % room.key.global_position.y)
	var r2 = await settle(room)
	report("second drop", r2)
	ok(absf(r2.clearance) <= 0.02 and r2.on_lid and r2.speed < 0.02, "the second drop rests on the lid too (clearance %+.4f)" % r2.clearance)
	ok(absf(r2.clearance - r1.clearance) < 0.005, "both drops rest at the same height (%+.4f vs %+.4f)" % [r1.clearance, r2.clearance])
	await tap(KEY_ESCAPE)
	await physics_frame
	ok(not main.in_prop_room and main.menus.title_menu.visible, "Esc goes back to the title menu")
	ok(main.menus.focused() == "PropRoomButton", "focus returns to Prop room: '%s'" % main.menus.focused())
	ok(main.get_node_or_null("PropRoomLayer") == null or main.get_node("PropRoomLayer").is_queued_for_deletion(), "the room is freed")
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	ok(main.round_state == main.R.INTRO, "Up, Enter: a fight starts as usual after the room")
	print("\n%d checks, %d failed" % [checks, failures])
	quit(failures)
