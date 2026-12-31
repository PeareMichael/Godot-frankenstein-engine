extends SceneTree
## Gen18 provider contract and deterministic offline fallback tests.

class FakeResident:
	extends Node
	var received := ""
	func receive_player_message(message: String) -> String:
		received = message
		return "Grounded reply: " + message

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var interface_script := load("res://scripts/frank_language_provider.gd")
	var fallback_script := load("res://scripts/frank_fallback_language_provider.gd")
	assert(interface_script != null and fallback_script != null, "Gen18 provider scripts must load")
	var provider: Object = fallback_script.new()
	var resident := FakeResident.new()
	root.add_child(resident)
	var result := {"request_id": -1, "response": "", "provider": ""}
	provider.connect("response_ready", func(request_id: int, response: String, provider_id: String) -> void:
		result["request_id"] = request_id
		result["response"] = response
		result["provider"] = provider_id
	)
	provider.call("generate_async", 41, "hello Frank", {"schema_version": 1}, resident)
	assert(str(result["response"]).is_empty(), "Fallback must not reply inline and block the chat caller")
	await process_frame
	assert(int(result["request_id"]) == 41, "Fallback must preserve request identity")
	assert(str(result["response"]).contains("hello Frank"), "Fallback must return Frank's deterministic response")
	assert(str(result["provider"]) == "gen17-deterministic-fallback", "Fallback must identify its provider")
	assert(resident.received == "hello Frank", "Fallback must route to the existing cognitive conversation handler")
	var cancelled := {"called": false}
	provider.connect("response_ready", func(_id: int, _response: String, _provider_id: String) -> void:
		cancelled["called"] = true
	)
	provider.call("generate_async", 42, "cancel me", {"schema_version": 1}, resident)
	provider.call("cancel", 42)
	await process_frame
	assert(not bool(cancelled["called"]), "Cancelled fallback requests must not emit a response")
	var errors := {"reason": ""}
	provider.connect("generation_failed", func(_id: int, reason: String) -> void:
		errors["reason"] = reason
	)
	provider.call("generate_async", 43, "bad context", {}, resident)
	await process_frame
	assert(not str(errors["reason"]).is_empty(), "Invalid provider context must fail explicitly")
	print("PASS: Gen 18 provider interface, deferred offline fallback, cancellation and error handling")
	quit()
