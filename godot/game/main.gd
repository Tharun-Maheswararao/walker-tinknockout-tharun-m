extends Node2D
## Tin Knockout asset slice: one round, Bolt (player) vs Rivet (pattern opponent)
## at the bottom of an empty goldfish bowl.
##
## Round flow: TITLE -> INTRO ("ROUND 1") -> FIGHT (bell) -> KO (bell, music
## stops) -> R / Enter -> INTRO again. Pause (Esc/P) freezes the fight and
## muffles the music. M / N mute music / effects separately.

signal round_changed(state: int)

enum R { TITLE, INTRO, FIGHT, KO }
const FLOOR_Y := 292.0     # sand floor of ENV-BOWL (80% of frame height)
const ARENA := Vector2(132, 500)  # inside the bowl's glass
const INTRO_TIME := 1.3
const LOW_WIND := 25.0
const IMPACT_FX := preload("res://effects/impact_effect.tscn")                  # A6 Effect A (CHANGE-BRIEF A.3)
const IMPACT_FX_BLOCKED := preload("res://effects/impact_effect_blocked.tscn")  # A.3c
const WIND_STEAM := preload("res://effects/wind_steam.tscn")                    # A6 Effect B (CHANGE-BRIEF B.3)

var round_state: int = R.TITLE
var round_t := 0.0
var paused := false
var show_boxes := false
var winner: Fighter

var bolt: Fighter
var rivet: Fighter
var brain
var ai_overlay           # A9: F2 view of the brain's scores (ui/ai_debug_overlay.gd), read-only
var scenario := ""       # A9: -- --scenario=<name> (ai/scenarios.gd), applied after every reset
var corks: Array = []
var sfx
var music
var hud
var cam: Camera2D
var bg: Sprite2D
var shake := 0.0
var roll := 0.0
var sparks: Array = []   # [pos, t]
var fx: Node2D           # drawn above the fighters
var save: SaveStore      # A10: Bolt's fastest win (game/save_store.gd, CHANGE-BRIEF.md §3)
var fight_ticks := 0     # A10: unpaused FIGHT ticks this round (the best time's clock)
var last_win_s = null    # A10: Bolt's time this round if he won it (null otherwise)
var last_win_new_best := false
var menus                # A10: title and pause menus (ui/menus.gd), keyboard only
var in_prop_room := false  # A10 Run 4: the 3D prop room is open instead of the fight
var frame_overlay        # A10 Run 5: F3 frame data (ui/frame_data_overlay.gd), read-only
var quit_hook: Callable  # tests set this so Quit does not end the test process

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	cam = Camera2D.new()
	cam.position = Vector2(320, 180)
	add_child(cam)
	bg = Sprite2D.new()
	bg.centered = false
	bg.z_index = -10
	if ResourceLoader.exists("res://assets/env/bowl.png"):
		bg.texture = load("res://assets/env/bowl.png")
		bg.scale = Vector2(640.0 / bg.texture.get_width(), 360.0 / bg.texture.get_height())
	add_child(bg)

	bolt = Fighter.new()
	bolt.skin = "bolt"
	rivet = Fighter.new()
	rivet.skin = "rivet"
	for f in [bolt, rivet]:
		f.position.y = FLOOR_Y
		f.arena_min = ARENA.x
		f.arena_max = ARENA.y
		f.spawn_cork = _spawn_cork
		add_child(f)
		f.hit_landed.connect(_on_hit)
		# A6 Effect B: steam at the fighter's key (B.3), on a mount that follows the
		# key but not its rewind spin squash (effects/steam_mount.gd). Only
		# amount_ratio is set, from the wind the fighter already announces (B.1,
		# B-R3); pause, KO hiding and the round-start reset come from the parent,
		# the key's visibility and reset() (B-R4..B-R6).
		var steam := SteamMount.attach(f, WIND_STEAM)
		f.wind_changed.connect(func(_f, w): steam.amount_ratio = steam_ratio(w))
		var tint := preload("res://fighter/rewind_tint_driver.gd").new()
		tint.fighter = f
		tint.game = self
		add_child(tint)
	if OS.is_debug_build():   # A5 Use It: F9 in-engine captures (game/debug_capture.gd)
		var cap := preload("res://game/debug_capture.gd").new()
		cap.game = self
		add_child(cap)
		add_child(preload("res://game/debug_vsync.gd").new())   # A6 Use It: F10 vsync toggle
	bolt.opponent = rivet
	rivet.opponent = bolt
	brain = preload("res://fighter/rivet_brain.gd").new()
	brain.me = rivet
	ai_overlay = preload("res://ui/ai_debug_overlay.gd").new()
	ai_overlay.name = "AIDebugOverlay"
	ai_overlay.brain = brain
	add_child(ai_overlay)
	frame_overlay = preload("res://ui/frame_data_overlay.gd").new()
	frame_overlay.name = "FrameDataOverlay"
	frame_overlay.game = self
	add_child(frame_overlay)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scenario="):
			scenario = a.get_slice("=", 1)
	save = SaveStore.new(save_path())
	save.load_save()

	sfx = preload("res://audio/sfx.gd").new()
	add_child(sfx)
	sfx.watch(bolt)
	sfx.watch(rivet)
	round_changed.connect(func(s):
		if s == R.FIGHT or s == R.KO:
			sfx.play("bell"))
	music = preload("res://audio/music.gd").new()
	add_child(music)
	bolt.wind_changed.connect(func(_f, w):
		if round_state == R.FIGHT:
			music.set_low_wind(w < LOW_WIND))

	fx = Node2D.new()
	fx.z_index = 5
	add_child(fx)
	fx.draw.connect(_draw_fx)
	hud = preload("res://ui/hud.gd").new()
	hud.game = self
	add_child(hud)
	menus = preload("res://ui/menus.gd").new()
	menus.name = "Menus"
	menus.game = self
	add_child(menus)
	menus.start_pressed.connect(start_fight)
	menus.prop_room_pressed.connect(open_prop_room)
	menus.quit_pressed.connect(request_quit)
	menus.resume_pressed.connect(func(): set_paused(false))
	menus.restart_pressed.connect(restart_round)
	menus.title_pressed.connect(quit_to_title)
	round_changed.connect(func(_s): menus.refresh())
	_reset_fighters()
	_set_round(R.TITLE)
	music.title()

