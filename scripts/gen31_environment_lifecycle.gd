extends Node
## Bounded scheduled coordinator for registered environment lifecycle objects.

const FRUIT_TREE_DEFINITION = preload("res://data/gen31/fruit_tree_lifecycle.tres")
const TICK_INTERVAL_SECONDS := 0.5

var _registered: Dictionary = {}
var _timer: Timer

func _ready() -> void:
	add_to_group("gen31_environment_lifecycle")
	if not bool(FRUIT_TREE_DEFINITION.call("is_valid_definition")):
		push_error("GEN31: invalid fruit-tree lifecycle definition; coordinator disabled.")
		return
	_timer = Timer.new()
	_timer.name = "LifecycleTick"
	_timer.wait_time = TICK_INTERVAL_SECONDS
	_timer.one_shot = false
	_timer.timeout.connect(_process_due_lifecycles)
	add_child(_timer)
	_timer.start()

func register_interactable(interactable: Node) -> bool:
	if not is_instance_valid(interactable) or str(interactable.get("interaction_kind")) != str(FRUIT_TREE_DEFINITION.get("stable_type_id")):
		return false
	var stable_id := str(interactable.get("stable_id")).strip_edges()
	if stable_id.is_empty():
		return false
	_registered[stable_id] = weakref(interactable)
	return true

func unregister_interactable(stable_id: String) -> void:
	_registered.erase(stable_id)

func _process_due_lifecycles() -> void:
	var persistence := get_tree().get_first_node_in_group("gen26_world_persistence")
	if persistence == null or not persistence.has_method("get_world_time_seconds"):
		return
	if persistence.has_method("is_offline_catch_up_active") and bool(persistence.call("is_offline_catch_up_active")):
		return
	var world_time := float(persistence.call("get_world_time_seconds"))
	if not is_finite(world_time) or world_time < 0.0:
		return
	for stable_id in _registered.keys():
		var reference: WeakRef = _registered[stable_id]
		var interactable: Node = reference.get_ref() as Node
		if not is_instance_valid(interactable):
			_registered.erase(stable_id)
			continue
		if interactable.has_method("advance_fruit_lifecycle"):
			var maximum_stock := int(FRUIT_TREE_DEFINITION.get("maximum_stock"))
			var interval_seconds := float(FRUIT_TREE_DEFINITION.get("regrowth_interval_seconds"))
			var due_time := float(interactable.get("fruit_next_regrow_time"))
			if int(interactable.get("fruit_stock")) < maximum_stock and due_time <= 0.0:
				# Old Gen19/Gen26 saves contain stock but no lifecycle deadline.
				# Start one normal interval from the restored simulation time.
				interactable.set("fruit_next_regrow_time", world_time + interval_seconds)
				if not bool(interactable.call("_save_resource_state")):
					interactable.set("fruit_next_regrow_time", 0.0)
			else:
				interactable.call("advance_fruit_lifecycle", world_time, maximum_stock, interval_seconds)
