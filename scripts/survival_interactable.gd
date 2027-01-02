extends StaticBody3D
## Shared actor-oriented interaction contract for player and autonomous agents.

const FRUIT_TREE_DEFINITION = preload("res://data/gen31/fruit_tree_lifecycle.tres")

@export var stable_id: String = "world_object"
@export_enum("fishing_spot", "harvest_tree", "campfire", "fruit_tree", "pond_fishing") var interaction_kind: String = "fishing_spot"
var remaining_hits: int = 3
var available_at_msec: int = 0
var is_cooking := false
var depleted := false
var cooking_timer: Timer
var cooking_actor: WeakRef
var fruit_stock := 5
var fruit_next_regrow_time := 0.0
var pond_fish_stock := 6
var fresh_water_stock := 24

func _ready() -> void:
	# The main scene constructs its manager and world interactables dynamically
	# during _ready(). Defer restoration until the complete scene tree is ready
	# so the manager's group membership and loaded registry are authoritative.
	call_deferred("_restore_persistent_state")

func _restore_persistent_state() -> void:
	var world_state_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_state_manager != null and world_state_manager.has_method("restore_interactable"):
		world_state_manager.call("restore_interactable", self)
	_sync_stock_visuals()
	if interaction_kind == "fruit_tree":
		var coordinator := get_tree().get_first_node_in_group("gen31_environment_lifecycle")
		if coordinator != null and coordinator.has_method("register_interactable"):
			coordinator.call("register_interactable", self)

func advance_fruit_lifecycle(world_time_seconds: float, maximum_stock: int, interval_seconds: float) -> bool:
	if interaction_kind != "fruit_tree" or maximum_stock <= 0 or not is_finite(interval_seconds) or interval_seconds <= 0.0:
		return false
	if not is_finite(world_time_seconds) or world_time_seconds < 0.0:
		return false
	if fruit_stock >= maximum_stock:
		if fruit_next_regrow_time > 0.0:
			var previous_due := fruit_next_regrow_time
			fruit_next_regrow_time = 0.0
			if not _save_resource_state():
				fruit_next_regrow_time = previous_due
				return false
		return false
	if fruit_next_regrow_time <= 0.0 or world_time_seconds < fruit_next_regrow_time:
		return false
	var previous_stock := fruit_stock
	var previous_due := fruit_next_regrow_time
	var processed := 0
	while fruit_stock < maximum_stock and world_time_seconds >= fruit_next_regrow_time and processed < maximum_stock:
		fruit_stock += 1
		fruit_next_regrow_time += interval_seconds
		processed += 1
	if fruit_stock >= maximum_stock:
		fruit_next_regrow_time = 0.0
	if not _save_resource_state():
		fruit_stock = previous_stock
		fruit_next_regrow_time = previous_due
		_sync_stock_visuals()
		return false
	_sync_stock_visuals()
	return processed > 0


func _resources_for(actor: Node) -> Node:
	return actor.get_node_or_null("ActorResources") if actor != null else null

func can_interact(actor: Node) -> bool:
	var resources := _resources_for(actor)
	if resources == null:
		return false
	match interaction_kind:
		"fishing_spot":
			return Time.get_ticks_msec() >= available_at_msec and bool(resources.call("has_tool", "fishing_rod")) and bool(resources.call("can_add", "raw_fish", 1))
		"pond_fishing":
			return pond_fish_stock > 0 and bool(resources.call("has_tool", "fishing_rod")) and bool(resources.call("can_add", "raw_fish", 1))
		"fruit_tree":
			return fruit_stock > 0 and bool(resources.call("can_add", "fruit", 1))
		"harvest_tree":
			return not depleted and (remaining_hits > 1 or bool(resources.call("can_add", "wood", 2)))
		"campfire":
			return not is_cooking and bool(resources.call("has", "raw_fish")) and bool(resources.call("can_add", "cooked_fish", 1))
	return false

