extends SceneTree

const RESIDENT_SCRIPT = preload("res://scripts/autonomous_resident.gd")
const SURVIVAL_MODEL_SCRIPT = preload("res://scripts/survival_capability_model.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var resident := CharacterBody3D.new()
	resident.set_script(RESIDENT_SCRIPT)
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

	print("PASS: Gen27 zero-health terminal transition and no passive resurrection")
	quit()
