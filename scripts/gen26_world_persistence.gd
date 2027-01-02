extends Node
## Gen26 versioned authoritative snapshot and bounded client-side offline catch-up.
## Conservative offline policy: only the existing passive survival model advances.
## No movement, gathering, decisions, learning, memories or world events are fabricated.

const SAVE_PATH := "user://gen26_world_snapshot.cfg"
const TEMP_PATH := "user://gen26_world_snapshot.tmp"
const BACKUP_PATH := "user://gen26_world_snapshot.bak"
const SCHEMA_VERSION := 3
const CATCH_UP_STEP_SECONDS := 5.0
const MAX_CATCH_UP_SECONDS_PER_LAUNCH := 300.0
const AUTOSAVE_INTERVAL_SECONDS := 30.0

var resident: Node
var _last_accounted_unix := 0.0
var _pending_catch_up_seconds := 0.0
var _last_catch_up_wall_unix := 0.0
var _catch_up_seconds_this_launch := 0.0
var _save_clock := 0.0
var _world_time_seconds := 0.0
var _catching_up := false
var _primary_invalid := false
var _recovery_blocked := false
var _migration_pending := false
var _promotion_error_override := OK
var _promotion_error_injected := false
var last_diagnostic := "new_world"
var _save_attempts := 0
var _save_successes := 0
var _save_failures := 0
var _last_save_duration_ms := 0.0
var _last_save_size_bytes := 0
var _catch_up_chunks_processed := 0
var _catch_up_simulated_seconds := 0.0

func attach_resident(actor: Node) -> void:
	resident = actor
	call_deferred("_restore_and_resume")

func get_world_time_seconds() -> float:
	return _world_time_seconds

func is_offline_catch_up_active() -> bool:
	return _catching_up

func _process(delta: float) -> void:
	if not is_instance_valid(resident):
		return
	if _catching_up:
		_advance_one_chunk()
		return
	_world_time_seconds += delta
	_save_clock += delta
	if _save_clock >= AUTOSAVE_INTERVAL_SECONDS:
		_save_clock = 0.0
		save_snapshot()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_snapshot()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		# Background time is another offline interval; reload the committed
		# snapshot and resume bounded catch-up before Frank acts again.
		_restore_and_resume(false)

func _restore_and_resume(reset_launch_budget: bool = true) -> void:
	if not is_instance_valid(resident):
		return
	var loaded := _load_valid_snapshot()
	if loaded.is_empty():
		if _recovery_blocked:
			last_diagnostic = "save_recovery_blocked_existing_files_preserved"
			push_error("GEN26: no valid snapshot or backup; refusing to overwrite existing save files.")
			return
		_last_accounted_unix = Time.get_unix_time_from_system()
		save_snapshot()
		last_diagnostic = "new_world_snapshot_created"
		return
	_apply_snapshot(loaded)
	if _migration_pending:
		if not save_snapshot():
			last_diagnostic = "schema_migration_commit_failed_previous_save_preserved"
			push_error("GEN26: migrated snapshot could not be committed; previous save retained.")
			return
		_migration_pending = false
	if resident.get("is_thinking") != null:
		resident.set("is_thinking", false)
	var now := Time.get_unix_time_from_system()
	var elapsed := _safe_elapsed_seconds(now, _last_accounted_unix)
	if elapsed < 0.0:
		last_diagnostic = "clock_rollback_detected_no_negative_progression"
		_pending_catch_up_seconds = 0.0
		_last_accounted_unix = now
		save_snapshot()
		return
	_pending_catch_up_seconds += elapsed
	_last_accounted_unix = now
	_last_catch_up_wall_unix = now
	if reset_launch_budget:
		_catch_up_seconds_this_launch = 0.0
	_catching_up = _pending_catch_up_seconds > 0.5
	if not _catching_up:
		last_diagnostic = "world_resumed_no_offline_interval"
		return
	resident.set_process(false)
	resident.set_physics_process(false)
	last_diagnostic = "offline_catch_up_active"
	save_snapshot()
	print("GEN26: offline_catch_up_seconds=%.2f policy=passive_survival_only" % _pending_catch_up_seconds)

