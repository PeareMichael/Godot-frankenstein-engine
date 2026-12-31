extends SceneTree
## Focused Gen 16 capability-driven survival and material experiment tests.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var model_script = load("res://scripts/survival_capability_model.gd")
	assert(model_script != null, "Survival capability model must load")
	var model = model_script.new()
	var idle := model.advance(10.0, 100.0, 100.0, 100.0, 0.0, false, false, false)
	var walking := model.advance(10.0, 100.0, 100.0, 100.0, 1.9, false, false, false)
	var carrying := model.advance(10.0, 100.0, 100.0, 100.0, 1.9, true, false, false)
	assert(float(walking.hunger) < float(idle.hunger), "Movement must increase hunger expenditure")
	assert(float(walking.hydration) < float(idle.hydration), "Movement must increase hydration expenditure")
	assert(float(carrying.stamina) < float(walking.stamina), "Carrying must increase stamina expenditure")
	var resting := model.advance(10.0, 80.0, 80.0, 40.0, 0.0, false, true, false)
	assert(float(resting.stamina) > 40.0, "Resting must restore stamina")
	assert(model.condition_summary(20.0, 20.0, 20.0).contains("hungry"), "Frank must recognise hunger")
	assert(model.condition_summary(20.0, 20.0, 20.0).contains("thirsty"), "Frank must recognise thirst")
	assert(model.condition_summary(20.0, 20.0, 20.0).contains("tired"), "Frank must recognise fatigue")
	var saved: Dictionary = model.save_state()
	var restored = model_script.new()
	restored.restore_state(saved)
	assert(is_equal_approx(float(restored.health), float(model.health)), "Health state must round-trip")
	var experiment_script = load("res://scripts/material_experiment_system.gd")
	assert(experiment_script != null, "Material experiment system must load")
	print("PASS: Gen 16 survival capability model, condition awareness, persistence and material experiment foundations")
	quit()
