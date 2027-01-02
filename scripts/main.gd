extends Node3D
## Deterministic, metre-scaled natural island used by the resource-only new-start profile.
## Post-review hardening: coast wall, water recovery, reachable interactions and terrain-conforming trails.
## Camera setup is applied after the player enters the scene tree so onready references are valid.
## Opening and interaction camera pitches are negative so the view angles down toward the terrain.
## The regression suite also validates real camera-ray selection and physical prop handling.
## Prop targeting is exercised from a realistic forward distance and matching downward pitch.
## InteractionRay now starts at the player pivot, collinear with the camera view but without the boom offset.
## Player-side fall-height recovery backs up the deep-water Area3D trigger.

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const TOUCH_HUD_SCRIPT = preload("res://scripts/touch_hud.gd")
const RESOURCE_SCRIPT = preload("res://scripts/actor_resources.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/survival_interactable.gd")
const WORLD_OBJECT_AFFORDANCE_SCRIPT = preload("res://scripts/world_object_affordance.gd")
const WORLD_STATE_MANAGER_SCRIPT = preload("res://scripts/world_state_manager.gd")
const GEN26_PERSISTENCE_SCRIPT = preload("res://scripts/gen26_world_persistence.gd")
const GEN30_RUNTIME_TELEMETRY_SCRIPT = preload("res://scripts/gen30_runtime_telemetry.gd")
const GEN31_LIFECYCLE_SCRIPT = preload("res://scripts/gen31_environment_lifecycle.gd")
const NATURAL_RESOURCE_FIELD_SCRIPT = preload("res://scripts/natural_resource_field.gd")

const METRES_PER_UNIT := 1.0
const PLAYER_HEIGHT := 1.8
const ISLAND_RADIUS := 39.0
const TERRAIN_RINGS := 36
const TERRAIN_SEGMENTS := 96
const TERRAIN_SEED := 3408
const SEA_LEVEL := 0.0
const OCEAN_SIZE := 800.0
const COAST_WALL_BOTTOM := -12.0
const DEEP_WATER_RECOVERY_TOP := -2.0
const SHORE_FISHING_RADIUS_RATIO := 0.90
const TRAIL_START_RADIUS := 7.0
const TRAIL_SEGMENT_LENGTH := 3.5
const TRAIL_WIDTH := 1.7
const SHELTER_POST_HEIGHT := 2.5

var _material_cache: Dictionary = {}
var _player: CharacterBody3D
var _navigation_terrain_faces := PackedVector3Array()
var _navigation_source_transform := Transform3D.IDENTITY

func _ready() -> void:
	var startup_started := Time.get_ticks_msec()
	var gen30_telemetry := Node.new()
	gen30_telemetry.name = "Gen30RuntimeTelemetry"
	gen30_telemetry.set_script(GEN30_RUNTIME_TELEMETRY_SCRIPT)
	add_child(gen30_telemetry)
	var world_state_manager := Node.new()
	world_state_manager.name = "WorldStateManager"
	world_state_manager.set_script(WORLD_STATE_MANAGER_SCRIPT)
	add_child(world_state_manager)
	_build_environment()
	_build_island()
	_build_ocean()
	var gen16_resource_field := Node3D.new()
	gen16_resource_field.name = "Gen16NaturalResources"
	gen16_resource_field.set_script(NATURAL_RESOURCE_FIELD_SCRIPT)
	add_child(gen16_resource_field)
	_build_natural_interactables()
	var player: CharacterBody3D = PLAYER_SCENE.instantiate() as CharacterBody3D
	var spawn_point := Vector2(3.5, -5.5)
	player.position = Vector3(spawn_point.x, _terrain_height(spawn_point) + 0.06, spawn_point.y)
	player.rotation.y = PI
	var resources := Node.new()
	resources.name = "ActorResources"
	resources.set_script(RESOURCE_SCRIPT)
	player.add_child(resources)
	add_child(player)
	_player = player

	player.camera_pivot.rotation.x = deg_to_rad(-16.0)
	player.call("set_recovery_point", player.global_position, player.rotation)
	if DisplayServer.is_touchscreen_available():
		var touch_hud := CanvasLayer.new()
		touch_hud.set_script(TOUCH_HUD_SCRIPT)
		add_child(touch_hud)
		touch_hud.call("setup", player)
	_add_reticle()
	print("GEN10 WORLD: playable_core_ready_ms=%d" % (Time.get_ticks_msec() - startup_started))
	# Let the player and controls render before adding non-essential decorative nodes.
	await get_tree().process_frame
	var decoration_started := Time.get_ticks_msec()
	_build_surface_life()
	_build_gen23_ground_cover()
	_build_pond()
	var navigation_ready := await _build_navigation_region()
	if not navigation_ready:
		push_error("GEN28 NAVIGATION: world startup stopped before creating autonomous agents because the native map was not ready")
		return
	# Register NavigationAgent3D only after its populated world map is queryable.
	# Agents created against an empty/unpublished map can race region publication
	# during SceneTree-driven startup and leave inherited autonomous actions idle.
	_add_first_resident()
	if not is_in_group("gen28_production_navigation_test"):
		var gen26_persistence := Node.new()
		gen26_persistence.name = "Gen26WorldPersistence"
		gen26_persistence.set_script(GEN26_PERSISTENCE_SCRIPT)
		add_child(gen26_persistence)
		gen26_persistence.add_to_group("gen26_world_persistence")
		var gen31_lifecycle := Node.new()
		gen31_lifecycle.name = "Gen31EnvironmentLifecycle"
		gen31_lifecycle.set_script(GEN31_LIFECYCLE_SCRIPT)
		add_child(gen31_lifecycle)
		gen26_persistence.call("attach_resident", get_tree().get_first_node_in_group("frankenstein_resident"))
	print("GEN10 WORLD: decoration_ready_ms=%d total_startup_ms=%d" % [Time.get_ticks_msec() - decoration_started, Time.get_ticks_msec() - startup_started])
	_print_island_diagnostics(player)
	gen30_telemetry.call("mark_world_ready")

