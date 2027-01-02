extends RefCounted
## Optional LiteRT-LM provider. Model output is text only and cannot mutate Frank's state.
signal response_ready(request_id: int, response: String, provider_id: String)
signal generation_failed(request_id: int, reason: String)

const PLUGIN_NAME := "FrankensteinLocalAI"
const MAX_RESPONSE_CHARS := 360

var _plugin: Object
var _pending_requests: Dictionary = {}

func _init() -> void:
	if Engine.has_singleton(PLUGIN_NAME):
		_plugin = Engine.get_singleton(PLUGIN_NAME)

func is_available() -> bool:
	return _plugin != null and _plugin.has_method("isInferenceSupported") and bool(_plugin.call("isInferenceSupported"))

func provider_id() -> String:
	return "litertlm-smollm2-135m-local"

func generate_async(request_id: int, message: String, context: Dictionary, resident: Node) -> void:
	if not is_available():
		generation_failed.emit(request_id, "Local LiteRT-LM Android plugin is not available.")
		return
	if resident == null or not is_instance_valid(resident):
		generation_failed.emit(request_id, "Frank is no longer available.")
		return
	_pending_requests[request_id] = true
	var tree: SceneTree = resident.get_tree()
	var setup_error := await _ensure_ready(tree)
	if not _pending_requests.has(request_id):
		return
	if not setup_error.is_empty():
		_pending_requests.erase(request_id)
		generation_failed.emit(request_id, setup_error)
		return

	var prompt := "PLAYER MESSAGE:\n%s\n\nGROUNDED WORLD AND MEMORY CONTEXT (JSON):\n%s\n\nReply naturally as Frank. Do not invent observations, memories, actions, possessions or world changes. If the evidence is missing, say you do not know yet." % [message.left(240), JSON.stringify(context)]
	_plugin.call("sendPrompt", prompt)
	while str(_plugin.call("getRuntimeStatus")) in ["queued", "generating"]:
		if not _pending_requests.has(request_id):
			_plugin.call("cancelGeneration")
			return
		await tree.process_frame
	if not _pending_requests.has(request_id):
		return

	var runtime_status := str(_plugin.call("getRuntimeStatus"))
	if runtime_status == "ready":
		var response := str(_plugin.call("getLastResponse")).strip_edges().left(MAX_RESPONSE_CHARS)
		_pending_requests.erase(request_id)
		if response.is_empty():
			generation_failed.emit(request_id, "LiteRT-LM returned an empty response.")
		else:
			response_ready.emit(request_id, response, provider_id())
	else:
		var reason := str(_plugin.call("getLastError"))
		_pending_requests.erase(request_id)
		generation_failed.emit(request_id, reason if not reason.is_empty() else "LiteRT-LM inference failed.")

func cancel(request_id: int) -> void:
	_pending_requests.erase(request_id)
	if is_available():
		_plugin.call("cancelGeneration")

func _ensure_ready(tree: SceneTree) -> String:
	var model_status := str(_plugin.call("getModelStatus"))
	if model_status == "not_started" or model_status == "error":
		_plugin.call("prepareBundledModel")
		model_status = str(_plugin.call("getModelStatus"))
	while model_status == "preparing":
		await tree.process_frame
		model_status = str(_plugin.call("getModelStatus"))
	if model_status != "ready":
		var model_error := str(_plugin.call("getLastError"))
		return model_error if not model_error.is_empty() else "Bundled local model could not be prepared."

	var runtime_status := str(_plugin.call("getRuntimeStatus"))
	if runtime_status in ["not_initialized", "closed", "error"]:
		_plugin.call("initializeLocalModel")
		runtime_status = str(_plugin.call("getRuntimeStatus"))
	while runtime_status == "initializing":
		await tree.process_frame
		runtime_status = str(_plugin.call("getRuntimeStatus"))
	while runtime_status in ["queued", "generating"]:
		await tree.process_frame
		runtime_status = str(_plugin.call("getRuntimeStatus"))
	if runtime_status != "ready":
		var runtime_error := str(_plugin.call("getLastError"))
		return runtime_error if not runtime_error.is_empty() else "Local LiteRT-LM runtime is not ready."
	return ""
