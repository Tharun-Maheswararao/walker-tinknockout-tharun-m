class_name SaveStore
extends RefCounted
## A10 persistence: Bolt's fastest win against Rivet (CHANGE-BRIEF.md §3, the save
## rules written before this code). Written by Claude, Run 2.
##
## One JSON object: {"version": 1, "best_win_s": 42.5}  (best_win_s null = no win yet)
## The rules, in the order the code applies them:
##   load:  read -> parse (must be an object) -> read `version` FIRST -> for version 1
##          validate the WHOLE file -> only then change live state.
##   missing  -> live state unchanged (no best), no warning, writing allowed.
##   corrupt  -> warning, live state unchanged, playable. The file is left alone until
##               the first new best; then it is renamed to <path>.corrupt and replaced.
##   newer    -> warning, live state unchanged, read_only for the session: the file is
##               NEVER overwritten.
##   unreadable (exists but cannot be opened) -> treated like newer: we cannot know its
##               version, so we never overwrite it. (Revision 1 of the brief.)
##   unwritable -> warning, the best stays in memory for the session, playable.
##   write:  only on a new best; <path>.tmp written in full and closed, then renamed
##           over <path>.
## The path is injectable. An empty path means saving is OFF: main gives an empty
## path to every session started with --script (every test), unless a test sets one.

const VERSION := 1
const DEFAULT_PATH := "user://tin_knockout_save.json"
const MAX_BEST_S := 3600.0
const SAME_S := 1e-6      # times this close are equal: Godot 4.7.2's float parse is off by
                          # one ULP for 18,393 of 215,999 tick times (evidence/a10/save/
                          # json-float-roundtrip.txt); one tick is 0.0167 s

var path := ""            # "" = saving off
var best_win_s = null     # float seconds, or null
var read_only := false    # true after a newer or unreadable file: never write this session
var status := "off"       # off | missing | ok | corrupt | newer | unreadable | saved | unwritable | not_saved
var last_warning := ""
var _extra := {}          # unknown keys of a valid v1 file, kept on the next write
var _corrupt_on_disk := false

func _init(p := "") -> void:
	path = p

## Applies the load rules. Returns the status string.
func load_save() -> String:
	if path == "":
		status = "off"
		return status
	if not FileAccess.file_exists(path):
		status = "missing"
		return status
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		read_only = true
		return _fail("unreadable", "cannot read %s (error %d); playing without saving" % [path, FileAccess.get_open_error()])
	var text := f.get_as_text()
	f.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return _corrupt("not valid JSON (line %d: %s)" % [json.get_error_line(), json.get_error_message()])
	var data = json.data
	if not data is Dictionary:
		return _corrupt("not a JSON object")
	# version first, before any other field
	if not data.has("version"):
		return _corrupt("no version field")
	var v = data["version"]
	if not _is_whole(v) or int(v) < 1:
		return _corrupt("version %s is not a whole number >= 1" % str(v))
	if int(v) > VERSION:
		read_only = true
		return _fail("newer", "save file version %d is newer than this game's %d; it will not be overwritten" % [int(v), VERSION])
	# version 1: validate the whole file before touching live state
	if not data.has("best_win_s"):
		return _corrupt("no best_win_s field")
	var b = data["best_win_s"]
	if b != null:
		if not (b is float or b is int) or is_nan(float(b)) or is_inf(float(b)) or float(b) <= 0.0 or float(b) > MAX_BEST_S:
			return _corrupt("best_win_s %s is not null or a number in (0, %d]" % [str(b), MAX_BEST_S])
	var extra := {}
	for k in data:
		if k != "version" and k != "best_win_s":
			extra[k] = data[k]
	# valid: now, and only now, change live state
	best_win_s = null if b == null else float(b)
	_extra = extra
	_corrupt_on_disk = false
	status = "ok"
	last_warning = ""
	return status

## Records a win of `seconds`. Returns true if it is a new best (shown even when it
## cannot be saved). Writes only on a new best.
func record_win(seconds: float) -> bool:
	if seconds <= 0.0 or seconds > MAX_BEST_S:
		return false
	if best_win_s != null and seconds > best_win_s - SAME_S:
		return false
	best_win_s = seconds
	_write()
	return true

func _write() -> void:
	if path == "":
		status = "off"
		return
	if read_only:
		_fail("not_saved", "new best kept for this session only: the save file is %s and is never overwritten" % ("newer" if status == "newer" or status == "not_saved" else "unreadable"))
		return
	var abs_path := ProjectSettings.globalize_path(path)
	var dir := abs_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir) and DirAccess.make_dir_recursive_absolute(dir) != OK:
		_fail("unwritable", "cannot create folder %s; best kept for this session only" % dir)
		return
	var data := _extra.duplicate()
	data["version"] = VERSION
	data["best_win_s"] = best_win_s
	var tmp := abs_path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		_fail("unwritable", "cannot write %s (error %d); best kept for this session only" % [tmp, FileAccess.get_open_error()])
		return
	# full_precision: the default 15 digits do not round-trip (Run 2: 7/60 s was read
	# back as 0.116666666666667, so equalling a best after a relaunch counted as new)
	f.store_string(JSON.stringify(data, "  ", true, true) + "\n")
	var werr := f.get_error()
	f.close()
	if werr != OK:
		DirAccess.remove_absolute(tmp)
		_fail("unwritable", "writing %s failed (error %d); best kept for this session only" % [tmp, werr])
		return
	if _corrupt_on_disk and FileAccess.file_exists(abs_path):
		DirAccess.rename_absolute(abs_path, abs_path + ".corrupt")
	var rerr := DirAccess.rename_absolute(tmp, abs_path)
	if rerr != OK:
		DirAccess.remove_absolute(tmp)
		_fail("unwritable", "cannot replace %s (error %d); best kept for this session only" % [abs_path, rerr])
		return
	_corrupt_on_disk = false
	status = "saved"
	last_warning = ""

func _corrupt(why: String) -> String:
	_corrupt_on_disk = true
	return _fail("corrupt", "save file %s is damaged (%s); playing with no best until a new one is set" % [path, why])

func _fail(s: String, msg: String) -> String:
	status = s
	last_warning = msg
	push_warning("SaveStore: " + msg)
	return status

static func _is_whole(v) -> bool:
	if v is int:
		return true
	return v is float and not is_nan(v) and not is_inf(v) and v == floorf(v)
