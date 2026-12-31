extends RigidBody3D
## Shared, data-driven physical affordances for manipulatable world objects.

@export var stable_object_id: String = "loose_object"
@export_enum("wood", "stone", "unknown") var material_kind: String = "unknown"
@export var manipulation_mass_limit: float = 3.0
@export var can_be_picked_up: bool = true

func get_world_affordances(_actor: Node = null) -> Dictionary:
	return {
		"id": stable_object_id,
		"kind": "loose_material",
		"material": material_kind,
		"mass": mass,
		"can_pick_up": can_be_picked_up and mass <= manipulation_mass_limit,
		"actions": ["inspect", "pick_up", "move", "drop"] if can_be_picked_up and mass <= manipulation_mass_limit else ["inspect"]
	}

func can_be_manipulated_by(actor: Node) -> bool:
	if not can_be_picked_up or actor == null or not actor is Node3D:
		return false
	if mass > manipulation_mass_limit or freeze:
		return false
	return (actor as Node3D).global_position.distance_to(global_position) <= 2.4