func _physics_process(_delta: float) -> void:
	# Last-resort recovery also covers bodies that miss the deep-water trigger.
	if _player != null and _player.global_position.y < -14.0:
		_player.call("recover_from_fall")

func _smoothstep(edge_a: float, edge_b: float, value: float) -> float:
	var t := clampf((value - edge_a) / maxf(edge_b - edge_a, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

func _coast_radius(angle: float) -> float:
	var variation := 0.105 * sin(angle * 3.0 + 0.45)
	variation += 0.065 * sin(angle * 5.0 - 1.15)
	variation += 0.035 * cos(angle * 2.0 + 0.8)
	return ISLAND_RADIUS * (1.0 + variation)

func _normalized_coast_distance(point: Vector2) -> float:
	if point.length_squared() < 0.0001:
		return 0.0
	return point.length() / _coast_radius(atan2(point.y, point.x))

func _terrain_height(point: Vector2) -> float:
	var normalized_radius := _normalized_coast_distance(point)
	var coastal_drop := _smoothstep(0.78, 1.0, normalized_radius)
	var height := 1.05 - 1.42 * coastal_drop
	var inland := 1.0 - _smoothstep(0.68, 0.99, normalized_radius)
	var hills := 2.65 * exp(-((point - Vector2(-21.0, -15.0)).length_squared()) / 175.0)
	hills += 2.25 * exp(-((point - Vector2(22.0, 16.0)).length_squared()) / 150.0)
	hills += 2.0 * exp(-((point - Vector2(-12.0, 31.0)).length_squared()) / 125.0)
	hills += 1.8 * exp(-((point - Vector2(24.0, -20.0)).length_squared()) / 145.0)
	var rolling := (sin(point.x * 0.105) * cos(point.y * 0.12) + sin((point.x + point.y) * 0.075)) * 0.22
	height += (hills + rolling) * inland
	return height

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "WorldEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.38, 0.66)
	sky_material.sky_horizon_color = Color(0.62, 0.78, 0.86)
	sky_material.ground_bottom_color = Color(0.18, 0.24, 0.28)
	sky_material.ground_horizon_color = Color(0.58, 0.68, 0.68)
	environment.sky.sky_material = sky_material
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.82)
	environment.ambient_light_energy = 0.95
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.72, 0.79)
	environment.fog_density = 0.0007
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.name = "IslandSun"
	sun.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
	sun.light_color = Color(1.0, 0.96, 0.86)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _build_island() -> void:
	var island := StaticBody3D.new()
	island.name = "IslandTerrain"
	island.add_to_group("island")
	# Only the terrain and its coastal cliff mesh are navigation source geometry.
	# Excluding trees, resource props and elevated collider tops prevents the
	# runtime bake from creating disconnected walkable islands above the ground.
	island.add_to_group("gen28_navigation_source_group")
	var vertices := PackedVector3Array()
	vertices.append(Vector3(0.0, _terrain_height(Vector2.ZERO), 0.0))
	for ring in range(1, TERRAIN_RINGS + 1):
		var radial := float(ring) / float(TERRAIN_RINGS)
		for segment in range(TERRAIN_SEGMENTS):
			var angle := TAU * float(segment) / float(TERRAIN_SEGMENTS)
			var coast := _coast_radius(angle)
			var point := Vector2(cos(angle), sin(angle)) * (coast * radial)
			vertices.append(Vector3(point.x, _terrain_height(point), point.y))
	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for segment in range(TERRAIN_SEGMENTS):
		_add_terrain_triangle(surface_tool, faces, vertices[0], vertices[1 + segment], vertices[1 + ((segment + 1) % TERRAIN_SEGMENTS)])
	for ring in range(1, TERRAIN_RINGS):
		var ring_start := 1 + (ring - 1) * TERRAIN_SEGMENTS
		var next_start := ring_start + TERRAIN_SEGMENTS
		for segment in range(TERRAIN_SEGMENTS):
			var next := (segment + 1) % TERRAIN_SEGMENTS
			var a := ring_start + segment
			var b := next_start + segment
			var c := next_start + next
			var d := ring_start + next
			_add_terrain_triangle(surface_tool, faces, vertices[a], vertices[b], vertices[c])
			_add_terrain_triangle(surface_tool, faces, vertices[a], vertices[c], vertices[d])
	surface_tool.generate_normals()
	_navigation_terrain_faces = faces
	_navigation_source_transform = island.transform
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "ProceduralIslandMesh"
	mesh_instance.mesh = surface_tool.commit()
	var terrain_material := StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.albedo_color = Color.WHITE
	terrain_material.roughness = 1.0
	terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	# World-space noise adds subtle soil/grass variation without external texture assets.
	var terrain_noise := FastNoiseLite.new()
	terrain_noise.seed = TERRAIN_SEED + 23
	terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_noise.frequency = 0.075
	terrain_noise.fractal_octaves = 3
	var terrain_texture := NoiseTexture2D.new()
	terrain_texture.width = 256
	terrain_texture.height = 256
	terrain_texture.seamless = true
	terrain_texture.noise = terrain_noise
	terrain_material.albedo_texture = terrain_texture
	mesh_instance.material_override = terrain_material
	island.add_child(mesh_instance)
	_build_coastal_cliff(island, vertices)
	var collision := CollisionShape3D.new()
	collision.name = "IslandCollision"
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	collision.shape = shape
	island.add_child(collision)
	add_child(island)