func _advance_one_chunk() -> void:
	if _catch_up_seconds_this_launch >= MAX_CATCH_UP_SECONDS_PER_LAUNCH:
		_finish_catch_up_budget()
		return
	_account_catch_up_wall_time()
	if _pending_catch_up_seconds <= 0.5:
		_complete_catch_up()
		return
	var step := minf(CATCH_UP_STEP_SECONDS, _pending_catch_up_seconds)
	var model: Variant = resident.get("_survival_model")
	if model != null and resident.get("survival_status") != "dead":
		var result: Dictionary = model.call("advance", step, float(resident.get("hunger")), float(resident.get("hydration")), float(resident.get("energy")), 0.0, false, false, false)
		resident.set("hunger", float(result.get("hunger", resident.get("hunger"))))
		resident.set("hydration", float(result.get("hydration", resident.get("hydration"))))
		resident.set("energy", float(result.get("stamina", resident.get("energy"))))
		resident.set("health", float(result.get("health", resident.get("health"))))
	_pending_catch_up_seconds = maxf(0.0, _pending_catch_up_seconds - step)
	# Offline catch-up advances passive survival only; active environment time
	# remains frozen so Gen31 lifecycle events cannot occur while backgrounded.
	_catch_up_seconds_this_launch += step
	# Apply terminal survival transitions before writing the chunk checkpoint.
	# This keeps offline progression consistent with live simulation and avoids
	# persisting an alive actor whose health has already reached zero.
	if (float(resident.get("health")) <= 0.0 or float(resident.get("hunger")) <= 0.0 or float(resident.get("hydration")) <= 0.0) and resident.get("survival_status") != "dead":
		if resident.has_method("_die_from_deprivation"):
			if float(resident.get("health")) <= 0.0:
				resident.call("_die_from_deprivation", "I died because my health reached zero.")
			else:
				resident.call("_die_from_deprivation")
	if not save_snapshot():
		_catching_up = false
		resident.set_process(true)
		resident.set_physics_process(true)
		last_diagnostic = "catch_up_checkpoint_failed"
		push_error("GEN26: catch-up stopped because its checkpoint could not be committed.")
		return
	_catch_up_chunks_processed += 1
	_catch_up_simulated_seconds += step
	if _pending_catch_up_seconds <= 0.5:
		_complete_catch_up()
	elif _catch_up_seconds_this_launch >= MAX_CATCH_UP_SECONDS_PER_LAUNCH:
		_finish_catch_up_budget()

func _account_catch_up_wall_time() -> void:
	var wall_now := Time.get_unix_time_from_system()
	_pending_catch_up_seconds += maxf(0.0, wall_now - _last_catch_up_wall_unix)
	_last_catch_up_wall_unix = wall_now
	_last_accounted_unix = wall_now

func _complete_catch_up() -> void:
	_pending_catch_up_seconds = 0.0
	_catching_up = false
	resident.set_process(true)
	resident.set_physics_process(true)
	last_diagnostic = "offline_catch_up_complete"
	save_snapshot()
	print("GEN26: offline_catch_up_complete_seconds=%.2f" % _catch_up_seconds_this_launch)

func _finish_catch_up_budget() -> void:
	_catching_up = false
	resident.set_process(true)
	resident.set_physics_process(true)
	last_diagnostic = "catch_up_budget_reached_remaining_debt_preserved"
	# The unprocessed debt is stored separately from the real timestamp.
	# Normal play/autosaves may advance the timestamp without losing that debt.
	save_snapshot()

func save_snapshot() -> bool:
	var started_usec := Time.get_ticks_usec()
	_save_attempts += 1
	var succeeded := _save_snapshot_impl()
	_last_save_duration_ms = float(Time.get_ticks_usec() - started_usec) / 1000.0
	if succeeded:
		_save_successes += 1
		var saved_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if saved_file != null:
			_last_save_size_bytes = saved_file.get_length()
			saved_file.close()
	else:
		_save_failures += 1
	return succeeded

