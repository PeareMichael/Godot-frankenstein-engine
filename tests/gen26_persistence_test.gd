extends SceneTree
## Gen26 persistence contract: versioned snapshot, backup recovery and truthful activity.

class FakeResident extends Node3D:
	var stable_actor_id := "gen26_test_frank"
	var state := "explore"
	var survival_status := "alive"
	var hunger := 76.0
	var hydration := 71.0
	var energy := 84.0
	var health := 100.0
	var curiosity := 42.0
	var traits := {"curiosity": 0.7, "caution": 0.6}
	var player_name := "Tester"
	var _memories: Array[Dictionary] = [{"event": "test memory"}]
	var _world_facts: Dictionary = {"pond": {"kind": "water"}}
	var _learned_facts: Dictionary = {"water": "fresh"}
	var _knows_sleep_restores_stamina := true
	var _asked_player_name := true
	var _resources: Variant = null
	var _cognitive_core: Variant = null
	var _survival_model: Variant = null
	var _rng: Variant = null
	var _explore_target := Vector3(3.0, 0.0, 4.0)
	var _explore_clock := 2.0
	var _sleep_clock := 0.0
	var _eat_clock := 0.0
	var _survival_action_clock := 0.0
	var _passout_clock := 0.0
	var _passout_grace_clock := 0.0
	var target: Node3D = null
	func _save_memory() -> bool:
		return true

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for path in ["user://gen26_world_snapshot.cfg", "user://gen26_world_snapshot.tmp", "user://gen26_world_snapshot.bak"]:
		var absolute := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute)
	var manager_script = load("res://scripts/gen26_world_persistence.gd")
	assert(manager_script != null, "Gen26 persistence manager must load")
	var frank := FakeResident.new()
	root.add_child(frank)
	var manager := Node.new()
	manager.set_script(manager_script)
	root.add_child(manager)
	manager.call("attach_resident", frank)
	await process_frame
	assert(FileAccess.file_exists("user://gen26_world_snapshot.cfg"), "A new world must create a valid first snapshot")
	assert(manager.call("get_activity_label") == "Exploring", "Activity label must reflect Frank's actual action state")
	assert(not bool(manager.call("_is_valid_snapshot", {"actor_id": "incomplete"})), "Incomplete snapshots must fail schema validation")
	frank.hunger = 18.0
	frank.state = "idle"
	assert(bool(manager.call("save_snapshot")), "A valid snapshot must commit")
	frank.hunger = 1.0
	frank.state = "sleep"
	var restored: Dictionary = manager.call("_load_valid_snapshot")
	manager.call("_apply_snapshot", restored)
	assert(is_equal_approx(frank.hunger, 18.0), "Snapshot must restore Frank's survival needs")
	assert(frank.state == "idle", "Snapshot must restore the actual activity state")
	assert(frank._memories.size() == 1 and frank._world_facts.has("pond"), "Snapshot must retain episodic memory and observed world facts")
	assert(is_equal_approx(frank._explore_clock, 2.0), "Snapshot must retain active task timing")
	var primary := FileAccess.open("user://gen26_world_snapshot.cfg", FileAccess.WRITE)
	assert(primary != null, "Primary snapshot must be writable for corruption test")
	primary.store_string("deliberately truncated")
	primary.close()
	var backup_recovery: Dictionary = manager.call("_load_valid_snapshot")
	assert(not backup_recovery.is_empty(), "A corrupt primary must recover the previous valid backup")
	assert(is_equal_approx(float(backup_recovery.get("hunger", 0.0)), 76.0), "Backup recovery must return the last known-good snapshot")

	# Exhausting the per-launch catch-up budget must preserve the unaccounted
	# timestamp and keep the manager in a paused catch-up state until relaunch.
	manager.set("_last_accounted_unix", 1234.0)
	manager.set("_catch_up_target_unix", 2000.0)
	manager.set("_catch_up_seconds_this_launch", 300.0)
	manager.set("_catching_up", true)
	manager.set("_catch_up_paused_for_launch", false)
	manager.call("_advance_one_chunk")
	assert(bool(manager.get("_catching_up")), "Catch-up must remain active while offline debt remains")
	assert(bool(manager.get("_catch_up_paused_for_launch")), "Budget exhaustion must pause catch-up for this launch")
	assert(manager.call("get_activity_label") == "Catch-up paused — reopen to continue", "HUD must explain why catch-up is paused")
	assert(manager.call("save_snapshot"), "Paused catch-up state must remain safely saveable")
	assert(is_equal_approx(float(manager.get("_last_accounted_unix")), 1234.0), "Autosave must not discard remaining offline debt")

	print("PASS: Gen26 snapshot round-trip, activity mapping, task state, memory, backup recovery and catch-up debt preservation")
	quit()
