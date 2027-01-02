extends RefCounted
## Lightweight, offline cognitive foundation for Frank.
## Soar-inspired working context and experience learning; graph-ready grounded knowledge.
const MAX_KNOWLEDGE := 64
const MAX_EXPERIENCES := 32
const MAX_DECISION_CYCLES := 24
const MAX_DECISION_CANDIDATES := 12
const MAX_LEARNED_ACTION_IDS := 128
const COGNITION_SCHEMA_VERSION := 2
var knowledge: Dictionary = {}
var experiences: Array[Dictionary] = []
var action_outcomes: Dictionary = {}
var working_context: Dictionary = {}
var dialogue_context: Dictionary = {}
var decision_history: Array[Dictionary] = []
var decision_cycles: Array[Dictionary] = []
var learned_action_ids: Dictionary = {}
var failure_cooldowns: Dictionary = {}
var _decision_cycle_sequence := 0

# Gen22: bounded working memory, causal learning, planning, vocabulary and reflection.
const MAX_WORKING_ITEMS := 8
const MAX_CAUSAL_RULES := 48
const MAX_PLANS := 8
const MAX_DIALOGUE_TURNS := 16
const MAX_VOCABULARY := 64
var working_memory: Array[Dictionary] = []
var causal_rules: Dictionary = {}
var goal_plans: Array[Dictionary] = []
var dialogue_history: Array[Dictionary] = []
var vocabulary: Dictionary = {}
var attention_focus := ""
var last_reflection: Dictionary = {}

func attend_to(item_id: String, relevance: float, context: Dictionary = {}) -> float:
	var score := clampf(relevance, 0.0, 1.0)
	if not item_id.is_empty() and item_id == attention_focus:
		score = minf(1.0, score + 0.15)
	if bool(context.get("urgent", false)):
		score = minf(1.0, score + 0.25)
	if bool(context.get("known", false)) and not bool(context.get("changed", false)):
		score *= 0.65
	return score

func remember_working_item(item_id: String, detail: String, importance: float = 0.5) -> void:
	var key := item_id.strip_edges().to_lower()
	if key.is_empty() or detail.strip_edges().is_empty():
		return
	for index in range(working_memory.size()):
		if str(working_memory[index].get("id", "")) == key:
			working_memory[index] = {"id": key, "detail": detail.left(180), "importance": clampf(importance, 0.0, 1.0), "uses": int(working_memory[index].get("uses", 0)) + 1}
			attention_focus = key
			return
	working_memory.append({"id": key, "detail": detail.left(180), "importance": clampf(importance, 0.0, 1.0), "uses": 0})
	working_memory.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("importance", 0.0)) > float(b.get("importance", 0.0)))
	while working_memory.size() > MAX_WORKING_ITEMS:
		working_memory.pop_back()
	attention_focus = key

func recall_working_item(item_id: String) -> Dictionary:
	for item in working_memory:
		if str(item.get("id", "")) == item_id.strip_edges().to_lower():
			return item.duplicate(true)
	return {}

func learn_causal_relation(cause: String, effect: String, outcome: String, confidence: float = 0.5) -> void:
	var cause_key := cause.strip_edges().to_lower()
	var effect_key := effect.strip_edges().to_lower()
	if cause_key.is_empty() or effect_key.is_empty() or outcome not in ["observed", "supported", "contradicted"]:
		return
	var key := cause_key + "=>" + effect_key
	var rule: Dictionary = causal_rules.get(key, {"cause": cause_key, "effect": effect_key, "support": 0, "contradictions": 0, "support_weight": 0.0, "contradiction_weight": 0.0, "confidence": 0.5})
	if outcome == "contradicted":
		rule["contradictions"] = int(rule.get("contradictions", 0)) + 1
		rule["contradiction_weight"] = float(rule.get("contradiction_weight", 0.0)) + clampf(confidence, 0.0, 1.0)
	else:
		rule["support"] = int(rule.get("support", 0)) + 1
		rule["support_weight"] = float(rule.get("support_weight", 0.0)) + clampf(confidence, 0.0, 1.0)
	var support_weight := float(rule.get("support_weight", 0.0))
	var contradiction_weight := float(rule.get("contradiction_weight", 0.0))
	rule["confidence"] = clampf((support_weight + 1.0) / (support_weight + contradiction_weight + 2.0), 0.05, 0.99)
	rule["updated_at_unix_seconds"] = Time.get_unix_time_from_system()
	causal_rules[key] = rule
	while causal_rules.size() > MAX_CAUSAL_RULES:
		causal_rules.erase(causal_rules.keys()[0])