func _save_snapshot_impl() -> bool:
	if not is_instance_valid(resident) or _recovery_blocked:
		return false
	if _catching_up:
		_account_catch_up_wall_time()
	else:
		_last_accounted_unix = Time.get_unix_time_from_system()
	var config := ConfigFile.new()
	config.set_value("meta", "schema_version", SCHEMA_VERSION)
	config.set_value("meta", "last_accounted_unix", _last_accounted_unix)
	config.set_value("meta", "world_time_seconds", _world_time_seconds)
	config.set_value("meta", "pending_catch_up_seconds", _pending_catch_up_seconds)
	config.set_value("world", "resident", _capture_snapshot())
	var error := config.save(TEMP_PATH)
	if error != OK:
		push_error("GEN26: temporary snapshot write failed: %s" % error_string(error))
		return false
	var validation := ConfigFile.new()
	if validation.load(TEMP_PATH) != OK or int(validation.get_value("meta", "schema_version", 0)) != SCHEMA_VERSION:
		push_error("GEN26: temporary snapshot validation failed; existing save retained.")
		return false
	var checked: Variant = validation.get_value("world", "resident", {})
	if not checked is Dictionary or not _is_valid_snapshot(checked) or str(checked.get("actor_id", "")) != str(resident.get("stable_actor_id")):
		push_error("GEN26: temporary snapshot actor validation failed; existing save retained.")
		return false
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	var absolute_temp := ProjectSettings.globalize_path(TEMP_PATH)
	var absolute_backup := ProjectSettings.globalize_path(BACKUP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if _primary_invalid:
			DirAccess.remove_absolute(absolute_save)
		else:
			if FileAccess.file_exists(BACKUP_PATH):
				DirAccess.remove_absolute(absolute_backup)
			var backup_error := DirAccess.rename_absolute(absolute_save, absolute_backup)
			if backup_error != OK:
				push_error("GEN26: could not preserve previous valid snapshot: %s" % error_string(backup_error))
				return false
	var promote_error := _promote_temp_snapshot(absolute_temp, absolute_save)
	if promote_error != OK:
		if FileAccess.file_exists(BACKUP_PATH) and not FileAccess.file_exists(SAVE_PATH):
			DirAccess.rename_absolute(absolute_backup, absolute_save)
		if _promotion_error_injected:
			push_warning("GEN26 TEST: injected snapshot promotion failure; previous save restored.")
			_promotion_error_injected = false
		else:
			push_error("GEN26: snapshot promotion failed: %s" % error_string(promote_error))
		return false
	_last_accounted_unix = float(validation.get_value("meta", "last_accounted_unix", _last_accounted_unix))
	_primary_invalid = false
	return true

func _promote_temp_snapshot(absolute_temp: String, absolute_save: String) -> Error:
	# A deterministic override lets the regression suite exercise the final
	# promotion failure path without depending on filesystem permission races.
	if _promotion_error_override != OK:
		_promotion_error_injected = true
		return _promotion_error_override
	return DirAccess.rename_absolute(absolute_temp, absolute_save)

func _is_valid_snapshot(data: Dictionary) -> bool:
	# Validate authoritative fields before accepting a save or promoting a new one.
	for required_key in ["actor_id", "position", "rotation", "state", "survival_status", "hunger", "hydration", "energy", "health", "inventory", "cognition", "survival_model", "activity_record"]:
		if not data.has(required_key):
			return false
	if str(data.get("actor_id", "")).strip_edges().is_empty():
		return false
	if not data.get("position") is Vector3 or not data.get("rotation") is Vector3:
		return false
	var snapshot_state := str(data.get("state", ""))
	var snapshot_status := str(data.get("survival_status", ""))
	if snapshot_state.is_empty() or snapshot_status not in ["alive", "unconscious", "dead"]:
		return false
	if snapshot_status == "unconscious" and snapshot_state != "unconscious":
		return false
	if snapshot_status == "dead" and snapshot_state != "dead":
		return false
	if snapshot_status == "alive" and snapshot_state in ["dead", "unconscious"]:
		return false
	for numeric_key in ["hunger", "hydration", "energy", "health"]:
		var value: Variant = data.get(numeric_key)
		if not (value is int or value is float) or not is_finite(float(value)) or float(value) < 0.0 or float(value) > 100.0:
			return false
	var snapshot_health := float(data.get("health", 0.0))
	if snapshot_status == "dead" and snapshot_health != 0.0:
		return false
	if snapshot_status != "dead" and snapshot_health <= 0.0:
		return false
	for dictionary_key in ["inventory", "cognition", "survival_model"]:
		if not data.get(dictionary_key) is Dictionary:
			return false
	if data.has("player_inventory") and not data.get("player_inventory") is Dictionary:
		return false
	if data.has("world_objects") and not data.get("world_objects") is Dictionary:
		return false
	if data.has("world_objects_authoritative") and not data.get("world_objects_authoritative") is bool:
		return false
	if data.has("activity_history") and not data.get("activity_history") is Array:
		return false
	return true

func _stable_target_id(candidate: Node) -> String:
	if not is_instance_valid(candidate):
		return ""
	for property in candidate.get_property_list():
		var property_name := str(property.get("name", ""))
		if property_name in ["stable_id", "stable_object_id", "stable_resource_id"]:
			return str(candidate.get(property_name))
	return ""

func _is_restored_action_target_valid(action_state: String, candidate: Node3D) -> bool:
	if not is_instance_valid(candidate) or not is_instance_valid(resident):
		return false
	match action_state:
		"seek_food", "collect_food":
			return candidate.has_method("get_observation") and candidate.has_method("can_interact") and bool(candidate.call("can_interact", resident))
		"approach_object":
			if not candidate is RigidBody3D or not candidate.has_method("get_world_affordances") or not candidate.has_method("can_be_manipulated_by"):
				return false
			var affordances: Dictionary = candidate.call("get_world_affordances", resident)
			return bool(affordances.get("can_pick_up", false)) and bool(candidate.call("can_be_manipulated_by", resident)) and not (candidate as RigidBody3D).freeze
		"collect_water":
			return candidate.has_method("collect_fresh_water")
		"approach_player":
			return candidate.is_in_group("player")
		"sleep", "rest":
			return candidate == resident or candidate.is_in_group("frank_rest_spot")
		"carry_object":
			# Held-body attachment is not part of the snapshot contract. Never
			# resume a carry action without reconstructing its physical ownership.
			return false
		_:
			return true

func _restored_action_requires_target(action_state: String) -> bool:
	return action_state in ["seek_food", "collect_food", "approach_object", "collect_water", "approach_player", "carry_object"]

func _capture_snapshot() -> Dictionary:
	if resident.has_method("_sync_action_lifecycle"):
		resident.call("_sync_action_lifecycle")
	var canonical_action: Dictionary = resident.get("_action_record").duplicate(true) if resident.get("_action_record") is Dictionary else {}
	var cognition: Variant = resident.get("_cognitive_core")
	var survival: Variant = resident.get("_survival_model")
	var resources: Variant = resident.get("_resources")
	var rng: Variant = resident.get("_rng")
	var world_manager := get_tree().get_first_node_in_group("world_state_manager")
	var world_objects: Dictionary = world_manager.get("_object_states").duplicate(true) if world_manager != null and world_manager.get("_object_states") is Dictionary else {}
	var player := get_tree().get_first_node_in_group("player")
	var player_resources: Variant = player.get_node_or_null("ActorResources") if player != null else null
	var natural_resources: Array[Dictionary] = []
	for item in get_tree().get_nodes_in_group("gen19_natural_resources"):
		if item is Node3D and is_instance_valid(item):
			natural_resources.append({"id": str(item.get("stable_resource_id")), "position": item.global_position, "rotation": item.global_rotation, "material_kind": str(item.get("material_kind")), "material_mass": float(item.get("material_mass")), "hardness": float(item.get("hardness")), "durability": float(item.get("durability"))})
	var data := {
		"actor_id": str(resident.get("stable_actor_id")),
		"position": resident.global_position,
		"rotation": resident.global_rotation,
		"state": str(resident.get("state")),
		"activity_history": resident.get("_action_history").duplicate(true) if resident.get("_action_history") is Array else [],
		"activity_record": canonical_action if not canonical_action.is_empty() else {
			"action_id": str(resident.get("state")),
			"goal": str(resident.get("state")),
			"target_name": str(resident.get("target").name) if is_instance_valid(resident.get("target")) else "",
			"target_id": _stable_target_id(resident.get("target")),
			"status": "active" if str(resident.get("state")) not in ["idle", "dead", "unconscious"] else str(resident.get("state")),
			"phase": str(resident.get("state")),
			"recovery_attempts": int(resident.get("_travel_recovery_attempts")),
			"cancel_reason": str(resident.get("_last_action_cancel_reason"))
		},
		"survival_status": str(resident.get("survival_status")),
		"hunger": float(resident.get("hunger")),
		"hydration": float(resident.get("hydration")),
		"energy": float(resident.get("energy")),
		"health": float(resident.get("health")),
		"curiosity": float(resident.get("curiosity")),
		"traits": resident.get("traits").duplicate(true),
		"player_name": str(resident.get("player_name")),
		"memories": resident.get("_memories").duplicate(true),
		"world_facts": resident.get("_world_facts").duplicate(true),
		"learned_facts": resident.get("_learned_facts").duplicate(true),
		"knows_sleep_restores_stamina": bool(resident.get("_knows_sleep_restores_stamina")),
		"asked_player_name": bool(resident.get("_asked_player_name")),
		"inventory": resources.call("get_inventory_snapshot") if resources != null else {},
		"cognition": cognition.call("save_state") if cognition != null else {},
		"survival_model": survival.call("save_state") if survival != null else {},
		"world_objects": world_objects,
		# Schema 3 makes this shared snapshot the commit record for actor
		# inventories and world-object state; the Gen19 file is its mirror.
		"world_objects_authoritative": world_manager != null and world_manager.get("_object_states") is Dictionary,
		"natural_resources": natural_resources,
		"rng_state": int(rng.get("state")) if rng != null else 0,
		"explore_target": resident.get("_explore_target"),
		"explore_clock": float(resident.get("_explore_clock")),
		"sleep_clock": float(resident.get("_sleep_clock")),
		"eat_clock": float(resident.get("_eat_clock")),
		"survival_action_clock": float(resident.get("_survival_action_clock")),
		"passout_clock": float(resident.get("_passout_clock")),
		"passout_grace_clock": float(resident.get("_passout_grace_clock")),
		"target_name": str(resident.get("target").name) if is_instance_valid(resident.get("target")) else ""
	}
	if player_resources != null:
		data["player_inventory"] = player_resources.call("get_inventory_snapshot")
	return data

func _cancel_restored_action(reason: String) -> void:
	resident.set("state", "idle")
	resident.set("_last_action_cancel_reason", reason)
	resident.set("_travel_recovery_attempts", 0)
	if resident.get("_action_record") is Dictionary:
		var cancelled_record: Dictionary = resident.get("_action_record").duplicate(true)
		cancelled_record["status"] = "cancelled"
		cancelled_record["result"] = "cancelled"
		cancelled_record["cancel_reason"] = reason
		var preconditions: Dictionary = cancelled_record.get("preconditions", {})
		preconditions["target_available"] = false
		cancelled_record["preconditions"] = preconditions
		resident.set("_action_record", cancelled_record)

func _apply_snapshot(data: Dictionary) -> void:
	# A restored/cancelled action must never inherit a pre-pause route or
	# residual body velocity. A valid target will be routed again from the
	# restored world state on the next action update.
	if resident.has_method("_clear_navigation_goal"):
		resident.call("_clear_navigation_goal")
	if resident is CharacterBody3D:
		(resident as CharacterBody3D).velocity = Vector3.ZERO
	for key in ["hunger", "hydration", "energy", "health", "curiosity", "survival_status", "state", "player_name"]:
		if data.has(key):
			resident.set(key, data[key])
	if data.get("position") is Vector3:
		resident.global_position = data["position"]
	if data.get("rotation") is Vector3:
		resident.global_rotation = data["rotation"]
	if data.get("explore_target") is Vector3:
		resident.set("_explore_target", data["explore_target"])
	for pair in [["explore_clock", "_explore_clock"], ["sleep_clock", "_sleep_clock"], ["eat_clock", "_eat_clock"], ["survival_action_clock", "_survival_action_clock"], ["passout_clock", "_passout_clock"], ["passout_grace_clock", "_passout_grace_clock"]]:
		resident.set(pair[1], float(data.get(pair[0], 0.0)))
	var activity_record: Dictionary = data.get("activity_record", {})
	if resident.get("_action_record") is Dictionary:
		resident.set("_action_record", activity_record.duplicate(true))
	if resident.get("_action_history") is Array and data.get("activity_history") is Array:
		var restored_action_history: Array[Dictionary] = []
		for saved_action in data["activity_history"]:
			if saved_action is Dictionary:
				restored_action_history.append(saved_action.duplicate(true))
		resident.set("_action_history", restored_action_history)
		var saved_action_id := str(activity_record.get("action_id", ""))
		if saved_action_id.contains(":"):
			resident.set("_action_sequence", maxi(int(resident.get("_action_sequence")), int(saved_action_id.get_slice(":", 1))))
	var target_name := str(activity_record.get("target_name", data.get("target_name", "")))
	resident.set("target", null)
	resident.set("_last_action_cancel_reason", "")
	resident.set("_travel_recovery_attempts", int(activity_record.get("recovery_attempts", 0)))
	var restored_action_state := str(data.get("state", "idle"))
	if not target_name.is_empty():
		var restored_target := get_tree().root.find_child(target_name, true, false)
		if restored_target is Node3D:
			var expected_target_id := str(activity_record.get("target_id", ""))
			var actual_target_id := _stable_target_id(restored_target)
			if expected_target_id.is_empty() or actual_target_id == expected_target_id:
				if _is_restored_action_target_valid(restored_action_state, restored_target):
					resident.set("target", restored_target)
				else:
					_cancel_restored_action("Target is no longer available for the saved action; action safely cancelled.")
			else:
				_cancel_restored_action("Target identity changed while the world was unloaded; action safely cancelled.")
		else:
			_cancel_restored_action("Target no longer exists after restore; action safely cancelled.")
	elif _restored_action_requires_target(restored_action_state):
		_cancel_restored_action("Saved action requires a target, but none was restored; action safely cancelled.")
	if data.get("traits") is Dictionary:
		resident.set("traits", data["traits"].duplicate(true))
	for key in ["_memories", "_world_facts", "_learned_facts"]:
		var saved_value: Variant = data.get(key.trim_prefix("_"))
		if saved_value is Array or saved_value is Dictionary:
			resident.set(key, saved_value.duplicate(true))
	resident.set("_knows_sleep_restores_stamina", bool(data.get("knows_sleep_restores_stamina", false)))
	resident.set("_asked_player_name", bool(data.get("asked_player_name", false)))
	var world_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_manager != null and data.get("world_objects") is Dictionary:
		var restored_world_objects: Dictionary = data["world_objects"].duplicate(true)
		# Pre-schema-3 saves predate the shared transaction commit. Merge the
		# independently persisted Gen19 registry once during migration, then
		# save a schema-3 snapshot that becomes the authoritative commit record.
		if not bool(data.get("world_objects_authoritative", false)):
			var already_loaded: Variant = world_manager.get("_object_states")
			if already_loaded is Dictionary:
				for object_key in already_loaded:
					var latest_value: Variant = already_loaded[object_key]
					restored_world_objects[object_key] = latest_value.duplicate(true) if latest_value is Dictionary else latest_value
		world_manager.set("_object_states", restored_world_objects)
		# Interactables enter the scene before this snapshot is restored. Reapply
		# the selected authoritative registry to instantiated nodes and sync
		# the legacy mirror only after the Gen26 snapshot has been committed.
		for interactable in get_tree().get_nodes_in_group("survival_interactables"):
			if is_instance_valid(interactable) and world_manager.has_method("restore_interactable"):
				world_manager.call("restore_interactable", interactable)
				if interactable.has_method("_sync_stock_visuals"):
					interactable.call_deferred("_sync_stock_visuals")
		if world_manager.has_method("_save_world_state"):
			world_manager.call("_save_world_state")
	var resources_by_id: Dictionary = {}
	for item in get_tree().get_nodes_in_group("gen19_natural_resources"):
		if item is Node3D:
			resources_by_id[str(item.get("stable_resource_id"))] = item
	for saved_resource in data.get("natural_resources", []):
		if not saved_resource is Dictionary:
			continue
		var resource: Variant = resources_by_id.get(str(saved_resource.get("id", "")))
		if resource == null:
			continue
		if saved_resource.get("position") is Vector3:
			resource.global_position = saved_resource["position"]
		if saved_resource.get("rotation") is Vector3:
			resource.global_rotation = saved_resource["rotation"]
		for property_name in ["material_kind", "material_mass", "hardness", "durability"]:
			if saved_resource.has(property_name):
				resource.set(property_name, saved_resource[property_name])
	var inventory: Variant = resident.get("_resources")
	if inventory != null and data.get("inventory") is Dictionary:
		inventory.call("restore_inventory_snapshot", data["inventory"])
	var player := get_tree().get_first_node_in_group("player")
	var player_resources: Variant = player.get_node_or_null("ActorResources") if player != null else null
	if player_resources != null and data.get("player_inventory") is Dictionary:
		player_resources.call("restore_inventory_snapshot", data["player_inventory"])
	var cognition: Variant = resident.get("_cognitive_core")
	if cognition != null and data.get("cognition") is Dictionary:
		cognition.call("restore_state", data["cognition"])
	var survival: Variant = resident.get("_survival_model")
	if survival != null and data.get("survival_model") is Dictionary:
		survival.call("restore_state", data["survival_model"])
	var rng: Variant = resident.get("_rng")
	if rng != null and int(data.get("rng_state", 0)) != 0:
		rng.set("state", int(data["rng_state"]))

func _safe_elapsed_seconds(now_unix: float, saved_unix: float) -> float:
	if not is_finite(now_unix) or not is_finite(saved_unix) or saved_unix <= 0.0 or now_unix < saved_unix:
		return -1.0
	return maxf(0.0, now_unix - saved_unix)

func _migrate_snapshot(version: int, source: Dictionary) -> Dictionary:
	# Schema 2 formalised the activity record. Schema 3 promotes the shared
	# actor/world snapshot to the authoritative transaction commit; older
	# snapshots intentionally omit the authority marker so the Gen19 registry
	# can be merged once before the migrated snapshot is committed.
	if version == 1:
		var migrated := source.duplicate(true)
		migrated["activity_record"] = {
			"action_id": str(migrated.get("state", "idle")),
			"target_name": str(migrated.get("target_name", ""))
		}
		return migrated
	if version == 2:
		return source.duplicate(true)
	if version == SCHEMA_VERSION:
		return source.duplicate(true)
	return {}

func _load_valid_snapshot() -> Dictionary:
	_primary_invalid = false
	_recovery_blocked = false
	_migration_pending = false
	for path in [SAVE_PATH, BACKUP_PATH]:
		var config := ConfigFile.new()
		if config.load(path) != OK:
			continue
		var version := int(config.get_value("meta", "schema_version", 0))
		if version < 1 or version > SCHEMA_VERSION:
			continue
		var data: Variant = config.get_value("world", "resident", {})
		var original_version := version
		if data is Dictionary:
			data = _migrate_snapshot(version, data)
		var saved_unix := float(config.get_value("meta", "last_accounted_unix", 0.0))
		var saved_world_time := float(config.get_value("meta", "world_time_seconds", 0.0))
		var saved_pending := float(config.get_value("meta", "pending_catch_up_seconds", 0.0))
		if data is Dictionary and _is_valid_snapshot(data) and is_finite(saved_unix) and saved_unix > 0.0 and is_finite(saved_world_time) and saved_world_time >= 0.0 and is_finite(saved_pending) and saved_pending >= 0.0 and saved_pending <= 315360000.0:
			_last_accounted_unix = saved_unix
			_world_time_seconds = saved_world_time
			_pending_catch_up_seconds = saved_pending
			if original_version < SCHEMA_VERSION:
				_migration_pending = true
			if path == BACKUP_PATH:
				_primary_invalid = true
				last_diagnostic = "primary_save_invalid_restored_from_backup"
				push_warning("GEN26: primary snapshot invalid; recovered previous verified snapshot.")
			return data
	_recovery_blocked = FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)
	return {}

