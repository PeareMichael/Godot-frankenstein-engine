extends SceneTree
## Gen19 resource-only new-start regression checks.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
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

	print("PASS: Gen 19 resource-only new world, distributed natural resources, retained harvestables and no starter equipment")
	quit()
