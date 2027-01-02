extends SceneTree
## Gen26 snapshot round-trip, validation, recovery, pending-debt and activity tests.

class FakeWorldStateManager extends Node:
	var _object_states: Dictionary = {}

	func save_object(body: Node3D) -> bool:
		if not is_instance_valid(body) or not body.is_in_group("world_manipulable"):
			return false
		var object_id := str(body.get("stable_object_id"))
		_object_states[object_id] = {"position": body.position, "rotation": body.rotation}
		return true

class FakeTarget extends Node3D:
	var stable_id := "gen28_target_a"

class FakeResident extends CharacterBody3D:
	var stable_actor_id := "gen26_test_frank"
	var state := "explore"
	var survival_status := "alive"
	var hunger := 76.0
	var hydration := 71.0
	var energy := 84.0
	var health := 100.0
	var curiosity := 42.0
	var traits := {"curiosity": 0.7, "caution": 0.6}
	var player_name := "Tester"
	var is_thinking := false
	var _memories: Array[Dictionary] = [{"event": "test memory"}]
	var _world_facts: Dictionary = {"pond": {"kind": "water"}}
	var _learned_facts: Dictionary = {"water": "fresh"}
	var _knows_sleep_restores_stamina := true
	var _asked_player_name := true
	var _resources: Variant = null
	var _cognitive_core: Variant = null
	var _survival_model: Variant = null
	var _rng: Variant = null
	var _explore_target := Vector3(3.0, 0.0, 4.0)
	var _explore_clock := 2.0
	var _sleep_clock := 0.0
	var _eat_clock := 0.0
	var _survival_action_clock := 0.0
	var _passout_clock := 0.0
	var _passout_grace_clock := 0.0
	var _travel_recovery_attempts := 0
	var _last_action_cancel_reason := ""
	var _action_record: Dictionary = {}
	var _action_sequence := 0

	func _sync_action_lifecycle() -> void:
		if state in ["idle", "dead", "unconscious"]:
			return
		if _action_record.is_empty() or str(_action_record.get("phase", "")) != state:
			_action_sequence += 1
			var goal := "water" if state in ["seek_water", "collect_water", "drink"] else state
			_action_record = {
				"action_id": "%s:%d" % [stable_actor_id, _action_sequence],
				"goal": goal,
				"phase": state,
				"status": "active",
				"result": "pending",
				"started_at_unix": 1.0,
				"timeout_seconds": 90.0,
				"retry_budget": 3,
				"target_name": target.name if is_instance_valid(target) else "",
				"target_id": target.stable_id if is_instance_valid(target) else "",
				"preconditions": {"target_required": true, "target_available": is_instance_valid(target), "actor_alive": true},
				"cancel_reason": ""
			}
	var _navigation_goal_active := false
	var _navigation_goal_target_id := 0
	var _navigation_direction := Vector3.ZERO
	var target: Node3D = null

	func _clear_navigation_goal() -> void:
		_navigation_goal_active = false
		_navigation_goal_target_id = 0
		_navigation_direction = Vector3.ZERO

	func _die_from_deprivation(reason: String = "I died during offline catch-up.") -> void:
		health = 0.0
		if _survival_model != null:
			_survival_model.set("health", 0.0)
		survival_status = "dead"
		state = "dead"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.tmp", "user://gen26_world_snapshot.bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var manager_script = load("res://scripts/gen26_world_persistence.gd")
	assert(manager_script != null, "Gen26 persistence manager must load")
	var frank := FakeResident.new()
	frank._memories = [{"event": "test memory"}, {"event": "legacy_gen25_memory", "summary": "Loaded before Gen26 manager startup"}]
	frank._world_facts = {"pond": {"kind": "water"}, "legacy_river": {"kind": "water"}}
	frank._learned_facts = {"legacy_tool": "known"}
	root.add_child(frank)
	var player_scene: PackedScene = load("res://scenes/player.tscn")
	var real_player := player_scene.instantiate()
	var player_resources := Node.new()
	player_resources.name = "ActorResources"
	player_resources.set_script(load("res://scripts/actor_resources.gd"))
	real_player.add_child(player_resources)
	root.add_child(real_player)
	assert(bool(player_resources.call("add", "fruit", 3)), "Player persistence fixture must receive fruit")
	var movable_resource := RigidBody3D.new()
	movable_resource.set_script(load("res://scripts/natural_resource.gd"))
	movable_resource.set("stable_resource_id", "gen27_player_moved_resource")
	movable_resource.position = Vector3(4.0, 0.0, 5.0)
	root.add_child(movable_resource)
	var world_registry := FakeWorldStateManager.new()
	world_registry._object_states = {"pond": {"fresh_water_stock": 18}}
	world_registry.add_to_group("world_state_manager")
	root.add_child(world_registry)
	var manager := Node.new()
	manager.set_script(manager_script)
	root.add_child(manager)
	manager.call("attach_resident", frank)
	manager.add_to_group("gen26_world_persistence")
	await process_frame
	# Player drop/throw must save the moved object's transform into the same
	# Gen26 snapshot that captures Frank's and the player's inventories.
	real_player.call("_save_world_snapshot", movable_resource)
	assert(world_registry._object_states.has("gen27_player_moved_resource"), "Player-released natural objects must be entered in the world registry")
	var player_move_config := ConfigFile.new()
	assert(player_move_config.load("user://gen26_world_snapshot.cfg") == OK, "Player object movement must commit the Gen26 snapshot")
	var player_move_snapshot: Dictionary = player_move_config.get_value("world", "resident", {})
	var player_move_world: Dictionary = player_move_snapshot.get("world_objects", {})
	assert(player_move_world.has("gen27_player_moved_resource") and player_move_world["gen27_player_moved_resource"].get("position") == Vector3(4.0, 0.0, 5.0), "Player object transform must be present in the durable shared world snapshot")
	assert(FileAccess.file_exists("user://gen26_world_snapshot.cfg"), "A new world must create a valid first snapshot")
	var imported_legacy := ConfigFile.new()
	assert(imported_legacy.load("user://gen26_world_snapshot.cfg") == OK, "First Gen26 snapshot must be readable")
	var imported_resident: Dictionary = imported_legacy.get_value("world", "resident", {})
	assert(imported_resident.get("memories", []).size() == 2 and imported_resident.get("world_facts", {}).has("legacy_river") and imported_resident.get("learned_facts", {}).has("legacy_tool"), "First Gen26 snapshot must import already-loaded Gen25 memories, world facts and learning")
	assert(manager.call("get_activity_label") == "Exploring", "Activity label must reflect Frank's actual action state")
	# Gen28: an interrupted supported action may resume only when its target
	# still exists with the same stable identity.
	var resume_target := FakeTarget.new()
	resume_target.name = "Gen28ResumeTarget"
	root.add_child(resume_target)
	frank.state = "seek_water"
	frank.target = resume_target
	assert(bool(manager.call("save_snapshot")), "Active Gen28 action must be included in the durable snapshot")
	var active_snapshot: Dictionary = manager.call("_load_valid_snapshot")
	var saved_action: Dictionary = active_snapshot.get("activity_record", {})
	assert(str(saved_action.get("action_id", "")).begins_with("gen26_test_frank:") and saved_action.get("goal") == "water" and saved_action.get("phase") == "seek_water" and saved_action.get("target_name") == "Gen28ResumeTarget" and saved_action.get("status") == "active", "Snapshot must preserve unique canonical action identity, goal, phase, target and active lifecycle status")
	assert(saved_action.has("started_at_unix") and saved_action.has("timeout_seconds") and saved_action.has("retry_budget") and saved_action.get("preconditions", {}).get("target_available", false), "Canonical action record must persist start time, timeout, retry budget and target preconditions")
	frank.state = "idle"
	frank.target = null
	frank._navigation_goal_active = true
	frank._navigation_goal_target_id = resume_target.get_instance_id()
	frank._navigation_direction = Vector3.FORWARD
	frank.velocity = Vector3(1.0, 0.0, 0.0)
	manager.call("_apply_snapshot", active_snapshot)
	assert(frank.state == "seek_water" and frank.target == resume_target, "A still-valid action target must be restored for safe resumption")
	assert(frank.get("_action_record").get("action_id") == saved_action.get("action_id") and frank.get("_action_record").get("phase") == "seek_water", "Restore must retain canonical action identity and phase")
	assert(not frank._navigation_goal_active and frank._navigation_direction.is_zero_approx() and frank.velocity.is_zero_approx(), "Resumed actions must discard stale navigation goals and velocity before replanning")
	resume_target.stable_id = "gen28_target_b"
	frank.state = "idle"
	frank.target = null
	frank._navigation_goal_active = true
	frank._navigation_direction = Vector3.FORWARD
	frank.velocity = Vector3(1.0, 0.0, 0.0)
	manager.call("_apply_snapshot", active_snapshot)
	assert(frank.state == "idle" and frank.target == null and not str(frank._last_action_cancel_reason).is_empty(), "A missing target must cancel the restored action with an explicit reason")
	assert(frank._action_record.get("status") == "cancelled" and frank._action_record.get("result") == "cancelled" and not str(frank._action_record.get("cancel_reason", "")).is_empty(), "Invalid restore must persist a terminal cancelled result in the canonical action record")
	assert(frank._action_sequence >= int(str(saved_action.get("action_id")).get_slice(":", 1)), "Restore must advance the action sequence to avoid reusing a prior action ID")
	assert(not frank._navigation_goal_active and frank._navigation_direction.is_zero_approx() and frank.velocity.is_zero_approx(), "Cancelled actions must stop all stale navigation movement")
	# A matching stable ID is not enough: restore must also revalidate
	# whether the target still supports the action that was in progress.
	resume_target.stable_id = "gen28_target_a"
	frank.state = "collect_food"
	frank.target = resume_target
	assert(bool(manager.call("save_snapshot")), "Action-specific target validation fixture must save")
	var unavailable_action_snapshot: Dictionary = manager.call("_load_valid_snapshot")
	frank.state = "idle"
	frank.target = null
	manager.call("_apply_snapshot", unavailable_action_snapshot)
	assert(frank.state == "idle" and frank.target == null and str(frank._last_action_cancel_reason).contains("no longer available"), "A stable target that no longer supports the saved action must be safely cancelled")
	resume_target.queue_free()
	await process_frame
	frank.state = "explore"
	frank.target = null
	var activity_labels := {
		"idle": "Idle",
		"approach_object": "Inspecting a resource",
		"approach_player": "Approaching you",
		"carry_object": "Moving an object",
		"collect_food": "Gathering food",
		"collect_water": "Collecting water",
		"drink": "Drinking",
		"eat": "Eating",
		"explore": "Exploring",
		"seek_food": "Searching for food",
		"seek_rest": "Finding a place to rest",
		"seek_water": "Searching for water",
		"sleep": "Sleeping",
		"rest": "Resting",
		"unconscious": "Unconscious",
		"dead": "Dead"
	}
	for action_state in activity_labels:
		frank.state = action_state
		assert(manager.call("get_activity_label") == activity_labels[action_state], "Every implemented Frank state must have a truthful HUD activity label: " + action_state)
	frank.state = "explore"
	var survival_script = load("res://scripts/survival_capability_model.gd")
	var single_step_model = survival_script.new()
	var chunked_model = survival_script.new()
	var single_step: Dictionary = single_step_model.call("advance", 10.0, 80.0, 80.0, 80.0, 0.0, false, false, false)
	var chunked_first: Dictionary = chunked_model.call("advance", 5.0, 80.0, 80.0, 80.0, 0.0, false, false, false)
	var chunked_second: Dictionary = chunked_model.call("advance", 5.0, float(chunked_first["hunger"]), float(chunked_first["hydration"]), float(chunked_first["stamina"]), 0.0, false, false, false)
	assert(is_equal_approx(float(single_step["hunger"]), float(chunked_second["hunger"])) and is_equal_approx(float(single_step["hydration"]), float(chunked_second["hydration"])) and is_equal_approx(float(single_step["health"]), float(chunked_second["health"])), "Passive survival catch-up must be equivalent across bounded deterministic chunks")
	assert(not bool(manager.call("_is_valid_snapshot", {"actor_id": "incomplete"})), "Incomplete snapshots must fail schema validation")
	assert(is_equal_approx(float(manager.call("_safe_elapsed_seconds", 200.0, 100.0)), 100.0), "Offline elapsed time must use the saved UTC timestamp")
	assert(is_equal_approx(float(manager.call("_safe_elapsed_seconds", 100.0, 200.0)), -1.0), "Clock rollback must be detected without negative progression")
	frank._survival_model = load("res://scripts/survival_capability_model.gd").new()
	frank._rng = RandomNumberGenerator.new()
	frank._rng.seed = 270027
	frank._rng.randi()
	var expected_rng := RandomNumberGenerator.new()
	expected_rng.state = frank._rng.state
	var expected_rng_next := expected_rng.randi()
	frank.hunger = 18.0
	frank.state = "idle"
	assert(bool(manager.call("save_snapshot")), "A valid snapshot must commit")
	# Downgrade a real committed snapshot to schema 1, then verify explicit
	# migration creates schema-2 activity data and preserves the old save as backup.
	var legacy_config := ConfigFile.new()
	assert(legacy_config.load("user://gen26_world_snapshot.cfg") == OK, "Legacy schema fixture must load")
	legacy_config.set_value("meta", "schema_version", 1)
	var legacy_resident: Dictionary = legacy_config.get_value("world", "resident", {})
	legacy_resident.erase("activity_record")
	legacy_resident.erase("world_objects_authoritative")
	legacy_config.set_value("world", "resident", legacy_resident)
	assert(legacy_config.save("user://gen26_world_snapshot.cfg") == OK, "Legacy schema fixture must persist")
	var migrated_snapshot: Dictionary = manager.call("_load_valid_snapshot")
	assert(not migrated_snapshot.is_empty() and migrated_snapshot.has("activity_record"), "Schema-1 snapshots must migrate to the explicit activity record")
	assert(bool(manager.get("_migration_pending")), "Loading an older schema must request a verified migration commit")
	world_registry._object_states = {"pond": {"fresh_water_stock": 9}}
	manager.call("_apply_snapshot", migrated_snapshot)
	assert(bool(manager.call("save_snapshot")), "Migrated schema must commit successfully")
	var migrated_config := ConfigFile.new()
	assert(migrated_config.load("user://gen26_world_snapshot.cfg") == OK and int(migrated_config.get_value("meta", "schema_version", 0)) == 3, "Migrated primary must use schema version 3")
	var migrated_resident: Dictionary = migrated_config.get_value("world", "resident", {})
	var migrated_world: Dictionary = migrated_resident.get("world_objects", {})
	assert(bool(migrated_resident.get("world_objects_authoritative", false)) and int(migrated_world.get("pond", {}).get("fresh_water_stock", -1)) == 9, "Schema-1 migration must merge the legacy registry once before promoting the shared snapshot")
	var legacy_backup := ConfigFile.new()
	assert(legacy_backup.load("user://gen26_world_snapshot.bak") == OK and int(legacy_backup.get_value("meta", "schema_version", 0)) == 1, "Verified migration must retain the previous schema-1 save as backup")

	# Schema 2 also predates the shared world/inventory transaction marker. Its
	# latest Gen19 registry must be merged once, then frozen into schema 3.
	var schema2_config := ConfigFile.new()
	assert(schema2_config.load("user://gen26_world_snapshot.cfg") == OK, "Schema-2 migration fixture must load")
	var schema2_resident: Dictionary = schema2_config.get_value("world", "resident", {})
	schema2_resident.erase("world_objects_authoritative")
	schema2_config.set_value("world", "resident", schema2_resident)
	schema2_config.set_value("meta", "schema_version", 2)
	assert(schema2_config.save("user://gen26_world_snapshot.cfg") == OK, "Schema-2 migration fixture must persist")
	world_registry._object_states = {"pond": {"fresh_water_stock": 11}}
	var migrated_schema2: Dictionary = manager.call("_load_valid_snapshot")
	assert(not migrated_schema2.is_empty() and bool(manager.get("_migration_pending")), "Schema-2 snapshots must request schema-3 migration")
	manager.call("_apply_snapshot", migrated_schema2)
	assert(bool(manager.call("save_snapshot")), "Schema-2 shared-state migration must commit")
	var schema3_config := ConfigFile.new()
	assert(schema3_config.load("user://gen26_world_snapshot.cfg") == OK and int(schema3_config.get_value("meta", "schema_version", 0)) == 3, "Schema-2 primary must migrate to schema 3")
	var schema3_resident: Dictionary = schema3_config.get_value("world", "resident", {})
	var schema3_world: Dictionary = schema3_resident.get("world_objects", {})
	assert(bool(schema3_resident.get("world_objects_authoritative", false)) and int(schema3_world.get("pond", {}).get("fresh_water_stock", -1)) == 11, "Schema-2 migration must preserve the latest legacy registry before making the snapshot authoritative")
	var schema2_backup := ConfigFile.new()
	assert(schema2_backup.load("user://gen26_world_snapshot.bak") == OK and int(schema2_backup.get_value("meta", "schema_version", 0)) == 2, "Schema-2 migration must retain the previous schema-2 snapshot as backup")
	# Inject failure after the old primary has been moved to backup. The save
	# operation must restore that previous primary rather than leave no save.
	frank.hunger = 17.0
	manager.set("_promotion_error_override", ERR_CANT_CREATE)
	assert(not bool(manager.call("save_snapshot")), "Injected final-promotion failure must be reported")
	manager.set("_promotion_error_override", OK)
	var after_promotion_failure: Dictionary = manager.call("_load_valid_snapshot")
	assert(not after_promotion_failure.is_empty() and is_equal_approx(float(after_promotion_failure.get("hunger", 0.0)), 18.0), "Failed promotion must restore the previous valid primary snapshot")
	frank.hunger = 18.0
	manager.call("_apply_snapshot", after_promotion_failure)
	assert(bool(manager.call("save_snapshot")), "A recovered schema-2 primary must be migrated back to an authoritative schema-3 snapshot")
	var interrupted_temp := FileAccess.open("user://gen26_world_snapshot.tmp", FileAccess.WRITE)
	assert(interrupted_temp != null, "Interrupted temporary-write simulation must be writable")
	interrupted_temp.store_string("partially written snapshot")
	interrupted_temp.close()
	var primary_after_interruption: Dictionary = manager.call("_load_valid_snapshot")
	assert(is_equal_approx(float(primary_after_interruption.get("hunger", 0.0)), 18.0), "An interrupted temporary write must never replace the previous valid primary snapshot")
	frank.hunger = 1.0
	frank.state = "sleep"
	frank._rng.seed = 9876 # Prove snapshot restoration replaces a divergent live RNG stream.
	var restored: Dictionary = manager.call("_load_valid_snapshot")
	player_resources.call("remove", "fruit", 3)
	player_resources.call("add", "wood", 2)
	world_registry._object_states = {"pond": {"fresh_water_stock": 5}}
	manager.call("_apply_snapshot", restored)
	assert(int(world_registry._object_states["pond"]["fresh_water_stock"]) == 11, "A committed schema-3 Gen26 snapshot must override a stale Gen19 registry mirror")
	assert(is_equal_approx(frank.hunger, 18.0), "Snapshot must restore Frank's survival needs")
	assert(int(player_resources.call("get_count", "fruit")) == 3 and int(player_resources.call("get_count", "wood")) == 0, "Gen26 snapshot must restore player inventory as well as Frank's inventory")
	assert(frank._rng.randi() == expected_rng_next, "Gen26 snapshot restore must resume the exact saved deterministic RNG sequence")
	assert(frank.state == "idle", "Snapshot must restore the actual activity state")
	assert(frank._memories.size() == 2 and frank._world_facts.has("pond") and frank._world_facts.has("legacy_river"), "Snapshot must retain episodic memory and observed world facts")
	assert(is_equal_approx(frank._explore_clock, 2.0), "Snapshot must retain active task timing")
	frank.is_thinking = true
	assert(manager.call("get_activity_label") == "Thinking…", "Thinking label must only appear during a real active response")
	frank.is_thinking = false
	var initial_hunger := frank.hunger
	manager.set("_pending_catch_up_seconds", 10.0)
	manager.set("_last_catch_up_wall_unix", Time.get_unix_time_from_system())
	manager.set("_catch_up_seconds_this_launch", 0.0)
	manager.set("_catching_up", true)
	frank.set_process(false)
	frank.set_physics_process(false)
	manager.call("_advance_one_chunk")
	var first_chunk_hunger := frank.hunger
	assert(first_chunk_hunger < initial_hunger, "Offline catch-up must advance the real passive survival model")
	assert(float(manager.get("_pending_catch_up_seconds")) > 4.0 and float(manager.get("_pending_catch_up_seconds")) < 6.0, "Catch-up must checkpoint its remaining elapsed-time debt after a bounded chunk")
	manager.call("_advance_one_chunk")
	assert(not bool(manager.get("_catching_up")) and float(manager.get("_pending_catch_up_seconds")) <= 0.5, "Catch-up must complete without retaining already simulated debt")
	assert(frank.hunger < first_chunk_hunger, "Successive deterministic chunks must advance survival needs again")
	var primary := FileAccess.open("user://gen26_world_snapshot.cfg", FileAccess.WRITE)
	assert(primary != null, "Primary snapshot must be writable for corruption test")
	primary.store_string("deliberately truncated")
	primary.close()
	var backup_recovery: Dictionary = manager.call("_load_valid_snapshot")
	assert(not backup_recovery.is_empty(), "A corrupt primary must recover the previous valid backup")
	assert(float(backup_recovery.get("hunger", 100.0)) < initial_hunger, "Backup recovery must return the last known-good post-catch-up snapshot")
	manager.call("_apply_snapshot", backup_recovery)
	manager.set("_pending_catch_up_seconds", 20.0)
	manager.set("_catch_up_seconds_this_launch", 300.0)
	manager.set("_last_catch_up_wall_unix", Time.get_unix_time_from_system())
	manager.set("_catching_up", true)
	manager.call("_finish_catch_up_budget")
	assert(not bool(manager.get("_catching_up")), "Budget exhaustion must release Frank for normal play")
	assert(is_equal_approx(float(manager.get("_pending_catch_up_seconds")), 20.0), "Unprocessed offline debt must survive the per-launch budget")
	var debt_config := ConfigFile.new()
	assert(debt_config.load("user://gen26_world_snapshot.cfg") == OK, "Budget checkpoint must remain loadable")
	assert(is_equal_approx(float(debt_config.get_value("meta", "pending_catch_up_seconds", 0.0)), 20.0), "Pending catch-up debt must be written with the snapshot")
	var committed_state: Dictionary = debt_config.get_value("world", "resident", {})
	var committed_hunger := float(committed_state.get("hunger", 0.0))
	manager.set_process(false)
	frank.set_process(false)
	var resumed_frank := FakeResident.new()
	resumed_frank._survival_model = load("res://scripts/survival_capability_model.gd").new()
	root.add_child(resumed_frank)
	var resumed_manager := Node.new()
	resumed_manager.set_script(manager_script)
	root.add_child(resumed_manager)
	resumed_manager.set_process(false)
	resumed_manager.call("attach_resident", resumed_frank)
	await process_frame
	assert(is_equal_approx(resumed_frank.hunger, committed_hunger), "A new manager must restore the last committed actor state before catch-up resumes")
	assert(bool(resumed_manager.get("_catching_up")) and float(resumed_manager.get("_pending_catch_up_seconds")) >= 20.0, "A new launch must resume persisted catch-up debt")
	assert(resumed_manager.call("get_activity_label") == "Resuming world…", "HUD must show resuming while catch-up is actually active")
	resumed_manager.call("_advance_one_chunk")
	var after_restart_hunger := resumed_frank.hunger
	assert(after_restart_hunger < committed_hunger, "Resumed catch-up must apply the next bounded passive step")
	var force_close_config := ConfigFile.new()
	assert(force_close_config.load("user://gen26_world_snapshot.cfg") == OK, "Mid-catch-up checkpoint must be durable")
	var force_close_state: Dictionary = force_close_config.get_value("world", "resident", {})
	var force_close_hunger := float(force_close_state.get("hunger", 100.0))
	var force_close_debt := float(force_close_config.get_value("meta", "pending_catch_up_seconds", 0.0))
	resumed_manager.set_process(false)
	resumed_frank.set_process(false)
	var relaunched_frank := FakeResident.new()
	relaunched_frank._survival_model = load("res://scripts/survival_capability_model.gd").new()
	root.add_child(relaunched_frank)
	var relaunched_manager := Node.new()
	relaunched_manager.set_script(manager_script)
	root.add_child(relaunched_manager)
	relaunched_manager.set_process(false)
	relaunched_manager.call("attach_resident", relaunched_frank)
	await process_frame
	assert(is_equal_approx(relaunched_frank.hunger, force_close_hunger), "Force-close recovery must not replay an already committed catch-up chunk")
	assert(bool(relaunched_manager.get("_catching_up")) and float(relaunched_manager.get("_pending_catch_up_seconds")) >= force_close_debt, "Force-close recovery must retain only the remaining catch-up debt")
	assert(relaunched_manager.call("get_activity_label") == "Resuming world…", "A force-closed catch-up must resume with an honest status")
	relaunched_manager.set("_catch_up_seconds_this_launch", 250.0)
	# Gen30: duplicate pause notifications must commit safely without resetting
	# the per-launch catch-up budget or mutating the committed simulation state.
	var saves_before_pause := int(relaunched_manager.call("get_runtime_metrics").get("save_successes", 0))
	relaunched_manager.call("_notification", Node.NOTIFICATION_APPLICATION_PAUSED)
	relaunched_manager.call("_notification", Node.NOTIFICATION_APPLICATION_PAUSED)
	var saves_after_pause := int(relaunched_manager.call("get_runtime_metrics").get("save_successes", 0))
	assert(saves_after_pause >= saves_before_pause + 2, "Repeated background-pause notifications must each produce a measured durable checkpoint")
	var background_config := ConfigFile.new()
	assert(background_config.load("user://gen26_world_snapshot.cfg") == OK, "Background pause must commit a recoverable snapshot")
	var pending_before_background := float(background_config.get_value("meta", "pending_catch_up_seconds", 0.0))
	background_config.set_value("meta", "last_accounted_unix", Time.get_unix_time_from_system() - 30.0)
	assert(background_config.save("user://gen26_world_snapshot.cfg") == OK, "Background interval simulation must update the saved timestamp")
	relaunched_manager.call("_notification", Node.NOTIFICATION_APPLICATION_RESUMED)
	assert(bool(relaunched_manager.get("_catching_up")) and float(relaunched_manager.get("_pending_catch_up_seconds")) >= pending_before_background + 29.0, "Returning from Android background must account for elapsed time and resume catch-up")
	assert(relaunched_manager.call("get_activity_label") == "Resuming world…", "Background resume must keep an honest resuming status")
	assert(is_equal_approx(float(relaunched_manager.get("_catch_up_seconds_this_launch")), 250.0), "Background resume must not reset the per-launch catch-up CPU budget")
	# A duplicate resume must not replay the same 30-second background interval.
	var pending_after_first_resume := float(relaunched_manager.get("_pending_catch_up_seconds"))
	relaunched_manager.call("_notification", Node.NOTIFICATION_APPLICATION_RESUMED)
	var pending_after_repeated_resume := float(relaunched_manager.get("_pending_catch_up_seconds"))
	assert(pending_after_repeated_resume - pending_after_first_resume < 1.0, "Repeated application-resumed notification must not duplicate the already-accounted background interval")

	# Repeated long-run save/load replay: commit and restore every bounded
	# five-second step, perturb live memory between restores, and compare the
	# full authoritative survival state plus the next deterministic RNG draw.
	frank.state = "idle"
	frank.survival_status = "alive"
	frank.hunger = 100.0
	frank.hydration = 100.0
	frank.energy = 100.0
	frank.health = 100.0
	frank._survival_model.set("health", 100.0)
	var replay_model = survival_script.new()
	replay_model.health = 100.0
	var replay_hunger := 100.0
	var replay_hydration := 100.0
	var replay_energy := 100.0
	var replay_rng := RandomNumberGenerator.new()
	replay_rng.seed = 987654
	frank._rng.state = replay_rng.state
	for replay_index in range(20):
		var replay_result: Dictionary = replay_model.advance(5.0, replay_hunger, replay_hydration, replay_energy, 0.0, false, false, false)
		replay_hunger = float(replay_result.get("hunger", replay_hunger))
		replay_hydration = float(replay_result.get("hydration", replay_hydration))
		replay_energy = float(replay_result.get("stamina", replay_energy))
		frank.hunger = replay_hunger
		frank.hydration = replay_hydration
		frank.energy = replay_energy
		frank.health = replay_model.health
		frank._survival_model.set("health", replay_model.health)
		assert(frank._rng.randi() == replay_rng.randi(), "Repeated save/load replay must preserve the exact deterministic random stream before each commit")
		assert(bool(manager.call("save_snapshot")), "Every long-run replay checkpoint must commit successfully")
		var replay_snapshot: Dictionary = manager.call("_load_valid_snapshot")
		assert(not replay_snapshot.is_empty(), "Every repeated replay checkpoint must remain independently readable")
		frank.hunger = -1.0
		frank.hydration = -1.0
		frank.energy = -1.0
		frank.health = 1.0
		frank._rng.seed = 1
		manager.call("_apply_snapshot", replay_snapshot)
		assert(is_equal_approx(frank.hunger, replay_hunger) and is_equal_approx(frank.hydration, replay_hydration) and is_equal_approx(frank.energy, replay_energy) and is_equal_approx(frank.health, replay_model.health), "Each save/load boundary must restore the exact long-run survival state")
		assert(frank._rng.randi() == replay_rng.randi(), "Each save/load boundary must resume the exact next RNG decision")

	# Offline health depletion is terminal even when hunger and hydration have
	# not yet reached zero. The death state must be included in the same save.
	frank.hunger = 8.0
	frank.hydration = 100.0
	frank.health = 0.05
	frank._survival_model.set("health", 0.05)
	manager.set("_pending_catch_up_seconds", 5.0)
	manager.set("_catch_up_seconds_this_launch", 0.0)
	manager.set("_last_catch_up_wall_unix", Time.get_unix_time_from_system())
	manager.set("_catching_up", true)
	manager.call("_advance_one_chunk")
	assert(frank.survival_status == "dead" and frank.state == "dead" and is_zero_approx(frank.health), "Offline catch-up must make zero health terminal before checkpointing")
	var offline_death_config := ConfigFile.new()
	assert(offline_death_config.load("user://gen26_world_snapshot.cfg") == OK, "Offline death transition must be durably checkpointed")
	var offline_death_snapshot: Dictionary = offline_death_config.get_value("world", "resident", {})
	assert(offline_death_snapshot.get("survival_status") == "dead" and offline_death_snapshot.get("state") == "dead", "Offline death checkpoint must not persist a contradictory alive state")

	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.bak"]:
		var corrupt := FileAccess.open(path, FileAccess.WRITE)
		assert(corrupt != null, "Existing save files must remain accessible for recovery test")
		corrupt.store_string("corrupt")
		corrupt.close()
	var no_recovery: Dictionary = manager.call("_load_valid_snapshot")
	assert(no_recovery.is_empty() and bool(manager.get("_recovery_blocked")), "Two corrupt saves must block unsafe automatic new-world overwrite")
	assert(not bool(manager.call("save_snapshot")), "Blocked recovery must never overwrite corrupt save files")
	assert(FileAccess.file_exists("user://gen26_world_snapshot.cfg") and FileAccess.file_exists("user://gen26_world_snapshot.bak"), "Unrecoverable save files must be preserved for manual recovery")
	# The corruption scenario above proves the live persistence manager refuses
	# to overwrite unrecoverable saves. Remove only this test's isolated fixtures
	# after the assertion so later CI processes get a clean user:// environment.
	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.tmp", "user://gen26_world_snapshot.bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	real_player.queue_free()
	print("PASS: Gen26 snapshot round-trip, player and Frank inventory persistence, schema validation, interrupted-write safety, activity, backup recovery, catch-up, force-close/background resume and corruption protection")
	quit()
