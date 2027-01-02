extends SceneTree

const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/survival_interactable.gd")
const MATERIAL_EXPERIMENT_SCRIPT = preload("res://scripts/material_experiment_system.gd")

class FakePersistenceManager extends Node:
	var save_calls := 0
	var world_time := 0.0
	func get_world_time_seconds() -> float:
		return world_time
	func save_snapshot() -> bool:
		save_calls += 1
		return true

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var actor := Node3D.new()
	actor.name = "TestActor"
	var resources := Node.new()
	resources.name = "ActorResources"
	resources.set_script(RESOURCE_SCRIPT)
	actor.add_child(resources)
	root.add_child(actor)

	# Inventory preflight must reject unknown items, non-positive amounts and full stacks.
	assert(not resources.call("can_add", "unknown_item", 1), "Unknown inventory items must not be addable")
	assert(not resources.call("can_add", "fruit", 0), "Zero-sized inventory additions must be rejected")
	assert(bool(resources.call("add", "fruit", 99)), "A stack should accept its defined maximum")
	assert(bool(resources.call("add", "wood", 99)), "Wood stack should be filled for the harvest failure case")
	assert(not resources.call("can_add", "fruit", 1), "A full stack must report no remaining capacity")

	# Snapshot recovery must reject malformed numeric counts and cap valid overflows.
	resources.call("restore_inventory_snapshot", {
		"fruit": 1.5,
		"wood": -4,
		"water": NAN,
		"raw_fish": INF,
		"cooked_fish": 120
	})
	assert(int(resources.call("get_count", "fruit")) == 0, "Fractional inventory counts must be rejected")
	assert(int(resources.call("get_count", "wood")) == 0, "Negative inventory counts must be rejected")
	assert(int(resources.call("get_count", "water")) == 0, "NaN inventory counts must be rejected")
	assert(int(resources.call("get_count", "raw_fish")) == 0, "Infinite inventory counts must be rejected")
	assert(int(resources.call("get_count", "cooked_fish")) == 99, "Valid over-capacity snapshots must be safely capped")
	resources.call("restore_inventory_snapshot", {"fruit": 99, "wood": 99})

	# Cooking must not consume raw fish when the cooked-food stack is full.
	assert(bool(resources.call("add", "cooked_fish", 99)), "Fill cooked-food inventory before the cooking capacity test")
	assert(bool(resources.call("add", "raw_fish", 1)), "Raw fish should fit before the cooking capacity test")
	var campfire := StaticBody3D.new()
	campfire.set_script(INTERACTABLE_SCRIPT)
	campfire.set("interaction_kind", "campfire")
	root.add_child(campfire)
	assert(not bool(campfire.call("can_interact", actor)), "Cooking must be unavailable when cooked-food inventory is full")
	assert(not bool(campfire.call("interact", actor)), "Cooking must fail safely when cooked-food inventory is full")
	assert(int(resources.call("get_count", "raw_fish")) == 1, "Failed cooking must preserve its raw ingredient")
	resources.call("remove", "raw_fish", 1)

	# Cooking is a transaction: keep the raw ingredient in the authoritative
	# inventory until the cooked output can be committed. This also makes an
	# interrupted process/action a rollback rather than silent resource loss.
	var cook_actor := Node3D.new()
	var cook_resources := Node.new()
	cook_resources.name = "ActorResources"
	cook_resources.set_script(RESOURCE_SCRIPT)
	cook_actor.add_child(cook_resources)
	root.add_child(cook_actor)
	assert(bool(cook_resources.call("add", "raw_fish", 1)), "Cooking fixture must receive one raw fish")
	assert(bool(cook_resources.call("add", "cooked_fish", 98)), "Cooking fixture must have one output slot initially")
	var cooking_fire := StaticBody3D.new()
	cooking_fire.set_script(INTERACTABLE_SCRIPT)
	cooking_fire.set("interaction_kind", "campfire")
	root.add_child(cooking_fire)
	assert(bool(cooking_fire.call("interact", cook_actor)), "Cooking should begin when both ingredient and output capacity exist")
	assert(int(cook_resources.call("get_count", "raw_fish")) == 1, "Raw fish must remain owned until cooking commits")
	assert(bool(cook_resources.call("add", "cooked_fish", 1)), "Test should fill the output stack while cooking")
	await create_timer(3.2).timeout
	assert(bool(cooking_fire.get("is_cooking")), "Completed cooking must remain pending while output inventory is full")
	assert(int(cook_resources.call("get_count", "raw_fish")) == 1, "A full output stack must not consume the reserved raw ingredient")
	assert(bool(cook_resources.call("remove", "cooked_fish", 1)), "Free one output slot to resume cooking")
	await create_timer(1.2).timeout
	assert(not bool(cooking_fire.get("is_cooking")), "Cooking must complete after output capacity becomes available")
	assert(int(cook_resources.call("get_count", "raw_fish")) == 0 and int(cook_resources.call("get_count", "cooked_fish")) == 99, "Successful cooking must atomically exchange one raw fish for one cooked fish")
	cooking_fire.queue_free()
	await process_frame
	assert(bool(cook_resources.call("remove", "cooked_fish", 1)), "Free one output slot before the interrupted-cooking rollback case")

	var interrupted_fire := StaticBody3D.new()
	interrupted_fire.set_script(INTERACTABLE_SCRIPT)
	interrupted_fire.set("interaction_kind", "campfire")
	root.add_child(interrupted_fire)
	assert(bool(cook_resources.call("add", "raw_fish", 1)), "Interrupted-cooking fixture must receive another raw fish")
	assert(bool(interrupted_fire.call("interact", cook_actor)), "Second cooking transaction should begin")
	assert(int(cook_resources.call("get_count", "raw_fish")) == 1, "An in-progress cooking action must retain its ingredient")
	var interrupted_snapshot: Dictionary = cook_resources.call("get_inventory_snapshot")
	interrupted_fire.queue_free()
	await process_frame
	var reloaded_resources := Node.new()
	reloaded_resources.set_script(RESOURCE_SCRIPT)
	reloaded_resources.call("restore_inventory_snapshot", interrupted_snapshot)
	assert(int(reloaded_resources.call("get_count", "raw_fish")) == 1, "Restoring inventory after interrupted cooking must preserve the raw ingredient")
	interrupted_fire = null
	cook_resources.queue_free()
	cook_actor.queue_free()
	await process_frame

	# A failed harvest must not deplete the world object or consume its final hit.
	var tree := StaticBody3D.new()
	tree.set_script(INTERACTABLE_SCRIPT)
	tree.set("interaction_kind", "harvest_tree")
	tree.set("remaining_hits", 1)
	root.add_child(tree)
	assert(not bool(tree.call("can_interact", actor)), "A tree at its final hit must be unavailable when wood cannot fit")
	assert(not bool(tree.call("interact", actor)), "A failed final harvest must report failure")
	assert(int(tree.get("remaining_hits")) == 1 and not bool(tree.get("depleted")), "Failed harvest must preserve tree stock and state")

	# A failed fruit collection must not consume the fruit tree's finite stock.
	var fruit_persistence := FakePersistenceManager.new()
	fruit_persistence.add_to_group("gen26_world_persistence")
	root.add_child(fruit_persistence)
	var fruit_tree := StaticBody3D.new()
	fruit_tree.set_script(INTERACTABLE_SCRIPT)
	fruit_tree.set("interaction_kind", "fruit_tree")
	root.add_child(fruit_tree)
	assert(not bool(fruit_tree.call("can_interact", actor)), "Fruit collection must be unavailable when inventory is full")
	assert(not bool(fruit_tree.call("interact", actor)), "A failed fruit collection must report failure")
	assert(int(fruit_tree.get("fruit_stock")) == 5, "Failed fruit collection must preserve world stock")

	# Once capacity is available, collection succeeds and both sides of the transaction change once.
	resources.call("remove", "fruit", 1)
	assert(bool(fruit_tree.call("can_interact", actor)), "Fruit collection should become available after capacity is freed")
	fruit_tree.position = Vector3(10.0, 0.0, 0.0)
	assert(not bool(fruit_tree.call("interact", actor)), "Out-of-range fruit collection must fail")
	assert(int(fruit_tree.get("fruit_stock")) == 5, "Out-of-range collection must preserve world stock")
	fruit_tree.position = Vector3.ZERO
	# Gen31 fruit harvesting now requires the authoritative Gen26 simulation clock.
	var fruit_persistence := FakePersistenceManager.new()
	fruit_persistence.add_to_group("gen26_world_persistence")
	root.add_child(fruit_persistence)
	assert(bool(fruit_tree.call("interact", actor)), "Fruit collection should succeed when capacity and reach are valid")
	assert(int(fruit_tree.get("fruit_stock")) == 4, "Successful fruit collection must decrement world stock once")
	assert(int(resources.call("get_count", "fruit")) == 99, "Successful fruit collection must increment inventory once")

	# Material transformation must not occur unless the resulting tool can be committed to inventory.
	var experiment = MATERIAL_EXPERIMENT_SCRIPT.new()
	var stick := Node3D.new()
	stick.set_meta("material_kind", "wood")
	var stone := Node3D.new()
	stone.set_meta("material_kind", "stone")
	root.add_child(stick)
	root.add_child(stone)
	assert(bool(resources.call("add", "sharpened_stick", 1)), "Fill the non-stackable tool slot")
	var full_inventory_result: Dictionary = experiment.call("attempt_sharpen_stick", actor, stick, stone)
	assert(not bool(full_inventory_result.get("success", false)), "Material transformation must fail when output inventory is full")
	assert(not bool(stick.get_meta("transformed", false)), "Failed material transformation must not alter the source stick")
	resources.call("remove", "sharpened_stick", 1)
	var successful_experiment: Dictionary = experiment.call("attempt_sharpen_stick", actor, stick, stone)
	assert(bool(successful_experiment.get("success", false)), "Material transformation should succeed when output inventory is available")
	assert(bool(stick.get_meta("transformed", false)), "Successful material transformation must update the source material")
	assert(bool(resources.call("has", "sharpened_stick")), "Successful material transformation must create exactly one inventory tool")

	var actor_without_inventory := Node3D.new()
	root.add_child(actor_without_inventory)
	var unowned_stick := Node3D.new()
	unowned_stick.set_meta("material_kind", "wood")
	var unowned_stone := Node3D.new()
	unowned_stone.set_meta("material_kind", "stone")
	root.add_child(unowned_stick)
	root.add_child(unowned_stone)
	var missing_inventory_result: Dictionary = experiment.call("attempt_sharpen_stick", actor_without_inventory, unowned_stick, unowned_stone)
	assert(not bool(missing_inventory_result.get("success", false)), "Material transformation must require an actor inventory")
	assert(not bool(unowned_stick.get_meta("transformed", false)), "Missing inventory must not permit a world-only material transformation")

	# Fishing and pond harvesting must also fail without consuming world stock when inventory is full.
	assert(bool(resources.call("add", "fishing_rod", 1)), "Test actor should receive a fishing rod")
	assert(bool(resources.call("add", "raw_fish", 99)), "Raw fish stack should be filled")
	var fishing_spot := StaticBody3D.new()
	fishing_spot.set_script(INTERACTABLE_SCRIPT)
	fishing_spot.set("interaction_kind", "fishing_spot")
	root.add_child(fishing_spot)
	assert(not bool(fishing_spot.call("can_interact", actor)), "Fishing must be unavailable when raw-fish inventory is full")
	assert(not bool(fishing_spot.call("interact", actor)), "Failed fishing must report failure")
	assert(int(fishing_spot.get("available_at_msec")) == 0, "Failed fishing must not start its cooldown")

	fruit_persistence.set("save_calls", 0)
	var persistence := fruit_persistence
	assert(bool(resources.call("remove", "raw_fish", 1)), "Free one raw-fish slot before successful fishing")
	assert(bool(fishing_spot.call("interact", actor)), "Fishing should succeed when inventory capacity is available")
	assert(int(resources.call("get_count", "raw_fish")) == 99, "Successful fishing must add exactly one raw fish")
	assert(int(persistence.get("save_calls")) == 1, "Successful fishing must immediately persist the actor inventory")
	assert(int(fishing_spot.get("available_at_msec")) > 0, "Successful fishing must start its transient cooldown")

	var pond := StaticBody3D.new()
	pond.set_script(INTERACTABLE_SCRIPT)
	pond.set("interaction_kind", "pond_fishing")
	pond.set("fresh_water_stock", 0) # Isolate fish harvesting from the independent freshwater action.
	root.add_child(pond)
	assert(not bool(pond.call("can_interact", actor)), "Pond fishing must be unavailable when raw-fish inventory is full")
	assert(not bool(pond.call("interact", actor)), "Failed pond fishing must report failure")
	assert(int(pond.get("pond_fish_stock")) == 6, "Failed pond fishing must preserve fish stock")

	print("PASS: Gen27 inventory capacity and atomic harvest/collection transactions")
	quit()
