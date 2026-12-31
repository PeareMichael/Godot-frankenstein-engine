extends Node3D
## Small natural-material patch near the existing camp, created with low-cost primitive meshes.

const RESOURCE_SCRIPT = preload("res://scripts/natural_resource.gd")

func _ready() -> void:
	_create_resource("gen16_stick_01", "wood", Vector3(-3.8, 0.0, 2.8), 0.42, 18.0, 42.0)
	_create_resource("gen16_stick_02", "wood", Vector3(-4.4, 0.0, 3.0), 0.38, 16.0, 38.0)
	_create_resource("gen16_stone_01", "stone", Vector3(-3.9, 0.0, 3.8), 1.25, 72.0, 85.0)
	_create_resource("gen16_stone_02", "stone", Vector3(-5.0, 0.0, 4.1), 1.05, 68.0, 78.0)

func _create_resource(resource_id: String, kind: String, offset: Vector3, resource_mass: float, resource_hardness: float, resource_durability: float) -> void:
	var body := RigidBody3D.new()
	body.name = resource_id
	body.set_script(RESOURCE_SCRIPT)
	body.set("stable_resource_id", resource_id)
	body.set("material_kind", kind)
	body.set("material_mass", resource_mass)
	body.set("hardness", resource_hardness)
	body.set("durability", resource_durability)
	body.mass = resource_mass
	body.position = offset
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "NaturalResourceMesh"
	var collision := CollisionShape3D.new()
	collision.name = "NaturalResourceCollision"
	if kind == "wood":
		var stick_mesh := CylinderMesh.new()
		stick_mesh.top_radius = 0.045
		stick_mesh.bottom_radius = 0.065
		stick_mesh.height = 0.85
		mesh_instance.mesh = stick_mesh
		mesh_instance.rotation.z = deg_to_rad(72.0)
		var stick_shape := CapsuleShape3D.new()
		stick_shape.radius = 0.065
		stick_shape.height = 0.9
		collision.shape = stick_shape
		collision.rotation.z = deg_to_rad(72.0)
	else:
		var stone_mesh := SphereMesh.new()
		stone_mesh.radius = 0.22
		stone_mesh.height = 0.38
		mesh_instance.mesh = stone_mesh
		var stone_shape := SphereShape3D.new()
		stone_shape.radius = 0.22
		collision.shape = stone_shape
	body.add_child(mesh_instance)
	body.add_child(collision)
	add_child(body)
	var world_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_manager != null and world_manager.has_method("restore_object"):
		world_manager.call("restore_object", body)
	var parent_world := get_parent()
	if parent_world != null and parent_world.has_method("_terrain_height"):
		var ground_height := float(parent_world.call("_terrain_height", Vector2(offset.x, offset.z)))
		body.global_position.y = ground_height + (0.55 if kind == "wood" else 0.35)
