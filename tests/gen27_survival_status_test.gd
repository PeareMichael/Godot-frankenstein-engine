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

	resident.queue_free()
	clock_resident.queue_free()
	await process_frame
	print("PASS: Gen27 zero-health terminal transition and no passive resurrection")
	quit()