func _build_coastal_cliff(island: StaticBody3D, terrain_vertices: PackedVector3Array) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	var outer_start := 1 + (TERRAIN_RINGS - 1) * TERRAIN_SEGMENTS
	for segment in range(TERRAIN_SEGMENTS):
		var next := (segment + 1) % TERRAIN_SEGMENTS
		var top_a: Vector3 = terrain_vertices[outer_start + segment]
		var top_b: Vector3 = terrain_vertices[outer_start + next]
		var bottom_a := Vector3(top_a.x, COAST_WALL_BOTTOM, top_a.z)
		var bottom_b := Vector3(top_b.x, COAST_WALL_BOTTOM, top_b.z)
		_add_cliff_triangle(surface, faces, top_a, top_b, bottom_b)
		_add_cliff_triangle(surface, faces, top_a, bottom_b, bottom_a)
	surface.generate_normals()
	var cliff_mesh := MeshInstance3D.new()
	cliff_mesh.name = "CoastalCliffMesh"
	cliff_mesh.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	cliff_mesh.material_override = material
	island.add_child(cliff_mesh)
	var collision := CollisionShape3D.new()
	collision.name = "CoastalCliffCollision"
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	collision.shape = shape
	island.add_child(collision)

func _add_cliff_triangle(surface: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	var centre_y := (a.y + b.y + c.y) / 3.0
	var color := Color(0.34, 0.30, 0.24) if centre_y < -4.0 else Color(0.57, 0.48, 0.34)
	surface.set_color(color)
	surface.add_vertex(a)
	surface.add_vertex(b)
	surface.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)

func _add_terrain_triangle(tool: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (b - a).cross(c - a).dot(Vector3.UP) < 0.0:
		var swap := b
		b = c
		c = swap
	var centre := (a + b + c) / 3.0
	var normalized_radius := _normalized_coast_distance(Vector2(centre.x, centre.z))
	var color := Color(0.25, 0.49, 0.25)
	if normalized_radius > 0.805:
		color = Color(0.82, 0.73, 0.52)
	elif centre.y > 3.1:
		color = Color(0.48, 0.50, 0.44)
	elif centre.y > 1.75:
		color = Color(0.34, 0.56, 0.29)
	tool.set_color(color)
	tool.set_uv(Vector2(a.x * 0.12, a.z * 0.12))
	tool.add_vertex(a)
	tool.set_uv(Vector2(b.x * 0.12, b.z * 0.12))
	tool.add_vertex(b)
	tool.set_uv(Vector2(c.x * 0.12, c.z * 0.12))
	tool.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)

func _build_ocean() -> void:
	var ocean := MeshInstance3D.new()
	ocean.name = "SurroundingOcean"
	ocean.add_to_group("ocean")
	var plane := PlaneMesh.new()
	plane.size = Vector2(OCEAN_SIZE, OCEAN_SIZE)
	ocean.mesh = plane
	ocean.position.y = SEA_LEVEL - 0.035
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.29, 0.48)
	material.roughness = 0.24
	material.metallic = 0.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	ocean.material_override = material
	add_child(ocean)
	var deep_water := Area3D.new()
	deep_water.name = "DeepWaterRecovery"
	deep_water.collision_layer = 0
	deep_water.collision_mask = 1
	deep_water.monitoring = true
	deep_water.monitorable = false
	deep_water.position.y = (DEEP_WATER_RECOVERY_TOP + COAST_WALL_BOTTOM) * 0.5
	var recovery_shape := CollisionShape3D.new()
	var recovery_box := BoxShape3D.new()
	recovery_box.size = Vector3(OCEAN_SIZE, DEEP_WATER_RECOVERY_TOP - COAST_WALL_BOTTOM, OCEAN_SIZE)
	recovery_shape.shape = recovery_box
	deep_water.add_child(recovery_shape)
	deep_water.body_entered.connect(_on_deep_water_body_entered)
	add_child(deep_water)

func _on_deep_water_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("recover_from_fall"):
		body.call("recover_from_fall")

func _build_surface_life() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = TERRAIN_SEED
	var trunk_material := _make_material(Color(0.34, 0.22, 0.13))
	var leaf_material := _make_material(Color(0.18, 0.43, 0.20))
	var bush_material := _make_material(Color(0.26, 0.49, 0.22))
	var rock_material := _make_material(Color(0.48, 0.50, 0.48))
	var grass_material := _make_material(Color(0.45, 0.64, 0.31))
	# Keep tree trunks addressable, but batch all repeated canopy crowns into one draw.
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 1.85
	var crown_batch := MultiMesh.new()
	crown_batch.transform_format = MultiMesh.TRANSFORM_3D
	crown_batch.mesh = crown_mesh
	crown_batch.instance_count = 82
	var tree_count := 0
	var placed := 0
	var attempts := 0
	while placed < 82 and attempts < 260:
		attempts += 1
		var angle := rng.randf_range(0.0, TAU)
		var radius := sqrt(rng.randf_range(0.04, 0.77)) * ISLAND_RADIUS
		var point := Vector2(cos(angle), sin(angle)) * radius
		var normalized_radius := _normalized_coast_distance(point)
		var height := _terrain_height(point)
		if normalized_radius > 0.79 or height < 0.25:
			continue
		var choice := rng.randi_range(0, 9)
		if choice <= 4:
			_add_decorative_tree(point, rng, trunk_material, crown_batch, tree_count)
			tree_count += 1
		elif choice <= 6:
			_add_decorative_bush(point, rng, bush_material)
		elif choice <= 8:
			_add_decorative_rock(point, rng, rock_material)
		else:
			_add_ground_plant(point, rng, grass_material)
		placed += 1
	crown_batch.visible_instance_count = tree_count
	var canopies := MultiMeshInstance3D.new()
	canopies.name = "Gen23BatchedTreeCanopies"
	canopies.multimesh = crown_batch
	canopies.material_override = leaf_material
	canopies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	canopies.add_to_group("gen23_decorative_canopies")
	add_child(canopies)
	print("GEN23 GRAPHICS: decorative_tree_canopies_batched=%d" % tree_count)

