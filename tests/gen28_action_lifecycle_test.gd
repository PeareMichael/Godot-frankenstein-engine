extends SceneTree
## Verifies explicit action outcomes, terminal transitions and bounded history.

class StableTarget extends Node3D:
	var stable_id := "gen28_lifecycle_target"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var resident_script = load("res://scripts/autonomous_resident.gd")
	assert(resident_script != null, "Autonomous resident script must load")
	var frank: CharacterBody3D = resident_script.new()
	root.add_child(frank)
	var target := StableTarget.new()
	target.name = "LifecycleTarget"
	root.add_child(target)
	await process_frame

	frank.set("state", "seek_water")
	frank.set("target", target)
	frank.call("_sync_action_lifecycle")
	var water_record: Dictionary = frank.call("get_action_record")
	assert(str(water_record.get("action_id", "")).begins_with("resident_frankenstein_001:"), "Action ID must be unique and actor-scoped")
	assert(water_record.get("goal") == "water" and water_record.get("phase") == "seek_water", "Water intent and current phase must be distinct canonical fields")
	assert(water_record.get("preconditions", {}).get("target_available", false), "Live stable target must satisfy the recorded target precondition")
	assert(float(water_record.get("timeout_seconds", 0.0)) > 0.0 and int(water_record.get("retry_budget", 0)) > 0, "Action must expose bounded timeout and retry budgets")
	assert(bool(frank.call("set_action_result", "success", "Fresh water collected")), "Explicit success outcome must be accepted")
	frank.set("state", "idle")
	var completed: Dictionary = frank.call("get_action_record")
	assert(completed.get("status") == "success" and completed.get("result") == "success", "A verified success must remain the authoritative terminal result")

	frank.set("state", "seek_food")
	frank.set("target", target)
	frank.call("_sync_action_lifecycle")
	var food_record: Dictionary = frank.call("get_action_record")
	assert(food_record.get("action_id") != water_record.get("action_id"), "Each new action must receive a distinct stable ID")
	assert(bool(frank.call("set_action_result", "failure", "Food target rejected collection")), "Explicit failure outcome must be accepted")
	frank.set("state", "idle")
	var failed: Dictionary = frank.call("get_action_record")
	assert(failed.get("status") == "failure" and failed.get("result") == "failure", "A verified failure must not be reported as success")

	frank.set("state", "seek_rest")
	frank.set("target", frank)
	frank.call("_sync_action_lifecycle")
	frank.set("state", "unconscious")
	var interrupted: Dictionary = frank.call("get_action_record")
	assert(interrupted.get("status") == "interrupted" and interrupted.get("result") == "interrupted", "Terminal unconsciousness must interrupt an active action")
	var history: Array = frank.call("get_action_history")
	assert(history.size() >= 3, "Completed, failed and interrupted actions must be retained in bounded history")
	assert(not bool(frank.call("set_action_result", "unknown")), "Unknown action outcomes must be rejected")
	print("PASS: Gen28 canonical action identity, phase, preconditions, explicit success/failure, interruption and bounded history")
	quit()
