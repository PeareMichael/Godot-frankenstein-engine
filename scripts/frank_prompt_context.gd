extends RefCounted
## Builds a small, provenance-labelled context packet for optional local language providers.
## This class never changes Frank's knowledge, memory, needs, goals or world state.

const MAX_FACTS := 8
const MAX_EXPERIENCES := 4
const MAX_CONTEXT_CHARS := 1800

func build_context(cognitive_core: Object, resident_state: Dictionary, query: String = "") -> Dictionary:
	var facts: Array[Dictionary] = []
	var experiences: Array[Dictionary] = []
	var knowledge_value: Variant = cognitive_core.get("knowledge")
	if knowledge_value is Dictionary:
		var fact_ids: Array = knowledge_value.keys()
		fact_ids.sort()
		var start_index := maxi(0, fact_ids.size() - MAX_FACTS)
		for index in range(start_index, fact_ids.size()):
			var fact_id := str(fact_ids[index])
			var raw: Variant = knowledge_value[fact_id]
			if not raw is Dictionary:
				continue
			var record: Dictionary = raw
			var summary := {}
			for key in ["kind", "topic", "explanation", "name", "available", "evidence_type", "epistemic_state"]:
				if record.has(key):
					summary[key] = record[key]
			facts.append({
				"id": fact_id.left(64),
				"source": str(record.get("source", "unknown")).left(24),
				"confidence": clampf(float(record.get("confidence", 0.0)), 0.0, 1.0),
				"status": str(record.get("status", "unknown")).left(16),
				"summary": summary
			})
	var experience_value: Variant = cognitive_core.get("experiences")
	if experience_value is Array:
		var first_index := maxi(0, experience_value.size() - MAX_EXPERIENCES)
		for index in range(first_index, experience_value.size()):
			var raw: Variant = experience_value[index]
			if not raw is Dictionary:
				continue
			var record: Dictionary = raw
			experiences.append({
				"action": str(record.get("action", "")).left(48),
				"expected": str(record.get("expected", "")).left(100),
				"actual": str(record.get("actual", "")).left(100),
				"outcome": str(record.get("outcome", "inconclusive")).left(16)
			})
	var relevant_evidence: Array[Dictionary] = []
	if not query.strip_edges().is_empty() and cognitive_core.has_method("retrieve_relevant_evidence"):
		var retrieved: Array = cognitive_core.call("retrieve_relevant_evidence", query, 6)
		for item in retrieved:
			if item is Dictionary:
				relevant_evidence.append({
					"id": str(item.get("id", "")).left(64),
					"source": str(item.get("source", "unknown")).left(24),
					"confidence": clampf(float(item.get("confidence", 0.0)), 0.0, 1.0),
					"status": str(item.get("status", "unknown")).left(20),
					"evidence_type": str(item.get("evidence_type", "knowledge")).left(24),
					"detail": str(item.get("detail", "")).left(180)
				})
	var safe_state := {
		"hunger": clampf(float(resident_state.get("hunger", 0.0)), 0.0, 100.0),
		"hydration": clampf(float(resident_state.get("hydration", 0.0)), 0.0, 100.0),
		"stamina": clampf(float(resident_state.get("stamina", 0.0)), 0.0, 100.0),
		"survival_status": str(resident_state.get("survival_status", "unknown")).left(16),
		"current_activity": str(resident_state.get("current_activity", "unknown")).left(32)
	}
	var packet := {
		"schema_version": 1,
		"facts": facts,
		"experiences": experiences,
		"relevant_evidence": relevant_evidence,
		"current_state": safe_state,
		"grounding_rule": "Only claim facts supported by the supplied evidence. Treat missing information as unknown."
	}
	while JSON.stringify(packet).length() > MAX_CONTEXT_CHARS and not facts.is_empty():
		facts.pop_front()
		packet["facts"] = facts
	while JSON.stringify(packet).length() > MAX_CONTEXT_CHARS and not experiences.is_empty():
		experiences.pop_front()
		packet["experiences"] = experiences
	while JSON.stringify(packet).length() > MAX_CONTEXT_CHARS and not relevant_evidence.is_empty():
		relevant_evidence.pop_back()
		packet["relevant_evidence"] = relevant_evidence
	return packet