func predict_effect(cause: String, minimum_confidence: float = 0.55) -> Dictionary:
	var prefix := cause.strip_edges().to_lower() + "=>"
	var best: Dictionary = {}
	for key in causal_rules:
		var rule: Dictionary = causal_rules[key]
		if str(key).begins_with(prefix) and float(rule.get("confidence", 0.0)) >= minimum_confidence:
			if best.is_empty() or float(rule.get("confidence", 0.0)) > float(best.get("confidence", 0.0)):
				best = rule.duplicate(true)
	return best

func generalize_causal_effect(new_cause: String, minimum_confidence: float = 0.5) -> Dictionary:
	var new_tokens := new_cause.strip_edges().to_lower().split(" ", false)
	var best: Dictionary = {}
	var best_overlap := 0
	for key in causal_rules:
		var rule: Dictionary = causal_rules[key]
		var confidence := float(rule.get("confidence", 0.0))
		if confidence < minimum_confidence:
			continue
		var known_tokens := str(rule.get("cause", "")).split(" ", false)
		var overlap := 0
		for token in new_tokens:
			if token.length() >= 4 and token in known_tokens:
				overlap += 1
		if overlap > best_overlap or (overlap == best_overlap and overlap > 0 and confidence > float(best.get("confidence", 0.0))):
			best_overlap = overlap
			best = rule.duplicate(true)
	if best.is_empty():
		return {}
	best["confidence"] = clampf(float(best.get("confidence", 0.0)) * 0.8, 0.0, 1.0)
	best["generalized_from"] = str(best.get("cause", ""))
	best["applied_to"] = new_cause.strip_edges()
	best["is_generalization"] = true
	return best if float(best["confidence"]) >= minimum_confidence else {}

func create_goal_plan(goal: String, steps: Array) -> bool:
	var clean_goal := goal.strip_edges().left(100)
	if clean_goal.is_empty() or steps.is_empty():
		return false
	var clean_steps: Array[Dictionary] = []
	for step in steps:
		var description := str(step).strip_edges().left(100)
		if not description.is_empty():
			clean_steps.append({"description": description, "complete": false})
	if clean_steps.is_empty():
		return false
	goal_plans.append({"goal": clean_goal, "steps": clean_steps, "active": true, "created_at_unix_seconds": Time.get_unix_time_from_system()})
	while goal_plans.size() > MAX_PLANS:
		goal_plans.pop_front()
	return true

func advance_goal_plan(goal: String, step_index: int, success: bool = true) -> bool:
	for plan_index in range(goal_plans.size() - 1, -1, -1):
		var plan: Dictionary = goal_plans[plan_index]
		if str(plan.get("goal", "")) != goal or not bool(plan.get("active", false)):
			continue
		var steps: Array = plan.get("steps", [])
		if step_index < 0 or step_index >= steps.size():
			return false
		steps[step_index]["complete"] = success
		plan["steps"] = steps
		if not success:
			plan["replan_needed"] = true
		else:
			plan["replan_needed"] = false
		plan["active"] = not _all_steps_complete(steps)
		goal_plans[plan_index] = plan
		return true
	return false

func _all_steps_complete(steps: Array) -> bool:
	for step in steps:
		if not bool(step.get("complete", false)):
			return false
	return true

func get_active_plan() -> Dictionary:
	for index in range(goal_plans.size() - 1, -1, -1):
		if bool(goal_plans[index].get("active", false)):
			return goal_plans[index].duplicate(true)
	return {}

func learn_word(word: String, meaning: String, source: String = "context") -> bool:
	var key := word.strip_edges().to_lower()
	var value := meaning.strip_edges()
	if key.is_empty() or value.is_empty():
		return false
	vocabulary[key] = {"meaning": value.left(180), "source": source, "confidence": 0.9 if source == "taught" else 0.65}
	while vocabulary.size() > MAX_VOCABULARY:
		vocabulary.erase(vocabulary.keys()[0])
	return true

func explain_word(word: String) -> String:
	var record: Dictionary = vocabulary.get(word.strip_edges().to_lower(), {})
	return str(record.get("meaning", ""))

func reflect() -> Dictionary:
	var uncertain := 0
	for fact_id in knowledge:
		if float(knowledge[fact_id].get("confidence", 0.0)) < 0.7:
			uncertain += 1
	last_reflection = {
		"known_facts": knowledge.size(),
		"uncertain_facts": uncertain,
		"recent_experiences": experiences.size(),
		"active_plan": get_active_plan().get("goal", ""),
		"working_items": working_memory.size(),
		"causal_rules": causal_rules.size(),
		"next_step": "investigate uncertain knowledge" if uncertain > 0 else "seek a useful new experience"
	}
	return last_reflection.duplicate(true)

