# Gen25 final regression checkpoint: compound dialogue, memory retrieval and conservative grounding.
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var language_script = load("res://scripts/frank_language_understanding.gd")
	assert(language_script != null, "Gen25 language understanding layer must load")
	var language = language_script.new()

	var direct: Dictionary = language.interpret("What do you know about fresh water?")
	var paraphrase: Dictionary = language.interpret("Tell me about fresh water")
	assert(direct.get("intent") == "information_question", "Question intent should be identified")
	assert(str(direct.get("topic", "")).contains("fresh water"), "Topic extraction should preserve meaningful subject")
	assert(str(paraphrase.get("topic", "")).contains("fresh water"), "Paraphrased questions should resolve to the same topic")

	var why: Dictionary = language.interpret("Why does sleeping restore stamina?")
	assert(why.get("intent") == "causal_explanation", "Why questions should be classified as causal explanations")
	var how: Dictionary = language.interpret("How can I make a tool?")
	assert(how.get("intent") == "procedural_explanation", "How questions should be classified as procedural explanations")

	var follow_up: Dictionary = language.interpret("Tell me more", "fresh water")
	assert(follow_up.get("is_follow_up", false), "Short follow-ups should be detected")
	assert(follow_up.get("topic") == "fresh water", "Follow-ups should inherit the previous topic")
	var compound: Dictionary = language.interpret("What are you doing and how are you feeling?")
	assert(compound.get("parts", []).size() == 2, "Compound questions should be separated into independently answerable parts")

	var brain_script = load("res://scripts/frank_cognitive_core.gd")
	assert(brain_script != null, "Cognitive core must load")
	var brain = brain_script.new()
	brain.observe_fact("water:pond", {"topic": "fresh water", "kind": "pond", "explanation": "Fresh water was observed at the inland pond."}, "observed", 0.92)
	brain.record_experience("collect water", "obtain fresh water", "collected fresh water from the pond", "success")
	var evidence: Array = brain.retrieve_relevant_evidence("Where can I collect fresh water?", 3)
	assert(not evidence.is_empty(), "Relevant evidence should be retrieved")
	assert(evidence[0].has("source") and evidence[0].has("confidence") and evidence[0].has("relevance"), "Retrieved evidence must preserve provenance and confidence")
	assert(evidence[0].get("source") == "observed" or evidence[0].get("source") == "personal_experience", "Evidence should retain its original source")

	brain.remember_working_item("tide", "I was taught that the tide rises and falls.", 0.8)
	brain.remember_dialogue("What is the tide?", "tide", "I remember being taught that the tide rises and falls.")
	var memory_evidence: Array = brain.retrieve_relevant_evidence("tide rises and falls", 6)
	var found_memory_source := false
	for item in memory_evidence:
		if str(item.get("source", "")) in ["working_memory", "dialogue_memory"]:
			found_memory_source = true
	assert(found_memory_source, "Relevant working and dialogue memories should be retrievable")
	var saved: Dictionary = brain.save_state()
	var restored = brain_script.new()
	restored.restore_state(saved)
	assert(not restored.retrieve_relevant_evidence("fresh water pond", 3).is_empty(), "Evidence retrieval should survive cognitive save/reload")

	brain.learn_causal_relation("sleep", "stamina recovery", "observed", 0.85)
	var causal_evidence: Array = brain.retrieve_relevant_evidence("Why does sleep restore stamina?", 3)
	assert(not causal_evidence.is_empty(), "Relevant causal learning should be retrievable")
	assert(causal_evidence[0].get("evidence_type") == "causal_relation", "Causal evidence should retain its evidence type")
	var context_script = load("res://scripts/frank_prompt_context.gd")
	assert(context_script != null, "Grounded provider context builder must load")
	var context_builder = context_script.new()
	var provider_context: Dictionary = context_builder.build_context(brain, {"hunger": 80.0, "hydration": 75.0, "stamina": 60.0, "survival_status": "alive", "current_activity": "rest"}, "Why does sleep restore stamina?")
	assert(not provider_context.get("relevant_evidence", []).is_empty(), "Optional model context should include query-relevant evidence")
	assert(JSON.stringify(provider_context).length() <= 1800, "Query-relevant context must remain bounded")


	# Exercise the integrated resident message path and player-taught evidence.
	var memory_file := ProjectSettings.globalize_path("user://frankenstein_memory_gen19.cfg")
	if FileAccess.file_exists(memory_file):
		DirAccess.remove_absolute(memory_file)
	var resident_script = load("res://scripts/autonomous_resident.gd")
	assert(resident_script != null, "Resident integration must load")
	var frank = resident_script.new()
	root.add_child(frank)
	await process_frame
	frank.get("_cognitive_core").call("learn_causal_relation", "sleep", "stamina recovery", "observed", 0.9)
	frank.set("_last_player_message", "Why does sleep restore stamina?")
	assert(bool(frank.call("_is_grounded_language_response", "Sleep leads to stamina recovery.")), "Optional model wording should pass when its content is grounded in retrieved evidence")
	assert(not bool(frank.call("_is_grounded_language_response", "A volcano is erupting with lava.")), "Unsupported optional model claims should be rejected")
	var compound_reply := str(frank.call("_make_contextual_reply", "What are you doing and how are you feeling?"))
	assert(compound_reply.to_lower().contains("idle") and compound_reply.length() > 50, "Frank should construct a response covering both parts of a compound question")
	frank.call("receive_player_message", "My name is Alex")
	frank.call("receive_teaching", "fresh water", "Fresh water is safe to drink when collected from a clean freshwater pond.")
	var paraphrased_reply := str(frank.call("receive_player_message", "Tell me about fresh water"))
	assert(paraphrased_reply.to_lower().contains("fresh water"), "The real conversation path should answer a paraphrased taught topic")
	assert(paraphrased_reply.to_lower().contains("taught") or paraphrased_reply.to_lower().contains("you taught"), "The answer should identify player teaching as its evidence source")
	var follow_up_reply := str(frank.call("receive_player_message", "Tell me more"))
	assert(follow_up_reply.to_lower().contains("fresh water"), "The real conversation path should retain the topic for a follow-up")
	frank.traits["curiosity"] = 0.88
	frank.call("_save_memory")
	frank.queue_free()
	await process_frame
	var restored_frank = resident_script.new()
	root.add_child(restored_frank)
	await process_frame
	assert(is_equal_approx(float(restored_frank.traits.get("curiosity", 0.0)), 0.88), "Stable personality traits should survive resident save/reload")
	assert(restored_frank.get_player_name() == "Alex", "Frank should retain the player name across save/reload")
	restored_frank.queue_free()
	await process_frame

	print("PASS: Gen25 intent parsing, paraphrase topic extraction, why/how classification, follow-up resolution, evidence provenance and persistence")
	quit()
