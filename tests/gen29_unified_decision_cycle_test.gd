extends SceneTree
## Gen29 unified decision-cycle, bounded retrieval and exactly-once learning tests.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var script = load("res://scripts/frank_cognitive_core.gd")
	assert(script != null, "Cognitive core must load")
	var brain = script.new()
	brain.observe_fact("observation:pond", {"kind": "freshwater", "topic": "pond", "explanation": "Fresh water is available at the pond."}, "observed", 0.95)
	brain.teach_fact("survival_rule", "Drink fresh water to restore hydration.")
	brain.remember_working_item("pond_target", "freshwater pond nearby", 0.8)
	var retrieved: Array = brain.retrieve_relevant_evidence("freshwater pond", 99)
	assert(retrieved.size() <= 6, "Retrieval must enforce the global six-result ceiling")
	assert(not retrieved.is_empty(), "Relevant observed evidence must be retrievable")
	var found_observation := false
	for item in retrieved:
		if str(item.get("source", "")) == "observed" and str(item.get("evidence_type", "")) == "observation":
			found_observation = true
	assert(found_observation, "Observed evidence provenance must survive retrieval")
	brain.observe_fact("hypothesis:rain", {"topic": "rain", "explanation": "Rain may arrive soon."}, "hypothesis", 0.4)
	var hypothesis: Dictionary = brain.get_fact("hypothesis:rain")
	assert(str(hypothesis.get("epistemic_state", "")) == "hypothesis", "Hypotheses must remain explicitly uncertain")
	brain.observe_fact("dialogue:claim", {"topic": "distant island", "explanation": "A provider claimed there is a volcano."}, "model_output", 0.99)
	var provider_claim: Dictionary = brain.get_fact("dialogue:claim")
	assert(str(provider_claim.get("evidence_type", "")) == "dialogue_memory" and str(provider_claim.get("status", "")) == "dialogue" and float(provider_claim.get("confidence", 1.0)) <= 0.25, "Provider output must remain low-confidence dialogue memory, never a confirmed fact")
	brain.observe_fact("experience:stone", {"topic": "stone", "explanation": "A stone was directly handled."}, "experienced", 0.9)
	assert(str(brain.get_fact("experience:stone").get("evidence_type", "")) == "confirmed_outcome", "Directly experienced evidence must retain confirmed-outcome provenance")
	assert(float(hypothesis.get("observed_at_unix_seconds", 0.0)) > 1000000000.0, "Persisted observation timestamps must use wall-clock time, not process-relative ticks")

	var cycle_id: String = brain.begin_decision_cycle({"hunger": 30.0, "hydration": 40.0, "stamina": 70.0}, "freshwater pond")
	var selected: Dictionary = brain.select_action([
		{"action": "seek_water", "score": 10.0, "feasibility": 1.0},
		{"action": "seek_food", "score": 10.0, "feasibility": 1.0}
	])
	assert(not selected.is_empty(), "A supported candidate should be selected")
	assert(str(selected.get("action", "")) == "seek_food", "Equal-scoring candidates must use a deterministic lexical tie-break")
	var ranked_candidates: Array = selected.get("ranked_candidates", [])
	assert(ranked_candidates.size() == 2 and ranked_candidates[0].has("decision_score") and ranked_candidates[0].has("reason"), "Selection must expose bounded final scores and reasons for every candidate")
	var oversized_candidates: Array[Dictionary] = []
	for candidate_index in range(20):
		oversized_candidates.append({"action": "candidate_%02d" % candidate_index, "score": float(candidate_index)})
	var bounded_selection: Dictionary = brain.select_action(oversized_candidates)
	assert(bounded_selection.get("ranked_candidates", []).size() == 12, "Decision candidate ranking must enforce its global bound")
	assert(float(brain.decision_history.back().get("time_unix_seconds", 0.0)) > 1000000000.0, "Persisted decision-history timestamps must use wall-clock time")
	brain.learn_causal_relation("rain", "wet_ground", "observed", 0.8)
	assert(float(brain.causal_rules["rain=>wet_ground"].get("updated_at_unix_seconds", 0.0)) > 1000000000.0, "Persisted causal-learning timestamps must use wall-clock time")
	brain.update_decision_cycle(cycle_id, {"selected_action": str(selected.get("action", "")), "candidates": [{"action": "seek_food"}, {"action": "seek_water"}]})
	var trace: Dictionary = brain.decision_cycles.back()
	assert(str(trace.get("cycle_id", "")) == cycle_id and not str(trace.get("selected_action", "")).is_empty(), "Decision trace must retain stable identity and selection")
	assert(float(trace.get("time_unix_seconds", 0.0)) > 1000000000.0, "Persisted decision-cycle timestamps must survive process restarts")
	var trace_evidence: Array = trace.get("evidence", [])
	assert(trace_evidence.size() <= 6, "Decision trace evidence must obey the global retrieval ceiling")
	if not trace_evidence.is_empty():
		assert(trace_evidence[0].has("evidence_type") and trace_evidence[0].has("confidence") and trace_evidence[0].has("relevance"), "Decision trace evidence must preserve provenance, confidence and relevance")

	# A later deliberation must not steal the terminal outcome of an earlier action.
	brain.update_decision_cycle(cycle_id, {"action_id": "frank:200", "dispatch_status": "action_active"})
	var later_cycle_id: String = brain.begin_decision_cycle({"hunger": 20.0}, "food")
	var delayed_failure := {"action_id": "frank:200", "goal": "seek_food", "result": "failure", "outcome_reason": "target disappeared"}
	assert(brain.record_terminal_outcome(delayed_failure), "A delayed terminal outcome should be learned")
	var original_cycle: Dictionary = brain.decision_cycles[0]
	var later_cycle: Dictionary = brain.decision_cycles.back()
	assert(str(original_cycle.get("cycle_id", "")) == cycle_id and str(original_cycle.get("terminal_result", "")) == "failure", "Terminal result must attach to the cycle that dispatched its action")
	assert(str(later_cycle.get("cycle_id", "")) == later_cycle_id and str(later_cycle.get("terminal_result", "")) == "pending", "A newer unrelated decision cycle must remain pending")

	var failure := {"action_id": "frank:100", "goal": "seek_water", "result": "failure", "outcome_reason": "target unavailable"}
	assert(brain.record_terminal_outcome(failure), "A canonical failure should be learned once")
	assert(not brain.record_terminal_outcome(failure), "Replayed terminal action must not be learned twice")
	assert(int(brain.action_outcomes["seek_water"]["failure"]) == 1, "Duplicate failure replay must not increment counts")
	var family_failure := {"action_id": "frank:104", "goal": "water", "learning_action": "seek_water", "result": "failure", "outcome_reason": "no water"}
	assert(brain.record_terminal_outcome(family_failure), "Grouped canonical action families should still map to their learned action")
	assert(int(brain.action_outcomes["seek_water"]["failure"]) == 2, "Terminal family outcomes must update the selected goal action, not only the lifecycle family")

	var unverified_success := {"action_id": "frank:101", "goal": "seek_water", "result": "success", "outcome_reason": "claimed success"}
	var unverified_cycle_id: String = brain.begin_decision_cycle({"hydration": 20.0}, "water")
	brain.update_decision_cycle(unverified_cycle_id, {"action_id": "frank:101", "dispatch_status": "action_active"})
	assert(not brain.record_terminal_outcome(unverified_success, false), "Unverified success must never become learning")
	var rejected_trace: Dictionary = brain.decision_cycles.back()
	assert(str(rejected_trace.get("terminal_result", "")) == "unverified_success" and not bool(rejected_trace.get("learning_applied", true)), "Rejected success must remain visible without claiming learning")
	assert(brain.record_terminal_outcome(unverified_success, true), "Resident-verified success should be learned")
	var verified_trace: Dictionary = brain.decision_cycles.back()
	assert(str(verified_trace.get("terminal_result", "")) == "success" and bool(verified_trace.get("learning_applied", false)), "Verified success should complete the originating trace")
	assert(not brain.record_terminal_outcome(unverified_success, true), "Verified success replay must remain idempotent")
	assert(int(brain.action_outcomes["seek_water"]["success"]) == 1, "Only one verified success should be counted")

	var cooldown_failure := {"action_id": "frank:103", "goal": "seek_food", "result": "failure", "context_key": "h2:w2:e4", "outcome_reason": "same target blocked"}
	assert(brain.record_terminal_outcome(cooldown_failure), "Contextual failure should be learned")
	var cooled: Dictionary = brain.select_action([{"action": "seek_food", "score": 10.0}], {"context_key": "h2:w2:e4"})
	var changed_context: Dictionary = brain.select_action([{"action": "seek_food", "score": 10.0}], {"context_key": "h3:w2:e4"})
	assert(float(cooled.get("cooldown_penalty", 0.0)) > 0.0, "Repeated same-context failures should receive a bounded cooldown penalty")
	assert(float(changed_context.get("cooldown_penalty", -1.0)) == 0.0, "A changed need context must restore candidate eligibility")

	var cancelled := {"action_id": "frank:102", "goal": "seek_food", "result": "cancelled", "outcome_reason": "user cancelled"}
	assert(brain.record_terminal_outcome(cancelled), "Cancellation should be recorded as inconclusive")
	assert(int(brain.action_outcomes["seek_food"]["inconclusive"]) == 1, "Cancellation must not count as failure or success")

	var saved: Dictionary = brain.save_state()
	assert(int(saved.get("cognition_schema_version", 0)) == 2, "New cognition state must carry a schema version")
	var restored = script.new()
	restored.restore_state(saved)
	assert(restored.decision_cycles.size() == 3, "Decision traces must survive save and restore")
	assert(not restored.record_terminal_outcome(failure), "Idempotency keys must survive save and restore")
	var restored_cooldown: Dictionary = restored.select_action([{"action": "seek_food", "score": 10.0}], {"context_key": "h2:w2:e4"})
	assert(float(restored_cooldown.get("cooldown_penalty", 0.0)) > 0.0, "Wall-clock cooldown expiry must survive cognitive save/restore")
	var legacy_cooldown = script.new()
	legacy_cooldown.restore_state({"failure_cooldowns": {"seek_food": {"context_key": "h2:w2:e4", "until_ticks_msec": 999999999}, "malformed": "not-a-dictionary"}})
	assert(not legacy_cooldown.failure_cooldowns.has("malformed"), "Malformed persisted cooldown entries must be discarded safely")
	var expired_legacy: Dictionary = legacy_cooldown.select_action([{"action": "seek_food", "score": 10.0}], {"context_key": "h2:w2:e4"})
	assert(float(expired_legacy.get("cooldown_penalty", 0.0)) == 0.0, "Legacy monotonic-only cooldowns must not become stale after process restart")
	for cycle_index in range(30):
		restored.begin_decision_cycle({"cycle": cycle_index}, "freshwater")
	assert(restored.decision_cycles.size() == 24, "Decision trace history must remain bounded")
	assert(int(restored.action_outcomes["seek_water"]["failure"]) == 2, "Restored replay must not double count")

	var legacy = script.new()
	legacy.restore_state({"knowledge": {"legacy": {"topic": "legacy", "source": "observed"}}, "experiences": [], "action_outcomes": {}})
	assert(legacy.knowledge.has("legacy") and legacy.decision_cycles.is_empty(), "Legacy cognition snapshots must restore with safe Gen29 defaults")

	# Exercise the actual resident's idle-goal path, not only the cognitive helper.
	var resident_script = load("res://scripts/autonomous_resident.gd")
	assert(resident_script != null, "Autonomous resident must load")
	var resident: CharacterBody3D = resident_script.new()
	root.add_child(resident)
	await process_frame
	resident.set("hunger", 100.0)
	resident.set("hydration", 100.0)
	resident.set("energy", 100.0)
	resident.set("state", "idle")
	resident.call("_choose_goal")
	var resident_brain: Object = resident.get("_cognitive_core")
	var resident_cycles: Array = resident_brain.get("decision_cycles")
	assert(not resident_cycles.is_empty(), "Resident goal selection must create a decision cycle")
	var resident_trace: Dictionary = resident_cycles.back()
	assert(resident_trace.get("candidates", []).size() == 3, "Idle object, experiment and exploration candidates must be captured")
	assert(not str(resident_trace.get("selected_action", "")).is_empty(), "Resident-selected activity must be recorded in the decision trace")
	assert(str(resident_trace.get("dispatch_status", "")) != "not_dispatched", "Resident decision trace must report its dispatch/precondition outcome")
	assert(float(resident_trace.get("selected_score", 0.0)) != 0.0 and not str(resident_trace.get("selection_reason", "")).is_empty(), "Resident trace must retain the final selected score and explanation")
	var resident_candidates: Array = resident_trace.get("candidates", [])
	assert(not resident_candidates.is_empty() and resident_candidates[0].has("score") and resident_candidates[0].has("reason"), "Resident trace must preserve ranked candidate scores and reasons")
	var resident_cycle_id := str(resident_trace.get("cycle_id", ""))
	resident.call("_record_instant_action_outcome", "experiment_material", "success", "verified sharpened stick created", true, resident_cycle_id, "Test stick")
	var resident_history: Array = resident.get("_action_history")
	var experiment_record: Dictionary = resident_history.back()
	var experiment_action_id := str(experiment_record.get("action_id", ""))
	var experiment_id_parts := experiment_action_id.split(":")
	assert(experiment_id_parts.size() == 3 and experiment_id_parts[1].is_valid_int() and str(experiment_record.get("learning_action", "")) == "experiment_material", "Session-scoped action IDs must preserve the legacy numeric sequence field for Gen26 restore")
	assert(int(resident_brain.action_outcomes["experiment_material"]["success"]) == 1, "Verified instant experiment outcome must enter learning exactly once")
	var completed_trace: Dictionary = resident_brain.decision_cycles.back()
	assert(str(completed_trace.get("action_id", "")) == str(experiment_record.get("action_id", "")) and str(completed_trace.get("terminal_result", "")) == "success", "Instant experiment outcome must close its originating decision trace")

	# Repeated lifecycle synchronisation must not rebind an older active action
	# to a later, unrelated decision cycle.
	resident.set("state", "seek_food")
	var origin_cycle := str(resident_brain.begin_decision_cycle({"state": "seek_food"}, "food"))
	resident_brain.call("update_decision_cycle", origin_cycle, {"selected_action": "seek_food"})
	resident.call("_sync_action_lifecycle")
	var active_action: Dictionary = resident.get("_action_record")
	assert(not str(active_action.get("action_id", "")).is_empty(), "Starting a resident action must create a canonical action ID")
	var resident_later_cycle_id := str(resident_brain.begin_decision_cycle({"state": "seek_food"}, "food retry"))
	resident.call("_sync_action_lifecycle")
	var later_trace: Dictionary = resident_brain.decision_cycles.back()
	assert(str(later_trace.get("cycle_id", "")) == resident_later_cycle_id and str(later_trace.get("action_id", "")).is_empty(), "An existing action must not be rebound to a newer decision cycle")
	var origin_trace: Dictionary = resident_brain.decision_cycles.filter(func(cycle: Dictionary) -> bool: return str(cycle.get("cycle_id", "")) == origin_cycle)[0]
	assert(str(origin_trace.get("action_id", "")) == str(active_action.get("action_id", "")), "Canonical action must remain bound to its originating cycle")
	assert(bool(resident.call("set_action_result", "success", "Verified food inventory effect", true)), "Resident must accept a verified terminal success")
	resident.set("state", "idle")
	resident.call("_sync_action_lifecycle")
	var completed_origin: Dictionary = resident_brain.decision_cycles.filter(func(cycle: Dictionary) -> bool: return str(cycle.get("cycle_id", "")) == origin_cycle)[0]
	var still_pending: Dictionary = resident_brain.decision_cycles.back()
	assert(str(completed_origin.get("terminal_result", "")) == "success" and bool(completed_origin.get("learning_applied", false)), "Canonical resident terminal success must update and learn from its originating cycle")
	assert(str(still_pending.get("cycle_id", "")) == resident_later_cycle_id and str(still_pending.get("action_id", "")).is_empty(), "Terminal learning must not contaminate a newer unrelated cycle")
	assert(int(resident_brain.action_outcomes["seek_food"]["success"]) == 1, "Resident-verified action success must update the selected goal's learned score exactly once")
	assert(resident.call("set_action_result", "success", "test verified food collection", true), "Resident must accept a verified canonical action result")
	assert(not resident_brain.action_outcomes.has("seek_food"), "Active action must not be learned before its terminal lifecycle transition")
	resident.set("state", "idle")
	resident.call("_sync_action_lifecycle")
	assert(int(resident_brain.action_outcomes.get("seek_food", {}).get("success", 0)) == 1, "Verified canonical resident terminal outcome must enter learning exactly once")
	var terminal_origin_trace: Dictionary = resident_brain.decision_cycles.filter(func(cycle: Dictionary) -> bool: return str(cycle.get("cycle_id", "")) == origin_cycle)[0]
	assert(str(terminal_origin_trace.get("terminal_result", "")) == "success" and bool(terminal_origin_trace.get("learning_applied", false)), "Canonical resident terminal outcome must close its originating decision trace")
	print("PASS: Gen29 unified decision trace, resident integration, originating-cycle binding, canonical terminal learning, provenance, bounded retrieval, terminal outcome idempotency and schema compatibility")
	quit()
