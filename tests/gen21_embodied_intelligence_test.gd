extends SceneTree

class TestAvatarActor extends CharacterBody3D:
	var state := "idle"
	var hunger := 80.0
	var hydration := 80.0
	var energy := 90.0
	var held_body: RigidBody3D

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var brain_script = load("res://scripts/frank_cognitive_core.gd")
	assert(brain_script != null, "Gen21 cognitive core must load")
	var brain = brain_script.new()
	var candidates := [
		{"action": "seek_water", "score": 80.0, "urgency": 10.0, "feasibility": 1.0, "risk": 0.0},
		{"action": "investigate", "score": 75.0, "urgency": 0.0, "feasibility": 0.9, "risk": 0.1, "novelty": 0.8}
	]
	var selected: Dictionary = brain.select_action(candidates, {"curiosity": 0.7})
	assert(selected.get("action") == "seek_water", "Urgent survival need should outrank low-urgency curiosity")
	assert(not brain.decision_history.is_empty(), "Brain must record the selected goal and reason")
	brain.record_experience("investigate", "learn about an object", "useful observation", "success")
	brain.record_experience("investigate", "learn about an object", "useful observation", "success")
	assert(float(brain.get_learning_summary("investigate").get("reliability", 0.0)) > 0.5, "Success must improve learned reliability")
	var second_candidates := [
		{"action": "investigate", "score": 70.0, "feasibility": 1.0, "novelty": 0.5},
		{"action": "risky_action", "score": 74.0, "feasibility": 0.4, "risk": 0.9}
	]
	selected = brain.select_action(second_candidates, {"curiosity": 0.8})
	assert(selected.get("action") == "investigate", "Learned reliability and risk should influence decisions")
	var saved: Dictionary = brain.save_state()
	var restored = brain_script.new()
	restored.restore_state(saved)
	assert(restored.decision_history.size() == brain.decision_history.size(), "Decision history must persist")
	assert(int(restored.get_learning_summary("investigate").get("successes", 0)) == 2, "Experience learning must persist")
	var actor := TestAvatarActor.new()
	root.add_child(actor)
	var visual_scene: PackedScene = load("res://scenes/frankenstein_visual.tscn")
	assert(visual_scene != null, "Frank visual scene must load")
	var visual := visual_scene.instantiate()
	actor.add_child(visual)
	await process_frame
	assert(visual.has_method("get_visual_state"), "Avatar must expose activity and expression")
	var visual_state: Dictionary = visual.call("get_visual_state")
	assert(int(visual_state.get("bone_count", 0)) >= 18, "Avatar must retain the humanoid rig")
	actor.state = "sleep"
	actor.energy = 15.0
	visual.call("_process", 0.2)
	visual_state = visual.call("get_visual_state")
	assert(visual_state.get("activity") == "sleep" and visual_state.get("expression") == "sleepy", "Avatar must express sleep")
	actor.state = "explore"
	visual.call("_process", 0.2)
	visual_state = visual.call("get_visual_state")
	assert(visual_state.get("activity") == "explore" and visual_state.get("expression") == "curious", "Avatar must express curiosity while exploring")
	print("PASS: Gen 21 cognitive action selection, risk and experience learning, decision persistence, expressive avatar and activity-linked animation")
	quit()
