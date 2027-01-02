extends SceneTree
## Gen20 end-to-end regression for discovery and independent food, water and rest cycles.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# Isolate the first world, then verify its resource snapshot survives reload.
	# Gen26 owns an additional world snapshot; clear all related files so this
	# Gen20-only regression starts from a genuinely fresh Gen19 resource registry.
	for save_path in [
		"user://frankenstein_world_gen19.cfg",
		"user://frankenstein_memory_gen19.cfg",
		"user://gen26_world_snapshot.cfg",
		"user://gen26_world_snapshot.tmp",
		"user://gen26_world_snapshot.bak"
	]:
		if FileAccess.file_exists(save_path):
			assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path)) == OK, "Gen20 test must clear stale persistence before its fresh-world check")
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	assert(packed_scene != null, "The natural starting world must load")
	var world := packed_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	await process_frame
	# Resident creation follows native navigation-map readiness in production.
	# Synchronize on that dependency instead of racing it with a fixed frame count.
	for _frame in range(180):
		if world.get_node_or_null("FirstAutonomousResident") != null:
			break
		await physics_frame

	var frank := world.get_node_or_null("FirstAutonomousResident") as CharacterBody3D
	var pond := world.get_node_or_null("InlandPond") as StaticBody3D
	var fruit_tree := world.get_node_or_null("FruitTree") as StaticBody3D
	assert(frank != null and pond != null and fruit_tree != null, "Frank and natural food/water sources must exist")
	var inventory := frank.get_node("ActorResources")

	# The real pond is over 24m from Frank's spawn. It must still be discovered.
	var pond_distance := frank.global_position.distance_to(pond.global_position)
	assert(pond_distance > 24.0, "Regression fixture must remain beyond the old discovery limit")
	assert(pond_distance < 42.0, "Natural freshwater must remain within the island-wide discovery range")
	frank.call("_scan_world")
	var pond_fact: Dictionary = frank.get("_world_facts").get("inland_pond_fishing", {})
	assert(not pond_fact.is_empty() and bool(pond_fact.get("available", false)), "Frank must discover the distant natural freshwater source")
	frank.call("_move_to_resource_target", "inland_pond", "collect_water")
	assert(str(frank.get("state")) == "seek_water", "Frank must enter a water-seeking travel state")
	# NavigationAgent3D publishes its path during the resident's physics step;
	# submitting a new target intentionally returns zero velocity until that step.
	assert(bool(frank.get("_navigation_goal_active")), "The pond approach must submit a native navigation goal")
	for _frame in range(4):
		await physics_frame
		var horizontal_velocity := Vector3(frank.velocity.x, 0.0, frank.velocity.z)
		if horizontal_velocity.length_squared() > 0.001:
			break
	var direction := (pond.global_position - frank.global_position).normalized()
	var travel_velocity := Vector3(frank.velocity.x, 0.0, frank.velocity.z)
	assert(travel_velocity.dot(Vector3(direction.x, 0.0, direction.z)) > 0.0, "Frank must travel toward the discovered pond after native path publication")

	# Reaching the pond permits collection; carried water is then consumed to restore hydration.
	frank.global_position = pond.global_position
	frank.call("_move_to_resource_target", "inland_pond", "collect_water")
	assert(str(frank.get("state")) == "collect_water", "Frank must switch from travel to collection within reach")
	frank.call("_process", 0.1)
	assert(int(inventory.call("get_count", "water")) == 1, "Collected freshwater must enter Frank inventory")
	assert(int(pond.get("fresh_water_stock")) == 23, "Collecting water must deplete the natural freshwater source")
	assert(str(frank.get("state")) == "drink", "Frank must choose to drink carried water")
	frank.hydration = 20.0
	frank.call("_process", 1.1)
	assert(float(frank.hydration) > 20.0, "Drinking must restore hydration")
	assert(int(inventory.call("get_count", "water")) == 0, "Drinking must consume the carried water")

	# Food is independently discovered, gathered and eaten when hunger becomes urgent.
	frank.global_position = fruit_tree.global_position
	frank.hunger = 20.0
	frank.call("_scan_world")
	frank.call("_choose_goal")
	assert(str(frank.get("state")) == "seek_food", "Hunger must create an independent food-seeking goal")
	frank.call("_move_to_food")
	assert(str(frank.get("state")) == "collect_food", "Frank must approach a known edible natural source")
	var stock_before := int(fruit_tree.get("fruit_stock"))
	var world_state_manager := world.get_node("WorldStateManager")
	assert(bool(world_state_manager.call("save_interactable", fruit_tree)), "Initial fruit stock must be present in the legacy registry before transaction-failure simulation")
	world_state_manager.set("_registry_write_error_override", ERR_CANT_CREATE)
	frank.call("_collect_food_target")
	assert(int(fruit_tree.get("fruit_stock")) == stock_before - 1, "Gathering food must deplete the source")
	assert(int(inventory.call("get_count", "fruit")) == 1, "Gathered fruit must enter inventory")
	frank.call("_process", 0.9)
	assert(float(frank.hunger) > 20.0, "Eating must restore hunger")
	assert(int(inventory.call("get_count", "fruit")) == 0, "Eating must consume gathered fruit")

	# No starter bedroll is present: Frank can choose to sleep directly on natural ground.
	frank.energy = 10.0
	frank.set("_knows_sleep_restores_stamina", true)
	frank.call("_choose_goal")
	assert(str(frank.get("state")) == "seek_rest", "Low stamina must create an independent rest goal")
	assert(get_nodes_in_group("frank_rest_spot").is_empty(), "The fresh world must not need a prebuilt bedroll")
	frank.call("_move_to_resource_target", "frank_rest_spot", "sleep")
	assert(str(frank.get("state")) == "sleep", "Frank must be able to begin resting on natural ground")
	frank.call("_process", 2.1)
	assert(float(frank.energy) > 10.0, "Sleeping on natural ground must restore stamina")

	# Stop autonomous decisions before capturing the expected stocks. Otherwise
	# Frank can legitimately gather another fruit between the capture and the
	# reload assertion, making the persistence test compare different moments.
	frank.set_process(false)
	frank.set_physics_process(false)
	var saved_fruit_stock := int(fruit_tree.get("fruit_stock"))
	var saved_water_stock := int(pond.get("fresh_water_stock"))
	var persistence := get_nodes_in_group("gen26_world_persistence")[0]
	assert(bool(persistence.call("save_snapshot")), "The final actor/world checkpoint must be committed before teardown")
	# Simulate a second resource-state write while the shared Gen26 commit is
	# failing. The Gen19 mirror must not advance when its atomic source fails.
	persistence.set("_promotion_error_override", ERR_CANT_CREATE)
	assert(not bool(world_state_manager.call("save_interactable", fruit_tree)), "A failed Gen26 snapshot must prevent the Gen19 registry mirror from advancing")
	persistence.set("_promotion_error_override", OK)
	world_state_manager.set("_registry_write_error_override", OK)
	var world_registry_config := ConfigFile.new()
	assert(world_registry_config.load("user://frankenstein_world_gen19.cfg") == OK, "The previous Gen19 registry checkpoint must remain readable")
	var world_registry_states: Dictionary = world_registry_config.get_value("objects", "states", {})
	var fruit_registry_state: Dictionary = world_registry_states.get("interactable:fruit_tree_apple_01", {})
	assert(int(fruit_registry_state.get("fruit_stock", -1)) == stock_before, "A failed legacy mirror write must leave the previous registry value intact")
	var gen26_snapshot_config := ConfigFile.new()
	assert(gen26_snapshot_config.load("user://gen26_world_snapshot.cfg") == OK, "Resource collection must commit the shared Gen26 snapshot")
	var gen26_snapshot: Dictionary = gen26_snapshot_config.get_value("world", "resident", {})
	var snapshot_world_states: Dictionary = gen26_snapshot.get("world_objects", {})
	var snapshot_fruit_state: Dictionary = snapshot_world_states.get("interactable:fruit_tree_apple_01", {})
	assert(int(snapshot_fruit_state.get("fruit_stock", -1)) == saved_fruit_stock, "Gen26 must commit the new fruit stock and actor inventory before the legacy mirror")
	world.queue_free()
	await process_frame

	var reloaded_world := packed_scene.instantiate()
	root.add_child(reloaded_world)
	await process_frame
	await process_frame
	await process_frame
	# The authoritative Gen26 snapshot is applied only after the delayed
	# resident has been created and attach_resident() completes its deferred
	# restore. Wait for that explicit persistence lifecycle before inspecting
	# restored world-object state.
	var reloaded_resident: Node = null
	var reloaded_persistence: Node = null
	for _frame in range(180):
		reloaded_resident = reloaded_world.get_node_or_null("FirstAutonomousResident")
		var persistence_nodes := reloaded_world.get_tree().get_nodes_in_group("gen26_world_persistence")
		if not persistence_nodes.is_empty():
			reloaded_persistence = persistence_nodes[0]
		if reloaded_resident != null and reloaded_persistence != null and str(reloaded_persistence.get("last_diagnostic")) != "new_world":
			break
		await physics_frame
	assert(reloaded_resident != null, "The reloaded resident must be created after navigation readiness")
	assert(reloaded_persistence != null, "The reloaded Gen26 persistence manager must attach to the resident")
	assert(str(reloaded_persistence.get("last_diagnostic")) != "new_world", "The authoritative Gen26 snapshot restore must complete before world-state assertions")
	var reloaded_pond := reloaded_world.get_node("InlandPond")
	var reloaded_fruit_tree := reloaded_world.get_node("FruitTree")
	var reloaded_world_manager := reloaded_world.get_node("WorldStateManager")
	var reloaded_states: Dictionary = reloaded_world_manager.get("_object_states")
	var reloaded_fruit_state: Dictionary = reloaded_states.get("interactable:fruit_tree_apple_01", {})
	var fruit_after_reload := int(reloaded_fruit_tree.get("fruit_stock"))
	assert(int(reloaded_pond.get("fresh_water_stock")) == saved_water_stock, "Freshwater depletion must persist across world reload")
	assert(int(reloaded_fruit_state.get("fruit_stock", -1)) == saved_fruit_stock, "The reloaded world registry must retain fruit depletion")
	assert(fruit_after_reload == saved_fruit_stock, "Fruit depletion must restore automatically without a manual repair call")
	var reloaded_registry_config := ConfigFile.new()
	assert(reloaded_registry_config.load("user://frankenstein_world_gen19.cfg") == OK, "Schema-3 restore must repair the legacy world registry mirror")
	var reloaded_registry_states: Dictionary = reloaded_registry_config.get_value("objects", "states", {})
	assert(int(reloaded_registry_states.get("interactable:fruit_tree_apple_01", {}).get("fruit_stock", -1)) == saved_fruit_stock, "Snapshot-authoritative reload must repair a stale Gen19 registry mirror")

	var player: Node3D = get_nodes_in_group("player")[0] as Node3D
	player.global_position = reloaded_pond.global_position
	assert(str(reloaded_pond.call("get_interaction_prompt", player)) == "COLLECT FRESH WATER", "The shared player interaction must explain the freshwater action")
	assert(bool(reloaded_pond.call("interact", player)), "The player must collect freshwater through the shared interaction contract")
	assert(int(player.get_node("ActorResources").call("get_count", "water")) == 1, "Player-collected freshwater must enter player inventory")

	print("PASS: Gen 20 island-wide discovery, independent food/water/rest decisions, gathering, consumption, recovery and resource persistence")
	reloaded_world.queue_free()
	await process_frame
	quit()