func _reset_fighters() -> void:
	for c in corks:
		if is_instance_valid(c):
			c.queue_free()
	corks.clear()
	bolt.reset(200, 1)
	rivet.reset(440, -1)
	if brain and brain.get("pop_cd") != null:
		brain.pop_cd = 1.5
	if brain and brain.has_method("reseed"):
		brain.reseed()   # A9 (plan D3): every round replays the same tie-breaks
	if brain and brain.has_method("new_round"):
		brain.new_round()   # A10 (brief revision 1, A): no retreat or cooldown carried into a new round
	if scenario != "" and not preload("res://ai/scenarios.gd").apply(self, scenario, brain):
		push_warning("unknown --scenario=%s" % scenario)
	winner = null
	last_win_s = null
	last_win_new_best = false

## A10 save rule (CHANGE-BRIEF.md §3): a session started with --script (every test)
## saves nothing unless the test sets a path. `-- --save-path=<p>` picks another file
## (manual checks); otherwise the player's user:// file.
static func save_path() -> String:
	if "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args():
		return ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--save-path="):
			return a.get_slice("=", 1)
	return SaveStore.DEFAULT_PATH

## Best time as the HUD shows it.
func best_text() -> String:
	if save == null or save.best_win_s == null:
		return "No best yet"
	return "Fastest win: %.2f s" % save.best_win_s

func _set_round(s: int) -> void:
	round_state = s
	round_t = 0.0
	if s == R.FIGHT:
		fight_ticks = 0
	round_changed.emit(s)

func _unhandled_input(event: InputEvent) -> void:
	if in_prop_room:          # A10 Run 4: Space drops the key again, Esc goes back
		if event.is_action_pressed("pause"):
			close_prop_room()
		elif event.is_action_pressed("confirm"):
			prop_room.drop_key()
		return
	if event.is_action_pressed("mute_music"):
		var b := AudioServer.get_bus_index(&"Music")
		AudioServer.set_bus_mute(b, not AudioServer.is_bus_mute(b))
	elif event.is_action_pressed("mute_sfx"):
		var b := AudioServer.get_bus_index(&"SFX")
		AudioServer.set_bus_mute(b, not AudioServer.is_bus_mute(b))
	elif event.is_action_pressed("debug_boxes"):
		show_boxes = not show_boxes
	elif event.is_action_pressed("debug_ai"):
		ai_overlay.visible = not ai_overlay.visible
	elif event.is_action_pressed("debug_frames"):
		frame_overlay.visible = not frame_overlay.visible
	elif event.is_action_pressed("pause") and round_state == R.FIGHT:
		set_paused(not paused)
	elif round_state == R.TITLE and not in_prop_room and menus.focused() == "" and event.is_action_pressed("confirm"):
		# Fallback only when no menu button has focus. A Button fires on key RELEASE, so
		# this press handler ran first and started a fight even with Quit focused
		# (test_menus.gd, Run 3).
		start_fight()
	elif round_state == R.KO and (event.is_action_pressed("rematch") or event.is_action_pressed("confirm")):
		_reset_fighters()
		_set_round(R.INTRO)
	elif round_state == R.KO and event.is_action_pressed("pause"):
		quit_to_title()   # A10: Esc on the KO screen goes back to the title menu

