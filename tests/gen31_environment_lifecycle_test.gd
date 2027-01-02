extends SceneTree

const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/survival_interactable.gd")
const WORLD_MANAGER_SCRIPT = preload("res://scripts/world_state_manager.gd")
const COORDINATOR_SCRIPT = preload("res://scripts/gen31_environment_lifecycle.gd")
const FRUIT_DEFINITION = preload("res://data/gen31/fruit_tree_lifecycle.tres")

class FakePersistence extends Node:
	var world_time := 0.0
	var save_success := true
	var save_calls := 0
	var catch_up_active := false
	func is_offline_catch_up_active() -> bool:
		return catch_up_active
	func get_world_time_seconds() -> float:
		return world_time
	func save_snapshot() -> bool:
		save_calls += 1
		return save_success

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	assert(bool(FRUIT_DEFINITION.call("is_valid_definition")), "Fruit lifecycle definition must validate")
	assert(int(FRUIT_DEFINITION.get("maximum_stock")) == 5, "Fruit lifecycle capacity must retain the established five-fruit stock")
	assert(is_equal_approx(float(FRUIT_DEFINITION.get("regrowth_interval_seconds")), 45.0), "Fruit lifecycle interval must retain the established 45-second interval")
	var invalid_interval: Resource = FRUIT_DEFINITION.duplicate()
	invalid_interval.set("regrowth_interval_seconds", 0.0)
	assert(not bool(invalid_interval.call("is_valid_definition")), "A zero regrowth interval must be rejected")
	var invalid_capacity: Resource = FRUIT_DEFINITION.duplicate()
	invalid_capacity.set("maximum_stock", 0)
	assert(not bool(invalid_capacity.call("is_valid_definition")), "A zero fruit capacity must be rejected")
	var invalid_type: Resource = FRUIT_DEFINITION.duplicate()
	invalid_type.set("stable_type_id", "")
	assert(not bool(invalid_type.call("is_valid_definition")), "An empty lifecycle type ID must be rejected")

	var persistence := FakePersistence.new()
	persistence.add_to_group("gen26_world_persistence")
	root.add_child(persistence)
	var manager := Node.new()
	manager.set_script(WORLD_MANAGER_SCRIPT)
	root.add_child(manager)

	var actor := Node3D.new()
	var resources := Node.new()
	resources.name = "ActorResources"
	resources.set_script(RESOURCE_SCRIPT)
	actor.add_child(resources)
	root.add_child(actor)

	var tree := StaticBody3D.new()
	tree.set_script(INTERACTABLE_SCRIPT)
	tree.set("stable_id", "gen31_test_fruit_tree")
	tree.set("interaction_kind", "fruit_tree")
	root.add_child(tree)
	tree.call("_restore_persistent_state")
	assert(bool(tree.call("interact", actor)), "A valid in-range harvest must commit")
	assert(int(tree.get("fruit_stock")) == 4, "A harvest must decrement fruit stock exactly once")
	assert(int(resources.call("get_count", "fruit")) == 1, "A harvest must add exactly one fruit to inventory")
	assert(is_equal_approx(float(tree.get("fruit_next_regrow_time")), 45.0), "First harvest must establish an authoritative simulation-time deadline")

	# The saved registry must restore both stock and the absolute simulation deadline.
	var reloaded_tree := StaticBody3D.new()
	reloaded_tree.set_script(INTERACTABLE_SCRIPT)
	reloaded_tree.set("stable_id", "gen31_test_fruit_tree")
	reloaded_tree.set("interaction_kind", "fruit_tree")
	root.add_child(reloaded_tree)
	assert(bool(manager.call("restore_interactable", reloaded_tree)), "Saved fruit lifecycle state must be restorable")
	assert(int(reloaded_tree.get("fruit_stock")) == 4, "Reload must preserve depleted stock")
	assert(is_equal_approx(float(reloaded_tree.get("fruit_next_regrow_time")), 45.0), "Reload must preserve the exact remaining deadline")
	assert(not bool(reloaded_tree.call("advance_fruit_lifecycle", 44.999, 5, 45.0)), "Fruit must not regrow before its deadline")
	assert(int(reloaded_tree.get("fruit_stock")) == 4, "Pre-deadline processing must not change stock")
	persistence.save_success = false
	assert(not bool(reloaded_tree.call("advance_fruit_lifecycle", 45.0, 5, 45.0)), "A failed regrowth save must not report success")
	assert(int(reloaded_tree.get("fruit_stock")) == 4 and is_equal_approx(float(reloaded_tree.get("fruit_next_regrow_time")), 45.0), "Failed regrowth persistence must roll back stock and deadline")
	persistence.save_success = true
	assert(bool(reloaded_tree.call("advance_fruit_lifecycle", 45.0, 5, 45.0)), "Fruit must regrow at its deadline")
	assert(int(reloaded_tree.get("fruit_stock")) == 5, "Regrowth must restore one stock unit")
	assert(float(reloaded_tree.get("fruit_next_regrow_time")) == 0.0, "A full tree must have no pending deadline")
	assert(not bool(reloaded_tree.call("advance_fruit_lifecycle", 90.0, 5, 45.0)), "A full tree must not regrow above capacity")
	assert(int(reloaded_tree.get("fruit_stock")) == 5, "Repeated processing must not exceed capacity")

	# Failed authoritative persistence must roll back inventory and world stock.
	var failing_actor := Node3D.new()
	var failing_resources := Node.new()
	failing_resources.name = "ActorResources"
	failing_resources.set_script(RESOURCE_SCRIPT)
	failing_actor.add_child(failing_resources)
	root.add_child(failing_actor)
	var failing_tree := StaticBody3D.new()
	failing_tree.set_script(INTERACTABLE_SCRIPT)
	failing_tree.set("stable_id", "gen31_failed_commit_tree")
	failing_tree.set("interaction_kind", "fruit_tree")
	root.add_child(failing_tree)
	persistence.save_success = false
	assert(not bool(failing_tree.call("interact", failing_actor)), "A failed save must not report a successful harvest")
	assert(int(failing_resources.call("get_count", "fruit")) == 0, "Failed harvest must roll back inventory")
	assert(int(failing_tree.get("fruit_stock")) == 5, "Failed harvest must roll back world stock")
	assert(float(failing_tree.get("fruit_next_regrow_time")) == 0.0, "Failed harvest must not leave a regrowth deadline")
	persistence.save_success = true

	# Old Gen19/Gen26 saves have stock but no deadline; start one interval from restored simulation time.
	persistence.world_time = 100.0
	manager.set("_object_states", {
		"interactable:gen31_legacy_fruit_tree": {"fruit_stock": 3}
	})
	var legacy_tree := StaticBody3D.new()
	legacy_tree.set_script(INTERACTABLE_SCRIPT)
	legacy_tree.set("stable_id", "gen31_legacy_fruit_tree")
	legacy_tree.set("interaction_kind", "fruit_tree")
	root.add_child(legacy_tree)
	assert(bool(manager.call("restore_interactable", legacy_tree)), "Legacy fruit stock must remain readable")
	assert(float(legacy_tree.get("fruit_next_regrow_time")) == 0.0, "Legacy state must not invent an elapsed timer")
	var coordinator := Node.new()
	coordinator.set_script(COORDINATOR_SCRIPT)
	root.add_child(coordinator)
	assert(bool(coordinator.call("register_interactable", legacy_tree)), "Coordinator must register the lifecycle-enabled stable-ID interactable")
	coordinator.call("_process_due_lifecycles")
	assert(is_equal_approx(float(legacy_tree.get("fruit_next_regrow_time")), 145.0), "Legacy depleted stock must receive one full interval from restored simulation time")
	assert(int(coordinator.get("_registered").size()) == 1, "Coordinator must track only explicitly registered lifecycle interactables")
	persistence.world_time = 145.0
	persistence.catch_up_active = true
	coordinator.call("_process_due_lifecycles")
	assert(int(legacy_tree.get("fruit_stock")) == 3, "Offline catch-up must not advance ecology or regrow fruit")
	assert(is_equal_approx(float(legacy_tree.get("fruit_next_regrow_time")), 145.0), "Offline catch-up must preserve the environment deadline")
	persistence.catch_up_active = false
	coordinator.call("_process_due_lifecycles")
	assert(int(legacy_tree.get("fruit_stock")) == 4, "Lifecycle must resume from active simulation time after catch-up")

	print("PASS: Gen31 authoritative fruit lifecycle, deadline persistence, deterministic regrowth, rollback, legacy compatibility, offline policy and bounded registration")
	quit()