func get_interaction_prompt(actor: Node) -> String:
	var resources := _resources_for(actor)
	if interaction_kind == "pond_fishing" and fresh_water_stock > 0 and resources != null and int(resources.call("get_count", "water")) < 99:
		return "COLLECT FRESH WATER"
	if interaction_kind in ["fishing_spot", "pond_fishing"] and resources != null and not bool(resources.call("has_tool", "fishing_rod")):
		return "NEED FISHING ROD"
	if not can_interact(actor):
		match interaction_kind:
			"campfire": return "COOKING..." if is_cooking else "NEED RAW FISH"
			"fishing_spot": return "FISHING..." if Time.get_ticks_msec() < available_at_msec else "UNAVAILABLE"
			"pond_fishing": return "POND EMPTY" if pond_fish_stock <= 0 else "FRESH WATER DEPLETED"
			"fruit_tree": return "NO RIPE FRUIT"
			"harvest_tree": return "DEPLETED" if depleted else "Unavailable"
		return "Unavailable"
	match interaction_kind:
		"fishing_spot": return "FISH"
		"pond_fishing": return "FISH POND"
		"fruit_tree": return "COLLECT FRUIT"
		"harvest_tree": return "CHOP"
		"campfire": return "COOK FISH"
	return "INTERACT"

func get_observation(actor: Node) -> Dictionary:
	var resources := _resources_for(actor)
	var available := can_interact(actor)
	var actions: Array[String] = []
	if available:
		actions.append("interact")
	# Freshwater is an independently gatherable natural resource. Discovery is
	# advertised at range; reach and finite stock are enforced on collection.
	var water_available := interaction_kind == "pond_fishing" and fresh_water_stock > 0 and resources != null and int(resources.call("get_count", "water")) < 99
	if water_available:
		available = true
		actions.append("collect_water")
	return {
		"id": stable_id,
		"kind": interaction_kind,
		"available": available,
		"actions": actions,
		"within_reach": can_collect_fresh_water(actor),
		"remaining_hits": remaining_hits if interaction_kind == "harvest_tree" else 0,
		"fruit_stock": fruit_stock if interaction_kind == "fruit_tree" else 0,
		"fish_stock": pond_fish_stock if interaction_kind == "pond_fishing" else 0,
		"water_stock": fresh_water_stock if interaction_kind == "pond_fishing" else 0,
		"is_cooking": is_cooking,
		"resources": resources.get("counts").duplicate(true) if resources != null else {}
	}

func can_collect_fresh_water(actor: Node) -> bool:
	if interaction_kind != "pond_fishing" or fresh_water_stock <= 0 or actor == null or not actor is Node3D:
		return false
	var resources := _resources_for(actor)
	if resources == null or not resources.has_method("add"):
		return false
	if (actor as Node3D).global_position.distance_to(global_position) > 2.1:
		return false
	return int(resources.call("get_count", "water")) < 99

func collect_fresh_water(actor: Node) -> bool:
	if not can_collect_fresh_water(actor):
		return false
	var resources := _resources_for(actor)
	if not bool(resources.call("add", "water", 1)):
		return false
	fresh_water_stock -= 1
	_save_resource_state()
	return true