func get_intelligence_summary() -> Dictionary:
	return {
		"known_facts": knowledge.size(),
		"experiences": experiences.size(),
		"working_memory": working_memory.size(),
		"causal_rules": causal_rules.size(),
		"plans": goal_plans.size(),
		"dialogue_turns": dialogue_history.size(),
		"vocabulary": vocabulary.size(),
		"reflection": last_reflection.duplicate(true)
	}


func observe_fact(fact_id: String, facts: Dictionary, source: String = "observed", confidence: float = 1.0) -> void:
	if fact_id.strip_edges().is_empty():
		return
	var previous: Dictionary = knowledge.get(fact_id, {})
	var record := facts.duplicate(true)
	record["id"] = fact_id
	record["source"] = source
	record["evidence_type"] = _evidence_type_for_source(source)
	record["epistemic_state"] = record["evidence_type"]
	var safe_confidence := clampf(confidence, 0.0, 1.0)
	match str(record["evidence_type"]):
		"dialogue_memory":
			safe_confidence = minf(safe_confidence, 0.25)
			record["status"] = "dialogue"
		"hypothesis":
			safe_confidence = minf(safe_confidence, 0.5)
			record["status"] = "hypothesis"
		"inference":
			safe_confidence = minf(safe_confidence, 0.65)
			record["status"] = "inferred"
		"teaching":
			record["status"] = "taught"
		"observation", "confirmed_outcome":
			record["status"] = "known" if safe_confidence >= 0.75 else "suspected"
		_:
			safe_confidence = minf(safe_confidence, 0.49)
			record["status"] = "unverified"
	record["confidence"] = safe_confidence
	record["observed_at_unix_seconds"] = Time.get_unix_time_from_system()
	record["revision"] = int(previous.get("revision", 0)) + 1
	knowledge[fact_id] = record
	_trim_knowledge()

func _evidence_type_for_source(source: String) -> String:
	match source.strip_edges().to_lower():
		"observed", "world_observation":
			return "observation"
		"taught", "teaching":
			return "teaching"
		"hypothesis":
			return "hypothesis"
		"inference", "causal_learning":
			return "inference"
		"dialogue_memory", "provider", "model_output":
			return "dialogue_memory"
		"experienced", "confirmed_outcome":
			return "confirmed_outcome"
		_:
			return "unclassified"

func teach_fact(topic: String, explanation: String) -> bool:
	var key := topic.strip_edges().to_lower()
	var value := explanation.strip_edges()
	if key.is_empty() or value.is_empty():
		return false
	observe_fact("teaching:" + key, {"topic": key, "explanation": value.left(240)}, "taught", 0.95)
	learn_word(key, value, "taught")
	return true

func get_fact(fact_id: String) -> Dictionary:
	var record: Dictionary = knowledge.get(fact_id, {})
	return record.duplicate(true)

func find_teaching(topic: String) -> String:
	var key := topic.strip_edges().to_lower()
	var record: Dictionary = knowledge.get("teaching:" + key, {})
	return str(record.get("explanation", ""))

func record_experience(action: String, expected: String, actual: String, outcome: String, action_id: String = "") -> bool:
	if action.strip_edges().is_empty() or outcome not in ["success", "failure", "interrupted", "inconclusive"]:
		return false
	var stable_action_id := action_id.strip_edges()
	if not stable_action_id.is_empty():
		if learned_action_ids.has(stable_action_id):
			return false
		learned_action_ids[stable_action_id] = outcome
		while learned_action_ids.size() > MAX_LEARNED_ACTION_IDS:
			learned_action_ids.erase(learned_action_ids.keys()[0])
	var record := {"action": action, "expected": expected.left(160), "actual": actual.left(160), "outcome": outcome, "evidence_type": "confirmed_outcome" if outcome == "success" else "action_outcome", "time_unix_seconds": Time.get_unix_time_from_system()}
	experiences.append(record)
	while experiences.size() > MAX_EXPERIENCES:
		experiences.pop_front()
	var totals: Dictionary = action_outcomes.get(action, {"success": 0, "failure": 0, "interrupted": 0, "inconclusive": 0})
	totals[outcome] = int(totals.get(outcome, 0)) + 1
	action_outcomes[action] = totals
	return true

