extends RefCounted
## Deterministic, offline language-understanding front end.
## Produces a compact interpretation; it does not invent facts or execute actions.

const STOP_WORDS := [
	"a", "an", "the", "is", "are", "was", "were", "do", "does", "did",
	"i", "you", "he", "she", "it", "we", "they", "me", "my", "your",
	"what", "which", "who", "when", "where", "why", "how", "can", "could",
	"would", "should", "please", "about", "tell", "explain", "know",
	"and", "or", "but", "to", "of", "in", "on", "for", "with", "that",
	"this", "these", "those", "have", "has", "had", "been", "be"
]
const FOLLOW_UPS := [
	"why", "how", "why is that", "how so", "tell me more", "explain that",
	"what about it", "what about that", "can you explain", "go on",
	"what happened next", "and then"
]

func normalize(text: String) -> String:
	var value := text.to_lower().strip_edges()
	for punctuation in [".", "?", "!", ",", ";", ":", "'", "\"", "(", ")", "[", "]"]:
		value = value.replace(punctuation, " ")
	while value.contains("  "):
		value = value.replace("  ", " ")
	return value.strip_edges()

func tokenize(text: String) -> Array[String]:
	var result: Array[String] = []
	for token in normalize(text).split(" ", false):
		if token.length() > 1 and token not in STOP_WORDS and token not in result:
			result.append(token)
	return result

func interpret(message: String, previous_topic: String = "") -> Dictionary:
	var normalized := normalize(message)
	var tokens := tokenize(message)
	var intent := "statement"
	if normalized.begins_with("why "):
		intent = "causal_explanation"
	elif normalized.begins_with("how ") or normalized.begins_with("how do ") or normalized.begins_with("how can "):
		intent = "procedural_explanation"
	elif normalized.begins_with("who ") or normalized.begins_with("what ") or normalized.begins_with("which ") or normalized.begins_with("where ") or normalized.begins_with("when ") or normalized.begins_with("tell me about ") or normalized.begins_with("what about "):
		intent = "information_question"
	elif normalized.begins_with("can you ") or normalized.begins_with("could you "):
		intent = "request"
	elif normalized in ["hello", "hi", "hey", "good morning", "good evening"]:
		intent = "greeting"
	var is_follow_up := normalized in FOLLOW_UPS or normalized.begins_with("tell me more ")
	var parts := _extract_question_parts(normalized)
	var topic := _extract_topic(normalized) if intent != "statement" else ""
	if parts.size() > 1:
		topic = _extract_topic(parts.back())
	if is_follow_up and not previous_topic.strip_edges().is_empty():
		topic = previous_topic.strip_edges().to_lower()
	return {
		"normalized": normalized,
		"tokens": tokens,
		"intent": intent,
		"topic": topic,
		"is_follow_up": is_follow_up,
		"has_topic": not topic.is_empty(),
		"parts": parts
	}

func _extract_topic(normalized: String) -> String:
	for prefix in [
		"what do you know about ", "what did you learn about ",
		"what have you learned about ", "tell me about ", "explain ",
		"what is ", "what are ", "who is ", "where is ", "how does ",
		"how do ", "why does ", "why do ", "why is ", "why are ",
		"how did ", "why did "
	]:
		if normalized.begins_with(prefix):
			return normalized.trim_prefix(prefix).strip_edges()
	var about_index := normalized.find(" about ")
	if about_index >= 0:
		return normalized.substr(about_index + 7).strip_edges()
	var words := tokenize(normalized)
	return " ".join(PackedStringArray(words)).strip_edges()


func _extract_question_parts(normalized: String) -> Array[String]:
	for conjunction in [" and ", "; "]:
		var split_at := normalized.find(conjunction)
		if split_at < 1:
			continue
		var left := normalized.substr(0, split_at).strip_edges()
		var right := normalized.substr(split_at + conjunction.length()).strip_edges()
		if _looks_like_question_start(right):
			return [left, right]
	return [normalized]

func _looks_like_question_start(value: String) -> bool:
	for prefix in ["what ", "why ", "how ", "where ", "when ", "who ", "which ", "can you ", "could you ", "tell me ", "explain "]:
		if value.begins_with(prefix):
			return true
	return false
