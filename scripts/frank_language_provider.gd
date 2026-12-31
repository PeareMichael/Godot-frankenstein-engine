extends RefCounted
## Replaceable provider contract. Implementations may return text only; they never mutate world state.
signal response_ready(request_id: int, response: String, provider_id: String)
signal generation_failed(request_id: int, reason: String)

func generate_async(_request_id: int, _message: String, _context: Dictionary, _resident: Node) -> void:
	generation_failed.emit(_request_id, "No language provider is configured.")

func cancel(_request_id: int) -> void:
	pass

func provider_id() -> String:
	return "provider-interface"