func _configure_gen24_mobile_decoration(mesh_instance: MeshInstance3D) -> void:
	# Small decorative meshes do not cast individual real-time shadows on the mobile path.
	# This keeps the sun shadow map focused on gameplay-relevant geometry.
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh_instance.add_to_group("gen24_mobile_decorations")

func _add_decorative_tree(point: Vector2, rng: RandomNumberGenerator, trunk_material: Material, crown_batch: MultiMesh, crown_index: int) -> void:
	var tree := Node3D.new()
	tree.name = "IslandTree"
	tree.add_to_group("decorative_tree")
	tree.position = Vector3(point.x, _terrain_height(point), point.y)
	tree.rotation.y = rng.randf_range(0.0, TAU)
	var trunk_height := rng.randf_range(3.2, 4.2)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.20
	trunk_mesh.bottom_radius = 0.30
	trunk_mesh.height = trunk_height
	trunk.mesh = trunk_mesh
	trunk.position.y = trunk_height * 0.5
	trunk.material_override = trunk_material
	_configure_gen24_mobile_decoration(trunk)
	tree.add_child(trunk)
	add_child(tree)
	var crown_radius := rng.randf_range(1.65, 2.15)
	var crown_position := Vector3(point.x, _terrain_height(point) + trunk_height + crown_radius * 0.48, point.y)
	var crown_transform := Transform3D(Basis().scaled(Vector3.ONE * crown_radius), crown_position)
	crown_batch.set_instance_transform(crown_index, crown_transform)

func _add_decorative_bush(point: Vector2, rng: RandomNumberGenerator, material: Material) -> void:
	var bush := MeshInstance3D.new()
	bush.name = "IslandBush"
	var mesh := SphereMesh.new()
	mesh.radius = rng.randf_range(0.48, 0.68)
	mesh.height = mesh.radius * 1.55
	bush.mesh = mesh
	bush.material_override = material
	_configure_gen24_mobile_decoration(bush)
	bush.position = Vector3(point.x, _terrain_height(point) + mesh.height * 0.42, point.y)
	add_child(bush)

func _add_decorative_rock(point: Vector2, rng: RandomNumberGenerator, material: Material) -> void:
	var rock := MeshInstance3D.new()
	rock.name = "IslandRock"
	var mesh := SphereMesh.new()
	mesh.radius = rng.randf_range(0.42, 0.82)
	mesh.height = mesh.radius * 1.25
	rock.mesh = mesh
	rock.material_override = material
	_configure_gen24_mobile_decoration(rock)
	rock.position = Vector3(point.x, _terrain_height(point) + mesh.height * 0.32, point.y)
	rock.scale = Vector3(rng.randf_range(1.0, 1.7), rng.randf_range(0.7, 1.0), rng.randf_range(0.8, 1.4))
	add_child(rock)

func _add_ground_plant(point: Vector2, _rng: RandomNumberGenerator, material: Material) -> void:
	var plant := MeshInstance3D.new()
	plant.name = "IslandGroundPlant"
	var mesh := PrismMesh.new()
	mesh.size = Vector3(0.48, 0.62, 0.38)
	plant.mesh = mesh
	plant.material_override = material
	_configure_gen24_mobile_decoration(plant)
	plant.position = Vector3(point.x, _terrain_height(point) + 0.25, point.y)
	add_child(plant)

func _build_gen23_ground_cover() -> void:
	var graphics := Node3D.new()
	graphics.name = "Gen23GraphicsFoundation"
	graphics.set_script(load("res://scripts/gen23_graphics_foundation.gd"))
	graphics.call("configure", Callable(self, "_terrain_height"), Callable(self, "_coast_radius"), ISLAND_RADIUS, TERRAIN_SEED + 23)
	add_child(graphics)
	var placed: int = graphics.call("build_ground_cover", 520)
	print("GEN23 GRAPHICS: batched_ground_cover_instances=%d" % placed)

func _build_pond() -> void:
	var point := Vector2(-18.0, 19.0)
	var pond := _new_interactable("pond_fishing", "inland_pond_fishing", point)
	pond.name = "InlandPond"
	pond.add_to_group("inland_pond")
	var water_mesh := MeshInstance3D.new()
	water_mesh.name = "PondWater"
	var disk := CylinderMesh.new()
	disk.top_radius = 2.7
	disk.bottom_radius = 2.7
	disk.height = 0.06
	disk.radial_segments = 28
	water_mesh.mesh = disk
	var water := _make_material(Color(0.12, 0.48, 0.68))
	water.roughness = 0.28
	water_mesh.material_override = water
	water_mesh.position.y = 0.08
	pond.add_child(water_mesh)
	var fish_mesh := SphereMesh.new()
	fish_mesh.radius = 0.16
	fish_mesh.height = 0.12
	for fish_index in range(6):
		var fish := MeshInstance3D.new()
		fish.name = "VisiblePondFish_%d" % fish_index
		fish.mesh = fish_mesh
		fish.scale = Vector3(1.7, 0.55, 0.8)
		fish.position = Vector3(cos(float(fish_index) * TAU / 6.0) * 1.35, 0.18, sin(float(fish_index) * TAU / 4.0) * 1.35)
		fish.material_override = _make_material(Color(0.92, 0.72, 0.36))
		pond.add_child(fish)

