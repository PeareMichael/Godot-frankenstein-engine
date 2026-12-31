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
	return {"knowledge": knowledge.duplicate(true), "experiences": experiences.duplicate(true), "action_outcomes": action_outcomes.duplicate(true), "dialogue_context": dialogue_context.duplicate(true)}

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
	var saved_dialogue: Variant = data.get("dialogue_context", {})
	if saved_dialogue is Dictionary:
		dialogue_context = saved_dialogue.duplicate(true)
	_trim_knowledge()

func _trim_knowledge() -> void:
	while knowledge.size() > MAX_KNOWLEDGE:
		knowledge.erase(knowledge.keys()[0])
