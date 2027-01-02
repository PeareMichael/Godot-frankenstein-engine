extends SceneTree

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
	assert(float(single_result.health) > 75.0, "Only the time after the critical threshold should apply critical health loss")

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

	print("PASS: Gen27 survival health threshold integration, time partition equivalence and negative and non-finite delta handling")
	quit()
