extends "res://scripts/frank_language_provider.gd"
## Offline provider adapter. Defers deterministic Gen17 cognition without blocking the chat caller.
var _cancelled: Dictionary = {}

func generate_async(request_id: int, message: String, context: Dictionary, resident: Node) -> void:
	_cancelled.erase(request_id)
	call_deferred("_complete_generation", request_id, message, context.duplicate(true), weakref(resident))

func cancel(request_id: int) -> void:
	_cancelled[request_id] = true

func provider_id() -> String:
	return "gen17-deterministic-fallback"

func _complete_generation(request_id: int, message: String, context: Dictionary, resident_ref: WeakRef) -> void:
	if bool(_cancelled.get(request_id, false)):
		_cancelled.erase(request_id)
		return
	var resident: Object = resident_ref.get_ref()
	if resident == null or not is_instance_valid(resident):
		generation_failed.emit(request_id, "Frank is not available.")
		return
	if not resident.has_method("receive_player_message"):
		generation_failed.emit(request_id, "Frank's conversation handler is unavailable.")
		return
	# Context is deliberately read-only and supplied for parity with future model providers.
	if int(context.get("schema_version", 0)) != 1:
		generation_failed.emit(request_id, "The conversation context is invalid.")
		return
	var reply := str(resident.call("receive_player_message", message))
	if bool(_cancelled.get(request_id, false)):
		_cancelled.erase(request_id)
		return
	response_ready.emit(request_id, reply, provider_id())
