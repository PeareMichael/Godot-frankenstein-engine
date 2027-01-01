extends RefCounted
## Lightweight, offline cognitive foundation for Frank.
## Soar-inspired working context and experience learning; graph-ready grounded knowledge.
const MAX_KNOWLEDGE := 64
const MAX_EXPERIENCES := 32
var knowledge: Dictionary = {}
var experiences: Array[Dictionary] = []
var action_outcomes: Dictionary = {}
var working_context: Dictionary = {}
var dialogue_context: Dictionary = {}
var decision_history: Array[Dictionary] = []

func observe_fact(fact_id: String, facts: Dictionary, source: String = "observed", confidence: float = 1.0) -> void:
	if fact_id.strip_edges().is_empty():
		return
	var previous: Dictionary = knowledge.get(fact_id, {})
	var record := facts.duplicate(true)
	record["id"] = fact_id
	record["source"] = source
	record["confidence"] = clampf(confidence, 0.0, 1.0)
	record["status"] = "known" if confidence >= 0.75 else "suspected"
	record["observed_at"] = Time.get_ticks_msec()
	record["revision"] = int(previous.get("revision", 0)) + 1
	knowledge[fact_id] = record
	_trim_knowledge()

func teach_fact(topic: String, explanation: String) -> bool:
	var key := topic.strip_edges().to_lower()
	var value := explanation.strip_edges()
	if key.is_empty() or value.is_empty():
		return false
	observe_fact("teaching:" + key, {"topic": key, "explanation": value.left(240)}, "taught", 0.95)
	return true

func get_fact(fact_id: String) -> Dictionary:
	var record: Dictionary = knowledge.get(fact_id, {})
	return record.duplicate(true)

func find_teaching(topic: String) -> String:
	var key := topic.strip_edges().to_lower()
	var record: Dictionary = knowledge.get("teaching:" + key, {})
	return str(record.get("explanation", ""))

func record_experience(action: String, expected: String, actual: String, outcome: String) -> void:
	if action.strip_edges().is_empty() or outcome not in ["success", "failure", "interrupted", "inconclusive"]:
		return
	var record := {"action": action, "expected": expected.left(160), "actual": actual.left(160), "outcome": outcome, "time": Time.get_ticks_msec()}
	experiences.append(record)
	while experiences.size() > MAX_EXPERIENCES:
		experiences.pop_front()
	var totals: Dictionary = action_outcomes.get(action, {"success": 0, "failure": 0, "interrupted": 0, "inconclusive": 0})
	totals[outcome] = int(totals.get(outcome, 0)) + 1
	action_outcomes[action] = totals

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

func answer_follow_up(message: String) -> String:
	var lower := message.strip_edges().to_lower()
	var normalized := lower.trim_suffix("?").trim_suffix("!").strip_edges()
	var follow_up := normalized in ["tell me more", "why", "explain that", "what about that", "what about it", "can you explain"] or normalized.begins_with("tell me more ")
	var topic := str(dialogue_context.get("topic", ""))
	if not follow_up or topic.is_empty():
		return ""
	return answer_knowledge_question(topic)

func save_state() -> Dictionary:
	return {"knowledge": knowledge.duplicate(true), "experiences": experiences.duplicate(true), "action_outcomes": action_outcomes.duplicate(true), "dialogue_context": dialogue_context.duplicate(true), "decision_history": decision_history.duplicate(true)}

func restore_state(data: Dictionary) -> void:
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
	_trim_knowledge()

func _trim_knowledge() -> void:
	while knowledge.size() > MAX_KNOWLEDGE:
		knowledge.erase(knowledge.keys()[0])


func select_action(candidates: Array, context: Dictionary = {}) -> Dictionary:
	if candidates.is_empty():
		return {}
	var ranked: Array[Dictionary] = []
	for value in candidates:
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
		candidate["reason"] = "urgency %.1f; feasibility %.2f; learned reliability %.2f; risk %.2f" % [urgency, feasibility, reliability, risk]
		ranked.append(candidate)
	if ranked.is_empty():
		return {}
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.get("decision_score", 0.0)) > float(b.get("decision_score", 0.0)))
	var chosen: Dictionary = ranked[0].duplicate(true)
	decision_history.append({"action": chosen["action"], "score": chosen["decision_score"], "reason": chosen["reason"], "candidate_count": ranked.size(), "time": Time.get_ticks_msec()})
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

# [build-gen21-apk] Include the validated Gen21 cognitive and avatar runtime in a fresh package.
