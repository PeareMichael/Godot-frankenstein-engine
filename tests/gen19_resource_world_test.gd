extends SceneTree
## Gen19 resource-only new-start regression checks.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	# CI runs several tests against the same Godot user:// directory. Remove
	# only the Gen19 save so this test exercises a genuinely fresh world,
	# not inventory/memory left by an earlier smoke test execution.
	var gen19_save_path := ProjectSettings.globalize_path("user://frankenstein_memory_gen19.cfg")
	if FileAccess.file_exists("user://frankenstein_memory_gen19.cfg"):
		var remove_error := DirAccess.remove_absolute(gen19_save_path)
		assert(remove_error == OK, "Gen19 test must clear stale test save before asserting a fresh start")
	var packed_scene: PackedScene = load("res://scenes/main.tscn")
	assert(packed_scene != null, "Main world scene must load")
	var world := packed_scene.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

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
