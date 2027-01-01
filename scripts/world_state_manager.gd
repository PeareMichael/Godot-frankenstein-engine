extends Node
## Small persistent registry for physical world objects that have been deliberately moved.

const SAVE_PATH := "user://frankenstein_world_gen19.cfg"
const SCHEMA_VERSION := 1
var _object_states: Dictionary = {}

func _ready() -> void:
	add_to_group("world_state_manager")
	_load_world_state()

func restore_object(body: Node3D) -> bool:
	if not is_instance_valid(body):
		return false
	var object_id := str(body.get("stable_object_id"))
	if object_id.is_empty() or not _object_states.has(object_id):
		return false
	var saved: Dictionary = _object_states[object_id]
	var saved_position: Variant = saved.get("position")
	var saved_rotation: Variant = saved.get("rotation")
	if saved_position is Vector3:
		body.position = saved_position
	if saved_rotation is Vector3:
		body.rotation = saved_rotation
	for meta_key in ["material_kind", "transformed", "tool_kind", "durability", "sharpness"]:
		if saved.has(meta_key):
			body.set_meta(meta_key, saved[meta_key])
	return saved_position is Vector3

func save_object(body: Node3D) -> bool:
	if not is_instance_valid(body) or not body.is_in_group("world_manipulable"):
		return false
	var object_id := str(body.get("stable_object_id"))
	if object_id.is_empty():
		return false
	var saved_state := {
		"position": body.position,
		"rotation": body.rotation
	}
	for meta_key in ["material_kind", "transformed", "tool_kind", "durability", "sharpness"]:
		if body.has_meta(meta_key):
			saved_state[meta_key] = body.get_meta(meta_key)
	_object_states[object_id] = saved_state
	return _save_world_state()

func _load_world_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	if int(config.get_value("meta", "schema_version", 0)) > SCHEMA_VERSION:
		return
	var saved_objects: Variant = config.get_value("objects", "states", {})
	if saved_objects is Dictionary:
		_object_states = saved_objects.duplicate(true)

func _save_world_state() -> bool:
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("objects", "states", _object_states)
	return config.save(SAVE_PATH) == OK