## Terminal records are accepted only once, and success requires resident-verified world effect.
func record_terminal_outcome(action_record: Dictionary, verified_world_effect: bool = false) -> bool:
	var action_id := str(action_record.get("action_id", "")).strip_edges()
	var result := str(action_record.get("result", action_record.get("status", "")))
	if action_id.is_empty() or result not in ["success", "failure", "interrupted", "cancelled"]:
		return false
	if learned_action_ids.has(action_id):
		return false
	if result == "success" and not verified_world_effect:
		update_decision_cycles_for_action(action_id, {
			"terminal_result": "unverified_success",
			"learning_applied": false,
			"outcome_recorded": false,
			"learning_rejection_reason": "world_effect_not_verified"
		})
		return false
	var outcome := "inconclusive" if result == "cancelled" else result
	var action := str(action_record.get("learning_action", action_record.get("goal", action_record.get("phase", "unknown"))))
	var reason := str(action_record.get("outcome_reason", action_record.get("cancel_reason", "")))
	var recorded := record_experience(action, "complete " + action, reason.left(160), outcome, action_id)
	if recorded and outcome == "failure":
		var context_key := str(action_record.get("context_key", ""))
		if not context_key.is_empty():
			var prior: Dictionary = failure_cooldowns.get(action, {})
			var failures := int(prior.get("failures", 0)) + 1 if str(prior.get("context_key", "")) == context_key else 1
			var cooldown_seconds := float(mini(30000, 8000 + failures * 5000)) / 1000.0
			failure_cooldowns[action] = {
				"context_key": context_key,
				"failures": mini(failures, 3),
				"until_ticks_msec": Time.get_ticks_msec() + int(cooldown_seconds * 1000.0),
				"until_unix_seconds": Time.get_unix_time_from_system() + cooldown_seconds
			}
	while failure_cooldowns.size() > 16:
		failure_cooldowns.erase(failure_cooldowns.keys()[0])
	if recorded:
		update_decision_cycles_for_action(action_id, {
			"terminal_result": result,
			"learning_applied": true,
			"outcome_recorded": true
		})
	return recorded

## Start a bounded, serialisable trace for one deterministic decision cycle.
func begin_decision_cycle(state_snapshot: Dictionary, query: String = "") -> String:
	_decision_cycle_sequence += 1
	var cycle_id := "cycle:%d:%d" % [int(Time.get_unix_time_from_system() * 1000.0), _decision_cycle_sequence]
	var evidence := retrieve_relevant_evidence(query, MAX_RETRIEVAL_RESULTS) if not query.strip_edges().is_empty() else []
	var evidence_ids: Array[String] = []
	var evidence_trace: Array[Dictionary] = []
	for item in evidence:
		evidence_ids.append(str(item.get("id", "")))
		evidence_trace.append({
			"id": str(item.get("id", "")),
			"source": str(item.get("source", "unknown")),
			"evidence_type": str(item.get("evidence_type", "unclassified")),
			"confidence": clampf(float(item.get("confidence", 0.0)), 0.0, 1.0),
			"relevance": clampf(float(item.get("relevance", 0.0)), 0.0, 1.0),
			"status": str(item.get("status", "unknown"))
		})
	decision_cycles.append({"cycle_id": cycle_id, "time_unix_seconds": Time.get_unix_time_from_system(), "state": state_snapshot.duplicate(true), "query": query.left(120), "evidence_ids": evidence_ids, "evidence": evidence_trace, "candidates": [], "selected_action": "", "action_id": "", "dispatch_status": "not_dispatched", "terminal_result": "pending", "learning_applied": false})
	while decision_cycles.size() > MAX_DECISION_CYCLES:
		decision_cycles.pop_front()
	return cycle_id

func update_decision_cycle(cycle_id: String, patch: Dictionary) -> bool:
	for index in range(decision_cycles.size() - 1, -1, -1):
		if str(decision_cycles[index].get("cycle_id", "")) == cycle_id:
			for key in patch:
				decision_cycles[index][key] = patch[key].duplicate(true) if patch[key] is Dictionary or patch[key] is Array else patch[key]
			return true
	return false

## A terminal action may outlive the decision cycle that dispatched it.
## Update every trace explicitly bound to that action, never whichever cycle is newest.
func update_decision_cycles_for_action(action_id: String, patch: Dictionary) -> int:
	var stable_id := action_id.strip_edges()
	if stable_id.is_empty():
		return 0
	var updated := 0
	for index in range(decision_cycles.size()):
		if str(decision_cycles[index].get("action_id", "")) != stable_id:
			continue
		for key in patch:
			decision_cycles[index][key] = patch[key].duplicate(true) if patch[key] is Dictionary or patch[key] is Array else patch[key]
		updated += 1
	return updated

