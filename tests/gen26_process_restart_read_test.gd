extends SceneTree

class ProcessResident extends Node3D:
	var stable_actor_id := "gen26_process_restart_frank"
	var state := "explore"
	var survival_status := "alive"
	var hunger := 76.0
	var hydration := 71.0
	var energy := 84.0
	var health := 100.0
	var curiosity := 42.0
	var traits := {"curiosity": 0.7}
	var player_name := "Process Test"
	var is_thinking := false
	var _memories: Array[Dictionary] = []
	var _world_facts: Dictionary = {}
	var _learned_facts: Dictionary = {}
	var _knows_sleep_restores_stamina := true
	var _asked_player_name := true
	var _resources: Variant = null
	var _cognitive_core: Variant = null
	var _survival_model: Variant = null
	var _rng: Variant = null
	var _explore_target := Vector3(2.0, 0.0, 3.0)
	var _explore_clock := 0.0
	var _sleep_clock := 0.0
	var _eat_clock := 0.0
	var _survival_action_clock := 0.0
	var _passout_clock := 0.0
	var _passout_grace_clock := 0.0
	var target: Node3D = null
	var _travel_recovery_attempts := 0
	var _last_action_cancel_reason := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var resident := ProcessResident.new()
	root.add_child(resident)
	var manager := Node.new()
	manager.set_script(load("res://scripts/gen26_world_persistence.gd"))
	root.add_child(manager)
	manager.set_process(false)
	manager.set_process(false)
	manager.call("attach_resident", resident)
	for _frame in range(120):
		if str(manager.get("last_diagnostic")) != "new_world":
			break
		await process_frame
	assert(str(manager.get("last_diagnostic")) != "new_world", "Reader must wait for deferred Gen26 snapshot restoration before asserting persisted state")
	assert(is_equal_approx(resident.hunger, 42.0), "A fresh Godot process must restore Frank's hunger from the previous process")
	assert(is_equal_approx(resident.hydration, 61.0) and is_equal_approx(resident.energy, 73.0), "A fresh process must restore all survival needs")
	assert(resident._memories.size() == 1 and resident._world_facts.has("river") and resident._learned_facts.has("shelter"), "A fresh process must restore memory, world facts and learning")
	assert(resident.state == "explore", "A fresh process must restore the current activity state")
	print("PASS: Gen26 process-restart reader restored committed state across separate Godot processes")
	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.tmp", "user://gen26_world_snapshot.bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit()
