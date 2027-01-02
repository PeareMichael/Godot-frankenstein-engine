extends Node
## Persistent registry for deliberately moved objects and naturally depleted resources.

const SAVE_PATH := "user://frankenstein_world_gen19.cfg"
const SCHEMA_VERSION := 2
var _object_states: Dictionary = {}
var _registry_write_error_override := OK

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
	if not _commit_shared_snapshot_before_registry_write():
		return false
	return _save_world_state()

func restore_interactable(interactable: Node) -> bool:
	if not is_instance_valid(interactable):
		return false
	var stable_id := str(interactable.get("stable_id"))
	var state_key := "interactable:" + stable_id
	if stable_id.is_empty() or not _object_states.has(state_key):
		return false
	var saved: Dictionary = _object_states[state_key]
	for property_name in ["remaining_hits", "depleted", "fruit_stock", "fruit_next_regrow_time", "pond_fish_stock", "fresh_water_stock"]:
		if saved.has(property_name):
			interactable.set(property_name, saved[property_name])
	return true

func save_interactable(interactable: Node) -> bool:
	if not is_instance_valid(interactable):
		return false
	var stable_id := str(interactable.get("stable_id")).strip_edges()
	if stable_id.is_empty():
		return false
	var state_key := "interactable:" + stable_id
	var had_previous := _object_states.has(state_key)
	var previous_state: Dictionary = _object_states[state_key].duplicate(true) if had_previous else {}
	var saved_state: Dictionary = {}
	for property_name in ["remaining_hits", "depleted", "fruit_stock", "fruit_next_regrow_time", "pond_fish_stock", "fresh_water_stock"]:
		var value: Variant = interactable.get(property_name)
		if value != null:
			saved_state[property_name] = value
	_object_states[state_key] = saved_state
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null:
		if not persistence.has_method("save_snapshot") or not bool(persistence.call("save_snapshot")):
			if had_previous:
				_object_states[state_key] = previous_state
			else:
				_object_states.erase(state_key)
			return false
		# Gen26 is authoritative; this legacy Gen19 registry is only a mirror.
		if not _save_world_state():
			push_warning("GEN31: legacy registry mirror failed after authoritative Gen26 commit.")
		return true
	if not _save_world_state():
		if had_previous:
			_object_states[state_key] = previous_state
		else:
			_object_states.erase(state_key)
		return false
	return true


func _commit_shared_snapshot_before_registry_write() -> bool:
	# Gen26 contains the matching actor inventories and world-object registry.
	# Commit that atomic snapshot before mirroring it into the legacy Gen19 file.
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence == null:
		return true
	if not persistence.has_method("save_snapshot"):
		return false
	return bool(persistence.call("save_snapshot"))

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
	if _registry_write_error_override != OK:
		return false
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("objects", "states", _object_states)
	return config.save(SAVE_PATH) == OK