func evaluate_action(action: String, base_score: float) -> float:
	var totals: Dictionary = action_outcomes.get(action, {})
	return base_score + float(totals.get("success", 0)) * 2.0 - float(totals.get("failure", 0)) * 4.0

func update_working_context(context: Dictionary) -> void:
	working_context = context.duplicate(true)

func get_working_context() -> Dictionary:
	return working_context.duplicate(true)

func answer_knowledge_question(topic: String) -> String:
	var direct := find_teaching(topic)
	if not direct.is_empty():
		return "I was taught that " + topic.replace("_", " ") + ": " + direct
	var key := topic.strip_edges().to_lower()
	for fact_id in knowledge:
		var record: Dictionary = knowledge[fact_id]
		if str(record.get("kind", "")).to_lower() == key or str(record.get("topic", "")).to_lower() == key:
			return "I know about " + key + " from " + str(record.get("source", "an unknown source")) + ", but I should investigate further before claiming more."
	return "I don't know enough about " + key + " yet. I would need to observe it, experience it or be taught."

func remember_dialogue(user_text: String, topic: String, response: String) -> void:
	dialogue_context = {"user_text": user_text.left(160), "topic": topic.left(48).to_lower(), "response": response.left(240), "turn": int(dialogue_context.get("turn", 0)) + 1}
	dialogue_history.append(dialogue_context.duplicate(true))
	while dialogue_history.size() > MAX_DIALOGUE_TURNS:
		dialogue_history.pop_front()
	if not topic.strip_edges().is_empty():
		remember_working_item("conversation:" + topic.to_lower(), user_text.left(120), 0.75)

func answer_follow_up(message: String) -> String:
	var lower := message.strip_edges().to_lower()
	var normalized := lower.trim_suffix("?").trim_suffix("!").strip_edges()
	var follow_up := normalized in ["tell me more", "why", "explain that", "what about that", "what about it", "can you explain"] or normalized.begins_with("tell me more ")
	var topic := str(dialogue_context.get("topic", ""))
	if not follow_up or topic.is_empty():
		return ""
	return answer_knowledge_question(topic)

func save_state() -> Dictionary:
	return {"cognition_schema_version": COGNITION_SCHEMA_VERSION, "decision_cycles": decision_cycles.duplicate(true), "learned_action_ids": learned_action_ids.duplicate(true), "failure_cooldowns": failure_cooldowns.duplicate(true), "decision_cycle_sequence": _decision_cycle_sequence, "knowledge": knowledge.duplicate(true), "experiences": experiences.duplicate(true), "action_outcomes": action_outcomes.duplicate(true), "dialogue_context": dialogue_context.duplicate(true), "decision_history": decision_history.duplicate(true), "working_memory": working_memory.duplicate(true), "causal_rules": causal_rules.duplicate(true), "goal_plans": goal_plans.duplicate(true), "dialogue_history": dialogue_history.duplicate(true), "vocabulary": vocabulary.duplicate(true), "last_reflection": last_reflection.duplicate(true), "attention_focus": attention_focus}

