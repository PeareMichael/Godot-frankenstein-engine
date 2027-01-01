extends SceneTree
## Gen20 regression: Frank must discover a distant freshwater source and travel to it.

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var frank := CharacterBody3D.new()
	frank.name = "FrankUnderTest"
	frank.set_script(load("res://scripts/autonomous_resident.gd"))
	root.add_child(frank)

	var pond := StaticBody3D.new()
	pond.name = "InlandPondUnderTest"
	pond.set_script(load("res://scripts/survival_interactable.gd"))
	pond.set("stable_id", "gen20_test_pond")
	pond.set("interaction_kind", "pond_fishing")
	pond.position = Vector3(8.0, 0.0, 0.0)
	pond.add_to_group("inland_pond")
	pond.add_to_group("survival_interactables")
	root.add_child(pond)
	await process_frame

	var distant_observation: Dictionary = pond.call("get_observation", frank)
	assert(bool(distant_observation.get("available", false)), "A distant pond with available freshwater must be discoverable")
	assert(distant_observation.get("actions", []).has("collect_water"), "Freshwater collection must be advertised before Frank reaches the pond")
	assert(not bool(distant_observation.get("within_reach", true)), "The distant pond must not allow out-of-range collection")

	frank.call("_scan_world")
	frank.call("_move_to_resource_target", "inland_pond", "collect_water")
	assert(float(frank.velocity.x) > 0.0, "Frank must begin travelling toward a discovered distant pond")
	assert(str(frank.get("state")) == "seek_water", "Frank must remain in the water-seeking state while travelling")

	frank.global_position = pond.global_position
	assert(bool(pond.call("can_collect_fresh_water", frank)), "Freshwater must become collectable when Frank reaches the pond")
	assert(bool(pond.call("collect_fresh_water", frank)), "Frank must be able to collect freshwater at the pond")
	var inventory: Node = frank.get_node("ActorResources")
	assert(int(inventory.call("get_count", "water")) == 1, "Collected freshwater must enter Frank's inventory")

	print("PASS: Gen 20 distant freshwater discovery, approach, range enforcement and collection")
	frank.queue_free()
	pond.queue_free()
	await process_frame
	quit()
