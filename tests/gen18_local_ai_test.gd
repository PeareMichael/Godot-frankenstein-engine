extends SceneTree
## Gen 18: bounded, provenance-labelled provider context must remain read-only.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var cognitive_script := load("res://scripts/frank_cognitive_core.gd")
	var context_script := load("res://scripts/frank_prompt_context.gd")
	assert(cognitive_script != null and context_script != null, "Gen18 cognitive/context scripts must load")
	var core: Object = cognitive_script.new()
	core.call("observe_fact", "observed_pond", {"kind": "freshwater", "available": true}, "observed", 0.9)
	core.call("teach_fact", "campfire_safety", "A campfire is hot.")
	core.call("record_experience", "collect_water", "find fresh water", "carried one water", "success")
	var before: Dictionary = core.call("save_state")
	var packet: Dictionary = context_script.call("build_context", core, {
		"hunger": 45.0,
		"hydration": 61.0,
		"stamina": 78.0,
		"survival_status": "alive",
		"current_activity": "exploring"
	})
	assert(int(packet.get("schema_version", 0)) == 1, "Provider context must be versioned")
	assert(packet.get("facts", []).size() == 2, "Observed and taught facts must be available to the provider")
	assert(packet.get("experiences", []).size() == 1, "Recent action outcomes must be available to the provider")
	var found_observed := false
	for fact in packet.get("facts", []):
		if str(fact.get("id", "")) == "observed_pond":
			found_observed = str(fact.get("source", "")) == "observed" and float(fact.get("confidence", 0.0)) >= 0.9
	assert(found_observed, "Every supplied fact must retain its evidence provenance and confidence")
	assert(packet.get("current_state", {}).get("survival_status", "") == "alive", "Only bounded current state should be included")
	assert(JSON.stringify(packet).length() <= int(context_script.get("MAX_CONTEXT_CHARS")), "Provider context must stay within its character budget")
	assert(core.call("save_state") == before, "Building provider context must not mutate Frank's persistent cognitive state")
	print("PASS: Gen 18 bounded grounded provider context, provenance and read-only cognitive state")
	quit(0)