func restore_state(data: Dictionary) -> void:
	_decision_cycle_sequence = maxi(0, int(data.get("decision_cycle_sequence", 0)))
	var saved_cycles: Variant = data.get("decision_cycles", [])
	if saved_cycles is Array:
		decision_cycles.clear()
		for cycle in saved_cycles:
			if cycle is Dictionary:
				decision_cycles.append(cycle.duplicate(true))
	while decision_cycles.size() > MAX_DECISION_CYCLES:
		decision_cycles.pop_front()
	var saved_cooldowns: Variant = data.get("failure_cooldowns", {})
	if saved_cooldowns is Dictionary:
		failure_cooldowns = saved_cooldowns.duplicate(true)
		# Monotonic tick values do not survive a process restart. Rebuild the
		# in-process deadline from the persisted wall-clock expiry, clamped to
		# the maximum supported cooldown; discard legacy tick-only deadlines.
		var restore_ticks := Time.get_ticks_msec()
		var restore_unix := Time.get_unix_time_from_system()
		for action_key in failure_cooldowns.keys():
			var raw_cooldown: Variant = failure_cooldowns[action_key]
			if not raw_cooldown is Dictionary:
				failure_cooldowns.erase(action_key)
				continue
			var cooldown: Dictionary = raw_cooldown
			if cooldown.has("until_unix_seconds"):
				var remaining := clampf(float(cooldown.get("until_unix_seconds", restore_unix)) - restore_unix, 0.0, 30.0)
				cooldown["until_ticks_msec"] = restore_ticks + int(remaining * 1000.0)
			else:
				cooldown["until_ticks_msec"] = restore_ticks
			failure_cooldowns[action_key] = cooldown
	while failure_cooldowns.size() > 16:
		failure_cooldowns.erase(failure_cooldowns.keys()[0])
	var saved_action_ids: Variant = data.get("learned_action_ids", {})
	if saved_action_ids is Dictionary:
		learned_action_ids = saved_action_ids.duplicate(true)
	while learned_action_ids.size() > MAX_LEARNED_ACTION_IDS:
		learned_action_ids.erase(learned_action_ids.keys()[0])
	var saved_knowledge: Variant = data.get("knowledge", {})
	if saved_knowledge is Dictionary:
		knowledge = saved_knowledge.duplicate(true)
	var saved_experiences: Variant = data.get("experiences", [])
	if saved_experiences is Array:
		experiences.clear()
		for item in saved_experiences:
			if item is Dictionary:
				experiences.append(item.duplicate(true))
	while experiences.size() > MAX_EXPERIENCES:
		experiences.pop_front()
	var saved_outcomes: Variant = data.get("action_outcomes", {})
	if saved_outcomes is Dictionary:
		action_outcomes = saved_outcomes.duplicate(true)
	var saved_decisions: Variant = data.get("decision_history", [])
	if saved_decisions is Array:
		decision_history.clear()
		for item in saved_decisions:
			if item is Dictionary:
				decision_history.append(item.duplicate(true))
	while decision_history.size() > 24:
		decision_history.pop_front()
	var saved_dialogue: Variant = data.get("dialogue_context", {})
	if saved_dialogue is Dictionary:
		dialogue_context = saved_dialogue.duplicate(true)
	var saved_working: Variant = data.get("working_memory", [])
	if saved_working is Array:
		working_memory.clear()
		for item in saved_working:
			if item is Dictionary:
				working_memory.append(item.duplicate(true))
	while working_memory.size() > MAX_WORKING_ITEMS:
		working_memory.pop_back()
	var saved_causal: Variant = data.get("causal_rules", {})
	if saved_causal is Dictionary:
		causal_rules = saved_causal.duplicate(true)
	var saved_plans: Variant = data.get("goal_plans", [])
	if saved_plans is Array:
		goal_plans.clear()
		for item in saved_plans:
			if item is Dictionary:
				goal_plans.append(item.duplicate(true))
	var saved_history: Variant = data.get("dialogue_history", [])
	if saved_history is Array:
		dialogue_history.clear()
		for item in saved_history:
			if item is Dictionary:
				dialogue_history.append(item.duplicate(true))
	while dialogue_history.size() > MAX_DIALOGUE_TURNS:
		dialogue_history.pop_front()
	var saved_vocabulary: Variant = data.get("vocabulary", {})
	if saved_vocabulary is Dictionary:
		vocabulary = saved_vocabulary.duplicate(true)
	var saved_reflection: Variant = data.get("last_reflection", {})
	if saved_reflection is Dictionary:
		last_reflection = saved_reflection.duplicate(true)
	attention_focus = str(data.get("attention_focus", ""))
	_trim_knowledge()

func _trim_knowledge() -> void:
	while knowledge.size() > MAX_KNOWLEDGE:
		knowledge.erase(knowledge.keys()[0])


