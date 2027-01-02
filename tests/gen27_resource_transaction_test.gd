extends SceneTree

const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/survival_interactable.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var actor := Node.new()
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
	assert(bool(resources.call("add", "raw_fish", 1)), "Raw fish should fit before the cooking capacity test")
	var campfire := StaticBody3D.new()
	campfire.set_script(INTERACTABLE_SCRIPT)
	campfire.set("interaction_kind", "campfire")
	root.add_child(campfire)
	assert(not bool(campfire.call("can_interact", actor)), "Cooking must be unavailable when cooked-food inventory is full")
	assert(not bool(campfire.call("interact", actor)), "Cooking must fail safely when cooked-food inventory is full")
	assert(int(resources.call("get_count", "raw_fish")) == 1, "Failed cooking must preserve its raw ingredient")
	resources.call("remove", "raw_fish", 1)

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
	assert(bool(fruit_tree.call("interact", actor)), "Fruit collection should succeed when capacity and reach are valid")
	assert(int(fruit_tree.get("fruit_stock")) == 4, "Successful fruit collection must decrement world stock once")
	assert(int(resources.call("get_count", "fruit")) == 99, "Successful fruit collection must increment inventory once")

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

	var pond := StaticBody3D.new()
	pond.set_script(INTERACTABLE_SCRIPT)
	pond.set("interaction_kind", "pond_fishing")
	root.add_child(pond)
	assert(not bool(pond.call("can_interact", actor)), "Pond fishing must be unavailable when raw-fish inventory is full")
	assert(not bool(pond.call("interact", actor)), "Failed pond fishing must report failure")
	assert(int(pond.get("pond_fish_stock")) == 6, "Failed pond fishing must preserve fish stock")

	print("PASS: Gen27 inventory capacity and atomic harvest/collection transactions")
	quit()
