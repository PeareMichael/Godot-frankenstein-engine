extends SceneTree
## Exercises success, failure and interruption for every supported Gen28 action phase.

class StableTarget extends Node3D:
	var stable_id := "gen28_outcome_matrix_target"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var resident_script = load("res://scripts/autonomous_resident.gd")
	assert(resident_script != null, "Autonomous resident script must load")
	var frank: CharacterBody3D = resident_script.new()
	root.add_child(frank)
	var target := StableTarget.new()
	target.name = "OutcomeMatrixTarget"
	root.add_child(target)
	await process_frame

	# Target acquisition and phase changes must remain one canonical goal.
	frank.set("state", "seek_food")
	frank.set("target", null)
	frank.call("_sync_action_lifecycle")
	var seeking_food: Dictionary = frank.call("get_action_record")
	frank.set("state", "collect_food")
	frank.set("target", target)
	frank.call("_sync_action_lifecycle")
	var collecting_food: Dictionary = frank.call("get_action_record")
	assert(collecting_food.get("action_id") == seeking_food.get("action_id"), "Food search and collection must retain one canonical action ID as the target becomes known")
	assert(collecting_food.get("phase") == "collect_food" and collecting_food.get("preconditions", {}).get("target_available", false), "Action phase must advance while target details are refreshed")
	frank.set("state", "idle")
	frank.call("get_action_record")

	var phases := [
		{"state": "seek_food", "goal": "food"},
		{"state": "collect_food", "goal": "food"},
		{"state": "eat", "goal": "food"},
		{"state": "seek_water", "goal": "water"},
		{"state": "collect_water", "goal": "water"},
		{"state": "drink", "goal": "water"},
		{"state": "seek_rest", "goal": "rest"},
		{"state": "sleep", "goal": "rest"},
		{"state": "rest", "goal": "rest"},
		{"state": "approach_object", "goal": "manipulate"},
		{"state": "carry_object", "goal": "manipulate"},
		{"state": "explore", "goal": "explore"},
		{"state": "approach_player", "goal": "approach_player"}
	]
	var outcomes := ["success", "failure", "interrupted"]
	var checked := 0
	var previous_action_id := ""

	for phase in phases:
		for outcome in outcomes:
			frank.set("state", str(phase.state))
			frank.set("target", target)
			frank.call("_sync_action_lifecycle")
			var active: Dictionary = frank.call("get_action_record")
			assert(active.get("goal") == phase.goal, "Supported phase %s must map to canonical goal %s" % [phase.state, phase.goal])
			assert(active.get("phase") == phase.state and active.get("status") == "active", "Supported phase must start as active")
			var action_id := str(active.get("action_id", ""))
			assert(not action_id.is_empty() and action_id != previous_action_id, "Every supported action attempt must receive a unique ID")
			previous_action_id = action_id

			if outcome == "interrupted":
				frank.set("state", "unconscious")
			else:
				assert(bool(frank.call("set_action_result", outcome, "Matrix fixture: %s for %s" % [outcome, phase.state])), "Explicit %s outcome must be accepted for %s" % [outcome, phase.state])
				frank.set("state", "idle")

			var terminal: Dictionary = frank.call("get_action_record")
			assert(terminal.get("status") == outcome and terminal.get("result") == outcome, "Phase %s must retain terminal %s without false success" % [phase.state, outcome])
			assert(str(terminal.get("action_id", "")) == action_id, "Terminal result must remain attached to its originating action ID")
			checked += 1

	assert(checked == phases.size() * outcomes.size(), "Every supported action phase must cover all three terminal outcomes")
	var history: Array = frank.call("get_action_history")
	assert(history.size() == 16, "Action history must remain capped at sixteen records after the full matrix")
	assert(history.back().get("status") == "interrupted", "Newest terminal outcome must be retained in history")
	print("PASS: Gen28 supported-action outcome matrix: %d phase/outcome cases across food, water, rest, manipulation, exploration and player approach" % checked)
	quit(0)
