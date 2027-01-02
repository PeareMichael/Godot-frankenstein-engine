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
	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.tmp", "user://gen26_world_snapshot.bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var resident := ProcessResident.new()
	root.add_child(resident)
	var manager := Node.new()
	manager.set_script(load("res://scripts/gen26_world_persistence.gd"))
	root.add_child(manager)
	manager.set_process(false)
	manager.call("attach_resident", resident)
	for _frame in range(120):
		if str(manager.get("last_diagnostic")) != "new_world":
			break
		await process_frame
	assert(str(manager.get("last_diagnostic")) != "new_world", "Writer must wait for deferred Gen26 initialization before committing test state")
	resident.hunger = 42.0
	resident.hydration = 61.0
	resident.energy = 73.0
	resident._memories = [{"event": "persisted across process exit"}]
	resident._world_facts = {"river": {"kind": "water"}}
	resident._learned_facts = {"shelter": "blocks rain"}
	assert(bool(manager.call("save_snapshot")), "Writer process must commit a valid Gen26 snapshot")
	print("PASS: Gen26 process-restart writer committed actor/world state")
	quit()
