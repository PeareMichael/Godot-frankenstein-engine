extends SceneTree

class FakeLocalAIPlugin:
	extends RefCounted
	var supported := false
	func isInferenceSupported() -> bool:
		return supported

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var model_script = load("res://scripts/survival_capability_model.gd")
	assert(model_script != null, "Survival capability model must load")

	# Crossing a critical-needs threshold partway through a long frame must not
	# apply critical health loss to the earlier, non-critical portion of that frame.
	var single_step = model_script.new()
	single_step.health = 80.0
	var single_result: Dictionary = single_step.advance(60.0, 10.0, 100.0, 75.0, 0.0, false, false, false)

	var partitioned = model_script.new()
	partitioned.health = 80.0
	var hunger := 10.0
	var hydration := 100.0
	var stamina := 75.0
	for index in range(60):
		var result: Dictionary = partitioned.advance(1.0, hunger, hydration, stamina, 0.0, false, false, false)
		hunger = float(result.get("hunger", hunger))
		hydration = float(result.get("hydration", hydration))
		stamina = float(result.get("stamina", stamina))

	assert(is_equal_approx(float(single_result.health), partitioned.health), "Health progression must be invariant to 60s versus 60x1s time partitioning")
	assert(is_equal_approx(float(single_result.hunger), hunger), "Hunger progression must be partition invariant")
	assert(is_equal_approx(float(single_result.hydration), hydration), "Hydration progression must be partition invariant")
	var critical_crossing_time := 2.0 / 0.22
	var expected_health := 80.0 + 0.025 * critical_crossing_time - 0.08 * (60.0 - critical_crossing_time)
	assert(is_equal_approx(float(single_result.health), expected_health), "Critical health integration must match the exact reference duration on either side of the threshold")

	# A complete 300-second offline interval must match sixty bounded 5-second chunks.
	var catchup_whole = model_script.new()
	catchup_whole.health = 90.0
	var whole_catchup: Dictionary = catchup_whole.advance(300.0, 65.0, 75.0, 80.0, 0.0, false, false, false)
	var catchup_chunked = model_script.new()
	catchup_chunked.health = 90.0
	var catchup_hunger := 65.0
	var catchup_hydration := 75.0
	var catchup_stamina := 80.0
	for chunk_index in range(60):
		var chunk_result: Dictionary = catchup_chunked.advance(5.0, catchup_hunger, catchup_hydration, catchup_stamina, 0.0, false, false, false)
		catchup_hunger = float(chunk_result.get("hunger", catchup_hunger))
		catchup_hydration = float(chunk_result.get("hydration", catchup_hydration))
		catchup_stamina = float(chunk_result.get("stamina", catchup_stamina))
	assert(is_equal_approx(float(whole_catchup.health), catchup_chunked.health) and is_equal_approx(float(whole_catchup.hunger), catchup_hunger) and is_equal_approx(float(whole_catchup.hydration), catchup_hydration) and is_equal_approx(float(whole_catchup.stamina), catchup_stamina), "A 300-second catch-up must match sixty committed 5-second simulation chunks")

	# Restoring a saved RNG state must reproduce the exact subsequent decision stream.
	var source_rng := RandomNumberGenerator.new()
	source_rng.seed = 270027
	source_rng.randi()
	source_rng.randi()
	var saved_rng_state := source_rng.state
	var expected_next_rng := source_rng.randi()
	var restored_rng := RandomNumberGenerator.new()
	restored_rng.state = saved_rng_state
	assert(restored_rng.randi() == expected_next_rng, "Restored deterministic RNG state must produce the exact next decision value")

	# Reference-rate matrix: stationary, walking, carrying, resting and sleeping.
	var stationary = model_script.new()
	var stationary_result: Dictionary = stationary.advance(10.0, 80.0, 80.0, 80.0, 0.0, false, false, false)
	assert(is_equal_approx(float(stationary_result.hunger), 77.8) and is_equal_approx(float(stationary_result.hydration), 77.3) and is_equal_approx(float(stationary_result.stamina), 80.0), "Stationary survival must use the documented base hunger, hydration and stamina rates")

	var walking = model_script.new()
	var walking_result: Dictionary = walking.advance(10.0, 80.0, 80.0, 80.0, 1.9, false, false, false)
	assert(is_equal_approx(float(walking_result.hunger), 77.1) and is_equal_approx(float(walking_result.hydration), 76.0) and is_equal_approx(float(walking_result.stamina), 78.0), "Walking must apply activity-scaled need rates and walking stamina cost")

	var carrying = model_script.new()
	var carrying_result: Dictionary = carrying.advance(10.0, 80.0, 80.0, 80.0, 1.9, true, false, false)
	assert(is_equal_approx(float(carrying_result.hunger), 76.855) and is_equal_approx(float(carrying_result.hydration), 75.415) and is_equal_approx(float(carrying_result.stamina), 76.2), "Carrying must apply its additional need and stamina costs")

	var resting = model_script.new()
	var resting_result: Dictionary = resting.advance(10.0, 80.0, 80.0, 80.0, 0.0, false, true, false)
	assert(is_equal_approx(float(resting_result.hunger), 77.8) and is_equal_approx(float(resting_result.hydration), 77.3) and is_equal_approx(float(resting_result.stamina), 83.2), "Resting must recover stamina at the reference rate while needs continue")

	var sleeping = model_script.new()
	var sleeping_result: Dictionary = sleeping.advance(10.0, 80.0, 80.0, 80.0, 0.0, false, false, true)
	assert(is_equal_approx(float(sleeping_result.hunger), 77.8) and is_equal_approx(float(sleeping_result.hydration), 77.3) and is_equal_approx(float(sleeping_result.stamina), 80.0), "Sleeping must not add continuous stamina recovery; the resident applies its discrete wake recovery")

	# Starting already critical must apply the critical rate for the full interval.
	var already_critical = model_script.new()
	already_critical.health = 50.0
	var critical_result: Dictionary = already_critical.advance(10.0, 8.0, 80.0, 50.0, 0.0, false, false, false)
	assert(is_equal_approx(float(critical_result.health), 49.2), "An already-critical need must apply the critical rate for the full interval")

	# A negative delta must not reverse needs or health progression.
	var negative_delta = model_script.new()
	negative_delta.health = 50.0
	var negative_result: Dictionary = negative_delta.advance(-10.0, 40.0, 40.0, 40.0, 0.0, false, false, false)
	assert(is_equal_approx(float(negative_result.hunger), 40.0), "Negative elapsed time must not change hunger")
	assert(is_equal_approx(float(negative_result.hydration), 40.0), "Negative elapsed time must not change hydration")
	assert(is_equal_approx(float(negative_result.health), 50.0), "Negative elapsed time must not change health")

	# Non-finite elapsed values must be rejected as zero simulation time.
	for invalid_delta in [NAN, INF, -INF]:
		var invalid_model = model_script.new()
		invalid_model.health = 50.0
		var invalid_result: Dictionary = invalid_model.advance(invalid_delta, 40.0, 40.0, 40.0, 0.0, false, false, false)
		assert(is_equal_approx(float(invalid_result.hunger), 40.0), "Non-finite delta must not change hunger")
		assert(is_equal_approx(float(invalid_result.hydration), 40.0), "Non-finite delta must not change hydration")
		assert(is_equal_approx(float(invalid_result.health), 50.0), "Non-finite delta must not change health")

	# The published LiteRT-LM Android JNI is arm64-v8a only. On armeabi-v7a,
	# the local model provider must stay disabled so the deterministic reply path
	# remains active instead of trying to load a missing native library.
	var local_provider_script = load("res://scripts/frank_litert_language_provider.gd")
	var local_provider = local_provider_script.new()
	var unsupported_plugin := FakeLocalAIPlugin.new()
	unsupported_plugin.supported = false
	local_provider._plugin = unsupported_plugin
	assert(not bool(local_provider.is_available()), "Unsupported Android ABIs must use Frank's deterministic language fallback")
	unsupported_plugin.supported = true
	assert(bool(local_provider.is_available()), "The local model provider must remain available on arm64-v8a")

	print("PASS: Gen27 survival rate matrix, exact critical threshold integration, time partition equivalence, invalid deltas and ABI fallback handling")
	quit()