func _build_props() -> void:
	var colors := [Color(0.82, 0.45, 0.25), Color(0.28, 0.55, 0.72), Color(0.78, 0.68, 0.32), Color(0.45, 0.68, 0.38)]
	for i in range(6):
		var angle := TAU * float(i) / 6.0 + 0.25
		var point := Vector2(cos(angle), sin(angle)) * 13.0
		var body := RigidBody3D.new()
		body.set_script(WORLD_OBJECT_AFFORDANCE_SCRIPT)
		body.name = "Grabbable_%02d" % i
		body.add_to_group("grabbable")
		body.add_to_group("world_manipulable")
		body.set("stable_object_id", "loose_material_%02d" % i)
		body.set("material_kind", "wood" if i % 2 == 0 else "stone")
		body.position = Vector3(point.x, _terrain_height(point) + 0.325, point.y)
		body.mass = 0.8
		var box := BoxMesh.new()
		box.size = Vector3(0.65, 0.65, 0.65)
		var mesh := MeshInstance3D.new()
		mesh.mesh = box
		var material := StandardMaterial3D.new()
		material.albedo_color = colors[i % colors.size()]
		mesh.material_override = material
		body.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		var world_state_manager := get_node_or_null("WorldStateManager")
		if world_state_manager != null:
			world_state_manager.call("restore_object", body)

func _build_natural_interactables() -> void:
	# New starts contain only naturally occurring, discoverable resources.
	# No camp, shelter, fire, bedroll, seats, storage, trails or starter equipment.
	_new_harvest_tree(Vector2(-19.0, 11.0), "harvest_tree_oak_01")
	_new_harvest_tree(Vector2(21.0, -13.0), "harvest_tree_oak_02")
	_build_fruit_tree(Vector2(-1.0, -10.0))

func _build_fruit_tree(point: Vector2) -> void:
	var tree := _new_interactable("fruit_tree", "fruit_tree_apple_01", point)
	tree.name = "FruitTree"
	tree.add_to_group("food_source")
	var trunk := MeshInstance3D.new()
	trunk.name = "FruitTreeTrunk"
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.20
	trunk_mesh.bottom_radius = 0.30
	trunk_mesh.height = 3.2
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.6
	trunk.material_override = _make_material(Color(0.36, 0.22, 0.12))
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	crown.name = "FruitTreeCrown"
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.55
	crown_mesh.height = 2.5
	crown.mesh = crown_mesh
	crown.position.y = 3.35
	crown.material_override = _make_material(Color(0.18, 0.43, 0.20))
	tree.add_child(crown)
	var fruit_mesh := SphereMesh.new()
	fruit_mesh.radius = 0.17
	fruit_mesh.height = 0.20
	for index in range(5):
		var fruit := MeshInstance3D.new()
		fruit.name = "VisibleFruit_%d" % index
		fruit.mesh = fruit_mesh
		var angle := TAU * float(index) / 5.0
		fruit.position = Vector3(cos(angle) * 1.15, 2.8 + sin(angle * 2.0) * 0.45, sin(angle) * 1.15)
		fruit.material_override = _make_material(Color(0.82, 0.12, 0.08))
		tree.add_child(fruit)

func _add_first_resident() -> void:
	var resident := CharacterBody3D.new()
	resident.name = "FirstAutonomousResident"
	resident.set_script(load("res://scripts/autonomous_resident.gd"))
	var spawn := Vector2(-7.0, -10.0)
	resident.position = Vector3(spawn.x, _terrain_height(spawn) + 0.06, spawn.y)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.30
	capsule.height = 1.75
	collision.shape = capsule
	collision.position.y = 0.875
	resident.add_child(collision)
	add_child(resident)

func _build_camp_shelter(parent: Node, point: Vector2) -> void:
	var shelter := Node3D.new()
	shelter.name = "CampShelter"
	shelter.position = Vector3(point.x, _terrain_height(point), point.y)
	parent.add_child(shelter)
	var wood := _make_material(Color(0.34, 0.22, 0.13))
	var roof_material := _make_material(Color(0.42, 0.31, 0.19))
	for x_side in [-1.8, 1.8]:
		for z_side in [-1.35, 1.35]:
			var post_body := StaticBody3D.new()
			post_body.name = "ShelterPost"
			post_body.add_to_group("gen28_navigation_obstacle_group")
			post_body.position = Vector3(x_side, SHELTER_POST_HEIGHT * 0.5, z_side)
			var post_mesh := MeshInstance3D.new()
			var post_shape_mesh := CylinderMesh.new()
			post_shape_mesh.top_radius = 0.12
			post_shape_mesh.bottom_radius = 0.15
			post_shape_mesh.height = SHELTER_POST_HEIGHT
			post_mesh.mesh = post_shape_mesh
			post_mesh.material_override = wood
			post_body.add_child(post_mesh)
			var post_collision := CollisionShape3D.new()
			var post_shape := CylinderShape3D.new()
			post_shape.radius = 0.15
			post_shape.height = SHELTER_POST_HEIGHT
			post_collision.shape = post_shape
			post_body.add_child(post_collision)
			shelter.add_child(post_body)
	for side in [-1.0, 1.0]:
		_add_camp_box(shelter, "ShelterRoofPanel", Vector3(side * 0.72, 2.55, 0.0), Vector3(2.85, 0.20, 3.9), roof_material, Vector3(0.0, 0.0, deg_to_rad(side * 30.0)))
	_add_camp_box(shelter, "ShelterBackWall", Vector3(0.0, 0.82, 1.28), Vector3(3.5, 1.45, 0.16), wood)