func get_runtime_metrics() -> Dictionary:
	return {
		"save_attempts": _save_attempts,
		"save_successes": _save_successes,
		"save_failures": _save_failures,
		"last_save_duration_ms": snappedf(_last_save_duration_ms, 0.01),
		"last_save_size_bytes": _last_save_size_bytes,
		"catch_up_chunks_processed": _catch_up_chunks_processed,
		"catch_up_simulated_seconds": snappedf(_catch_up_simulated_seconds, 0.01),
		"pending_catch_up_seconds": snappedf(_pending_catch_up_seconds, 0.01),
		"catch_up_seconds_this_launch": snappedf(_catch_up_seconds_this_launch, 0.01),
		"catching_up": _catching_up,
		"recovery_blocked": _recovery_blocked
	}

func get_activity_label() -> String:
	if _catching_up:
		return "Resuming world…"
	if _recovery_blocked:
		return "Save recovery needed"
	if not is_instance_valid(resident):
		return "Loading…"
	var current := str(resident.get("state"))
	if current == "dead":
		return "Dead"
	if current == "unconscious":
		return "Unconscious"
	if bool(resident.get("is_thinking")):
		return "Thinking…"
	if current == "idle":
		return "Idle"
	var labels := {
		"approach_object": "Inspecting a resource",
		"carry_object": "Moving an object",
		"seek_food": "Searching for food",
		"seek_water": "Searching for water",
		"collect_water": "Collecting water",
		"drink": "Drinking",
		"seek_rest": "Finding a place to rest",
		"sleep": "Sleeping",
		"collect_food": "Gathering food",
		"eat": "Eating",
		"explore": "Exploring",
		"rest": "Resting",
		"approach_player": "Approaching you"
	}
	return str(labels.get(current, "Activity unavailable"))
