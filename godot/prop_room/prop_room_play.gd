extends Node3D
## A10 Run 4: the 3D interaction in the prop room (CHANGE-BRIEF.md §4). Written by
## Claude. The A3 room (prop_room.tscn) is instanced UNCHANGED, so check_props3d.gd
## still checks it. This scene adds physics on top:
##   - static box colliders for the floor, the castle and both toy boxes, sized from
##     the props' own import AABBs (castle 1.80 x 2.30 x 0.82 m, toy box 1.26 x 0.75
##     x 0.76 m, base at y 0; check_props3d.gd's BRIEF table);
##   - a second winding key as a RigidBody3D (the A3 key mesh, 0.60 x 0.70 x 0.14 m),
##     dropped lying flat, tilted 8 degrees, from 1.6 m above the floor over the fresh
##     toy box (x 2.0). It falls onto the lid (top at y 0.75) and comes to rest.
## drop_key() resets it and drops it again (main calls it on Space).
## Read-only for tests: key, lid_top(), key_bottom(), key_on_lid().

const ROOM := preload("res://prop_room/prop_room.tscn")
const KEY_MESH := preload("res://assets/props3d/windkey.glb")
const KEY_SIZE := Vector3(0.60, 0.70, 0.14)
const BOX_SIZE := Vector3(1.26, 0.75, 0.76)
const CASTLE_SIZE := Vector3(1.80, 2.30, 0.82)
const BOX_X := 2.0            # the fresh toy box (prop_room.tscn)
const WORN_BOX_X := 3.35
const CASTLE_X := -2.2
var DROP := Transform3D(Basis.from_euler(Vector3(deg_to_rad(-90.0), 0.0, deg_to_rad(8.0))), Vector3(BOX_X, 1.6, 0.0))   # flat, tilted 8 degrees

var room: Node3D
var key: RigidBody3D
var key_shape: CollisionShape3D

func _ready() -> void:
	room = ROOM.instantiate()
	add_child(room)
	_static_box("FloorBody", Vector3(8.0, 0.2, 6.0), Vector3(0.0, -0.1, 0.0))
	_static_box("CastleBody", CASTLE_SIZE, Vector3(CASTLE_X, CASTLE_SIZE.y / 2.0, 0.0))
	_static_box("ToyBoxBody", BOX_SIZE, Vector3(BOX_X, BOX_SIZE.y / 2.0, 0.0))
	_static_box("WornToyBoxBody", BOX_SIZE, Vector3(WORN_BOX_X, BOX_SIZE.y / 2.0, 0.0))
	key = RigidBody3D.new()
	key.name = "FallingKey"
	key.mass = 0.3
	key.continuous_cd = true          # thin (0.14 m) and fast: no tunnelling through the lid
	key_shape = CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = KEY_SIZE
	key_shape.shape = bs
	key_shape.position = Vector3(0.0, KEY_SIZE.y / 2.0, 0.0)   # the mesh's origin is at its base
	key.add_child(key_shape)
	key.add_child(KEY_MESH.instantiate())
	add_child(key)
	drop_key()

func _static_box(n: String, size: Vector3, centre: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = n
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	body.position = centre
	body.add_child(cs)
	add_child(body)

## Puts the key back above the toy box and lets it fall.
func drop_key() -> void:
	key.freeze = false
	key.linear_velocity = Vector3.ZERO
	key.angular_velocity = Vector3.ZERO
	key.transform = DROP              # this scene's root sits at the origin
	key.sleeping = false

func lid_top() -> float:
	return BOX_SIZE.y

## The lowest corner of the key's collision box, in world space.
func key_bottom() -> float:
	var t: Transform3D = key.global_transform * key_shape.transform
	var low := INF
	for i in 8:
		var c := Vector3((i & 1) * 2 - 1, ((i >> 1) & 1) * 2 - 1, ((i >> 2) & 1) * 2 - 1) * KEY_SIZE / 2.0
		low = minf(low, (t * c).y)
	return low

## True while the key's centre is above the lid's footprint.
func key_on_lid() -> bool:
	var p: Vector3 = (key.global_transform * key_shape.transform).origin
	return absf(p.x - BOX_X) <= BOX_SIZE.x / 2.0 and absf(p.z) <= BOX_SIZE.z / 2.0
