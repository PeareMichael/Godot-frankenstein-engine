extends StaticBody3D
## Shared actor-oriented interaction contract. UI and future AI call these same methods.

@export var stable_id: String = "world_object"
@export_enum("fishing_spot", "harvest_tree", "campfire") var interaction_kind: String = "fishing_spot"
var remaining_hits: int = 3
var available_at_msec: int = 0
var is_cooking: bool = false
var depleted: bool = false
var cooking_timer: Timer

func can_interact(actor: Node) -> bool:
	if actor == null or actor.get_node_or_null("ActorResources") == null:
		return false
	var resources: Node = actor.get_node("ActorResources")
	match interaction_kind:
		"fishing_spot":
			return Time.get_ticks_msec() >= available_at_msec
		"harvest_tree":
			return not depleted
		"campfire":
			return not is_cooking and bool(resources.call("has", "raw_fish"))
	return false

func get_interaction_prompt(actor: Node) -> String:
	if not can_interact(actor):
		if interaction_kind == "campfire":
			return "COOKING..." if is_cooking else "NEED RAW FISH"
		if interaction_kind == "fishing_spot":
			return "FISHING..."
		if interaction_kind == "harvest_tree" and depleted:
			return "DEPLETED"
		return "Unavailable"
	match interaction_kind:
		"fishing_spot": return "FISH"
		"harvest_tree": return "CHOP"
		"campfire": return "COOK FISH"
	return "INTERACT"

func get_observation(actor: Node) -> Dictionary:
	var resources: Node = actor.get_node_or_null("ActorResources")
	var actions: Array[String] = []
	if can_interact(actor):
		actions.append("interact")
	var counts: Dictionary = resources.get("counts") if resources != null else {}
	return {
		"id": stable_id,
		"kind": interaction_kind,
		"available": can_interact(actor),
		"actions": actions,
		"remaining_hits": remaining_hits if interaction_kind == "harvest_tree" else 0,
		"is_cooking": is_cooking,
		"resources": counts.duplicate(true)
	}

func interact(actor: Node) -> bool:
	if not can_interact(actor):
		return false
	var resources: Node = actor.get_node("ActorResources")
	match interaction_kind:
		"fishing_spot":
			resources.call("add", "raw_fish", 1)
			available_at_msec = Time.get_ticks_msec() + 4500
			return true
		"harvest_tree":
			remaining_hits -= 1
			if remaining_hits <= 0:
				depleted = true
				resources.call("add", "wood", 2)
				for child in get_children():
					if child is MeshInstance3D:
						child.visible = false
			return true
		"campfire":
			if not bool(resources.call("remove", "raw_fish", 1)):
				return false
			is_cooking = true
			if cooking_timer == null:
				cooking_timer = Timer.new()
				cooking_timer.one_shot = true
				add_child(cooking_timer)
				cooking_timer.timeout.connect(_finish_cooking.bind(actor))
			cooking_timer.start(3.0)
			return true
	return false

func _finish_cooking(actor: Node) -> void:
	is_cooking = false
	if is_instance_valid(actor):
		var resources: Node = actor.get_node_or_null("ActorResources")
		if resources != null:
			resources.call("add", "cooked_fish", 1)