# ---- A10 front door (ui/menus.gd calls these; the keys above call some of them too)

## Pause flag and the pause menu together: the flag still does the freezing.
func set_paused(v: bool) -> void:
	if round_state != R.FIGHT:
		v = false
	paused = v
	music.set_paused(paused)
	menus.refresh()

func start_fight() -> void:
	if round_state == R.TITLE:
		_set_round(R.INTRO)

func restart_round() -> void:
	set_paused(false)
	_reset_fighters()
	_set_round(R.INTRO)

func quit_to_title() -> void:
	set_paused(false)
	_reset_fighters()
	_set_round(R.TITLE)
	music.title()

## A10 Run 4: the 3D prop room, shown through a SubViewport with its own 3D world
## over the whole 2D game. Round state stays TITLE; Esc closes it (_unhandled_input).
var prop_layer: CanvasLayer
var prop_room    # prop_room/prop_room_play.gd

func open_prop_room() -> void:
	if round_state != R.TITLE or in_prop_room:
		return
	in_prop_room = true
	prop_layer = CanvasLayer.new()
	prop_layer.name = "PropRoomLayer"
	prop_layer.layer = 9          # under the HUD (10), which draws the room's help line
	var box := SubViewportContainer.new()
	box.stretch = true
	box.size = Vector2(640, 360)
	box.focus_mode = Control.FOCUS_NONE
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.size = Vector2i(640, 360)
	prop_room = preload("res://prop_room/prop_room_play.tscn").instantiate()
	vp.add_child(prop_room)
	box.add_child(vp)
	prop_layer.add_child(box)
	add_child(prop_layer)
	menus.refresh()

func close_prop_room() -> void:
	if not in_prop_room:
		return
	in_prop_room = false
	prop_layer.queue_free()
	prop_layer = null
	prop_room = null
	menus.refresh("PropRoomButton")

func request_quit() -> void:
	if quit_hook.is_valid():
		quit_hook.call()
	else:
		get_tree().quit()

func _physics_process(dt: float) -> void:
	round_t += dt
	match round_state:
		R.INTRO:
			for f in [bolt, rivet]:
				f.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}
			if round_t >= INTRO_TIME:
				_set_round(R.FIGHT)
				music.fight_start()
		R.FIGHT:
			if not paused:
				_read_player()
				brain.think(dt)
				_simulate(dt)
				fight_ticks += 1
				if bolt.is_out() or rivet.is_out():
					winner = rivet if bolt.is_out() else bolt
					winner.win()
					_record_result()
					music.knockout()
					roll = 0.45
					_set_round(R.KO)
		R.KO:
			bolt.intent = {"move": 0, "jab": false, "cutlass": false, "pop": false, "block": false, "rewind": false}
			_simulate(dt)
	_effects(dt)
	hud.redraw()
	fx.queue_redraw()

## A10: a Bolt win outside a --scenario round is timed in unpaused FIGHT ticks and
## offered to the save; the save decides whether it is a new best and writes only then.
func _record_result() -> void:
	last_win_s = null
	last_win_new_best = false
	if winner == bolt and scenario == "":
		last_win_s = fight_ticks / float(Engine.physics_ticks_per_second)
		last_win_new_best = save.record_win(last_win_s)

func _read_player() -> void:
	bolt.intent = {
		"move": int(Input.get_axis("move_left", "move_right")),
		"jab": Input.is_action_just_pressed("jab"),
		"cutlass": Input.is_action_just_pressed("cutlass"),
		"pop": Input.is_action_just_pressed("pop"),
		"block": Input.is_action_pressed("block"),
		"rewind": Input.is_action_pressed("rewind"),
	}