func select_action(candidates: Array, context: Dictionary = {}) -> Dictionary:
	if candidates.is_empty():
		return {}
	var ranked: Array[Dictionary] = []
	for value in candidates:
		if ranked.size() >= MAX_DECISION_CANDIDATES:
			break
		if not value is Dictionary:
			continue
		var candidate: Dictionary = value.duplicate(true)
		var action := str(candidate.get("action", candidate.get("need", ""))).strip_edges()
		if action.is_empty():
			continue
		var totals: Dictionary = action_outcomes.get(action, {})
		var successes := float(totals.get("success", 0))
		var failures := float(totals.get("failure", 0))
		var attempts := successes + failures
		var reliability := (successes + 1.0) / (attempts + 2.0)
		var learned := clampf((reliability - 0.5) * minf(attempts, 6.0) * 2.0, -6.0, 6.0)
		var feasibility := clampf(float(candidate.get("feasibility", 1.0)), 0.0, 1.0)
		var urgency := clampf(float(candidate.get("urgency", 0.0)), 0.0, 25.0)
		var risk := clampf(float(candidate.get("risk", 0.0)), 0.0, 1.0)
		var novelty := clampf(float(candidate.get("novelty", 0.0)), 0.0, 1.0)
		var curiosity := clampf(float(context.get("curiosity", 0.5)), 0.0, 1.0)
		candidate["action"] = action
		candidate["reliability"] = reliability
		candidate["decision_score"] = float(candidate.get("score", 0.0)) + urgency + feasibility * 5.0 + learned + novelty * (2.0 + curiosity * 4.0) - risk * 8.0
		var cooldown_penalty := 0.0
		var cooldown: Dictionary = failure_cooldowns.get(action, {})
		var current_context := str(context.get("context_key", ""))
		if not current_context.is_empty() and str(cooldown.get("context_key", "")) == current_context and Time.get_ticks_msec() < int(cooldown.get("until_ticks_msec", 0)):
			cooldown_penalty = minf(12.0, float(int(cooldown.get("failures", 1))) * 4.0)
		candidate["cooldown_penalty"] = cooldown_penalty
		candidate["decision_score"] -= cooldown_penalty
		candidate["reason"] = "urgency %.1f; feasibility %.2f; learned reliability %.2f; risk %.2f; same-context cooldown %.1f" % [urgency, feasibility, reliability, risk, cooldown_penalty]
		ranked.append(candidate)
	if ranked.is_empty():
		return {}
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_score := float(a.get("decision_score", 0.0))
		var b_score := float(b.get("decision_score", 0.0))
		if not is_equal_approx(a_score, b_score):
			return a_score > b_score
		return str(a.get("action", "")) < str(b.get("action", ""))
	)
	var chosen: Dictionary = ranked[0].duplicate(true)
	var ranked_trace: Array[Dictionary] = []
	for candidate in ranked:
		ranked_trace.append({
			"action": str(candidate.get("action", "")),
			"decision_score": float(candidate.get("decision_score", 0.0)),
			"reliability": float(candidate.get("reliability", 0.5)),
			"cooldown_penalty": float(candidate.get("cooldown_penalty", 0.0)),
			"reason": str(candidate.get("reason", "")),
			"feasibility": float(candidate.get("feasibility", 1.0)),
			"risk": float(candidate.get("risk", 0.0)),
			"urgency": float(candidate.get("urgency", 0.0)),
			"novelty": float(candidate.get("novelty", 0.0))
		})
	chosen["ranked_candidates"] = ranked_trace
	decision_history.append({"action": chosen["action"], "score": chosen["decision_score"], "reason": chosen["reason"], "candidate_count": ranked.size(), "time_unix_seconds": Time.get_unix_time_from_system()})
	while decision_history.size() > 24:
		decision_history.pop_front()
	return chosen

func get_learning_summary(action: String = "") -> Dictionary:
	if not action.is_empty():
		var totals: Dictionary = action_outcomes.get(action, {})
		var successes := int(totals.get("success", 0))
		var failures := int(totals.get("failure", 0))
		return {"action": action, "successes": successes, "failures": failures, "attempts": successes + failures, "reliability": float(successes + 1) / float(successes + failures + 2)}
	return {"known_facts": knowledge.size(), "experiences": experiences.size(), "learned_actions": action_outcomes.size(), "recent_decisions": decision_history.size()}

# [build-gen22-apk] Package the advanced cognitive and grounded communication runtime.


## Gen25: relevance-ranked retrieval with explicit provenance.
## Returns evidence only; callers decide how to communicate it.
const MAX_RETRIEVAL_RESULTS := 6