func _add_camp_box(parent: Node, object_name: String, point: Vector3, dimensions: Vector3, material: Material, object_rotation: Vector3 = Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.add_to_group("gen28_navigation_obstacle_group")
	body.position = point
	body.rotation = object_rotation
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh.mesh = box_mesh
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = dimensions
	collision.shape = box_shape
	body.add_child(collision)
	parent.add_child(body)
	return body

func _add_camp_bedroll(parent: Node, point: Vector2) -> void:
	var roll := StaticBody3D.new()
	roll.name = "CampBedroll"
	roll.add_to_group("frank_rest_spot")
	roll.add_to_group("gen28_navigation_obstacle_group")
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.7, 0.18, 0.9)
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _make_material(Color(0.48, 0.38, 0.25))
	roll.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = mesh.size
	collision.shape = shape
	roll.add_child(collision)
	roll.position = Vector3(point.x, _terrain_height(point) + 0.12, point.y)
	parent.add_child(roll)

func _add_camp_log_seat(parent: Node, point: Vector2, rotation: float) -> void:
	var seat := StaticBody3D.new()
	seat.name = "CampLogSeat"
	seat.add_to_group("gen28_navigation_obstacle_group")
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.19
	mesh.bottom_radius = 0.22
	mesh.height = 1.85
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.rotation_degrees.z = 90.0
	visual.material_override = _make_material(Color(0.36, 0.23, 0.13))
	seat.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.22
	shape.height = 1.85
	collision.shape = shape
	collision.rotation_degrees.z = 90.0
	seat.add_child(collision)
	seat.position = Vector3(point.x, _terrain_height(point) + 0.22, point.y)
	seat.rotation.y = rotation
	parent.add_child(seat)

func _add_camp_storage(parent: Node, point: Vector2) -> void:
	var storage := StaticBody3D.new()
	storage.name = "CampStorage"
	storage.add_to_group("gen28_navigation_obstacle_group")
	storage.position = Vector3(point.x, _terrain_height(point) + 0.40, point.y)
	var crate := MeshInstance3D.new()
	crate.name = "StorageCrateMesh"
	var crate_mesh := BoxMesh.new()
	crate_mesh.size = Vector3(0.95, 0.8, 0.85)
	crate.mesh = crate_mesh
	crate.material_override = _make_material(Color(0.47, 0.30, 0.16))
	storage.add_child(crate)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = crate_mesh.size
	collision.shape = shape
	storage.add_child(collision)
	for band_x in [-0.31, 0.31]:
		var band := MeshInstance3D.new()
		var band_mesh := BoxMesh.new()
		band_mesh.size = Vector3(0.09, 0.84, 0.88)
		band.mesh = band_mesh
		band.position.x = band_x
		band.material_override = _make_material(Color(0.22, 0.23, 0.22))
		storage.add_child(band)
	parent.add_child(storage)

func _add_camp_wood_stack(parent: Node, point: Vector2) -> void:
	var stack := Node3D.new()
	stack.name = "CampWoodStack"
	stack.position = Vector3(point.x, _terrain_height(point), point.y)
	parent.add_child(stack)
	for index in range(4):
		var log := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.14
		mesh.bottom_radius = 0.16
		mesh.height = 1.35
		log.mesh = mesh
		log.position = Vector3(0.0, 0.17 + float(index % 2) * 0.30, float(index / 2) * 0.34 - 0.17)
		log.rotation_degrees.z = 90.0
		log.material_override = _make_material(Color(0.39, 0.25, 0.14))
		stack.add_child(log)

func _build_camp_paths() -> void:
	var directions := [Vector2(0.0, -1.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0)]
	var path_material := _make_material(Color(0.62, 0.53, 0.37))
	for direction in directions:
		var coast := _coast_radius(atan2(direction.y, direction.x))
		var path_end_distance := coast * 0.88
		var path_length := path_end_distance - TRAIL_START_RADIUS
		var segments := int(ceil(path_length / TRAIL_SEGMENT_LENGTH))
		for index in range(segments):
			var start_distance := TRAIL_START_RADIUS + float(index) * TRAIL_SEGMENT_LENGTH
			var finish_distance := minf(start_distance + TRAIL_SEGMENT_LENGTH, path_end_distance)
			var start: Vector2 = direction * start_distance
			var finish: Vector2 = direction * finish_distance
			var midpoint: Vector2 = (start + finish) * 0.5
			var segment_length := finish_distance - start_distance
			var start_height := _terrain_height(start)
			var finish_height := _terrain_height(finish)
			var path := MeshInstance3D.new()
			path.name = "CampTrailSegment"
			path.add_to_group("camp_trail_segment")
			var mesh := BoxMesh.new()
			mesh.size = Vector3(TRAIL_WIDTH, 0.055, segment_length + 0.12)
			path.mesh = mesh
			path.position = Vector3(midpoint.x, (start_height + finish_height) * 0.5 + 0.045, midpoint.y)
			path.rotation = Vector3(atan2(start_height - finish_height, maxf(segment_length, 0.01)), atan2(direction.x, direction.y), 0.0)
			path.set_meta("ground_start_height", start_height)
			path.set_meta("ground_end_height", finish_height)
			path.material_override = path_material
			add_child(path)

