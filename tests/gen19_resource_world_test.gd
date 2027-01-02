extends SceneTree
## Gen19 resource-only new-start regression checks.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# CI runs several tests against the same Godot user:// directory.
	# Clear only the known test save files so this test exercises a genuinely
	# fresh world rather than player/Frank inventory or resource stock left by
	# an earlier persistence test in the same CI job.
	for save_path in [
		"user://frankenstein_memory_gen19.cfg",
		"user://gen26_world_snapshot.cfg",
		"user://gen26_world_snapshot.tmp",
		"user://gen26_world_snapshot.bak",
		"user://frankenstein_world_gen19.cfg"
	]:
		if FileAccess.file_exists(save_path):
			var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
			assert(remove_error == OK, "Gen19 test must clear stale test save before asserting a fresh start: " + save_path)
	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	assert(packed_scene != null, "Main world scene must load")
	var world := packed_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	# Production creates Frank only after the populated native navigation map
	# is queryable. Wait for that explicit startup dependency rather than
	# assuming a fixed number of rendered frames is sufficient.
	for _frame in range(180):
		if world.get_node_or_null("FirstAutonomousResident") != null:
			break
		await physics_frame

	assert(get_nodes_in_group("central_base_camp").is_empty(), "New worlds must not create a central camp")
	assert(get_nodes_in_group("frank_rest_spot").is_empty(), "New worlds must not create a prebuilt bedroll/rest spot")
	assert(get_nodes_in_group("camp_trail_segment").is_empty(), "New worlds must not create camp paths")
	assert(get_nodes_in_group("gen19_natural_resources").size() == 18, "New worlds must contain 18 distributed natural resource objects")
	assert(get_nodes_in_group("harvestable_tree").size() >= 2, "Natural harvestable trees must remain available")
	assert(get_nodes_in_group("food_source").size() >= 1, "Natural fruit source must remain available")

	var player := world.get_node_or_null("Player")
	if player == null:
		for candidate in world.get_children():
			if candidate.is_in_group("player"):
				player = candidate
				break
	assert(player != null, "Player must still spawn in the new world")
	var inventory := player.get_node_or_null("ActorResources")
	assert(inventory != null, "Player inventory system must remain available")
	assert(not bool(inventory.call("has_tool", "fishing_rod")), "New players must not receive a starter fishing rod")
	assert(not bool(inventory.call("has_tool", "sharpened_stick")), "New players must not receive a starter crafted tool")

	var resident := world.get_node_or_null("FirstAutonomousResident")
	assert(resident != null, "Frank must spawn in the fresh world")
	var frank_inventory := resident.get_node_or_null("ActorResources")
	assert(frank_inventory != null, "Frank's inventory system must remain available")
	for item_id in frank_inventory.call("get_inventory_snapshot").keys():
		assert(int(frank_inventory.call("get_count", str(item_id))) == 0, "Frank must begin with no carried supplies or tools")
	assert(str(resident.get("player_name")).is_empty(), "A fresh Gen19 start must not inherit a previous player's name")
	assert((resident.get("_learned_facts") as Dictionary).is_empty(), "A fresh Gen19 start must not inherit previously taught facts")
	assert((resident.get("_memories") as Array).size() == 1, "Frank must begin with only his first waking observation")

	print("PASS: Gen 19 resource-only new world, distributed natural resources, retained harvestables and no starter equipment")
	quit()
