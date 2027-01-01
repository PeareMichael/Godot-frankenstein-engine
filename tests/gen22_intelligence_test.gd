extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var brain_script = load("res://scripts/frank_cognitive_core.gd")
	assert(brain_script != null, "Gen22 cognitive core must load")
	var brain = brain_script.new()

	# Attention and bounded working memory.
	brain.remember_working_item("pond", "I observed fresh water at the inland pond.", 0.9)
	brain.remember_working_item("stone", "A stone is available nearby.", 0.6)
	assert(brain.recall_working_item("pond").get("detail", "").contains("fresh water"), "Working memory must retain useful context")
	assert(float(brain.attend_to("stone", 0.5)) > float(brain.attend_to("unknown", 0.5)), "Attention should prioritise the current focus")

	# Causal learning must require evidence and expose confidence.
	brain.learn_causal_relation("sleep", "stamina recovery", "observed", 0.8)
	assert(brain.predict_effect("sleep", 0.7).is_empty(), "One weak observation should not become a confident causal claim")
	brain.learn_causal_relation("sleep", "stamina recovery", "supported", 0.9)
	var prediction: Dictionary = brain.predict_effect("sleep", 0.7)
	assert(prediction.get("effect") == "stamina recovery", "Repeated evidence should support a cautious prediction")
	brain.learn_causal_relation("sleep", "stamina recovery", "contradicted", 0.8)
	assert(float(brain.predict_effect("sleep", 0.55).get("confidence", 0.0)) < float(prediction.get("confidence", 1.0)), "Contradictory evidence should reduce confidence")

	brain.learn_causal_relation("drink fresh water", "hydration restoration", "observed", 0.9)
	brain.learn_causal_relation("drink fresh water", "hydration restoration", "supported", 0.9)
	var generalized: Dictionary = brain.generalize_causal_effect("drink river water", 0.5)
	assert(generalized.get("is_generalization", false), "Frank should cautiously transfer a learned principle to a related unfamiliar situation")
	assert(generalized.get("effect") == "hydration restoration", "Generalisation should preserve the learned effect rather than invent a new one")

	# Multi-step plans track completion and expose failed steps for replanning.
	assert(brain.create_goal_plan("make a useful tool", ["find a suitable stone", "find a wooden stick", "combine the materials"]), "A valid multi-step plan should be accepted")
	assert(brain.advance_goal_plan("make a useful tool", 0, true), "A completed step should be recorded")
	assert(brain.advance_goal_plan("make a useful tool", 1, false), "A failed step should be recorded")
	assert(bool(brain.get_active_plan().get("replan_needed", false)), "Failure should trigger replanning")

	# Vocabulary is learned, not invented.
	assert(brain.learn_word("pond", "a place where fresh water collects", "taught"), "Frank should learn a taught word")
	assert(brain.explain_word("pond").contains("fresh water"), "Frank should recall a taught word meaning")
	assert(brain.explain_word("volcano").is_empty(), "Unknown vocabulary must remain unknown")

	# Conversation context and long-term state survive serialization.
	brain.observe_fact("water:pond", {"topic": "water", "kind": "freshwater", "detail": "I collected water at the pond."}, "observed", 0.9)
	brain.remember_dialogue("I found a pond", "water", "You found fresh water there.")
	brain.remember_dialogue("Why is that useful?", "water", "I can drink the water to restore hydration.")
	assert(str(brain.answer_follow_up("tell me more")).contains("water"), "Follow-up questions should retain their topic")
	var reflection: Dictionary = brain.reflect()
	assert(int(reflection.get("known_facts", 0)) == 1, "Reflection should report grounded knowledge")
	var saved: Dictionary = brain.save_state()
	var restored = brain_script.new()
	restored.restore_state(saved)
	assert(restored.recall_working_item("pond").size() > 0, "Working memory must persist")
	assert(restored.predict_effect("sleep", 0.55).size() > 0, "Causal learning must persist")
	assert(restored.get_active_plan().get("goal") == "make a useful tool", "Plans must persist")
	assert(restored.explain_word("pond") == brain.explain_word("pond"), "Vocabulary must persist")
	assert(restored.dialogue_history.size() == 2, "Conversation history must persist")
	assert(restored.get_intelligence_summary().get("causal_rules", 0) == 2, "Intelligence summary should expose learned rules")

	# Existing Gen21 decision ranking and learning remain compatible.
	var selected: Dictionary = restored.select_action([
		{"action": "seek_water", "score": 80.0, "urgency": 10.0, "feasibility": 1.0, "risk": 0.0},
		{"action": "investigate", "score": 70.0, "novelty": 0.8, "risk": 0.1}
	], {"curiosity": 0.7})
	assert(selected.get("action") == "seek_water", "Urgent survival must remain ahead of curiosity")
	restored.record_experience("investigate", "learn", "useful result", "failure")
	assert(float(restored.get_learning_summary("investigate").get("reliability", 1.0)) < 0.5, "Failure must influence future reliability")

	# Exercise Frank's actual offline communication path, not just the cognitive helper.
	var memory_file := ProjectSettings.globalize_path("user://frankenstein_memory_gen19.cfg")
	if FileAccess.file_exists(memory_file):
		DirAccess.remove_absolute(memory_file)
	var resident_script = load("res://scripts/autonomous_resident.gd")
	assert(resident_script != null, "Frank's resident script must load")
	var frank = resident_script.new()
	root.add_child(frank)
	await process_frame
	var teaching_reply := str(frank.call("receive_teaching", "pond", "a place where fresh water collects"))
	assert(teaching_reply.contains("remember"), "Frank should acknowledge and retain player teaching")
	var taught_reply := str(frank.call("_make_contextual_reply", "What is pond?"))
	assert(taught_reply.contains("fresh water"), "Frank should explain a taught word from his own vocabulary")
	var unknown_reply := str(frank.call("_make_contextual_reply", "What is volcano?"))
	assert(unknown_reply.to_lower().contains("don't know"), "Frank should admit when a concept is unknown")
	frank.call("receive_player_message", "My name is Alex")
	var name_reply := str(frank.call("_make_contextual_reply", "What is my name?"))
	assert(name_reply.contains("Alex"), "Frank should recall the player's introduced name")
	var discovery := str(frank.call("_make_contextual_reply", "What did you discover?"))
	assert(discovery.contains("pond") or discovery.contains("fresh water"), "Frank should refer to an actual remembered experience")
	frank.queue_free()
	await process_frame

	print("PASS: Gen22 attention, working memory, causal learning, multi-step planning, vocabulary, reflection, dialogue memory, persistence and Gen21 compatibility plus grounded Frank dialogue")
	quit()