func _new_interactable(kind: String, object_id: String, point: Vector2, parent: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.set_script(INTERACTABLE_SCRIPT)
	body.set("stable_id", object_id)
	body.set("interaction_kind", kind)
	body.name = object_id
	body.add_to_group("survival_interactables")
	body.add_to_group("gen28_navigation_obstacle_group")
	body.position = Vector3(point.x, _terrain_height(point), point.y)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.1 if kind == "harvest_tree" else 0.95
	collision.shape = shape
	collision.position.y = 1.05 if kind == "harvest_tree" else 0.45
	body.add_child(collision)
	if parent == null:
		add_child(body)
	else:
		parent.add_child(body)
	return body

func _new_harvest_tree(point: Vector2, object_id: String) -> void:
	var tree := _new_interactable("harvest_tree", object_id, point)
	tree.add_to_group("harvestable_tree")
	var trunk := MeshInstance3D.new()
	trunk.name = "HarvestTrunk"
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.30
	trunk_mesh.height = 3.4
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.7
	trunk.material_override = _make_material(Color(0.31, 0.20, 0.12))
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	crown.name = "HarvestCrown"
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.65
	crown_mesh.height = 2.9
	crown.mesh = crown_mesh
	crown.position.y = 3.75
	crown.material_override = _make_material(Color(0.16, 0.40, 0.18))
	tree.add_child(crown)

func _add_reticle() -> void:
	var overlay := CanvasLayer.new()
	var reticle := Label.new()
	reticle.text = "+"
	reticle.add_to_group("interaction_reticle")
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.set_anchors_preset(Control.PRESET_CENTER)
	reticle.offset_left = -16.0
	reticle.offset_top = -16.0
	reticle.offset_right = 16.0
	reticle.offset_bottom = 16.0
	reticle.add_theme_font_size_override("font_size", 24)
	overlay.add_child(reticle)
	add_child(overlay)

func _make_material(color: Color) -> StandardMaterial3D:
	var key := color.to_html(true)
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	_material_cache[key] = material
	return material

func _print_island_diagnostics(player: CharacterBody3D) -> void:
	if OS.is_debug_build():
		var rig := player.get_node("CharacterVisual/HumanoidSkeleton") as Skeleton3D
		var camera := player.get_node("CameraPivot/SpringArm3D/Camera3D") as Camera3D
		print("GEN10 WORLD: radius=%.1f coastline=irregular terrain=%dx%d player_height=%.1f camera_far=%.1f starting_world=resource_only trees=%d" % [ISLAND_RADIUS, TERRAIN_RINGS, TERRAIN_SEGMENTS, PLAYER_HEIGHT, camera.far, get_tree().get_nodes_in_group("decorative_tree").size()])
		var ground_cover := get_node_or_null("Gen23GraphicsFoundation/Gen23BatchedGroundCover") as MultiMeshInstance3D
		var ground_cover_instances := ground_cover.multimesh.visible_instance_count if ground_cover != null and ground_cover.multimesh != null else 0
		print("GEN23 GRAPHICS: renderer=gl_compatibility scene_nodes=%d decorative_tree_nodes=%d batched_ground_cover_instances=%d" % [get_tree().get_node_count(), get_tree().get_nodes_in_group("decorative_tree").size(), ground_cover_instances])


func _append_navigation_obstacle(source_geometry: NavigationMeshSourceGeometryData3D, body: Node) -> int:
	var added := 0
	for node in body.find_children("*", "CollisionShape3D", true, false):
		var collision := node as CollisionShape3D
		if collision == null or collision.shape == null:
			continue
		var outline := PackedVector3Array()
		var elevation := collision.global_position.y
		var height := 0.0
		if collision.shape is SphereShape3D:
			var sphere := collision.shape as SphereShape3D
			var radius := sphere.radius
			for index in range(12):
				var angle := TAU * float(index) / 12.0
				var point := collision.global_transform * Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
				outline.append(Vector3(point.x, 0.0, point.z))
			height = radius * 2.0 * collision.global_basis.y.length()
			elevation -= height * 0.5
		elif collision.shape is CylinderShape3D:
			var cylinder := collision.shape as CylinderShape3D
			for index in range(12):
				var angle := TAU * float(index) / 12.0
				var point := collision.global_transform * Vector3(cos(angle) * cylinder.radius, 0.0, sin(angle) * cylinder.radius)
				outline.append(Vector3(point.x, 0.0, point.z))
			height = cylinder.height * collision.global_basis.y.length()
			elevation -= height * 0.5
		elif collision.shape is CapsuleShape3D:
			var capsule := collision.shape as CapsuleShape3D
			for index in range(12):
				var angle := TAU * float(index) / 12.0
				var point := collision.global_transform * Vector3(cos(angle) * capsule.radius, 0.0, sin(angle) * capsule.radius)
				outline.append(Vector3(point.x, 0.0, point.z))
			height = capsule.height * collision.global_basis.y.length()
			elevation -= height * 0.5
		elif collision.shape is BoxShape3D:
			var box := collision.shape as BoxShape3D
			var half := box.size * 0.5
			var corners: Array[Vector3] = [Vector3(-half.x, 0.0, -half.z), Vector3(half.x, 0.0, -half.z), Vector3(half.x, 0.0, half.z), Vector3(-half.x, 0.0, half.z)]
			for corner in corners:
				var point: Vector3 = collision.global_transform * corner
				outline.append(Vector3(point.x, 0.0, point.z))
			height = box.size.y * collision.global_basis.y.length()
			elevation -= height * 0.5
		if outline.size() >= 3 and height > 0.1:
			# Non-carved projected obstructions receive the navmesh agent-radius
			# offset, preserving clearance around the real collision footprint.
			source_geometry.add_projected_obstruction(outline, elevation, height + 0.1, false)
			added += 1
	return added

func _build_navigation_region() -> bool:
	# Bake once from the island's existing static collision geometry. Runtime
	# movement remains owned by CharacterBody3D; the navmesh only supplies routes.
	var region := NavigationRegion3D.new()
	region.name = "Gen28WorldNavigation"
	var navigation_mesh := NavigationMesh.new()
	navigation_mesh.agent_height = 1.8
	navigation_mesh.agent_radius = 0.5
	navigation_mesh.agent_max_climb = 0.4
	navigation_mesh.agent_max_slope = 42.0
	navigation_mesh.cell_size = 0.5
	navigation_mesh.cell_height = 0.25
	navigation_mesh.sample_partition_type = NavigationMesh.SAMPLE_PARTITION_MONOTONE
	navigation_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_BOTH
	navigation_mesh.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	navigation_mesh.geometry_source_group_name = "gen28_navigation_source_group"
	# NavigationServer map voxel dimensions must match every region mesh.
	# Configure the world map before registering this region.
	# SceneTree-driven headless validation can leave the global NavigationServer inactive.
	# Autonomous navigation is a core world capability, so explicitly enable it before map setup.
	NavigationServer3D.set_active(true)
	var navigation_map := get_world_3d().get_navigation_map()
	NavigationServer3D.map_set_active(navigation_map, true)
	NavigationServer3D.map_set_cell_size(navigation_map, navigation_mesh.cell_size)
	NavigationServer3D.map_set_cell_height(navigation_map, navigation_mesh.cell_height)
	# This map is populated once at startup. Synchronous iteration ensures the
	# first published map includes the complete baked region before Frank queries it.
	NavigationServer3D.map_set_use_async_iterations(navigation_map, false)
	# Parse from the actual world root, not the NavigationRegion child. The
	# region's convenience bake uses its own node hierarchy and would miss the
	# procedurally-created island geometry in this runtime-built scene.
	var source_geometry := NavigationMeshSourceGeometryData3D.new()
	# Feed the exact procedural walkable terrain triangles directly. The
	# add_faces() API requires clockwise input; terrain collision faces are
	# upward-wound, so reverse each triangle for the navigation source.
	var navigation_faces := PackedVector3Array()
	for face_index in range(0, _navigation_terrain_faces.size(), 3):
		navigation_faces.append(_navigation_terrain_faces[face_index])
		navigation_faces.append(_navigation_terrain_faces[face_index + 2])
		navigation_faces.append(_navigation_terrain_faces[face_index + 1])
	source_geometry.add_faces(navigation_faces, _navigation_source_transform)
	var navigation_obstacle_count := 0
	for obstacle_body in get_tree().get_nodes_in_group("gen28_navigation_obstacle_group"):
		if is_instance_valid(obstacle_body):
			navigation_obstacle_count += _append_navigation_obstacle(source_geometry, obstacle_body)
	if not source_geometry.has_data():
		push_error("GEN28 NAVIGATION: procedural island source returned no terrain faces")
		return false
	NavigationServer3D.bake_from_source_geometry_data(navigation_mesh, source_geometry)
	if navigation_mesh.get_polygon_count() == 0:
		push_error("GEN28 NAVIGATION: bake completed without walkable polygons")
		return false
	# Publish only the fully baked region. Registering an empty region first
	# can advance the map iteration before the mesh is assigned, making a
	# positive iteration ID an insufficient readiness signal.
	region.add_to_group("gen28_navigation_region")
	var map_iteration_before_registration := NavigationServer3D.map_get_iteration_id(navigation_map)
	region.navigation_mesh = navigation_mesh
	region.set_navigation_map(navigation_map)
	add_child(region)
	var map_iteration := map_iteration_before_registration
	var region_iteration := 0
	var map_closest_point_owner := RID()
	for _frame in range(120):
		await get_tree().physics_frame
		map_iteration = NavigationServer3D.map_get_iteration_id(region.get_navigation_map())
		region_iteration = NavigationServer3D.region_get_iteration_id(region.get_rid())
		if map_iteration > 0 and region_iteration > 0:
			map_closest_point_owner = NavigationServer3D.map_get_closest_point_owner(region.get_navigation_map(), _player.global_position)
			if map_closest_point_owner == region.get_rid():
				break
	if map_iteration == 0 or region_iteration == 0 or map_closest_point_owner != region.get_rid():
		push_error("GEN28 NAVIGATION: populated region failed map ownership readiness; map=%s region_map=%s active=%s active_maps=%d map_iteration=%d region_iteration=%d owner=%s region=%s" % [str(navigation_map), str(region.get_navigation_map()), str(NavigationServer3D.map_is_active(navigation_map)), NavigationServer3D.get_process_info(NavigationServer3D.INFO_ACTIVE_MAPS), map_iteration, region_iteration, str(map_closest_point_owner), str(region.get_rid())])
		return false
	print("GEN28 NAVIGATION: bake_complete source_vertices=%d polygons=%d obstacles=%d map_iteration=%d" % [
		int(source_geometry.get_vertices().size() / 3),
		navigation_mesh.get_polygon_count(), navigation_obstacle_count,
		NavigationServer3D.map_get_iteration_id(region.get_navigation_map())
	])
	return true