func retrieve_relevant_evidence(query: String, limit: int = MAX_RETRIEVAL_RESULTS) -> Array[Dictionary]:
	var query_tokens := _retrieval_tokens(query)
	if query_tokens.is_empty():
		return []
	var ranked: Array[Dictionary] = []
	for fact_id in knowledge:
		var raw: Variant = knowledge[fact_id]
		if not raw is Dictionary:
			continue
		var record: Dictionary = raw
		var fact_searchable := str(fact_id) + " " + str(record.get("topic", "")) + " " + str(record.get("kind", "")) + " " + str(record.get("explanation", "")) + " " + str(record.get("name", ""))
		var fact_score := _retrieval_score(query_tokens, _retrieval_tokens(fact_searchable))
		if fact_score <= 0.0:
			continue
		ranked.append({
			"id": str(fact_id),
			"detail": fact_searchable.strip_edges().left(240),
			"source": str(record.get("source", "unknown")),
			"confidence": clampf(float(record.get("confidence", 0.0)), 0.0, 1.0),
			"status": str(record.get("status", "unknown")),
			"relevance": fact_score,
			"evidence_type": str(record.get("evidence_type", _evidence_type_for_source(str(record.get("source", "unknown")))))
		})
	for index in range(experiences.size()):
		var experience: Dictionary = experiences[index]
		var experience_searchable := str(experience.get("action", "")) + " " + str(experience.get("expected", "")) + " " + str(experience.get("actual", ""))
		var experience_score := _retrieval_score(query_tokens, _retrieval_tokens(experience_searchable))
		if experience_score <= 0.0:
			continue
		ranked.append({
			"id": "experience:%d" % index,
			"detail": experience_searchable.strip_edges().left(240),
			"source": "personal_experience",
			"confidence": 0.9 if str(experience.get("outcome", "")) == "success" else 0.65,
			"status": str(experience.get("outcome", "inconclusive")),
			"relevance": experience_score,
			"evidence_type": str(experience.get("evidence_type", "action_outcome"))
		})
	for item in working_memory:
		var memory_detail := str(item.get("id", "")) + " " + str(item.get("detail", ""))
		var memory_score := _retrieval_score(query_tokens, _retrieval_tokens(memory_detail))
		if memory_score <= 0.0:
			continue
		ranked.append({
			"id": "working:" + str(item.get("id", "")),
			"detail": memory_detail.strip_edges().left(240),
			"source": "working_memory",
			"confidence": clampf(float(item.get("importance", 0.5)), 0.0, 1.0),
			"status": "remembered",
			"relevance": memory_score,
			"evidence_type": "working_memory"
		})
	for turn_index in range(dialogue_history.size()):
		var turn: Dictionary = dialogue_history[turn_index]
		var dialogue_detail := str(turn.get("topic", "")) + " " + str(turn.get("user_text", "")) + " " + str(turn.get("response", ""))
		var dialogue_score := _retrieval_score(query_tokens, _retrieval_tokens(dialogue_detail))
		if dialogue_score <= 0.0:
			continue
		ranked.append({
			"id": "dialogue:%d" % turn_index,
			"detail": dialogue_detail.strip_edges().left(240),
			"source": "dialogue_memory",
			"confidence": 0.7,
			"status": "remembered",
			"relevance": dialogue_score,
			"evidence_type": "dialogue_memory"
		})
	for rule_key in causal_rules:
		var rule: Dictionary = causal_rules[rule_key]
		var causal_detail := str(rule.get("cause", "")) + " leads to " + str(rule.get("effect", ""))
		var causal_score := _retrieval_score(query_tokens, _retrieval_tokens(causal_detail))
		if causal_score <= 0.0:
			continue
		ranked.append({
			"id": "causal:" + str(rule_key),
			"detail": causal_detail.left(240),
			"source": "causal_learning",
			"confidence": clampf(float(rule.get("confidence", 0.0)), 0.0, 1.0),
			"status": "supported" if int(rule.get("contradictions", 0)) == 0 else "mixed_evidence",
			"relevance": causal_score,
			"evidence_type": "causal_relation",
			"support_count": int(rule.get("support", 0)),
			"contradiction_count": int(rule.get("contradictions", 0))
		})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_score := float(a.get("relevance", 0.0)) * (0.6 + float(a.get("confidence", 0.0)) * 0.4)
		var b_score := float(b.get("relevance", 0.0)) * (0.6 + float(b.get("confidence", 0.0)) * 0.4)
		if not is_equal_approx(a_score, b_score):
			return a_score > b_score
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	var result: Array[Dictionary] = []
	var bounded_limit := mini(maxi(limit, 0), MAX_RETRIEVAL_RESULTS)
	for index in range(mini(bounded_limit, ranked.size())):
		result.append(ranked[index].duplicate(true))
	return result

func _retrieval_tokens(value: String) -> Array[String]:
	var ignored := ["what", "when", "where", "which", "who", "why", "how", "does", "did", "have", "has", "the", "and", "for", "with", "about", "that", "this", "you", "your", "from", "into", "was", "were", "are", "is"]
	var tokens: Array[String] = []
	var clean := value.to_lower()
	for punctuation in [".", "?", "!", ",", ":", ";", "'", "\""]:
		clean = clean.replace(punctuation, " ")
	for token in clean.split(" ", false):
		if token.length() >= 3 and token not in ignored and token not in tokens:
			tokens.append(token)
	return tokens

func _retrieval_score(query_tokens: Array[String], evidence_tokens: Array[String]) -> float:
	if query_tokens.is_empty() or evidence_tokens.is_empty():
		return 0.0
	var overlap := 0
	for token in query_tokens:
		if token in evidence_tokens:
			overlap += 1
	if overlap == 0:
		return 0.0
	return float(overlap) / float(query_tokens.size()) * (0.7 + 0.3 * float(overlap) / float(evidence_tokens.size()))
