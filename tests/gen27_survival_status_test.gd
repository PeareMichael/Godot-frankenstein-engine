extends SceneTree

const RESIDENT_SCRIPT = preload("res://scripts/autonomous_resident.gd")
const SURVIVAL_MODEL_SCRIPT = preload("res://scripts/survival_capability_model.gd")
const PERSISTENCE_SCRIPT = preload("res://scripts/gen26_world_persistence.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var resident := CharacterBody3D.new()
	resident.set_script(RESIDENT_SCRIPT)
	root.add_child(resident)
	await process_frame # Let the real resident lifecycle initialise its inventory and persistence dependencies.
	resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	resident.set("health", 0.0)
	resident.set("survival_status", "alive")

	# A zero-health actor must transition to dead before passive recovery can
	# raise health on a subsequent simulation step.
	resident.call("_process", 0.0)
	assert(str(resident.get("survival_status")) == "dead", "Zero health must transition an alive resident to dead")
	assert(str(resident.get("state")) == "dead", "Dead status and action state must agree")
	assert(is_equal_approx(float(resident.get("health")), 0.0), "Death must preserve zero health")

	resident.call("_process", 60.0)
	assert(str(resident.get("survival_status")) == "dead", "A dead resident must not be passively resurrected")
	assert(str(resident.get("state")) == "dead", "A dead resident must remain in the dead action state")

	# The resident simulation boundary must sanitize invalid time before
	# decrementing pass-out and other action clocks.
	var clock_resident := CharacterBody3D.new()
	clock_resident.set_script(RESIDENT_SCRIPT)
	root.add_child(clock_resident)
	await process_frame
	clock_resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	clock_resident.set("survival_status", "unconscious")
	clock_resident.set("state", "unconscious")
	clock_resident.set("health", 50.0)
	clock_resident.set("hunger", 40.0)
	clock_resident.set("hydration", 40.0)
	clock_resident.set("_passout_clock", 10.0)
	for invalid_delta in [NAN, INF, -INF, -10.0]:
		clock_resident.call("_process", invalid_delta)
		assert(is_equal_approx(float(clock_resident.get("_passout_clock")), 10.0), "Invalid or negative frame time must not alter the resident pass-out clock")
	assert(str(clock_resident.get("survival_status")) == "unconscious", "Invalid frame time must not change survival status")

	# Missing water targets must enter a bounded retry state without
	# fabricating inventory, and stale food targets must eventually replan.
	var retry_resident := CharacterBody3D.new()
	retry_resident.set_script(RESIDENT_SCRIPT)
	root.add_child(retry_resident)
	await process_frame
	retry_resident.set_process(false)
	retry_resident.set_physics_process(false)
	retry_resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	retry_resident.set("survival_status", "alive")
	retry_resident.set("health", 100.0)
	retry_resident.set("hunger", 100.0)
	retry_resident.set("hydration", 100.0)
	retry_resident.set("energy", 100.0)
	retry_resident.set("state", "collect_water")
	retry_resident.set("target", null)
	retry_resident.set("_water_retry_clock", 0.0)
	retry_resident.call("_process", 0.1)
	assert(str(retry_resident.get("state")) == "seek_water" and is_equal_approx(float(retry_resident.get("_water_retry_clock")), 4.0), "A missing water target must schedule a bounded retry")
	var retry_inventory: Node = retry_resident.get_node("ActorResources")
	assert(int(retry_inventory.call("get_count", "water")) == 0, "A missing water target must not fabricate a collected resource")

	var stale_food_target := StaticBody3D.new()
	root.add_child(stale_food_target)
	retry_resident.set("target", stale_food_target)
	retry_resident.set("state", "collect_food")
	stale_food_target.queue_free()
	await process_frame
	retry_resident.call("_collect_food_target")
	assert(str(retry_resident.get("state")) == "seek_food", "A freed food target must return to a safe seeking state")
	retry_resident.set("_last_travel_position", retry_resident.global_position)
	retry_resident.set("_travel_watch_clock", 0.0)
	retry_resident.set("_travel_stuck_clock", 0.0)
	retry_resident.call("_update_travel_watchdog", 2.0)
	retry_resident.call("_update_travel_watchdog", 2.0)
	assert(str(retry_resident.get("state")) == "seek_food" and int(retry_resident.get("_travel_recovery_attempts")) == 1, "The first stuck interval must preserve the food action for one bounded replan")
	# The bounded replan needs its own complete four-second observation window.
	retry_resident.call("_update_travel_watchdog", 2.0)
	retry_resident.call("_update_travel_watchdog", 2.0)
	assert(str(retry_resident.get("state")) == "idle" and retry_resident.get("target") == null and is_equal_approx(float(retry_resident.get("_food_retry_clock")), 8.0), "A stale unreachable food target must trigger bounded replan and retry")
	assert(int(retry_inventory.call("get_count", "fruit")) == 0, "A stale food target must not fabricate a gathered resource")

	# Recovery and grace-period boundaries must be independent of frame partitioning.
	var recovery_resident := CharacterBody3D.new()
	recovery_resident.set_script(RESIDENT_SCRIPT)
	root.add_child(recovery_resident)
	await process_frame
	recovery_resident.set_process(false)
	recovery_resident.set_physics_process(false)
	recovery_resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	recovery_resident.set("survival_status", "unconscious")
	recovery_resident.set("state", "unconscious")
	recovery_resident.set("health", 50.0)
	recovery_resident.set("hunger", 50.0)
	recovery_resident.set("hydration", 50.0)
	recovery_resident.set("_passout_clock", 6.0)
	recovery_resident.call("_process", 5.999)
	assert(str(recovery_resident.get("survival_status")) == "unconscious", "Frank must remain unconscious immediately before the recovery boundary")
	recovery_resident.call("_process", 0.001)
	assert(str(recovery_resident.get("survival_status")) == "alive" and is_equal_approx(float(recovery_resident.get("_passout_grace_clock")), 30.0), "The exact pass-out duration boundary must wake Frank and start one 30-second grace period")
	recovery_resident.set("hunger", 8.0)
	recovery_resident.call("_process", 29.999)
	assert(str(recovery_resident.get("survival_status")) == "alive" and float(recovery_resident.get("_passout_grace_clock")) > 0.0, "Critical needs must not cause another pass-out before grace expiry")
	recovery_resident.call("_process", 0.001)
	assert(str(recovery_resident.get("survival_status")) == "unconscious" and str(recovery_resident.get("state")) == "unconscious", "Critical needs must trigger pass-out on the exact grace-expiry step, not one frame later")

	# If needs recover during the grace period, expiry must not cause a stale pass-out.
	var recovered_resident := CharacterBody3D.new()
	recovered_resident.set_script(RESIDENT_SCRIPT)
	root.add_child(recovered_resident)
	await process_frame
	recovered_resident.set_process(false)
	recovered_resident.set_physics_process(false)
	recovered_resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	recovered_resident.set("survival_status", "alive")
	recovered_resident.set("state", "idle")
	recovered_resident.set("health", 50.0)
	recovered_resident.set("hunger", 8.0)
	recovered_resident.set("hydration", 50.0)
	recovered_resident.set("_passout_grace_clock", 30.0)
	recovered_resident.call("_process", 15.0)
	assert(str(recovered_resident.get("survival_status")) == "alive" and float(recovered_resident.get("_passout_grace_clock")) > 0.0, "Grace period must allow time for survival needs to recover")
	recovered_resident.set("hunger", 50.0)
	recovered_resident.call("_process", 15.0)
	assert(str(recovered_resident.get("survival_status")) == "alive" and is_zero_approx(float(recovered_resident.get("_passout_grace_clock"))), "Recovered needs must keep Frank conscious when the grace period expires")

	# A completed action is recorded only after its authoritative resource mutation succeeds.
	var action_resident := CharacterBody3D.new()
	action_resident.set_script(RESIDENT_SCRIPT)
	root.add_child(action_resident)
	await process_frame
	action_resident.set_process(false)
	action_resident.set_physics_process(false)
	action_resident.set("_survival_model", SURVIVAL_MODEL_SCRIPT.new())
	action_resident.set("state", "collect_food")
	var action_resources: Node = action_resident.get_node("ActorResources")
	var memory_count_before_failure: int = action_resident.get("_memories").size()
	var failed_food := StaticBody3D.new()
	failed_food.set_script(load("res://tests/gen27_action_outcome_fixture.gd"))
	failed_food.set("should_commit", false)
	root.add_child(failed_food)
	action_resident.set("target", failed_food)
	action_resident.call("_collect_food_target")
	assert(str(action_resident.get("state")) == "seek_food" and action_resident.get("target") == null, "A failed food mutation must safely return to seeking")
	assert(int(action_resources.call("get_count", "fruit")) == 0 and action_resident.get("_memories").size() == memory_count_before_failure, "A failed food mutation must not add inventory or record a success experience")
	var successful_food := StaticBody3D.new()
	successful_food.set_script(load("res://tests/gen27_action_outcome_fixture.gd"))
	successful_food.set("should_commit", true)
	root.add_child(successful_food)
	action_resident.set("state", "collect_food")
	action_resident.set("target", successful_food)
	action_resident.call("_collect_food_target")
	assert(str(action_resident.get("state")) == "eat" and action_resident.get("target") == null, "A committed food action must enter the eating state and clear its target")
	assert(int(action_resources.call("get_count", "fruit")) == 1 and int(successful_food.get("commit_count")) == 1, "A successful food action must commit exactly one inventory mutation")
	assert(action_resident.get("_memories").size() == memory_count_before_failure + 1, "A successful food action must record exactly one success experience")

	# Water collection and drinking must likewise report only committed outcomes.
	var water_target := StaticBody3D.new()
	water_target.set_script(load("res://tests/gen27_action_outcome_fixture.gd"))
	water_target.set("resource_name", "water")
	water_target.set("should_commit", false)
	root.add_child(water_target)
	action_resident.set("state", "collect_water")
	action_resident.set("target", water_target)
	var water_memory_before_failure: int = action_resident.get("_memories").size()
	action_resident.call("_process", 0.1)
	assert(str(action_resident.get("state")) == "seek_water" and action_resident.get("target") == null, "A failed water collection must safely return to seeking")
	assert(int(action_resources.call("get_count", "water")) == 0 and action_resident.get("_memories").size() == water_memory_before_failure, "A failed water collection must not add inventory or record success")
	water_target.set("should_commit", true)
	action_resident.set("state", "collect_water")
	action_resident.set("target", water_target)
	action_resident.call("_process", 0.1)
	assert(str(action_resident.get("state")) == "drink" and int(action_resources.call("get_count", "water")) == 1, "A successful water collection must commit one unit before entering drink state")
	assert(action_resident.get("_memories").size() == water_memory_before_failure + 1, "A successful water collection must record one success experience")

	assert(bool(action_resources.call("consume", "water")), "Drink failure fixture must first remove the carried water")
	action_resident.set("state", "drink")
	action_resident.set("_survival_action_clock", 0.99)
	var hydration_before_failed_drink := float(action_resident.get("hydration"))
	var memory_before_failed_drink: int = action_resident.get("_memories").size()
	action_resident.call("_process", 0.02)
	assert(str(action_resident.get("state")) == "idle" and is_equal_approx(float(action_resident.get("_water_retry_clock")), 2.0), "A drink with no carried water must fail safely and schedule retry")
	assert(float(action_resident.get("hydration")) <= hydration_before_failed_drink and action_resident.get("_memories").size() == memory_before_failed_drink, "A failed drink must not restore hydration or record success")
	assert(bool(action_resources.call("add", "water", 1)), "Drink success fixture must add one carried water")
	action_resident.set("hydration", 20.0)
	action_resident.set("state", "drink")
	action_resident.set("_survival_action_clock", 0.99)
	action_resident.call("_process", 0.02)
	assert(str(action_resident.get("state")) == "idle" and int(action_resources.call("get_count", "water")) == 0, "A successful drink must consume exactly one carried water")
	assert(float(action_resident.get("hydration")) > 57.9 and action_resident.get("_memories").size() == memory_before_failed_drink + 1, "A successful drink must restore hydration and record one success experience")

	# Gen26 snapshot validation must accept a coherent unconscious state so
	# process restart cannot silently convert it into an alive actor.
	var persistence = PERSISTENCE_SCRIPT.new()
	var unconscious_snapshot := {
		"actor_id": "resident_frankenstein_001",
		"position": Vector3.ZERO,
		"rotation": Vector3.ZERO,
		"state": "unconscious",
		"survival_status": "unconscious",
		"hunger": 5.0,
		"hydration": 5.0,
		"energy": 10.0,
		"health": 40.0,
		"inventory": {},
		"cognition": {},
		"survival_model": {},
		"activity_record": {}
	}
	assert(bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "A coherent unconscious state must be persistable")
	unconscious_snapshot["state"] = "idle"
	assert(not bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "An unconscious status with an idle state must be rejected")
	unconscious_snapshot["state"] = "dead"
	unconscious_snapshot["survival_status"] = "alive"
	assert(not bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "An alive status with a dead action state must be rejected")
	unconscious_snapshot["survival_status"] = "dead"
	assert(not bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "A dead status with positive health must be rejected")
	unconscious_snapshot["health"] = 0.0
	assert(bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "A coherent zero-health dead state must remain persistable")
	unconscious_snapshot["survival_status"] = "alive"
	unconscious_snapshot["state"] = "idle"
	assert(not bool(persistence.call("_is_valid_snapshot", unconscious_snapshot)), "An alive status with zero health must be rejected")
	persistence.free()

	resident.queue_free()
	clock_resident.queue_free()
	retry_resident.queue_free()
	recovery_resident.queue_free()
	recovered_resident.queue_free()
	action_resident.queue_free()
	failed_food.queue_free()
	successful_food.queue_free()
	water_target.queue_free()
	await process_frame
	print("PASS: Gen27 terminal survival, no resurrection, unconscious countdown and recovery grace-period boundaries")
	quit()
