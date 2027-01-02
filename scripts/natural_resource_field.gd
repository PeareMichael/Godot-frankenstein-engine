extends Node3D
## Deterministic natural resource placement distributed across the island.
## Resources are world objects: Frank and the player must discover and gather them.

const RESOURCE_SCRIPT = preload("res://scripts/natural_resource.gd")
const RESOURCE_SEED := 19019
const RESOURCE_COUNT := 18
const MIN_RESOURCE_SPACING := 4.0
const MAX_PLACEMENT_ATTEMPTS := 240

var _placed_points: Array[Vector2] = []

func _ready() -> void:
	var world := get_parent()
	if world == null or not world.has_method("_terrain_height") or not world.has_method("_normalized_coast_distance"):
		push_error("Gen19 resource field requires a world terrain provider.")
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = RESOURCE_SEED
	# Keep one small natural wood/stone cluster so Frank can discover the
	# relationship between materials and experiment without starter equipment.
	var paired_wood_point := Vector2(-4.0, 3.3)
	var paired_stone_point := Vector2(-2.5, 3.3)
	_placed_points.append(paired_wood_point)
	_placed_points.append(paired_stone_point)
	_create_resource("gen19_natural_wood_001", "wood", paired_wood_point, 0.46, 18.0, 42.0, float(world.call("_terrain_height", paired_wood_point)))
	_create_resource("gen19_natural_stone_002", "stone", paired_stone_point, 1.2, 70.0, 80.0, float(world.call("_terrain_height", paired_stone_point)))
	var placed := 2
	var attempts := 0
	while placed < RESOURCE_COUNT and attempts < MAX_PLACEMENT_ATTEMPTS:
		attempts += 1
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(0.035, 0.49)) * 39.0
		var point := Vector2(cos(angle), sin(angle)) * radius
		var coast_distance := float(world.call("_normalized_coast_distance", point))
		var ground_height := float(world.call("_terrain_height", point))
		if coast_distance > 0.78 or ground_height < 0.25 or point.length() < 5.5:
			continue
		var too_close := false
		for existing_point in _placed_points:
			if existing_point.distance_to(point) < MIN_RESOURCE_SPACING:
				too_close = true
				break
		if too_close:
			continue
		_placed_points.append(point)
		var kind := "wood" if rng.randf() < 0.58 else "stone"
		var index := placed + 1
		var resource_id := "gen19_natural_%s_%03d" % [kind, index]
		var mass := rng.randf_range(0.28, 0.62) if kind == "wood" else rng.randf_range(0.85, 1.55)
		var hardness := rng.randf_range(12.0, 24.0) if kind == "wood" else rng.randf_range(58.0, 82.0)
		var durability := rng.randf_range(32.0, 52.0) if kind == "wood" else rng.randf_range(65.0, 92.0)
		_create_resource(resource_id, kind, point, mass, hardness, durability, ground_height)
		placed += 1
	if placed < RESOURCE_COUNT:
		push_warning("Gen19 resource field placed %d of %d resources." % [placed, RESOURCE_COUNT])
	print("GEN19 WORLD: natural_resources=%d seed=%d attempts=%d" % [placed, RESOURCE_SEED, attempts])

func _create_resource(resource_id: String, kind: String, point: Vector2, resource_mass: float, resource_hardness: float, resource_durability: float, ground_height: float) -> void:
	var body := RigidBody3D.new()
	body.name = resource_id
	body.set_script(RESOURCE_SCRIPT)
	body.set("stable_resource_id", resource_id)
	body.set("material_kind", kind)
	body.set("material_mass", resource_mass)
	body.set("hardness", resource_hardness)
	body.set("durability", resource_durability)
	body.mass = resource_mass
	body.position = Vector3(point.x, ground_height + (0.55 if kind == "wood" else 0.35), point.y)
	body.add_to_group("gen19_natural_resources")
	body.add_to_group("gen28_navigation_obstacle_group")
	body.add_to_group("grabbable")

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
		stick_shape.radius = 0.14
		stick_shape.height = 0.9
		collision.shape = stick_shape
		collision.rotation.z = deg_to_rad(72.0)
	else:
		var stone_mesh := SphereMesh.new()
		stone_mesh.radius = 0.22
		stone_mesh.height = 0.38
		mesh_instance.mesh = stone_mesh
		var stone_shape := SphereShape3D.new()
		stone_shape.radius = 0.3
		collision.shape = stone_shape
	body.add_child(mesh_instance)
	body.add_child(collision)
	add_child(body)

	var world_manager := get_tree().get_first_node_in_group("world_state_manager")
	if world_manager != null and world_manager.has_method("restore_object"):
		world_manager.call("restore_object", body)