func interact(actor: Node) -> bool:
	if not actor is Node3D:
		return false
	var reach := 3.7 if actor.is_in_group("player") else 2.1
	if (actor as Node3D).global_position.distance_to(global_position) > reach:
		return false
	if interaction_kind == "pond_fishing" and not can_interact(actor) and can_collect_fresh_water(actor):
		return collect_fresh_water(actor)
	if not can_interact(actor):
		return false
	var resources := _resources_for(actor)
	match interaction_kind:
		"fishing_spot":
			if not bool(resources.call("add", "raw_fish", 1)):
				return false
			available_at_msec = Time.get_ticks_msec() + 4500
			# The cooldown is transient, but the successfully collected fish is
			# authoritative inventory and must survive an immediate process exit.
			_save_actor_inventory_snapshot()
			return true
		"pond_fishing":
			if not bool(resources.call("add", "raw_fish", 1)):
				return false
			pond_fish_stock -= 1
			_hide_one_stock_visual("VisiblePondFish_")
			_save_resource_state()
			return true
		"fruit_tree":
			if not bool(resources.call("add", "fruit", 1)):
				return false
			var inventory_before: Dictionary = resources.call("get_inventory_snapshot")
			# Capture before mutation so failed persistence can restore both sides.
			inventory_before["fruit"] = int(inventory_before.get("fruit", 0)) - 1
			var previous_stock := fruit_stock
			var previous_due := fruit_next_regrow_time
			fruit_stock -= 1
			if fruit_next_regrow_time <= 0.0:
				var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
				if persistence == null or not persistence.has_method("get_world_time_seconds"):
					fruit_stock = previous_stock
					resources.call("restore_inventory_snapshot", inventory_before)
					return false
				fruit_next_regrow_time = float(persistence.call("get_world_time_seconds")) + float(FRUIT_TREE_DEFINITION.get("regrowth_interval_seconds"))
			if not _save_resource_state():
				fruit_stock = previous_stock
				fruit_next_regrow_time = previous_due
				resources.call("restore_inventory_snapshot", inventory_before)
				_sync_stock_visuals()
				return false
			_hide_one_stock_visual("VisibleFruit_")
			return true
		"harvest_tree":
			if remaining_hits <= 1:
				if not bool(resources.call("add", "wood", 2)):
					return false
				remaining_hits = 0
				depleted = true
				for child in get_children():
					if child is MeshInstance3D:
						child.visible = false
				_save_resource_state()
			else:
				remaining_hits -= 1
				_save_resource_state()
			return true
		"campfire":
			# Keep the ingredient in inventory until the output can be committed.
			# If the process exits mid-cook, the unfinished action is rolled back
			# naturally instead of losing a raw fish that was removed too early.
			if not bool(resources.call("has", "raw_fish", 1)):
				return false
			is_cooking = true
			cooking_actor = weakref(actor)
			if cooking_timer == null:
				cooking_timer = Timer.new()
				cooking_timer.one_shot = true
				add_child(cooking_timer)
				cooking_timer.timeout.connect(_finish_cooking)
			cooking_timer.start(3.0)
			return true
	return false

func _finish_cooking() -> void:
	var actor: Node = null
	if cooking_actor != null:
		actor = cooking_actor.get_ref() as Node
	if is_instance_valid(actor):
		var resources: Node = actor.get_node_or_null("ActorResources")
		if resources != null:
			# The raw ingredient remains owned by the actor until this commit point.
			# A full output stack pauses cooking without consuming or losing it.
			if not bool(resources.call("has", "raw_fish", 1)):
				is_cooking = false
				cooking_actor = null
				return
			if not bool(resources.call("can_add", "cooked_fish", 1)):
				if cooking_timer != null:
					cooking_timer.start(1.0)
				return
			if not bool(resources.call("remove", "raw_fish", 1)):
				is_cooking = false
				cooking_actor = null
				return
			if bool(resources.call("add", "cooked_fish", 1)):
				_save_actor_inventory_snapshot()
				is_cooking = false
				cooking_actor = null
				return
			# Defensive rollback if the output add unexpectedly fails after preflight.
			resources.call("add", "raw_fish", 1)
			if cooking_timer != null:
				cooking_timer.start(1.0)
			return
	is_cooking = false
	cooking_actor = null

func _hide_one_stock_visual(prefix: String) -> void:
	for child in get_children():
		if child is MeshInstance3D and child.name.begins_with(prefix) and child.visible:
			child.visible = false
			return

func _show_one_stock_visual(prefix: String) -> void:
	for child in get_children():
		if child is MeshInstance3D and child.name.begins_with(prefix) and not child.visible:
			child.visible = true
			return

func _sync_stock_visuals() -> void:
	var fruit_index := 0
	var fish_index := 0
	for child in get_children():
		if not child is MeshInstance3D:
			continue
		if child.name.begins_with("VisibleFruit_"):
			child.visible = fruit_index < fruit_stock
			fruit_index += 1
		elif child.name.begins_with("VisiblePondFish_"):
			child.visible = fish_index < pond_fish_stock
			fish_index += 1
		elif interaction_kind == "harvest_tree" and depleted:
			child.visible = false

func _save_resource_state() -> bool:
	var world_state_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_state_manager != null and world_state_manager.has_method("save_interactable"):
		return bool(world_state_manager.call("save_interactable", self))
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null and persistence.has_method("save_snapshot"):
		return bool(persistence.call("save_snapshot"))
	return true

func _save_actor_inventory_snapshot() -> void:
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence != null and persistence.has_method("save_snapshot"):
		persistence.call("save_snapshot")
