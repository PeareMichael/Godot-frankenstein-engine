extends RigidBody3D
## Physical natural resource with stable identity and inspectable material properties.

@export var stable_resource_id := "natural_resource"
var stable_object_id := "natural_resource"
@export_enum("wood", "stone") var material_kind := "wood"
@export_range(0.05, 100.0, 0.05) var material_mass := 0.5
@export_range(0.0, 100.0, 0.5) var hardness := 20.0
@export_range(0.0, 100.0, 0.5) var durability := 50.0
@export var pickup_allowed := true

func _ready() -> void:
	stable_object_id = stable_resource_id
	add_to_group("world_manipulable")
	add_to_group("natural_resources")
	add_to_group("survival_interactables")
	set_meta("stable_object_id", stable_resource_id)
	set_meta("material_kind", material_kind)
	set_meta("mass", material_mass)
	set_meta("hardness", hardness)
	set_meta("durability", durability)
	set_meta("transformed", false)

func get_world_affordances(_actor: Node3D) -> Dictionary:
	return {"can_pick_up": pickup_allowed and not freeze, "actions": ["inspect", "pick_up", "move", "drop"], "material_kind": material_kind, "mass": material_mass}

func can_be_manipulated_by(actor: Node3D) -> bool:
	return is_instance_valid(actor) and pickup_allowed and not freeze and actor.global_position.distance_to(global_position) <= 2.4

func get_observation(_actor: Node3D) -> Dictionary:
	return {"id": stable_resource_id, "kind": material_kind, "available": pickup_allowed and not freeze, "material_kind": material_kind, "mass": material_mass, "hardness": hardness, "durability": durability, "transformed": bool(get_meta("transformed", false))}