func _simulate(dt: float) -> void:
	bolt.step(dt)
	rivet.step(dt)
	# tin bodies don't pass through each other
	var gap := rivet.position.x - bolt.position.x
	var min_gap := 44.0
	if absf(gap) < min_gap:
		var side := signf(gap) if gap != 0.0 else 1.0
		var fix := (min_gap - absf(gap)) / 2.0
		bolt.position.x -= side * fix
		rivet.position.x += side * fix
	for c in corks.duplicate():
		if is_instance_valid(c):
			c.step(dt)
		else:
			corks.erase(c)

func _spawn_cork(f: Fighter) -> void:
	var c := Sprite2D.new()
	c.set_script(preload("res://fighter/cork.gd"))
	c.owner_fighter = f
	c.dir = f.facing
	var pa: Dictionary = f.anchors.get("pop", {})
	var m: Array = pa.get("muzzle", [60, -64])
	c.position = f.position + Vector2(m[0] * f.facing, m[1])
	if ResourceLoader.exists("res://assets/props/cork.png"):
		c.texture = load("res://assets/props/cork.png")
		c.scale = Vector2.ONE * (14.0 / c.texture.get_width())
	add_child(c)
	sfx.watch_cork(c)
	c.struck.connect(func(cork, blocked): _on_impact(cork.position, blocked))
	corks.append(c)

func _on_hit(attacker: Fighter, _attack: String, blocked: bool) -> void:
	var box := attacker.attack_box()
	_on_impact(box.get_center() if box.has_area() else attacker.opponent.position + Vector2(0, -70), blocked)

func _on_impact(p: Vector2, blocked := false) -> void:
	sparks.append([p, 0.14])
	shake = 0.15
	if bolt.state == Fighter.S.HURT and bolt.stun >= Fighter.KNOCKDOWN_TIME:
		roll = 0.45   # knockdown: Dutch-angle camera roll (storyboard panel 5)
	_spawn_impact(p, blocked)

## A6 Effect A: a fresh burst per impact, so bursts overlap (A-R3). It is a child
## of Main at p (A-R2, A-R4) and inherits PROCESS_MODE_ALWAYS (A-R7). restart()
## comes after add_child: only then does a one-shot emit `finished` (brief A.4
## note, F2). Freed once both emitters have finished. No effect values here.
func _spawn_impact(p: Vector2, blocked: bool) -> void:
	var burst: Node2D = (IMPACT_FX_BLOCKED if blocked else IMPACT_FX).instantiate()
	burst.position = p
	add_child(burst)
	var left := [burst.get_child_count()]   # an Array: lambdas capture locals by value
	for e: GPUParticles2D in burst.get_children():
		e.finished.connect(func():
			left[0] -= 1
			if left[0] == 0:
				burst.queue_free())
		e.restart()

## Effect B mapping (CHANGE-BRIEF B.1): 0 at wind >= 25, rising linearly to 1 at wind 0.
static func steam_ratio(w: float) -> float:
	return clampf((LOW_WIND - w) / LOW_WIND, 0.0, 1.0)

func _effects(dt: float) -> void:
	shake = maxf(0.0, shake - dt)
	roll = maxf(0.0, roll - dt)
	cam.offset = Vector2(randf_range(-3, 3), randf_range(-3, 3)) if shake > 0.0 else Vector2.ZERO
	cam.rotation = deg_to_rad(5.0) * (roll / 0.45) if roll > 0.0 else 0.0
	for s in sparks:
		s[1] -= dt
	sparks = sparks.filter(func(s): return s[1] > 0.0)

func _draw_fx() -> void:
	for s in sparks:
		var k: float = s[1] / 0.14
		var pts := PackedVector2Array()
		for i in 16:
			var r := (14.0 if i % 2 == 0 else 6.0) * (1.4 - k * 0.4)
			pts.append(s[0] + Vector2.from_angle(i * TAU / 16.0) * r)
		fx.draw_colored_polygon(pts, Color(1, 0.95, 0.6, k))
	if show_boxes:
		for f in [bolt, rivet]:
			fx.draw_rect(f.hurtbox(), Color(0.1, 0.9, 0.3), false, 1.0)
			var ab: Rect2 = f.attack_box()
			if ab.has_area():
				fx.draw_rect(ab, Color(1, 0.2, 0.2), false, 1.0)
		for c in corks:
			if is_instance_valid(c):
				fx.draw_rect(Rect2(c.position - Vector2(5, 5), Vector2(10, 10)), Color(1, 0.2, 0.2), false, 1.0)
